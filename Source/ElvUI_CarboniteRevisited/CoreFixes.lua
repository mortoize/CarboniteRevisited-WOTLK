local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR = MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local Fixes = {}
MCR.Fixes = Fixes

--- Tests a numeric value before it reaches map arithmetic or route comparisons.
function Fixes:IsFinite(value)
    return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local unpackObject = Nx.Que.UnO
--- Rejects incomplete encoded locations instead of feeding them into pin rendering.
Nx.Que.UnO = function(self, object)
    if type(object) ~= "string" or #object == 0 then return end
    local length = object:byte(1) - 35
    if length < 0 or length > 220 or #object < length + 1 then return end
    local text, zone, offset = unpackObject(self, object)
    if not zone then return text end
    local marker = object:byte(offset)
    local bytes = #object - offset
    if not marker or marker<32 or marker == 32 and (bytes < 4 or bytes % 4 ~= 0)
        or marker == 33 and bytes < 4
        or marker > 33 and (#object - offset + 1) % 4 ~= 0 then return text end
    return text, zone, offset
end

local getObjectivePoint = Nx.Que.GOP
--- Prevents NaN coordinates from zero-area or empty legacy location records.
Nx.Que.GOP = function(self, quest, object)
    local name, zone, x, y = getObjectivePoint(self, quest, object)
    if zone and Fixes:IsFinite(x) and Fixes:IsFinite(y) then return name, zone, x, y end
end

local closestObjective = Nx.Que.GCOP
--- Routes to an actual source point rather than the midpoint between unrelated spawns.
Nx.Que.GCOP = function(self, object, mapId, playerX, playerY)
    local _, zone, offset = self:UnO(object)
    if not zone or not Fixes:IsFinite(playerX) or not Fixes:IsFinite(playerY) then return end
    if object:byte(offset) ~= 32 then return closestObjective(self, object, mapId, playerX, playerY) end
    if not Nx.Map.MWI[mapId] then return end
    local best, bestX, bestY
    for index = offset + 1, #object - 3, 4 do
        local x, y = self:ULPO(object, index)
        local wx, wy = Nx.Map:GWP(mapId, x, y)
        local distance = (wx - playerX)^2 + (wy - playerY)^2
        if not best or distance < best then best, bestX, bestY = distance, wx, wy end
    end
    return bestX, bestY
end

--- Builds a closed route without consuming or rescaling the caller's node array.
Nx.Map.Rou = function(self, source)
    if type(source) ~= "table" or #source == 0 then return end
    local mapInfo = Nx.Map.MWI[self.MaI]
    if not mapInfo or not Fixes:IsFinite(mapInfo[1]) or mapInfo[1] <= 0 then return end
    if #source > 2048 then
        MCR:Print(__m("Too many route nodes (") .. #source .. __m("). Narrow the node filters or merge nearby points."))
        return
    end
    local remaining = {}
    for _, point in ipairs(source) do
        if type(point) ~= "table" or not Fixes:IsFinite(point.X) or not Fixes:IsFinite(point.Y) then return end
        remaining[#remaining + 1] = {X=point.X, Y=point.Y/1.5, Nam=point.Nam, Wei=point.Wei or 1}
    end
    if #remaining > 1 and remaining[1].X == remaining[#remaining].X
        and remaining[1].Y == remaining[#remaining].Y then table.remove(remaining) end
    local x, y = self:GZP(self.MaI, self.PlX, self.PlY)
    if not Fixes:IsFinite(x) or not Fixes:IsFinite(y) then return end
    y = y/1.5
    local route = {}
    while #remaining > 0 do
        local nearest, distance
        for index, point in ipairs(remaining) do
            local current = (x-point.X)^2 + (y-point.Y)^2
            if not distance or current < distance then nearest, distance = index, current end
        end
        local point = table.remove(remaining, nearest)
        route[#route + 1] = point
        x, y = point.X, point.Y
    end
    if #route > 1 then
        route[#route + 1] = {X=route[1].X, Y=route[1].Y, Nam=route[1].Nam, Wei=route[1].Wei}
    end
    self:RoL(route)
    -- Preserve the original 2-opt result on small routes. Bound the expensive
    -- reversal phase on large imports instead of running an unbounded cubic pass.
    if #route <= 151 then
        for _=1,5 do if not self:RoO(route) then break end end
    end
    self:RoL(route)
    return route
end

local parsePartyStatus = Nx.Com.PPS
local function wireHex(text)
    return text:match('^ *%x+$') and tonumber(text,16)
end
function Fixes:ValidPeerXY(id,x,y)
    if not Nx.Map.MWI[id] or not self:IsFinite(x) or not self:IsFinite(y) or x<0 or x>100 or y<0 then return false end
    if id<10000 then return y<=100 end
    local tiles=Nx.Map.InI1[id]
    local floors=tiles and #tiles/3 or 1
    return y<floors*100 and floors<=10
end
--- Comm records are transactional: rejected packets never publish an empty position.
Nx.Com.PPS = function(self, name, info, message)
    if type(name) ~= "string" or type(info) ~= "table" or type(message) ~= "string" or #message < 16 then return false end
    local flags = message:byte(2) - 35
    local mapId=wireHex(message:sub(3,6))
    local x,y=wireHex(message:sub(7,9)),wireHex(message:sub(10,13))
    if message:byte(1)~=83 or flags<0 or flags>15 or not x or not y or x>4095
        or not Fixes:ValidPeerXY(mapId,x/4095*100,y/4095*100) then return false end
    local offset = 17
    if bit.band(flags,2) > 0 then
        local length = message:byte(21)
        if not length or length < 35 or #message < 21 + length - 35 then return false end
        offset = 22 + length - 35
    end
    if bit.band(flags,4) > 0 then
        local count = message:byte(offset+6)
        if not count or count < 35 or count > 60 or #message < offset+6+(count-35)*2 then return false end
    end
    local candidate={}
    parsePartyStatus(self, name, candidate, message)
    if not Fixes:IsFinite(candidate.T) or not Fixes:IsFinite(candidate.X) or not Fixes:IsFinite(candidate.Y)
        or not candidate.MId or type(candidate.Tip)~="string" or not Fixes:IsFinite(candidate.F) then return false end
    for key in pairs(info) do info[key]=nil end
    for key,value in pairs(candidate) do info[key]=value end
    return true
end

--- Runtime peer positions are not SavedVariables. Drop incomplete entries before arithmetic.
function Fixes:ValidPeerPosition(info, now)
    return type(info)=="table" and self:IsFinite(info.T) and info.T<=now and now-info.T<=35
        and self:ValidPeerXY(info.MId,info.X,info.Y)
        and self:IsFinite(info.F) and type(info.Tip)=="string"
        and (info.Hea==nil or self:IsFinite(info.Hea))
        and (info.TTy==nil or self:IsFinite(info.TH))
end

--- One traversal instead of decoding every header once for each of 101 levels.
-- Keep the original pairs order inside each level and the original chain order.
function Fixes:BuildQuestOrder(quests, lookup, enemyFaction)
    local groups,result={},{}
    for encoded,quest in pairs(quests) do
        local id=(encoded+3)/2-7
        local _,side,level=Nx.Que:Unp(quest[1])
        if level and level>=0 and level<=100 and level==math.floor(level) and side~=enemyFaction then
            local group=groups[level] or {};groups[level]=group
            if not quest.CNu then group[#group+1]=id
            elseif quest.CNu==1 then
                local current,seen=quest,{}
                while current and not seen[current] do
                    seen[current]=true;group[#group+1]=id
                    local _,_,_,_,nextId=Nx.Que:Unp(current[1])
                    current=lookup[nextId];id=nextId
                end
            end
        end
    end
    for level=0,100 do for _,id in ipairs(groups[level] or {}) do result[#result+1]=id end end
    return result
end

local decodeQuestStatus = Nx.Que.DCR
--- Rejects negative and truncated objective counts before the quest packet decoder.
Nx.Que.DCR = function(self, info, message)
    if type(info) ~= "table" or type(message) ~= "string" or #message < 7 then return end
    local count = message:byte(7) - 35
    if count < 0 or count > 25 or #message < 7+count*2 or not message:sub(1,4):match("^%x%x%x%x$") then return end
    return decodeQuestStatus(self, info, message)
end


-- One-time migration restores the user's requested Carbonite-integrated layout.
-- Subsequent explicit legacy option changes remain authoritative.
function Fixes:ConfigureMinimap(options)
    if options.MCRIntegratedMinimapVersion==1 then return end
    options.MapMMOwn=true;options.MapMMButOwn=true
    options.MapMMShowOldNameplate=false
    options.MapMMSquare=true;options.MapMMDockSquare=true
    options.MCRIntegratedMinimapVersion=1
end

function Fixes:SyncMinimapHolder(map)
    if not map or map.MaI3~=1 then return end
    local holder=_G.MMHolder
    if not holder then return end
    if map.MMO1 then
        if self.holderWasShown==nil then self.holderWasShown=holder:IsShown() end
        if holder:IsShown() then holder:Hide() end
    elseif self.holderWasShown~=nil then
        if self.holderWasShown then holder:Show() end
        self.holderWasShown=nil
    end
end

-- Preserve native world-overlay sizing; bound only the standalone docked square.
Nx.Map.MSS=function(self,scale,iconScale)
    if not self.MMO1 or not Fixes:IsFinite(scale) or not Fixes:IsFinite(iconScale)
        or scale<=0 or iconScale<=0 then return end
    local size=140*scale
    if self.MMZT==0 then
        size=math.min(size,140,self.MaW or 140,self.MaH or 140);self.MMFS=size/140
    end
    self.MMF:SetWidth(size/iconScale);self.MMF:SetHeight(size/iconScale)
    self.MMF:SetScale(iconScale)
end

function Fixes:FocusIntegratedPlayer(map)
    if not map.MCRFocusPending or not map.MMO1 or not map.CuO then return end
    if (map.PRZX or 0)==0 and (map.PRZY or 0)==0 and not map.InI then return end
    if WorldMapFrame and WorldMapFrame.IsShown and WorldMapFrame:IsShown() then return end
    if not self:IsFinite(map.PlX) or not self:IsFinite(map.PlY) then return end
    map.MCRFocusPending=nil
    map.CuO.NXPlyrFollow=true
    map:GoP();map:GCZ();map.CuO.NXPlyrFollow=true;map:Mov(map.PlX,map.PlY,nil,1)
end

-- Shared possible-spawn footprints, in native Carbonite half-percent cells.
-- Occupied cells only: never a hull across empty valleys or separate camps.
local Areas={questCache={},questCount=0}
MCR.Areas=Areas
local areaNeighbors={{-1,0},{1,0},{0,-1},{0,1}}
function Areas:Build(points)
    local cells,unique={},{}
    local function key(x,y) return x*200+y end
    for _,p in ipairs(points) do
        local x,y=p[1],p[2]
        if Fixes:IsFinite(x) and Fixes:IsFinite(y) and x>=0 and x<=100 and y>=0 and y<=100 then
            local k=string.format("%.4f:%.4f",x,y)
            if not unique[k] then
                unique[k]=p
                local cx,cy=math.min(199,math.floor(x*2)),math.min(199,math.floor(y*2))
                for ix=math.max(0,cx-1),cx do for iy=math.max(0,cy-1),cy do
                    local n=key(ix,iy);cells[n]=cells[n] or {x=ix,y=iy}
                end end
                p.cell=key(cx,cy)
            end
        end
    end
    local regions={}
    for _,c in pairs(cells) do
        if not c.region then
            local r={cells={},points={},rects={}};regions[#regions+1]=r
            local queue={c};c.region=r;local head=1
            while head<=#queue do
                local v=queue[head];head=head+1;r.cells[key(v.x,v.y)]=true
                for _,d in ipairs(areaNeighbors) do
                    local x,y=v.x+d[1],v.y+d[2]
                    local nextCell=x>=0 and x<200 and y>=0 and y<200 and cells[key(x,y)]
                    if nextCell and not nextCell.region then nextCell.region=r;queue[#queue+1]=nextCell end
                end
            end
            local rows={};local firstRow,lastRow=199,0
            for _,v in ipairs(queue) do
                rows[v.y]=rows[v.y] or {};rows[v.y][#rows[v.y]+1]=v.x
                firstRow=math.min(firstRow,v.y);lastRow=math.max(lastRow,v.y)
            end
            local active={}
            for y=firstRow,lastRow do
                local row=rows[y] or {};table.sort(row);local nextActive={};local i=1
                while i<=#row do
                    local x,last=row[i],row[i];i=i+1
                    while i<=#row and row[i]==last+1 do last=row[i];i=i+1 end
                    local k=x..":"..last;local rect=active[k]
                    if rect then rect[4]=rect[4]+.5
                    else rect={x*.5,y*.5,(last-x+1)*.5,.5};r.rects[#r.rects+1]=rect end
                    nextActive[k]=rect
                end
                active=nextActive
            end
        end
    end
    for _,p in pairs(unique) do local r=cells[p.cell].region;r.points[#r.points+1]=p end
    table.sort(regions,function(a,b) return a.rects[1][2]*200+a.rects[1][1]<b.rects[1][2]*200+b.rects[1][1] end)
    return regions
end
function Areas:Contains(region,x,y)
    if not region or not Fixes:IsFinite(x) or not Fixes:IsFinite(y) then return false end
    for _,r in ipairs(region.rects) do
        if x>=r[1] and y>=r[2] and x<=r[1]+r[3] and y<=r[2]+r[4] then return true end
    end
    return false
end
function Areas:Quest(object,kind)
    if kind~="monster" and kind~="item" and kind~="object" then return object end
    if self.questCache[object] then return self.questCache[object] end
    local _,_,offset=Nx.Que:UnO(object)
    if not offset or object:byte(offset)~=32 or #object-offset<8 then return object end
    local points={}
    for i=offset+1,#object-3,4 do local x,y=Nx.Que:ULPO(object,i);points[#points+1]={x,y} end
    local regions=self:Build(points)
    if #regions==1 and #regions[1].points<2 then return object end
    local parts={object:sub(1,offset-1)}
    for _,region in ipairs(regions) do for _,r in ipairs(region.rects) do
        parts[#parts+1]=string.char(r[1]*2+35,r[2]*2+35,r[3]*2+35,r[4]*2+35)
    end end
    local result=#parts>1 and table.concat(parts) or object
    if self.questCount>=512 then self.questCache={};self.questCount=0 end
    self.questCount=self.questCount+1;self.questCache[object]=result
    return result
end
function Areas:AtTarget(map,target)
    if not target or not target.MCRFarmArea or map.RMI~=target.MaI
        or map.MCRPositionReady~=true or UnitOnTaxi("player") then return false end
    local x,y=map:GZP(target.MaI,map.PlX,map.PlY)
    return self:Contains(target.MCRFarmArea,x,y)
end
function Areas:Draw(map,mapId,region,tip,selected)
    if not map.MCRAreaLayer then
        local layer=CreateFrame("Frame",nil,map.Frm)
        layer:SetAllPoints(map.Frm);layer:EnableMouse(false)
        map.MCRAreaLayer=layer;map.MCRAreaTextures={}
    end
    map.MCRAreaLayer:SetFrameLevel(map.Lev or 1)
    for _,r in ipairs(region.rects) do
        local x,y=map:GWP(mapId,r[1],r[2])
        local right,bottom=map:GWP(mapId,r[1]+r[3],r[2]+r[4])
        -- A separate texture pool cannot exhaust the native 1500 quest frames.
        local index=(map.MCRAreaNext or 0)+1;map.MCRAreaNext=index
        local f=map.MCRAreaTextures[index]
        if not f then
            f=map.MCRAreaLayer:CreateTexture(nil,"ARTWORK");f.tex=f
            map.MCRAreaTextures[index]=f
        end
        if map:CFTL(f,x,y,right-x,bottom-y) then
            f.tex:SetTexture(selected and .2 or .65,selected and .8 or .55,.15,selected and .3 or .16)
        end
    end
end


-- The native event table marks this runtime-only view dirty. Readers refresh it
-- before using peer membership or selecting a friend whisper recipient.
local peerDirty, peerBusy, peerRetryAt = false, false, nil

local function peerTrace()
    local monitor = _G.MortoizeStabilityMonitor
    if not monitor or not monitor.running or type(monitor.trace) ~= "table" then return end
    local trace = monitor.trace
    local row = trace.carbonitePeerCache
    if row == nil then
        row = {schema=1, revision="2026.12.08.1", events=0, checks=0, attempts=0,
            successful=0, failures=0, busySkips=0, cooldownSkips=0,
            totalMS=0, maxMS=0, invalidClock=0, frames={}}
        trace.carbonitePeerCache = row
    elseif type(row) ~= "table" or row.schema ~= 1 then
        return
    end
    local frame = monitor.samples and monitor.samples.frames
    local bucket
    if type(frame) == "number" and frame >= 0 and frame < 8 and frame == math.floor(frame) then
        bucket = row.frames[frame + 1]
        if not bucket then
            bucket = {frame=frame, events=0, attempts=0, totalMS=0}
            row.frames[frame + 1] = bucket
        end
    end
    return monitor, trace, row, bucket
end

function Nx.Com.MCRRosterDirty()
    peerDirty = true
    local _, _, row, bucket = peerTrace()
    if row then
        row.events = row.events + 1
        if bucket then bucket.events = bucket.events + 1 end
    end
end

function Fixes:EnsureCommRoster()
    local monitor, trace, row, bucket = peerTrace()
    if row then row.checks = row.checks + 1 end
    if peerBusy then
        if row then row.busySkips = row.busySkips + 1 end
        return false
    end
    if not peerDirty then return true end
    if peerRetryAt and GetTime() < peerRetryAt then
        if row then row.cooldownSkips = row.cooldownSkips + 1 end
        return false
    end

    local comm = Nx.Com
    local previousNames, previousFriends = comm.PaN, comm.Fri
    local generation = monitor and monitor.generation
    local started = row and debugprofilestop and debugprofilestop()
    if row then
        row.attempts = row.attempts + 1
        if bucket then bucket.attempts = bucket.attempts + 1 end
    end
    -- Clear before the call: an event raised during a read remains pending.
    peerDirty, peerBusy, peerRetryAt = false, true, nil
    local ok, failure = pcall(comm.OF_, comm)
    peerBusy = false
    if not ok then
        comm.PaN, comm.Fri = previousNames, previousFriends
        peerDirty, peerRetryAt = true, GetTime() + .25
    end

    if row and monitor.running and monitor.trace == trace and monitor.generation == generation
        and trace.carbonitePeerCache == row then
        row[ok and "successful" or "failures"] = row[ok and "successful" or "failures"] + 1
        if started and debugprofilestop then
            local elapsed = debugprofilestop() - started
            if elapsed >= 0 and elapsed < math.huge then
                row.totalMS = row.totalMS + elapsed
                row.maxMS = math.max(row.maxMS, elapsed)
                if bucket then bucket.totalMS = bucket.totalMS + elapsed end
            else
                row.invalidClock = row.invalidClock + 1
            end
        end
    end
    if not ok then
        -- The old event handler reported errors before later consumers ran.
        -- Retain the last complete pair and bound read-driven retries instead.
        local handler = geterrorhandler and geterrorhandler()
        if type(handler) == "function" then pcall(handler, failure) end
        return false
    end
    return not peerDirty
end
