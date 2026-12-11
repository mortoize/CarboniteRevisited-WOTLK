"""Current giver work completes under noise; atomic native inputs stay fresh."""
import unittest
from rebuild_fixture import game as rebuild_game,plain

def game(old=False):
 v=rebuild_game(reference='quest_provider_s52_before.lua'if old else False,native_fixes=True)
 v.execute(b'''
  function AtGivers()
   db:ScheduleRefresh(0,'locations');db:StartRefresh()
   for i=1,2500 do db:StepRefresh();if db.job and db.job.locationsDone then return end end
   error('giver phase not reached')
  end
  function Book()
   local function index(input)
    local result={}
    for id,q in pairs(input)do
     local row={owner=q.MCRId and q.MCRRecord==records[q.MCRId]or false,
      alias=q.MCRId and db.native[q.MCRId]==q or false,fields={}}
     for k,v in pairs(q)do if k~='MCRRecord'then
      assert(type(v)~='table'and type(v)~='function');row.fields[k]=v
     end end
     result[id]=row
    end;return result
   end
   return {available=db.available,offerable=db.offerable,accepted=db.accepted,completed=db.completed,
    ready=db.completionReady,groups=Nx.Que.QGi,itq=index(Nx.Que.ITQ),que1=index(Nx.Que1),native=index(db.native),
    rows=B:AvailableQuests(),guide=MCR.QuestGivers:Candidates()}
  end
  function ChangeNative(kind)
   if kind=='poi'then InsertNativePOI()
   elseif kind=='itq_only'then InsertNativePOI();Nx.Que1[(65000+7)*2-3]=nil
   elseif kind=='encoded_only'then InsertNativePOI();Nx.Que.ITQ[65000]=nil;Nx.Que.ITQ[-65000]=nil
   elseif kind=='replace'then
    local replacement={};for k,v in pairs(db.native[783])do replacement[k]=v end
    replacement.RuntimeWitness='current native source'
    db.native[783]=replacement;Nx.Que.ITQ[783]=replacement;Nx.Que1[(783+7)*2-3]=replacement
   elseif kind=='remove'then db.native[783]=nil;Nx.Que.ITQ[783]=nil;Nx.Que1[(783+7)*2-3]=nil end
   if kind=='remove_itq'then Nx.Que.ITQ[783]=nil elseif kind=='remove_encoded'then Nx.Que1[(783+7)*2-3]=nil end
  end
 ''')
 return v

def exact(value):
 from lupa.lua51 import lua_type
 if lua_type(value)=='table':return{(b's:'+k if isinstance(k,bytes)else('n:'+str(k)).encode()):exact(v)for k,v in value.items()}
 return value

class GiverBudgetTests(unittest.TestCase):
 def test_dense_identical_requirement_events_commit_current_results_before_quiet(self):
  v=game();v.execute(b'''local revision=db.revision;Burst('requirements',160,12)
   During=db.revision-revision;testTime=testTime+.3;Drain();Result=Book()
  ''')
  self.assertGreater(v.globals().During,0)
  old=game(True);old.execute(b'Result=Book()');self.assertTrue(exact(old.globals().Result)==exact(v.globals().Result),'Complete native books differ')

 def test_every_original_gop_call_argument_order_and_complete_result_is_preserved(self):
  books=[]
  for old in [True,False]:
   v=game(old);v.execute(b'''Calls={};local native=Nx.Que.GOP
    Nx.Que.GOP=function(self,q,wire)Calls[#Calls+1]={id=q.MCRId,wire=wire,same=self==Nx.Que};return native(self,q,wire)end
    db:ScheduleRefresh(0,'requirements');Drain();Result={calls=Calls,book=Book()}
   ''');books.append(exact(v.globals().Result))
  self.assertTrue(books[0]==books[1],'Complete calls and native books differ');self.assertGreater(len(books[1][b's:calls']),1000)

 def test_late_actual_native_poi_and_source_membership_changes_survive_all_indexes(self):
  for kind in ['poi','itq_only','encoded_only','replace','remove','remove_itq','remove_encoded']:
   with self.subTest(change=kind):
    v=game();v.globals().Kind=kind.encode();v.execute(b'AtGivers();ChangeNative(Kind);Drain();Result=Book()')
    old=game(True);old.globals().Kind=kind.encode();old.execute(b"ChangeNative(Kind);db:ScheduleRefresh(0,'locations');Drain();Result=Book()")
    self.assertTrue(exact(old.globals().Result)==exact(v.globals().Result),'Complete current native books differ')

 def test_processed_header_change_restarts_before_publishing_old_giver_coordinates(self):
  v=game();v.execute(b'''local native=Nx.Que.GOP
   Nx.Que.GOP=function(self,q,wire)local n,z,x,y=native(self,q,wire)
    if z and x and y and not Processed then Processed=q.MCRId end;return n,z,x,y end
   db:ScheduleRefresh(0,'requirements');db:StartRefresh()
   local clock=0;function debugprofilestop()clock=clock+.6;return clock end
   for i=1,15000 do db:StepRefresh();if Processed then break end end
   ID=Processed;assert(ID);Nx.Que.ITQ[ID][2]=string.char(36)..'x';debugprofilestop=nil;Drain();Result=Book()
  ''')
  old=game(True);old.globals().ID=v.globals().ID;old.execute(b"Nx.Que.ITQ[ID][2]=string.char(36)..'x';db:ScheduleRefresh(0,'requirements');Drain();Result=Book()")
  self.assertTrue(exact(old.globals().Result)==exact(v.globals().Result),'Complete header recovery native books differ')

 def test_replaced_live_index_root_remains_the_current_owner_after_recovery(self):
  v=game();v.execute(b'''db:ScheduleRefresh(0,'requirements');db:StartRefresh()
   db:StepRefresh();local replacement={};for id,q in pairs(Nx.Que.ITQ)do replacement[id]=q end
   Nx.Que.ITQ=replacement;Drain();Same=Nx.Que.ITQ==replacement;Result=Book()
  ''')
  self.assertTrue(v.globals().Same)
  old=game(True);old.execute(b'''local replacement={};for id,q in pairs(Nx.Que.ITQ)do replacement[id]=q end
   Nx.Que.ITQ=replacement;db:ScheduleRefresh(0,'requirements');Drain();Result=Book()
  ''');self.assertTrue(exact(old.globals().Result)==exact(v.globals().Result),'Complete recovered native books differ')

 def test_changed_decoder_owner_does_not_publish_a_mixed_generation_of_groups(self):
  v=game();v.execute(b'''local native=Nx.Que.GOP
   Nx.Que.GOP=function(self,q,wire)local n,z,x,y=native(self,q,wire)
    if z and x and y then Processed=true end;return n,z,x,y end
   db:ScheduleRefresh(0,'requirements');db:StartRefresh()
   local clock=0;function debugprofilestop()clock=clock+.6;return clock end
   for i=1,15000 do db:StepRefresh();if Processed then break end end
   Nx.Que.GOP=function(self,q,wire)local n,z,x,y=native(self,q,wire);return n,z,x and x+1,y end
   debugprofilestop=nil;Drain();Groups=Nx.Que.QGi
  ''')
  old=game(True);old.execute(b'''local native=Nx.Que.GOP
   Nx.Que.GOP=function(self,q,wire)local n,z,x,y=native(self,q,wire);return n,z,x and x+1,y end
   db:ScheduleRefresh(0,'requirements');Drain();Groups=Nx.Que.QGi
  ''')
  self.assertEqual(exact(old.globals().Groups),exact(v.globals().Groups))

 def test_superseded_finished_database_step_preserves_the_new_real_job(self):
  v=game();v.execute(b'''local old={generation=db.generation}
   old.thread=coroutine.create(function()db:ScheduleRefresh(0,'requirements');db:StartRefresh();New=db.job end)
   db.job=old;OK,Failure=pcall(db.StepRefresh,db);Same=db.job==New
  ''')
  self.assertTrue(v.globals().OK,str(v.globals().Failure));self.assertTrue(v.globals().Same)

 def test_superseded_suspended_database_step_stops_resuming_the_old_thread(self):
  v=game();v.execute(b'''Resumes=0;local old={generation=db.generation}
   old.thread=coroutine.create(function()db:ScheduleRefresh(0,'requirements');db:StartRefresh();New=db.job
    while true do Resumes=Resumes+1;coroutine.yield()end end)
   db.job=old;db:StepRefresh();Same=db.job==New
  ''')
  self.assertTrue(v.globals().Same);self.assertEqual(1,v.globals().Resumes)

 def test_superseded_failed_step_reports_original_error_once_and_preserves_new_job(self):
  v=game();v.execute(b'''local marker={};Errors=0
   function geterrorhandler()return function(err)Errors=Errors+1;SameError=err==marker end end
   local old={generation=db.generation};old.thread=coroutine.create(function()
    db:ScheduleRefresh(0,'requirements');db:StartRefresh();New=db.job;error(marker,0)end)
   db.job=old;db:StepRefresh();Same=db.job==New;Loading=db.state=='loading'
  ''')
  self.assertEqual(1,v.globals().Errors);self.assertTrue(v.globals().SameError);self.assertTrue(v.globals().Same);self.assertTrue(v.globals().Loading)

 def test_unknown_opaque_oversize_or_non_string_inputs_keep_exact_original_calls_and_output(self):
  for kind in ['opaque_index','opaque_row','oversize','non_string','opaque_encoded_index','oversize_encoded_index']:
   with self.subTest(fallback=kind):
    books=[]
    for old in [True,False]:
     v=game(old);v.globals().Kind=kind.encode();v.execute(b'''local q=Nx.Que.ITQ[783]
      if Kind=='opaque_index'then setmetatable(Nx.Que.ITQ,{__metatable=false})
      elseif Kind=='opaque_row'then setmetatable(q,{__metatable=false})
      elseif Kind=='oversize'then for i=1,17000 do Nx.Que.ITQ[-100000-i]=q end
      elseif Kind=='non_string'then Nx.Que.ITQ[-60000]={[2]=false}
      elseif Kind=='opaque_encoded_index'then setmetatable(Nx.Que1,{__metatable=false})
      elseif Kind=='oversize_encoded_index'then for i=1,17000 do Nx.Que1[-100000-i]=q end end
      Calls={};local native=Nx.Que.GOP
      Nx.Que.GOP=function(self,q,wire)Calls[#Calls+1]={q.MCRId,wire};return native(self,q,wire)end
      db:ScheduleRefresh(0,(Kind=='opaque_encoded_index'or Kind=='oversize_encoded_index')and'locations'or'requirements');Drain();Result={calls=Calls,book=Book()}
     ''');books.append(exact(v.globals().Result))
    self.assertTrue(books[0]==books[1],'Complete fallback calls and native books differ')

 def test_cancelled_main_releases_transient_native_proofs_while_published_rows_survive(self):
  v=game();v.execute(b'''AtGivers();local job=db.job;HadProof=job and job.giverProof~=nil
   Weak=setmetatable({job=job,source=job and job.nativeProof,giver=job and job.giverProof},{__mode='v'});job=nil
   db.frame:Fire('OnEvent','ZONE_CHANGED');collectgarbage('collect');collectgarbage('collect');Rows=B:AvailableQuests()
  ''')
  self.assertTrue(v.globals().HadProof);self.assertEqual({},plain(v.globals().Weak));self.assertGreater(len(plain(v.globals().Rows)),0)

 def test_16385th_native_member_withdraws_bounded_proof_and_releases_the_old_graph(self):
  v=game();v.execute(b'''local count=0;for _ in pairs(Nx.Que.ITQ)do count=count+1 end
   for i=count+1,16385 do Nx.Que.ITQ[-100000-i]=Nx.Que.ITQ[783]end
   local original=pairs;Seen=0
   pairs=function(input)local iter,state,key=original(input)
    if input~=Nx.Que.ITQ then return iter,state,key end
    return function(s,k)local id,native=iter(s,k);if id~=nil then Seen=Seen+1 end;return id,native end,state,key end
   db:ScheduleRefresh(0,'requirements');db:StartRefresh();local clock=0
   function debugprofilestop()clock=clock+.6;return clock end
   local saved
   for i=1,25000 do
    db:StepRefresh();local proof=db.job and db.job.giverProof
    if proof and not saved then saved=setmetatable({proof=proof,entries=proof.entries},{__mode='v'})end
    if Seen>=16385 then break end
   end
   AtLimit=Seen>=16385;NoProof=db.job and db.job.giverProof==nil;Weak=saved
   collectgarbage('collect');collectgarbage('collect')
  ''')
  self.assertTrue(v.globals().AtLimit);self.assertTrue(v.globals().NoProof);self.assertEqual({},plain(v.globals().Weak))

if __name__=='__main__':unittest.main()
