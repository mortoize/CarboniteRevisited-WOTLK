"""Complete sparse graph and public route/cost compatibility on shipped topology."""
import unittest
from travel_graph_fixture import game,plain,HERE

class RouteGraphTests(unittest.TestCase):
    def test_graph_build_visits_only_possible_movement_pairs(self):
        v=game();v.execute(b'Graph=GraphBook();Edges=0;for _,a in ipairs(Graph.outgoing)do Edges=Edges+#a end')
        self.assertEqual(211,v.eval(b'#Graph.nodes'));self.assertEqual(922,v.globals().Edges)
        # Existing portals/borders precede implicit movement edges; only the
        # implicit candidates call movement, so the count is strictly bounded.
        self.assertLess(v.globals().MovementCalls,1000)
        self.assertGreater(v.globals().MovementCalls,0)

    def test_complete_native_graph_nodes_edges_weights_and_order_match_original(self):
        for faction in ['Alliance','Horde']:
            for rank,cold in [(0,False),(75,False),(150,False),(225,False),(300,True)]:
                with self.subTest(faction=faction,riding_rank=rank,cold_flying=cold):
                    outputs=[]
                    for old in [True,False]:
                        v=game(old,faction,rank,cold);v.execute(b'Result=GraphBook()');outputs.append(plain(v.globals().Result))
                    self.assertEqual(*outputs)

    def test_full_portal_boat_border_floor_and_mount_routes_keep_original_costs(self):
        for faction in ['Alliance','Horde']:
            for rank,cold in [(0,False),(150,False),(300,True)]:
                with self.subTest(faction=faction,riding_rank=rank):
                    outputs=[]
                    for old in [True,False]:
                        v=game(old,faction,rank,cold);v.execute(b'Result=RouteBook()');outputs.append(plain(v.globals().Result))
                    self.assertEqual(*outputs)
                    self.assertGreater(outputs[0]['1']['cost'],0)

    def test_level_gate_and_crystal_return_portal_keep_complete_original_graph(self):
        for level,crystal in [(57,False),(58,False),(58,True)]:
            with self.subTest(player_level=level,crystal_completed=crystal):
                outputs=[]
                for old in [True,False]:
                    v=game(old,level=level,crystal=crystal);v.execute(b'Result={graph=GraphBook(),routes=RouteBook()}');outputs.append(plain(v.globals().Result))
                self.assertEqual(*outputs)

    def test_all_shipped_taxi_discoveries_keep_full_ground_and_flying_graphs(self):
        for rank,cold in [(150,False),(300,True)]:
            with self.subTest(riding_rank=rank,cold_flying=cold):
                outputs=[]
                for old in [True,False]:
                    v=game(old,rank=rank,cold=cold);v.execute(b'''MCRCharacterData.MCRFlights={}
                      for cont,list in ipairs(Nx.Tra.Tra)do local r={known={},from={}};MCRCharacterData.MCRFlights[cont]=r
                       for _,station in ipairs(list)do if station.LoN then r.known[station.LoN]=true end end
                      end
                      Result={graph=GraphBook(),routes=RouteBook()}
                    ''');outputs.append(plain(v.globals().Result))
                self.assertEqual(*outputs);self.assertGreater(len(outputs[0]['graph']['nodes']),211)

    def test_public_waypoint_and_transfer_updates_preserve_native_target_owner(self):
        outputs=[]
        for old in [True,False]:
            v=game(old);v.execute(b'''player:CaT1();local before=player.Tar[1]
              First={name=player.Tra1[1].TaN1,map=player.Tra1[1].MaI,trip=labels(player.MCRTrip)}
              function player:DrT1(_,_,x,y,_,_,name)self.TrD=2;self.TDY=3;self.MCRDistanceKnown=true;self.drawn=name end
              player:UpT1();pos(2020,49.59,86.53);player:UpT1()
              Result={first=First,target=player.Tar[1],same=player.Tar[1]==before,count=#player.Tar,drawn=player.drawn}
            ''');outputs.append(plain(v.globals().Result))
        self.assertEqual(*outputs);self.assertEqual('Portal to Stormwind',outputs[0]['first']['name'])
        self.assertTrue(outputs[0]['same']);self.assertEqual(1,outputs[0]['count']);self.assertEqual('Kendor Kabonka',outputs[0]['drawn'])

    def test_directed_open_boundary_never_adds_reverse_or_self_movement_edges(self):
        outputs=[]
        for old in [True,False]:
            v=game(old);v.execute(b'''Nx.Map.MWI[4003]=nil;Nx.Map.MWI[4002]=nil;Nx.Map.MWI[4012]=nil
              Nx.Tra.Tra={};Nx.FlC='';Nx.ZoC={{0,0,1001,10,10,1002,20,20,'Portal test',''},
               {0,1,1001,0,0,1002,0,0,'',''}}
              function Nx.Map:CoU(w)return unpack(w)end
              local g=NativeGraph();Forward=Cost(1001,10,10,1002,20,20)
              Back,Reason=Cost(1002,20,20,1001,10,10)
              Result={graph=GraphBook(),forward=Forward,back=Back,reason=Reason}
            ''');outputs.append(plain(v.globals().Result))
        self.assertEqual(*outputs);self.assertEqual(8,outputs[0]['forward'])
        self.assertEqual('unreachable',outputs[0]['reason']);self.assertNotIn('back',outputs[0])
        self.assertEqual(2,len(outputs[0]['graph']['nodes']))
        self.assertEqual(2,len(outputs[0]['graph']['outgoing']['1']))
        self.assertEqual({},outputs[0]['graph']['outgoing']['2'])

    def test_warm_exact_source_and_destination_trees_and_context_invalidation_remain(self):
        v=game();v.execute(b'''local nativeTree,index=Upvalue(MCR.Travel.Plan,'shortestTree');Trees=0
          debug.setupvalue(MCR.Travel.Plan,index,function(...)Trees=Trees+1;return nativeTree(...)end)
          local g=NativeGraph();Cost(4003,41,62,2020,77.5,53.5)
          for i=1,20 do Cost(4003,41,62,2020,77.5+i*.01,53.5)end
          WarmTrees=Trees;Cost(4003,41.01,62,2020,77.5,53.5);MovedTrees=Trees
          plan(4003,41,62,2020,77.5,53.5);plan(4003,42,62,2020,77.5,53.5);ReverseTrees=Trees
          SameGraph=g==NativeGraph();Nx.War.SkR=300;NewGraph=NativeGraph();ChangedGraph=NewGraph~=g
          Cost(4003,41,62,2020,77.5,53.5);AfterChange=Trees
        ''')
        self.assertEqual([1,2,3,4],[v.globals()[k.encode()]for k in ['WarmTrees','MovedTrees','ReverseTrees','AfterChange']])
        self.assertTrue(v.globals().SameGraph);self.assertTrue(v.globals().ChangedGraph)

    def test_learned_selectable_taxis_rebuild_graph_and_withdraw_unavailable_station(self):
        outputs=[]
        for old in [True,False]:
            v=game(old);v.execute(b'''pos(4007,20,48);MCR.Database.completed[12790]=nil
              MCRCharacterData.Taxi.Dalaran=true;local g=NativeGraph()
              taxiMap({{"Death's Rise, Icecrown",'CURRENT'},{'Dalaran, Crystalsong Forest','NONE'}})
              Before=labels(plan(4007,20,48,2020,77.5,53.5))
              taxiMap({{"Death's Rise, Icecrown",'CURRENT'},{'Dalaran, Crystalsong Forest','REACHABLE'}})
              During=labels(plan(4007,20,48,2020,77.5,53.5));Learned=GraphBook()
              taxiMap({{"Death's Rise, Icecrown",'CURRENT'},{'Dalaran, Crystalsong Forest','NONE'}})
              After=labels(plan(4007,20,48,2020,77.5,53.5))
              Result={before=Before,during=During,after=After,learned=Learned,current=GraphBook(),changed=g~=NativeGraph()}
            ''');outputs.append(plain(v.globals().Result))
        self.assertEqual(*outputs);self.assertNotIn('Fly:',outputs[0]['before']);self.assertNotIn('Fly:',outputs[0]['after'])
        self.assertEqual("Fly: Death's Rise to Dalaran -> Portal to Stormwind",outputs[0]['during']);self.assertTrue(outputs[0]['changed'])

    def test_unavailable_graph_invalid_coordinates_and_provider_recovery_keep_native_results(self):
        v=game();v.execute(b'''First=Cost(4003,41,62,2020,77.5,53.5);local routes=Nx.Tra.Tra
          Nx.Tra.Tra=nil;Missing=MCR.Travel:Estimate(4003,0,0,2020,1,1)
          Nx.Tra.Tra=routes;After=Cost(4003,41,62,2020,77.5,53.5)
          Invalid={unknown=MCR.Travel:Estimate(999999,0,0,2020,1,1),nan=MCR.Travel:Estimate(2020,0/0,0,2020,1,1),
           infinite=MCR.Travel:Estimate(2020,math.huge,0,2020,1,1),instance=MCR.Travel:Estimate(2020,0,0,10000,1,1)}
        ''')
        self.assertIsNone(v.globals().Missing);self.assertEqual({},plain(v.globals().Invalid))
        self.assertGreater(v.globals().First,0);self.assertEqual(v.globals().First,v.globals().After)

    def test_each_character_travel_capability_rebuilds_its_graph_and_route_tree(self):
        outputs=[]
        for old in [True,False]:
            v=game(old);v.execute(b'''Result={};local previous=NativeGraph();Changes={}
              for _,change in ipairs({'riding','cold','level57','level58','crystal','faction'})do
               if change=='riding'then Nx.War.SkR=300
               elseif change=='cold'then COLD=true
               elseif change=='level57'then LEVEL=57
               elseif change=='level58'then LEVEL=58
               elseif change=='crystal'then MCR.Database.completed[12790]=true
               elseif change=='faction'then FACTION='Horde'end
               local current=NativeGraph();Changes[#Changes+1]=current~=previous;previous=current
               Result[change]={graph=GraphBook(),routes=RouteBook()}
              end
            ''');outputs.append(plain(v.globals().Result))
            self.assertEqual({'1':True,'2':True,'3':True,'4':True,'5':True,'6':True},plain(v.globals().Changes))
        self.assertEqual(*outputs)

    def test_frozen_real_auctions_consumer_preserves_nearest_vendor_absence_and_recovery(self):
        outputs=[]
        bridge=(HERE/'tests/auctions_carbonite_bridge_s46.lua').read_bytes()
        for old in [True,False]:
            v=game(old);v.execute(b"MortoizesAuctions={};function MortoizesAuctions:L(en,hu)return en end");v.execute(bridge,name='@Auctions/CarboniteBridge.lua')
            v.execute(b'''MCR.ready=true;pos(4003,40.06,62.76);player.MCRMapSampleAt=GetTime()
              local function row(id,x,y,side)local m=Nx.Map.MWI[id];return {vendor={zone=m.Ove1,floor=m.MaL1 or 0,x=x/100,y=y/100,faction=side or'Alliance'}}end
              Capital=row(2020,77.5,53.5);Remote=row(4007,20,48);Enemy=row(4003,40,62,'Horde')
              local g=NativeGraph();local rows={Remote,Enemy,Capital};local before=player.Tar[1]
              local selected=MortoizesAuctions:NearestCarboniteVendor(rows)
              Nx.Tra.GOp.MapRouteUse=false;local missing=MortoizesAuctions:NearestCarboniteVendor({Capital})
              Nx.Tra.GOp.MapRouteUse=true;local travel=MCR.Travel;MCR.Travel=nil
              local absent=MortoizesAuctions:NearestCarboniteVendor({Capital});MCR.Travel=travel
              local estimate=travel.Estimate;travel.Estimate='unsupported'
              local incompatible=MortoizesAuctions:NearestCarboniteVendor({Capital});travel.Estimate=estimate
              local recovered=MortoizesAuctions:NearestCarboniteVendor(rows)
              player.MCRMapSampleAt=GetTime()-4;local stale=MortoizesAuctions:NearestCarboniteVendor(rows)
              Result={selected=selected,recovered=recovered,missing=missing,absent=absent,incompatible=incompatible,stale=stale,ownedTargetUnchanged=player.Tar[1]==before,count=#player.Tar}
            ''');outputs.append(plain(v.globals().Result))
        self.assertEqual(*outputs);self.assertEqual(outputs[0]['selected'],outputs[0]['recovered'])
        self.assertEqual('stormwind',outputs[0]['selected']['vendor']['zone'].lower())
        for key in ['missing','absent','incompatible','stale']:self.assertNotIn(key,outputs[0])
        self.assertTrue(outputs[0]['ownedTargetUnchanged'])
        self.assertEqual(1,outputs[0]['count'])

if __name__=='__main__':unittest.main()
