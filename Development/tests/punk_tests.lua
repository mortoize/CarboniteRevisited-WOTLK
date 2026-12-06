local checks=0
local function check(v,m) checks=checks+1;assert(v,m) end
local zone='friendly';local fighting=false
function GetZonePVPInfo() return zone end
function InCombatLockdown() return fighting end
function NotifyInspect() error('punk detection must not inspect') end
function CanInspect() error('punk detection must not even probe inspect') end
MCR.E.InspectData={WatchUnit=function() error('no inspect lease') end,Request=function() error('no score request') end}
local unitData={player={name='Self',faction='Alliance'},target={name='Enemy',faction='Horde',enemy=false},mouseover={}}
function UnitName(unit) return unitData[unit] and unitData[unit].name end
function UnitIsPlayer(unit) return unitData[unit] and unitData[unit].faction~=nil end
function UnitIsEnemy(_,unit) return unitData[unit] and unitData[unit].enemy end
function UnitFactionGroup(unit) return unitData[unit] and unitData[unit].faction end
function UnitClass() return 'Warrior','WARRIOR' end
function UnitLevel() return 80 end
local opt={PunkTWinTitle='Punks',PunkNewLocalWarnChat=false,MapShowPunks=false,PunkShowInNorthrend=false}
Nx.GGO=function() return opt end
Nx.Soc.GOp=opt;Nx.Soc.Pun={SavedEnemy='manual note'};Nx.Soc.PuA={};Nx.Soc.PND=0;Nx.Com.Pun={};Nx.Com.SeT2=testTime
Nx.Tim.IsA=function() return true end
local map={RMI=4001,PRZX=50,PRZY=50}
Nx.Map.GeM=function() return map end
local hud=Nx.Soc.PHUD
hud.Pun={};hud.But1={};hud.NuB=5;hud.NBU=0;hud.Cha=true;hud.Opt=opt
local writes=0
for i=1,5 do
 local b={}
 b.SetAttribute=function(self,k,v) check(not fighting,'secure attributes unchanged during combat');writes=writes+1 end
 b.Show=function(self) check(not fighting,'secure button show only outside combat');self.visible=true end
 b.Hide=function(self) check(not fighting,'secure button hide only outside combat');self.visible=false end
 b.NXFStr={SetText=function(self,v) self.text=v end}
 b.tex={SetVertexColor=function() end}
 hud.But1[i]=b
end
hud.Win1={Show=function(self,v) check(not fighting,'secure parent visibility outside combat');self.visible=v end,SeS=function() end,SeT=function() end}
MCR.ready=true
local P=MCR.Punks;P:Initialize()
check(not P:Settings().sanctuary and P:Settings().max==20 and P:Settings().ttl==60,'default sanctuary off, 20 tracked, 60-second lifetime')
check(opt.MapShowPunks and opt.PunkShowInNorthrend,'missing Northrend/default map visibility restored')
check(not P:Blocked(),'Stormwind friendly area is not sanctuary')
check(P:IsOpposingUnit('target'),'opposing faction is detected even if currently not attackable')
Nx.Com:OnU(0)
check(Nx.Soc.PuA.Enemy~=nil,'real target detector sees opposing player in friendly city')
hud:Upd();check(hud.NBU==1 and hud.Win1.visible,'false combat return allows HUD construction and display')
unitData.mouseover={name='MouseEnemy',faction='Horde',enemy=true}
Nx.Com:OnU(0);check(Nx.Soc.PuA.MouseEnemy~=nil,'real mouseover detector sees opposing flagged player')
unitData.target={name='FriendlyDuel',faction='Alliance',enemy=true}
Nx.Com:OnU(0);check(not Nx.Soc.PuA.FriendlyDuel,'friendly duel target does not count as opposing faction')
zone='sanctuary';P:Tick();hud:Upd()
check(not next(Nx.Soc.PuA) and not hud.Win1.visible,'default sanctuary clears active detection and HUD')
Nx.Soc:ALP('RemoteEnemy');check(not next(Nx.Soc.PuA),'sanctuary blocks local detection')
Nx.Com:OC___('COMBAT_LOG_EVENT_UNFILTERED',0,'SPELL_DAMAGE','source','CombatEnemy',0x440,'dest','Friend',0x400)
check(not next(Nx.Soc.PuA) and not next(Nx.Com.Pun),'sanctuary blocks combat-log and comm-side accumulation')
local options=MCR:PunkOptions()
options.args.sanctuary.set(nil,true)
check(not P:Blocked() and opt.PunkShowInSafeArea,'sanctuary opt-in enables detector and legacy rendering together')
unitData.target={name='TestInDalaran',faction='Horde',enemy=false};unitData.mouseover={}
Nx.Com:OnU(0);check(Nx.Soc.PuA.TestInDalaran~=nil,'Dalaran test works by targeting a non-attackable opposite-faction player')
fighting=true;local before=writes
options.args.sanctuary.set(nil,false);hud:Upd()
check(writes==before and hud.But1[1].NXFStr.text=='','sanctuary suppression clears visuals without secure writes during combat')
fighting=false;hud:Upd();check(not hud.Win1.visible,'protected HUD is fully hidden when combat ends')
zone='friendly';P:Settings().max=3
unitData.target={};unitData.mouseover={}
for i=1,100 do testTime=10+i*.1;Nx.Soc:ALP('Enemy'..i,nil,80,'Warrior') end
local count=0;for _ in pairs(Nx.Soc.PuA) do count=count+1 end
check(count==3,'100 detections obey the configured 3-player maximum')
check(Nx.Soc.PuA.Enemy100 and not Nx.Soc.PuA.Enemy1,'most recent detections replace oldest')
check(#hud.Pun<=3,'HUD ordering list is bounded too')
check(Nx.Soc.Pun.SavedEnemy=='manual note','manual permanent punk notes survive pruning')
P:Settings().ttl=10;testTime=testTime+11;P:Tick()
check(not next(Nx.Soc.PuA) and #hud.Pun==0,'expiry removes all transient state and HUD entries')
testTime=100;Nx.Soc:ALP('Live');fighting=true
local c=0;for _ in pairs(Nx.Soc.PuA) do c=c+1 end
before=writes;hud:Upd();check(writes==before,'new enemies in combat do not rewrite protected target buttons')
fighting=false;hud:Upd();check(hud.NBU==c,'pending secure button layout applies after combat')
options.args.enabled.set(nil,false);Nx.Soc:ALP('Disabled')
check(not next(Nx.Soc.PuA),'master disable stops detection and clears active state')
options.args.enabled.set(nil,true);P:Settings().max=999;P:Settings().ttl=0
check(P:Settings().max==50 and P:Settings().ttl==10,'invalid settings are clamped to supported bounds')
map.PRZX=0;map.PRZY=0;Nx.Soc:ALP('NoPosition')
check(not Nx.Soc.PuA.NoPosition,'unknown initial player coordinates do not invent a pin')
map.PRZX=50;map.PRZY=50;testTime=200
Nx.Soc.PuA.Corrupt={Tim1=200,MId=4001,X=0/0,Y=1};P:Tick()
check(not Nx.Soc.PuA.Corrupt,'corrupt cached coordinates cannot reach map arithmetic')
check(not Nx.Soc:GeP1('Invalid',nil,99999,50,50),'remote invalid map rejected before publication')
Nx.Soc.PuA.Minimal={Tim1=200,MId=4001,X=50,Y=50};P:Tick()
check(Nx.Soc.PuA.Minimal.CiT==200 and Nx.Soc.PuA.Minimal.DrD1==0 and Nx.Soc.PuA.Minimal.Lvl==0,'legacy optional fields are normalized safely')
P.frame.scripts.OnEvent(P.frame,'PLAYER_LEAVING_WORLD')
check(not next(Nx.Soc.PuA),'leaving world releases active detections')

local instance='none';local group='party'
local oldParty,oldRaid=GetNumPartyMembers,GetNumRaidMembers
function IsInInstance() return instance~='none',instance end
function GetNumPartyMembers() return group=='party'and 4 or 0 end
function GetNumRaidMembers() return group=='raid'and 25 or 0 end
zone='contested';P:Settings().enabled=true;P:Settings().sanctuary=true;Nx.IBG=false
unitData.target={name='OutsideEnemy',faction='Horde',enemy=true};unitData.mouseover={}
for _,kind in ipairs({'party','raid'}) do
 group=kind
 for _,inCombat in ipairs({false,true}) do
  instance='none';fighting=false;testTime=testTime+1;Nx.Com.SeT2=testTime
  Nx.Com:OnU(0);hud:Upd()
  check(not P:Blocked()and Nx.Soc.PuA.OutsideEnemy and hud.Win1.visible,'open-world group still detects and shows its HUD')
  instance=kind;fighting=inCombat;before=writes
  P.frame.scripts.OnEvent(P.frame,'ZONE_CHANGED_NEW_AREA');hud:Upd()
  check(P:Blocked(),'dungeon/raid instance blocks detection even with sanctuary opt-in')
  check(not next(Nx.Soc.PuA)and not next(Nx.Com.Pun)and #hud.Pun==0,'instance entry clears active, broadcast and HUD entries')
  Nx.Com.SeT2=testTime;Nx.Com:OnU(0)
  Nx.Soc:ALP('LocalInstanceEnemy',nil,80,'Warrior')
  Nx.Soc:GeP1('RemoteInstanceEnemy',nil,4001,50,50)
  Nx.Com:OC___('COMBAT_LOG_EVENT_UNFILTERED',0,'SPELL_DAMAGE','source','CombatEnemy',0x440,'dest','Self',0x400)
  Nx.Soc:UpI(map)
  check(not next(Nx.Soc.PuA)and not next(Nx.Com.Pun),'target, mouseover, remote and combat-log paths stay quiet inside')
  check(P:Settings().enabled and P:Settings().sanctuary and Nx.Soc.Pun.SavedEnemy=='manual note','instance suppression preserves settings and manual notes')
  if inCombat then
   check(writes==before and hud.But1[1].NXFStr.text=='','combat entry clears HUD visuals without protected writes')
   fighting=false;P.frame.scripts.OnEvent(P.frame,'PLAYER_REGEN_ENABLED');hud:Upd()
  end
  check(not hud.Win1.visible,'instance HUD hidden outside combat')
  instance='none';P.frame.scripts.OnEvent(P.frame,'PLAYER_ENTERING_WORLD')
  Nx.Com.SeT2=testTime;Nx.Com:OnU(0);hud:Upd()
  check(not P:Blocked()and Nx.Soc.PuA.OutsideEnemy and hud.Win1.visible,'leaving instance restores detection while still grouped')
 end
end
P:Settings().enabled=false;instance='raid';P.frame.scripts.OnEvent(P.frame,'ZONE_CHANGED_NEW_AREA')
instance='none';P.frame.scripts.OnEvent(P.frame,'ZONE_CHANGED_NEW_AREA')
check(P:Blocked()and not P:Settings().enabled,'leaving instance preserves a manually disabled detector')
P:Settings().enabled=true;P:Settings().sanctuary=false
GetNumPartyMembers,GetNumRaidMembers=oldParty,oldRaid
return checks
