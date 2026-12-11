"""Private immutable geometry reuse, live overlay semantics and bounded ownership."""
import unittest
from geometry_fixture import game,plain

class StaticGeometryTests(unittest.TestCase):
    def test_revision_and_selection_refreshes_reuse_static_geometry_with_identical_overlays(self):
        v=game();v.execute("""Guide.ShF={['$HH1']={Id='H1'}};First=RenderBook();InitialBuilds=Builds
          for i=1,20 do Guide.ShF={['$HH1']={Id='H1'}};MCR.Gathering:Refresh()end
          Last=RenderBook()""")
        self.assertEqual(4,v.globals().InitialBuilds);self.assertEqual(4,v.globals().Builds)
        self.assertEqual(plain(v.globals().First),plain(v.globals().Last))

    def test_full_draw_and_render_books_match_original_across_presentation_changes(self):
        outputs=[]
        for old in [True,False]:
            v=game(old);v.execute("""Result={}
              for _,mode in ipairs({'initial','all','hidden','skill','restore','map2','map1'})do
               if mode=='all'then Settings.allCreatures=true;Guide.ShF={['$HH1']={Id='H1'}}
               elseif mode=='hidden'then Settings.showD=false;Settings.showS=false
               elseif mode=='skill'then Settings.showD=true;Settings.showS=true;Settings.skillFilter=true;MCR.Gathering.skills.S=1
               elseif mode=='restore'then Settings.skillFilter=false
               elseif mode=='map2'then Map.RMI=2
               elseif mode=='map1'then Map.RMI=1 end
               MCR.Gathering.revision=MCR.Gathering.revision+1;Result[#Result+1]={draw=Copy(DrawBook(Map.RMI)),render=RenderBook()}
              end""")
            outputs.append(plain(v.globals().Result))
        self.assertEqual(*outputs);self.assertGreater(len(outputs[0]['1']['draw']['areas']),0)
        self.assertEqual({},outputs[0]['3']['draw']['areas'])

    def test_mutated_output_cells_rectangles_points_never_poison_cached_geometry(self):
        v=game();v.execute("""Expected=Copy(DrawBook());AreaHook=function(r)
          r.rects[1][1]=-999;r.points[1][1]=-888;r.points[1].cell=-777;r.cells={};r.extra={foreign=true}
         end
         Damaged=DrawBook();AreaHook=nil;After=DrawBook()""")
        self.assertEqual(plain(v.globals().Expected),plain(v.globals().After))
        self.assertEqual(4,v.globals().Builds)
        self.assertNotEqual(plain(v.globals().Damaged),plain(v.globals().After))

    def test_same_length_base_and_packed_edits_rebuild_and_restore_correct_regions(self):
        outputs=[];counts=[]
        for old in [True,False]:
            v=game(old);v.execute("""Before=Copy(DrawBook());local A=MCR.FarmAtlas;local r=A.mapSources.zone1
              local base=r.S;local packed=A.farmNodePoints[1][-1831]
              r.S=base:gsub('5000','7000');ChangedBase=Copy(DrawBook())
              A.farmNodePoints[1][-1831]=packed:gsub('1770','1b58');ChangedPacked=Copy(DrawBook())
              r.S=base;A.farmNodePoints[1][-1831]=packed;Restored=DrawBook()""")
            outputs.append([plain(v.globals()[k])for k in ['Before','ChangedBase','ChangedPacked','Restored']]);counts.append(v.globals().Builds)
        self.assertEqual(*outputs);self.assertNotEqual(outputs[0][0],outputs[0][1]);self.assertNotEqual(outputs[0][1],outputs[0][2])
        self.assertEqual(outputs[0][0],outputs[0][3]);self.assertEqual([16,9],counts)

    def test_map_floor_and_unknown_builder_handover_use_current_native_owner(self):
        v=game();v.execute("""First=Copy(DrawBook());Wrapped=0;local old=MCR.Areas.Build
          MCR.Areas.Build=function(self,p)Wrapped=Wrapped+1;return old(self,p)end
          Second=Copy(DrawBook());MCR.Areas.Build=old;Third=Copy(DrawBook())
          BeforeFloor=Builds;Nx.Map.MWI[1].MaL1=1;Floor=DrawBook();Nx.Map.MWI[1].MaL1=0
          Map2=DrawBook(2);Map1=DrawBook(1)""")
        self.assertEqual(4,v.globals().Wrapped);self.assertEqual(12,v.globals().BeforeFloor)
        self.assertEqual(20,v.globals().Builds)
        self.assertEqual(plain(v.globals().First),plain(v.globals().Third))
        self.assertEqual({'pins':{},'areas':{}},plain(v.globals().Floor))

    def test_reentrant_draw_has_independent_region_graph_and_recovers_outer_map(self):
        v=game();v.execute("""Expected=Copy(DrawBook());local entered=false
          AreaHook=function(region)if not entered then entered=true;AreaHook=nil;Nested=Copy(DrawBook(2));region.points[1][1]=-1 end end
          Outer=DrawBook();AreaHook=nil;After=DrawBook(1)""")
        self.assertEqual(plain(v.globals().Expected),plain(v.globals().After))
        self.assertNotEqual(plain(v.globals().Outer),plain(v.globals().After))
        self.assertGreater(len(plain(v.globals().Nested)['areas']),0)

    def test_shipped_static_areas_and_rendered_pins_match_frozen_original(self):
        outputs=[];counts=[]
        for old in [True,False]:
            v=game(old,shipped=True);v.execute("""Settings.mode='custom';Settings.showS=true;Settings.showD=true
              Result={};for _,id in ipairs({1001,4001,4006})do
               Result[id]={first=Copy(DrawBook(id)),again=Copy(DrawBook(id))}
              end""")
            outputs.append(plain(v.globals().Result));counts.append(v.globals().Builds)
        self.assertEqual(*outputs);self.assertGreater(counts[0],0);self.assertLess(counts[1],counts[0])

    def test_only_numeric_copies_survive_removed_output_and_source_graphs(self):
        v=game();v.execute("""Book=DrawBook();local region=Book.areas[1].region
          Weak=setmetatable({region=region,point=region.points[1],rect=region.rects[1],cells=region.cells},{__mode='v'})
          Book=nil;region=nil;collectgarbage('collect');collectgarbage('collect');After=DrawBook()""")
        self.assertEqual({},plain(v.globals().Weak));self.assertEqual(4,v.globals().Builds)
        self.assertGreater(len(plain(v.globals().After)['areas']),0)

    def test_entry_admission_before_at_after_limit_keeps_existing_useful_entries(self):
        for count,expected in [(31,31),(32,32),(33,34)]:
            with self.subTest(source_count=count):
                v=game();v.globals().Count=count;v.execute('Sources(Count,1,1);First=Copy(DrawBook());Second=DrawBook()')
                self.assertEqual(expected,v.globals().Builds)
                self.assertEqual(plain(v.globals().First),plain(v.globals().Second))

    def test_point_admission_before_at_after_limit_falls_back_without_truncating_outputs(self):
        for size,expected in [(4095,1),(4096,1),(4097,2)]:
            with self.subTest(point_count=size):
                v=game();v.globals().Size=size;v.execute('Sources(1,Size,0);First=Copy(DrawBook());Second=DrawBook()')
                self.assertEqual(expected,v.globals().Builds)
                self.assertEqual(plain(v.globals().First),plain(v.globals().Second))
                self.assertEqual(1,len(plain(v.globals().Second)['pins']))

    def test_numeric_cell_budget_falls_back_for_large_footprints_without_retained_cache(self):
        v=game();v.execute('Sources(1,1,4095,true);First=Copy(DrawBook());Second=DrawBook()')
        self.assertEqual(2,v.globals().Builds)
        self.assertEqual(plain(v.globals().First),plain(v.globals().Second))
        self.assertGreater(len(plain(v.globals().Second)['pins']),4000)

    def test_encoded_input_byte_budget_does_not_retain_oversize_tokens(self):
        for size,expected in [(262143,1),(262144,1),(262145,2)]:
            with self.subTest(encoded_bytes=size):
                v=game();v.globals().Size=size;v.execute("""Sources(1,1,0);local r=MCR.FarmAtlas.mapSources.zone1
                  r.S=r.S..string.rep(';',Size-#r.S);First=Copy(DrawBook());Second=DrawBook()""")
                self.assertEqual(expected,v.globals().Builds)
                self.assertEqual(plain(v.globals().First),plain(v.globals().Second))

    def test_dynamic_source_objects_and_finite_owner_changes_use_original_native_calls(self):
        outputs=[];counts=[]
        for old in [True,False]:
            v=game(old);v.execute("""First=Copy(DrawBook());local A=MCR.FarmAtlas;Reads=0
              local data=A.mapSources.zone1.S
              A.mapSources.zone1.S={gmatch=function(_,pattern)Reads=Reads+1;return data:gmatch(pattern)end}
              Second=Copy(DrawBook());Third=Copy(DrawBook())
              A.mapSources.zone1.S=data;local old=MCR.Fixes.IsFinite
              MCR.Fixes.IsFinite=function(self,x)return old(self,x)end
              Fourth=Copy(DrawBook());Fifth=Copy(DrawBook())""")
            outputs.append([plain(v.globals()[k])for k in ['First','Second','Third','Fourth','Fifth','Reads']]);counts.append(v.globals().Builds)
        self.assertEqual(*outputs);self.assertEqual(2,outputs[0][-1]);self.assertEqual([20,20],counts)

    def test_dynamic_packed_userdata_keeps_every_original_decode_callback(self):
        outputs=[]
        for old in [True,False]:
            v=game(old);v.execute("""First=Copy(DrawBook());local A=MCR.FarmAtlas
              local packed=A.farmNodePoints[1][-1831];Reads=0;local proxy=newproxy(true)
              local mt=getmetatable(proxy);mt.__len=function()return #packed end
              mt.__index=function(_,key)if key=='sub'then return function(_,a,b)Reads=Reads+1;return packed:sub(a,b)end end end
              A.farmNodePoints[1][-1831]=proxy;Second=Copy(DrawBook());Third=Copy(DrawBook())""")
            outputs.append([plain(v.globals()[k])for k in ['First','Second','Third','Reads']])
        self.assertEqual(*outputs);self.assertEqual(8,outputs[0][-1])

    def test_malformed_packed_input_keeps_original_error_and_recovers_after_repair(self):
        v=game();v.execute("""First=Copy(DrawBook());local A=MCR.FarmAtlas;local packed=A.farmNodePoints[1][-1831]
          A.farmNodePoints[1][-1831]='broken';OK,Err=pcall(DrawBook)
          A.farmNodePoints[1][-1831]=packed;After=DrawBook()""")
        self.assertFalse(v.globals().OK);self.assertIn('arithmetic',v.globals().Err)
        self.assertEqual(plain(v.globals().First),plain(v.globals().After))

    def test_unknown_map_objects_are_not_retained_and_missing_area_owner_recovers(self):
        v=game();v.execute("""First=Copy(DrawBook());local unknown={}
          Weak=setmetatable({map=unknown},{__mode='v'});Unknown=DrawBook(unknown);unknown=nil
          collectgarbage('collect');collectgarbage('collect')
          local areas=MCR.Areas;MCR.Areas=nil;WithoutAreas=Copy(DrawBook());MCR.Areas=areas;After=DrawBook()""")
        self.assertEqual({},plain(v.globals().Weak))
        self.assertEqual({'pins':{},'areas':{}},plain(v.globals().Unknown))
        self.assertEqual({},plain(v.globals().WithoutAreas)['areas'])
        self.assertEqual(plain(v.globals().First),plain(v.globals().After))

if __name__=='__main__':unittest.main()
