"""Conservative bounds preserve exact floor/edge decisions and avoid remote polygons."""
from pathlib import Path
import os,unittest,zipfile
from lupa.lua51 import LuaRuntime
ROOT=Path(__file__).resolve().parents[1]/'Source/ElvUI_CarboniteRevisited'
def read(name):
    archive=os.environ.get('CARBONITE_TEST_ARCHIVE')
    if archive:
        with zipfile.ZipFile(archive) as z:return z.read('MCR_IndoorData/IndoorPaths.lua' if name=='Database/IndoorPaths.lua' and 'MCR_IndoorData/IndoorPaths.lua' in z.namelist() else 'ElvUI_CarboniteRevisited/'+name).decode('utf-8-sig')
    if name=='Database/IndoorPaths.lua':return (ROOT.parent/'MCR_IndoorData/IndoorPaths.lua').read_text('utf-8-sig')
    return (ROOT/name).read_text('utf-8-sig')
def env():
    l=LuaRuntime(unpack_returned_tuples=True);l.execute('MortoizeCarboniteRevisited={}')
    l.execute(read('Indoor.lua'));l.execute('''I=MortoizeCarboniteRevisited.Indoor
      function square(x,y,z)return x..','..y..','..z..';'..(x+10)..','..y..','..z..';'..(x+10)..','..(y+10)..','..z..';'..x..','..(y+10)..','..z..'~0,0,0,0'end
      function plain(p)local t={};for i,v in ipairs(p)do t[i]={v=v.v,next=v.next,gate=v.gate}end;return t end''');return l
class IndoorBoundsTests(unittest.TestCase):
    def test_remote_polygons_are_rejected_before_expensive_inclusion(self):
        l=env();l.execute('''local a={};for n=1,1000 do a[n]=square(n*20,0,0)end
          local p=I:Decode({data=table.concat(a,'|')});local contains=I.Contains;local calls=0
          I.Contains=function(self,...)calls=calls+1;return contains(self,...)end
          local id,z=I:Locate(p,25,5);assert(id==1 and z==0 and calls==1)
          calls=0;assert(I:Locate(p,-50,-50)==nil and calls==0)''')
    def test_floor_overlap_edges_and_negative_results_match_exhaustive_search(self):
        l=env();l.execute('''local p=I:Decode({data=square(0,0,0)..'|'..square(0,0,8)..'|'..square(30,0,2)})
          local q=plain(p)
          for _,previous in ipairs({false,0,7,9})do
           for _,x in ipairs({-.01,-.005,-.003,0,.001,5,10,10.003,10.005,10.02,25,30,40,50})do
            for _,y in ipairs({-.01,-.003,0,5,10,10.003,10.01,50})do
             local a,b=I:Locate(p,x,y,previous or nil);local c,d=I:Locate(q,x,y,previous or nil)
             assert(a==c and b==d,'bounds changed a floor or edge')
            end
           end
          end
          local id,reason=I:Locate(p,5,5);assert(id==nil and reason=='floor')
          assert(I:Locate(p,5,5,7)==2)''')
    def test_real_dalaran_geometry_matches_exhaustive_vertex_and_far_point_samples(self):
        l=env();l.execute(read('Database/IndoorPaths.lua'))
        l.execute('''local count=0
          for _,r in ipairs(MortoizeCarboniteRevisited.IndoorRecords)do
           if r.zone=='Dalaran' and count<3 then
            count=count+1;local p=I:Decode(r);local q=plain(p)
            for n=1,#p,math.max(1,math.floor(#p/20))do
             local v=p[n].v[1]
             for _,offset in ipairs({0,.004,-.004,10000})do
              local x,y=v[1]+offset,v[2]+offset
              local a,b=I:Locate(p,x,y,v[3]);local c,d=I:Locate(q,x,y,v[3]);assert(a==c and b==d)
             end
            end
           end
          end;assert(count==3)''')
if __name__=='__main__':unittest.main()
