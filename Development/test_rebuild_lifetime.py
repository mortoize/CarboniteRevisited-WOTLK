"""Eligibility input proof and private domain work, never old native publication."""
import unittest
from rebuild_fixture import game,plain
class RebuildLifetimeTests(unittest.TestCase):
 def test_identical_native_requirement_events_finish_and_scan_eligibility_once(self):
  v=game();v.execute(b'''local revision=db.revision;db:ScheduleRefresh(0,'requirements')
   Burst('requirements',120,30);DuringCommits=db.revision-revision;testTime=testTime+.3;Drain();Rows=B:AvailableQuests()
  ''')
  self.assertGreater(v.globals().DuringCommits,0);self.assertEqual(9092,v.globals().Counts.offers)
  old=game(True);old.execute(b'Rows=B:AvailableQuests()');self.assertEqual(plain(old.globals().Rows),plain(v.globals().Rows))

 def test_pending_requirements_progress_independently_of_real_zone_restarts(self):
  v=game();v.execute(b'''db.lastZone=-1;db:ScheduleRefresh(0,'requirements');Burst('zones',120)
   DuringOffers=Counts.offers;testTime=testTime+.3;Drain();Rows=B:AvailableQuests();SameZone=db.lastZone==db:GetPlayerZone()
  ''')
  self.assertGreater(v.globals().DuringOffers,0);self.assertEqual(9092,v.globals().Counts.offers);self.assertTrue(v.globals().SameZone)
  old=game(True);old.execute(b'Rows=B:AvailableQuests()');self.assertEqual(plain(old.globals().Rows),plain(v.globals().Rows))

 def test_real_item_spell_accepted_and_history_changes_recompute_complete_current_book(self):
  books=[]
  for reference in [True,False]:
   v=game(reference);v.execute(b'''db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016)
    ItemCounts[999002]=1;db:ScanBags();knownSpells[999001]=true;db:SpellsChanged();liveLog={783};db:QuestLogChanged()
    serverComplete={[12685]=true,[783]=true};db:ReadCompleted();testTime=testTime+.3;Drain()
    Result={rows=B:AvailableQuests(),completed=db.completed,accepted=db.accepted,phase=db.completed[12685],item=db.available[60000],spell=db.available[60001]}
   ''');books.append(plain(v.globals().Result))
  self.assertEqual(*books);self.assertTrue(books[1]['item']);self.assertTrue(books[1]['spell']);self.assertTrue(books[1]['phase'])

 def test_actual_native_poi_insert_survives_atomic_restart_and_all_three_indexes(self):
  v=game();v.execute(b'''db:ScheduleRefresh(0,'locations');db:StartRefresh()
   for i=1,20 do db:StepRefresh();if not db.job then break end end
   InsertNativePOI();ItemCounts[999002]=1;db:ScanBags();testTime=testTime+.3;Drain()
   local q=Nx.Que.ITQ[65000];Same=q and Nx.Que.ITQ[-65000]==q and Nx.Que1[(65000+7)*2-3]==q
  ''')
  self.assertTrue(v.globals().Same);self.assertTrue(v.globals().db.available[60000])

 def test_public_manual_schedule_and_rebuild_force_new_eligibility(self):
  for operation in ['schedule','rebuild']:
   v=game();v.globals().Operation=operation.encode();v.execute(b'''db:ScheduleRefresh(0,'requirements');Drain();local before=Counts.offers
    if Operation=='schedule'then db:ScheduleRefresh(0,'requirements')else db:RebuildGivers()end
    Drain();Extra=Counts.offers-before
   ''');self.assertEqual(9092,v.globals().Extra)

 def test_unknown_schedule_wrapper_keeps_original_event_arguments_and_scope_error(self):
  v=game();v.execute(b'''local native=db.ScheduleRefresh;Calls=0;Args=-1
   db.ScheduleRefresh=function(self,...)Calls=Calls+1;Args=select('#',...);return native(self,...)end
   db.frame:Fire('OnEvent','UPDATE_FACTION');FirstArgs=Args;db.ScheduleRefresh=native;testTime=testTime+.3;Drain()
   local marker={};db.ScheduleRefresh=function()error(marker,0)end
   OK,Err=pcall(db.frame.Fire,db.frame,'OnEvent','UPDATE_FACTION');SameError=Err==marker
   db.ScheduleRefresh=native;local before=Counts.offers;db:ScheduleRefresh(0,'requirements');Drain();Extra=Counts.offers-before
  ''')
  self.assertEqual(0,v.globals().FirstArgs);self.assertEqual(1,v.globals().Calls)
  self.assertFalse(v.globals().OK);self.assertTrue(v.globals().SameError);self.assertEqual(9092,v.globals().Extra)

 def test_unknown_schedule_wrapper_preserves_public_coroutine_yield_boundary(self):
  for reference in [True,False]:
   v=game(reference);v.execute(b'''local native=db.ScheduleRefresh
    db.ScheduleRefresh=function(self,...)coroutine.yield('wrapper');return native(self,...)end
    local reader=coroutine.create(function()db:RefreshLocations()end)
    OK,Value=coroutine.resume(reader);Waiting=coroutine.status(reader)=='suspended'
    EndOK=coroutine.resume(reader);Ended=coroutine.status(reader)=='dead';db.ScheduleRefresh=native;Drain()
   ''')
   self.assertTrue(v.globals().OK);self.assertEqual(b'wrapper',v.globals().Value);self.assertTrue(v.globals().Waiting)
   self.assertTrue(v.globals().EndOK);self.assertTrue(v.globals().Ended)

 def test_unknown_can_offer_wrapper_uses_original_worker_and_preserves_rows(self):
  books=[]
  for reference in [True,False]:
   v=game(reference);v.execute(b'''local native=db.CanOffer;Calls=0
    db.CanOffer=function(...)Calls=Calls+1;return native(...)end
    db:ScheduleRefresh(0,'requirements');Burst('requirements',60);testTime=testTime+.3;Drain();Rows=B:AvailableQuests()
   ''');books.append(plain(v.globals().Rows));self.assertGreater(v.globals().Calls,9092)
  self.assertEqual(*books)

 def test_protected_context_and_oversize_input_use_legacy_worker_without_stale_reuse(self):
  for case in ['protected','oversize']:
   books=[]
   for reference in [True,False]:
    v=game(reference);v.globals().Case=case.encode();v.execute(b'''local native=db.ReadPlayerContext
     db.ReadPlayerContext=function(self)local c=native(self)
      if Case=='protected'then setmetatable(c.skills,{__metatable=false})else for i=1,33000 do c.skills[100000+i]=0 end end;return c end
     db:ScheduleRefresh(0,'requirements');Burst('requirements',36);testTime=testTime+.3;Drain();Rows=B:AvailableQuests()
    ''');books.append(plain(v.globals().Rows));self.assertGreater(v.globals().Counts.offers,9092)
   self.assertEqual(*books)

 def test_protected_false_dynamic_skill_reads_keep_original_native_location_order(self):
  books=[]
  for reference in [True,False]:
   v=game(reference);v.execute(b'''local native=db.ReadPlayerContext;FirstSkillUpdates=nil
    db.ReadPlayerContext=function(self)local c=native(self)
     c.skills=setmetatable({},{__metatable=false,__index=function()
      if FirstSkillUpdates==nil then FirstSkillUpdates=Counts.updates end;return 0 end});return c end
    db.lastZone=-1;db:ScheduleRefresh(0,'requirements');Drain();Rows=B:AvailableQuests()
   ''');books.append((v.globals().FirstSkillUpdates,plain(v.globals().Rows)))
  self.assertGreater(books[0][0],0);self.assertEqual(*books)

 def test_direct_native_read_observer_cannot_be_rolled_back_by_an_older_running_job(self):
  for case in ['accepted','context']:
   with self.subTest(observer=case):
    v=game();v.globals().Case=case.encode();v.execute(b'''db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016)
     if Case=='accepted'then liveLog={783};db:ReadAccepted()
     else function UnitLevel()return 1 end;db:ReadPlayerContext()end
     testTime=testTime+.3;Drain();Rows=B:AvailableQuests();Level=db.context.level;Accepted=db.accepted[783]or false
    ''')
    if case=='accepted':
     self.assertTrue(v.globals().Accepted);self.assertFalse(any(row['id']==783 for row in plain(v.globals().Rows).values()))
    else:
     self.assertEqual(1,v.globals().Level)
     old=game(True);old.execute(b'function UnitLevel()return 1 end;db:ScheduleRefresh(0,"requirements");Drain();Rows=B:AvailableQuests()')
     self.assertEqual(plain(old.globals().Rows),plain(v.globals().Rows))

 def test_equal_direct_observers_keep_the_same_current_main_and_eligibility_progress(self):
  v=game();v.execute(b'''db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016)
   local job=db.job;db:ReadAccepted();db:ReadPlayerContext();Same=job==db.job
   Drain();Offers=Counts.offers
  ''')
  self.assertTrue(v.globals().Same);self.assertEqual(9092,v.globals().Offers)

 def test_can_offer_owner_change_during_partial_work_cannot_publish_mixed_eligibility(self):
  v=game();v.execute(b'''db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016)
   db.CanOffer=function()return false end;Drain();Rows=B:AvailableQuests()
  ''')
  self.assertEqual({},plain(v.globals().Rows))

 def test_shared_resume_budget_and_soft_clock_apply_to_both_worker_threads(self):
  v=game();v.execute(b'''local resume=coroutine.resume;Resumes=0
   coroutine.resume=function(...)Resumes=Resumes+1;return resume(...)end
   db.lastZone=-1;db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016);First=Resumes
   local clock=0;function debugprofilestop()clock=clock+.6;return clock end
   Resumes=0;db.frame:Fire('OnUpdate',.016);Second=Resumes;debugprofilestop=nil;Drain()
  ''')
  self.assertEqual(512,v.globals().First);self.assertEqual(2,v.globals().Second)

 def test_cancelled_native_job_collects_while_eligibility_progress_is_retained(self):
  v=game();v.execute(b'''db.lastZone=-1;db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016)
   local job=db.job;HadEligibility=job.eligibility~=nil
   Weak=setmetatable({job=job,thread=job.thread,work=job.work},{__mode='v'});job=nil
   db.frame:Fire('OnEvent','ZONE_CHANGED');collectgarbage('collect');collectgarbage('collect')
   MainGone=Weak.job==nil and Weak.thread==nil;testTime=testTime+.3;Drain();collectgarbage('collect');collectgarbage('collect')
  ''')
  self.assertTrue(v.globals().HadEligibility);self.assertTrue(v.globals().MainGone);self.assertEqual({},plain(v.globals().Weak))

 def test_manual_force_discards_retained_worker_and_frozen_input_graph(self):
  v=game();v.execute(b'''db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016)
   local e=db.job.eligibility;HadEligibility=e~=nil
   Weak=setmetatable(e and {worker=e,thread=e.thread,input=e.input}or {},{__mode='v'});e=nil
   db:ScheduleRefresh(0,'requirements');collectgarbage('collect');collectgarbage('collect')
  ''')
  self.assertTrue(v.globals().HadEligibility);self.assertEqual({},plain(v.globals().Weak))

 def test_completed_eligibility_thread_collects_while_cached_worker_and_rows_survive(self):
  v=game();v.execute(b'''db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016)
   SavedWorker=db.job.eligibility;HadWorker=SavedWorker~=nil
   Weak=setmetatable({thread=SavedWorker and SavedWorker.thread},{__mode='v'})
   Drain();Rows=B:AvailableQuests();collectgarbage('collect');collectgarbage('collect')
  ''')
  self.assertTrue(v.globals().HadWorker);self.assertEqual({},plain(v.globals().Weak))
  self.assertTrue(v.globals().SavedWorker.done);self.assertGreater(len(plain(v.globals().Rows)),0)

 def test_frozen_proof_detects_in_place_public_history_changes_before_native_restart(self):
  books=[]
  for reference in [True,False]:
   v=game(reference);v.execute(b'''db:ScheduleRefresh(0,'requirements');Drain()
    db.completed[783]=true;db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain()
    Rows=B:AvailableQuests()
   ''');books.append(plain(v.globals().Rows))
  self.assertEqual(*books);self.assertFalse(any(row['id']==783 for row in books[1].values()))

 def test_eligibility_error_keeps_native_snapshot_forwards_one_original_object_and_recovers(self):
  v=game();v.execute(b'''local old=Nx.Que.ITQ;local marker={};local band=bit.band;Errors=0
   function geterrorhandler()return function(err)Errors=Errors+1;SameError=err==marker end end
   local failing=true;bit.band=function(a,b)if failing then error(marker,0)end;return band(a,b)end
   db:ScheduleRefresh(0,'requirements');Drain()
   Failed=db.state=='error'and Nx.Que.ITQ==old;failing=false
   db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain();Rows=B:AvailableQuests()
  ''')
  self.assertTrue(v.globals().Failed);self.assertEqual(1,v.globals().Errors);self.assertTrue(v.globals().SameError)
  old=game(True);old.execute(b'Rows=B:AvailableQuests()');self.assertEqual(plain(old.globals().Rows),plain(v.globals().Rows))

 def test_actual_log_binding_during_pending_work_keeps_native_current_quest_references(self):
  books=[]
  for reference in [True,False]:
   v=game(reference);v.execute(b'''liveLog={783};db:QuestLogChanged();testTime=testTime+.3;Drain()
    Nx.Que.CuQ={{QId=783,Q=db.native[783]}}
    db.lastZone=-1;db:RefreshLocations();db.frame:Fire('OnUpdate',.016)
    local row=records[783];local objective=row.o[1]
    function GetNumQuestLeaderBoards()return 1 end
    function GetQuestLogLeaderBoard()return objective and objective.t or 'Quest objective',objective and objective.k or 'object',false end
    MCR.CharacterBridge:QuestTarget(783);testTime=testTime+.3;Drain()
    Result={rows=B:AvailableQuests(),wire={}}
    for i=1,(db.native[783].MCRObjectiveCount or 0)+3 do Result.wire[i]=db.native[783][i]end
    Same=Nx.Que.CuQ[1].Q==Nx.Que.ITQ[783]and db.native[783]==Nx.Que.ITQ[783]and Nx.Que1[(783+7)*2-3]==Nx.Que.ITQ[783]
   ''');result=plain(v.globals().Result)
   result['wire']={str(k):value.hex()for k,value in v.globals().Result[b'wire'].items()}
   books.append(result);self.assertTrue(v.globals().Same)
  self.assertEqual(*books)

 def test_each_eligibility_input_field_invalidates_independently_of_other_domains(self):
  cases={
   'item':(b'',b'ItemCounts[999002]=1;db:ScanBags()'),
   'spell':(b'',b'knownSpells[999001]=true'),
   'accepted':(b'',b'liveLog={783}'),
   'completed':(b'',b'db.pendingCompleted={[783]=true}'),
   'readiness':(b'',b'db.completionReady=false'),
   'level':(b'',b'function UnitLevel()return 1 end'),
   'race':(b'row.r[keys.requiredRaces]=2',b"function UnitRace()return 'Orc','Orc'end"),
   'class':(b'row.r[keys.requiredClasses]=1',b"function UnitClass()return 'Warrior','WARRIOR'end"),
   'skill':(b'row.r[keys.requiredSkill]={164,1}',b"function GetNumSkillLines()return 1 end;function GetSkillLineInfo()return '2018',false,nil,450 end"),
   'reputation':(b'row.r[keys.requiredMinRep]={1106,1}',b"function GetNumFactions()return 1 end;function GetFactionInfo()return 'Argent Crusade',nil,nil,nil,nil,42000 end"),
  }
  for case,(requirement,change)in cases.items():
   with self.subTest(field=case):
    extra=b''
    if requirement:
     extra=b'''local source=MCR.QuestieRecords[783];local row={};for k,v in pairs(source)do row[k]=v end
      row.r={};for k,v in pairs(source.r)do row.r[k]=v end;local keys=MCR.QuestieKeys
      row.r[keys.name]='Input Witness';MCR.QuestieRecords[60002]=row;'''+requirement
    books=[]
    for reference in [True,False]:
     v=game(reference,extra);v.execute(b'''Before={available=Copy(db.available),offerable=Copy(db.offerable),ready=db.completionReady}
      db:ScheduleRefresh(0,'requirements');Drain()''')
     v.execute(change);v.execute(b'''db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain()
      After={available=db.available,offerable=db.offerable,ready=db.completionReady}''')
     before,after=plain(v.globals().Before),plain(v.globals().After)
     self.assertNotEqual(before,after);books.append(after)
    self.assertEqual(*books)

if __name__=='__main__':unittest.main()
