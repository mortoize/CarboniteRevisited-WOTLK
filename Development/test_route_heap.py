"""Actual shortestTree: exact old costs/steps, deterministic ties and temporary heap."""
import unittest
from travel_graph_fixture import game,plain

def tree_game(reference=False,**context):
    v=game(reference='travel_s47_before.lua'if reference else False,**context)
    v.execute(b'''
      function TreeGraph(count)
       local g={nodes={},incoming={},outgoing={},open={},fly={},ground=7}
       for i=1,count do
        g.nodes[i]={id=i,map=1000+i,area=1000+i,x=0,y=0}
        g.incoming[i]={};g.outgoing[i]={}
       end
       function g:Edge(a,b,cost,label)
        local e={a=self.nodes[a],b=self.nodes[b],cost=cost,label=label or(a..' -> '..b)}
        self.outgoing[a][#self.outgoing[a]+1]=e;self.incoming[b][#self.incoming[b]+1]=e
       end
       return g
      end
      function Goal(id)return {map=1000+id,area=1000+id,x=0,y=0}end
      function EqualBook(a,b)
       if type(a)~=type(b)then return false end;if type(a)~='table'then return a==b end
       for k,v in pairs(a)do if not EqualBook(v,b[k])then return false end end
       for k in pairs(b)do if a[k]==nil then return false end end;return true
      end
    ''')
    return v

class RouteHeapTests(unittest.TestCase):
    def test_equal_cost_forward_and_reverse_paths_keep_lowest_node_tie(self):
        outputs=[]
        for old in [True,False]:
            v=tree_game(old);v.execute(b'''local g=TreeGraph(4);g:Edge(1,2,1);g:Edge(1,3,1);g:Edge(2,4,1);g:Edge(3,4,1)
              Forward=NativeTree(g,Goal(1),true);Reverse=NativeTree(g,Goal(4),false)
            ''');outputs.append([plain(v.globals().Forward),plain(v.globals().Reverse)])
        self.assertEqual(*outputs);self.assertEqual(2,outputs[0][0]['steps']['4']['a']['id'])
        self.assertEqual(2,outputs[0][1]['steps']['1']['b']['id']);self.assertEqual(2,outputs[0][0]['costs']['4'])

    def test_decreased_existing_key_moves_ahead_of_equal_cost_larger_id(self):
        v=tree_game();v.execute(b'''local g=TreeGraph(5);g:Edge(1,2,1);g:Edge(1,3,3);g:Edge(1,4,2)
          g:Edge(2,3,1);g:Edge(3,5,1);g:Edge(4,5,1)
          Result=NativeTree(g,Goal(1),true)''')
        r=plain(v.globals().Result);self.assertEqual(2,r['costs']['3']);self.assertEqual(3,r['costs']['5'])
        self.assertEqual(3,r['steps']['5']['a']['id'])

    def test_relaxation_epsilon_below_at_above_boundary_keeps_original_steps(self):
        for delta,owner in [(0,2),(.0000005,2),(.000001,2),(.0000015,3),(.000002,3)]:
            with self.subTest(case={0:'equal',.0000005:'below',.000001:'at',.0000015:'above',.000002:'larger'}[delta]):
                outputs=[]
                for old in [True,False]:
                    v=tree_game(old);v.globals().Delta=delta
                    v.execute(b'''local g=TreeGraph(4);g:Edge(1,2,0);g:Edge(1,3,0);g:Edge(2,4,2);g:Edge(3,4,2-Delta)
                      Result=NativeTree(g,Goal(1),true)''');outputs.append(plain(v.globals().Result))
                self.assertEqual(*outputs);self.assertEqual(owner,outputs[0]['steps']['4']['a']['id'])
                self.assertEqual(2 if owner==2 else 2-delta,outputs[0]['costs']['4'])

    def test_empty_singleton_zero_cycles_and_unreachable_nodes_keep_complete_original_result(self):
        for count in [0,1,6]:
            with self.subTest(node_count=count):
                outputs=[]
                for old in [True,False]:
                    v=tree_game(old);v.globals().Count=count
                    v.execute(b'''local g=TreeGraph(Count)
                      if Count>1 then g:Edge(1,2,0);g:Edge(2,1,0);g:Edge(2,3,1);g:Edge(3,4,0);g:Edge(4,3,0)end
                      Result=NativeTree(g,Goal(1),true)''');outputs.append(plain(v.globals().Result))
                self.assertEqual(*outputs);self.assertEqual({'goal','costs','steps'},set(outputs[0]))
                if count==0:self.assertEqual({},outputs[0]['costs'])
                elif count==1:self.assertEqual({'1':0},outputs[0]['costs'])
                else:
                    self.assertEqual({'1':0,'2':0,'3':1,'4':1},outputs[0]['costs']);self.assertNotIn('6',outputs[0]['steps'])

    def test_infinite_initial_cost_is_retained_and_can_later_become_reachable(self):
        outputs=[]
        for old in [True,False]:
            v=tree_game(old);v.execute(b'''local g=TreeGraph(3);g.nodes[2].area=1001;g.nodes[2].map=1001;g.nodes[2].x=1e308
              Before=NativeTree(g,Goal(1),true);g:Edge(1,2,4);g:Edge(2,3,2);After=NativeTree(g,Goal(1),true)
            ''');outputs.append([plain(v.globals().Before),plain(v.globals().After)])
        self.assertEqual(*outputs);self.assertEqual(float('inf'),outputs[0][0]['costs']['2'])
        self.assertEqual(4,outputs[0][1]['costs']['2']);self.assertEqual(6,outputs[0][1]['costs']['3'])

    def test_complete_real_shipped_forward_reverse_trees_match_frozen_minimum_scan(self):
        for faction in ['Alliance','Horde']:
            for rank,cold in [(150,False),(300,True)]:
                with self.subTest(faction=faction,riding_rank=rank):
                    outputs=[]
                    for old in [True,False]:
                        v=tree_game(old,faction=faction,rank=rank,cold=cold)
                        v.execute(b'''local g=NativeGraph();local x,y=Nx.Map:GWP(4003,41,62)
                          local goal={map=4003,area=4003,x=x,y=y}
                          Result={forward=NativeTree(g,goal,true),reverse=NativeTree(g,goal,false)}''');outputs.append(plain(v.globals().Result))
                    self.assertTrue(outputs[0]==outputs[1],'Complete native cost/step dictionaries differ')

    def test_real_tree_reduces_lua_instruction_work_and_keeps_complete_result(self):
        outputs=[];work=[]
        for old in [True,False]:
            v=tree_game(old);v.execute(b'''local g=NativeGraph();local x,y=Nx.Map:GWP(4003,41,62)
              Instructions=0;debug.sethook(function()Instructions=Instructions+100 end,'',100)
              Result=NativeTree(g,{map=4003,area=4003,x=x,y=y},true);debug.sethook()
            ''');outputs.append(plain(v.globals().Result));work.append(v.globals().Instructions)
        self.assertTrue(outputs[0]==outputs[1],'Complete tree differs while measuring VM work')
        self.assertLess(work[1],work[0]*.7)

    def test_heap_and_positions_release_when_returned_tree_is_still_alive(self):
        v=tree_game();v.execute(b'''local g=NativeGraph();Weak=setmetatable({},{__mode='v'});Captured={}
          local x,y=Nx.Map:GWP(4003,41,62)
          debug.sethook(function()
           if debug.getinfo(2,'f').func~=NativeTree then return end
           for i=1,30 do local name,value=debug.getlocal(2,i);if not name then break end
            if(name=='heap'or name=='positions')and type(value)=='table'then Weak[name]=value;Captured[name]=true end
           end
          end,'l')
          Result=NativeTree(g,{map=4003,area=4003,x=x,y=y},true);debug.sethook()
          collectgarbage('collect');collectgarbage('collect')
        ''')
        self.assertEqual({'heap':True,'positions':True},plain(v.globals().Captured))
        self.assertEqual({},plain(v.globals().Weak));self.assertGreater(len(plain(v.globals().Result)['costs']),0)

    def test_seeded_directed_graphs_with_zero_tiny_equal_costs_match_all_old_steps(self):
        for size in [2,7,31,64,200]:
            with self.subTest(node_count=size):
                outputs=[]
                for old in [True,False]:
                    v=tree_game(old);v.globals().Size=size
                    v.execute(b'''local seed=12345+Size;local function nextValue()seed=(seed*48271)%2147483647;return seed end
                      local g=TreeGraph(Size);local weights={0,.000001,.000002,.5,1,2,3,8}
                      for a=1,Size do for b=1,Size do
                       if a~=b and nextValue()%11==0 then g:Edge(a,b,weights[nextValue()%#weights+1])end
                      end end
                      Result={forward=NativeTree(g,Goal(1),true),reverse=NativeTree(g,Goal(Size),false)}
                    ''');outputs.append(plain(v.globals().Result))
                self.assertTrue(outputs[0]==outputs[1],'Complete seeded graph costs/steps differ from frozen original')

    def test_public_plan_and_estimate_remain_synchronous_inside_native_pcall(self):
        outputs=[]
        for old in [True,False]:
            v=tree_game(old);v.execute(b'''OK,Actions,Destination=pcall(plan,4003,41,62,2020,77.5,53.5)
              CostOK,Value,Reason=pcall(Cost,4003,41,62,2020,77.5,53.5)
              Result={ok=OK,actions=Actions,destination=Destination,costOK=CostOK,cost=Value,reason=Reason}
            ''');outputs.append(plain(v.globals().Result))
        self.assertEqual(*outputs);self.assertTrue(outputs[0]['ok']);self.assertTrue(outputs[0]['costOK'])
        self.assertGreater(outputs[0]['cost'],0);self.assertEqual('Portal to Stormwind',outputs[0]['actions']['1']['label'])

if __name__=='__main__':unittest.main()
