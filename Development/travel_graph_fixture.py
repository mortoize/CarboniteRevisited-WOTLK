"""Actual shipped map/transport startup and Travel; model native API capabilities.

No Source/Developer, old archive, installed game or user SavedVariables needed.
"""
import os,zipfile
from pathlib import Path
from lupa.lua51 import LuaRuntime,lua_type
HERE=Path(__file__).parent

def game(reference=False,faction='Alliance',rank=150,cold=False,level=80,crystal=False):
    archive=os.environ.get('MCR_TRAVEL_TEST_ARCHIVE')
    source=Path(os.environ.get('MCR_TRAVEL_TEST_SOURCE',HERE.parent/'Source/ElvUI_CarboniteRevisited'))
    def read(name):
        if archive:
            with zipfile.ZipFile(archive)as z:return z.read('ElvUI_CarboniteRevisited/'+name)
        return (source/name).read_bytes()
    v=LuaRuntime(encoding=None,unpack_returned_tuples=True)
    v.execute((HERE/'tests/travel_native_api.lua').read_bytes())
    v.globals().FACTION=faction.encode();v.globals().LEVEL=level;v.globals().RANK=rank;v.globals().COLD=cold;v.globals().CRYSTAL=crystal
    v.execute(b"function UnitFactionGroup()return FACTION end;function UnitLevel()return LEVEL end;function IsSpellKnown(id)return id==54197 and COLD end")
    v.execute(read('Bootstrap.lua'),b'ElvUI_CarboniteRevisited',v.table())
    for name in ['Legacy/Localization.lua','Legacy/Engine.lua','CoreFixes.lua','MapRuntime.lua']:v.execute(read(name),name='@'+name)
    v.execute((HERE/'tests/travel_native_map.lua').read_bytes())
    v.execute(b"Nx.War.SkR=RANK;MCR.Database={completed={[12790]=CRYSTAL}}")
    oracle=reference if isinstance(reference,str)else 'travel_s46_before.lua'
    v.execute((HERE/'tests'/oracle).read_bytes()if reference else read('Travel.lua'),name='@Travel.lua')
    v.execute(b'''
      function Upvalue(fn,name)
       for i=1,100 do local k,value=debug.getupvalue(fn,i);if not k then break end;if k==name then return value,i end end
       error('missing upvalue '..name)
      end
      NativeGraph=Upvalue(MCR.Travel.Plan,'currentGraph');NativeTree=Upvalue(MCR.Travel.Plan,'shortestTree')
      local build=Upvalue(NativeGraph,'buildGraph');local movement,index=Upvalue(build,'movement');MovementCalls=0
      debug.setupvalue(build,index,function(...)MovementCalls=MovementCalls+1;return movement(...)end)
      function RestoreMovementCounter()debug.setupvalue(build,index,movement)end
      function GraphBook()
       local g=NativeGraph();return {nodes=g.nodes,incoming=g.incoming,outgoing=g.outgoing,open=g.open,
        ground=g.ground,fly=g.fly,rank=g.rank,cold=g.cold,level58=g.level58,crystal=g.crystal,faction=g.faction}
      end
      function Cost(sm,x,y,dm,u,v)
       local a,b=Nx.Map:GWP(sm,x,y);local c,d=Nx.Map:GWP(dm,u,v)
       return MCR.Travel:Estimate(sm,a,b,dm,c,d)
      end
      function RouteBook()
       local out={};for _,r in ipairs({{4003,41,62,2020,77.5,53.5},{2020,21,55,1003,24,55},
         {4003,55,46,4002,16,43},{4002,16,43,4003,55,46},{4003,60,48,4012,54,30},
         {1018,56,86,1018,56,80},{3002,55,45,3005,60,60},{2004,55,45,3002,55,45}})do
        local actions,goal=plan(unpack(r));local cost,reason=Cost(unpack(r))
        out[#out+1]={actions=actions,goal=goal,cost=cost,reason=reason}
       end;return out
      end
    ''')
    return v


def plain(value):
    if lua_type(value)=='table':return{str(k.decode('utf-8','replace')if isinstance(k,bytes)else k):plain(v)for k,v in value.items()}
    if isinstance(value,bytes):return value.decode('utf-8','replace')
    if isinstance(value,tuple):return[plain(x)for x in value]
    return value
