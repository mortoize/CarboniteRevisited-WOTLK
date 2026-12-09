local auctions,other={},{}
local grizzly
for id,zone in pairs(player.MWI) do if zone.Nam=='Grizzly Hills' then grizzly=id end end
pos(grizzly,11.90,28.99)
local personal=player:STXY(grizzly,33,44,'Personal waypoint',true)
player.Tar={personal}
local a=nav:Farm(41809,{owner=auctions,preview=true,fishingMode='nearest'})
check(a.state=='preview' and a.targetType=='shore' and a.x==.119 and a.y==.2899 and a.cost<.000001
    and a.selectionBasis=='travel-time' and a.floor==0 and a.mapID==grizzly,'joint ranking selects local Grizzly Hills shore')
check(#player.Tar==1 and player.Tar[1]==personal and not nav:GetActive(auctions),'preview leaves personal waypoint alone')
a=nav:Farm(41809,{owner=auctions,fishingMode='nearest',name='Gleccserlazac',waterLabel='Partközeli nyílt víz'})
check(a.state=='active' and a.label=='Gleccserlazac • Grizzly Hills (Partközeli nyílt víz)'
    and player.Tar[1].TaN1==a.label,'Hungarian label on native target')
local shore=player.Tar[1]
local s=nav:Farm(41809,{owner=other,fishingMode='schools'})
local wx,wy=player:GWP(grizzly,9.28,38.16)
local oldCost=MCR.Travel:Estimate(grizzly,player.PlX,player.PlY,grizzly,wx,wy)
check(s.targetType=='school' and s.x==.1392 and s.y==.3837 and s.cost<oldCost and s.cost>a.cost and s.id==192050,
    'schools only selects reachable Glacial Salmon School')
check(s.label=='Glacial Salmon • Glacial Salmon School (Fishing school)' and player.Tar[1].TaN1==s.label,
    'English label on native target')
local school=player.Tar[1]
check(nav:GetActive(auctions).queueIndex==2 and not nav:GetActive(auctions).current and #player.Tar==3,'independent caller queued')
local failed=nav:Farm(43571,{owner=other,fishingMode='nearest'})
check(failed.state=='failed' and failed.reason=='area' and failed.label=='The Underbelly' and failed.areas[1]==failed.label
    and not failed.x and not failed.y and not failed.mapID,'Sewer Carp returns only named area')
check(failed.active.label==s.label and nav:GetActive(other).current and player.Tar[1]==school,'failed search identifies previous active destination')
check(nav:Farm(43571,{owner=other,fishingMode='schools'}).reason=='no_school','school-only does not create area waypoint')
check(nav:Stop(other) and not nav:GetActive(other) and #player.Tar==2 and player.Tar[1]==shore
    and player.Tar[2]==personal and nav:GetActive(auctions).current,'stopping second caller preserves first and personal waypoints')
local old=atlas:Navigate(41809,{owner=other})
check(old.kind=='Fishing' and old.targetType=='school','legacy no-mode call preserves school-first behavior')
local oc=atlas:Navigate(41809,{owner=other,fishingMode='nearest'})
check(oc.targetType=='shore','legacy entry point accepts explicit nearest mode')
atlas:StopNavigation(other)
local v,reason=atlas:Navigate(43571)
check(v==nil and reason=='area','legacy named-area return shape')
local option=MCR:GatherOptions().args.fishingMode
option.set(nil,'schools');SlashCmdList.MCR('farm 41809')
check(option.get()=='schools' and nav:GetActive(atlas).targetType=='school','Carbonite setting reaches native command')
SlashCmdList.MCR('farm 41809 nearest')
check(nav:GetActive(atlas).targetType=='shore','Carbonite command overrides saved choice')
SlashCmdList.MCR('farm 43571')
check(chat:find('The Underbelly',1,true) and not chat:find('%d'),'area-only chat contains no coordinates')
SlashCmdList.MCR('farm stop')
check(#player.Tar==2 and player.Tar[1]==shore,'Carbonite command stops its own destination')
Nx.Tra.GOp.MapRouteUse=false
a=nav:Farm(41809,{owner=auctions,preview=true,fishingMode='nearest'})
check(a.targetType=='shore' and a.cost<.000001 and a.selectionBasis=='same-continent-distance' and a.costUnit=='yards',
    'geometric fallback uses common cost for shore and schools')
Nx.Tra.GOp.MapRouteUse=true

local barrens={id=1,name='Barrens test NPC',zone='Barrens',x=.5,y=.5}
check(player.MWI[0].Ove1==player.MWI[1019].Ove1,'production Barrens helper/zone collision present')
check(not MCR.Travel:Estimate(0,0,0,0,0,0),'helper map cannot be used as a travel destination')
pos(1019,50,50)
local b=nav:NPC({barrens},{owner=auctions,preview=true})
check(b.state=='preview' and b.mapID==1019 and b.floor==0 and b.mapName=='The Barrens'
    and b.cost<.000001 and b.targetType=='npc','Barrens resolves to real zone 1019')
local enemy={id=2,name='Enemy',zone='Barrens',x=.5,y=.5,faction='Horde'}
local bad={id=3,name='Invalid XY',zone='Barrens',x=0/0,y=.5}
local far={id=4,name='More distant',zone='The Barrens',x=.4,y=.5}
b=nav:NPC({enemy,bad,far,barrens},{owner=auctions})
check(b.current and b.candidateIndex==4 and b.mapID==1019 and player.Tar[1].Rad==-1
    and #player.Tar==2 and player.Tar[2]==personal,'NPC selection filters candidates and replaces only own farm target')
local kept=player.Tar[1]
check(nav:NPC({barrens},{owner=auctions}).current and player.Tar[1]==kept,'identical NPC reuses native target')
local second=nav:NPC({far},{owner=other})
local secondTarget=player.Tar[1]
check(second.current and nav:GetActive(auctions).queueIndex==2 and #player.Tar==3,'two NPC caller identities share the native queue')
check(nav:Stop(auctions) and nav:GetActive(other).id==far.id and player.Tar[1]==secondTarget
    and player.Tar[2]==personal and #player.Tar==2,'stopping queued NPC preserves foreground NPC and personal waypoint')
nav:NPC({barrens},{owner=auctions});nav:Stop(other)
kept=player.Tar[1]
local setWaypoint=player.STXY
function player:STXY() return nil end
check(nav:NPC({far},{owner=auctions}).reason=='waypoint' and player.Tar[1]==kept
    and nav:GetActive(auctions).id==barrens.id,'unsuccessful native creation preserves current NPC')
player.STXY=setWaypoint
check(nav:NPC({enemy,bad},{owner=auctions}).active.id==barrens.id and player.Tar[1]==kept,'failed NPC search preserves own existing NPC')
player.MCRMapSampleAt=6
check(nav:NPC({barrens},{owner=auctions}).reason=='position' and nav:GetActive(auctions).id==barrens.id,'stale position fails without target loss')
player.MCRMapSampleAt=10
local changed=nav:Farm(41809,{owner=auctions,checkpoint=function() pos(grizzly,11.90,28.99) end})
check(changed.reason=='position' and changed.active.id==barrens.id and player.Tar[1]==kept,'zone switch during cooperative search')
local stopped=nav:Farm(41809,{owner=auctions,checkpoint=function() nav:Stop(auctions) end})
check(stopped.reason=='superseded' and #player.Tar==1 and player.Tar[1]==personal,'stop during search cannot resurrect a target')

local lower={id=29535,name='Alchemist Cinesra',zone='Dalaran',floor=2,x=.63519,y=.11516}
local upper={id=28694,name='Alard Schmied',zone='Dalaran',floor=1,x=.45326,y=.27697}
for _,gate in ipairs(MCR.Travel.floorPassages) do
    for _,leg in ipairs({{4003,4012,gate.upper,gate.lower},{4012,4003,gate.lower,gate.upper}}) do
        local sm,dm,start,finish=unpack(leg)
        local actions=plan(sm,start[1],start[2],dm,finish[1],finish[2])
        check(#actions==1 and actions[1].label:find(gate.name,1,true) and actions[1].a.map==sm and actions[1].b.map==dm,
            gate.name..' approach and direction from '..sm)
    end
end
for _,route in ipairs({{4003,4012,lower},{4012,4003,upper}}) do
    local sm,dm,dest=unpack(route)
    pos(sm,dest.x*100,dest.y*100)
    local n=nav:NPC({dest},{owner=auctions})
    check(n.state=='active' and n.mapID==dm and n.floor==dest.floor and n.selectionBasis=='travel-time'
        and n.cost>0,'cross-floor NPC cost from '..sm)
    local saved=player.Tar[1]
    -- Exercise native seven-yard arrival independently of NPC persistence.
    saved.Rad=7
    player:UpT();player:UpT1()
    local pin=player.Tra1[1]
    check(player.Tar[1]==saved and pin~=saved and pin.MaI==sm and pin.TaN1:find('sewer stairs',1,true)
        and player.MCRTrip[1].kind=='Stairs','overlapping XY routes to stairs from '..sm)
    local step=player.MCRTrip[1]
    player.PlX,player.PlY=step.a.x,step.a.y;player:UpT();player:CaT1()
    check(player.Tar[1]==saved and player.Tra1[1].MaI==sm,'approaching gate preserves final target on '..sm)
    player.RMI,player.PlX,player.PlY=dm,step.b.x,step.b.y;player:UpT1()
    check(player.Tar[1]==saved and nav:GetActive(auctions).id==dest.id and player.Tra1[1]==saved
        and #player.MCRTrip==0,'floor change resumes original destination on '..dm)
end
pos(4003,36,44)
check(nav:NPC({{id=2,name='Unknown floor',zone='Dalaran',x=.5,y=.5}},{preview=true}).reason=='floor',
    'ambiguous Dalaran candidate floor reported')
Nx.Tra.GOp.MapRouteUse=false
local disabled=nav:NPC({lower},{owner=auctions})
check(disabled.reason=='routing_disabled' and disabled.active.id==upper.id,'disabled routes cannot cut across floors')
Nx.Tra.GOp.MapRouteUse=true
local dest=nav:NPC({upper},{owner=auctions})
player:CaT1()
check(dest.mapID==4003 and #player.MCRTrip==0 and player.Tra1[1]==player.Tar[1],'same-floor Dalaran route')
GetMapInfo=function() return 'Dalaran' end
GetRealZoneText=function() return 'Dalaran' end
GetSubZoneText=function() return '' end
GetCurrentMapDungeonLevel=function() return 0 end
GetPlayerMapPosition=function() return upper.x,upper.y end
local held=player.Tar[1];held.Rad=7
MCR.Fixes:SamplePlayerMap(player,4003,4003)
player:UpT();player:CaT1()
check(not player.MCRPositionReady and player.MCRPositionIssue=='floor' and player.Tar[1]==held and #player.Tra1==0
    and chat:find('floor is uncertain',1,true),'unknown actual floor suppresses native arrival and pin')
local unknown=nav:NPC({lower},{owner=auctions})
check(unknown.reason=='floor' and unknown.active.id==upper.id and unknown.active.routeIssue=='floor','uncertain floor exposed to caller')
GetCurrentMapDungeonLevel=function() return 2 end
MCR.Fixes:SamplePlayerMap(player,4012,4012);player.RMI=4012;player:CaT1()
check(player.MCRPositionReady and not player.MCRPositionIssue and nav:GetActive(auctions).id==upper.id
    and player.Tra1[1].MaI==4012,'new confirmed sample resumes held target')
MCR.ready=false
local unavailable=nav:NPC({lower},{owner=auctions})
check(unavailable.reason=='unavailable' and unavailable.active.state=='last-known' and unavailable.active.id==upper.id,
    'unavailable provider identifies last known goal')
MCR.ready=true
table.remove(player.Tar,1)
check(not nav:GetActive(auctions) and #player.Tar==1 and player.Tar[1]==personal,'native target removal invalidates owner lookup')

local kendor
for _,record in ipairs(MCR.IndoorRecords) do
    if record.id==340 then kendor=record;break end
end
pos(2020,50,50)
player.PlX,player.PlY=MCR.Indoor:MapPoint(player,kendor,-8620,400,2020)
local vendor=nav:NPC({kendor},{owner=auctions})
check(vendor.id==340 and vendor.current,'supported street approach selects indoor NPC')
player.PlX,player.PlY=MCR.Indoor:MapPoint(player,kendor,-8618,378,2020)
player.MCRIndoor=nil;player:CaT1()
local unsafe=nav:NPC({kendor},{owner=auctions,preview=true})
check(unsafe.reason=='floor' and unsafe.active.id==340 and unsafe.active.routeIssue=='floor',
    'overlapping building floors reported to NPC preview and active owner')
local outdoor={id=1,name='Alternative',zone=kendor.zone,floor=0,x=.5,y=.5}
check(nav:NPC({kendor,outdoor},{preview=true}).id==1,'uncertain building approach skips to reachable NPC')
nav:Stop(auctions)
