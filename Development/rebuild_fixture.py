"""Actual shipped DB/Areas/POI bodies; only native API inputs are modelled."""
from pathlib import Path
import os,zipfile
from quest_availability_fixture import game as quest_game,plain
HERE=Path(__file__).parent
def data(name):
 if os.environ.get('MCR_QUEST_TEST_ARCHIVE'):
  with zipfile.ZipFile(os.environ['MCR_QUEST_TEST_ARCHIVE'])as z:return z.read('ElvUI_CarboniteRevisited/'+name)
 return(Path(os.environ.get('MCR_QUEST_TEST_SOURCE',HERE.parent/'Source/ElvUI_CarboniteRevisited'))/name).read_bytes()
def game(reference=False,extra=b'',native_fixes=False):
 oracle=reference if isinstance(reference,str)else 'quest_provider_s49_before.lua'
 text=data('CoreFixes.lua');a=text.index(b'local Areas={questCache=');b=text.index(b'function Areas:AtTarget',a)
 prefix=text[:text.index(b'local closestObjective')]if native_fixes else b''
 v=quest_game(provider=(HERE/'tests'/oracle).read_bytes()if reference else None,extra_before_provider=extra,extra_before_prepare=prefix)
 finite=text[text.index(b'function Fixes:IsFinite'):text.index(b'local unpackObject')]
 setup=b'local MCR=MortoizeCarboniteRevisited;local Fixes=MCR.Fixes;'if native_fixes else b'local MCR=MortoizeCarboniteRevisited;local Fixes={};MCR.Fixes=Fixes;'+finite
 v.execute(setup+text[a:b],name='@CoreFixes.lua:Areas')
 engine=data('Legacy/Engine.lua');a=engine.index(b'function Nx.Que:SBQDZ(');b=engine.index(b'\nfunction ',a);v.execute(engine[a:b],name='@Legacy/Engine.lua:SBQDZ')
 v.execute(b'''
  Counts={offers=0,updates=0,threads=0};local create=coroutine.create;local offer,update=db.CanOffer,db.UpdateRecord
  coroutine.create=function(fn)local thread=create(fn);Counts.threads=Counts.threads+1
   debug.sethook(thread,function()local f=debug.getinfo(2,'f').func
    if f==offer then Counts.offers=Counts.offers+1 elseif f==update then Counts.updates=Counts.updates+1 end end,'c')
   return thread
  end
  Nx.MITN1[4007]=3
  function Burst(kind,ticks,interval)
   for tick=1,ticks do
    if kind=='requirements'and tick%(interval or 12)==1 then db.frame:Fire('OnEvent','UPDATE_FACTION')
    elseif kind=='zones'and tick%8==1 then
     player.RMI=player.RMI==4007 and 4003 or 4007;db.frame:Fire('OnEvent','ZONE_CHANGED')
    end
    testTime=testTime+.02;db.frame:Fire('OnUpdate',.016)
   end
  end
  function InsertNativePOI()
   function QuestMapUpdateAllQuests()return 1 end;function QuestPOIUpdateIcons()end
   function QuestPOIGetQuestIDByVisibleIndex()return 65000,1 end
   function QuestPOIGetIconInfo()return nil,.42,.61,1 end
   function Nx.Map:GCMI()return 4003 end
   format=string.format;liveLog={65000};Nx.Que:SBQDZ()
  end
 ''')
 return v
