local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local P=MCR.Punks
local warnings={};local globalWarning=-math.huge
local function short(name) return type(name)=="string" and name:match("^[^-]+") end
local function valid(guid,name)
    return type(guid)=="string" and #guid<=64 and guid:match("^0x%x+$")
        and type(name)=="string" and #name>0 and #name<=80 and not name:find("[%c|/]")
end
function P:History()
    if self.history then return self.history end
    if type(MCRPunkAttackers)~="table" then MCRPunkAttackers={version=1,realms={}} end
    if type(MCRPunkAttackers.realms)~="table" then MCRPunkAttackers.realms={} end
    local realm=GetRealmName and GetRealmName() or "Unknown"
    if type(MCRPunkAttackers.realms[realm])~="table" then MCRPunkAttackers.realms[realm]={} end
    self.history=MCRPunkAttackers.realms[realm]
    return self.history
end
function P:PruneHistory()
    local history=self:History();local list={}
    for guid,r in pairs(history) do
        if type(r)~="table" or not valid(guid,r.name) or not MCR.Fixes:IsFinite(r.lastAttack) then history[guid]=nil;warnings[guid]=nil
        else list[#list+1]={guid=guid,time=r.lastAttack} end
    end
    table.sort(list,function(a,b) if a.time==b.time then return a.guid<b.guid end return a.time<b.time end)
    for i=1,#list-self:Settings().historyMax do history[list[i].guid]=nil;warnings[list[i].guid]=nil end
end
function P:SaveAttacker(guid,name)
    if self:Blocked() or not valid(guid,name) or guid==UnitGUID("player") then return end
    for _,unit in ipairs({"target","mouseover"}) do
        if UnitGUID(unit)==guid and not self:IsOpposingUnit(unit) then return end
    end
    local history=self:History();local r=history[guid]
    local added=type(r)~="table"
    if added then r={name=name,attacks=0};history[guid]=r end
    r.name=name;r.lastAttack=time();r.attacks=math.min(100000000,(tonumber(r.attacks) or 0)+1)
    if added then self:PruneHistory() end
    return history[guid]
end
function P:WarnAttacker(guid,name)
    if self:Blocked() or not self:Settings().attackerWarnings or not valid(guid,name) then return end
    local r=self:History()[guid];if not r then return end
    local now=GetTime()
    if now-globalWarning<5 or now-(warnings[guid] or -math.huge)<self:Settings().warningCooldown then return end
    warnings[guid]=now;globalWarning=now
    local text="KORÁBBI TÁMADÓ A KÖZELEDBEN: "..r.name.."!"
    if RaidNotice_AddMessage and RaidWarningFrame then
        RaidNotice_AddMessage(RaidWarningFrame,text,ChatTypeInfo and ChatTypeInfo.RAID_WARNING or {r=1,g=.1,b=.1})
    elseif UIErrorsFrame then UIErrorsFrame:AddMessage(text,1,.1,.1,1)
    else MCR:Print(text) end
    if PlaySound then PlaySound("RaidWarning") end
end
local attackEvents={SWING_DAMAGE=true,SWING_MISSED=true,RANGE_DAMAGE=true,RANGE_MISSED=true,
    SPELL_DAMAGE=true,SPELL_MISSED=true,SPELL_PERIODIC_DAMAGE=true,SPELL_DRAIN=true,SPELL_LEECH=true,SPELL_INTERRUPT=true}
local function hostile(flags) return type(flags)=="number" and bit.band(flags,0x440)==0x440 end
local previousCombat=Nx.Com.OC___
Nx.Com.OC___=function(self,event,...)
    if P:Blocked() then return end
    -- Original 3.3.5 payload: timestamp,event,sourceGUID,name,flags,destGUID,name,flags.
    local _,kind,source,name,flags,destination,destName,destFlags=...
    if hostile(flags) then
        local debuff=(kind=="SPELL_AURA_APPLIED" or kind=="SPELL_AURA_REFRESH") and select(12,...)=="DEBUFF"
        if destination==UnitGUID("player") and (attackEvents[kind] or debuff) then P:SaveAttacker(source,name) end
        P:WarnAttacker(source,name)
    end
    if hostile(destFlags) then P:WarnAttacker(destination,destName) end
    return previousCombat(self,event,...)
end
local previousDetection=Nx.Soc.ALP
Nx.Soc.ALP=function(self,name,...)
    local result=previousDetection(self,name,...)
    if P:Blocked() then return result end
    for _,unit in ipairs({"target","mouseover"}) do
        if short(UnitName(unit))==short(name) and P:IsOpposingUnit(unit) then P:WarnAttacker(UnitGUID(unit),UnitName(unit)) end
    end
    return result
end
local previousTooltip=Nx.Soc.GPPI
Nx.Soc.GPPI=function(self,name)
    local text=previousTooltip(self,name)
    if not text then return end
    for guid,r in pairs(P:History()) do
        if short(r.name)==name then return text.."\nKorábban megtámadott. (Mentett támadó)" end
    end
    return text
end
local previousOptions=MCR.PunkOptions
function MCR:PunkOptions()
    local options=previousOptions(self)
    options.args.warnings={type="toggle",name=function() return __m("Raid Warning for saved attackers") end,order=5,
        get=function() return P:Settings().attackerWarnings end,set=function(_,v) P:Settings().attackerWarnings=v end}
    options.args.cooldown={type="range",name=function() return __m("Attacker warning cooldown (seconds)") end,order=6,min=30,max=300,step=10,
        get=function() return P:Settings().warningCooldown end,set=function(_,v) P:Settings().warningCooldown=v end}
    options.args.history={type="range",name=function() return __m("Maximum saved attackers") end,order=7,min=20,max=500,step=10,
        get=function() return P:Settings().historyMax end,set=function(_,v) P:Settings().historyMax=v;P:PruneHistory() end}
    options.args.saved={type="select",name=function() return __m("Saved attackers / Mentett támadók") end,order=8,
        values=function() local values={};for guid,r in pairs(P:History()) do values[guid]=r.name.." ("..(r.attacks or 1)..")" end;return values end,
        get=function() return P.selectedAttacker end,set=function(_,v) P.selectedAttacker=v end}
    options.args.forget={type="execute",name=function() return __m("Forget selected attacker") end,order=9,
        disabled=function() return not P.selectedAttacker or not P:History()[P.selectedAttacker] end,
        func=function() if P.selectedAttacker then P:History()[P.selectedAttacker]=nil;warnings[P.selectedAttacker]=nil;P.selectedAttacker=nil end end}
    return options
end
local previousInitialize=P.Initialize
function P:Initialize() previousInitialize(self);self:PruneHistory() end
