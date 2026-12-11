"""Filter work counts and complete old/new reader/Guide/navigation outcomes."""
import unittest
from resource_fixture import machine, plain


class ResourceFilteringTests(unittest.TestCase):
    def test_selected_map_and_key_decode_only_selected_source_buckets(self):
        v = machine()
        v.execute("Seed(8,100);Result=Collect('H',nil,{maps={[3]=true},keys={['H:H1']=false,['H:h1']=true},stableFilters=true})")
        self.assertEqual({3}, {p['mapID'] for p in plain(v.globals().Result).values()})
        self.assertEqual({'h1'}, {p['resourceKey'] for p in plain(v.globals().Result).values()})
        self.assertEqual(100, v.globals().DecodeCounts.legacy)
        self.assertEqual(100, v.globals().DecodeCounts.builtin)
        self.assertEqual(200, v.globals().DecodeCounts.imported)  # Built-in uses the same GatherMate decoder.

    def test_every_kind_source_provenance_order_and_summary_match_original(self):
        for kind in ['H','M','F','W','S','D','G','T']:
            for case in ['full','map','key','summary','observed','no_builtin','skill']:
                with self.subTest(kind=kind, case=case):
                    outputs=[]
                    for old in [True,False]:
                        v=machine(old);v.globals().Kind=kind;v.globals().Case=case
                        v.execute("""Seed(3,3);local o={stableFilters=true}
                          if Case=='map'then o.maps={[2]=true}end
                          if Case=='key'then o.keys={[Kind..':'..Kind:lower()..'1']=true}end
                          if Case=='summary'then o.summary=true end
                          if Case=='observed'then Settings.observedOnly=true end
                          if Case=='no_builtin'then Settings.builtin=false end
                          if Case=='skill'then Settings.skillFilter=true;MCR.Gathering.skills={H=1,M=1,F=1,W=1,S=1,G=1}end
                          Result=Collect(Kind,nil,o)""")
                        outputs.append(plain(v.globals().Result))
                    if case=='skill' and kind in ['D','T']:
                        self.assertEqual({},outputs[0])
                    else:
                        self.assertGreater(len(outputs[0]),0)
                    self.assertEqual(*outputs)

    def test_source_precedence_deduplicates_before_later_native_import_and_builtin(self):
        v=machine();v.execute("""Seed(1,1);local G=MCR.Gathering;local s=G:State()
          s.observed.H[1][1]={first={x=20,y=20}};MCRLegacyData.NXGather.NXHerb[1].H1={Nx:CMXY(20,20)}
          s.imported.H[1][1]={[20002000]=true};MCR.GatherDatabase.nodes.H[1][1]={20002000*8}
          Result=Collect('H','h1',{stableFilters=true})""")
        at=[p for p in plain(v.globals().Result).values() if abs(p['x']-.2)<1e-10 and abs(p['y']-.2)<1e-10]
        self.assertEqual(1,len(at));self.assertEqual('Observed',at[0]['source']);self.assertTrue(at[0]['observed'])

    def test_rejected_groups_still_checkpoint_and_abort_without_publishing(self):
        v=machine();v.execute("""Seed(8,100);Calls=0;Published=false
          Thread=coroutine.create(function()
           Collect('H',nil,{maps={},stableFilters=true,checkpoint=function()Calls=Calls+1;coroutine.yield('cancel')end})
           Published=true
          end)
          OK,Signal=coroutine.resume(Thread)""")
        self.assertTrue(v.globals().OK);self.assertEqual('cancel',v.globals().Signal)
        self.assertEqual(1,v.globals().Calls);self.assertFalse(v.globals().Published)
        self.assertEqual(0,v.globals().DecodeCounts.legacy)

    def test_original_dynamic_checkpoint_filters_keep_original_decode_and_callback_sequence(self):
        outcomes=[]
        for old in [True,False]:
            v=machine(old);v.execute("""Seed(2,3);local maps={};Calls=0;local out={}
              MCR.FarmAtlas:VisitResources('H','h1',function(p)out[#out+1]=p end,
               {maps=maps,checkpoint=function()Calls=Calls+1;if Calls==1 then maps[1]=true;maps[2]=true end end})
              Result={points=out,calls=Calls,counts=DecodeCounts}""")
            outcomes.append(plain(v.globals().Result))
        self.assertEqual(*outcomes);self.assertGreater(len(outcomes[0]['points']),0)

    def test_metatable_filters_and_replaced_decoder_use_original_extension_callbacks(self):
        for case in ['maps_meta','maps_protected_false','keys_meta','options_meta','decoder','import_decoder','builtin_decoder','validator','matcher']:
            with self.subTest(case=case):
                outcomes=[]
                for old in [True,False]:
                    v=machine(old);v.globals().Case=case
                    v.execute("""Seed(2,3);Reads=0;local o={maps={},keys={},stableFilters=true}
                      local mt={__index=function()Reads=Reads+1;return false end}
                      if Case=='maps_meta'then o.keys=nil;setmetatable(o.maps,mt)
                      elseif Case=='maps_protected_false'then o.keys=nil;mt.__metatable=false;setmetatable(o.maps,mt)
                      elseif Case=='keys_meta'then setmetatable(o.keys,mt)
                      elseif Case=='options_meta'then setmetatable(o,{__index=function(_,k)Reads=Reads+1;if k=='summary'then return false end end})
                      elseif Case=='decoder'then local old=MCR.Gathering.Decode;MCR.Gathering.Decode=function(self,...)Reads=Reads+1;return old(self,...)end
                      elseif Case=='import_decoder'then local old=MCR.Gathering.DecodeGatherMate;MCR.Gathering.DecodeGatherMate=function(self,...)Reads=Reads+1;return old(self,...)end
                      elseif Case=='builtin_decoder'then local old=MCR.Gathering.DecodeBuiltIn;MCR.Gathering.DecodeBuiltIn=function(self,...)Reads=Reads+1;return old(self,...)end
                      elseif Case=='validator'then local old=MCR.Gathering.Valid;MCR.Gathering.Valid=function(self,...)Reads=Reads+1;return old(self,...)end
                      elseif Case=='matcher'then local old=MCR.Resources.Match;MCR.Resources.Match=function(self,...)Reads=Reads+1;return old(self,...)end end
                      Result={points=Collect('H',nil,o)};Result.reads=Reads;Result.counts=DecodeCounts""")
                    outcomes.append(plain(v.globals().Result))
                self.assertEqual(*outcomes);self.assertGreater(outcomes[0]['reads'],0)

    def test_guide_selected_zone_preserves_complete_active_target_and_reduces_decodes(self):
        outcomes=[];counts=[]
        for old in [True,False]:
            v=machine(old);v.execute("""Seed(8,100);Guide=GuideFor('H','h1')
              MCR.Guide:NavigateResource(Guide,{mapID=3});Result,Ticks=FinishGuide(Guide)""")
            outcomes.append(plain(v.globals().Result));counts.append(v.globals().DecodeCounts.legacy)
        self.assertEqual('active',outcomes[0]['state']);self.assertEqual(3,outcomes[0]['mapID'])
        self.assertEqual(*outcomes);self.assertEqual([800,100],counts)

    def test_guide_revision_abort_preserves_previous_owned_and_foreign_waypoints(self):
        v=machine();v.execute("""Seed(8,100);Guide=GuideFor('H','h1')
          MCR.Guide:NavigateResource(Guide,{mapID=1});Before=FinishGuide(Guide)
          Foreign={MaI=5,TaN1='foreign'};Map.Tar[#Map.Tar+1]=Foreign
          ClockStep=5;MCR.Guide:NavigateResource(Guide,{mapID=3});assert(Guide.MCRGuideJob,'expected suspension')
          MCR.Gathering.revision=MCR.Gathering.revision+1;MCR.Guide:Step(Guide)
          After=MCR.Navigation:GetActive(MCR.Guide.owner)""")
        self.assertIsNone(v.globals().Guide.MCRGuideJob)
        self.assertEqual(plain(v.globals().Before),plain(v.globals().After))
        self.assertTrue(v.eval('Map.Tar[2]==Foreign'));self.assertEqual(2,v.eval('#Map.Tar'))
        self.assertIn('filters changed',v.globals().Guide.MCRGuideStatus)

    def test_invalid_coordinates_floor_and_named_area_failures_match_original(self):
        outputs=[]
        for old in [True,False]:
            v=machine(old);v.execute("""Seed(2,2);Nx.Map.MWI[2].MaL1=1
              local s=MCR.Gathering:State();s.observed.H[1][1]={a={x=0,y=0},b={x=0/0,y=2},c={x=100,y=100},d={x=-1,y=5}}
              MCRLegacyData.NXGather.NXHerb[1].H1={'broken','000000','ffffff','001002^0'}
              s.imported.H[1][1]={[-1]=true,[0]=true,[1.5]=true,[100009999]=true}
              MCR.GatherDatabase.nodes.H[1][1]={-1,0,1.5,100009999*8}
              Result=Collect('H','h1',{maps={[1]=true,[2]=true},stableFilters=true})
              MCR.FarmAtlas.fishingAreas[9999]={'No coordinates',''};MCR.Resources.catalog=nil
              Zones=MCR.Resources:Zones('W','no coordinates',{maps={}})
              Area=MCR.Navigation:Resource('W','no coordinates',{owner=MCR.Guide.owner,stableFilters=true,maps={}})""")
            outputs.append([plain(v.globals()[k])for k in ['Result','Zones','Area']])
        self.assertEqual(*outputs)
        self.assertEqual('area',outputs[0][2]['reason']);self.assertTrue(outputs[0][1]['1']['areaOnly'])

    def test_zones_summary_retains_rows_groups_and_skips_excluded_native_maps(self):
        outcomes=[];counts=[]
        for old in [True,False]:
            v=machine(old);v.execute("Seed(8,100);Result=MCR.Resources:Zones('H','h1',{maps={[3]=true}})")
            outcomes.append(plain(v.globals().Result));counts.append(v.globals().DecodeCounts.legacy)
        self.assertEqual(*outcomes);self.assertEqual(1,len(outcomes[0]));self.assertEqual(1,outcomes[0]['1']['groups'])
        self.assertEqual([800,100],counts)

    def test_actual_observation_producer_reaches_owned_navigation_without_foreign_storage(self):
        v=machine();v.execute("""Seed(1,1);Settings.observedOnly=true;local s=MCR.Gathering:State()
          s.observed={};local G=MCR.Gathering;G:Observe('H',MCR.GatherCatalog.H[1],1,2,3)
          Result=MCR.Navigation:Resource('H','h1',{owner=MCR.Guide.owner,maps={[1]=true},stableFilters=true})
          Recorded=s.observed.H[1][1][Nx:CMXY(2,3)]""")
        p=plain(v.globals().Result)
        self.assertEqual(('active','Observed',True,1,.02,.03),tuple(p[k]for k in ['state','source','observed','mapID','x','y']))
        self.assertEqual({'x':2,'y':3,'count':1,'lastSeen':123},plain(v.globals().Recorded))
        self.assertEqual(1,v.eval('#MCRLegacyData.NXGather.NXHerb[1].H1'))
        self.assertEqual(0,v.globals().DecodeCounts.legacy)

    def test_group_guide_nested_keys_and_continent_filters_match_complete_original_target(self):
        outputs=[];counts=[]
        for old in [True,False]:
            v=machine(old);v.execute("""Seed(8,50);Guide=GuideFor(nil,nil);Guide.SAC=false
              Guide.MCRGuideCategory=nil;Guide.MCRGuideGroup={MCRResourceKind='H'}
              Guide.Li2.MCRPager={rows={{item={{MCRResourceKind='H',MCRResourceKey='h2'}}}}}
              MCR.Guide:NavigateResource(Guide);Result=FinishGuide(Guide)""")
            outputs.append(plain(v.globals().Result));counts.append(v.globals().DecodeCounts.legacy)
        self.assertEqual(*outputs);self.assertEqual(('active','h2',1),tuple(outputs[0][k]for k in ['state','resourceKey','mapID']))
        self.assertEqual([800,200],counts)

    def test_mid_yield_decoder_handover_disables_group_skips_before_next_native_read(self):
        v=machine();v.execute("""Seed(3,3);Calls=0;Wrapped=0
          local maps={};local thread=coroutine.create(function()Result=Collect('H',nil,{maps=maps,stableFilters=true,
           checkpoint=function()Calls=Calls+1;if Calls==1 then coroutine.yield()end end})end)
          assert(coroutine.resume(thread));local old=MCR.Gathering.Decode
          MCR.Gathering.Decode=function(self,...)Wrapped=Wrapped+1;return old(self,...)end
          assert(coroutine.resume(thread));Done=coroutine.status(thread)""")
        self.assertEqual('dead',v.globals().Done);self.assertEqual({},plain(v.globals().Result))
        self.assertEqual(18,v.globals().Wrapped)

    def test_skinning_complete_region_and_reused_owned_waypoint_match_original(self):
        outputs=[]
        for old in [True,False]:
            v=machine(old);v.execute("""Seed(2,3);Map.PlX=260;Map.PlY=61
              First=MCR.Navigation:Resource('S','s1',{owner=MCR.Guide.owner,maps={[1]=true},stableFilters=true})
              local target=Map.Tar[1]
              Second=MCR.Navigation:Resource('S','s1',{owner=MCR.Guide.owner,maps={[1]=true},stableFilters=true})
              SameTarget=Map.Tar[1]==target;TargetCount=#Map.Tar""")
            outputs.append([plain(v.globals()[k])for k in ['First','Second','SameTarget','TargetCount']])
        self.assertEqual(*outputs);self.assertTrue(outputs[0][2]);self.assertEqual(1,outputs[0][3])
        self.assertGreater(len(outputs[0][0]['area']['points']),1)

    def test_legacy_shared_identifier_preserves_original_first_owner_and_gas_everfrost_paths(self):
        outcomes=[]
        for old in [True,False]:
            v=machine(old);v.execute("""Seed(1,2);MCR.GatherCatalog.H[2].legacy='H1';MCR.Resources:Catalog()
              MCRLegacyData.NXGather.Misc[1].Gas={Nx:CMXY(7,8)}
              MCRLegacyData.NXGather.Misc[1].Everfrost={Nx:CMXY(9,10)}
              Result={H=Collect('H',nil,{stableFilters=true}),G=Collect('G',nil,{stableFilters=true}),T=Collect('T',nil,{stableFilters=true})}""")
            outcomes.append(plain(v.globals().Result))
        self.assertEqual(*outcomes)
        self.assertIn('gas',{p['resourceKey']for p in outcomes[0]['G'].values()})
        self.assertIn('everfrost chip',{p['resourceKey']for p in outcomes[0]['T'].values()})

    def test_shipped_catalog_database_atlas_and_shoreline_complete_outputs_match_original(self):
        outcomes=[]
        for old in [True,False]:
            v=machine(old,shipped=True);v.execute("""Result={};for _,kind in ipairs(MCR.Resources.kinds)do
              Result[kind]=Collect(kind,nil,{maps={[1001]=true,[4001]=true,[4006]=true},stableFilters=true})
             end""")
            outcomes.append(plain(v.globals().Result))
        self.assertEqual(*outcomes)
        self.assertGreater(sum(len(x)for x in outcomes[0].values()),100)

    def test_skill_thresholds_and_truthy_filter_entries_preserve_original_points(self):
        sizes=[]
        for skill in [0,1,449,450]:
            with self.subTest(skill_level=skill):
                outputs=[]
                for old in [True,False]:
                    v=machine(old);v.globals().Skill=skill
                    v.execute("""Seed(1,2);Settings.skillFilter=true;MCR.Gathering.skills.H=Skill
                      Result=Collect('H',nil,{maps={[1]='include'},keys={['H:h1']=1,['H:h2']=true},stableFilters=true})""")
                    outputs.append(plain(v.globals().Result))
                self.assertEqual(*outputs);sizes.append(len(outputs[0]))
        self.assertEqual(0,sizes[0]);self.assertGreater(sizes[1],0)
        self.assertEqual(sizes[1],sizes[2]);self.assertGreater(sizes[3],sizes[2])

    def test_empty_guide_selection_finishes_and_preserves_previous_owned_goal(self):
        v=machine();v.execute("""Seed(8,100);Guide=GuideFor('H','h1')
          MCR.Guide:NavigateResource(Guide,{mapID=1});Before=FinishGuide(Guide)
          MCR.Guide:NavigateResource(Guide,{});After,Ticks=FinishGuide(Guide)""")
        self.assertEqual(plain(v.globals().Before),plain(v.globals().After))
        self.assertIsNone(v.globals().Guide.MCRGuideJob);self.assertEqual(0,v.globals().Ticks)
        self.assertEqual('No resource locations match the current source and skill filters',v.globals().Guide.MCRGuideStatus)


if __name__ == '__main__':
    unittest.main()
