"""Replay the actual map initializer with stock and extended GetMapZones lists."""
from pathlib import Path
import unittest

from lupa import lua51, luajit21

ENGINE = Path(__file__).resolve().parents[1] / "Source/ElvUI_CarboniteRevisited/Legacy/Engine.lua"


def replay(runtime, engine, names):
    vm = runtime.LuaRuntime()
    vm.globals().zones = vm.table_from(names)
    vm.execute("""
        Nx={V30=true,Map={MWI={},MaI2={},ZoO={lakewintergrasp={}}},Zon1={},ZoC={},
            MWH={},MWH2={},Que={ULR=function() return 0,0,1,1 end}}
        NXlMapNames,NXlMapWGOverlayName,NXlMapSubNames={Alpha="AlphaLocal"},"wg",{}
        tinsert,strsub,strfind,format=table.insert,string.sub,string.find,string.format
        function strsplit(sep,s)
            local i=s:find(sep,1,true)
            if i then return s:sub(1,i-1),strsplit(sep,s:sub(i+1)) end
            return s
        end
        function GetMapZones(c) if c==1 then return unpack(zones) end end
        local m=Nx.Map
        for _,c in ipairs({1,2,3,4,9}) do m.MaI2[c]={X=0,Y=0} end
        m.MWI[1001]={1,0,0,Nam="Alpha"}
        m.MWI[1002]={1,1,1,Nam="Beta",Ove1="overlay"}
        m.MWI[4001]={1,0,0,Nam="Dalaran Underbelly"}
        m.MWI[9001]={1,0,0,Nam="BG"}
        function m:GWCI(c) if c==1 then return "Test" end end
        function m:GMND() return "","" end
        function m:GWZ(id) return self.MWI[id] end
        function m:GWP(id,x,y) return x,y end
        function m:GeM() return self end
        function m:GCMI() return 1001 end
    """)
    for sig in ("Map:InT1", "Map:InH", "Map:GWZI", "Map:CZ2MI", "TTSTCZXY"):
        start = engine.index("function Nx" + (":" if sig=="TTSTCZXY" else ".") + sig + "(")
        vm.execute(engine[start:engine.index("\nfunction ", start+1)])
    vm.execute("""
        local m=Nx.Map
        m:InT1()
        m:InH()
        assert(m.CZ2I[1][0]==1000 and Nx.MNTI1["Tempest Keep"]==13093)
        assert(Nx.MOTMI.overlay==1002 and Nx.MITN[1002]=="Beta")
        assert(Nx.MNTI1.AlphaLocal==1001 and Nx.MITN[9001]=="BG")
        assert(m.NTMI[1]==4001)
        assert(#m.WoH==2 and m.WoH[2].MaI==1002)
        for k,name in ipairs(zones) do
            local id=m:CZ2MI(1,k)
            if name=="AlphaLocal" or name=="Beta" then
                assert(id==Nx.MNTI1[name] and m.MWI[id].Zon==k and m.MWI[id].Con==1)
            else
                assert(id==nil and m:GWZI(1,k)==nil and Nx:TTSTCZXY(1,k,0,0,"unknown")==nil)
            end
        end
    """)


class ExtendedZones(unittest.TestCase):
    def test_map_lookup_and_quest_bounds(self):
        for runtime in (lua51, luajit21):
            for names in (["AlphaLocal","Beta"],
                          ["Hyjal","AlphaLocal","Northshire","Beta","Tempest Keep"]):
                with self.subTest(runtime=runtime.__name__, names=names):
                    replay(runtime, ENGINE.read_bytes().decode("latin1"), names)


if __name__ == "__main__":
    unittest.main()
