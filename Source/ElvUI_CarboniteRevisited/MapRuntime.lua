local MCR = MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local Fixes = MCR.Fixes

function Fixes:MapUpdateElapsed(map, elapsed, visible)
    local interval = visible and (map.Scr2 and 1/30 or 1/15) or 1/5
    local pending = (map.MCRMapElapsed or 0) + (elapsed or 0)
    if pending + 0.000001 < interval then
        map.MCRMapElapsed = pending
        return
    end
    map.MCRMapElapsed = 0
    return pending
end

function Fixes:NativeMapOpen()
    return WorldMapFrame and WorldMapFrame:IsShown()
end

function Fixes:RestorePlayerMap(map)
    if self:NativeMapOpen() or map.Scr2 then return end
    local now = GetTime()
    if now < (map.MCRRestoreMapAt or 0) then return end
    map.MCRRestoreMapAt = now + 1
    SetMapToCurrentZone()
    map.MCRPlayerContextFloor=GetCurrentMapDungeonLevel()
    map.MCRPlayerContextZone,map.MCRPlayerContextSubzone=GetRealZoneText(),GetSubZoneText()
    return true
end

function Fixes:PreparePlayerMap(map)
    if map.MaI3 ~= 1 then return end
    if self:NativeMapOpen() then
        map.MCRNativeMapWasOpen = true
        return
    end
    local zone, subzone = GetRealZoneText(), GetSubZoneText()
    if map.MCRNativeMapWasOpen or zone ~= map.MCRMapZone or subzone ~= map.MCRMapSubzone then
        if self:RestorePlayerMap(map) then
            map.MCRMapZone, map.MCRMapSubzone, map.MCRNativeMapWasOpen = zone, subzone, nil
        end
    end
end

-- Uses the same origin, offsets and texture dimensions as the native tile renderer.
function Fixes:InstanceFloor(map, id, floor)
    local entry = map.MWI[id]
    local tiles = map.InI1 and map.InI1[id]
        or (map.IMI == id and not map.IMA and map.IMI1)
    local index = (floor - 1) * 3 + 1
    if not entry or not tiles or not tiles[index + 2] then return end
    return entry[2], entry[3] - tiles[index + 1] * 0.03 * 668/768, 1002/256, 668/256
end

function Fixes:MeasureMapDistance(map, x1, y1, x2, y2)
    if map.MCRPositionReady == false then return end
    local width, height = map.MCRMapWidth, map.MCRMapHeight
    local yards = map.MCRMapYards
    if width and height and yards then
        if map.InI then
            local x, y = map.MCRMapOriginX, map.MCRMapOriginY
            if not x or x1 < x or x2 < x or y1 < y or y2 < y
                or x1 > x + width or x2 > x + width or y1 > y + height or y2 > y + height then return end
        end
        local dx = (x2 - x1) * yards[1] / width
        local dy = (y2 - y1) * yards[2] / height
        return math.sqrt(dx*dx + dy*dy)
    end
    if not map.InI then
        local dx, dy = x2 - x1, y2 - y1
        return math.sqrt(dx*dx + dy*dy) * 4.575
    end
end

function Fixes:MapPercent(map, x, y)
    if map.InI and map.MCRMapOriginX then
        return (x-map.MCRMapOriginX)*100/map.MCRMapWidth, (y-map.MCRMapOriginY)*100/map.MCRMapHeight
    end
    return map:GZP(map.MCRSampleRealMap or map.MaI, x, y)
end

function Fixes:SamplePlayerContext(map, id, realId)
    map.MCRPositionReady = false
    map.MCRPositionIssue = nil
    local nativeLevel = GetCurrentMapDungeonLevel()
    local file = GetMapInfo and GetMapInfo()
    local lostCity = realId == 9000 and (map.RMI == 4003 or map.RMI == 4012)
    if realId == 4003 or realId == 4012 or lostCity then
        local expected = realId == 4003 and 1 or 2
        local subzones = map.MSN and map.MSN[GetRealZoneText()]
        if lostCity or self:NativeMapOpen() or id ~= realId or not file or file:lower() ~= "dalaran"
            or nativeLevel ~= expected or (expected == 1 and subzones and subzones[GetSubZoneText()]) then
            map.MCRPositionIssue, map.MCRMapSampleAt, map.PlS = "floor", nil, 0
            if map.CuO and map.CuO.NXPlyrFollow then self:RestorePlayerMap(map) end
            return
        end
    end
    if self:NativeMapOpen() then map.PlS = 0; map.MCRMapSampleAt = nil; return end
    local nx, ny = GetPlayerMapPosition("player")
    if not self:IsFinite(nx) or not self:IsFinite(ny) or nx < 0 or ny < 0 or nx > 1 or ny > 1 or (nx == 0 and ny == 0) then
        map.PlS = 0
        map.MCRMapSampleAt = nil
        if not map.CuO or map.CuO.NXPlyrFollow then self:RestorePlayerMap(map) end
        return
    end
    local level = math.max(nativeLevel or 0, 1)
    local dimensions = file and MCR.MapDimensions[file:lower()]
    local yards = dimensions and dimensions[level]
    local originX, originY, width, height
    if map.InI then
        originX, originY, width, height = self:InstanceFloor(map, realId, level)
        if width then
            local tiles = map.InI1 and map.InI1[realId] or map.IMI1
            local texture = tiles[level*3]
            local mapFile = texture:match("^([^\\]+)")
            if not file or not mapFile or file:lower() ~= mapFile:lower() then
                map.MCRPositionIssue = 'floor'
                map.PlS, map.MCRMapSampleAt = 0, nil
                if map.CuO and map.CuO.NXPlyrFollow then self:RestorePlayerMap(map) end
                return
            end
        else
            if map.InI1 and map.InI1[realId] then
                map.MCRPositionIssue, map.PlS, map.MCRMapSampleAt = 'floor', 0, nil
                return
            end
            -- Legacy Atlas maps can still render, but their artwork has no native yard calibration.
            originX, originY = map:GWP(realId, 0, 0)
            originY = originY + (level-1)*668/256
            width, height, yards = 1002/256, 668/256, nil
        end
    else
        originX, originY = map:GWP(id, 0, 0)
        local scale = map.MWI[id] and map.MWI[id][1]
        if not scale or scale <= 0 then return end
        width, height = scale*100, scale*100/1.5
    end
    map.MCRMapOriginX, map.MCRMapOriginY = originX, originY
    map.MCRMapWidth, map.MCRMapHeight, map.MCRMapYards = width, height, yards
    map.MCRPositionReady = true
    map.MCRRawX,map.MCRRawY,map.MCRPositionAt=nx,ny,GetTime()
    local x, y = originX + nx*width, originY + ny*height
    local changed = map.MCRSampleMap ~= id or map.MCRSampleRealMap ~= realId or map.MCRSampleFloor ~= level
    local now = GetTime()
    local sampleAt = map.MCRMapSampleAt
    if changed or not sampleAt then
        map.MCRMapSampleAt, map.PSX, map.PSY, map.PlS = now, x, y, 0
    elseif now - sampleAt >= 0.5 then
        local speed = GetUnitSpeed and GetUnitSpeed("player")
        if self:IsFinite(speed) and speed >= 0 then
            map.PlS = speed
        else
            local distance = self:MeasureMapDistance(map, map.PSX, map.PSY, x, y)
            map.PlS = distance and distance/(now-sampleAt) or 0
        end
        map.MCRMapSampleAt, map.PSX, map.PSY = now, x, y
    end
    map.MCRSampleMap, map.MCRSampleRealMap, map.MCRSampleFloor = id, realId, level
    if changed then map.MCRFocusedMap, map.MCRFocusedFloor = nil, nil end
    map.PlX, map.PlY = x, y
    if map.InI or id == realId then return nx*100, ny*100 end
    return map:GZP(realId, x, y)
end

-- Native map selection is shared client state. Read the player in the real
-- zone, then restore the selected map/floor before any group rendering.
function Fixes:FollowInstanceMap(map,id,actual)
    if not map.InI or id~=actual or not map.MCRPositionReady
        or not map.CuO or not map.CuO.NXPlyrFollow or map.Scr2 then return end
    if map.IMI~=actual and map.InI1 and map.InI1[actual] then
        map:SIM(actual)
        map.MaI=actual
    end
    map.MCRViewMap,map.MCRViewFloor=actual,map.MCRSampleFloor
    return true
end

function Fixes:SamplePlayerMap(map,id,realId)
    map.MCRPositionReady=false
    if self:NativeMapOpen() then map.MCRPositionIssue='native map';map.PlS=0;return end
    local continent=GetCurrentMapContinent and GetCurrentMapContinent()
    local zone=GetCurrentMapZone and GetCurrentMapZone()
    local floor=GetCurrentMapDungeonLevel()
    map.MCRViewMap=id
    map.MCRViewFloor=floor
    local worldView=not map.InI and continent and (continent<=0 or zone==0)
    -- An instance ID alone cannot establish its physical floor. Another addon
    -- may have selected a different floor of the very same native map.
    if id==realId and not worldView and not map.InI then return self:SamplePlayerContext(map,id,realId) end
    if id==realId and map.InI and (not continent or not zone or not SetMapZoom) then
        return self:SamplePlayerContext(map,id,realId)
    end
    if not continent or not zone or not SetMapZoom then return end
    local realZone,subzone=GetRealZoneText(),GetSubZoneText()
    -- SetMapToCurrentZone can emit WORLD_MAP_UPDATE. Verify a stable followed
    -- instance twice a second, not on every rendered frame; explicit native
    -- selection, zone or subzone changes invalidate this shortcut immediately.
    local file=GetMapInfo and GetMapInfo()
    if map.InI and id==realId and GetTime()<(map.MCRInstanceCheckAt or 0)
        and map.MCRInstanceZone==realZone and map.MCRInstanceSubzone==subzone
        and map.MCRInstanceFile==file and map.MCRInstanceFloor==floor then
        local x,y=self:SamplePlayerContext(map,id,realId)
        self:FollowInstanceMap(map,id,realId)
        return x,y
    end
    SetMapToCurrentZone()
    map.MCRPlayerContextFloor=GetCurrentMapDungeonLevel()
    map.MCRPlayerContextZone,map.MCRPlayerContextSubzone=GetRealZoneText(),GetSubZoneText()
    local current=map:GCMI()
    local actual=map:GRMI()
    if map.InI then
        current=actual
        map.MCRInstanceCheckAt=GetTime()+0.5
        map.MCRInstanceZone,map.MCRInstanceSubzone=realZone,subzone
        map.MCRInstanceFile=GetMapInfo and GetMapInfo()
        map.MCRInstanceFloor=GetCurrentMapDungeonLevel()
    end
    local ok,x,y=pcall(self.SamplePlayerContext,self,map,current,actual)
    if not ok or GetRealZoneText()~=realZone or GetSubZoneText()~=subzone then
        SetMapZoom(continent,zone)
        if SetDungeonMapLevel and floor~=GetCurrentMapDungeonLevel() then SetDungeonMapLevel(floor) end
        map.MCRPositionReady=false;map.MCRPositionIssue='zone transition';map.PlS=0;return
    end
    if self:FollowInstanceMap(map,id,actual) then
        -- Keep the native party-position API on the floor we are following.
        -- Manual/native-map browsing instead restores its original selection.
    else
        SetMapZoom(continent,zone)
        if SetDungeonMapLevel and floor~=GetCurrentMapDungeonLevel() then SetDungeonMapLevel(floor) end
    end
    return x,y
end

function Fixes:PeerVisible(map,peer)
    if not self:ValidPeerPosition(peer,GetTime()) then return false end
    if peer.MId>=10000 then
        return map.InI==peer.MId and (map.MCRViewFloor or map.MCRSampleFloor)==math.floor(peer.Y/100)+1
    end
    local view=map.MCRViewMap or map.MaI
    if (view==4003 or view==4012) and (peer.MId==4003 or peer.MId==4012) then return view==peer.MId end
    return not map.InI
end

function Fixes:CommunicationPosition(map)
    if not map.MCRPositionReady or not map.MCRPositionAt or GetTime()-map.MCRPositionAt>1 then return end
    local id=map.MCRSampleMap
    if not id or not self:IsFinite(map.MCRRawX) or not self:IsFinite(map.MCRRawY) then return end
    -- Dalaran floors already have distinct Carbonite map IDs. Only atlas
    -- instance maps encode their floor in Y; encoding both would double it.
    local y=id>=10000 and math.min(map.MCRRawY,.999)+(map.MCRSampleFloor or 1)-1 or map.MCRRawY
    return id,map.MCRRawX,y
end

function Fixes:FocusLocalMap(map, id)
    if not map.MCRPositionReady or not map.CuO or not map.CuO.NXPlyrFollow
        or map.Scr2 or self:NativeMapOpen() then return end
    if not map.LOp.NXAutoScaleOn and not map.InI then return end
    local floor = map.MCRSampleFloor
    if map.MCRFocusedMap == id and map.MCRFocusedFloor == floor then return end
    local entry = map.MWI[id]
    if not entry then return end
    if not entry.Cit and not map.InI then
        if map.MCRSampleMap ~= id then return end
        if map.MCRLocalZoom then
            local scale = map.MCROutdoorScale or math.min(map.MaW/map.MCRMapWidth, map.MaH/map.MCRMapHeight)
            if not self:IsFinite(scale) or scale <= 0 then return end
            map.MCRLocalZoom = nil
            map:Mov(map.PlX, map.PlY, scale, 1)
        end
        map.MCROutdoorScale = map.Sca
        return
    end
    if map.InI and not self:InstanceFloor(map, id, floor) then return end
    if not map.InI and map.MCRSampleMap ~= id then return end
    if not map.LOp.NXAutoScaleOn then
        if not map.InI then return end
        map.MCRFocusedMap,map.MCRFocusedFloor=id,floor
        map:Mov(map.PlX,map.PlY,nil,1)
        return
    end
    local scale = math.min(map.MaW/map.MCRMapWidth, map.MaH/map.MCRMapHeight)
    if not self:IsFinite(scale) or scale <= 0 then return end
    map.MCRFocusedMap, map.MCRFocusedFloor, map.MCRFocusPending = id, floor, nil
    map.MCRLocalZoom = true
    map:Mov(map.PlX, map.PlY, scale, 1)
end

-- Native instance artwork need not be stacked in numerical floor order:
-- CoTStratholme has floor 1 below floor 2. Use the renderer's tile offsets for
-- party/raid pins, map centering and saved destinations as well as the player.
local Map=Nx.Map
local originalWorld,originalZone=Map.GWP,Map.GZP
function Map:GWP(id,x,y)
    if self.InI1 and self.InI1[id] then
        local level=math.floor(y/100)+1
        local ox,oy,w,h=Fixes:InstanceFloor(self,id,level)
        if w then return ox+x*w/100,oy+(y-(level-1)*100)*h/100 end
    end
    return originalWorld(self,id,x,y)
end

function Map:GZP(id,x,y)
    local tiles=self.InI1 and self.InI1[id]
    if tiles then
        for level=1,#tiles/3 do
            local ox,oy,w,h=Fixes:InstanceFloor(self,id,level)
            if y>=oy and y<=oy+h then
                return (x-ox)*100/w,(level-1)*100+(y-oy)*100/h
            end
        end
    end
    return originalZone(self,id,x,y)
end

function Fixes:InstanceTileVisible(map, x, y, width, height)
    local scale = map.ScD
    local left = (x-map.MPXD)*scale + map.MaW/2
    local top = (y-map.MPYD)*scale + map.MaH/2
    return math.min(left+width*scale, map.MaW) - math.max(left, 0) >= 0.3
       and math.min(top+height*scale, map.MaH) - math.max(top, 0) >= 0.3
end
