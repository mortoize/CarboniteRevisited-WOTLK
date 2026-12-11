local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local Q={queryInputVersion=1}
MCR.QuestGivers=Q
local unpackObject,unpackPoint=Nx.Que.UnO,Nx.Que.ULPO
local function plain(value)return type(value)=='table'and getmetatable(value)==nil end
-- This identifies a published view, not a new DB generation. Pending worker
-- input does not make the last complete available map newer than its revision.
function Q:InputToken(forQuery)
    if self~=Q then return end
    local db=MCR.Database;local records,keys,locations=MCR.QuestieRecords,MCR.QuestieKeys,MCR.QuestGiverLocations
    local map,q=Nx and Nx.Map,Nx and Nx.Que
    if not MCR.ready or not plain(db)or not db.completionReady or not plain(records)or not plain(keys)
        or not plain(locations)or not plain(map)or not plain(map.MWI)or not plain(map.NTMI)
        or not plain(q)or q.UnO~=unpackObject or q.ULPO~=unpackPoint then
        self.input=nil;self.rowsToken=nil;return
    end
    local available,accepted,completed=db.available,db.accepted,db.completed
    local proof=db.availabilityInput
    if not plain(available)or accepted~=nil and not plain(accepted)or not plain(completed)
        or not plain(proof)or proof.abi~=1 or proof.available~=available or proof.accepted~=accepted
        or proof.records~=records or proof.keys~=keys or proof.revision~=db.revision
        or proof.nameKey~=keys.name or proof.levelKey~=keys.questLevel then
        self.input=nil;self.rowsToken=nil;return
    end
    local phase=rawget(completed,12685)
    local input=self.input
    if not input or input.database~=db or input.revision~=db.revision or input.available~=available
        or input.accepted~=accepted or input.completed~=completed or input.phase~=phase
        or input.records~=records or input.keys~=keys or input.locations~=locations or input.map~=map
        or input.world~=map.MWI or input.native~=map.NTMI or input.quest~=q
        or input.nameKey~=keys.name or input.levelKey~=keys.questLevel or input.startedByKey~=keys.startedBy
        or input.faction~=UnitFactionGroup then
        input={database=db,revision=db.revision,available=available,accepted=accepted,completed=completed,
            phase=phase,records=records,keys=keys,locations=locations,map=map,world=map.MWI,native=map.NTMI,
            quest=q,nameKey=keys.name,levelKey=keys.questLevel,startedByKey=keys.startedBy,faction=UnitFactionGroup}
        self.input=input;self.rowsToken=nil
    end
    if not self.unstable or forQuery then return input end
end
local nativeInputToken=Q.InputToken

-- Visit each original entity separately. The old row.s union can associate one
-- giver's name with another giver's coordinates and can contain item drops.
function Q:Candidates()
    local db=MCR.Database
    if not MCR.ready or not db or not db.completionReady then return {} end
    local input=self==Q and nativeInputToken(self,true)
    if self.revision==db.revision and self.rows and(self~=Q or input and self.rowsToken==input)then return self.rows end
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
    if self==Q then
        local current=nativeInputToken(self,true)
        self.rowsToken=input and current==input and input or nil
        self.unstable=input~=current and true or nil
    end
    self.builds=(self.builds or 0)+1
    return rows
end
