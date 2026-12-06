"""Verify restored targets, canonical data, extra events and standalone resource UI."""
import json
from lua_harness import runtime, ROOT, ADDON

lua=runtime(load_snapshot=True)
for name in ['Database/GatherSnapshot.lua','CoreFixes.lua','Gathering/Store.lua',
             'Gathering/Display.lua','Integration.lua','Gathering/Options.lua']:
    lua.execute((ADDON/name).read_bytes(),name=name)
lua.execute(b'''
    function GetRealmName() return 'Icecrown' end
    function GetSpellInfo(id) return ({[2575]='Mining',[2366]='Herb Gathering',[7620]='Fishing',[4036]='Engineering'})[id] end
    function GetNumSkillLines() return 1 end
    function GetSkillLineInfo() return 'Mining',false,false,450,0,0 end
    function Nx.Map:GWP(_,x,y) return x,y end
    function Nx.Map:GeM() return {RMI=4001,PlX=50,PlY=50} end
    MCRLegacyData={NXGather={NXMine={},NXHerb={},Misc={}}}
    MCR.Database:Prepare(Nx)
    Nx.Que.ITQ=MCR.Database.native;Nx.Que.QId1={}
    MCR.ready=true
''')
cases=[]

def exercise(name,code):
    """Execute production data and runtime bindings for one regression scenario."""
    try:lua.execute(code.encode(),name=name)
    except Exception as error:raise AssertionError(name) from error
    cases.append(name)

exercise('previously missing item and creature targets have real source locations',r'''
    local targets={{10098,1},{10111,2},{116,1}}
    for _,target in ipairs(targets) do
        local id,index=unpack(target)
        local row=MCR.QuestieRecords[id]
        assert(next(row.o[index].p),'No restored target for '..id)
        assert(MCR.Database.native[id].MCRHasTargets)
    end
''')
exercise('special event quests expose their explicit Questie targets',r'''
    local row=MCR.QuestieRecords[12032]
    assert(row.x and #row.x>0)
    liveObjectives={}
    MCR.Database:BindLogQuest(12032,1)
    local native=MCR.Database.native[12032]
    assert(native.MCRHasTargets and native.MCRObjectiveCount>=#row.x)
    local found=false
    for index=4,native.MCRObjectiveCount+3 do
        local _,zone=Nx.Que:UnO(native[index]);if zone then found=true end
    end
    assert(found)
''')
exercise('all restored objectives retain traceable provenance',r'''
    restored=0;specials=0;unresolved=0
    for id,row in pairs(MCR.QuestieRecords) do
        for _,objective in ipairs(row.o) do
            if objective.source then assert(next(objective.p));restored=restored+1 end
            if not next(objective.p) then unresolved=unresolved+1 end
        end
        for _,objective in ipairs(row.x or {}) do
            assert(objective.source=='questie-extra' and next(objective.p));specials=specials+1
        end
    end
    assert(restored>=1000 and specials>=500 and unresolved<500)
''')
exercise('legacy-only quests are used only when accepted',r'''
    local db=MCR.Database
    for _,id in ipairs({13827,11463,12626,11462}) do
        assert(MCR.QuestieRecords[id].legacyOnly)
        assert(not db:CanOffer(id))
        Nx.Que.QId1[id]={};assert(db:CanOffer(id));Nx.Que.QId1[id]=nil
    end
''')
exercise('unmatched live objective never borrows an already bound target',r'''
    local db=MCR.Database
    local id=999997
    local object=MCR.QuestieRecords[12906].s
    MCR.QuestieRecords[id]={h='X',s={},e={},r={},o={{t='First',k='monster',p=object}}}
    local native={};db.native[id]=native
    liveObjectives={{'First: 0/1','monster',false},{'Unknown objective: 0/1','monster',false}}
    db:BindLogQuest(id,1)
    local text,zone=Nx.Que:UnO(native[5])
    assert(text=='Unknown objective: 0/1' and not zone)
    MCR.QuestieRecords[id]=nil;db.native[id]=nil
''')
exercise('standalone database starts enabled and selects learned professions',r'''
    local settings=MCR:GatherSettings()
    local g=MCR.Gathering
    assert(settings.builtin and settings.mode=='professions')
    g:ReadSkills()
    assert(g:Enabled('M',settings) and not g:Enabled('H',settings))
    settings.mode='all';assert(g:Enabled('T',settings) and g:Enabled('G',settings))
    settings.mode='custom';settings.showH=true;settings.showM=false
    assert(g:Enabled('H',settings) and not g:Enabled('M',settings))
    local args=MCR:GatherOptions().args
    assert(args.mode and args.builtin and not args.import and not args.referenceSource)
    MCR:BuildOptions()
    for _,group in pairs(MCR.E.Options.args.carboniteRevisited.args) do
        for _,option in pairs(group.args or {}) do
            assert(not option.name:find('Import Carbonite Nodes',1,true),option.name)
            assert(not option.name:find('Import Cartographer Herbalism',1,true),option.name)
            assert(not option.name:find('Import Cartographer Mining',1,true),option.name)
        end
    end
''')
result={'passed':True,'lua_version':'Lua 5.1','cases':len(cases),'scenarios':cases,
    'restored_objectives':lua.globals().restored,'extra_targets':lua.globals().specials,
    'objectives_still_without_locations':lua.globals().unresolved,'live_client_tested':False}
(ROOT/'carbonite_work/target_verification.json').write_text(json.dumps(result,indent=2))
print(json.dumps(result,indent=2))
