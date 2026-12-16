local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
-- WoW 3.3.5a. Carbonite map IDs and world coordinates throughout.
local MCR = MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local Travel, Map = {}, Nx.Map
MCR.Travel = Travel
local graph, search, vendorSearch
-- Preallocation is optional: results remain ordinary Lua tables on both VMs.
local newArray
do
    if type(jit)=="table" and type(require)=="function" then
        local ok,make=pcall(require,"table.new")
        if ok and type(make)=="function" then newArray=function(n)return make(n,0)end end
    end
    if not newArray then newArray=function()return {}end end
end
local icons = {
    Stairs="Spell_Nature_FarSight",
    Border="Spell_Nature_FarSight", Boat="Spell_Shadow_DemonBreath",
    Zeppelin="INV_Misc_MissileSmall_Red", Tram="INV_Misc_MissileSmall_White",
    Portal="Spell_Arcane_PortalDalaran", Fly="Ability_Mount_Wyvern_01", Mount="Ability_Mount_Gryphon_01"
}
-- Expected seconds including interaction, average wait and crossing. Taxi times
-- use Carbonite measurements where possible. These are planning costs only.
local seconds = {Portal=8, Boat=170, Zeppelin=165, Tram=100}
-- Surface guard POIs 126/127, connected lower stair landings from v20
-- mmaps, projected separately with DungeonMap.dbc rows 27 and 26.
-- Development/IndoorRouting/test_dalaran.py verifies both directions.
Travel.floorPassages = {
    {name="Eastern sewer stairs", upper={60.26759,47.83135}, lower={54.56740,29.43890}, yards=137.9591},
    {name="Western sewer stairs", upper={35.23129,45.30126}, lower={37.61736,45.98617}, yards=112.3623},
}
local function differentFloors(sm, dm)
    local a,b=Map.MWI[sm],Map.MWI[dm]
    return a and b and a.Ove1 and a.Ove1==b.Ove1 and (a.MaL1 or 0)~=(b.MaL1 or 0)
end

local function yards(a,b)
    if a.map==b.map and (a.map==4003 or a.map==4012) then
        local width=a.map==4003 and 830.0150 or 563.2240
        return width/(100*Map.MWI[a.map][1])*math.sqrt((a.x-b.x)^2+(a.y-b.y)^2)
    end
    return 4.575 * math.sqrt((a.x-b.x)^2+(a.y-b.y)^2)
end

local function point(map,x,y)
    local area=map
    if map==1018 then
        local _,zy=Map:GZP(map,x,y)
        if zy>84 then area="Rut'theran Village" end
    end
    local air
    if map>=3001 and map<4000 then air=3
    elseif map>=4001 and map<5000 and map~=4003 and map~=4012 and map~=4010 then air=4 end
    return {map=map,area=area,x=x,y=y,air=air}
end

-- A blank connection in the legacy table denotes an open land boundary.
-- Every other ground crossing must go through its recorded pair of endpoints.
local function movement(g,a,b)
    local dist
    if a.area==b.area or (g.open[a.area] and g.open[a.area][b.area]) then
        dist=yards(a,b)
        if not a.air or a.air~=b.air or not g.fly[a.air] or a.landing or b.landing then
            return dist/g.ground
        end
    end
    if a.air and a.air==b.air and g.fly[a.air] then
        return (dist or yards(a,b))/g.fly[a.air], "Mount"
    end
end

local function learnTaxiMap()
    Nx.Tra.TNS=nil
    local map=Map:GeM(1)
    local mid=map and map.RMI
    if not mid or not Map.MWI[mid] or not MCRCharacterData then return end
    local continent=Map:ITCZ(mid)
    local data=MCRCharacterData.MCRFlights or {}
    local record=data[continent] or {known={},from={}}
    local known, reachable, unavailable, origin={}, {}, {}
    for i=1,NumTaxiNodes() do
        local name=TaxiNodeName(i)
        name=name and strsplit(",",name)
        local kind=TaxiNodeGetType(i)
        if name and (kind=="CURRENT" or kind=="REACHABLE") then
            known[name]=true
            if kind=="CURRENT" then origin=name else reachable[name]=true end
        elseif name and kind=="NONE" then
            unavailable[name]=true
        end
    end
    Nx.Tra.TNS=origin
    if not origin then return end
    MCRCharacterData.MCRFlights=data
    data[continent]=record
    for name in pairs(known) do record.known[name]=true end
    for name in pairs(unavailable) do
        if not known[name] then record.known[name]=nil end
    end
    record.from[origin]=reachable
    -- Preserve the native flight display's saved-name lookup for existing callers.
    local legacy=MCRCharacterData.Taxi or {}
    MCRCharacterData.Taxi=legacy
    for name in pairs(known) do legacy[name]=true end
    graph,search,vendorSearch=nil,nil,nil
    map.UTD1=0
end
Nx.Tra.CaT4=learnTaxiMap

local function buildGraph(rank,cold,level58,crystal,faction)
    local ground=rank>=150 and 14 or rank>=75 and 11.2 or 7
    local flying=rank>=300 and 26.6 or rank>=225 and 17.5 or nil
    local g={nodes={},incoming={},outgoing={},open={}, ground=ground,fly={[3]=flying,[4]=cold and flying or nil},
        rank=rank,cold=cold,level58=level58,crystal=crystal,faction=faction}
    local function node(p)
        p.id=#g.nodes+1
        g.nodes[p.id]=p
        g.incoming[p.id]={}
        g.outgoing[p.id]={}
        return p
    end
    local function edge(a,b,cost,kind,label)
        local edges=g.incoming[b.id]
        local e={a=a,b=b,cost=cost,kind=kind,label=label}
        edges[#edges+1]=e
        local out=g.outgoing[a.id]
        out[#out+1]=e
    end
    local function zonePoint(id,x,y)
        return node(point(id,Map:GWP(id,x,y)))
    end
    local function addCrossing(a,b,t,label)
        if t==1 then
            edge(a,b,math.max(1,yards(a,b)/ground),"Border","Cross into "..Map:ITN(b.map))
        else
            local kind=label:match("^(%S+)")
            if seconds[kind] then edge(a,b,seconds[kind],kind,label) end
        end
    end
    for _,wire in ipairs(Nx.ZoC) do
        local flags,t,ma,x,y,mb,u,v,out,back=Map:CoU(wire)
        local side=bit.band(flags,6)/2
        -- Wintergrasp ownership and Quel'Danas realm progression are not reported
        -- by these static records. Never assume those conditional portals are up.
        if Map.MWI[ma] and Map.MWI[mb] and (side==0 or side==3 or side==faction)
            and not (t==0 and (mb==4010 or mb==2029)) then
            local reverse=bit.band(flags,1)==1
            if t==1 and x==0 and y==0 and u==0 and v==0 then
                g.open[ma]=g.open[ma] or {}; g.open[ma][mb]=true
                if reverse then g.open[mb]=g.open[mb] or {}; g.open[mb][ma]=true end
            else
                local a,b=zonePoint(ma,x,y),zonePoint(mb,u,v)
                if level58 or ma~=2004 or mb~=3002 then addCrossing(a,b,t,out) end
                if reverse then addCrossing(b,a,t,back) end
            end
        end
    end
    local upper,lower=Map.MWI[4003],Map.MWI[4012]
    if upper and lower and upper.L2I==4012 and lower.L1I==4003 then
        for _,stairs in ipairs(Travel.floorPassages) do
            local a=zonePoint(4003,unpack(stairs.upper))
            local b=zonePoint(4012,unpack(stairs.lower))
            edge(a,b,stairs.yards/7,"Stairs",stairs.name.." down to The Underbelly")
            edge(b,a,stairs.yards/7,"Stairs",stairs.name.." up to Dalaran")
        end
    end
    -- Quest 12790, object coordinates from the bundled corrected Questie data.
    if Map.MWI[4003] and Map.MWI[4002] then
        local top=zonePoint(4003,55.93,46.78)
        local bottom=zonePoint(4002,15.75,42.48)
        edge(top,bottom,8,"Portal","Use crystal to Violet Stand")
        if crystal then edge(bottom,top,8,"Portal","Use crystal to Dalaran") end
    end
    local byName,stations={},{}
    local discovery=MCRCharacterData and MCRCharacterData.MCRFlights or {}
    for cont,list in ipairs(Nx.Tra.Tra) do
        local names={}
        stations[cont]=names
        for _,v in ipairs(list) do
            local landing=v.MaI==4003 and v.Nam=="Aludane Whitecloud!Dalaran"
            local record=discovery[cont]
            local known=record and record.known[v.LoN]
            if landing or known then
                local p=node(point(v.MaI,v.WX,v.WY))
                if landing then p.air=4; p.landing=true end
                if known then
                    p.station=v.LoN
                    names[v.LoN]=p
                    byName[v.Nam]=p
                end
            end
        end
    end
    local flights={}
    local function flight(a,b,time)
        local id=a.id..":"..b.id
        if flights[id] then return end
        flights[id]=true
        edge(a,b,12+time,"Fly","Fly: "..a.station.." to "..b.station)
    end
    local npc={}
    local function stationNPC(a,b)
        local id=(a-35)*221+b-35
        if npc[id]==nil then
            local s=Nx.NPCD[id]
            npc[id]=s and byName[(Nx.Que:UnO(s:sub(2)))] or false
        end
        return npc[id]
    end
    for i=1,#Nx.FlC,6 do
        local a,b,c,d,e,f=Nx.FlC:byte(i,i+5)
        local src,dst=stationNPC(a,b),stationNPC(c,d)
        if src and dst then
            local continent=Map:ITCZ(src.map)
            local offered=discovery[continent].from[src.station]
            local time=((e-35)*221+f-35)/10
            if time>0 and (not offered or offered[dst.station]) then flight(src,dst,time) end
        end
    end
    local learned=MCRLegacyData and MCRLegacyData.NXTravel and MCRLegacyData.NXTravel.TaxiTime or {}
    for cont,names in ipairs(stations) do
        local record=discovery[cont]
        for name,offered in pairs(record and record.from or {}) do
            local src=names[name]
            for dest in pairs(offered) do
                local dst=names[dest]
                if src and dst and src~=dst then
                    local time=learned[name.."#"..dest]
                    flight(src,dst,MCR.Fixes:IsFinite(time) and time>0 and time or yards(src,dst)/25+20)
                end
            end
        end
    end
    -- movement can connect only a shared area, a directed open boundary, or
    -- an enabled shared flying domain. Join those complete groups first; keep
    -- the original node order so edge order and shortest-path ties stay exact.
    local byArea,byAir={},{}
    for i,a in ipairs(g.nodes) do
        local area=byArea[a.area] or {};byArea[a.area]=area;area[#area+1]=i
        if a.air then
            local air=byAir[a.air] or {};byAir[a.air]=air;air[#air+1]=i
        end
    end
    local marked,candidates={},{}
    local function append(group,id,count)
        if group then for _,j in ipairs(group) do
            if j~=id and marked[j]~=id then
                count=count+1;candidates[count]=j;marked[j]=id
            end
        end end
        return count
    end
    for i,a in ipairs(g.nodes) do
        local count=append(byArea[a.area],i,0)
        if g.open[a.area] then for area,connected in pairs(g.open[a.area]) do
            if connected then count=append(byArea[area],i,count) end
        end end
        if a.air and g.fly[a.air] then count=append(byAir[a.air],i,count) end
        for j=count+1,#candidates do candidates[j]=nil end
        table.sort(candidates)
        for _,j in ipairs(candidates) do
            local b=g.nodes[j]
            local time,kind=movement(g,a,b)
            if time then edge(a,b,time,kind) end
        end
    end
    return g
end

local function currentGraph()
    local rank=MCR.PlayerContext and MCR.PlayerContext:RidingRank() or 0
    local cold=IsSpellKnown(54197) and true or false
    local level58=UnitLevel("player")>=58
    local crystal=MCR.Database and MCR.Database.completed[12790] or false
    local faction=UnitFactionGroup("player")=="Horde" and 2 or 1
    if not graph or graph.rank~=rank or graph.cold~=cold or graph.level58~=level58
        or graph.crystal~=crystal or graph.faction~=faction then
        graph=buildGraph(rank,cold,level58,crystal,faction)
        search,vendorSearch=nil,nil
    end
    return graph
end

-- Reverse Dijkstra; movement refreshes reuse the tree for the active destination.
-- Indexed decrease-key heap: exact cost/node-ID order preserves native ties,
-- with no per-relaxation queue entry allocation or retained scratch buffers.
local function shortestTree(g,goal,forward)
    local n=#g.nodes
    local costs,steps,settled=newArray(n),newArray(n),newArray(n)
    local heap,positions=newArray(n),newArray(n)
    local size=0
    local function before(a,b)
        return costs[a]<costs[b] or costs[a]==costs[b] and a<b
    end
    local function raise(id)
        local position=positions[id]
        if not position then size=size+1;position=size end
        while position>1 do
            local parent=math.floor(position/2);local other=heap[parent]
            if not before(id,other) then break end
            heap[position]=other;positions[other]=position;position=parent
        end
        heap[position]=id;positions[id]=position
    end
    for i,a in ipairs(g.nodes) do
        local start,finish=a,goal
        if forward then start,finish=goal,a end
        local cost,kind=movement(g,start,finish)
        if cost then
            costs[i]=cost
            steps[i]={a=start,b=finish,kind=kind}
            if cost<math.huge then raise(i) end
        end
    end
    while size>0 do
        local id=heap[1];local best=costs[id]
        local last=heap[size];heap[size]=nil;size=size-1;positions[id]=nil
        if size>0 then
            local position=1
            while position*2<=size do
                local child=position*2
                if child<size and before(heap[child+1],heap[child]) then child=child+1 end
                if not before(heap[child],last) then break end
                local other=heap[child];heap[position]=other;positions[other]=position;position=child
            end
            heap[position]=last;positions[last]=position
        end
        settled[id]=true
        for _,e in ipairs(forward and g.outgoing[id] or g.incoming[id]) do
            local i=forward and e.b.id or e.a.id
            if not settled[i] and best+e.cost<(costs[i] or math.huge)-0.000001 then
                costs[i]=best+e.cost; steps[i]=e
                raise(i)
            end
        end
    end
    return {goal=goal,costs=costs,steps=steps}
end

local function valid(map,x,y)
    return type(map)=="number" and map>0 and Map.MWI[map] and MCR.Fixes:IsFinite(x) and MCR.Fixes:IsFinite(y)
end

function Travel:Plan(sm,sx,sy,dm,dx,dy)
    if not valid(sm,sx,sy) or not valid(dm,dx,dy) or not Nx.Tra.Tra then return end
    local src,goal=point(sm,sx,sy),point(dm,dx,dy)
    if sm==dm and src.area==goal.area and (sm>=9000 or yards(src,goal)<100) then return {},goal end
    if sm>=10000 then return end
    if Map.MWI[dm].EMI then
        -- Instance floor coordinates cannot be used as outdoor approach points.
        local entry=Map.MWI[dm]
        if not valid(entry.EMI,entry[2],entry[3]) then return end
        dm,dx,dy=entry.EMI,entry[2],entry[3]
        goal=point(dm,dx,dy); goal.entrance=true
    end
    local g=currentGraph()
    if not search or search.goal.map~=dm or search.goal.x~=dx or search.goal.y~=dy then
        search=shortestTree(g,goal)
    end
    local best,directKind=movement(g,src,goal)
    local via,firstKind
    for i,p in ipairs(g.nodes) do
        if search.costs[i] then
            local approach,kind=movement(g,src,p)
            if approach and approach+search.costs[i]<(best or math.huge)-0.001 then
                best,via,firstKind=approach+search.costs[i],p,kind
            end
        end
    end
    if not best then return nil,differentFloors(sm,dm) and "passage" or "unreachable" end
    local actions={}
    local function add(a,b,kind,label)
        if label then
            actions[#actions+1]={a=a,b=b,kind=kind,label=label}
        elseif kind=="Mount" and a.map~=b.map then
            local name=b.landing and "Krasus' Landing" or Map:ITN(b.map)
            actions[#actions+1]={a=a,b=b,kind=kind,label="Flying mount to "..name}
        end
    end
    if via then
        add(src,via,firstKind)
        while via.id do
            local e=search.steps[via.id]
            add(e.a,e.b,e.kind,e.label)
            via=e.b
        end
    else
        add(src,goal,directKind)
    end
    return actions,goal
end

-- Public, read-only cost query for procurement adapters. Reuse one forward
-- search for many destinations; nil means no known connection, not zero cost.
function Travel:Estimate(sm,sx,sy,dm,dx,dy)
    if not valid(sm,sx,sy) or not valid(dm,dx,dy) or not Nx.Tra.Tra then return end
    if sm==dm and Map.MWI[sm].Con==9 then return yards(point(sm,sx,sy),point(dm,dx,dy))/7 end
    if sm>=9000 or dm>=9000 or Map.MWI[dm].EMI then return end
    local g=currentGraph()
    local src,goal=point(sm,sx,sy),point(dm,dx,dy)
    if not vendorSearch or vendorSearch.goal.map~=sm or vendorSearch.goal.x~=sx or vendorSearch.goal.y~=sy then
        vendorSearch=shortestTree(g,src,true)
    end
    local best=movement(g,src,goal) or math.huge
    for i,a in ipairs(g.nodes) do
        if vendorSearch.costs[i] then
            local last=movement(g,a,goal)
            if last then best=math.min(best,vendorSearch.costs[i]+last) end
        end
    end
    if best<math.huge then return best end
    return nil,differentFloors(sm,dm) and "passage" or "unreachable"
end

-- The Guide stores discovered vendors as map percentages. Compare procurement
-- alternatives from one source tree, even if their map frames live far apart.
local originalClosest=Map.Gui.FiC2
function Map.Gui:FiC2(filter)
    local fol=self.ShF and self.ShF[filter]
    local mode=type(filter)=="string" and filter:byte(1)
    if not fol or (mode~=40 and mode~=41 and mode~=42) or not Nx.Tra.GOp or not Nx.Tra.GOp.MapRouteUse then
        return originalClosest(self,filter)
    end
    if mode==42 then
        local wire=Nx.ZoC[fol.CoI1]
        if not wire then return end
        local flags,_,ma,x,y,mb,u,v=Map:CoU(wire)
        if fol.Co2 then
            if bit.band(flags,1)==0 then return end
            ma,x,y=mb,u,v
        end
        if Map.MWI[ma] then return 0,ma,Map:GWP(ma,x,y) end
        return
    end
    local m=self.Map
    if not m or not valid(m.RMI,m.PlX,m.PlY) or not Nx.Tra.Tra then return end
    local function vendor(position)
        if type(position)~="string" then return end
        local id,x,y=strsplit("^",position)
        id,x,y=tonumber(id),tonumber(x),tonumber(y)
        if not valid(id,x,y) or x<0 or y<0 or x>100 or y>100 then return end
        return point(id,Map:GWP(id,x,y))
    end
    if mode==40 then
        local p=vendor(fol.VeP1)
        if p then return 0,p.map,p.x,p.y end
        return
    end
    local best,chosen=math.huge,nil
    local records=MCRLegacyData.NXVendorV or {}
    for name in (fol.ItS1 or ""):gmatch("[^^]+") do
        local p=vendor(records[name] and records[name].POS)
        if p then
            local cost=Travel:Estimate(m.RMI,m.PlX,m.PlY,p.map,p.x,p.y) or math.huge
            if cost<best then chosen,best=p,cost end
        end
    end
    if chosen then return 0,chosen.map,chosen.x,chosen.y end
end

local function waypoint(p,target,label,kind)
    return {MaI=p.map,TaT=target.TaT,TX1=p.x,TX2=p.x,TMX=p.x,TY1=p.y,TY2=p.y,TMY=p.y,
        TaN1=label,TaT1="Interface\\Icons\\"..icons[kind]}
end

-- Travel pins live in the rendered track. The original queued destinations,
-- quest identities, pickup radii and gather recycling remain owned by Carbonite.
local issueText={
    floor="Current floor is uncertain. Close the world map and wait for a player position.",
    passage="No verified passage between these floors.",
    routing_disabled="Enable travel routing to follow the passage between floors.",
}

local function routeIssue(map,target,reason)
    if map.MCRUnavailableTarget~=target or map.MCRLastIssue~=reason then
        MCR:Print(issueText[reason] or (__m("No known route to ")..(target.TaN1 or __m("target"))..__m(" from this map.")))
    end
    map.MCRUnavailableTarget,map.MCRLastIssue=target,reason
    map.MCRRouteIssue=reason
end

function Map:CaT1()
    self.Tra1={}
    self.MCRTrip=nil
    local target=self.Tar and self.Tar[1]
    self.MCRRouteTarget,self.MCRRouteIssue=target,nil
    if not target then self.MCRIndoor=nil;return end
    if self.MCRPositionIssue then
        self.MCRIndoor=nil
        routeIssue(self,target,self.MCRPositionIssue)
        return
    end
    if MCR.Areas and MCR.Areas:AtTarget(self,target) then
        self.MCRIndoor=nil;self.MCRTrip={};return
    end
    if not Nx.Tra.GOp or not Nx.Tra.GOp.MapRouteUse then
        self.MCRIndoor=nil
        local here=Map.MWI[self.RMI]
        for i,t in ipairs(self.Tar) do
            local there=Map.MWI[t.MaI]
            if self.RMI~=t.MaI and here and there and (here.L1I or there.L1I or differentFloors(self.RMI,t.MaI)) then
                if i==1 then routeIssue(self,target,__m("routing_disabled")) end
                break
            end
            self.Tra1[i]=t
        end
        return
    end
    if self.MCRPositionReady==false or UnitOnTaxi("player") then return end
    if MCR.Indoor then
        local pin,handled=MCR.Indoor:Next(self,target)
        if handled then
            self.MCRTrip={}
            self.MCRRouteIssue=self.MCRIndoor.uncertain and "floor" or self.MCRIndoor.unavailable and "passage" or nil
            if pin then self.Tra1[1]=pin end
            return
        end
    end
    local actions,goal=Travel:Plan(self.RMI,self.PlX,self.PlY,target.MaI,target.TMX,target.TMY)
    if not actions then
        routeIssue(self,target,goal or __m("unreachable"))
        return
    end
    self.MCRUnavailableTarget=nil
    self.MCRTrip=actions
    local first=actions[1]
    if first then
        local p=first.a
        if first.kind=="Mount" then
            p=(first.a.landing and yards(point(self.RMI,self.PlX,self.PlY),first.a)>40) and first.a or first.b
        elseif first.kind=="Border" and yards(point(self.RMI,self.PlX,self.PlY),p)<35 then p=first.b end
        local label=first.kind=="Mount" and p==first.a and "Take off at Krasus' Landing" or first.label
        self.Tra1[1]=waypoint(p,target,label,first.kind)
    elseif goal.entrance then
        self.Tra1[1]=waypoint(goal,target,"Entrance: "..Map:ITN(target.MaI),"Border")
    else
        self.Tra1[1]=target
        -- Preserve the local preview for gathering circuits and chained waypoints.
        -- Each becomes the active destination and gets a full plan when reached.
        local area=goal.area
        for i=2,#self.Tar do
            local t=self.Tar[i]
            if t.MaI~=goal.map or not valid(t.MaI,t.TMX,t.TMY) or point(t.MaI,t.TMX,t.TMY).area~=area then break end
            self.Tra1[i]=t
        end
    end
end

-- Reload immediately at a transfer instead of guiding back to the previous
-- dock for another 45 map ticks. Restore the native flight HUD while airborne.
local drawTrack=Map.UpT1
function Map:UpT1()
    local taxi=UnitOnTaxi("player")
    local enabled=Nx.Tra.GOp and Nx.Tra.GOp.MapRouteUse
    if enabled and self.MCRIndoor and self.MCRIndoor.active then self.UTD1=0 end
    local target=self.Tar and self.Tar[1]
    if target and target.MCRFarmArea and MCR.Areas then
        local inside=MCR.Areas:AtTarget(self,target)
        if inside~=target.MCRFarmArrived then
            target.MCRFarmArrived=inside;self.UTD1=0
            if inside then MCR:Print(__m("Arrived at farm area: ")..(target.TaN1 or "")) end
        end
    end
    if self.MCRTravelMap~=self.RMI or self.MCRTravelTaxi~=taxi or self.MCRTravelIssue~=self.MCRPositionIssue
        or self.MCRTravelReady~=self.MCRPositionReady or self.MCRTravelEnabled~=enabled then
        self.UTD1=0
        self.MCRTravelMap,self.MCRTravelTaxi=self.RMI,taxi
        self.MCRTravelIssue=self.MCRPositionIssue
        self.MCRTravelReady,self.MCRTravelEnabled=self.MCRPositionReady,enabled
    end
    return drawTrack(self)
end

local checkArrival=Map.UpT
function Map:UpT()
    local t=self.Tar[1]
    if not t or self.MCRPositionReady==false or UnitOnTaxi("player") then return end
    if self.RMI~=t.MaI or t.MCRFarmArea then return end
    if MCR.Indoor and MCR.Indoor:BlocksArrival(self,t) then return end
    return checkArrival(self)
end

function Travel:PrintRoute()
    local map=Map:GeM(1)
    local target=map and map.Tar and map.Tar[1]
    if not target then MCR:Print(__m("Set a Carbonite destination first.")); return end
    if not Nx.Tra.GOp or not Nx.Tra.GOp.MapRouteUse then MCR:Print(__m("Travel routing is disabled in Map options.")); return end
    if UnitOnTaxi("player") then MCR:Print(__m("Flight in progress. The route updates after landing.")); return end
    if map.MCRPositionIssue then MCR:Print(issueText[map.MCRPositionIssue]); return end
    if not map.MCRPositionReady then MCR:Print(__m("Waiting for player position.")); return end
    map:CaT1()
    if map.MCRIndoor and map.MCRIndoor.active then
        MCR:Print(map.MCRIndoor.uncertain and 'Indoor floor is not identified.'
            or map.MCRIndoor.unavailable and 'No connected walkable passage from this position.'
            or (__m('Follow building passages to ')..map.MCRIndoor.record.name))
    end
    local trip=map.MCRTrip
    if not trip and map.MCRRouteIssue and issueText[map.MCRRouteIssue] then MCR:Print(issueText[map.MCRRouteIssue]);return end
    if not trip then MCR:Print(__m("No known connection from this map.")); return end
    for i,e in ipairs(trip) do
        local x,y=Map:GZP(e.a.map,e.a.x,e.a.y)
        MCR:Print(format(__m("%d. %s (%s %.1f, %.1f)"),i,e.label,Map:ITN(e.a.map),x,y))
    end
    MCR:Print(__m("Destination: ")..(target.TaN1 or Map:ITN(target.MaI)))
end
