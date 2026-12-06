"""Validate actual Lua 5.1 sources and native quest integration off the game client."""
from pathlib import Path
import json
import math
import re
import sys
import xml.etree.ElementTree as ET

ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'ui_work/test_deps'))
from lupa.lua51 import LuaRuntime

ADDON=ROOT/'ElvUI_CarboniteRevisited'
lua=LuaRuntime(encoding=None,unpack_returned_tuples=True)
lua.execute(b'''
    frames={}; messages={}; SlashCmdList={}; testTime=10
    function CreateFrame(_,name)
        local f={events={},scripts={},name=name}
        function f:RegisterEvent(event) self.events[event]=true end
        function f:SetScript(event,fun) self.scripts[event]=fun end
        function f:Hide() self.hidden=true end
        function f:Show() self.hidden=false end
        function f:IsShown() return not self.hidden end
        function f:CreateTexture() return {SetTexture=function() return 1 end} end
        table.insert(frames,f); return f
    end
    DEFAULT_CHAT_FRAME={AddMessage=function(_,message) table.insert(messages,message) end}
    function GetTime() return testTime end
    function GetBuildInfo() return '3.3.5','12340','Jun 24 2010',30300 end
    function GetLocale() return 'enUS' end
    function IsAddOnLoaded() return false end
    function UnitFactionGroup() return 'Alliance' end
    function UnitRace() return 'Human','Human' end
    function UnitClass() return 'Warrior','WARRIOR' end
    function UnitLevel() return 80 end
    function GetNumSkillLines() return 0 end
    function GetNumFactions() return 0 end
    function GetItemCount() return 0 end
    function IsSpellKnown() return false end
    function InCombatLockdown() return false end
    function GetNumQuestLeaderBoards() return #liveObjectives end
    function GetQuestLogLeaderBoard(index) return unpack(liveObjectives[index]) end
    function GetQuestsCompleted(target) for id in pairs(serverComplete) do target[id]=true end return target end
    function GetSpellInfo() return nil end
    function hooksecurefunc() end
    function LibStub() return nil end
    function strsplit(delimiter,text)
        local result={}; local start=1
        while true do
            local pos=string.find(text,delimiter,start,true)
            if not pos then table.insert(result,string.sub(text,start));break end
            table.insert(result,string.sub(text,start,pos-1));start=pos+#delimiter
        end
        return unpack(result)
    end
    strsub=string.sub;strbyte=string.byte;strchar=string.char;strfind=string.find
    strmatch=string.match;strlower=string.lower;strupper=string.upper
    gsub=string.gsub;format=string.format;tinsert=table.insert;tremove=table.remove
    sort=table.sort;floor=math.floor;ceil=math.ceil;min=math.min;max=math.max
    abs=math.abs;sin=math.sin;cos=math.cos;PI=math.pi;time=os.time
    bit={}
    function bit.band(a,b)
        local result,mask=0,1;a=a%4294967296;b=b%4294967296
        for _=1,32 do
            if a%2==1 and b%2==1 then result=result+mask end
            a=floor(a/2);b=floor(b/2);mask=mask*2
        end
        return result
    end
    function bit.bor(a,b) return a+b-bit.band(a,b) end
    function bit.bxor(a,b) return bit.bor(a,b)-bit.band(a,b) end
    function bit.rshift(a,b) return floor((a%4294967296)/2^b) end
    function bit.lshift(a,b) return (a*2^b)%4294967296 end
    ElvUI={{Options={args={}},db={},media={normFont='font.ttf',blankTex='blank.tga'}},{},{},{},{}}
    liveObjectives={};serverComplete={}
''')
checks=0

def check(condition,message):
    global checks
    assert condition,message
    checks+=1

for path in sorted(ADDON.rglob('*.lua')):
    lua.execute(b'assert(loadstring(...))',path.read_bytes(),name=str(path))
    checks+=1
for path in ADDON.rglob('*.xml'):
    tree=ET.parse(path)
    for tag in ['OnLoad','OnEvent','OnUpdate','OnClick','OnShow','OnHide','Binding']:
        for node in tree.iter():
            if node.tag.rsplit('}',1)[-1]==tag and node.text:
                lua.execute(b'assert(loadstring(...))',b'return function(self,event,...) '+node.text.encode()+b' end')
                checks+=1

for relative in ['Bootstrap.lua','Legacy/Localization.lua','Legacy/Engine.lua',
                 'Database/QuestieSnapshot.lua','Database/GatherSnapshot.lua','Compat/FactionIds.lua','Database/Provider.lua',
                 'CoreFixes.lua','Gathering/Store.lua','Gathering/Collector.lua','Gathering/Display.lua']:
    if relative=='Bootstrap.lua':
        lua.execute((ADDON/relative).read_bytes(),b'ElvUI_CarboniteRevisited',lua.table())
    else:
        lua.execute((ADDON/relative).read_bytes(),name=relative)

lua.execute(b'''
    MCR=MortoizeCarboniteRevisited
    Nx.Map.NTMI={};Nx.MITN1={}
    playerMap={RMI=1,PlX=50,PlY=50}
    function Nx.Map:GeM() return playerMap end
    function Nx.Map:GWP(map,x,y) return x,y end
    MCR.Database:Prepare(Nx)
    Nx.Que.ITQ=MCR.Database.native;Nx.Que.QId1={}
    for zone=0,220 do Nx.Map.NTMI[zone]=zone+1;Nx.MITN1[zone+1]=zone end
''')
count=lua.eval(b'function() local n=0; for _ in pairs(MCR.QuestieRecords) do n=n+1 end;return n end')()
check(count==9090,('snapshot count',count))

# Round-trip every generated header and every encoded source location using the
# actual supplied Carbonite decoder, not a second copy of its implementation.
lua.execute(b'''
    decodedHeaders=0;decodedObjects=0;decodedPoints=0
    for id,row in pairs(MCR.QuestieRecords) do
        local name,side,level,minimum,nextId=Nx.Que:Unp(row.h)
        assert(name==row.r[MCR.QuestieKeys.name]:sub(1,#name),'header name '..id)
        assert(side>=0 and side<=2 and level>=0 and minimum>=0 and nextId>=0)
        decodedHeaders=decodedHeaders+1
        local function verify(locations)
            for zone,encoded in pairs(locations) do
                if zone=='_phases' then for _,part in pairs(encoded) do verify(part) end
                else
                    local text,decodedZone,offset=Nx.Que:UnO(encoded)
                    assert(zone==decodedZone,'zone mismatch '..id)
                    if encoded:byte(offset)==32 then
                        assert((#encoded-offset)%4==0 and #encoded>offset)
                        for i=offset+1,#encoded-3,4 do
                            local x,y=Nx.Que:ULPO(encoded,i)
                            assert(x>=0 and x<=100 and y>=0 and y<=100,'out-of-map coordinate '..id)
                            decodedPoints=decodedPoints+1
                        end
                    else
                        local _,_,x,y=Nx.Que:GOP(nil,encoded)
                        assert(x and y and x==x and y==y and x>=0 and x<=100 and y>=0 and y<=100,'legacy geometry '..id)
                    end
                    decodedObjects=decodedObjects+1
                end
            end
        end
        verify(row.s);verify(row.e)
        for _,objective in ipairs(row.o) do verify(objective.p) end
        for _,objective in ipairs(row.x or {}) do verify(objective.p) end
    end
''')
checks+=lua.globals().decodedHeaders+lua.globals().decodedObjects

# Bind objectives in a deliberately different order from the database list.
lua.execute(b'''
    -- Two named map objectives keep this ordering test independent of the
    -- guidance now attached to deliberately unlocated requirements.
    testId=24545
    local row=MCR.QuestieRecords[testId]
    liveObjectives={{row.o[2].t..': 0/1',row.o[2].k,false},{row.o[1].t..': 1/1',row.o[1].k,true}}
    MCR.Database:BindLogQuest(testId,1)
    assert(MCR.Database.bound[testId][1]==2)
    assert(MCR.Database.bound[testId][2]==1)
    local first=Nx.Que:UnO(MCR.Database.native[testId][4])
    assert(first==row.o[2].t:sub(1,#first))
''')
checks+=3

# Exercise prerequisites, OR/AND groups, exclusions, race/class, completion and
# accepted-quest precedence with independent fixture data.
lua.execute(b'''
    local db,keys=MCR.Database,MCR.QuestieKeys
    local id=999999
    MCR.QuestieRecords[id]={r={},s={},e={},o={}}
    local q=MCR.QuestieRecords[id].r
    db.completionReady=true;db.context=nil
    assert(db:CanOffer(id))
    q[keys.requiredClasses]=128;assert(not db:CanOffer(id));q[keys.requiredClasses]=nil
    q[keys.requiredRaces]=2;assert(not db:CanOffer(id));q[keys.requiredRaces]=nil
    q[keys.preQuestGroup]={100,101};db.completed[100]=true
    assert(not db:CanOffer(id));db.completed[101]=true;assert(db:CanOffer(id))
    q[keys.preQuestGroup]=nil;q[keys.preQuestSingle]={200,201}
    assert(not db:CanOffer(id));db.completed[201]=true;assert(db:CanOffer(id))
    q[keys.preQuestSingle]=nil;q[keys.exclusiveTo]={300};db.completed[300]=true
    assert(not db:CanOffer(id));q[keys.exclusiveTo]=nil
    db.completed[id]=true;assert(not db:CanOffer(id))
    q[keys.questFlags]=4096;assert(db:CanOffer(id))
    q[keys.requiredClasses]=128;Nx.Que.QId1[id]={};assert(db:CanOffer(id))
    Nx.Que.QId1[id]=nil;MCR.QuestieRecords[id]=nil
''')
checks+=12

# A source phase transition selects the matching source coordinates only.
lua.execute(b'''
    local db=MCR.Database
    local function point(x)
        return string.char(36)..'X'..string.char(36)..' '..string.char(35,x+35,35,85)
    end
    local locations={_phases={[1034]={[1]=point(10)},[1035]={[1]=point(20)}}}
    db.completed[12685]=nil;db.completionReady=true
    local before=db:Choose(locations,1,nil)
    db.completed[12685]=true
    local after=db:Choose(locations,1,nil)
    assert(before~=after and before==point(10) and after==point(20))
''')
checks+=1

# Full original configuration descriptions must build valid corresponding native
# controls, and changing an ElvUI toggle must write the actual native option.
lua.execute(b'''
    Nx.Opt.Opt={};Nx.Opt.COp={}
    Nx.Ski.GOp=nil
    MCR.Database.RebuildGivers=function() end
    MCR.Database.RefreshLocations=function() end
    Nx.Opt.Upd=function() end
''')
lua.execute((ADDON/'Integration.lua').read_bytes(),name='Integration.lua')
lua.execute((ADDON/'Gathering/Options.lua').read_bytes(),name='Gathering/Options.lua')
lua.execute(b'''
    MCR:AfterLegacyInitialize()
    assert(ElvUI[1].Options.args.carboniteRevisited)
    local options=ElvUI[1].Options.args.carboniteRevisited.args
    local found
    local function visit(nodes)
        for _,option in pairs(nodes) do
            if option.type=='toggle' and option.name=='Show Battleground Stats' then
                option.set(nil,true);assert(Nx.Opt.Opt.BGShowStats==true)
                option.set(nil,false);assert(Nx.Opt.Opt.BGShowStats==false);found=true
            end
            if option.args then visit(option.args) end
        end
    end
    visit(options)
    assert(found,'native toggle missing from ElvUI')
''')
checks+=4

# The completed-quest adapter must react immediately to the real legacy setter.
lua.execute(b'''
    Nx.CuC={Q={}}
    Nx:SeQ(12906,'C',123)
    assert(MCR.Database.completed[12906]==true)
    assert(MCR.Database.refreshDue~=nil)
    Nx:SeQ(12906,'c',124)
    assert(MCR.Database.completed[12906]==nil)
''')
checks+=3

# Load the actual Horde branch, including every exported faction-specific row.
horde=LuaRuntime(encoding=None,unpack_returned_tuples=True)
horde.execute(b'MortoizeCarboniteRevisited={};function UnitFactionGroup() return "Horde" end')
horde.execute((ADDON/'Database/QuestieSnapshot.lua').read_bytes())
horde_rows=horde.globals().MortoizeCarboniteRevisited[b'QuestieRecords']
check(len(list(horde_rows.keys()))==9090,'Horde snapshot count')
different=0
for identifier,row in horde_rows.items():
    if row[b'h']!=lua.globals().MCR[b'QuestieRecords'][identifier][b'h']:
        different+=1
check(different>0,'Horde overrides must affect faction-specific quest records')

# A refused double-load must not overwrite any of the original engine/state.
blocked=LuaRuntime(encoding=None,unpack_returned_tuples=True)
blocked.execute(b'''
    Nx={sentinel=true}; NxData={original=true}; MCRLegacyData={separate=true}
    SlashCmdList={};ElvUI={{}};function IsAddOnLoaded() return true end
    function CreateFrame() return {RegisterEvent=function() end,SetScript=function() end} end
''')
blocked.execute((ADDON/'Bootstrap.lua').read_bytes(),b'ElvUI_CarboniteRevisited',blocked.table())
for name in ['Legacy/Engine.lua','Database/QuestieSnapshot.lua','Database/Provider.lua','Integration.lua']:
    blocked.execute((ADDON/name).read_bytes())
check(blocked.eval(b'Nx.sentinel and NxData.original and MCRLegacyData.separate'),'double-load state isolation')
checks+=1
result={'passed':True,'lua_version':lua.eval(b'_VERSION').decode(),'checks':checks,
    'quests_round_tripped':lua.globals().decodedHeaders,'location_groups_round_tripped':lua.globals().decodedObjects,
    'coordinates_validated':lua.globals().decodedPoints,'elvui_options':lua.globals().MCR.stats[b'options'],
    'elvui_categories':lua.globals().MCR.stats[b'categories'],
    'live_client_tested':False,'full_legacy_startup_simulated':False}
(ROOT/'carbonite_work/verification.json').write_text(json.dumps(result,indent=2))
print(json.dumps(result,indent=2))
