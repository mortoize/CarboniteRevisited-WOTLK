local function __m(value)local L=_G['ElvUI_CarboniteRevisited_DocumentationLocale'];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local G=MCR.Gathering
local skillSpells={H=9134,M=2575,F=7620,S=8613,G=4036}

--- Reads gathering ranks once when filters or skills change.
function G:ReadSkills()
    local ranks={};self.skills={}
    for index=1,GetNumSkillLines() do
        local name,header,_,rank,temporary,permanent=GetSkillLineInfo(index)
        if not header then ranks[name]=(rank or 0)+(temporary or 0)+(permanent or 0) end
    end
    for kind,id in pairs(skillSpells) do
        self.skills[kind]=ranks[GetSpellInfo(id)] or 0
    end
    self.skills.H=math.max(self.skills.H,ranks[GetSpellInfo(2366)] or 0)
    self.skills.W=self.skills.F
end

--- Selects useful resource categories automatically or uses explicit user choices.
function G:Enabled(kind,settings)
    if settings.mode=="all" then return true end
    if settings.mode=="custom" then return settings["show"..kind] end
    if not self.skills then self:ReadSkills() end
    return (self.skills[kind] or 0)>0
end

--- Checks confirmed observations near a saved node using a cached spatial grid.
function G:IsObserved(kind,nodeId,mapId,x,y)
    local state=self.state or self:State()
    local source=state.observed[kind] and state.observed[kind][mapId] and state.observed[kind][mapId][nodeId]
    if not source or not self:Valid(mapId,x,y) then return false end
    self.observationIndexes=self.observationIndexes or {}
    local key=kind..":"..mapId..":"..nodeId
    local index=self.observationIndexes[key]
    if not index then
        index={};local units=Nx.Map.MWI[mapId][1]*4.575
        for _,point in pairs(source) do
            local cell=math.floor(point.x*units/8)..":"..math.floor(point.y*units/1.5/8)
            index[cell]=index[cell] or {};index[cell][#index[cell]+1]=point
        end
        self.observationIndexes[key]=index
    end
    local units=Nx.Map.MWI[mapId][1]*4.575
    local cx,cy=math.floor(x*units/8),math.floor(y*units/1.5/8)
    for dx=-1,1 do for dy=-1,1 do
        for _,point in ipairs(index[(cx+dx)..":"..(cy+dy)] or {}) do
            if ((point.x-x)*units)^2+((point.y-y)*units/1.5)^2<=64 then return true end
        end
    end end
    return false
end

--- Applies profession and provenance filters to both native and new resource pins.
function G:ShouldShow(kind,legacyId,mapId,x,y)
    local id=MCR.GatherLegacyIDs[kind] and MCR.GatherLegacyIDs[kind][legacyId]
    local entry=id and MCR.GatherCatalog[kind][id]
    local settings=MCR:GatherSettings()
    if settings.skillFilter and entry and (entry.skill>0 or skillSpells[kind]) then
        if not self.skills then self:ReadSkills() end
        if (self.skills[kind] or 0)<math.max(1,entry.skill) then return false end
    end
    if settings.observedOnly then return id and self:IsObserved(kind,id,mapId,x,y) or false end
    return true
end

--- Adds meaningful source information to original Carbonite gather tooltips.
function G:LegacyTooltip(kind,legacyId,mapId,x,y,name)
    local id=MCR.GatherLegacyIDs[kind] and MCR.GatherLegacyIDs[kind][legacyId]
    local source=id and self:IsObserved(kind,id,mapId,x,y) and ("Observed â€˘ "..self.realm) or "Saved Carbonite location"
    return name.."\n"..source
end

local atlas=MCR.FarmAtlas
local icons={H="INV_Misc_Herb_01",M="INV_Pick_02",F="Trade_Fishing",W="INV_Fishingpole_02",
    S="INV_Misc_Pelt_Wolf_01",D="INV_Misc_Bag_10"}
local labels={H="Herbalism",M="Mining",F="Fishing pool",W="Fishing water",S="Skinning",D="Material drop"}
local empty={}
function G:FarmMapEntry(kind,id)
    if kind=="W" and id==0 then
        return {id=0,name="Fishing catch",skill=1,texture="Interface\\Icons\\"..icons.W}
    end
    local sources=atlas and atlas.mapSourceInfo and atlas.mapSourceInfo[kind]
    local info=sources and sources[id]
    if not info then return end
    local name=kind=="W" and atlas.fishingAreas[info[1]][1] or atlas.farmSources[info[1]]
    local known=self:Lookup(kind,name)
    return known or {id=id,name=name,skill=info[2],texture="Interface\\Icons\\"..icons[kind]}
end

local areaOwner=MCR.Areas
local areaBuilder=areaOwner and areaOwner.Build
local finiteOwner=MCR.Fixes
local finiteFunction=finiteOwner and finiteOwner.IsFinite
local geometry={entries={},count=0,units=0,bytes=0}
local function geometryMap(mapId)
    if type(mapId)~='number' or mapId~=mapId or mapId<=0 or mapId==math.huge then
        geometry={entries={},count=0,units=0,bytes=0};return false
    end
    if geometry.map~=mapId or MCR.Areas~=areaOwner or not MCR.Areas or MCR.Areas.Build~=areaBuilder
        or MCR.Fixes~=finiteOwner or not MCR.Fixes or MCR.Fixes.IsFinite~=finiteFunction then
        geometry={map=mapId,entries={},count=0,units=0,bytes=0}
    end
    return true
end
local function copyRegions(regions)
    local copy={}
    for i,region in ipairs(regions) do
        local r={cells={},rects={},points={}};copy[i]=r
        for cell,value in pairs(region.cells) do r.cells[cell]=value end
        for j,rect in ipairs(region.rects) do r.rects[j]={rect[1],rect[2],rect[3],rect[4]} end
        for j,p in ipairs(region.points) do r.points[j]={p[1],p[2],cell=p.cell} end
    end
    return copy
end
local function addSpawns(points,packed)
    if packed then for pos=1,#packed,8 do
        points[#points+1]={tonumber(packed:sub(pos,pos+3),16)/100,tonumber(packed:sub(pos+4,pos+7),16)/100}
    end end
end
local function farmRegions(mapId,kind,id,data,packed,points)
    local supportedMap=geometryMap(mapId)
    local owned=supportedMap and MCR.Areas==areaOwner and MCR.Areas.Build==areaBuilder
        and MCR.Fixes==finiteOwner and MCR.Fixes.IsFinite==finiteFunction
        and type(data)=='string' and (not packed or type(packed)=='string')
    if not owned then
        geometry={map=mapId,entries={},count=0,units=0,bytes=0}
        addSpawns(points,packed);return MCR.Areas:Build(points)
    end
    -- Immutable encoded input, independent of display revision/selection/skill.
    -- Admission stops at the bounds; existing useful entries survive a wide map.
    local key=kind..':'..id;local previous=geometry.entries[key]
    if previous and previous.data==data and previous.packed==packed then return copyRegions(previous.regions) end
    if previous then
        geometry.entries[key]=nil;geometry.count=geometry.count-1
        geometry.units=geometry.units-previous.units;geometry.bytes=geometry.bytes-previous.bytes
    end
    addSpawns(points,packed)
    local regions=MCR.Areas:Build(points)
    local bytes=#data+(packed and #packed or 0)
    if #points<=4096 and geometry.count<32 and geometry.bytes+bytes<=262144 then
        local units=0
        for _,region in ipairs(regions) do
            units=units+#region.points*3+#region.rects*4
            for _ in pairs(region.cells) do units=units+1 end
        end
        if geometry.units+units<=32768 then
            geometry.entries[key]={data=data,packed=packed,regions=copyRegions(regions),units=units,bytes=bytes}
            geometry.count=geometry.count+1;geometry.units=geometry.units+units;geometry.bytes=geometry.bytes+bytes
        end
    end
    return regions
end

-- Only decode the displayed zone and selected categories. The original item
-- navigator and this overlay share the same packed spawn coordinates.
function G:DrawFarmMap(mapId,settings,draw,drawArea)
    geometryMap(mapId)
    local mapInfo=Nx.Map.MWI[mapId]
    if not mapInfo or type(mapInfo.Ove1)~="string" or (mapInfo.MaL1 or 0)~=0 then return end
    local zone=mapInfo.Ove1:lower()
    local records=atlas and atlas.mapSources and atlas.mapSources[zone]
    if not records then return end
    local extra=atlas.farmNodePoints[records.zone] or empty
    if settings.skillFilter and not self.skills then self:ReadSkills() end
    for _,kind in ipairs({"H","M","F","W","S","D"}) do
        local data=records[kind]
        if data and self:Enabled(kind,settings) then
            local function marker(id)
                local entry=self:FarmMapEntry(kind,id)
                local info=atlas.mapSourceInfo[kind][id]
                local rank=info[2]
                if settings.skillFilter and rank>(self.skills[kind] or 0) then return end
                local source=labels[kind].." â€˘ Possible location"
                if info[3]~="" then source=source.."\n"..info[3] end
                return entry,source
            end
            if kind=="W" then
                for _,id in ipairs(data) do
                    local entry,source=marker(id)
                    if entry then
                        for token,x,y in atlas.fishingAreas[id][2]:gmatch("([^,;]+),(%d+),(%d+)") do
                            if token:lower()==zone then draw(kind,entry.id,x/100,y/100,source,.65,entry) end
                        end
                    end
                end
            else
                local sources={}
                for id,x,y in data:gmatch("(%d+),(%d+),(%d+)") do
                    id=tonumber(id);sources[id]=sources[id] or {}
                    sources[id][#sources[id]+1]={tonumber(x)/100,tonumber(y)/100}
                end
                for id,points in pairs(sources) do
                    local entry,source=marker(id)
                    if entry then
                        local pool=kind=="D" and (atlas.farmDropPoints or empty)[records.zone] or extra
                        local packed=pool and pool[kind=="S" and -id or id]
                        if MCR.Areas and (kind=="S" or kind=="D") then
                            for _,region in ipairs(farmRegions(mapId,kind,id,data,packed,points)) do
                                table.sort(region.points,function(a,b) return a[1]==b[1] and a[2]<b[2] or a[1]<b[1] end)
                                local area=#region.points>1
                                local tip=source..(area and "\nPossible spawn area; approximate footprint" or "")
                                if area and drawArea then drawArea(region,entry.name.."\n"..tip) end
                                for i,p in ipairs(region.points) do
                                    if i==1 or settings.allCreatures then
                                        draw(kind,entry.id,p[1],p[2],tip,.65,entry,i>1,area)
                                    end
                                end
                            end
                        else
                            addSpawns(points,packed)
                            for _,p in ipairs(points) do draw(kind,entry.id,p[1],p[2],source,.65,entry) end
                        end
                    end
                end
            end
        end
    end
end

--- Renders selected reference and observed nodes on the existing Carbonite map.
function G:Render(guide)
    local map=guide.Map
    if not map or not MCR.ready then return end
    local mapId=map:GCMI()
    if not mapId or mapId<=0 or not Nx.Map.MWI[mapId] then
        if guide.MCRGatherSignature or map.Dat and map.Dat['!MCRGather'] then map:IIT("!MCRGather","WP","",12,12) end
        guide.MCRGatherSignature,guide.MCRGatherLayer=nil,nil
        guide.MCRGatherNodes,guide.MCRGatherCatalog,guide.MCRGatherState=nil,nil,nil
        guide.MCRGatherDiagnostics={status='invalid-map',map=mapId}
        return
    end
    local settings=MCR:GatherSettings();local state=self.state or self:State()
    local nodes=MCR.GatherDatabase and MCR.GatherDatabase.nodes
    if settings.builtin and not settings.observedOnly and type(nodes)~='table' or type(MCR.GatherCatalog)~='table' then
        guide.MCRGatherSignature=nil
        if map.Dat and map.Dat['!MCRGather']then map:IIT('!MCRGather','WP','',12,12)end
        guide.MCRGatherDiagnostics={status='waiting',map=mapId}
        return
    end
    nodes=nodes or empty
    local selectedKeys={}
    for key in pairs(guide.ShF or {}) do selectedKeys[#selectedKeys+1]=key end
    table.sort(selectedKeys)
    local flags={}
    for _,key in ipairs({"builtin","mode","observedOnly","skillFilter","showH","showM","showF","showG","showT","showS","showW","showD","allCreatures"}) do flags[#flags+1]=tostring(settings[key]) end
    local signature=mapId..":"..(self.revision or 0)..":"..table.concat(selectedKeys,",")..":"..table.concat(flags,",")..":"..tostring(map.GOp.MapIconGatherAtScale)
    local layer=map.Dat and map.Dat['!MCRGather']
    if guide.MCRGatherSignature==signature and guide.MCRGatherLayer==layer
        and guide.MCRGatherCount==(layer and layer.Num)
        and guide.MCRGatherNodes==nodes and guide.MCRGatherCatalog==MCR.GatherCatalog
        and guide.MCRGatherState==state then return end
    -- Publish only a completed build. A native error leaves the next call retryable.
    guide.MCRGatherSignature=nil
    local diagnostics={status='building',map=mapId,considered=0,emitted=0,category=0,skill=0,invalid=0,duplicate=0,builtin=0}
    guide.MCRGatherDiagnostics=diagnostics
    map:IIT("!MCRGather","WP","",12,12)
    map.MCRGatherAreas={}
    map:SITC("!MCRGather",true)
    map:SITAS("!MCRGather",map.GOp.MapIconGatherAtScale)
    local selected={H={},M={}}
    for key,folder in pairs(guide.ShF or {}) do
        local kind=key:sub(2,2)
        if key:sub(1,1)=="$" and selected[kind] then selected[kind][folder.Id]=true end
    end
    local emitted={}
    local function draw(kind,id,x,y,label,alpha,entry,detailOnly,area)
        diagnostics.considered=diagnostics.considered+1
        entry=entry or (MCR.GatherCatalog[kind] and MCR.GatherCatalog[kind][id])
        if not entry then entry=self:FarmMapEntry(kind,id) end
        if not entry or not self:Valid(mapId,x,y) then diagnostics.invalid=diagnostics.invalid+1;return end
        local nativeSelected=entry.legacy and selected[kind] and selected[kind][entry.legacy]
        if not self:Enabled(kind,settings) and not nativeSelected then diagnostics.category=diagnostics.category+1;return end
        if settings.skillFilter and (entry.skill>0 or skillSpells[kind]) then
            if not self.skills then self:ReadSkills() end
            if (self.skills[kind] or 0)<math.max(1,entry.skill) then diagnostics.skill=diagnostics.skill+1;return end
        end
        local key=kind..":"..id..":"..Nx:CMXY(x,y)
        if emitted[key] then diagnostics.duplicate=diagnostics.duplicate+1;return end
        emitted[key]=true
        local nativeKind=kind=="H" and "NXHerb" or kind=="M" and "NXMine"
        if nativeSelected and nativeKind then
            local existing=MCRLegacyData.NXGather[nativeKind] and MCRLegacyData.NXGather[nativeKind][mapId]
            local list=existing and existing[entry.legacy]
            if list and self:Find(self:Index(list,kind,mapId,entry.legacy),list,x,y) then return end
        end
        local wx,wy=map:GWP(mapId,x,y)
        local icon=map:AIP("!MCRGather",wx,wy,nil,entry.texture)
        if not icon then return end
        diagnostics.emitted=diagnostics.emitted+1
        icon.MCRDetailOnly=detailOnly
        icon.MCRFarmRegion=area
        if icon.tex then icon.tex:SetVertexColor(1,1,1,alpha) end
        map:SIT(icon,(entry.names and entry.names[GetLocale()] or entry.name).."\n"..label)
    end
    for kind,maps in pairs(state.observed) do
        for id,points in pairs(maps[mapId] or {}) do
            for _,point in pairs(points) do draw(kind,id,point.x,point.y,"Observed â€˘ "..self.realm,1) end
        end
    end
    if not settings.observedOnly then
        for kind,category in pairs({H="NXHerb",M="NXMine"}) do
            local maps=MCRLegacyData.NXGather[category] or {}
            for legacyId,points in pairs(maps[mapId] or {}) do
                local id=MCR.GatherLegacyIDs[kind][legacyId]
                if id and type(points)=="table" then
                    for _,record in ipairs(points) do local x,y=self:Decode(record);if x then draw(kind,id,x,y,"Saved location",.8) end end
                end
            end
        end
    end
    if settings.builtin and not settings.observedOnly then
        for kind,maps in pairs(state.imported) do
            for id,points in pairs(maps[mapId] or {}) do
                for coord in pairs(points) do local x,y=self:DecodeGatherMate(coord);if x then draw(kind,id,x,y,"Saved location - possible spawn",.65) end end
            end
        end
        for kind,maps in pairs(nodes) do
            for id,points in pairs(maps[mapId] or {}) do
                for _,packed in ipairs(points) do diagnostics.builtin=diagnostics.builtin+1;local x,y=self:DecodeBuiltIn(packed);if x then draw(kind,id,x,y,"Built-in location - possible spawn",.5) end end
            end
        end
        self:DrawFarmMap(mapId,settings,draw,function(region,tip)
            map.MCRGatherAreas[#map.MCRGatherAreas+1]={region=region,tip=tip,map=mapId}
        end)
    end
    diagnostics.status='ready'
    guide.MCRGatherLayer=map.Dat and map.Dat['!MCRGather']
    guide.MCRGatherCount=guide.MCRGatherLayer and guide.MCRGatherLayer.Num
    guide.MCRGatherNodes,guide.MCRGatherCatalog,guide.MCRGatherState=nodes,MCR.GatherCatalog,state
    guide.MCRGatherSignature=signature
end

--- Explicit operator diagnostics; no source mutation or forced filter/zoom changes.
function G:PrintStatus()
    local map=Nx.Map:GeM(1)
    local guide=map and map.Gui
    local d=guide and guide.MCRGatherDiagnostics or {}
    local settings=MCR:GatherSettings()
    local layer=map and map.Dat and map.Dat['!MCRGather']
    MCR:Print(__m('Gather state: ')..tostring(d.status or 'not-built')..'; map='..tostring(map and map:GCMI())
        ..'; nodes='..tostring(layer and layer.Num or 0)..'; zoom='..tostring(map and map.ScD)
        ..'; threshold='..tostring(map and map.GOp and map.GOp.MapIconGatherAtScale))
    MCR:Print(__m('Gather filters: ')..tostring(settings.mode)..'; builtin='..tostring(settings.builtin)
        ..'; observedOnly='..tostring(settings.observedOnly)..'; skillFilter='..tostring(settings.skillFilter)
        ..'; H='..tostring(settings.showH)..'; M='..tostring(settings.showM))
    MCR:Print(__m('Gather counts: ')..'builtin='..(d.builtin or 0)..'; considered='..(d.considered or 0)
        ..'; emitted='..(d.emitted or 0)..'; category='..(d.category or 0)..'; skill='..(d.skill or 0)
        ..'; invalid='..(d.invalid or 0)..'; duplicate='..(d.duplicate or 0))
end

--- Rebuilds visible resource layers after a change, never on every render frame.
function G:Refresh()
    if not MCR.ready then return end
    self.revision=(self.revision or 0)+1
    for _,map in pairs(Nx.Map.Map1 or {}) do
        local guide=map.Gui
        if guide then
            local path=guide.PaH
            local leaf=path and path[#path]
            local parent=path and path[#path-1]
            if (leaf and leaf.MCRCategories) or (parent and parent.MCRCategories) or (leaf and leaf.Nam=="Gather") then
                guide:Upd()
            else
                guide:UMI1()
            end
        end
    end
    self.dirty=nil
end

local updateIcons=Nx.Map.Gui.UMI1
Nx.Map.Gui.UMI1=function(self,...)
    updateIcons(self,...)
    G:Render(self)
end
Nx.Map.RoG=function(self)
    local points,seen={},{}
    for _,layer in ipairs({"!Ga","!MCRGather"}) do
        for index=1,self:GIC2(layer) do
            local pin=self.Dat and self.Dat[layer] and self.Dat[layer][index]
            if not (pin and (pin.MCRDetailOnly or pin.MCRFarmRegion)) then
                local wx,wy=self:GIP(layer,index)
                local x,y=self:GZP(self.MaI,wx,wy)
                local key=string.format("%.3f:%.3f",x,y)
                if not seen[key] then points[#points+1]={X=x,Y=y};seen[key]=true end
            end
        end
    end
    self:RoM(points)
    local route=self:Rou(points)
    if route then self:RTT(route,false) end
end
local frame=CreateFrame("Frame")
G.displayDriver=frame
if not G.dirty then frame:Hide() end
frame:RegisterEvent("SKILL_LINES_CHANGED")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:SetScript("OnEvent",function() G.skills=nil;G:ScheduleDisplay() end)
frame:SetScript("OnUpdate",function()
    -- Options and native map paths may have already refreshed synchronously.
    if not G.dirty then frame:Hide();return end
    if not MCR.ready or (G.nextRefresh and GetTime()<G.nextRefresh) then return end
    G.nextRefresh=GetTime()+.25;G:Refresh()
    if not G.dirty then frame:Hide() end
end)

-- Geometry is rebuilt with the existing filter signature; only clipping is per frame.
local drawIcons=Nx.Map.UpI
Nx.Map.UpI=function(self,...)
    -- This private texture pool survives native icon resets. An unchanged view
    -- needs no clipping, texture updates or repeated Hide calls.
    local mapId=self:GCMI()
    local state={tostring(MCR.ready),tostring(mapId),tostring(self.MCRGatherAreas)}
    for _,key in ipairs({"ScD","MPXD","MPYD","MaW","MaH","TiH","Si1","Lev"}) do
        state[#state+1]=tostring(self[key])
    end
    for _,target in ipairs(self.Tar or {}) do
        state[#state+1]=tostring(target.MaI)..":"..tostring(target.MCRFarmArea)
    end
    local signature=table.concat(state,"|")
    if self.MCRAreaDrawSignature==signature then return drawIcons(self,...) end
    self.MCRAreaDrawSignature=signature
    self.MCRAreaNext=0
    if MCR.ready and MCR.Areas then
        for _,target in ipairs(self.Tar or {}) do
            if target.MaI==mapId and target.MCRFarmArea then
                MCR.Areas:Draw(self,mapId,target.MCRFarmArea,target.TaN1.."\nPossible farm area",true)
            end
        end
        for _,area in ipairs(self.MCRGatherAreas or {}) do
            if area.map==mapId then MCR.Areas:Draw(self,mapId,area.region,area.tip) end
        end
    end
    for i=self.MCRAreaNext+1,#(self.MCRAreaTextures or {}) do self.MCRAreaTextures[i]:Hide() end
    return drawIcons(self,...)
end
