local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end

-- Warehouse is retired. Keep inert entry points for inherited callers and old
-- bindings, without initializing collectors, windows, tooltips or transfers.
local function retired() end
local handlers={[retired]=true}
for key,value in pairs(Nx.War) do
    if type(value)=='function' then handlers[value]=true;Nx.War[key]=retired end
end
Nx.War.Ena=false
-- The separately packaged Warehouse transfer service is retired with Warehouse.
Nx.ECD=retired
Nx.ICD=retired

-- Retired Info Windows (1..10 and their template editor). Guild Info, the
-- navigation arrow, quest tracker and launcher clock are independent features.
for key,value in pairs(Nx.Inf) do
    if type(value)=='function' then handlers[value]=true;Nx.Inf[key]=retired end
end
Nx.Inf.NeD=false
Nx.Opt.NXCmdInfoWinUpdate=retired

-- Riding and player durability also served the map and Info HUD. They belong
-- to the player's live context, independently of the retired inventory module.
local C={riding=0}
MCR.PlayerContext=C
function C:RefreshRiding()
    local rank=0
    for _,entry in ipairs({{34091,300},{34090,225},{33391,150},{33388,75}}) do
        if IsSpellKnown and IsSpellKnown(entry[1]) then rank=entry[2];break end
    end
    for index=1,GetNumSkillLines and GetNumSkillLines() or 0 do
        local name,header,_,value=GetSkillLineInfo(index)
        if not header and name==NXlRiding and type(value)=='number' then rank=math.max(rank,value) end
    end
    self.riding=rank
end
function C:RidingRank() return self.riding end
function C:Durability()
    if not Nx.CuC or not GetInventoryItemDurability then return end
    local current,maximum,lowest=0,0,1
    for slot=1,18 do
        local value,total=GetInventoryItemDurability(slot)
        if type(value)=='number' and type(total)=='number' and total>0 then
            current=current+value;maximum=maximum+total;lowest=math.min(lowest,value/total)
        end
    end
    Nx.CuC.DurPercent=maximum>0 and current/maximum*100 or 100
    Nx.CuC.DurLowPercent=lowest*100
end
function C:ScheduleDurability()
    Nx.Tim:Sta('MCRPlayerDurability',3,self,self.Durability)
end
function C:Initialize()
    self:RefreshRiding();self:Durability()
end
Nx.NXWarehouseKeyToggleShow=retired
Nx.Map.OBTW=retired

local register=Nx.RegisterEvent
function Nx:RegisterEvent(event,handler)
    if not handlers[handler] then return register(self,event,handler) end
end
local initialize=Nx.InG
function Nx:InG(...)
    local saved=MCRLegacyData and MCRLegacyData.NXWare
    local info=MCRLegacyData and MCRLegacyData.NXInfo
    if MCRLegacyData then MCRLegacyData.NXWare={Version=Nx.VERSIONW} end
    if MCRLegacyData then MCRLegacyData.NXInfo={Version=Nx.VERSIONINFO} end
    local ok,message=pcall(initialize,self,...)
    if MCRLegacyData then MCRLegacyData.NXWare=saved end
    if MCRLegacyData then MCRLegacyData.NXInfo=info end
    if not ok then error(message,0) end
end
local addItem=Nx.Men.AdI1
function Nx.Men:AdI1(index,label,...)
    if label=='Show Completed Quest Givers' then label='Show Completed Quest Givers (map only)' end
    if label~='Show Warehouse' and label~='Show Info 1 2' then return addItem(self,index,label,...) end
end
local addButton=Nx.ToB.AdB
function Nx.ToB:AdB(kind,...)
    if kind~='MapWarehouse' then return addButton(self,kind,...) end
end

local frame=CreateFrame('Frame')
for _,event in ipairs({'PLAYER_LOGIN','SKILL_LINES_CHANGED','CHAT_MSG_SKILL','UPDATE_INVENTORY_DURABILITY','PLAYER_EQUIPMENT_CHANGED'}) do frame:RegisterEvent(event) end
frame:SetScript('OnEvent',function(_,event)
    if event=='PLAYER_LOGIN' or event=='SKILL_LINES_CHANGED' or event=='CHAT_MSG_SKILL' then C:RefreshRiding() end
    if event=='PLAYER_LOGIN' or event=='UPDATE_INVENTORY_DURABILITY' or event=='PLAYER_EQUIPMENT_CHANGED' then C:Durability() end
end)
C.frame=frame
