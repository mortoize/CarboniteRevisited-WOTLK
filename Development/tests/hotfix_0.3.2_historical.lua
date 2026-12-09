local checks=0
local function check(value,message) checks=checks+1;assert(value,message) end
function IsAltKeyDown() return false end
Nx.Com.MeN={};Nx.Com.PaN={};Nx.Com.ClN={[1]='Warrior'};Nx.Com.TyC={}
local invalid={missing={},text={T='10'},nan={T=0/0},bad=false,old={T=-50},future={T=100},coords={T=10,X=0/0,Y=5},flags={T=10,X=10,Y=20,MId=4001,Tip='bad'}}
local ok=pcall(Nx.Com.UPI,Nx.Com,invalid,{},'IconPlyrZ')
check(ok,'UPI must reject missing/non-numeric timestamps before arithmetic')
check(next(invalid)==nil,'invalid transient positions are removed once, not retried every frame')
local packet='S'..string.char(35)..string.format('%04x',4001)..'8000800'..string.char(68,115,36)
local info={}
check(Nx.Com:PPS('Tester',info,packet),'complete status packet accepted')
check(info.T==GetTime() and info.X>0 and info.Y>0 and info.F==0,'accepted peer has complete position schema')
local stamp,tip=info.T,info.Tip
check(not Nx.Com:PPS('Tester',info,packet:sub(1,5)),'truncated packet rejected')
check(info.T==stamp and info.Tip==tip,'rejected update preserves last valid position')
check(not Nx.Com:PPS('Tester',info,packet:sub(1,2)..'ffff'..packet:sub(7)),'unknown native map rejected')
check(not Nx.Com:PPS('Tester',info,packet:sub(1,9)..'ffff'..packet:sub(14)),'out-of-range Y rejected')
Nx.Com.MeN.Tester=true
local positions={Tester=info}
check(pcall(Nx.Com.UPI,Nx.Com,positions,{},'IconPlyrZ') and positions.Tester==info,'renderer retains fresh complete position')
testTime=46
Nx.Com:UPI(positions,{},'IconPlyrZ');check(not positions.Tester,'old position expires normally')
testTime=10
Nx.Com.Nam='MCR';Nx.Com.PlN='Self';Nx.Com.PaN={Tester=true};Nx.Com.PaI={};Nx.Com.ZPI={}
arg1='MCR';arg4='Tester';arg2=packet:sub(1,2)..'ffff'..packet:sub(7)
Nx.Com:OC__1();check(not Nx.Com.PaI.Tester,'rejected party packet is not published as an empty peer')
arg2=packet;Nx.Com:OC__1();check(Nx.Com.PaI.Tester and Nx.Com.PaI.Tester.T==10,'valid party packet publishes atomically')
Nx.Com.PaI={};Nx.Com.PaN={};arg9='MCR';arg2='ZonePeer';arg1=packet:sub(1,2)..'ffff'..packet:sub(7)
Nx.Com.ReC2=function(_,message) return message end
Nx.Com:OC__();check(not Nx.Com.ZPI.ZonePeer,'rejected zone packet is not published as an empty peer')
arg1=packet;Nx.Com:OC__();check(Nx.Com.ZPI.ZonePeer and Nx.Com.ZPI.ZonePeer.T==10,'valid zone packet publishes normally')
-- Calling the real legacy functions cannot change any native minimap property.
local calls=0
local minimap=setmetatable({},{__index=function() return function() calls=calls+1;error('native minimap mutated') end end})
local opt={MapMMOwn=true,MapMMButOwn=true,MapMMButShowCarb=true}
local oldOptions=Nx.GGO;Nx.GGO=function() return opt end
local buttonCalls=0;MCR_NXMiniMapBut={Show=function() buttonCalls=buttonCalls+1 end,Hide=function() buttonCalls=buttonCalls+1 end}
local map=setmetatable({MMF=minimap,MMO1=false,Win1={Show=function() end}}, {__index=Nx.Map})
function getglobal(name) if name=='MinimapCluster' then return minimap end return _G[name] end
local oldNodes=Nx.Map.MNGI;Nx.Map.MNGI=function() end
map:MOI();map:MUM('MapMMSquare');map:MDF1();map:MSS(99,1);map:MUE();Nx.Map:MBSU()
check(calls==0,'map initialization, mask updates and button docking never mutate ElvUI minimap')
check(buttonCalls==2,'Carbonite own button remains controllable')
Nx.Map.MNGI=oldNodes;Nx.GGO=oldOptions
return checks
