"""Current published quest input through real giver rows, Guide UI and NPC route."""
import unittest
from giver_fixture import game,plain
class GiverChainTests(unittest.TestCase):
 def test_direct_accepted_mask_updates_giver_rows_without_a_database_publication(self):
  v=game();v.execute(b'''Before=MCR.QuestGivers:Candidates();ID=Before[1].questID;local revision=db.revision
   liveLog={ID};db:ReadAccepted();After=MCR.QuestGivers:Candidates();SameRevision=db.revision==revision
  ''')
  self.assertTrue(v.globals().SameRevision);self.assertTrue(v.eval(b'HasQuest(Before,ID)'));self.assertFalse(v.eval(b'HasQuest(After,ID)'))

 def test_actual_guide_update_hook_refreshes_complete_visible_book_after_accepted_read(self):
  v=game();v.execute(b'''Guide:Upd();ID=Guide.MCRGuideRows[1].questID;Before=GuideBook()
   liveLog={ID};db:ReadAccepted();StepGuide(40);After=GuideBook()
  ''')
  self.assertTrue(v.eval(b'HasQuest(Before.rows,ID)'));self.assertFalse(v.eval(b'HasQuest(After.rows,ID)'))
  old=game(True);old.globals().ID=v.globals().ID;old.execute(b'''Guide:Upd();liveLog={ID};db:ReadAccepted()
   MCR.QuestGivers.revision=nil;Guide.MCRGuideCache=nil;Guide:Upd();Expected=GuideBook()
  ''')
  self.assertEqual(plain(old.globals().Expected),plain(v.globals().After))

 def test_changed_accepted_input_aborts_actual_async_npc_navigation_without_replacing_destination(self):
  v=game();v.execute(b'''Guide:Upd();ID=Guide.MCRGuideRows[1].questID
   local target={MaI=2,TMX=42,TMY=60,TaN1='Previous'};player.Tar={target}
   MCR.Guide:Navigate(Guide);Started=Guide.MCRGuideJob~=nil
   liveLog={ID};db:ReadAccepted();StepGuide(300)
   Unchanged=player.Tar[1]==target and #player.Tar==1;SetCalls=player.setCalls or 0
  ''')
  self.assertTrue(v.globals().Started);self.assertTrue(v.globals().Unchanged);self.assertEqual(0,v.globals().SetCalls)
  self.assertIsNone(v.globals().Guide.MCRGuideJob)

 def test_equal_native_accepted_reads_keep_bridge_and_guide_warm_cache_without_new_query(self):
  v=game();v.execute(b'''Guide:Upd();Before=Guide.MCRGuideBuilds;First=B:AvailableQuests();local visits=Visits
   for i=1,5 do db:ReadAccepted();Guide:Upd();B:AvailableQuests()end
   Builds=Guide.MCRGuideBuilds-Before;ExtraVisits=Visits-visits;SameBridge=First==B:AvailableQuests()
  ''')
  self.assertEqual(0,v.globals().Builds);self.assertEqual(0,v.globals().ExtraVisits);self.assertTrue(v.globals().SameBridge)

 def test_unchanged_guide_book_and_native_navigation_match_complete_original_behavior(self):
  books=[]
  for reference in [True,False]:
   v=game(reference);v.execute(b'''Guide:Upd();Before=GuideBook();MCR.Guide:Navigate(Guide);StepGuide(300)
    Result={before=Before,after=GuideBook(),targets=player.Tar,setCalls=player.setCalls,goCalls=player.goCalls}
   ''');books.append(plain(v.globals().Result))
  self.assertEqual(*books);self.assertEqual(1,books[1]['setCalls']);self.assertEqual(1,books[1]['goCalls'])

 def test_manual_giver_and_guide_cache_reset_still_forces_complete_fresh_book(self):
  v=game();v.execute(b'''Guide:Upd();Before=GuideBook();local rows=MCR.QuestGivers.rows
   MCR.QuestGivers.revision=nil;Guide.MCRGuideCache=nil;Guide:Upd();After=GuideBook();New=MCR.QuestGivers.rows~=rows
  ''')
  self.assertTrue(v.globals().New);self.assertEqual(plain(v.globals().Before),plain(v.globals().After))

 def test_missing_history_ready_and_database_recover_without_certifying_empty_input(self):
  for case in ['history','ready','database']:
   with self.subTest(absence=case):
    v=game();v.globals().Case=case.encode();v.execute(b'''Guide:Upd();Before=GuideBook();local native=MCR.Database
     if Case=='history'then db.completionReady=false elseif Case=='ready'then MCR.ready=false else MCR.Database=nil end
     Missing=MCR.QuestGivers:Candidates();NoToken=MCR.QuestGivers:InputToken()==nil
     db.completionReady=true;MCR.ready=true;MCR.Database=native;Guide:Upd();After=GuideBook()
    ''')
    self.assertEqual({},plain(v.globals().Missing));self.assertTrue(v.globals().NoToken)
    self.assertEqual(plain(v.globals().Before),plain(v.globals().After))

 def test_withdrawn_future_or_protected_producer_proof_keeps_legacy_query_and_recovers(self):
  for case in ['missing','future','protected']:
   with self.subTest(capability=case):
    v=game();v.globals().Case=case.encode();v.execute(b'''Guide:Upd();Before=GuideBook();local proof=db.availabilityInput
     if Case=='missing'then db.availabilityInput=nil elseif Case=='future'then proof.abi=2 else setmetatable(proof,{__metatable=false})end
     NoToken=MCR.QuestGivers:InputToken()==nil;Guide:Upd();During=GuideBook()
     db.availabilityInput=proof;proof.abi=1;if Case=='protected'then debug.setmetatable(proof,nil)end
     Guide:Upd();After=GuideBook()
    ''')
    self.assertTrue(v.globals().NoToken);self.assertEqual(plain(v.globals().Before),plain(v.globals().During))
    self.assertEqual(plain(v.globals().Before),plain(v.globals().After))

 def test_published_available_replacement_with_same_revision_changes_complete_rows(self):
  v=game();v.execute(b'''Guide:Upd();ID=Guide.MCRGuideRows[1].questID;local revision=db.revision
   db.available=Copy(db.available);db.available[ID]=nil
   local proof={};for k,value in pairs(db.availabilityInput)do proof[k]=value end;proof.available=db.available;db.availabilityInput=proof
   StepGuide(40);After=GuideBook();SameRevision=db.revision==revision
  ''')
  self.assertTrue(v.globals().SameRevision);self.assertFalse(v.eval(b'HasQuest(After.rows,ID)'))

 def test_database_handover_with_same_revision_cannot_reuse_old_visible_rows(self):
  owner=game();owner.execute(b'''Before=MCR.QuestGivers:Candidates()
   local replacement={};for k,value in pairs(db)do replacement[k]=value end
   MCR.Database=replacement;db=replacement;After=MCR.QuestGivers:Candidates();FreshOwner=Before~=After
  ''')
  self.assertTrue(owner.globals().FreshOwner);self.assertEqual(plain(owner.globals().Before),plain(owner.globals().After))
  v=game();v.execute(b'''Guide:Upd();ID=Guide.MCRGuideRows[1].questID
   local replacement={};for k,value in pairs(db)do replacement[k]=value end
   replacement.available=Copy(db.available);replacement.available[ID]=nil
   local proof={};for k,value in pairs(db.availabilityInput)do proof[k]=value end;proof.available=replacement.available
   replacement.availabilityInput=proof;MCR.Database=replacement;db=replacement;StepGuide(40);After=GuideBook()
  ''')
  self.assertFalse(v.eval(b'HasQuest(After.rows,ID)'))

 def test_decoder_wrapper_falls_back_to_real_reads_instead_of_cached_certification(self):
  v=game();v.execute(b'''Guide:Upd();Before=GuideBook();local native=Nx.Que.UnO;DecodeCalls=0
   Nx.Que.UnO=function(...)DecodeCalls=DecodeCalls+1;return native(...)end
   NoToken=MCR.QuestGivers:InputToken()==nil;Guide:Upd();local first=DecodeCalls;Guide:Upd();Extra=DecodeCalls-first;After=GuideBook()
   Nx.Que.UnO=native;Recovered=MCR.QuestGivers:InputToken()~=nil
  ''')
  self.assertTrue(v.globals().NoToken);self.assertGreater(v.globals().Extra,0);self.assertTrue(v.globals().Recovered)
  self.assertEqual(plain(v.globals().Before),plain(v.globals().After))

 def test_decoder_error_forwards_original_object_and_complete_query_recovers(self):
  v=game();v.execute(b'''Before=MCR.QuestGivers:Candidates();local native=Nx.Que.UnO;local marker={}
   Nx.Que.UnO=function()error(marker,0)end;OK,Err=pcall(MCR.QuestGivers.Candidates,MCR.QuestGivers);SameError=Err==marker
   Nx.Que.UnO=native;After=MCR.QuestGivers:Candidates()
  ''')
  self.assertFalse(v.globals().OK);self.assertTrue(v.globals().SameError)
  self.assertEqual(plain(v.globals().Before),plain(v.globals().After))

 def test_phase_and_metadata_root_changes_rebuild_exact_current_giver_book(self):
  for case in ['phase','locations','maps','keys']:
   with self.subTest(input=case):
    v=game();v.globals().Case=case.encode();v.execute(b'''Guide:Upd();local builds=MCR.QuestGivers.builds
     if Case=='phase'then db.completed[12685]=not db.completed[12685]
     elseif Case=='locations'then local t={};for k,value in pairs(MCR.QuestGiverLocations)do t[k]=value end;MCR.QuestGiverLocations=t
     elseif Case=='maps'then local t={};for k,value in pairs(Nx.Map.MWI)do t[k]=value end;Nx.Map.MWI=t;player.MWI=t
     elseif Case=='keys'then local t={};for k,value in pairs(MCR.QuestieKeys)do t[k]=value end;MCR.QuestieKeys=t
      local proof={};for k,value in pairs(db.availabilityInput)do proof[k]=value end;proof.keys=t;db.availabilityInput=proof end
     StepGuide(40);After=GuideBook();Builds=MCR.QuestGivers.builds-builds
     MCR.QuestGivers.revision=nil;Guide.MCRGuideCache=nil;Guide:Upd();Fresh=GuideBook()
    ''')
    self.assertGreater(v.globals().Builds,0);self.assertEqual(plain(v.globals().After),plain(v.globals().Fresh))

 def test_old_input_token_collects_after_changed_mask_even_before_rows_rebuilt(self):
  v=game();v.execute(b'''Guide:Upd();local token=MCR.QuestGivers:InputToken()
   Weak=setmetatable({input=token},{__mode='v'});token=nil
   liveLog={Guide.MCRGuideRows[1].questID};db:ReadAccepted();MCR.QuestGivers:InputToken()
   collectgarbage('collect');collectgarbage('collect')
  ''')
  self.assertEqual({},plain(v.globals().Weak))

 def test_context_and_compute_owner_changes_abort_pending_npc_navigation(self):
  for case in ['context','method','history','database']:
   with self.subTest(change=case):
    v=game();v.globals().Case=case.encode();v.execute(b'''Guide:Upd();local target={MaI=2,TMX=42,TMY=60,TaN1='Previous'};player.Tar={target}
     MCR.Guide:Navigate(Guide);Started=Guide.MCRGuideJob~=nil
     if Case=='context'then function UnitLevel()return 1 end;db:ReadPlayerContext()
     elseif Case=='method'then db.CanOffer=function()return false end
     elseif Case=='history'then db.completionReady=false
     elseif Case=='database'then local t={};for k,value in pairs(db)do t[k]=value end;MCR.Database=t end
     StepGuide(300);Unchanged=player.Tar[1]==target and #player.Tar==1;SetCalls=player.setCalls or 0
    ''')
    self.assertTrue(v.globals().Started);self.assertTrue(v.globals().Unchanged);self.assertEqual(0,v.globals().SetCalls)

 def test_last_native_candidate_checkpoint_detects_reentrant_world_input_before_waypoint_commit(self):
  v=game();v.execute(b'''Guide:Upd();local chosen
   for _,row in ipairs(Guide.MCRGuideRows)do if row.mapID==2 then chosen=row;break end end;assert(chosen)
   Guide.MCRGuideRows={};for i=1,101 do Guide.MCRGuideRows[i]=chosen end
   local target={MaI=2,TMX=42,TMY=60,TaN1='Previous'};player.Tar={target};local native=player.GWP
   player.GWP=function(self,...)
    local job=Guide.MCRGuideJob
    if job and job.work>=100 and not Changed then
     local replacement={};for k,value in pairs(Nx.Map.MWI)do replacement[k]=value end
     Nx.Map.MWI=replacement;player.MWI=replacement;Changed=true
    end
    return native(self,...)
   end
   MCR.Guide:Navigate(Guide);StepGuide(300);Unchanged=player.Tar[1]==target and #player.Tar==1;SetCalls=player.setCalls or 0
  ''')
  self.assertTrue(v.globals().Changed);self.assertTrue(v.globals().Unchanged);self.assertEqual(0,v.globals().SetCalls)

 def test_native_accepted_log_reads_remain_even_when_both_view_caches_hit(self):
  v=game();v.execute(b'''liveLog={783};db:ReadAccepted();Guide:Upd();local native=GetQuestLogTitle;Reads=0
   GetQuestLogTitle=function(...)Reads=Reads+1;return native(...)end
   for i=1,5 do db:ReadAccepted();Guide:Upd()end
  ''')
  self.assertEqual(5,v.globals().Reads)

 def test_original_manual_hide_cancels_and_releases_navigation_job_graph(self):
  v=game();v.execute(b'''Guide:Upd();MCR.Guide:Navigate(Guide);local job=Guide.MCRGuideJob;Started=job~=nil
   Weak=setmetatable({job=job,thread=job and job.thread,candidates=job and job.candidates},{__mode='v'});job=nil
   Guide.Win1.Frm:Fire('OnHide');collectgarbage('collect');collectgarbage('collect')
  ''')
  self.assertTrue(v.globals().Started);self.assertEqual({},plain(v.globals().Weak))

 def test_finished_superseded_guide_step_cannot_erase_or_complete_newer_job(self):
  v=game();v.execute(b'''New={thread=coroutine.create(function()coroutine.yield()end)}
   local old={thread=coroutine.create(function()Guide.MCRGuideJob=New;Guide.MCRGuideStatus='new job';return {state='failed',message='old job'}end)}
   Guide.MCRGuideJob=old;MCR.Guide:Step(Guide);Same=Guide.MCRGuideJob==New
  ''')
  self.assertTrue(v.globals().Same);self.assertEqual(b'new job',v.globals().Guide.MCRGuideStatus)

 def test_failed_superseded_guide_step_preserves_newer_job_and_original_error_object(self):
  v=game();v.execute(b'''New={thread=coroutine.create(function()coroutine.yield()end)};local marker={}
   Guide.MCRGuideJob={thread=coroutine.create(function()Guide.MCRGuideJob=New;error(marker,0)end)}
   OK,Err=pcall(MCR.Guide.Step,MCR.Guide,Guide);SameError=Err==marker;Same=Guide.MCRGuideJob==New
  ''')
  self.assertFalse(v.globals().OK);self.assertTrue(v.globals().SameError);self.assertTrue(v.globals().Same)

 def test_missing_future_or_broken_optional_guide_token_capability_keeps_native_route_recovery(self):
  for case in ['missing','future','error']:
   with self.subTest(capability=case):
    v=game();v.globals().Case=case.encode();v.execute(b'''Guide:Upd();local q=MCR.QuestGivers;local version,get=q.queryInputVersion,q.InputToken
     if Case=='missing'then q.queryInputVersion=nil elseif Case=='future'then q.queryInputVersion=2 else q.InputToken=function()error('optional input unavailable')end end
     OK,Failure=pcall(function()Guide:Upd();MCR.Guide:Navigate(Guide);StepGuide(300)end);Calls=player.setCalls or 0
     q.queryInputVersion=version;q.InputToken=get;Guide:Upd();Rows=Guide.MCRGuideRows
    ''')
    self.assertTrue(v.globals().OK,str(v.globals().Failure));self.assertEqual(1,v.globals().Calls);self.assertGreater(len(plain(v.globals().Rows)),0)

if __name__=='__main__':unittest.main()
