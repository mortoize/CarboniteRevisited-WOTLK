local MCR = MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local G=MCR.Gathering
local names={}
for id,kind in pairs({[2575]="M",[2366]="H",[30427]="G",[7620]="F",[8613]="S",[3365]="T",[22810]="T",[1804]="T"}) do
    local name=GetSpellInfo(id)
    if name then names[name]=kind end
end

--- Reads the real player zone while preserving whichever map the user is viewing.
function G:PlayerPosition()
    local map=Nx.Map.GeM and Nx.Map:GeM(1)
    local id=Nx.Map.GRMI and Nx.Map:GRMI()
    if map and map.MCRPositionReady~=nil and (not map.MCRPositionReady or map.MCRSampleRealMap~=id
        or not map.MCRMapSampleAt or math.abs(GetTime()-map.MCRMapSampleAt)>3) then return end
    if map and self:Valid(id,map.PRZX,map.PRZY) then return id,map.PRZX,map.PRZY end
end

--- Captures a resource interaction; committing waits for success or fishing loot.
function G:BeginCast(unit,spell,rank,target)
    if unit~="player" then return false end
    self.pending=nil
    local kind=names[spell]
    if not kind then return false end
    local entry=self:Lookup(kind,target)
    if not entry and (not target or target=="") and GameTooltip and GameTooltip.GetOwner
        and GameTooltip:GetOwner()==WorldFrame and GameTooltipTextLeft1 then
        entry=self:Lookup(kind,GameTooltipTextLeft1:GetText())
    end
    if not entry and self.FarmMapEntry then
        if kind=="S" then
            -- A named cast must agree with the corpse. An unnamed cast is safe
            -- to attribute only if the dead mouseover/target resolves unambiguously.
            local corpse
            for _,token in ipairs({"mouseover","target"}) do
                if UnitIsDead(token) and (not target or target=="" or target==UnitName(token)) then
                    local guid=UnitGUID(token)
                    local hex=guid and guid:match("^0[xX][fF]130(%x%x%x%x%x%x)")
                    if hex then
                        local id=tonumber(hex,16)
                        if corpse and corpse~=id then return end
                        corpse=id
                    end
                end
            end
            if corpse then entry=self:FarmMapEntry("S",corpse) end
        elseif kind=="F" then
            kind="W"
            entry=self:FarmMapEntry("W",0)
        end
    end
    if not entry then return kind=="H" or kind=="M" or kind=="G" end
    local mapId,x,y=self:PlayerPosition()
    if not mapId then return true end
    self.pending={kind=kind,entry=entry,map=mapId,x=x,y=y,spell=spell,expires=GetTime()+((kind=="F" or kind=="W") and 35 or 15)}
    return true
end

--- Commits a confirmed action to the original event log and the realm observation layer.
function G:Commit()
    local pending=self.pending
    self.pending=nil
    if not pending or GetTime()>pending.expires then return false end
    local kind,entry=pending.kind,pending.entry
    if not self:Observe(kind,entry,pending.map,pending.x,pending.y) then return false end
    if kind=="H" or kind=="M" then
        self:AddLegacy(kind,entry.legacy,pending.map,pending.x,pending.y)
        -- Keep the original gathering activity log without recapturing a moved
        -- player position or passing through the old spell-sent recorder.
        if Nx.UEv and Nx.UEv.Lis and Nx.UEv.Lis.Win1 then
            local name=entry.names[GetLocale()] or entry.name
            if kind=="H" then Nx:AHE(name,Nx:Tim1(),pending.map,pending.x,pending.y)
            else Nx:AME(name,Nx:Tim1(),pending.map,pending.x,pending.y) end
            Nx.UEv:UpA(true)
        end
    elseif kind=="G" then self:AddLegacy(" ","Gas",pending.map,pending.x,pending.y) end
    return true
end

--- Processes 3.3.5 spell events without treating another player's cast as a harvest.
function G:OnCollectorEvent(event,unit,spell)
    if event=="LOOT_OPENED" then
        if self.pending and (self.pending.kind=="F" or self.pending.kind=="W") and IsFishingLoot and IsFishingLoot() then self:Commit() end
        return
    end
    if unit~="player" then return end
    if event=="UNIT_SPELLCAST_FAILED" or event=="UNIT_SPELLCAST_INTERRUPTED" then self.pending=nil
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" and self.pending and spell==self.pending.spell
        and self.pending.kind~="F" and self.pending.kind~="W" then self:Commit() end
end

local sent=Nx.OU__1
Nx.OU__1=function(engine,event,...)
    local unit,spell,rank,target=...
    if not unit then unit,spell,rank,target=arg1,arg2,arg3,arg4 end
    if G:BeginCast(unit,spell,rank,target) then return end
    return sent(engine,event,...)
end
local frame=CreateFrame("Frame")
for _,event in ipairs({"UNIT_SPELLCAST_SUCCEEDED","UNIT_SPELLCAST_FAILED","UNIT_SPELLCAST_INTERRUPTED","LOOT_OPENED"}) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent",function(_,event,...) G:OnCollectorEvent(event,...) end)
G.collectorFrame=frame
