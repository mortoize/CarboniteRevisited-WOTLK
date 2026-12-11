local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local Q={}
MCR.QuestGivers=Q

-- Visit each original entity separately. The old row.s union can associate one
-- giver's name with another giver's coordinates and can contain item drops.
function Q:Candidates()
    local db=MCR.Database
    if not db or not db.completionReady then return {} end
    if self.revision==db.revision and self.rows then return self.rows end
    local keys=MCR.QuestieKeys
    local enemy=UnitFactionGroup('player')=='Horde' and 'A' or 'H'
    local rows={}
    for questID,quest in pairs(MCR.QuestieRecords) do
        local available
        if db.available then available=db.available[questID] and not (db.accepted and db.accepted[questID])
        else available=db:CanOffer(questID,true) end
        if available then
            local seen={}
            for kind=1,2 do
                for _,id in pairs((quest.r[keys.startedBy] or {})[kind] or {}) do
                    local locations=MCR.QuestGiverLocations[kind][id]
                    local function visit(points)
                        for zone,wire in pairs(points) do
                            if type(zone)=='number' then
                                local name,native,offset=Nx.Que:UnO(wire)
                                local mapID=Nx.Map.NTMI[native];local map=mapID and Nx.Map.MWI[mapID]
                                if map and map.Con and offset and wire:byte(offset)==32 then
                                    for point=offset+1,#wire-3,4 do
                                        local x,y=Nx.Que:ULPO(wire,point)
                                        local key=table.concat({questID,kind,id,mapID,x,y},':')
                                        if x>=0 and y>=0 and x<=100 and y<=100 and (x~=0 or y~=0) and not seen[key] then
                                            seen[key]=true
                                            rows[#rows+1]={id=id,name=name,mapID=mapID,zone=map.Nam,floor=map.MaL1 or 0,
                                                x=x/100,y=y/100,key=key,questID=questID,quest=quest.r[keys.name],
                                                level=quest.r[keys.questLevel],giverType=kind==1 and 'NPC' or 'Object'}
                                        end
                                    end
                                end
                            end
                        end
                    end
                    if locations and locations._friendly~=enemy then
                        visit(locations)
                        for phase,points in pairs(locations._phases or {}) do
                            if phase==1034 and not db.completed[12685] or phase==1035 and db.completed[12685] then visit(points) end
                        end
                    end
                end
            end
        end
    end
    self.revision,self.rows=db.revision,rows
    self.builds=(self.builds or 0)+1
    return rows
end
