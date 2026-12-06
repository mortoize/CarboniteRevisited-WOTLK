"""Reproduce legacy failures before installing the fixes under test."""
from pathlib import Path
import json
from lua_harness import runtime

root=Path(__file__).resolve().parent
lua=runtime()
lua.execute(b'''
    MCRLegacyData={NXGather={NXMine={},NXHerb={},Misc={}}}
    Nx.GLI=3
    function Nx.Map:GWZS() return 10 end
    function Nx.Map:GWP(_,x,y) return x,y end
    function Nx.Map:GZP(_,x,y) return x,y end
    function Nx.prt() end
''')
results={}
lua.execute(b'Nx:Gat("NXMine",26,4001,50,50)')
results['titanium_stored_as_saronite']=lua.eval(b'MCRLegacyData.NXGather.NXMine[4001][24]~=nil and MCRLegacyData.NXGather.NXMine[4001][26]==nil')
results['malformed_count_crashes']=not lua.eval(b'''function()
    local x,y=Nx:GaU('3ff3ff')
    MCRLegacyData.NXGather.NXMine[4001][3]={'3ff3ff'}
    return pcall(Nx.Gat,Nx,'NXMine',3,4001,x,y)
end''')()[0]
lua.execute(b'''
    routeInput={{X=10,Y=12},{X=20,Y=18}}
    routeMap=setmetatable({MaI=4001,PlX=0,PlY=0},{__index=Nx.Map})
    routeMap:Rou(routeInput)
''')
results['routing_consumes_caller_array']=lua.eval(b'#routeInput==0')
lua.execute(b'''
    function encodedPoint(x,y)
        x=x*100;y=y*100
        return string.char(floor(x/221)+35,x%221+35,floor(y/221)+35,y%221+35)
    end
    points=string.char(36)..'X'..string.char(36)..' '..encodedPoint(10,10)..encodedPoint(90,90)
    navX,navY=Nx.Que:GCOP(points,4001,12,12)
''')
results['point_navigation_targets_empty_midpoint']=lua.eval(b'navX==50 and navY==50')
assert all(results.values()),results
(root/'baseline_findings.json').write_text(json.dumps(results,indent=2))
print(json.dumps(results,indent=2))
