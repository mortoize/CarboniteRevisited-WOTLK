local checks=0
local function check(v,m) checks=checks+1;assert(v,m) end
local P=MCR.Punks
local instance='none';local zone='contested';local faction='Horde';local visible=true
local player='0x0000000000000001';local enemy='0x0000000000000002';local other='0x0000000000000003'
function UnitGUID(unit) if unit=='player' then return player elseif unit=='target' then return enemy end end
function UnitName(unit) if unit=='player' then return 'Self' elseif unit=='target' then return 'Attacker' end end
function UnitIsPlayer(unit) return unit=='target' or unit=='player' end
function UnitIsVisible() return visible end
function UnitFactionGroup(unit) return unit=='player' and 'Alliance' or faction end
function UnitIsEnemy() return true end
function IsInInstance() return instance~='none',instance end
function GetZonePVPInfo() return zone end
function GetRealmName() return 'Icecrown' end
local epoch=1900000000
function time() return epoch end
local warnings,sounds=0,0
RaidWarningFrame={};ChatTypeInfo={RAID_WARNING={r=1,g=.1,b=.1}}
function RaidNotice_AddMessage(frame,message) check(frame==RaidWarningFrame and message:find('TÁMADÓ',1,true),'strong local raid warning');warnings=warnings+1 end
function PlaySound(name) check(name=='RaidWarning','native raid-warning sound');sounds=sounds+1 end
function SendChatMessage() error('must never send raid or chat messages') end
P:Settings().enabled=true;P:Settings().sanctuary=false;Nx.IBG=false;testTime=1000
local function hit(kind,source,name,destination,sourceFlags)
 Nx.Com:OC___('COMBAT_LOG_EVENT_UNFILTERED',0,kind,source,name,sourceFlags or 0x440,destination,'Self',0x400,123,'Spell',1,'DEBUFF')
end
hit('SPELL_DAMAGE',enemy,'Attacker',player)
check(P:History()[enemy] and P:History()[enemy].attacks==1,'incoming attack is persisted by GUID')
check(warnings==1 and sounds==1,'first incoming attack warns locally')
hit('SPELL_DAMAGE',enemy,'Attacker',player)
check(P:History()[enemy].attacks==2 and warnings==1,'repeated damage saves without warning spam')
hit('SPELL_HEAL',other,'Healer',player)
check(not P:History()[other],'healing does not mark an attacker')
hit('SPELL_DAMAGE',other,'OtherFighter','0x0000000000000004')
check(not P:History()[other],'someone attacking a third party is not saved as my attacker')
hit('SWING_DAMAGE','0xF000000000000005','NPC',player,0x840)
check(not P:History()['0xF000000000000005'],'NPC damage does not enter player history')
testTime=1061;Nx.Soc:ALP('Attacker',nil,80,'Warrior')
check(warnings==2,'later local detection of a saved attacker gives RW')
visible=false;testTime=1122;Nx.Soc:ALP('Attacker',nil,80,'Warrior')
check(warnings==2,'stale invisible target cannot produce a nearby warning')
visible=true
zone='sanctuary';P:Settings().sanctuary=true
Nx.Soc:ALP('Attacker',nil,80,'Warrior');check(warnings==3,'sanctuary opt-in includes attacker warning testing')
P:Settings().sanctuary=false;testTime=1183
Nx.Soc:ALP('Attacker',nil,80,'Warrior');check(warnings==3,'sanctuary default suppresses warnings')
zone='friendly';Nx.Soc:ALP('Attacker',nil,80,'Warrior');check(warnings==4,'friendly city does not suppress warning')
P:Settings().sanctuary=true
for _,kind in ipairs({'pvp','arena','party','raid'}) do
 instance=kind;testTime=testTime+61
 local before=P:History()[enemy].attacks
 hit('SWING_MISSED',enemy,'Attacker',player);Nx.Soc:ALP('Attacker',nil,80,'Warrior');P:Tick()
 check(P:History()[enemy].attacks==before and warnings==4,'excluded instance cannot save or warn, even with sanctuary opt-in')
 check(not next(Nx.Soc.PuA),'excluded instance clears the active punk list')
end
instance='none';zone='combat';local before=P:History()[enemy].attacks
hit('SPELL_DAMAGE',enemy,'Attacker',player);check(P:History()[enemy].attacks==before,'organized world-PvP combat zone also excluded')
zone='contested';testTime=testTime+61
Nx.Soc:ALP('Attacker',nil,80,'Warrior');check(warnings==5,'leaving PvP instance automatically restores warnings')
check(P:History()[enemy]~=nil,'entering BG did not delete saved history')
faction='Alliance';hit('SPELL_DAMAGE',enemy,'Attacker',player)
check(P:History()[enemy].attacks==before,'same-faction duel is not auto-saved')
faction='Horde';P:Settings().historyMax=20
for i=10,40 do epoch=epoch+1;P:SaveAttacker(string.format('0x%016x',i),'Enemy'..i) end
local count=0;for _ in pairs(P:History()) do count=count+1 end
check(count==20,'saved attacker history is bounded independently from active detections')
local selected=string.format('0x%016x',40);local options=MCR:PunkOptions()
check(options.args.saved.values()[selected]~=nil,'saved attacker list is visible in config')
options.args.saved.set(nil,selected);options.args.forget.func()
check(not P:History()[selected],'user can forget one saved attacker')
check(MCRPunkAttackers.realms.Icecrown==P:History(),'history uses explicit realm-scoped SavedVariables')
return checks
