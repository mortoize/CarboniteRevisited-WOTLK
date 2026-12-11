local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local M = MortoizeCarboniteRevisited
local atlas = M.FarmAtlas
if not atlas then return end

local nav = {}
M.Navigation = nav
local targets = {}
local searches = setmetatable({}, {__mode='v'})

local function finite(x)
    return type(x)=='number' and x==x and x>-math.huge and x<math.huge
end

local function getMap()
    if M.blocked or not M.ready or not Nx or not Nx.Map or not Nx.Map.GeM then return end
    local map = Nx.Map:GeM(1)
    if map and map.MWI and map.Tar and map.GWP and map.STXY and map.CTO then return map end
end

local function positionIssue(map)
    if map.MCRPositionIssue then return map.MCRPositionIssue end
    local here = map.MWI[map.RMI]
    local age = finite(map.MCRMapSampleAt) and GetTime()-map.MCRMapSampleAt
    if not here or not here.Con or not map.MCRPositionReady or not finite(map.PlX) or not finite(map.PlY)
        or not age or age<0 or age>3 then return 'position' end
end

local function findTarget(map, owner)
    local previous = targets[owner]
    if previous and map then
        for i, target in ipairs(map.Tar) do
            if previous.target==target then return i, previous end
        end
        targets[owner] = nil
    end
end

function nav:GetActive(owner)
    local map = getMap()
    local previous=targets[owner]
    local index, record = findTarget(map or (previous and previous.map),owner)
    if not record then return end
    local result = {}
    for k,v in pairs(record.site) do result[k]=v end
    result.state, result.queueIndex, result.current = 'active', index, index==1
    if not map then
        result.state,result.routeIssue='last-known','unavailable'
        return result
    end
    if result.current then
        result.routeIssue = positionIssue(map) or (map.MCRRouteTarget==record.target and map.MCRRouteIssue) or nil
    end
    return result
end

function nav:Stop(owner)
    if not owner then return false end
    searches[owner]=nil
    local map = getMap()
    local index = findTarget(map,owner)
    if not index then return false end
    table.remove(map.Tar,index)
    targets[owner]=nil
    map.Tra1={}
    map.UTD1=0
    return true
end

local errors={
    area='Known fishing area', no_school='No verified fishing school', position='Player position unavailable',
    floor='Current or destination floor is uncertain', passage='No verified floor passage',
    routing_disabled='Enable travel routing to cross floors', unreachable='No known route',
    unavailable='Carbonite navigation is unavailable', unmapped='No verified source', waypoint='Waypoint creation failed',
    mode='Choose nearest or schools', owner='Supply a navigation owner', superseded='Search stopped or replaced',
    filters='No resource locations match the current source and skill filters',
}

local function failure(options, reason, detail)
    local result = detail or {}
    result.state, result.reason = 'failed', reason
    local message=errors[reason] or reason
    result.message=result.label and message..' • '..result.label or message
    result.active = nav:GetActive(options.owner)
    return result
end

-- Index texture names (used by the atlas) and display names (used by callers).
-- Floor zero is an outdoor zone. A duplicated name on one floor is ambiguous.
local function calibration(map)
    local zones={}
    local function add(name,floor,id)
        if type(name)~='string' then return end
        name=name:lower()
        local floors=zones[name] or {}
        zones[name]=floors
        if floors[floor]==nil then floors[floor]=id
        elseif floors[floor]~=id then floors[floor]=false end
    end
    for id,entry in pairs(map.MWI) do
        -- Battleground NPCs can be approached within the active battleground;
        -- never resolve their coordinates as an outdoor entrance destination.
        if id==map.RMI and type(entry)=='table' and entry.Con==9 then add(entry.Nam,0,id)end
        if finite(id) and id>0 and type(entry)=='table' and entry.Con and type(entry.Ove1)=='string'
            and finite(entry[1]) and entry[1]>0 and finite(entry[4]) and finite(entry[5]) then
            local floor=entry.MaL1 or 0
            add(entry.Ove1,floor,id)
            add(entry.Nam,floor,id)
        end
    end
    return zones
end

local function begin(options)
    if not options.preview and not options.owner then return nil,'owner' end
    local map=getMap()
    if not map then return nil,'unavailable' end
    local issue=positionIssue(map)
    if issue then return nil,issue end
    local routing=Nx.Tra and Nx.Tra.GOp and Nx.Tra.GOp.MapRouteUse
    if routing and (not M.Travel or not M.Travel.Estimate) then return nil,'unavailable' end
    local ctx={map=map,from=map.RMI,px=map.PlX,py=map.PlY,zones=calibration(map),
        travel=routing and M.Travel,side=UnitFactionGroup('player')}
    if not options.preview then searches[options.owner]=ctx end
    return ctx
end

local function resolve(ctx,v)
    if type(v.zone)~='string' or (v.faction and v.faction~='Neutral' and v.faction~=ctx.side) then return end
    local floors=ctx.zones[v.zone:lower()]
    if not floors then return end
    local id=floors[v.floor or 0]
    if not id and (floors[1] or floors[2]) then ctx.issue='floor' end
    return id
end

local function consider(ctx,id,v,x,y,npc,encodedPoint)
    local map=ctx.map
    if not finite(x) or not finite(y) or x<0 or y<0 or x>1 or (not encodedPoint and y>1) or (x==0 and y==0) then return end
    local wx,wy=map:GWP(id,x*100,y*100)
    if not finite(wx) or not finite(wy) then return end
    local cost,issue
    local here,there=map.MWI[ctx.from],map.MWI[id]
    if ctx.travel then
        cost,issue=ctx.travel:Estimate(ctx.from,ctx.px,ctx.py,id,wx,wy)
    elseif here.Con==there.Con then
        -- No straight-line estimates into or out of the sewer overlay.
        if encodedPoint and (id>=10000 or ctx.from>=10000) or ctx.from~=id and (here.L1I or there.L1I or
            (here.Ove1==there.Ove1 and (here.MaL1 or 0)~=(there.MaL1 or 0))) then
            issue='routing_disabled'
        else
            cost=4.575*math.sqrt((wx-ctx.px)^2+(wy-ctx.py)^2)
        end
    end
    if not finite(cost) then
        if issue and issue~='unreachable' then ctx.issue=issue end
        return
    end
    if ctx.best and ctx.best.cost<=cost then return end
    if npc and M.Indoor and ctx.travel then
        local indoorIssue=M.Indoor:ApproachIssue(map,{MaI=id,TMX=wx,TMY=wy,TaN1=v.name})
        if indoorIssue then ctx.issue=indoorIssue;return end
    end
    ctx.best={id=v.id,spawn=v.spawn,name=v.name,zone=v.zone,kind=v.kind,mapID=id,mapName=there.Nam or v.zone,
        floor=there.MaL1 or 0,x=x,y=y,cost=cost,selectionBasis=ctx.travel and 'travel-time' or 'same-continent-distance',
        costUnit=ctx.travel and 'seconds' or 'yards'}
    return ctx.best
end

local function finish(ctx,options)
    local best,map=ctx.best,ctx.map
    if not options.preview then
        if searches[options.owner]~=ctx then return failure(options,'superseded') end
        searches[options.owner]=nil
    end
    local issue=positionIssue(map)
    if map~=getMap() or map.RMI~=ctx.from or issue then return failure(options,issue or 'position') end
    if not best then return failure(options,ctx.issue or 'unreachable') end
    if options.preview then best.state='preview';return best end

    local key=table.concat({best.targetType,best.itemID or '',best.id,best.spawn or '',best.mapID,best.x,best.y,best.label},':')
    local previous,old=findTarget(map,options.owner)
    if old and old.key==key then
        old.site=best
        map:CTO(previous,1)
    else
        local target=map:STXY(best.mapID,best.x*100,best.y*100,best.label,true)
        if not target then return failure(options,'waypoint') end
        target.MCRFarmArea=best.area
        if best.area or best.targetType=='npc' then target.Rad=-1 end
        if previous then table.remove(map.Tar,previous) end
        targets[options.owner]={map=map,target=target,key=key,site=best}
        map:CTO(-1,1)
    end
    map.UTD1=0
    return nav:GetActive(options.owner)
end

-- Personal points use verified Carbonite IDs and inherited encoded floor Y.
-- They share the existing route/position checks and isolated target ownership.
function nav:Point(point,options)
    options=options or {}
    local ctx,reason=begin(options)
    if not ctx then return failure(options,reason) end
    local id=point and point.mapID
    if not point or not M.Fixes:ValidPeerXY(id,point.x,point.y) then return failure(options,'floor') end
    local best=consider(ctx,id,{id=1,name=point.name or 'Favourite',zone=point.zone or ctx.map.MWI[id].Nam},point.x/100,point.y/100,false,true)
    if best then best.targetType='favorite';best.label=point.name or 'Favourite' end
    return finish(ctx,options)
end

-- Callers supply verified, stationary NPC spawns with normalized coordinates.
function nav:NPC(candidates,options)
    options=options or {}
    local ctx,reason=begin(options)
    if not ctx then return failure(options,reason) end
    for index,v in ipairs(candidates or {}) do
        if type(v)=='table' and finite(v.id) and v.id>0 and type(v.name)=='string' and v.name~='' then
            local id=resolve(ctx,v)
            local best=id and consider(ctx,id,v,v.x,v.y,true)
            if best then
                best.candidateIndex,best.targetType,best.label=index,'npc',v.name
            end
        end
        if options.checkpoint and index%(options.checkpointEvery or 64)==0 then options.checkpoint() end
    end
    return finish(ctx,options)
end

-- Resource selection shares the existing position, route, ownership and area
-- contracts. The atlas reader visits every eligible recorded spawn.
function nav:Resource(kind,key,options)
    options=options or {}
    local R=M.Resources
    if not R then return failure(options,'unavailable') end
    R:Catalog()
    if kind and not R.catalog[kind] or key and (not kind or not R.catalog[kind][key]) then return failure(options,'unmapped') end
    local ctx,reason=begin(options)
    if not ctx then return failure(options,reason) end
    local clouds={};local visited=0
    local function checkpoint()if options.checkpoint then options.checkpoint() end end
    for _,category in ipairs(kind and {kind} or R.kinds) do
        atlas:VisitResources(category,key,function(point)
            local id=resolve(ctx,point)
            if not id then return end
            visited=visited+1
            local cloudKey
            if category=='S' or category=='D' then
                cloudKey=id..':'..category..':'..point.id;clouds[cloudKey]=clouds[cloudKey] or {}
                clouds[cloudKey][#clouds[cloudKey]+1]={point.x*100,point.y*100}
            end
            local best=consider(ctx,id,point,point.x,point.y)
            if best then best.resourceKind=category;best.resourceKey=point.resourceKey;best.observed=point.observed;best.source=point.source;best.cloudKey=cloudKey end
        end,{maps=options.maps,keys=options.keys,checkpoint=checkpoint,stableFilters=options.stableFilters})
    end
    if ctx.best then
        local best=ctx.best
        if M.Areas and clouds[best.cloudKey] then for _,region in ipairs(M.Areas:Build(clouds[best.cloudKey])) do
            if #region.points>1 and M.Areas:Contains(region,best.x*100,best.y*100) then best.area=region;break end
        end end
        best.targetType='resource';best.label=best.name..' ('..R.labels[best.resourceKind]..')'..(best.area and ' - Farm area' or '')
    elseif visited==0 then
        if R:AreaOnly(kind,key) then return failure(options,'area',{label=R.catalog.W[key].name,areas={R.catalog.W[key].name}}) end
        return failure(options,'filters')
    end
    return finish(ctx,options)
end

local function observed(v,map,checkpoint)
    local categories={Herbalism='H',Mining='M',Fishing='F'}
    local cat=categories[v.kind]
    local realm=MCRGatherDB and MCRGatherDB.realms and MCRGatherDB.realms[GetRealmName()]
    local maps=cat and realm and realm.observed and realm.observed[cat]
    local entry=maps and maps[v.mapID] and M.Gathering and M.Gathering.Lookup and M.Gathering:Lookup(cat,v.name)
    local points=entry and maps[v.mapID][entry.id]
    if type(points)~='table' then return end
    local units=map.MWI[v.mapID][1]*4.575
    for _,point in pairs(points) do
        if type(point)=='table' and finite(point.x) and finite(point.y) and point.x>=0 and point.y>=0
            and point.x<=100 and point.y<=100 and (point.x~=0 or point.y~=0) then
            local dx=(point.x-v.x*100)*units
            local dy=(point.y-v.y*100)*units/1.5
            if dx*dx+dy*dy<=64 then return true end
        end
        checkpoint()
    end
end

local function areaInfo(itemID)
    local areas,seen={},{}
    atlas:VisitFishingAreas(itemID,function(_,name)
        if not seen[name] then areas[#areas+1]=name;seen[name]=true end
    end)
    return {itemID=itemID,targetType='area',selectionBasis='named-area',areas=areas,label=table.concat(areas,', ')}
end

local function farm(itemID,options,legacy)
    itemID=tonumber(itemID)
    if not atlas:HasLocations(itemID) then return failure(options,'unmapped') end
    local mode=options.fishingMode
    if mode and mode~='nearest' and mode~='schools' then return failure(options,'mode') end
    local fishing=atlas:HasFishingAreas(itemID)
    if not mode and fishing and not legacy then
        mode=M.GatherSettings and M:GatherSettings().fishingMode or 'nearest'
    end
    if not atlas:Sample(itemID) then
        return failure(options,mode=='schools' and 'no_school' or 'area',areaInfo(itemID))
    end
    local ctx,reason=begin(options)
    if not ctx then return failure(options,reason) end
    local work,schools,clouds=0,0,{}
    local function checkpoint()
        work=work+1
        if options.checkpoint and work%64==0 then options.checkpoint() end
    end
    local function visit(v,spotX,spotY)
        if v.kind=='Fishing' then schools=schools+1 end
        local id=resolve(ctx,v)
        if not id then return false end
        local x,y=spotX or v.x,spotY or v.y
        local cloudKey
        if v.kind=='Drop' or v.kind=='Skinning' then
            cloudKey=id..':'..v.kind..':'..v.id
            clouds[cloudKey]=clouds[cloudKey] or {}
            clouds[cloudKey][#clouds[cloudKey]+1]={x*100,y*100}
        end
        local best=consider(ctx,id,v,x,y)
        if best then best.cloudKey=cloudKey end
    end
    atlas:VisitSites(itemID,visit,checkpoint,fishing or mode~=nil)
    if fishing and mode~='schools' and (mode=='nearest' or not ctx.best) then
        atlas:VisitWaterSites(itemID,visit,checkpoint)
    end
    if legacy and fishing and not mode and not ctx.best then atlas:VisitSites(itemID,visit,checkpoint) end
    local best=ctx.best
    if not best then
        if mode=='schools' and schools==0 then ctx.issue='no_school' end
        return finish(ctx,options)
    end
    if M.Areas and clouds[best.cloudKey] then
        for _,region in ipairs(M.Areas:Build(clouds[best.cloudKey])) do
            if #region.points>1 and M.Areas:Contains(region,best.x*100,best.y*100) then best.area=region;break end
        end
    end
    best.observed=observed(best,ctx.map,checkpoint) or false
    best.itemID=itemID
    best.targetType=best.kind=='Fishing' and 'school' or best.kind=='Open water' and 'shore' or best.kind
    local method=best.targetType=='shore' and (options.waterLabel or 'Open water near shore')
        or best.targetType=='school' and (options.schoolLabel or 'Fishing school')
        or best.kind=='Drop' and options.dropLabel or best.kind
    local itemName=options.name or GetItemInfo('item:'..itemID) or tostring(itemID)
    best.label=itemName..' • '..best.name..' ('..method..')'
    if best.area then best.label=best.label..' • Farm area' end
    return finish(ctx,options)
end

function nav:Farm(itemID,options)
    return farm(itemID,options or {},false)
end

function nav:FarmCommand(message)
    local arg,mode=message:match('^%s*%S+%s+(%S+)%s*(%S*)%s*$')
    if arg=='stop' then self:Stop(atlas);return end
    if not tonumber(arg) then M:Print(__m('Usage: /mcr farm <itemID> [nearest|schools]'));return end
    local result=self:Farm(arg,{owner=atlas,fishingMode=mode~='' and mode or nil})
    if result.state=='failed' then
        M:Print(result.message)
    else
        M:Print(('%s • %s %.2f, %.2f'):format(result.label,result.mapName,result.x*100,result.y*100))
    end
end

-- Original return convention and school-first fallback for existing clients.
function atlas:Navigate(itemID,options)
    local request={owner=self}
    for k,v in pairs(options or {}) do request[k]=v end
    local result=farm(itemID,request,true)
    if result.state=='failed' then return nil,result.reason end
    return result
end

function atlas:StopNavigation(owner)
    nav:Stop(owner or self)
end
