local function __m(value)local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizeCarboniteRevisited
if not M or M.blocked then return end
local A,G=M.FarmAtlas,M.Gathering
if not A or not G then return end
local R={kinds={'H','M','F','W','S','D','G','T'},labels={H='Herbalism',M='Mining',F='Fishing pools',W='Fishing waters',
    S='Skinning',D='Material drops',G='Gas clouds',T='Treasure'}}
M.Resources=R
local textures={H='INV_Misc_Flower_02',M='INV_Ore_Copper_01',F='Trade_Fishing',W='INV_Fishingpole_02',
    S='INV_Misc_Pelt_Wolf_01',D='INV_Misc_Bag_10',G='INV_Gizmo_ZapThrottleGasCollector',T='INV_Misc_Chest_01'}
local function finite(x)return type(x)=='number' and x==x and x>-math.huge and x<math.huge end
function R:Catalog()
    if self.catalog then return self.catalog end
    self.catalog={};self.byGather={};self.byFarm={}
    for _,kind in ipairs(self.kinds) do self.catalog[kind]={};self.byGather[kind]={};self.byFarm[kind]={} end
    local function spec(kind,name,skill)
        local key=name:lower();local row=self.catalog[kind][key]
        if not row then row={key=key,name=name,kind=kind,skill=skill or 0,gather={},farm={},legacy={},texture='Interface\\Icons\\'..textures[kind]};self.catalog[kind][key]=row end
        row.skill=math.min(row.skill,skill or 0)
        return row
    end
    for kind,entries in pairs(M.GatherCatalog or {}) do
        for id,entry in pairs(entries) do
            local row=spec(kind,entry.name,entry.skill)
            row.gather[id]=entry;row.texture=entry.texture or row.texture
            if entry.legacy then row.legacy[entry.legacy]=entry end
            self.byGather[kind][id]=row
        end
    end
    for kind,entries in pairs(A.mapSourceInfo or {}) do
        for id,entry in pairs(entries) do
            local name=kind=='W' and A.fishingAreas[entry[1]][1] or A.farmSources[entry[1]]
            local row=spec(kind,name,entry[2]);row.farm[id]=entry;self.byFarm[kind][id]=row
            row.loot=entry[3] or ''
        end
    end
    for id,area in pairs(A.fishingAreas or {}) do
        local row=spec('W',area[1],1);row.farm[id]=row.farm[id] or {id,1,''};self.byFarm.W[id]=row
    end
    local ever=spec('T',__m('Everfrost Chip'),0);ever.legacy.Everfrost=true
    return self.catalog
end
function R:Match(kind,key,id,farm)
    self:Catalog()
    local row=(farm and self.byFarm or self.byGather)[kind][id]
    return row and (not key or row.key==key) and row
end
function R:AreaOnly(kind,key)
    local row=kind=='W' and self:Catalog().W[key]
    if not row then return false end
    for id in pairs(row.farm) do if A.fishingAreas[id] and A.fishingAreas[id][2]~='' then return false end end
    return true
end

-- A shared streaming reader. Summary mode emits one existing coordinate per
-- source/map; navigation visits the complete point sets, including extra spawns.
local decode,decodeGatherMate,decodeBuiltIn,valid,match=G.Decode,G.DecodeGatherMate,G.DecodeBuiltIn,G.Valid,R.Match
function A:VisitResources(kind,key,visit,options)
    options=options or {};R:Catalog()
    local settings=M:GatherSettings();local state=G:State();local checked=options.checkpoint or function()end
    local summary,seen=options.summary,{}
    if settings.skillFilter and not G.skills then G:ReadSkills() end
    -- Only our Guide worker and synchronous zone summary opt in: their filters
    -- stay fixed for this query. Extension callbacks and dynamic filters retain
    -- the original per-point reads and decoder calls. Recheck owners after yields.
    local function stableFilters()
        return getmetatable(options)==nil and options.stableFilters==true
            and (not options.maps or type(options.maps)=='table' and getmetatable(options.maps)==nil)
            and (not options.keys or type(options.keys)=='table' and getmetatable(options.keys)==nil)
            and G.Decode==decode and G.DecodeGatherMate==decodeGatherMate and G.DecodeBuiltIn==decodeBuiltIn
            and G.Valid==valid and R.Match==match
    end
    local function selectedMap(mapID)
        return not stableFilters() or not options.maps or options.maps[mapID]
    end
    local function selectedRow(row)
        return not stableFilters() or not options.keys or getmetatable(row)~=nil
            or type(row.key)~='string' or options.keys[kind..':'..row.key]
    end
    local function emit(row,mapID,x,y,id,rank,source,observed)
        if not row or key and row.key~=key or type(mapID)~='number' or mapID<=0 or not G:Valid(mapID,x,y) then return end
        if options.keys and not options.keys[kind..':'..row.key] then return end
        local map=Nx.Map.MWI[mapID]
        if not map.Con or options.maps and not options.maps[mapID] then return end
        if settings.skillFilter and (rank>0 or kind=='H' or kind=='M' or kind=='F' or kind=='W' or kind=='S' or kind=='G')
            and (G.skills[kind] or 0)<math.max(1,rank) then return end
        local unique=mapID..':'..row.key..':'..(summary and '' or string.format('%.5f:%.5f',x,y))
        if seen[unique] then return end
        seen[unique]=true
        visit({id=id,name=row.name,kind=R.labels[kind],resourceKind=kind,resourceKey=row.key,zone=map.Nam,
            floor=map.MaL1 or 0,mapID=mapID,x=x/100,y=y/100,source=source,observed=observed,loot=row.loot})
    end
    for mapID,entries in pairs(state.observed[kind] or {}) do
        if selectedMap(mapID) then
        for id,points in pairs(entries) do
            local row=R:Match(kind,key,id)
            if row and selectedRow(row) then for _,point in pairs(points) do
                if type(point)=='table' then emit(row,mapID,point.x,point.y,id,row.gather[id].skill or 0,'Observed',true) end
                checked()
            end elseif row then checked() end
        end
        else checked() end
    end
    if settings.observedOnly then return end
    local native=kind=='H' and 'NXHerb' or kind=='M' and 'NXMine' or (kind=='G' or kind=='T') and 'Misc'
    for mapID,entries in pairs(native and MCRLegacyData.NXGather and MCRLegacyData.NXGather[native] or {}) do
        if selectedMap(mapID) then
        for id,points in pairs(entries) do
            local row
            for _,candidate in pairs(R.catalog[kind]) do if candidate.legacy[id] then row=candidate;break end end
            if id=='Gas' and kind=='G' and not key and not settings.skillFilter then row={key='gas',name='Gas cloud',kind='G'} end
            if row and (not key or row.key==key) and type(points)=='table' then
                if selectedRow(row) then for _,point in ipairs(points) do
                local x,y=G:Decode(point)
                local rank=type(row.legacy and row.legacy[id])=='table' and row.legacy[id].skill or row.skill or 0
                if x then emit(row,mapID,x,y,0,rank,'Saved Carbonite location',false) end
                checked()
                end else checked() end
            end
        end
        else checked() end
    end
    if not settings.builtin then return end
    for mapID,entries in pairs(state.imported[kind] or {}) do
        if selectedMap(mapID) then
        for id,points in pairs(entries) do
            local row=R:Match(kind,key,id)
            if row and selectedRow(row) then for packed in pairs(points) do
                local x,y=G:DecodeGatherMate(packed);if x then emit(row,mapID,x,y,id,row.gather[id].skill or 0,'Imported reference',false) end
                checked()
            end elseif row then checked() end
        end
        else checked() end
    end
    for mapID,entries in pairs(M.GatherDatabase.nodes[kind] or {}) do
        if selectedMap(mapID) then
        for id,points in pairs(entries) do
            local row=R:Match(kind,key,id)
            if row and selectedRow(row) then for _,packed in ipairs(points) do
                local x,y=G:DecodeBuiltIn(packed);if x then emit(row,mapID,x,y,id,row.gather[id].skill or 0,'Built-in reference',false) end
                checked();if summary and seen[mapID..':'..row.key..':'] then break end
            end elseif row then checked() end
        end
        else checked() end
    end
    for mapID,map in pairs(Nx.Map.MWI) do
        if type(mapID)=='number' and mapID>0 and map.Con and (map.MaL1 or 0)==0 and type(map.Ove1)=='string' then
            if selectedMap(mapID) then
            local zone=map.Ove1:lower();local records=self.mapSources[zone];local data=records and records[kind]
            if data and kind=='W' then
                for _,id in ipairs(data) do
                    local row=R:Match(kind,key,id,true)
                    if row and selectedRow(row) then for token,x,y in self.fishingAreas[id][2]:gmatch('([^,;]+),(%d+),(%d+)') do
                        if token:lower()==zone then emit(row,mapID,x/100,y/100,id,1,'Mapped shoreline',false) end
                        checked();if summary and seen[mapID..':'..row.key..':'] then break end
                    end elseif row then checked() end
                end
            elseif data then
                local extra=kind=='D' and self.farmDropPoints[records.zone] or self.farmNodePoints[records.zone]
                local expanded={}
                for id,x,y in data:gmatch('(%d+),(%d+),(%d+)') do
                    id=tonumber(id);local row=R:Match(kind,key,id,true)
                    if row and selectedRow(row) then
                        local rank=row.farm[id][2] or 0
                        emit(row,mapID,x/100,y/100,id,rank,'Farm atlas reference',false)
                        local packed=not summary and not expanded[id] and extra and extra[kind=='S' and -id or id]
                        expanded[id]=true
                        if packed then for offset=1,#packed,8 do
                            emit(row,mapID,tonumber(packed:sub(offset,offset+3),16)/100,tonumber(packed:sub(offset+4,offset+7),16)/100,id,rank,'Farm atlas spawn',false);checked()
                        end end
                    end
                    checked()
                end
            end
            else checked() end
        end
    end
end
function R:Zones(kind,key,options)
    local rows,byMap={},{}
    A:VisitResources(kind,key,function(point)
        local row=byMap[point.mapID]
        if not row then
            row={kind=kind,resourceKey=key,resource=true,name=self.catalog[kind][key].name,zone=point.zone,mapID=point.mapID,
                groups=0,key=kind..':'..key..':'..point.mapID};byMap[point.mapID]=row;rows[#rows+1]=row
        end
        row.groups=row.groups+1
    end,{summary=true,maps=options and options.maps,stableFilters=true})
    if #rows==0 and self:AreaOnly(kind,key) then
        local spec=self.catalog.W[key]
        if spec then rows[1]={kind=kind,resourceKey=key,resource=true,name=spec.name,zone=spec.name,areaOnly=true,
            groups=0,key=kind..':'..key..':area'} end
    end
    return rows
end

function R:Install(guide)
    local gather=guide:FiF('Gather')
    if gather.MCRResourcesInstalled then return end
    if M.Guide and M.Guide.InvalidateChecks then M.Guide:InvalidateChecks(guide) end
    self:Catalog();gather.MCRResourcesInstalled=true;gather.MCRResourceGroup=true
    local function fill(folder,kind)
        folder.MCRResourceGroup=true;folder.MCRResourceKind=kind
        for index=#folder,1,-1 do folder[index]=nil end
        for key,spec in pairs(self.catalog[kind]) do
            local node={Nam=spec.name,Tx=textures[kind],MCRResourceKey=key,MCRResourceKind=kind,Co21=spec.loot,
                FiT1=spec.name..'\n'..(spec.loot or '')}
            for _,entry in pairs(spec.gather) do
                if entry.legacy then node.T='$'..kind..entry.legacy;node.Id=entry.legacy;break end
            end
            folder[#folder+1]=node
        end
        table.sort(folder,function(a,b)return a.Nam<b.Nam end)
    end
    for _,kind in ipairs(self.kinds) do
        local name=kind=='H' and 'Herb' or kind=='M' and 'Ore' or kind=='G' and 'Gas' or self.labels[kind]
        local folder
        for _,child in ipairs(gather) do if child.Nam==name then folder=child;break end end
        if not folder then folder={Nam=name,Tx=textures[kind]};gather[#gather+1]=folder end
        fill(folder,kind)
    end
    for _,folder in ipairs(gather) do
        if folder.MCRCategories then
            folder.MCRResourceGroup=true
            for _,child in ipairs(folder) do if child.MCRGatherKind then fill(child,child.MCRGatherKind) end end
        elseif folder.Nam=='Everfrost Chip' then folder.MCRResourceKind='T';folder.MCRResourceKey='everfrost chip' end
    end
end
