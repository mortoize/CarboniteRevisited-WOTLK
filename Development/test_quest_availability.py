"""Published-input proof, raw event progress, exact legacy and explicit invalidation."""
import unittest
from quest_availability_fixture import game,plain,load_grm

class QuestAvailabilityTests(unittest.TestCase):
    def test_irrelevant_bag_and_spell_bursts_reuse_rows_without_a_catalog_rescan(self):
        v=game();v.execute(b'''First=B:AvailableQuests();local initial=Visits;local raw=B.availableRevision or 0
          for i=1,12 do Fire('BAG_UPDATE');Fire('SPELLS_CHANGED');Last=B:AvailableQuests()end
          ExtraVisits=Visits-initial;RawDelta=(B.availableRevision or 0)-raw;Same=First==Last
        ''')
        self.assertTrue(v.globals().Same);self.assertEqual(0,v.globals().ExtraVisits);self.assertEqual(24,v.globals().RawDelta)
        self.assertGreater(len(plain(v.globals().First)),0)

    def test_reader_finishes_one_complete_published_book_during_irrelevant_event_churn(self):
        v=game();v.execute(b'''Expected=Copy(B:AvailableQuests());NewReader();local ticks=0
          while coroutine.status(Reader)~='dead'do
           ticks=ticks+1;assert(ticks<2500,'churn prevented progress');Fire('BAG_UPDATE');Fire('SPELLS_CHANGED')
           testTime=testTime+.3;db.frame:Fire('OnUpdate',.016);assert(coroutine.resume(Reader))
          end
          Ticks=ticks;Rebuilds=db.metrics.giverRebuilds
        ''')
        self.assertIsNone(v.globals().ReadReason);self.assertEqual(plain(v.globals().Expected),plain(v.globals().ReadRows))
        self.assertGreater(v.globals().Ticks,1);self.assertEqual(1,v.globals().Rebuilds)

    def test_real_watched_item_change_aborts_old_reader_and_publishes_only_after_atomic_commit(self):
        v=game();v.execute(b'''OldRows=B:AvailableQuests();BeforeRevision=db.revision;Notices=0
          B:RegisterCallback('consumer',function(_,revision)Notices=Notices+1;assert(revision==db.revision and db.state=='ready')end)
          NewReader();ItemCounts[999002]=1;Fire('BAG_UPDATE');testTime=testTime+.3;db.frame:Fire('OnUpdate',.016)
          PendingBefore=db.revision==BeforeRevision and db.job~=nil and not db.available[60000]
          FinishReader();BeforeNotices=Notices;Drain();After=B:AvailableQuests()
        ''')
        self.assertFalse(v.eval(b'Has(OldRows,60000)'));self.assertTrue(v.globals().PendingBefore)
        self.assertIsNone(v.globals().ReadRows);self.assertEqual(b'changed',v.globals().ReadReason)
        self.assertEqual(0,v.globals().BeforeNotices);self.assertEqual(1,v.globals().Notices)
        self.assertTrue(v.eval(b'Has(After,60000)'))

    def test_real_watched_spell_change_rebuilds_and_notifies_current_published_input(self):
        v=game();v.execute(b'''Before=B:AvailableQuests();NewReader();knownSpells[999001]=true;Fire('SPELLS_CHANGED')
          FinishReader();testTime=testTime+.3;Drain();After=B:AvailableQuests()
        ''')
        self.assertFalse(v.eval(b'Has(Before,60001)'));self.assertIsNone(v.globals().ReadRows)
        self.assertEqual(b'changed',v.globals().ReadReason);self.assertTrue(v.eval(b'Has(After,60001)'))

    def test_manual_refresh_published_notifications_and_other_events_keep_force_invalidation(self):
        for event in ['manual','published','QUEST_LOG_UPDATE','PLAYER_LEVEL_UP','QUEST_QUERY_COMPLETE']:
            with self.subTest(source=event):
                v=game();v.globals().Event=event.encode();v.execute(b'''First=B:AvailableQuests()
                  if Event=='manual'then B:InvalidateQuests()elseif Event=='published'then B:InvalidateQuests(true)
                  else BridgeFrame:Fire('OnEvent',Event)end
                  CacheCleared=B.availableCache==nil;Second=B:AvailableQuests();NewRows=First~=Second
                ''')
                self.assertTrue(v.globals().CacheCleared);self.assertTrue(v.globals().NewRows)
                self.assertEqual(plain(v.globals().First),plain(v.globals().Second))

    def test_old_new_producer_consumer_combinations_preserve_rows_and_legacy_scan_fallback(self):
        books=[]
        for old_db,old_bridge in [(True,True),(True,False),(False,True),(False,False)]:
            with self.subTest(old_producer=old_db,old_consumer=old_bridge):
                v=game(old_db,old_bridge);v.execute(b'''First=B:AvailableQuests();local initial=Visits
                  BridgeFrame:Fire('OnEvent','BAG_UPDATE');Second=B:AvailableQuests();ExtraVisits=Visits-initial;Same=First==Second
                ''');books.append(plain(v.globals().Second))
                if old_db or old_bridge:self.assertGreater(v.globals().ExtraVisits,0);self.assertFalse(v.globals().Same)
                else:self.assertEqual(0,v.globals().ExtraVisits);self.assertTrue(v.globals().Same)
        self.assertTrue(all(b==books[0]for b in books))

    def test_direct_native_accepted_read_changes_the_mask_without_waiting_for_a_publication(self):
        v=game();v.execute(b'''Before=B:AvailableQuests();local revision=db.revision
          liveLog={783};db:ReadAccepted();After=B:AvailableQuests();SameRevision=db.revision==revision
          local initial=Visits;BridgeFrame:Fire('OnEvent','BAG_UPDATE');SameRows=After==B:AvailableQuests();ExtraVisits=Visits-initial
        ''')
        self.assertTrue(v.eval(b'Has(Before,783)'));self.assertFalse(v.eval(b'Has(After,783)'))
        self.assertTrue(v.globals().SameRevision)
        self.assertTrue(v.globals().SameRows);self.assertEqual(0,v.globals().ExtraVisits)

    def test_coroutine_manual_invalidation_is_not_hidden_by_later_irrelevant_raw_events(self):
        v=game();v.execute(b'''B:AvailableQuests();NewReader();B:InvalidateQuests()
          Fire('BAG_UPDATE');Fire('SPELLS_CHANGED');FinishReader()''')
        self.assertIsNone(v.globals().ReadRows);self.assertEqual(b'changed',v.globals().ReadReason)

    def test_incompatible_withdrawn_and_protected_input_proofs_use_legacy_invalidation(self):
        for case in ['missing','abi','input_meta','input_protected_false','available_meta','epoch','keys']:
            with self.subTest(capability=case):
                v=game();v.globals().Case=case.encode();v.execute(b'''Before=Copy(B:AvailableQuests());local input=db.availabilityInput
                  if Case=='missing'then db.availabilityInput=nil
                  elseif Case=='abi'then input.abi=2
                  elseif Case=='input_meta'then setmetatable(input,{__index=function()return nil end})
                  elseif Case=='input_protected_false'then setmetatable(input,{__metatable=false})
                  elseif Case=='available_meta'then setmetatable(db.available,{__metatable=false})
                  elseif Case=='epoch'then db.availabilityEpoch=db.availabilityEpoch+1
                  elseif Case=='keys'then MCR.QuestieKeys=setmetatable(MCR.QuestieKeys,{__metatable=false})end
                  local initial=Visits;BridgeFrame:Fire('OnEvent','BAG_UPDATE');Cleared=B.availableCache==nil
                  After=B:AvailableQuests();ExtraVisits=Visits-initial
                ''')
                self.assertTrue(v.globals().Cleared);self.assertGreater(v.globals().ExtraVisits,0)
                self.assertEqual(plain(v.globals().Before),plain(v.globals().After))

    def test_unknown_invalidation_wrapper_keeps_original_call_shape_and_original_clear(self):
        v=game();v.execute(b'''B:AvailableQuests();local original=B.InvalidateQuests;Calls=0;Args=-1
          B.InvalidateQuests=function(self,...)Calls=Calls+1;Args=select('#',...);return original(self,...)end
          BridgeFrame:Fire('OnEvent','BAG_UPDATE');Cleared=B.availableCache==nil
        ''')
        self.assertEqual(1,v.globals().Calls);self.assertEqual(0,v.globals().Args);self.assertTrue(v.globals().Cleared)

    def test_event_error_forwards_original_object_and_clears_one_shot_raw_scope(self):
        v=game();v.execute(b'''B:AvailableQuests();local original=B.InvalidateQuests;Marker={kind='native failure'}
          B.InvalidateQuests=function()error(Marker,0)end
          OK,Err=pcall(BridgeFrame.Fire,BridgeFrame,'OnEvent','BAG_UPDATE');SameError=Err==Marker
          B.InvalidateQuests=original;B:InvalidateQuests();Cleared=B.availableCache==nil
        ''')
        self.assertFalse(v.globals().OK);self.assertTrue(v.globals().SameError);self.assertTrue(v.globals().Cleared)

    def test_nested_manual_invalidation_after_raw_call_cannot_be_retagged_as_noise(self):
        v=game();v.execute(b'''B:AvailableQuests();local original=B.InvalidateQuests;local nested=false
          B.InvalidateQuests=function(self,...)
           original(self,...);if not nested then nested=true;original(self)end
          end
          BridgeFrame:Fire('OnEvent','SPELLS_CHANGED');Cleared=B.availableCache==nil
        ''')
        self.assertTrue(v.globals().Cleared)

    def test_database_handover_cancels_old_reader_without_erasing_new_cache(self):
        v=game();v.execute(b'''NewReader();local old=db;local replacement={}
          for k,value in pairs(db)do replacement[k]=value end;MCR.Database=replacement;db=replacement
          NewRows=B:AvailableQuests();NewCache=B.availableCache;FinishReader();SameCache=B.availableCache==NewCache
        ''')
        self.assertIsNone(v.globals().ReadRows);self.assertEqual(b'changed',v.globals().ReadReason)
        self.assertTrue(v.globals().SameCache);self.assertGreater(len(plain(v.globals().NewRows)),0)

    def test_publication_callback_can_fill_new_cache_before_old_reader_observes_changed(self):
        v=game();v.execute(b'''NewReader()
          B:RegisterCallback('consumer',function(_,revision)
           CallbackRows=B:AvailableQuests();CallbackCache=B.availableCache;CallbackRevision=revision
          end)
          ItemCounts[999002]=1;Fire('BAG_UPDATE');testTime=testTime+.3;db.frame:Fire('OnUpdate',.016);Drain()
          FinishReader();SameCache=B.availableCache==CallbackCache
        ''')
        self.assertIsNone(v.globals().ReadRows);self.assertEqual(b'changed',v.globals().ReadReason)
        self.assertTrue(v.globals().SameCache);self.assertTrue(v.eval(b'Has(CallbackRows,60000)'))
        self.assertEqual(v.globals().db.revision,v.globals().CallbackRevision)

    def test_old_proof_and_accepted_map_collect_after_abandoned_reader_and_new_input(self):
        v=game();v.execute(b'''B:AvailableQuests();NewReader();local input=db.availabilityInput
          Weak=setmetatable({input=input,accepted=input.accepted},{__mode='v'})
          Reader=nil;ReadRows=nil;input=nil;liveLog={783};db:ReadAccepted();B:InvalidateQuests()
          collectgarbage('collect');collectgarbage('collect')
        ''')
        self.assertEqual({},plain(v.globals().Weak))

    def test_reverse_native_event_order_keeps_noise_and_detects_real_requirement_change(self):
        v=game();v.execute(b'''Before=B:AvailableQuests();local initial=Visits
          BridgeFrame:Fire('OnEvent','BAG_UPDATE');db.frame:Fire('OnEvent','BAG_UPDATE')
          testTime=testTime+.3;db.frame:Fire('OnUpdate',.016);Same=Before==B:AvailableQuests();ExtraVisits=Visits-initial
          NewReader();ItemCounts[999002]=1
          BridgeFrame:Fire('OnEvent','BAG_UPDATE');db.frame:Fire('OnEvent','BAG_UPDATE')
          testTime=testTime+.3;db.frame:Fire('OnUpdate',.016);FinishReader();Drain();After=B:AvailableQuests()
        ''')
        self.assertTrue(v.globals().Same);self.assertEqual(0,v.globals().ExtraVisits)
        self.assertIsNone(v.globals().ReadRows);self.assertEqual(b'changed',v.globals().ReadReason)
        self.assertFalse(v.eval(b'Has(Before,60000)'));self.assertTrue(v.eval(b'Has(After,60000)'))

    def test_static_root_handover_cancels_reader_and_recovers_without_overwriting_new_cache(self):
        for root in ['QuestieRecords','QuestieKeys']:
            with self.subTest(root=root):
                v=game();v.globals().Root=root.encode();v.execute(b'''NewReader();local replacement={}
                  for k,value in pairs(MCR[Root])do replacement[k]=value end;MCR[Root]=replacement
                  After=B:AvailableQuests();local cache=B.availableCache;FinishReader();Same=B.availableCache==cache
                ''')
                self.assertIsNone(v.globals().ReadRows);self.assertEqual(b'changed',v.globals().ReadReason)
                self.assertTrue(v.globals().Same);self.assertGreater(len(plain(v.globals().After)),0)

    def test_zone_only_pending_work_keeps_reader_of_published_availability_progress(self):
        v=game();v.execute(b'''Expected=Copy(B:AvailableQuests());NewReader()
          db:ScheduleRefresh(.25,'zone');BridgeFrame:Fire('OnEvent','BAG_UPDATE');FinishReader()
        ''')
        self.assertIsNone(v.globals().ReadReason);self.assertEqual(plain(v.globals().Expected),plain(v.globals().ReadRows))

    def test_callback_requests_and_publication_force_new_input_before_noise_reuse(self):
        v=game();v.execute(b'''Before=B:AvailableQuests();ItemCounts[999002]=1;Fire('BAG_UPDATE')
          testTime=testTime+.3;db.frame:Fire('OnUpdate',.016);Drain()
          After=B:AvailableQuests();local initial=Visits;Fire('BAG_UPDATE');Fire('SPELLS_CHANGED')
          Same=After==B:AvailableQuests();ExtraVisits=Visits-initial
        ''')
        self.assertFalse(v.eval(b'Has(Before,60000)'));self.assertTrue(v.eval(b'Has(After,60000)'))
        self.assertTrue(v.globals().Same);self.assertEqual(0,v.globals().ExtraVisits)

    def test_published_callback_arguments_and_error_delivery_keep_native_protocol(self):
        v=game();v.execute(b'''local owner={};local marker={};Notices=0;ErrorCount=0
          function geterrorhandler()return function(err)ErrorCount=ErrorCount+1;SameError=err==marker end end
          B:RegisterCallback(owner,function(...)Notices=Notices+1;ArgCount=select('#',...)
            local who,revision=...;SameOwner=who==owner;Revision=revision;error(marker,0)end)
          B:AvailableQuests();Fire('BAG_UPDATE');Fire('SPELLS_CHANGED');NoiseNotices=Notices
          B:InvalidateQuests(true);B:UnregisterCallback(owner);B:InvalidateQuests(true)
        ''')
        self.assertEqual(0,v.globals().NoiseNotices);self.assertEqual(1,v.globals().Notices)
        self.assertEqual(2,v.globals().ArgCount);self.assertTrue(v.globals().SameOwner)
        self.assertEqual(v.globals().db.revision,v.globals().Revision)
        self.assertEqual(1,v.globals().ErrorCount);self.assertTrue(v.globals().SameError)

    def test_history_and_ready_absence_recovery_never_promote_empty_rows_to_available(self):
        v=game();v.execute(b'''Before=B:AvailableQuests();MCR.ready=false;Missing,Why=B:AvailableQuests()
          MCR.ready=true;db.completionReady=false;NoHistory,HistoryWhy=B:AvailableQuests()
          db.completionReady=true;B:InvalidateQuests();After=B:AvailableQuests()
        ''')
        self.assertIsNone(v.globals().Missing);self.assertEqual(b'history',v.globals().Why)
        self.assertIsNone(v.globals().NoHistory);self.assertEqual(b'history',v.globals().HistoryWhy)
        self.assertEqual(plain(v.globals().Before),plain(v.globals().After))

    def test_actual_grm_quest_book_finishes_during_noise_and_keeps_complete_original_rows(self):
        books=[]
        for old_db,old_bridge in [(True,True),(False,False)]:
            v=game(old_db,old_bridge);load_grm(v)
            if old_db:
                v.execute(b'Book=GRM335.PersonalWorkspaceModels:QuestBook(LocalCharacter,"",{},true)')
            else:
                v.execute(b'''Thread=coroutine.create(function()Book=GRM335.PersonalWorkspaceModels:QuestBook(LocalCharacter,'',{},true)end)
                  assert(coroutine.resume(Thread));local ticks=0
                  while coroutine.status(Thread)~='dead'do ticks=ticks+1;assert(ticks<2500,'GRM reader did not finish')
                   Fire('BAG_UPDATE');Fire('SPELLS_CHANGED');testTime=testTime+.3;db.frame:Fire('OnUpdate',.016)
                   assert(coroutine.resume(Thread))end
                ''')
            books.append(plain(v.globals().Book))
        self.assertEqual(*books);self.assertGreater(len(books[0]['rows']),0);self.assertTrue(books[0]['selfCharacter'])

    def test_actual_grm_alt_missing_bridge_and_recovery_keep_read_only_current_character_boundary(self):
        v=game();load_grm(v);v.execute(b'''local native=B.AvailableQuests;Reads=0
          B.AvailableQuests=function(...)Reads=Reads+1;return native(...)end
          Alt=GRM335.PersonalWorkspaceModels:QuestBook({key='Other',name='Alt',realm='TestRealm',account='Default'},'',{},true)
          AltReads=Reads;B.AvailableQuests=native;MCR.CharacterBridge=nil
          Missing=GRM335.PersonalWorkspaceModels:QuestBook(LocalCharacter,'',{},true)
          MCR.CharacterBridge=B;Recovered=GRM335.PersonalWorkspaceModels:QuestBook(LocalCharacter,'',{},true)
        ''')
        self.assertEqual(0,v.globals().AltReads);self.assertEqual({},plain(v.globals().Alt)['rows'])
        self.assertIn('logged-in',plain(v.globals().Alt)['note']);self.assertEqual({},plain(v.globals().Missing)['rows'])
        self.assertGreater(len(plain(v.globals().Recovered)['rows']),0)

if __name__=='__main__':unittest.main()
