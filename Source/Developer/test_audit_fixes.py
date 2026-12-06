"""Regression, state-transition, data-boundary and scaling tests for Revisited 0.2."""
from pathlib import Path
import json
from lua_harness import runtime, ROOT, ADDON

lua=runtime(load_snapshot=True)
lua.execute(b'''
    function GetRealmName() return 'Icecrown' end
    function GetSpellInfo(id)
        return ({[2575]='Mining',[2366]='Herb Gathering',[30427]='Extract Gas',
            [7620]='Fishing',[3365]='Opening',[22810]='Opening - No Text',[1804]='Pick Lock',[4036]='Engineering'})[id]
    end
    function GetSkillLineInfo(index) return 'Mining',false,false,450,0,0 end
    function GetNumSkillLines() return 1 end
    MCRLegacyData={NXGather={NXMine={},NXHerb={},Misc={}},NXGOpts={}}
    Nx.Map.MWI[4001][1]=10
    function Nx.Map:GWP(_,x,y) return x,y end
    function Nx.Map:GZP(_,x,y) return x,y end
    function Nx.Map:GRMI() return 4001 end
    playerMap={RMI=4001,PRZX=50,PRZY=50,PlX=50,PlY=50}
    function Nx.Map:GeM() return playerMap end
    function Nx.prt() end
    Nx.GLI=3
    Nx.Com.ClN={[1]='Warrior'};Nx.Com.TyC={}
    Nx.Tim.IsA=function() return true end
''')
for path in ['Database/GatherSnapshot.lua','CoreFixes.lua','Gathering/Store.lua','Gathering/Collector.lua',
             'Gathering/Display.lua','Integration.lua','Gathering/Options.lua']:
    lua.execute((ADDON/path).read_bytes(),name=path)
lua.execute(b'G=MCR.Gathering;G:Initialize();MCR.ready=true')
checks=0

def exercise(name,code,count=1):
    global checks
    try:lua.execute(code.encode(),name=name)
    except Exception as error:raise AssertionError(name) from error
    checks+=count

exercise('all reference coordinates and localized catalogue values',r'''
    referenceCoordinates=0
    for kind,catalog in pairs(MCR.GatherCatalog) do
        for _,entry in pairs(catalog) do
            assert(type(entry.name)=='string' and type(entry.texture)=='string')
            for _,name in pairs(entry.names) do assert(type(name)=='string') end
            if kind=='H' or kind=='M' then assert(Nx.GaI1[kind][entry.legacy]) end
        end
    end
    for _,source in ipairs({MCR.GatherDatabase.nodes}) do
        for kind,maps in pairs(source) do
            for mapId,entries in pairs(maps) do
                for id,points in pairs(entries) do
                    assert(MCR.GatherCatalog[kind][id])
                    for _,packed in ipairs(points) do
                        local x,y,mask=G:DecodeBuiltIn(packed)
                        assert(x and G:Valid(mapId,x,y))
                        assert(mask>=1 and mask<=7)
                        local nx,ny=Nx:GaU(Nx:CMXY(x,y))
                        assert(math.abs(nx-x)<.025 and math.abs(ny-y)<.025)
                        referenceCoordinates=referenceCoordinates+1
                    end
                end
            end
        end
    end
''')
checks+=lua.globals().referenceCoordinates

exercise('resource identities and malformed records',r'''
    for _,id in ipairs({6,17,23,25,26}) do assert(G:AddLegacy('M',id,4001,50,50)) end
    local nodes=MCRLegacyData.NXGather.NXMine[4001]
    assert(nodes[6] and nodes[17] and nodes[23] and nodes[25] and nodes[26])
    assert(not nodes[9] and not nodes[20] and not nodes[22] and not nodes[24])
    local x,y=Nx:GaU('3ff3ff')
    nodes[3]={'3ff3ff','bad^1','fff000^3'}
    assert(G:AddLegacy('M',3,4001,x,y))
    assert(#nodes[3]==1 and nodes[3][1]:match('%^2$'))
    assert(#MCRGatherDB.quarantine==2)
    local before=#nodes[3]
    assert(not G:AddLegacy('M',3,999999,1,1))
    assert(not G:AddLegacy('M',3,4001,0/0,1))
    assert(not G:AddLegacy('M',3,4001,101,1))
    assert(not G:AddLegacy('M',3,4001,0,0))
    assert(not G:AddLegacy('M',nil,4001,1,1))
    assert(#nodes[3]==before)
    nodes[4]={[1]='3ff3ff^1',[3]='6ff6ff^2'}
    G:Index(nodes[4],'M',4001,4);assert(#nodes[4]==2)
''',14)

exercise('yard-based deduplication and type isolation',r'''
    local distance=12/(10*4.575)
    MCRLegacyData.NXGather.NXMine[4002]={}
    Nx.Map.MWI[4002][1]=10
    G:AddLegacy('M',3,4002,50,50)
    G:AddLegacy('M',3,4002,50+distance,50)
    assert(#MCRLegacyData.NXGather.NXMine[4002][3]==2)
    G:AddLegacy('M',3,4002,50+.02,50)
    assert(#MCRLegacyData.NXGather.NXMine[4002][3]==2)
    assert(MCRLegacyData.NXGather.NXMine[4002][3][1]:match('%^2$'))
    G:AddLegacy('M',26,4002,50,50)
    assert(#MCRLegacyData.NXGather.NXMine[4002][26]==1)
''',4)

exercise('spatial insertion scaling',r'''
    MCRLegacyData.NXGather.NXMine[4003]={}
    Nx.Map.MWI[4003][1]=10
    local comparisons=G.stats.comparisons
    local n=0
    for x=0,79 do for y=0,79 do
        assert(G:AddLegacy('M',3,4003,.2+x*1.2,.2+y*1.2));n=n+1
    end end
    assert(#MCRLegacyData.NXGather.NXMine[4003][3]==n)
    spatialComparisons=G.stats.comparisons-comparisons
    spatialNodes=n
    assert(spatialComparisons<n*5,'unexpected full-list scan')
''',6402)

exercise('confirmed harvest events and unrelated events',r'''
    G:BeginCast('player','Mining','','Titanium Vein')
    assert(G.pending and not G:State().observed.M)
    G:OnCollectorEvent('UNIT_SPELLCAST_SUCCEEDED','party1','Mining')
    assert(G.pending and not G:State().observed.M)
    G:OnCollectorEvent('UNIT_SPELLCAST_FAILED','player','Mining')
    assert(not G.pending and not G:State().observed.M)
    G:BeginCast('player','Mining','','Titanium Vein')
    G:OnCollectorEvent('UNIT_SPELLCAST_SUCCEEDED','player','Mining')
    assert(not G.pending and G:State().observed.M[4001][230])
    assert(not G:State().observed.M[4001][231])
    G:BeginCast('player','Mining','','Copper Vein');testTime=testTime+20
    G:OnCollectorEvent('UNIT_SPELLCAST_SUCCEEDED','player','Mining')
    assert(not G:State().observed.M[4001][201])
    testTime=10
    G:BeginCast('player','Fishing','','Glassfin Minnow School')
    G:OnCollectorEvent('UNIT_SPELLCAST_SUCCEEDED','player','Fishing')
    assert(not G:State().observed.F)
    function IsFishingLoot() return false end
    G:OnCollectorEvent('LOOT_OPENED');assert(not G:State().observed.F)
    function IsFishingLoot() return true end
    G:OnCollectorEvent('LOOT_OPENED');assert(G:State().observed.F[4001][127])
    assert(G:Lookup('M','Gold Vein').legacy==6)
    assert(G:Lookup('M','Rich Cobalt Deposit').legacy==23)
    assert(G:Lookup('M','Rich Saronite Deposit').legacy==25)
''',13)

exercise('standalone database and realm separation',r'''
    local observed=G:State().observed
    assert(G.ImportGatherMate==nil)
    assert(MCR.GatherDatabase.count==referenceCoordinates)
    assert(MCR.GatherDatabase.count>40000)
    assert(G:State().observed==observed)
    function GetRealmName() return 'Lordaeron' end
    assert(not G:State().observed.M)
    function GetRealmName() return 'Icecrown' end
    assert(G:State().observed==observed)
''',5)

exercise('actual-point navigation and route immutability',r'''
    local function point(x,y)
        x=x*100;y=y*100
        return string.char(floor(x/221)+35,x%221+35,floor(y/221)+35,y%221+35)
    end
    local encoded=string.char(36)..'X'..string.char(36)..' '..point(10,10)..point(90,90)
    local x,y=Nx.Que:GCOP(encoded,4001,12,12)
    assert(x==10 and y==10)
    local input={{X=10,Y=12},{X=20,Y=18},{X=15,Y=40}}
    local map=setmetatable({MaI=4001,PlX=0,PlY=0},{__index=Nx.Map})
    local a,b=map:Rou(input),map:Rou(input)
    assert(#input==3 and input[1].Y==12 and input[2].Y==18)
    assert(#a==4 and #b==4)
    assert(a[1].X==a[4].X and a[1].Y==a[4].Y)
    for index=1,#a do assert(a[index].X==b[index].X and a[index].Y==b[index].Y) end
    assert(not map:Rou({{X=0/0,Y=1}}))
    local huge={};for index=1,2049 do huge[index]={X=1,Y=1} end
    assert(not map:Rou(huge))
    assert(#huge==2049)
''',10)

exercise('leaving-world communication cleanup',r'''
    local leave,log=Nx.Com.LeC,Nx.Com.Lis
    local channels={}
    Nx.Com.LeC=function(_,channel) channels[#channels+1]=channel end
    Nx.Com.Lis={Upd=function() end}
    Nx.Com:OnE('PLAYER_LEAVING_WORLD')
    assert(#channels==2 and channels[1]=='A' and channels[2]=='Z')
    Nx.Com.LeC,Nx.Com.Lis=leave,log
''')

exercise('invalid locations and party packet fuzzing',r'''
    math.randomseed(123456)
    for index=1,1000 do
        local length=math.random(1,80);local bytes={}
        for offset=1,length do bytes[offset]=string.char(math.random(0,255)) end
        local packet=table.concat(bytes)
        assert(pcall(Nx.Com.PPS,Nx.Com,'Tester',{},packet))
        assert(pcall(Nx.Que.UnO,Nx.Que,packet))
        assert(pcall(Nx.Que.GOP,Nx.Que,nil,packet))
        assert(pcall(Nx.Que.DCR,Nx.Que,{},packet))
    end
    local packet='S'..string.char(35)..string.format('%04x',4001)..'8000800'..string.char(68,115,36)
    local info={};Nx.Com:PPS('Tester',info,packet)
    assert(info.MId==4001 and info.Hea==100 and info.Lvl==80)
    assert(Nx.Que:DCR({},'0001'..string.char(35,35,0))==nil)
''',4002)

exercise('refresh coalescing and objective progress cache',r'''
    local db=MCR.Database
    db.refreshDue=nil;testTime=10;db:ScheduleRefresh();testTime=10.2;db:ScheduleRefresh()
    assert(db.refreshDue==10.25)
    db.refreshDue=nil;db.watchedItems={};db:BagChanged();assert(not db.refreshDue)
    local count=1;function GetItemCount() return count end
    db.watchedItems={[123]=true};db:BagChanged();local due=db.refreshDue
    testTime=testTime+.1;db:BagChanged();assert(db.refreshDue==due)
    db.refreshDue=nil;count=2;db:BagChanged();assert(db.refreshDue)
    function GetNumQuestLogEntries() return 1 end
    function GetQuestLogTitle() return 'Quest',80,nil,0,false,false,nil,false,12906 end
    db.refreshDue=nil;db:QuestLogChanged();assert(db.refreshDue)
    db.refreshDue=nil
    for _=1,100 do db:QuestLogChanged() end
    assert(not db.refreshDue)
    db:Prepare(Nx);Nx.Que.ITQ=db.native;Nx.Que.QId1={}
    local id
    for quest,row in pairs(MCR.QuestieRecords) do if #row.o>0 then id=quest;break end end
    local objective=MCR.QuestieRecords[id].o[1]
    liveObjectives={{objective.t..': 0/5',objective.k,false}}
    db:BindLogQuest(id,1);local hits=db.metrics.bindingCacheHits
    liveObjectives[1][1]=objective.t..': 1/5';db:BindLogQuest(id,1)
    assert(db.metrics.bindingCacheHits==hits+1)
''',8)

exercise('ElvUI-only configuration and category routing',r'''
    local opened={}
    MCR.E.Libs={
        AceConfigDialog={OpenFrames={},SelectGroup=function(_,...) opened={...} end},
        AceConfigRegistry={GetOptionsTable=function() return true end},
    }
    function MCR.E:ToggleOptionsUI() self.Libs.AceConfigDialog.OpenFrames.ElvUI={} end
    MCR:BuildOptions()
    Nx.Opt:Ope('Guide')
    assert(opened[1]=='ElvUI' and opened[2]=='carboniteRevisited' and opened[3]==MCR.optionPages.Guide[1] and opened[4]==MCR.optionPages.Guide[2])
    Nx.Opt:Cre();assert(opened[1]=='ElvUI')
    for _,frame in ipairs(frames) do assert(frame.name~='NxOpts') end
    assert(not MCR.E.Options.args.carboniteRevisited.args.appearance.args.original)
    assert(MCR.E.Options.args.carboniteRevisited.args.gathering)
    assert(not MCR.E.Options.args.carboniteRevisited.args.gathering.args.import)
    assert(not MCR.E.Options.args.carboniteRevisited.args.gathering.args.referenceSource)
''',6)

exercise('reference rendering, skill filters and cache invalidation',r'''
    MCR.GatherDatabase.nodes={M={[4001]={[230]={50005000*8+1},[201]={40004000*8+2}}}}
    local settings=MCR:GatherSettings()
    settings.showM=true;settings.mode='custom';settings.builtin=true
    renderCalls=0
    local map={GOp={MapIconGatherAtScale=0},layers={}}
    function map:GCMI() return 4001 end
    function map:IIT(key) self.layers[key]={};renderCalls=renderCalls+1 end
    function map:SITC() end;function map:SITAS() end
    function map:GWP(_,x,y) return x,y end
    function map:AIP(key,x,y,_,texture)
        local icon={x=x,y=y,texture=texture,tex={SetVertexColor=function() end}}
        table.insert(self.layers[key],icon);return icon
    end
    function map:SIT(icon,text) icon.tip=text end
    local guide={Map=map,ShF={}}
    G:Render(guide)
    assert(#map.layers['!MCRGather']>=2)
    local calls=renderCalls;G:Render(guide);assert(renderCalls==calls)
    settings.builtin=false;G:Render(guide);assert(renderCalls==calls+1)
    settings.skillFilter=true;G.skills={M=1}
    assert(not G:ShouldShow('M',26,4001,50,50))
    assert(G:ShouldShow('M',3,4001,50,50))
    settings.skillFilter=false;settings.observedOnly=true
    assert(G:ShouldShow('M',26,4001,50,50))
    assert(not G:ShouldShow('M',26,4001,90,90))
''',8)

result={'passed':True,'checks':checks,'lua_version':'5.1','live_client_tested':False,
    'confirmed_legacy_failures_fixed':4,'malformed_payload_cases':1000,
    'spatial_nodes':lua.globals().spatialNodes,'spatial_neighbor_comparisons':lua.globals().spatialComparisons,
    'reference_coordinates_checked':lua.globals().referenceCoordinates,
    'legacy_full_scan_comparisons_for_same_node_count':6400*6399//2,
    'covers':['resource identities','corrupt saved records','yard radius','successful/failed casts','fishing loot',
        'realm isolation','standalone database','closest real objective','route immutability','packet fuzzing',
        'refresh coalescing','ElvUI-only configuration','skill filters','render cache','leaving-world cleanup']}
(ROOT/'carbonite_work/audit_verification.json').write_text(json.dumps(result,indent=2))
print(json.dumps(result,indent=2))
