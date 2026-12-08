"""Atomic refresh behavior using the shipped database and legacy membership gate."""
import hashlib,json,unittest
from pathlib import Path
from database_fixture import setup
ROOT=Path(__file__).resolve().parents[1]

def env(faction=b'Alliance',provider=None):
    l=setup(faction=faction)
    if provider:
        l.execute(provider);l.execute(b'db=MCR.Database;db:Prepare(Nx)')
    l.globals().PFN=1 if faction==b'Horde' else 0
    l.execute(br"""
      local enemy=PFN==1 and 1 or 2;Nx.Que.ITQ={};Nx.Que1={}
      for id,q in pairs(db.native)do
       local _,sid,level=Nx.Que:Unp(q[1])
       if not(sid==enemy or level>0 and level<0 or level>999)then
        Nx.Que.ITQ[id]=q;Nx.Que1[(id+7)*2-3]=q
       end
      end
      function drain()
       for i=1,2000 do
        db.frame:Fire('OnUpdate',.016)
        if not db.job and not db.refreshDue then return i end
       end;error('refresh did not finish')
      end
      function image()
       local rows={}
       for id,q in pairs(Nx.Que.ITQ)do
        local fields={tostring(id)}
        for i=1,(q.MCRObjectiveCount or 0)+3 do fields[#fields+1]=q[i]or ''end
        rows[#rows+1]=table.concat(fields,'\0')
       end
       table.sort(rows)
       local groups={}
       for z,g in pairs(Nx.Que.QGi)do for key,wire in pairs(g)do
        local ids={};for i=1,#wire,4 do ids[#ids+1]=wire:sub(i,i+3)end;table.sort(ids)
        groups[#groups+1]=z..':'..key..':'..table.concat(ids,',')
       end end;table.sort(groups)
       return table.concat(rows,'\n'),table.concat(groups,'\n')
      end
    """)
    return l

class DatabaseBudgetTests(unittest.TestCase):
 def test_full_filtered_faction_records_and_givers_match_frozen_output(self):
  expected=json.loads((ROOT/'Development/tests/database_refresh_oracle.json').read_text('utf-8'))
  for faction in [b'Alliance',b'Horde']:
   with self.subTest(faction=faction.decode()):
    l=env(faction);l.execute(b'db:ReadCompleted();drain()')
    a,b=l.eval(b'image')();got=[hashlib.sha256(v).hexdigest()for v in [a,b]]
    self.assertEqual(got,expected[faction.decode()])
 def test_snapshot_is_atomic_and_stale_zone_or_phase_never_commits(self):
  l=env();l.execute(br"""
   db:ReadCompleted();drain();local old=Nx.Que.ITQ;local groups=Nx.Que.QGi
   local rev=db.revision;local native=db.native[783]
   Nx.Que.CuQ={{QId=783,Q=native}}
   db.lastZone=-1;db:RefreshLocations();db.frame:Fire('OnUpdate',.016)
   assert(db.job and Nx.Que.ITQ==old and Nx.Que.QGi==groups and db.revision==rev)
   serverComplete={[12685]=true};db:ReadCompleted()
   assert(not db.completed[12685] and Nx.Que.ITQ==old)
   db.frame:Fire('OnUpdate',.016);assert(db.job and Nx.Que.ITQ==old)
   drain();assert(db.completed[12685] and db.revision==rev+1 and Nx.Que.ITQ~=old)
   assert(Nx.Que.CuQ[1].Q==Nx.Que.ITQ[783] and db.native[783]==Nx.Que.ITQ[783])
   assert(Nx.Que1[(783+7)*2-3]==Nx.Que.ITQ[783])
  """)
 def test_zone_context_once_and_same_zone_events_skip_rebuild(self):
  l=env();l.execute((ROOT/'Source/ElvUI_CarboniteRevisited/CharacterBridge.lua').read_bytes())
  l.execute(br"""
   db:ReadCompleted();drain();local original=db.GetPlayerZone;local calls=0
   db.GetPlayerZone=function(self)calls=calls+1;return original(self)end
   local offer=db.CanOffer;local eligibility=0
   db.CanOffer=function(...)eligibility=eligibility+1;return offer(...)end
   db.lastZone=-1;db:RefreshLocations();drain();assert(calls==1)
   assert(#MCR.QuestGivers:Candidates()>0 and #MCR.CharacterBridge:AvailableQuests()>0 and eligibility==0)
   local rev=db.revision;db:RefreshLocations();drain();assert(calls==2 and db.revision==rev)
  """)
 def test_bag_burst_has_fixed_window_and_one_watched_item_scan(self):
  l=env();l.execute(br"""
   db:ReadCompleted();drain();db.itemCounts={};local count=0;local reads=0
   for id in pairs(db.watchedItems)do db.itemCounts[id]=0;count=count+1 end
   assert(count==28);function GetItemCount()reads=reads+1;return 0 end
   for n=1,20 do db.frame:Fire('OnEvent','BAG_UPDATE')end
   assert(reads==0);local due=db.bagDue
   testTime=testTime+.2;db:BagChanged();assert(db.bagDue==due)
   testTime=testTime+.06;db.frame:Fire('OnUpdate',.016)
   assert(reads==28 and not db.refreshDue and not db.job)
   function GetItemCount()reads=reads+1;return 1 end
   local rev=db.revision;db:BagChanged();testTime=testTime+.3
   db.frame:Fire('OnUpdate',.016);drain();assert(reads==56 and db.revision==rev+1)
  """)
 def test_failure_retains_complete_snapshot_and_later_event_can_retry(self):
  l=env();l.execute(br"""
   db:ReadCompleted();drain();local old=Nx.Que.ITQ;local original=db.UpdateRecord
   db.UpdateRecord=function()error('fixture failure')end
   db.lastZone=-1;db:RefreshLocations();drain()
   assert(db.state=='error' and Nx.Que.ITQ==old)
   db.UpdateRecord=original;db:RefreshLocations();drain();assert(db.state=='ready' and Nx.Que.ITQ~=old)
  """)
 def test_profile_clock_bounds_each_slice_and_zone_replacement_commits_only_latest(self):
  l=env();l.execute(br"""
   db:ReadCompleted();drain();local revision=db.revision;Zone=10
   function db:GetPlayerZone()return Zone end
   local resumes=0;local resume=coroutine.resume
   coroutine.resume=function(...)resumes=resumes+1;return resume(...)end
   local clock=0;function debugprofilestop()clock=clock+.6;return clock end
   db:RefreshLocations();db.frame:Fire('OnUpdate',.016);assert(resumes==2 and db.job)
   Zone=20;db.frame:Fire('OnEvent','ZONE_CHANGED_NEW_AREA')
   assert(not db.job and db.revision==revision)
   debugprofilestop=nil;testTime=testTime+.3;drain()
   assert(db.revision==revision+1 and db.lastZone==20)
   revision=db.revision;Zone=21;db:RefreshLocations();db.frame:Fire('OnUpdate',.016)
   Zone=20;db.frame:Fire('OnEvent','ZONE_CHANGED_NEW_AREA');testTime=testTime+.3;drain()
   assert(db.revision==revision and db.lastZone==20)
  """)
 def test_early_completion_event_is_retained_and_bridge_guide_cache_follows_commit(self):
  l=env();l.execute((ROOT/'Source/ElvUI_CarboniteRevisited/CharacterBridge.lua').read_bytes())
  l.execute(br"""
   MCR.ready=false;serverComplete={};db.frame:Fire('OnEvent','QUEST_QUERY_COMPLETE')
   assert(db.completedDue and not db.completionReady)
   MCR.ready=true;drain();assert(db.completionReady)
   local B=MCR.CharacterBridge;local function has(rows,id)
    for _,r in ipairs(rows)do if r.id==id or r.questID==id then return true end end;return false
   end
   local rows=B:AvailableQuests();assert(has(rows,783))
   local guide=MCR.QuestGivers:Candidates();assert(has(guide,783))
   local notices=0;B:RegisterCallback('consumer',function(_,generation)
    notices=notices+1;assert(generation==db.revision and db.state=='ready')
   end)
   serverComplete={[783]=true};db:ReadCompleted();B:InvalidateQuests()
   rows=B:AvailableQuests();assert(has(rows,783))
   db.frame:Fire('OnUpdate',.016)
   assert(db.job and MCR.QuestGivers:Candidates()==guide and notices==0)
   drain();assert(notices==1 and not has(B:AvailableQuests(),783))
   assert(not has(MCR.QuestGivers:Candidates(),783))
   B:InvalidateQuests();local result,reason
   local read=coroutine.create(function()result,reason=B:AvailableQuests()end)
   assert(coroutine.resume(read)and coroutine.status(read)=='suspended')
   serverComplete={};db:ReadCompleted();drain()
   assert(coroutine.resume(read)and coroutine.status(read)=='dead')
   assert(result==nil and reason=='changed'and not B.availableCache)
  """)
if __name__=='__main__':unittest.main()
