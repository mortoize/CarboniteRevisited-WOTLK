"""Actual shipped gather data and native layer storage, failure/recovery and diagnostics."""
from pathlib import Path
import importlib,os,re,unittest,zipfile
import resource_fixture,geometry_fixture
ROOT=Path(__file__).resolve().parents[1]
def game(engine):
 resource_fixture.LuaRuntime=importlib.import_module('lupa.'+engine).LuaRuntime
 v=geometry_fixture.game(shipped=True)
 archive=os.environ.get('MCR_RESOURCE_TEST_ARCHIVE')
 if archive:
  with zipfile.ZipFile(archive)as z:text=z.read('ElvUI_CarboniteRevisited/Legacy/Engine.lua').decode('latin1')
 else:text=(ROOT/'Source/ElvUI_CarboniteRevisited/Legacy/Engine.lua').read_text('latin1')
 for name in ('IIT','AIP','SIT','SITC','SITAS'):
  start=text.index('function Nx.Map:'+name+'(');end=re.search(r'^function ',text[start+1:],re.M)
  v.execute(text[start:start+1+end.start()])
 v.execute('''function wipe(t)for k in pairs(t)do t[k]=nil end;return t end
  Map.Dat={};Map.CFW=function()return false end
  for _,key in ipairs({'IIT','AIP','SIT','SITC','SITAS'})do Map[key]=Nx.Map[key]end
  Map.RMI=2010;Map.GOp.MapIconGatherAtScale=.5;Map.ScD=.49
  Settings.mode='custom';Settings.showH=true;Settings.showM=true
  MCR.Gathering:Render(Guide)
 ''');return v
class GatherRecoveryTests(unittest.TestCase):
 def test_error_retry_layer_wipe_and_replacement_use_actual_native_pool(self):
  for engine in ('lua51','luajit21'):
   v=game(engine);v.execute('''local G=MCR.Gathering;local n=Map.Dat['!MCRGather'].Num;assert(n>300)
    Guide.MCRGatherSignature=nil;local add=Map.AIP;Map.AIP=function()error('synthetic draw failure')end
    assert(not pcall(G.Render,G,Guide));assert(not Guide.MCRGatherSignature)
    Map.AIP=add;G:Render(Guide);assert(Map.Dat['!MCRGather'].Num==n)
    local old=Map.Dat['!MCRGather'];Map:IIT('!MCRGather','WP','',12,12)
    assert(Map.Dat['!MCRGather']==old);G:Render(Guide);assert(old.Num==n)
    Map.Dat['!MCRGather']=nil;G:Render(Guide);assert(Map.Dat['!MCRGather'].Num==n)
    G:PrintStatus();assert(#Messages==3 and Messages[1]:find('threshold=0.5',1,true))
    assert(Guide.MCRGatherDiagnostics.status=='ready'and Guide.MCRGatherDiagnostics.emitted==n)''')
 def test_source_recovery_settings_zoom_and_invalid_map(self):
  for engine in ('lua51','luajit21'):
   v=game(engine);v.execute('''local G=MCR.Gathering;local original=MCR.GatherDatabase.nodes
    MCR.GatherDatabase.nodes=nil;G:Render(Guide);assert(not Guide.MCRGatherSignature and Guide.MCRGatherDiagnostics.status=='waiting')
    MCR.GatherDatabase.nodes=original;G:Render(Guide);assert(Map.Dat['!MCRGather'].Num>0)
    Map.GOp.MapIconGatherAtScale=.25;G:Render(Guide);assert(Map.Dat['!MCRGather'].AtS==.25)
    Settings.showH=false;Settings.showM=false;G:Render(Guide);assert(Map.Dat['!MCRGather'].Num==0)
    assert(Guide.MCRGatherDiagnostics.category>0)
    Settings.showH=true;G:Render(Guide);assert(Map.Dat['!MCRGather'].Num>0)
    Map.RMI=-1;G:Render(Guide);assert(Map.Dat['!MCRGather'].Num==0 and not Guide.MCRGatherSignature)
    Map.RMI=2010;G:Render(Guide);assert(Map.Dat['!MCRGather'].Num>0)''')
if __name__=='__main__':unittest.main(verbosity=2)
