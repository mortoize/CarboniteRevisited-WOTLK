local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
-- Local walkable corridors from pinned AzerothCore v20 navigation geometry.
-- Only the active destination is decoded. No game movement or input is automated.
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local I={dataState="not-ready"}
MCR.Indoor=I
local decodedRecord,decoded
local function dist(x,y,a,b) return ((x-a)^2+(y-b)^2)^0.5 end
local function triple(s)
    local a,b,c=s:match('([^,]+),([^,]+),([^,]+)')
    return {tonumber(a),tonumber(b),tonumber(c)}
end
function I:Decode(record)
    if decodedRecord==record then return decoded end
    local polys={}
    for wire in record.data:gmatch('[^|]+') do
        local vertices,step=wire:match('^(.-)~(.*)$')
        local p={v={}}
        for v in vertices:gmatch('[^;]+') do p.v[#p.v+1]=triple(v) end
        local n,x,y,z=step:match('([^,]+),([^,]+),([^,]+),([^,]+)')
        p.next=tonumber(n);p.gate={tonumber(x),tonumber(y),tonumber(z)}
        local minX,maxX,minY,maxY=math.huge,-math.huge,math.huge,-math.huge
        for _,v in ipairs(p.v) do minX=math.min(minX,v[1]);maxX=math.max(maxX,v[1]);minY=math.min(minY,v[2]);maxY=math.max(maxY,v[2]) end
        -- Includes Contains' edge and barycentric tolerances. It only rejects
        -- points provably outside the polygon; floor selection stays exact.
        local pad=0.005+0.002*((maxX-minX)+(maxY-minY))
        p.bounds={minX-pad,maxX+pad,minY-pad,maxY+pad}
        polys[#polys+1]=p
    end
    decodedRecord,decoded=record,polys
    return polys
end

function I:World(map,record,x,y,mid)
    local zx,zy=map:GZP(mid or map.RMI,x,y)
    return record.worldX-(zy/100-record.y)*record.height,record.worldY-(zx/100-record.x)*record.width
end
function I:MapPoint(map,record,x,y,mid)
    return map:GWP(mid or map.RMI,(record.x-(y-record.worldY)/record.width)*100,
        (record.y-(x-record.worldX)/record.height)*100)
end

-- Convex polygon inclusion plus its actual plane height. Projected overlaps
-- are not enough to identify an indoor floor in the 3.3.5 client.
function I:Contains(p,x,y)
    local sign
    for i,a in ipairs(p.v) do
        local b=p.v[i%#p.v+1]
        local ex,ey=b[1]-a[1],b[2]-a[2]
        local length2=ex*ex+ey*ey
        if length2>0 then
            local t=math.max(0,math.min(1,((x-a[1])*ex+(y-a[2])*ey)/length2))
            if dist(x,y,a[1]+t*ex,a[2]+t*ey)<0.005 then return a[3]+t*(b[3]-a[3]) end
        end
        local cross=(b[1]-a[1])*(y-a[2])-(b[2]-a[2])*(x-a[1])
        if math.abs(cross)>0.02 then
            local positive=cross>0
            if sign~=nil and sign~=positive then return end
            sign=positive
        end
    end
    local a=p.v[1]
    for j=2,#p.v-1 do
        local b,c=p.v[j],p.v[j+1]
        local ux,uy=b[1]-a[1],b[2]-a[2]
        local vx,vy=c[1]-a[1],c[2]-a[2]
        local determinant=ux*vy-uy*vx
        if math.abs(determinant)>0.00001 then
            local u=((x-a[1])*vy-(y-a[2])*vx)/determinant
            local v=(ux*(y-a[2])-uy*(x-a[1]))/determinant
            if u>=-0.001 and v>=-0.001 and u+v<=1.001 then
                return a[3]+u*(b[3]-a[3])+v*(c[3]-a[3])
            end
        end
    end
end

-- Pure data only: safe in combat, and never loads for an unrelated target.
function I:EnsureData()
    if MCR.IndoorRecords then self.dataState="ready";return true end
    if self.dataState=="loading" or self.dataState=="error" then return false end
    self.dataState="loading"
    local ok,reason
    if LoadAddOn then
        local success,value,err=pcall(LoadAddOn,"MCR_IndoorData")
        ok=success and value;reason=success and err or value
    end
    if ok and MCR.IndoorRecords then self.dataState="ready";self.dataError=nil;return true end
    self.dataState="error";self.dataError=tostring(reason or "MISSING")
    if MCR.Print then MCR:Print("MCR_IndoorData: "..self.dataError) end
    return false
end

function I:FindRecord(map,target)
    local entry=map.MWI[target.MaI]
    if not entry or not entry.Ove1 then return end
    local zx,zy=map:GZP(target.MaI,target.TMX,target.TMY)
    local best,bestDistance,ambiguous
    for index,r in ipairs(MCR.IndoorIndex or MCR.IndoorRecords or {}) do
        if entry.Ove1:lower()==r.zone:lower() and (entry.MaL1 or 0)==r.floor then
            local d=dist(zx/100*r.width,zy/100*r.height,r.x*r.width,r.y*r.height)
            local named=type(target.TaN1)=='string' and target.TaN1:find(r.name,1,true)
            if d<4 or (named and d<30) then
                local score=named and d-100 or d
                if not bestDistance or score<bestDistance-0.1 then best,bestDistance,ambiguous=index,score,false
                elseif math.abs(score-bestDistance)<0.1 then ambiguous=true end
            end
        end
    end
    if not ambiguous and best then
        if self:EnsureData() then return MCR.IndoorRecords[best] end
        return nil,'data'
    end
end

function I:Locate(polys,x,y,previous)
    local found,bestZ,ambiguous
    for id,p in ipairs(polys) do
        local b=p.bounds
        local z
        if not b or (x>=b[1] and x<=b[2] and y>=b[3] and y<=b[4]) then z=self:Contains(p,x,y) end
        if z then
            local score=previous and math.abs(z-previous) or z
            local bestScore=bestZ and (previous and math.abs(bestZ-previous) or bestZ)
            if not bestScore or score<bestScore then
                if bestZ and math.abs(z-bestZ)>3 then ambiguous=true end
                found,bestZ=id,z
            elseif math.abs(z-bestZ)>3 then ambiguous=true end
        end
    end
    if ambiguous and not previous then return nil,'floor' end
    return found,bestZ
end

-- Read-only check for a nearby NPC on a mapped building corridor. Carry
-- height evidence only from the same corridor and continuous player motion.
function I:ApproachIssue(map,target)
    if map.RMI~=target.MaI then return end
    local r,reason=self:FindRecord(map,target)
    if not r then return reason=='data' and 'passage' or nil end
    local x,y=self:World(map,r,map.PlX,map.PlY,target.MaI)
    if dist(x,y,r.worldX,r.worldY)>170 then return end
    local state=map.MCRIndoor
    local continuous=state and state.record==r and state.active and state.x and dist(x,y,state.x,state.y)<=30
    local polys=self:Decode(r)
    local id,z=self:Locate(polys,x,y,continuous and state.z)
    if z=='floor' then return 'floor' end
    if (id and polys[id].next<0) or (not id and continuous and state.poly) then return 'passage' end
end

function I:Next(map,target)
    -- The two Dalaran overlays project different floors onto the same canvas.
    -- Run the destination's indoor corridor only after reaching its floor.
    if map.RMI~=target.MaI and (map.RMI==4003 or map.RMI==4012 or target.MaI==4003 or target.MaI==4012) then
        map.MCRIndoor=nil
        return
    end
    if not map.MWI[map.RMI] or not map.MWI[target.MaI]
        or map:ITCZ(map.RMI)~=map:ITCZ(target.MaI) or map.MCRPositionReady~=true then map.MCRIndoor=nil;return end
    local state=map.MCRIndoor
    if state and state.dataUnavailable then
        if state.target==target and not MCR.IndoorRecords then return nil,true end
        state=nil;map.MCRIndoor=nil
    end
    if not state or state.target~=target then
        local record,reason=self:FindRecord(map,target)
        if not record then
            if reason=='data' then
                map.MCRIndoor={target=target,active=true,unavailable=true,arrived=false,dataUnavailable=true}
                return nil,true
            end
            map.MCRIndoor=nil;return
        end
        state={target=target,record=record}
        map.MCRIndoor=state
    end
    local r=state.record
    -- Use the destination's coordinate calibration even at a zone/overlay edge.
    local x,y=self:World(map,r,map.PlX,map.PlY,target.MaI)
    if dist(x,y,r.worldX,r.worldY)>170 then state.active=false;return end
    local polys=self:Decode(r)
    if state.x and dist(x,y,state.x,state.y)>30 then state.poly=nil;state.z=nil;state.arrived=nil end
    local id,z
    if state.poly then
        local p=polys[state.poly]
        if p.next>0 then
            local nextZ=self:Contains(polys[p.next],x,y)
            if dist(x,y,p.gate[1],p.gate[2])<0.8
                or (nextZ and dist(x,y,p.gate[1],p.gate[2])<5 and math.abs(nextZ-p.gate[3])<3) then
                state.poly=p.next;state.z=p.gate[3]
            end
        end
        id,z=state.poly,self:Contains(polys[state.poly],x,y)
        if not z then id,z=self:Locate(polys,x,y,state.z) end
    else
        id,z=self:Locate(polys,x,y)
    end
    state.x,state.y=x,y
    if not id then
        state.active=false
        if z=='floor' then
            state.active=true;state.uncertain=true;state.arrived=false
            if not state.warned then
                MCR:Print(__m('Several walkable floors overlap here. Start the route on the street outside the building.'))
                state.warned=true
            end
            return nil,true
        end
        -- Outside the covered corridor, allow ordinary travel until it enters
        -- this region. Once inside, do not replace a missing floor with a wall ray.
        if state.poly then
            state.active=true;state.unavailable=true;state.arrived=false
            if not state.warned then
                MCR:Print(__m('No connected walkable passage from this position to ')..r.name..'.')
                state.warned=true
            end
            return nil,true
        end
        return
    end
    state.poly,state.z,state.active,state.uncertain,state.unavailable=id,z,true,false,false
    local p=polys[id]
    if p.next<0 then
        state.arrived=false
        state.unavailable=true
        if not state.warned then
            MCR:Print(__m('No connected walkable passage from this position to ')..r.name..'.')
            state.warned=true
        end
        return nil,true
    end
    state.arrived=p.next==0 and dist(x,y,r.worldX,r.worldY)<4
    local gx,gy=p.gate[1],p.gate[2]
    if p.next==0 then gx,gy=r.worldX,r.worldY end
    local wx,wy=self:MapPoint(map,r,gx,gy,target.MaI)
    local inside=IsIndoors and IsIndoors()
    local label=(p.next==0 and 'Destination: ' or inside and 'Inside: ' or 'Building approach: ')..r.name
    return {MaI=map.RMI,TaT=target.TaT,TMX=wx,TMY=wy,TX1=wx,TX2=wx,TY1=wy,TY2=wy,
        TaN1=label,TaT1='Interface\\Icons\\Spell_Nature_FarSight'},true
end

function I:BlocksArrival(map,target)
    local state=map.MCRIndoor
    return state and state.target==target and state.active and not state.arrived
end
