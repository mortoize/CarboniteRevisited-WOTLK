local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local P={};MCR.Punks=P
local function combat() return InCombatLockdown and not not InCombatLockdown() end
local function base(name) return type(name)=="string" and name:match("^[^-]+") end
function P:Settings()
    local root=MCR:Settings();root.punks=root.punks or {};local s=root.punks
    if s.enabled==nil then s.enabled=true end
    if s.hudEnabled==nil then s.hudEnabled=true end
    if s.sanctuary==nil then s.sanctuary=false end
    if s.attackerWarnings==nil then s.attackerWarnings=true end
    s.warningCooldown=math.max(30,math.min(300,math.floor(tonumber(s.warningCooldown) or 60)))
    s.historyMax=math.max(20,math.min(500,math.floor(tonumber(s.historyMax) or 200)))
    s.max=math.max(1,math.min(50,math.floor(tonumber(s.max) or 20)))
    s.ttl=math.max(10,math.min(180,math.floor(tonumber(s.ttl) or 60)))
    return s
end
function P:Blocked()
    local s=self:Settings()
    local _,kind
    if IsInInstance then _,kind=IsInInstance() end
    -- PvE instances never participate; group membership outside is irrelevant.
    if kind=="party" or kind=="raid" then return true end
    local zone=GetZonePVPInfo and GetZonePVPInfo()
    if kind=="pvp" or kind=="arena" or zone=="combat" or Nx.IBG then return true end
    return not s.enabled or not s.sanctuary and GetZonePVPInfo and GetZonePVPInfo()=="sanctuary"
end
function P:IsOpposingUnit(unit)
    if not UnitIsPlayer(unit) or UnitIsVisible and not UnitIsVisible(unit) then return false end
    local mine=UnitFactionGroup("player");local theirs=UnitFactionGroup(unit)
    if mine and theirs then return mine~=theirs end
    return UnitIsEnemy("player",unit) and true or false
end
function P:Drop(name)
    Nx.Soc.PuA[name]=nil
    if Nx.Com.Pun then Nx.Com.Pun[name]=nil end
    local hud=Nx.Soc.PHUD;if hud and hud.Pun then hud:Rem(name) end
end
function P:Trim(reserve)
    if not Nx.Soc.PuA then return end
    local now=GetTime();local s=self:Settings();local rows={};local blocked=self:Blocked()
    for name,record in pairs(Nx.Soc.PuA) do
        local stamp=type(record)=="table" and record.Tim1
        local valid=type(record)=="table" and Nx.Map.MWI[record.MId] and MCR.Fixes:IsFinite(record.X)
            and MCR.Fixes:IsFinite(record.Y) and record.X>=0 and record.X<=100 and record.Y>=0 and record.Y<=100
        if blocked or not valid or type(stamp)~="number" or stamp~=stamp or stamp>now or now-stamp>s.ttl then self:Drop(name)
        else
            if not MCR.Fixes:IsFinite(record.CiT) then record.CiT=stamp end
            if not MCR.Fixes:IsFinite(record.DrD1) then record.DrD1=0 end
            if not MCR.Fixes:IsFinite(record.Lvl) then record.Lvl=0 end
            rows[#rows+1]={name=name,stamp=stamp}
        end
    end
    table.sort(rows,function(a,b) if a.stamp==b.stamp then return a.name<b.name end return a.stamp<b.stamp end)
    for index=1,#rows-math.max(0,s.max-(reserve or 0)) do self:Drop(rows[index].name) end
    for name in pairs(Nx.Com.Pun or {}) do if not Nx.Soc.PuA[name] then Nx.Com.Pun[name]=nil end end
    local hud=Nx.Soc.PHUD
    if hud and hud.Pun then
        for index=#hud.Pun,1,-1 do local name=hud.Pun[index];if not Nx.Soc.PuA[name] then hud:Rem(name) end end
    end
end
local detect=Nx.Soc.ALP
Nx.Soc.ALP=function(self,name,near,level,class)
    if P:Blocked() or not MCR.ready then return end
    name=base(name);if not name or #name>80 or name:find("[%c|/]") then return end
    for _,unit in ipairs({"target","mouseover"}) do
        if base(UnitName(unit))==name and not P:IsOpposingUnit(unit) then return end
    end
    local map=Nx.Map:GeM(1)
    if not map or not map.RMI or not Nx.Map.MWI[map.RMI] or not MCR.Fixes:IsFinite(map.PRZX) or not MCR.Fixes:IsFinite(map.PRZY)
        or map.PRZX<0 or map.PRZX>100 or map.PRZY<0 or map.PRZY>100
        or map.PRZX==0 and map.PRZY==0 then return end
    return detect(self,name,near,level,class)
end
local position=Nx.Soc.GeP1
Nx.Soc.GeP1=function(self,name,near,mapId,x,y)
    if P:Blocked() or not self.PuA then return end
    if type(name)~="string" or #name>80 or name:find("[%c|/]") then return end
    if not Nx.Map.MWI[mapId] or not MCR.Fixes:IsFinite(x) or not MCR.Fixes:IsFinite(y)
        or x<0 or x>100 or y<0 or y>100 or x==0 and y==0 then return end
    if not self.PuA[name] then P:Trim(1) end
    return position(self,name,near,mapId,x,y)
end
Nx.Soc.CaP=function() P:Trim() end
local draw=Nx.Soc.UpI
Nx.Soc.UpI=function(self,map) if not P:Blocked() then return draw(self,map) end end
local combatLog=Nx.Com.OC___
Nx.Com.OC___=function(self,...) if not P:Blocked() then return combatLog(self,...) end end
local tooltip=Nx.Soc.GPPI
Nx.Soc.GPPI=function(self,name)
    local text=tooltip(self,name)
    return text and (text.."\nApproximate detection location; not live enemy coordinates.")
end
local updateHUD=Nx.Soc.PHUD.Upd
Nx.Soc.PHUD.Upd=function(self)
    if not MCR.ready then return end
    if P:Blocked() or not P:Settings().hudEnabled then
        if not combat() and self.Win1 then self.Win1:Show(false) end
        -- Protected buttons stay untouched in combat; their visuals can be cleared.
        for _,button in ipairs(self.But1 or {}) do button.NXFStr:SetText("");button.tex:SetVertexColor(0,0,0,0) end
        return
    end
    local changed=self.Cha
    if self.But1 then self.NuB=math.min(#self.But1,P:Settings().max,math.max(1,math.min(30,math.floor(tonumber(Nx:GGO().PunkTWinMaxButs) or 5)))) end
    updateHUD(self)
    if not combat() and self.Win1 and (changed or P.hudDirty) then
        P.hudDirty=nil;self.Win1:Show((self.NBU or 0)>0)
    end
end
function P:Tick()
    if MCR.ready then
        Nx:GGO().PunkShowInSafeArea=self:Settings().sanctuary
        Nx:GGO().PunkShowInNorthrend=true
        self:Trim()
    end
end
function P:Initialize()
    local opt=Nx:GGO()
    if not opt.MCRPunksVersion then
        opt.MapShowPunks=true;opt.PunkShowInNorthrend=true;opt.PunkShowTButtons=true;opt.MCRPunksVersion=1
    end
    self:Tick()
end
function MCR:PunkOptions()
    local function setting(key,value) P:Settings()[key]=value;P:Tick();P.hudDirty=true end
    return {type="group",name=function() return __m("Punk detection") end,order=4,args={
        info={type="description",order=1,name=function() return __m("Opposing players observed through target, mouseover and combat log. Sanctuary areas (including Dalaran) are excluded by default; enable the sanctuary toggle to test there. Friendly cities such as Stormwind are not excluded. Dungeon and raid instances, battlegrounds, arenas and combat PvP zones are always disabled. Detection resumes after leaving according to your settings; party or raid membership in the open world does not disable it. Pins are approximate detection locations. No inspect or GS/GLS requests. No hidden-player radar or exact distance scan. Visible rows, width and row height apply outside combat without reload.") end},
        enabled={type="toggle",name=function() return __m("Enable detection") end,order=2,get=function() return P:Settings().enabled end,set=function(_,v) setting("enabled",v) end},
        sanctuary={type="toggle",name=function() return __m("Detect in sanctuary areas too / Sanctuary teszt") end,order=2.5,get=function() return P:Settings().sanctuary end,set=function(_,v) setting("sanctuary",v) end},
        maximum={type="range",name=function() return __m("Maximum tracked players") end,order=3,min=1,max=50,step=1,get=function() return P:Settings().max end,set=function(_,v) setting("max",v) end},
        lifetime={type="range",name=function() return __m("Expire after inactivity (seconds)") end,order=4,min=10,max=180,step=5,get=function() return P:Settings().ttl end,set=function(_,v) setting("ttl",v) end},
    }}
end
local frame=CreateFrame("Frame");P.frame=frame
for _,event in ipairs({"ZONE_CHANGED_NEW_AREA","ZONE_CHANGED","PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED","PLAYER_TARGET_CHANGED","UPDATE_MOUSEOVER_UNIT","PLAYER_LEAVING_WORLD"}) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_LEAVING_WORLD" then if Nx.Soc.PuA then for name in pairs(Nx.Soc.PuA) do P:Drop(name) end end
    else P:Tick();P.hudDirty=true end
end)
local elapsed=0
frame:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt;if elapsed<.5 then return end;elapsed=0;P:Tick() end)
