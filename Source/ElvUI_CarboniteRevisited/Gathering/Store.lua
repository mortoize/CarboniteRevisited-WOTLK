local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR = MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local G = { indexes=setmetatable({}, {__mode="k"}), names={}, stats={inserted=0,merged=0,rejected=0,comparisons=0} }
MCR.Gathering = G
function G:ScheduleDisplay()
    self.dirty=true
    if self.displayDriver then self.displayDriver:Show() end
end
local storage = {H="NXHerb",M="NXMine"}

--- Returns the active realm's separate observation and import store.
function G:State()
    MCRGatherDB = MCRGatherDB or {version=1,realms={},quarantine={}}
    MCRGatherDB.realms = MCRGatherDB.realms or {}
    MCRGatherDB.quarantine = MCRGatherDB.quarantine or {}
    local realm = GetRealmName and GetRealmName() or "Unknown"
    if realm~=self.realm then self.observationIndexes=nil end
    local state = MCRGatherDB.realms[realm]
    if not state then state={observed={},imported={}};MCRGatherDB.realms[realm]=state end
    state.observed=state.observed or {};state.imported=state.imported or {}
    self.realm, self.state = realm, state
    return state
end

--- Rejects unavailable maps and out-of-range coordinates before indexing.
function G:Valid(mapId,x,y)
    local info = Nx.Map.MWI[mapId]
    return MCR.Fixes:IsFinite(x) and MCR.Fixes:IsFinite(y) and x>=0 and x<=100
        and y>=0 and y<=100 and (x~=0 or y~=0) and info
        and MCR.Fixes:IsFinite(info[1]) and info[1]>0
end

--- Reads both old bare coordinates and counted legacy records without throwing.
function G:Decode(record)
    if type(record)~="string" then return end
    local xy,count=record:match("^(%x%x%x%x%x%x)%^(%d+)$")
    if not xy then xy=record:match("^(%x%x%x%x%x%x)$");count=1 end
    if not xy then return end
    count=tonumber(count)
    if not count or count<1 or count>100000000 then return end
    local x,y=tonumber(xy:sub(1,3),16)/40.9,tonumber(xy:sub(4,6),16)/40.9
    if x>100 or y>100 or (x==0 and y==0) then return end
    return x,y,count
end

--- Saves invalid legacy entries in a separate recoverable table.
function G:Quarantine(kind,mapId,id,record)
    self:State()
    local invalid=MCRGatherDB.quarantine
    invalid[#invalid+1]={kind=kind,map=mapId,id=id,record=record}
    self.stats.rejected=self.stats.rejected+1
end

--- Normalizes one legacy node list and constructs its yard-based spatial index.
function G:Index(list,kind,mapId,id)
    local index=self.indexes[list]
    local units=Nx.Map.MWI[mapId][1]*4.575
    local radius=8
    if index and index.length==#list and index.units==units then return index end
    local clean={}
    local positions={}
    for position in pairs(list) do
        if type(position)=="number" and position>=1 and position==math.floor(position) then positions[#positions+1]=position
        else self:Quarantine(kind,mapId,id,list[position]) end
    end
    table.sort(positions)
    for _,position in ipairs(positions) do
        local record=list[position]
        local x,y,count=self:Decode(record)
        if x then clean[#clean+1]=Nx:CMXY(x,y).."^"..count
        else self:Quarantine(kind,mapId,id,record) end
    end
    for key in pairs(list) do list[key]=nil end
    index={cells={},units=units,radius=radius,length=#clean}
    for position,record in ipairs(clean) do
        list[position]=record
        local x,y=self:Decode(record)
        local key=math.floor(x*units/radius)..":"..math.floor(y*units/1.5/radius)
        index.cells[key]=index.cells[key] or {};index.cells[key][position]=true
    end
    self.indexes[list]=index
    return index
end

--- Finds a same-type node using neighboring spatial cells instead of a full scan.
function G:Find(index,list,x,y)
    local cx,cy=math.floor(x*index.units/index.radius),math.floor(y*index.units/1.5/index.radius)
    local nearest,distance
    for dx=-1,1 do for dy=-1,1 do
        for position in pairs(index.cells[(cx+dx)..":"..(cy+dy)] or {}) do
            local nx,ny=self:Decode(list[position])
            if nx then
                self.stats.comparisons=self.stats.comparisons+1
                local current=((nx-x)*index.units)^2+((ny-y)*index.units/1.5)^2
                if current<=index.radius^2 and (not distance or current<distance) then nearest,distance=position,current end
            end
        end
    end end
    return nearest
end

--- Inserts or updates one node while retaining rare and rich resource identities.
function G:AddLegacy(kind,id,mapId,x,y)
    if id==nil or not self:Valid(mapId,x,y) or not storage[kind] and kind~=" " then
        self.stats.rejected=self.stats.rejected+1;return false
    end
    if kind~=" " and not Nx.GaI1[kind][id] then self.stats.rejected=self.stats.rejected+1;return false end
    MCRLegacyData.NXGather=MCRLegacyData.NXGather or {}
    local category=storage[kind] or "Misc"
    local root=MCRLegacyData.NXGather
    root[category]=root[category] or {};root[category][mapId]=root[category][mapId] or {}
    local list=root[category][mapId][id]
    if type(list)~="table" then
        if list~=nil then self:Quarantine(kind,mapId,id,list) end
        list={};root[category][mapId][id]=list
    end
    local index=self:Index(list,kind,mapId,id)
    local position=self:Find(index,list,x,y)
    local count=1
    if position then
        local nx,ny,previous=self:Decode(list[position])
        local oldKey=math.floor(nx*index.units/index.radius)..":"..math.floor(ny*index.units/1.5/index.radius)
        index.cells[oldKey][position]=nil
        count=math.min(previous+1,100000000)
        x,y=(nx*previous+x)/(previous+1),(ny*previous+y)/(previous+1)
        self.stats.merged=self.stats.merged+1
    else position=#list+1;self.stats.inserted=self.stats.inserted+1 end
    list[position]=Nx:CMXY(x,y).."^"..count
    local nx,ny=self:Decode(list[position])
    local cell=math.floor(nx*index.units/index.radius)..":"..math.floor(ny*index.units/1.5/index.radius)
    index.cells[cell]=index.cells[cell] or {};index.cells[cell][position]=true;index.length=#list
    self:ScheduleDisplay()
    return true,position
end

--- Converts a supported GatherMate packed coordinate to native zone percentages.
function G:DecodeGatherMate(coord)
    if not MCR.Fixes:IsFinite(coord) or coord~=math.floor(coord) or coord<0 or coord>100009999 then return end
    local x,y=math.floor(coord/10000)/100,(coord%10000)/100
    if x<0 or x>100 or y<0 or y>=100 or (x==0 and y==0) then return end
    return x,y
end

--- Reads a built-in coordinate and its merged source flags without other addons.
function G:DecodeBuiltIn(packed)
    if not MCR.Fixes:IsFinite(packed) or packed~=math.floor(packed) or packed<0 then return end
    local x,y=self:DecodeGatherMate(math.floor(packed/8))
    if x then return x,y,packed%8 end
end

--- Finds a resource by its localized name without collapsing pooled alternatives.
function G:Lookup(kind,name)
    return type(name)=="string" and self.names[kind] and self.names[kind][name]
end

--- Adds source catalogue entries without changing existing legacy node identifiers.
function G:InstallCatalog()
    local locale=GetLocale()
    for kind,catalog in pairs(MCR.GatherCatalog) do
        self.names[kind]={}
        for _,entry in pairs(catalog) do
            self.names[kind][entry.name]=entry
            self.names[kind][entry.names[locale] or entry.name]=entry
            if storage[kind] and not Nx.GaI1[kind][entry.legacy] then
                local icon=kind=="H" and "INV_Misc_Herb_01" or "INV_Pick_02"
                Nx.GaI1[kind][entry.legacy]={entry.skill,icon,entry.name,entry.names.deDE or entry.name,
                    entry.names.frFR or entry.name,entry.names.esES or entry.name}
            end
        end
    end
end

--- Records a confirmed local interaction separately from imported seed data.
function G:Observe(kind,entry,mapId,x,y)
    if not entry or not self:Valid(mapId,x,y) then return false end
    local state=self:State()
    state.observed[kind]=state.observed[kind] or {};state.observed[kind][mapId]=state.observed[kind][mapId] or {}
    local map=state.observed[kind][mapId];map[entry.id]=map[entry.id] or {}
    local key=Nx:CMXY(x,y);local previous=map[entry.id][key]
    map[entry.id][key]={x=x,y=y,count=(previous and previous.count or 0)+1,lastSeen=time()}
    self.observationIndexes=nil
    self:ScheduleDisplay()
    return true
end

--- Validates saved node records once, retaining rejected payloads in quarantine.
function G:Initialize()
    self:State()
    MCRLegacyData.NXGather=MCRLegacyData.NXGather or {NXHerb={},NXMine={},Misc={}}
    for kind,category in pairs(storage) do
        for mapId,types in pairs(MCRLegacyData.NXGather[category] or {}) do
            if type(types)=="table" and Nx.Map.MWI[mapId] then
                for id,list in pairs(types) do if type(list)=="table" then self:Index(list,kind,mapId,id) end end
            end
        end
    end
    for mapId,types in pairs(MCRLegacyData.NXGather.Misc or {}) do
        if type(types)=="table" and Nx.Map.MWI[mapId] then
            for id,list in pairs(types) do if type(list)=="table" then self:Index(list," ",mapId,id) end end
        end
    end
    self:ScheduleDisplay()
end

G:InstallCatalog()
Nx.Gat=function(_,category,id,mapId,x,y)
    return G:AddLegacy(category=="NXHerb" and "H" or category=="NXMine" and "M" or category=="Misc" and " " or "?",id,mapId,x,y)
end
local herbName,miningName=Nx.HNTI,Nx.MNTI
Nx.HNTI=function(self,name) local entry=G:Lookup("H",name);return entry and entry.legacy or name and herbName(self,name) end
Nx.MNTI=function(self,name) local entry=G:Lookup("M",name);return entry and entry.legacy or name and miningName(self,name) end
Nx.GIC=function()
    MCR:GatherSettings().builtin=true
    G:ScheduleDisplay()
    MCR:Print(__m("Revisited's resource database is built in. /mcr gather opens its settings."))
end
