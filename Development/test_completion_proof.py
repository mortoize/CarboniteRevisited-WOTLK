"""Flat native completed proof: exact values, ownership and real first callback."""
import unittest
from rebuild_fixture import game,plain
OLD='quest_provider_s50_before.lua'
class CompletionProofTests(unittest.TestCase):
 def test_full_native_history_preserves_complete_current_maps_and_publication_copy(self):
  books=[]
  for reference in [OLD,False]:
   v=game(reference);v.execute(b'''serverComplete={};for id in pairs(records)do serverComplete[id]=true end
    local old=db.completed;db:ReadCompleted();Drain()
    Result={completed=db.completed,available=db.available,offerable=db.offerable,rows=B:AvailableQuests(),ready=db.completionReady}
    NewCopy=db.completed~=old and db.completed~=serverComplete
   ''');books.append(plain(v.globals().Result));self.assertTrue(v.globals().NewCopy)
  self.assertEqual(*books)

 def test_same_size_history_key_swap_recomputes_complete_fresh_eligibility(self):
  books=[]
  for reference in [OLD,False]:
   v=game(reference);v.execute(b'''db.completed={[783]=true};db:ScheduleRefresh(0,'requirements');Drain();Before=B:AvailableQuests()
    db.completed[783]=nil;db.completed[999999]=true;db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain()
    After=B:AvailableQuests()
   ''');self.assertFalse(v.eval(b'Has(Before,783)'));self.assertTrue(v.eval(b'Has(After,783)'));books.append(plain(v.globals().After))
  self.assertEqual(*books)

 def test_false_to_true_value_change_with_unchanged_keys_is_not_treated_as_equal(self):
  books=[]
  for reference in [OLD,False]:
   v=game(reference);v.execute(b'''db.completed={[783]=false};db:ScheduleRefresh(0,'requirements');Drain();Before=B:AvailableQuests()
    db.completed[783]=true;db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain();After=B:AvailableQuests()
   ''');self.assertTrue(v.eval(b'Has(Before,783)'));self.assertFalse(v.eval(b'Has(After,783)'));books.append(plain(v.globals().After))
  self.assertEqual(*books)

 def test_added_false_history_entry_is_distinct_from_absent_and_removes_no_rows(self):
  v=game();v.execute(b'''db:ScheduleRefresh(0,'requirements');Drain();local before=Counts.offers;Before=B:AvailableQuests()
   db.completed[999999]=false;db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain();After=B:AvailableQuests()
   Extra=Counts.offers-before;HasFalse=db.completed[999999]==false
   before=Counts.offers;db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain();Again=Counts.offers-before
  ''')
  self.assertEqual(9092,v.globals().Extra);self.assertTrue(v.globals().HasFalse)
  self.assertEqual(0,v.globals().Again)
  self.assertEqual(plain(v.globals().Before),plain(v.globals().After))

 def test_sparse_numeric_ids_and_false_values_preserve_exact_snapshot_and_reuse(self):
  books=[]
  for reference in [OLD,False]:
   v=game(reference);v.execute(b'''db.completed={[783]=false,[12685]=true,[900001]=true,[123456789]=false}
    db:ScheduleRefresh(0,'requirements');Drain();local before=Counts.offers
    db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain();Extra=Counts.offers-before
    Result={completed=db.completed,available=db.available,offerable=db.offerable,rows=B:AvailableQuests()}
   ''');books.append(plain(v.globals().Result));self.assertEqual(0,v.globals().Extra)
  self.assertEqual(*books)

 def test_non_native_history_values_and_keys_keep_complete_legacy_results(self):
  for case in ['nested','number','string_key','protected','oversize']:
   with self.subTest(history=case):
    books=[]
    for reference in [OLD,False]:
     v=game(reference);v.globals().Case=case.encode();v.execute(b'''db.completed={}
      if Case=='nested'then db.completed[999999]={opaque=true}
      elseif Case=='number'then db.completed[783]=1
      elseif Case=='string_key'then db.completed.opaque=true
      elseif Case=='protected'then setmetatable(db.completed,{__metatable=false})
      elseif Case=='oversize'then for i=1,33000 do db.completed[100000+i]=true end end
      db:ScheduleRefresh(0,'requirements');Drain();db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain()
      Result={available=db.available,offerable=db.offerable,rows=B:AvailableQuests(),ready=db.completionReady}
     ''');books.append(plain(v.globals().Result))
    self.assertEqual(*books)

 def test_private_completed_proof_collects_after_manual_force_while_public_history_survives(self):
  v=game();v.execute(b'''db.completed={[783]=true};db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016)
   local e=db.job.eligibility;HadWorker=e~=nil
   Weak=setmetatable({proof=e and(e.completed or e.input.completed)},{__mode='v'});e=nil
   Drain();Rows=B:AvailableQuests();db:ScheduleRefresh(0,'requirements');collectgarbage('collect');collectgarbage('collect')
   PublicStillPresent=db.completed[783]==true
  ''')
  self.assertTrue(v.globals().HadWorker);self.assertTrue(v.globals().PublicStillPresent);self.assertEqual({},plain(v.globals().Weak))

 def test_removing_history_entry_changes_cardinality_and_restores_available_quest(self):
  v=game();v.execute(b'''db.completed={[783]=true};db:ScheduleRefresh(0,'requirements');Drain();Before=B:AvailableQuests()
   db.completed[783]=nil;db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3;Drain();After=B:AvailableQuests()
  ''')
  self.assertFalse(v.eval(b'Has(Before,783)'));self.assertTrue(v.eval(b'Has(After,783)'))

 def test_unknown_history_graphs_are_not_retained_as_scalar_proofs_after_public_replacement(self):
  for case in ['value','key']:
   with self.subTest(graph=case):
    for reference in [OLD,False]:
     v=game(reference);v.globals().Case=case.encode();v.execute(b'''local marker={leaf={opaque=true}}
      db.completed={};if Case=='value'then db.completed[999999]=marker else db.completed[marker]=true end
      Weak=setmetatable({graph=marker},{__mode='v'});marker=nil
      db:ScheduleRefresh(0,'requirements');Drain();db.completed={};collectgarbage('collect');collectgarbage('collect')
     ''');self.assertEqual({},plain(v.globals().Weak))

 def test_history_nodes_count_toward_the_same_whole_input_budget(self):
  for reference in [OLD,False]:
   v=game(reference);v.execute(b'''db.completed={};for i=1,32768 do db.completed[100000+i]=true end
    db.lastZone=-1;db:ScheduleRefresh(0,'requirements');db.frame:Fire('OnUpdate',.016)
    FirstOffers=Counts.offers;FirstUpdates=Counts.updates;Drain()
   ''')
   self.assertEqual(0,v.globals().FirstOffers);self.assertGreater(v.globals().FirstUpdates,0)

 def test_full_history_first_callback_uses_less_instruction_work_than_recursive_proof(self):
  work=[]
  for reference in [OLD,False]:
   v=game(reference);v.execute(b'''for i=1,20 do local n,f=debug.getupvalue(coroutine.create,i);if n=='create'then coroutine.create=f;break end end
    serverComplete={};for id in pairs(records)do serverComplete[id]=true end;db:ReadCompleted();Drain()
    db:ScheduleRefresh(0,'requirements');Instructions=0
    debug.sethook(function()Instructions=Instructions+100 end,'',100)
    db.frame:Fire('OnUpdate',.016);debug.sethook();Rows=nil;Drain();Rows=B:AvailableQuests()
   ''');work.append(v.globals().Instructions)
  self.assertGreater(work[0],100000);self.assertLess(work[1],work[0]*.85)

 def test_warm_full_history_refresh_does_not_allocate_an_unused_second_history_map(self):
  allocated=[];books=[]
  for reference in [OLD,False]:
   v=game(reference);v.execute(b'''for i=1,20 do local n,f=debug.getupvalue(coroutine.create,i);if n=='create'then coroutine.create=f;break end end
    serverComplete={};for id in pairs(records)do serverComplete[id]=true end;db:ReadCompleted();Drain()
    db.frame:Fire('OnEvent','UPDATE_FACTION');testTime=testTime+.3
    collectgarbage('collect');local initial=collectgarbage('count');collectgarbage('stop')
    -- Compare the same completed/context capture, before any giver resumes.
    -- S53 batches skipped rows: one whole callback now performs more native
    -- work, whose allocations are measured separately in whole-chain profiles.
    db:StartRefresh();Allocated=collectgarbage('count')-initial;collectgarbage('restart');Drain();Rows=B:AvailableQuests()
   ''');allocated.append(v.globals().Allocated);books.append(plain(v.globals().Rows))
  self.assertEqual(*books);self.assertGreater(allocated[0],100);self.assertLessEqual(allocated[1],allocated[0]*1.1+2)

 def test_oversize_history_does_not_retain_an_extra_private_map_during_legacy_work(self):
  retained=[]
  for reference in [OLD,False]:
   v=game(reference);v.execute(b'''db.completed={};for i=1,100000 do db.completed[100000+i]=true end
    db.lastZone=-1;db:ScheduleRefresh(0,'requirements');collectgarbage('collect');local initial=collectgarbage('count')
    db.frame:Fire('OnUpdate',.016);collectgarbage('collect');Retained=collectgarbage('count')-initial
   ''');retained.append(v.globals().Retained)
  self.assertGreater(retained[0],1000);self.assertLessEqual(retained[1],retained[0]*1.1+8)

if __name__=='__main__':unittest.main()
