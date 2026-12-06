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

-- Current requested integrated layout replaces the 0.3.2 standalone policy.
local options={MapMMOwn=false,MapMMButOwn=false}
MCR.Fixes:ConfigureMinimap(options)
check(options.MapMMOwn and options.MapMMButOwn,'integration and legacy button docking migrate on together')
check(options.MapMMSquare and options.MapMMDockSquare and not options.MapMMShowOldNameplate,'square mask and single native minimap')
options.MapMMOwn=false;MCR.Fixes:ConfigureMinimap(options)
check(not options.MapMMOwn,'migration does not overwrite later deliberate preferences')
local geometry={}
local minimap={SetWidth=function(_,v) geometry.width=v end,SetHeight=function(_,v) geometry.height=v end,SetScale=function(_,v) geometry.scale=v end}
local map=setmetatable({MaI3=1,MMF=minimap,MMO1=true,MMZT=0,MaW=200,MaH=180},{__index=Nx.Map})
map:MSS(9,2)
check(geometry.width*geometry.scale==140 and geometry.height*geometry.scale==140,'docked minimap stays at normal size even with oversized saved scale')
check(map.MMFS==1,'right/bottom dock positioning uses the bounded scale too')
map.MMZT=1;map:MSS(3,2)
check(geometry.width*geometry.scale==420,'native world-overlay alignment retains its computed scale')
map:MSS(0/0,1);check(geometry.width==210,'invalid geometry is rejected')
map.MMO1=false;map:MSS(1,1);check(geometry.width==210,'standalone ElvUI mode retains geometry control')
MMHolder={shown=true,IsShown=function(self) return self.shown end,Show=function(self) self.shown=true end,Hide=function(self) self.shown=false end}
map.MMO1=true;MCR.Fixes:SyncMinimapHolder(map)
check(not MMHolder.shown,'integrated mode hides the old ElvUI holder instead of leaving a second map area')
map.MMO1=false;MCR.Fixes:SyncMinimapHolder(map)
check(MMHolder.shown,'standalone mode restores a previously visible holder')
MMHolder.shown=false;map.MMO1=true;MCR.Fixes:SyncMinimapHolder(map)
map.MMO1=false;MCR.Fixes:SyncMinimapHolder(map)
check(not MMHolder.shown,'an originally hidden holder is not forced visible')
map.MMO1=true;map.MCRFocusPending=true;map.CuO={NXPlyrFollow=false};map.PRZX=0;map.PRZY=0
local focus=0
map.GoP=function() focus=focus+1 end;map.GCZ=function() focus=focus+1 end
map.Mov=function(_,x,y,scale) check(x==123 and y==456 and scale==nil,'focus uses the actual player coordinate and native zone zoom');focus=focus+1 end
MCR.Fixes:FocusIntegratedPlayer(map)
check(focus==0 and map.MCRFocusPending,'focus waits for actual world coordinates')
map.PRZX=25;map.PlX=123;map.PlY=456
WorldMapFrame={IsShown=function() return true end}
MCR.Fixes:FocusIntegratedPlayer(map);check(focus==0,'focus does not disturb an open world map')
WorldMapFrame.IsShown=function() return false end
MCR.Fixes:FocusIntegratedPlayer(map)
check(focus==3 and map.CuO.NXPlyrFollow and not map.MCRFocusPending,'first valid position enables follow and native player-zone focus')
MCR.Fixes:FocusIntegratedPlayer(map);check(focus==3,'initial focus does not repeat and fight manual panning')
local frames={};local names={'MinimapCluster','MCR_NXMiniMapBut','GameTimeFrame','MiniMapWorldMapButton'}
for _,name in ipairs(names) do frames[name]={Show=function(self) self.shown=true end,Hide=function(self) self.shown=false end} end
function getglobal(name) return frames[name] or _G[name] end
local original=Nx.GGO
options.MapMMButShowCarb=true;Nx.GGO=function() return options end
Nx.Map:MBSU()
check(not frames.MinimapCluster.shown and frames.MCR_NXMiniMapBut.shown,'legacy visibility hides original cluster and keeps docked Carbonite button')
Nx.GGO=original
check(#string.dump(Nx.Map.MDF1)>500,'real legacy button collector remains installed')
return checks
