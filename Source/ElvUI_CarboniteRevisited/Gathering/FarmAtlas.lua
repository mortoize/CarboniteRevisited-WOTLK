local A=MortoizeCarboniteRevisited.FarmAtlas
if not A then return end
local methods={'Herbalism','Mining','Fishing','Skinning','Drop'}

function A:HasLocations(key)
 return self.farmSites[tonumber(key)]~=nil or self.fishByItem[tonumber(key)]~=nil
end

-- Every candidate is a spawn of the correct source in the verified terrain area.
-- Additional gathering coordinates are shared by all materials from the same node.
function A:VisitSites(key,consider,checkpoint,onlySchool)
 checkpoint=checkpoint or function() end
 for zone,kind,id,label,x,y in (self.farmSites[tonumber(key)] or ''):gmatch('(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)') do
  zone,kind,id=tonumber(zone),tonumber(kind),tonumber(id)
  if not onlySchool or kind==3 then
   local site={zone=self.farmZones[zone],floor=0,faction='Neutral',kind=methods[kind],id=id,
    name=self.farmSources[tonumber(label)],x=tonumber(x)/10000,y=tonumber(y)/10000}
   local eligible=consider(site);checkpoint()
   local pool=kind==5 and self.farmDropPoints or self.farmNodePoints
   local nodes=eligible~=false and pool and pool[zone]
   local packed=nodes and nodes[kind==4 and -id or id]
   if packed then
    for pos=1,#packed,8 do
     consider(site,tonumber(packed:sub(pos,pos+3),16)/10000,tonumber(packed:sub(pos+4,pos+7),16)/10000)
     checkpoint()
    end
   end
  end
 end
end


function A:VisitFishingAreas(key,visit)
 for _,id in ipairs(self.fishByItem[tonumber(key)] or {}) do
  local area=self.fishingAreas[id]
  visit(id,area[1])
 end
end

function A:VisitWaterSites(key,consider,checkpoint)
 for _,id in ipairs(self.fishByItem[tonumber(key)] or {}) do
  local area=self.fishingAreas[id]
  for zone,x,y in area[2]:gmatch('([^,;]+),(%d+),(%d+)') do
   consider({zone=zone,floor=0,faction='Neutral',kind='Open water',id=id,
    name=area[1],x=tonumber(x)/10000,y=tonumber(y)/10000})
   if checkpoint then checkpoint() end
  end
 end
end

-- A representative coordinate for tooltips. Routing visits the full point set.
function A:Sample(key)
 local id=tonumber(key)
 local packed=self.farmSites[id] or ''
 local zone,kind,label,x,y=packed:match('^(%d+),(%d+),%d+,(%d+),(%d+),(%d+)')
 if zone and (not self.fishByItem[id] or kind=='3') then
  return self.farmSources[tonumber(label)],self.farmZones[tonumber(zone)],x/100,y/100
 end
 for _,areaID in ipairs(self.fishByItem[id] or {}) do
  local area=self.fishingAreas[areaID]
  local map,px,py=area[2]:match('^([^,]+),(%d+),(%d+)')
  if map then return area[1],map,px/100,py/100 end
 end
 if zone then return self.farmSources[tonumber(label)],self.farmZones[tonumber(zone)],x/100,y/100 end
end
function A:HasFishingAreas(key)
 return self.fishByItem[tonumber(key)]~=nil
end
