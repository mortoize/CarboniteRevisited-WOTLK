"""Check reviewed event targets, requirement guidance and primary-point preservation."""
import json
from lua_harness import runtime,ROOT,ADDON
from build_database import lua_python
from lupa.lua51 import LuaRuntime

lua=runtime(load_snapshot=True)
lua.execute((ADDON/'CoreFixes.lua').read_bytes())
before=LuaRuntime(encoding=None,unpack_returned_tuples=True)
before.execute(b'MortoizeCarboniteRevisited={};function UnitFactionGroup() return "Alliance" end')
before.execute((ROOT/'outputs/Mortoizes_Carbonite_Revisited_v0.3.0_beta1/ElvUI_CarboniteRevisited/Database/QuestieSnapshot.lua').read_bytes())
old=before.globals().MortoizeCarboniteRevisited[b'QuestieRecords']
new=lua.globals().MCR[b'QuestieRecords']
unchanged=0;added=[]
for identifier,previous in old.items():
    current=new[identifier]
    assert previous[b'h']==current[b'h']
    assert lua_python(previous[b'r'])==lua_python(current[b'r'])
    for index,obj in previous[b'o'].items():
        present=current[b'o'][index]
        assert obj[b't']==present[b't'] and obj[b'k']==present[b'k'] and obj[b'id']==present[b'id']
        if list(obj[b'p'].keys()):
            assert lua_python(obj[b'p'])==lua_python(present[b'p'])
            unchanged+=1
        elif list(present[b'p'].keys()):added.append([identifier,index])
assert sorted(added)==[[10584,1],[10584,2],[10879,1],[10879,2],[12308,1],[13524,1]]
lua.execute(b'''
    function Nx.Map:GeM() return {PlX=50,PlY=50} end
    function Nx.Map:GWP(_,x,y) return x,y end
    MCR.Database:Prepare(Nx)
    MCR.ready=true
    local expected={[10584]=19,[10879]=79,[12308]=126,[13524]=126}
    for id,zone in pairs(expected) do
        for _,objective in ipairs(MCR.QuestieRecords[id].o) do
            if objective.source=='reviewed-event-reference' then
                assert(objective.locationStatus=='event-anchor' and objective.hint and objective.anchorId)
                assert(objective.p[zone])
            end
        end
    end
    local text,zone=Nx.Que:UnO(MCR.Database.native[8492][4])
    assert(text:find('Mining / Smelting',1,true) and not zone)
    local recipe=MCR.QuestieRecords[8492].o[1].craft[1]
    assert(recipe.spell==2657 and recipe.skill==1)
    local quest=MCR.QuestieRecords[1036]
    assert(quest.o[1].locationStatus=='reputation-requirement' and not next(quest.o[1].p))
    MCR.Database:PrintTargets(8492)
    local found=false
    for _,message in ipairs(messages) do if message:find('crafting requirement',1,true) then found=true end end
    assert(found)
    assert(not IsAddOnLoaded('Questie-335') and not IsAddOnLoaded('AckisRecipeList'))
''')
report=json.loads((ROOT/'carbonite_work/database_report.json').read_text())
research=report['target_research']
assert research['counts']['event_anchors_added']==6
assert research['counts']['crafting_requirements_identified']==65
assert research['counts']['reputation_requirements_identified']==179
assert sum(research['remaining_by_status'].values())==435
result={'passed':True,'lua_version':'Lua 5.1','previous_mapped_objectives_unchanged':unchanged,
    'event_anchors_added':added,'crafting_requirements':65,'reputation_requirements':179,
    'remaining_without_coordinates':435,'canonical_quest_metadata_preserved':True,
    'new_runtime_addons_required':False,'live_client_tested':False}
(ROOT/'carbonite_work/research_verification.json').write_text(json.dumps(result,indent=2))
print(json.dumps(result,indent=2))
