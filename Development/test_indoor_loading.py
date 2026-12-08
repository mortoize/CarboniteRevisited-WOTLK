"""First-use indoor geometry loading preserves all pinned coordinates."""
from pathlib import Path
import unittest
from lupa.lua51 import LuaRuntime
ROOT=Path(__file__).resolve().parents[1]/'Source'
def env():
 l=LuaRuntime(unpack_returned_tuples=True);l.execute('MortoizeCarboniteRevisited={};loads=0')
 l.execute((ROOT/'ElvUI_CarboniteRevisited/Database/IndoorIndex.lua').read_text('utf-8-sig'))
 l.execute((ROOT/'ElvUI_CarboniteRevisited/Indoor.lua').read_text('utf-8-sig'))
 def load(name):
  l.execute('loads=loads+1');l.execute((ROOT/'MCR_IndoorData/IndoorPaths.lua').read_text('utf-8-sig'));return True
 l.globals().LoadAddOn=load
 l.execute("""
  M=MortoizeCarboniteRevisited;I=M.Indoor;r=M.IndoorIndex[1]
  map={MWI={[1]={Ove1=r.zone,MaL1=r.floor}},GZP=function()return r.x*100,r.y*100 end}
  target={MaI=1,TMX=0,TMY=0,TaN1=r.name}
 """);return l
class IndoorLoadingTests(unittest.TestCase):
 def test_no_geometry_on_cold_load_or_unrelated_destination_then_loads_exact_record_once(self):
  l=env();l.execute("""
   assert(not M.IndoorRecords and loads==0)
   local zone=map.MWI[1].Ove1;map.MWI[1].Ove1='Unmapped zone'
   assert(I:FindRecord(map,target)==nil and loads==0)
   map.MWI[1].Ove1=zone;local found=I:FindRecord(map,target)
   assert(found and found.id==3497 and found.name=='Kilxx' and #found.data>1000 and loads==1)
   assert(I:FindRecord(map,target)==found and loads==1 and I.dataState=='ready')
   assert(#M.IndoorIndex==#M.IndoorRecords)
   for index,meta in ipairs(M.IndoorIndex)do
    local record=M.IndoorRecords[index]
    for key,value in pairs(meta)do assert(record[key]==value,'metadata differs: '..key)end
   end
  """)
 def test_missing_or_disabled_package_has_explicit_error_and_never_looks_ready(self):
  for reason in ['MISSING','DISABLED']:
   with self.subTest(reason=reason):
    l=env();l.globals().LoadAddOn=lambda name:(False,reason)
    l.execute("assert(I:FindRecord(map,target)==nil and I.dataState=='error'and not M.IndoorRecords)")
    self.assertEqual(l.globals().I.dataError,reason)
    l.execute("""
     map.RMI=1;map.MCRPositionReady=true
     function map:ITCZ()return 1 end
     local pin,handled=I:Next(map,target)
     assert(pin==nil and handled==true and I:BlocksArrival(map,target))
     assert(I:ApproachIssue(map,target)=='passage')
     pin,handled=I:Next(map,target);assert(pin==nil and handled==true)
     map.MWI[2]={Ove1='Unmapped zone',MaL1=0}
     pin,handled=I:Next(map,{MaI=2,TMX=0,TMY=0})
     assert(pin==nil and handled==nil and map.MCRIndoor==nil)
    """)
 def test_pure_data_load_remains_available_in_combat_without_protected_operations(self):
  l=env();l.execute("function InCombatLockdown()return true end;assert(I:FindRecord(map,target).name=='Kilxx'and loads==1)")
if __name__=='__main__':unittest.main()
