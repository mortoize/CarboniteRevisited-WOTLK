"""Actual database publisher and bridge, optional frozen producers/consumers.

Native API inputs are deterministic. Synthetic60000/60001 quest prerequisites
are added before the real provider captures its pinned records; no user SV read.
"""
import os,zipfile
from pathlib import Path
from database_fixture import setup,SOURCE
from travel_graph_fixture import plain
HERE=Path(__file__).parent

def game(old_provider=False,old_bridge=False,provider=None,extra_before_provider=b'',extra_before_prepare=b''):
    if old_provider:provider=(HERE/'tests/quest_provider_s48_before.lua').read_bytes()
    v=setup(provider=provider,before_provider=b'''
      ItemCounts={};function GetItemCount(id)return ItemCounts[id]or 0 end
      local records,keys=MCR.QuestieRecords,MCR.QuestieKeys
      local function quest(id,name)
       local source=records[783];local row={};for k,value in pairs(source)do row[k]=value end
       row.r={};for k,value in pairs(source.r)do row.r[k]=value end;row.r[keys.name]=name;records[id]=row;return row
      end
      quest(60000,'Fixture Item Quest').r[keys.requiredItemConditions]={{999002,1}}
      quest(60001,'Fixture Spell Quest').r[keys.requiredSpell]=999001
    '''+extra_before_provider,before_prepare=extra_before_prepare)
    v.execute(b'''
      Nx.Que.ITQ={};Nx.Que1={}
      for id,q in pairs(db.native)do local _,sid,level=Nx.Que:Unp(q[1])
       if not(sid==2 or level>0 and level<0 or level>999)then Nx.Que.ITQ[id]=q;Nx.Que1[(id+7)*2-3]=q end
      end
      function Drain()
       for i=1,2500 do db.frame:Fire('OnUpdate',.016)
        if not db.job and not db.refreshDue then return i end
       end;error('native database did not finish')
      end
      db:ReadCompleted();Drain()
      local original=CreateFrame
      function CreateFrame(...)local f=original(...);BridgeFrame=f;return f end
      function Has(rows,id)for _,row in ipairs(rows or{})do if row.id==id then return true end end;return false end
      function Copy(t)if type(t)~='table'then return t end;local o={};for k,v in pairs(t)do o[k]=Copy(v)end;return o end
    ''')
    if old_bridge:bridge=(HERE/'tests/quest_bridge_s48_before.lua').read_bytes()
    elif os.environ.get('MCR_QUEST_TEST_ARCHIVE'):
        with zipfile.ZipFile(os.environ['MCR_QUEST_TEST_ARCHIVE'])as z:bridge=z.read('ElvUI_CarboniteRevisited/CharacterBridge.lua')
    else:bridge=(Path(os.environ.get('MCR_QUEST_TEST_SOURCE',SOURCE))/'CharacterBridge.lua').read_bytes()
    v.execute(bridge,name='@CharacterBridge.lua')
    v.execute(b'''
      B=MCR.CharacterBridge;Visits=0;local nativePairs=pairs
      pairs=function(t)
       local iter,state,key=nativePairs(t)
       if t~=MCR.QuestieRecords then return iter,state,key end
       return function(s,k)local id,row=iter(s,k);if id~=nil then Visits=Visits+1 end;return id,row end,state,key
      end
      function RestoreVisitCounter()pairs=nativePairs end
      function Fire(event)
       db.frame:Fire('OnEvent',event);BridgeFrame:Fire('OnEvent',event)
      end
      function NewReader()
       B:InvalidateQuests();ReadRows=nil;ReadReason=nil
       Reader=coroutine.create(function()ReadRows,ReadReason=B:AvailableQuests()end)
       assert(coroutine.resume(Reader))
      end
      function FinishReader()
       local ticks=0;while coroutine.status(Reader)~='dead'do ticks=ticks+1;assert(ticks<2500,'bridge reader did not finish');assert(coroutine.resume(Reader))end
       return ticks
      end
    ''')
    return v

def load_grm(v):
    v.execute(b'''
      LocalCharacter={key='Default.TestRealm.Local',name='Local',realm='TestRealm',account='Default'}
      GRM335={Enabled=true,Personal={},PersonalWorkspaceModels={},PersonalViews={},PersonalProviders={},
        PersonalPanels={Title=function(_,page)return page end}}
      function GRM335.Translate(en,hu)return en end
      function GRM335.Personal:SelfKey()return LocalCharacter.key end
      function GRM335.Personal:Source(module,c)return {lastUpdate=123,Quests={}}end
      function GRM335.Personal:Get(key)return key==LocalCharacter.key and LocalCharacter end
      function GRM335.PersonalWorkspaceModels:Get()return {rows={}}end
    ''')
    v.execute((HERE/'tests/grm_character_models_s48.lua').read_bytes(),name='@GRM/PersonalCharacterModels.lua')
