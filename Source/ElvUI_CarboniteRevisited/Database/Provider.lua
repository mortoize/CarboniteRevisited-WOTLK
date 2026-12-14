local MCR = MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local keys, records = MCR.QuestieKeys, MCR.QuestieRecords
local complete = MCR.questieSnapshotReady == true and type(keys) == "table" and type(records) == "table" and next(records) ~= nil
if complete then
    for _, key in ipairs({"availableStartingWith","availableUntilCompleted","breadcrumbForQuestId","breadcrumbs","disabledByQuest","exclusiveTo","name","parentQuest","preQuestGroup","preQuestSingle","questFlags","questLevel","requiredClasses","requiredItemConditions","requiredLevel","requiredMaxLevel","requiredMaxRep","requiredMinRep","requiredRaces","requiredRanks","requiredSkill","requiredSpecialization","requiredSpell","specialFlags"}) do
        if type(keys[key]) ~= "number" then complete = false; break end
    end
end
if not complete then
    MCR:FailInitialization("The Quest database did not load completely. Check the first Lua error.")
    return
end
local DB = { state="not-ready",completed = {}, bound = {}, completionReady = false,metrics={giverRebuilds=0,bindingCacheHits=0},watchedItems={} }
MCR.Database = DB
local frame
local nativeCanOffer,nativeScheduleFunction,scheduleScope,retainedEligibility
local sameInput
-- Only an original native producer may preserve private domain work. Public
-- ScheduleRefresh/RebuildGivers remain force-refresh entry points.
local function scheduleNative(self,...)
    if self~=DB or self.ScheduleRefresh~=nativeScheduleFunction then return self:ScheduleRefresh(...) end
    local previous=scheduleScope;scheduleScope=self
    local ok,err=pcall(self.ScheduleRefresh,self,...)
    scheduleScope=previous
    if not ok then error(err,0) end
end
local floor, min = math.floor, math.min
local raceMasks={Human=1,Orc=2,Dwarf=4,NightElf=8,Scourge=16,Tauren=32,Gnome=64,Troll=128,BloodElf=512,Draenei=1024}
local classMasks={WARRIOR=1,PALADIN=2,HUNTER=4,ROGUE=8,PRIEST=16,DEATHKNIGHT=32,SHAMAN=64,MAGE=128,WARLOCK=256,DRUID=1024}
local skillSpells = {[129]=3273,[164]=2018,[165]=2108,[171]=2259,[182]=2366,[185]=2550,
    [186]=2575,[197]=3908,[202]=4036,[333]=7411,[356]=7620,[393]=8613,[755]=25229,[773]=45357}

-- Optional module-local RAM proof for the Bridge's published availability view.
-- Requirement changes withdraw it until the corresponding map is committed.
local function publishAvailabilityInput(self)
    if self.available and self.accepted and self.completionReady then
        local input=self.availabilityInput
        if type(input)=='table'and getmetatable(input)==nil and getmetatable(keys)==nil
            and input.abi==1 and input.available==self.available and input.accepted==self.accepted
            and input.records==records and input.keys==keys and input.nameKey==keys.name
            and input.levelKey==keys.questLevel and input.revision==self.revision
            and input.epoch==(self.availableEpoch or 0)then return end
        self.availabilityInput={abi=1,available=self.available,accepted=self.accepted,
            records=records,keys=keys,nameKey=keys.name,levelKey=keys.questLevel,
            revision=self.revision,epoch=self.availableEpoch or 0}
    else self.availabilityInput=nil end
end

--- Reads player requirement state once per refresh, using localized 3.3.5 faction names.
function DB:ReadPlayerContext()
    local _, race = UnitRace("player")
    local _, class = UnitClass("player")
    local context = {race=race,class=class,level=UnitLevel("player"),skills={},reputations={}}
    local ranks = {}
    if GetNumSkillLines and GetSkillLineInfo then
        for index=1,GetNumSkillLines() do
            local name, header, _, rank = GetSkillLineInfo(index)
            if not header then ranks[name] = rank end
        end
    end
    for id, spell in pairs(skillSpells) do
        local name = GetSpellInfo and GetSpellInfo(spell)
        context.skills[id] = name and ranks[name] or 0
    end
    if GetNumFactions and GetFactionInfo then
        for index=1,GetNumFactions() do
            local name, _, _, _, _, value = GetFactionInfo(index)
            local id = MCR.FactionIds and MCR.FactionIds[name]
            if id then context.reputations[id] = value end
        end
    end
    if self==DB and self.job then
        local previous=self.job.work.context
        -- Items/spells are captured separately by StartRefresh/ScanBags.
        local observed=type(previous)=="table" and getmetatable(previous)==nil and {
            race=rawget(previous,"race"),class=rawget(previous,"class"),level=rawget(previous,"level"),
            skills=rawget(previous,"skills"),reputations=rawget(previous,"reputations")}
        if not sameInput(observed,context,{n=0},0) then scheduleNative(self,0,"requirements") end
    end
    self.context = context
    return context
end

--- The live log is authoritative; QId1 may still reflect the previous event.
function DB:ReadAccepted()
    local accepted={}
    if GetNumQuestLogEntries and GetQuestLogTitle then
        for index=1,GetNumQuestLogEntries() do
            local _,_,_,_,header,_,_,_,id=GetQuestLogTitle(index)
            if not header then
                id=id or Nx.Que.GLIL and Nx.Que:GLIL(index)
                if id and id>0 then accepted[id]=true end
            end
        end
    else
        for id in pairs(Nx.Que.QId1 or {}) do accepted[id]=true end
    end
    if self==DB and self.job and not sameInput(self.job.work.accepted,accepted,{n=0},0) then
        scheduleNative(self,0,"accepted")
    end
    if self==DB and sameInput(self.accepted,accepted,{n=0},0)then accepted=self.accepted end
    self.accepted=accepted
    if self==DB then publishAvailabilityInput(self) end
    return accepted
end

--- Encodes a description with no invented map coordinates.
local function description(text)
    text = (text or "Quest objective"):sub(1, 220)
    return string.char(#text + 35) .. text
end

--- Returns the player's native Carbonite zone without changing the game map.
function DB:GetPlayerZone()
    local map = Nx and Nx.Map and Nx.Map.GeM and Nx.Map:GeM(1)
    return map and Nx.MITN1 and Nx.MITN1[map.RMI]
end

--- Selects a real source location in the player zone or the quest's home zone.
function DB:Choose(points, preferred, fallback, singlePoint, kind)
    if points._phases then
        local visible = {}
        for zone, object in pairs(points) do if type(zone) == "number" then visible[zone] = object end end
        for phase, locations in pairs(points._phases) do
            local shown = not self.completionReady or phase == 1034 and not self.completed[12685]
                or phase == 1035 and self.completed[12685]
            if shown then
                for zone, object in pairs(locations) do
                    if visible[zone] then
                        local _, _, offset = Nx.Que:UnO(object)
                        visible[zone] = visible[zone] .. object:sub(offset + 1)
                    else visible[zone] = object end
                end
            end
        end
        points = visible
    end
    local location = self.locationContext
    local zone = location and location.zone or (not location and self:GetPlayerZone())
    local object = zone and points[zone] or preferred and points[preferred]
    if not object then
        local lowest
        for id in pairs(points) do if not lowest or id < lowest then lowest = id end end
        object = lowest and points[lowest]
    end
    if not object then return fallback and description(fallback) end
    if not singlePoint then
        return MCR.Areas and MCR.Areas:Quest(object,kind) or object
    end
    local _, nativeZone, offset = Nx.Que:UnO(object)
    if not offset or object:byte(offset) ~= 32 then return object end
    local map = location and location.map or (not location and Nx.Map.GeM and Nx.Map:GeM(1))
    local nativeMap = Nx.Map.NTMI and Nx.Map.NTMI[nativeZone]
    local bestOffset, bestDistance = offset + 1
    if map and nativeMap and map.PlX and map.PlY then
        for i = offset + 1, #object - 3, 4 do
            local x, y = Nx.Que:ULPO(object, i)
            local wx, wy = Nx.Map:GWP(nativeMap, x, y)
            local distance = (wx - map.PlX)^2 + (wy - map.PlY)^2
            if not bestDistance or distance < bestDistance then bestOffset, bestDistance = i, distance end
        end
    end
    return object:sub(1, offset) .. object:sub(bestOffset, bestOffset + 3)
end

--- Updates one native quest table while retaining all candidate source locations.
function DB:UpdateRecord(id, native)
    local row = records[id]
    if not row then return end
    native[1] = row.h
    native[2] = self:Choose(row.s, row.z, row.sn, true)
    native[3] = self:Choose(row.e, row.z, nil, true)
    local binding = self.bound[id]
    local count = binding and binding.count or #row.o
    for index = 1, count do
        local candidateIndex=binding and binding[index] or (not binding and index)
        local candidate = candidateIndex and row.o[candidateIndex]
        local fallback=candidate and (candidate.hint and candidate.t.." - "..candidate.hint or candidate.t)
        -- Preparing the complete catalog must never build thousands of footprints.
        -- Only objectives bound to the live quest log need area geometry.
        native[index + 3] = candidate and self:Choose(candidate.p, row.z, fallback, false, binding and candidate.k)
            or description(binding and binding.text[index] or "Quest objective")
    end
    for _,candidate in ipairs(row.x or {}) do
        count=count+1
        native[count+3]=self:Choose(candidate.p,row.z,candidate.t,false,binding and candidate.k)
    end
    for index = count + 4, (native.MCRObjectiveCount or 0) + 3 do native[index] = nil end
    native.MCRObjectiveCount = count
    native.MCRHasTargets=false
    for index=4,count+3 do
        local _,zone=Nx.Que:UnO(native[index])
        if zone then native.MCRHasTargets=true;break end
    end
    native.MCRId, native.MCRRecord = id, row
end

--- Installs only the pinned, corrected Questie records before legacy initialization.
function DB:Prepare(engine)
    local map = engine.Map.GeM and engine.Map:GeM(1)
    self.locationContext = {zone=self:GetPlayerZone(),map=map}
    engine.Que1 = {}
    self.native = {}
    self.watchedSpells={}
    for id in pairs(records) do
        local native = {}
        self:UpdateRecord(id, native)
        engine.Que1[(id + 7) * 2 - 3] = native
        self.native[id] = native
        for _,condition in pairs(records[id].r[keys.requiredItemConditions] or {}) do
            self.watchedItems[math.abs(condition[1])]=true
        end
        local requirements=records[id].r
        local spell=requirements[keys.requiredSpell]
        if spell and spell~=0 then self.watchedSpells[math.abs(spell)]=true end
        local specialization=requirements[keys.requiredSpecialization]
        if specialization and specialization>0 then
            local alternatives=MCR.QuestSpecializations and MCR.QuestSpecializations[specialization]
            if alternatives then for _,required in pairs(alternatives) do self.watchedSpells[required]=true end
            else self.watchedSpells[specialization]=true end
        end
    end
    self:SpellsChanged(true)
    self.locationContext = nil
end

--- Normalizes English database objective names for matching to the live quest log.
local function normalize(text)
    text = (text or ""):lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    text = text:gsub(":%s*%d+%s*/%s*%d+.*$", ""):gsub("%s+slain$", ""):gsub("%s+killed$", "")
    return text:gsub("[^%w]", "")
end

--- Binds map objectives to live log order so a completed objective hides the right pins.
function DB:BindLogQuest(id, logIndex)
    local row, native = records[id], self.native and self.native[id]
    if not row or not native then return end
    local inserted
    -- A log binding can change the table identities used by a pending snapshot.
    if Nx.Que.ITQ and not Nx.Que.ITQ[id] then
        if self.job then scheduleNative(self,0, "accepted") end
        Nx.Que.ITQ[id] = native
        Nx.Que1[(id + 7) * 2 - 3] = native
        inserted=true
    end
    local count = GetNumQuestLeaderBoards(logIndex) or 0
    if count == 0 then
        if not self.bound[id] and not inserted then return end
        if self.job then scheduleNative(self,0, "accepted") end
        self.bound[id]=nil;self:UpdateRecord(id,native);return
    end
    local signature={tostring(count)}
    for index=1,count do
        local text,kind=GetQuestLogLeaderBoard(index,logIndex)
        signature[#signature+1]=(kind or "")..":"..normalize(text)
    end
    signature=table.concat(signature,"|")
    if self.bound[id] and self.bound[id].signature==signature then
        self.metrics.bindingCacheHits=self.metrics.bindingCacheHits+1;return
    end
    if self.job then scheduleNative(self,0, "accepted") end
    local binding, used = { count = count, text = {} }, {}
    binding.signature=signature
    for index = 1, count do
        local text, kind = GetQuestLogLeaderBoard(index, logIndex)
        binding.text[index] = text
        local needle, best, bestScore = normalize(text), nil, -1
        for candidateIndex, candidate in ipairs(row.o) do
            if not used[candidateIndex] then
                local name = normalize(candidate.t)
                local score = candidate.k == kind and 10 or 0
                if #name > 0 and #needle > 0 then
                    if name == needle then score = score + 100
                    elseif needle:find(name, 1, true) or name:find(needle, 1, true) then score = score + 50 end
                end
                if candidateIndex == index then score = score + 1 end
                if score > bestScore then best, bestScore = candidateIndex, score end
            end
        end
        if best then binding[index], used[best] = best, true end
    end
    self.bound[id] = binding
    self:UpdateRecord(id, native)
end

--- Explains a selected quest's available target locations for reproducible reports.
function DB:PrintTargets(id)
    local row=records[id]
    if not row then MCR:Print("No quest record for ID "..tostring(id)..".");return end
    MCR:Print("Quest "..id..": "..(row.r[keys.name] or "?"))
    for index,objective in ipairs(row.o) do
        local zones=0
        for _ in pairs(objective.p) do zones=zones+1 end
        local state=zones>0 and (objective.locationStatus=="event-anchor" and "event location available" or "location available")
            or objective.locationStatus=="crafting" and "crafting requirement"
            or objective.locationStatus=="reputation-requirement" and "reputation requirement" or "no mapped location"
        MCR:Print(index..". "..objective.t.." - "..state
            .."; "..(objective.source or "Questie"))
        if objective.hint then MCR:Print("  "..objective.hint) end
    end
    MCR:Print("Additional event targets: "..#(row.x or {}))
end

--- Checks source requirements while treating the actual server history as authoritative.
function DB:CanOffer(id, availableOnly)
    local row = records[id]
    if not row then return false end
    local quest = row.r
    local accepted=self.accepted or Nx.Que.QId1 or {}
    if availableOnly and (not self.completionReady or self.completed[id] or accepted[id]) then return false end
    if not availableOnly and accepted[id] then return true end
    if row.legacyOnly then return false end
    if row.hidden then return false end
    local context = self.context or self:ReadPlayerContext()
    local race, class = context.race, context.class
    local raceMask = raceMasks[race]
    local classMask = classMasks[class]
    local requiredRaces, requiredClasses = quest[keys.requiredRaces], quest[keys.requiredClasses]
    if requiredRaces and requiredRaces ~= 0 and raceMask and bit.band(requiredRaces, raceMask) == 0 then return false end
    if requiredClasses and requiredClasses ~= 0 and classMask and bit.band(requiredClasses, classMask) == 0 then return false end
    local level = context.level
    if level < (quest[keys.requiredLevel] or 1) then return false end
    if quest[keys.requiredMaxLevel] and quest[keys.requiredMaxLevel] > 0 and level > quest[keys.requiredMaxLevel] then return false end
    -- Daily/weekly availability cannot be inferred from lifetime completion history.
    local flags, special = quest[keys.questFlags] or 0, quest[keys.specialFlags] or 0
    local repeatable = bit.band(flags, 4096 + 32768) ~= 0 or bit.band(special, 1) ~= 0
    if self.completed[id] and not repeatable then return false end
    local function completed(required)
        return self.completed[math.abs(required)] == true
    end
    if self.completionReady then
        for _, required in pairs(quest[keys.preQuestGroup] or {}) do
            if not completed(required) then
                local alternatives=required>0 and records[required]
                local any
                for _,other in pairs(alternatives and alternatives.r[keys.exclusiveTo] or {}) do
                    if completed(other) then any=true;break end
                end
                if not any then return false end
            end
        end
        local singles = quest[keys.preQuestSingle]
        if singles and next(singles) then
            local any
            for _, required in pairs(singles) do if completed(required) then any = true; break end end
            if not any then return false end
        end
        for _, excluded in pairs(quest[keys.exclusiveTo] or {}) do
            if completed(excluded) or accepted[excluded] then return false end
        end
        local untilId = quest[keys.availableUntilCompleted]
        if untilId and untilId~=0 and completed(untilId) then return false end
        local starting = quest[keys.availableStartingWith]
        if starting and starting~=0 and not completed(starting) and not accepted[starting] then return false end
    end
    local parent = quest[keys.parentQuest]
    if parent and parent~=0 and not accepted[parent] then return false end
    local disabled = quest[keys.disabledByQuest]
    if disabled and accepted[disabled] then return false end
    local breadcrumb=quest[keys.breadcrumbForQuestId]
    if breadcrumb and breadcrumb~=0 and (completed(breadcrumb) or accepted[breadcrumb]) then return false end
    for _,other in pairs(quest[keys.breadcrumbs] or {}) do if accepted[other] then return false end end
    for _, condition in pairs(quest[keys.requiredItemConditions] or {}) do
        local item, amount = condition[1], condition[2] or 1
        local count = context.items and context.items[math.abs(item)] or GetItemCount(math.abs(item), false)
        if item > 0 and count < amount then return false end
        if item < 0 and count >= amount then return false end
    end
    local spell = quest[keys.requiredSpell]
    local function known(id)
        if context.spells then return context.spells[id] end
        return IsSpellKnown and IsSpellKnown(id) or IsPlayerSpell and IsPlayerSpell(id)
    end
    if spell and spell~=0 then
        local learned=known(math.abs(spell))
        if spell>0 and not learned or spell<0 and learned then return false end
    end
    local skill = quest[keys.requiredSkill]
    if skill and skill[1] and (context.skills[skill[1]] or 0) < (skill[2] or 1) then return false end
    local ranks=quest[keys.requiredRanks]
    if ranks and next(ranks) then
        local any
        for _,rank in pairs(ranks) do if (context.skills[rank[1]] or 0)>=(rank[2] or 1) then any=true;break end end
        if not any then return false end
    end
    local specialization=quest[keys.requiredSpecialization]
    if specialization and specialization>0 then
        local specs=MCR.QuestSpecializations and MCR.QuestSpecializations[specialization]
        if specs then
            if (context.skills[specialization] or 0)==0 then return false end
            for _,id in pairs(specs) do if known(id) then return false end end
        elseif not known(specialization) then return false end
    end
    local minimum, maximum = quest[keys.requiredMinRep], quest[keys.requiredMaxRep]
    if minimum and minimum[1] and minimum[2] and (context.reputations[minimum[1]] or 0) < minimum[2] then return false end
    if maximum and maximum[1] and maximum[2] and (context.reputations[maximum[1]] or 0) >= maximum[2] then return false end
    return true
end
nativeCanOffer=DB.CanOffer

--- Public invalidation entry; the previous complete snapshot stays readable.
function DB:RebuildGivers()
    self:ScheduleRefresh(0, "requirements")
end

local function copy(t)
    local result={};for k,v in pairs(t or {}) do result[k]=v end;return result
end

-- A bounded immutable value proof, never an alias of public context/history.
-- Unsupported custom data keeps the original single-worker path.
local function inputCopy(value,budget,depth)
    budget.n=budget.n+1
    if budget.n>32768 or depth>8 then return nil,false end
    local kind=type(value)
    if kind~="table" then
        if kind=="number" then
            if value~=value or value==math.huge or value==-math.huge then return nil,false end
        elseif kind~="nil" and kind~="string" and kind~="boolean" then return nil,false end
        return value,true
    end
    if getmetatable(value)~=nil then return nil,false end
    local result={}
    for key,item in pairs(value) do
        local keyType=type(key)
        if keyType~="string" and keyType~="number" and keyType~="boolean" then return nil,false end
        local copied,ok=inputCopy(item,budget,depth+1)
        if not ok then return nil,false end
        result[key]=copied
    end
    return result,true
end
sameInput=function(a,b,budget,depth)
    budget.n=budget.n+1
    if budget.n>32768 or depth>8 or type(a)~=type(b) then return false end
    if type(a)~="table" then return a==b end
    if getmetatable(a)~=nil or getmetatable(b)~=nil then return false end
    for key,value in pairs(a) do
        if not sameInput(value,rawget(b,key),budget,depth+1) then return false end
    end
    for key in pairs(b) do if rawget(a,key)==nil then return false end end
    return true
end
local function eligibilityOwner(e)
    return getmetatable(DB)==nil and MCR.Database==DB and MCR.QuestieRecords==records and MCR.QuestieKeys==keys
        and type(records)=="table" and getmetatable(records)==nil and DB.CanOffer==nativeCanOffer
        and (not e or e.records==records and e.band==bit.band
            and sameInput(e.input.keys,keys,{n=0},0)
            and sameInput(e.input.specializations,MCR.QuestSpecializations,{n=0},0))
end
-- Native history is a flat numeric-ID/boolean map. Build the public copy and
-- private immutable proof in the same pass, without recursive per-ID calls.
local function completionSnapshot(source,proof)
    if not proof or type(source)~="table" or getmetatable(source)~=nil then return copy(source) end
    local previous=retainedEligibility and retainedEligibility.completed
    if type(previous)~="table" or getmetatable(previous)~=nil then previous=nil end
    local published,frozen={},not previous and {} or nil;local count=0
    local valid,equal=true,previous~=nil
    for id,value in pairs(source) do
        published[id]=value
        count=count+1
        if valid then
            if count>32768 or type(id)~="number" or type(value)~="boolean" then valid=false;frozen=nil;equal=false
            elseif frozen then frozen[id]=value
            elseif equal and rawget(previous,id)~=value then equal=false end
        end
    end
    if not valid then return published,nil,count end
    if previous then
        if equal and count==retainedEligibility.completedCount then frozen=previous
        else frozen=copy(published) end
    end
    return published,frozen,count
end
local function sameCompleted(e,work)
    -- completionSnapshot checked every key/value and the exact cardinality.
    return e.completed==work.completedProof and e.completedCount==work.completedCount
end
-- Current-job proofs only: no decoded location or native partial work survives
-- cancellation. Plain string/nil headers permit raw, bounded final validation.
local function nativeProof(index)
    if type(index)~="table"or getmetatable(index)~=nil then return end
    return {index=index,entries={},count=0}
end
local function rememberNative(proof,id,native,include)
    if not proof then return end
    proof.visited=(proof.visited or 0)+1
    if proof.visited>16384 or type(id)~="number"or type(native)~="table"or getmetatable(native)~=nil then return end
    local wire=rawget(native,2)
    if wire~=nil and type(wire)~="string"then return end
    if include==false then return proof end
    local entries=proof.entries;local offset=proof.count*3
    entries[offset+1]=id;entries[offset+2]=native;entries[offset+3]=wire or false
    proof.count=proof.count+1;return proof
end
local function nativeUnchanged(proof)
    local index=proof.index
    if getmetatable(index)~=nil then return false end
    local entries=proof.entries
    for offset=1,proof.count*3,3 do
        local native=entries[offset+1]
        local wire=rawget(native,2);local expected=entries[offset+2]
        if rawget(index,entries[offset])~=native or getmetatable(native)~=nil
            or(expected==false and wire~=nil or expected~=false and wire~=expected)then return false end
    end
    local count,visited=0,0
    for id in pairs(index)do
        visited=visited+1;if visited>16384 then return false end
        if not proof.eligible or id>0 and records[id]and proof.eligible[id]then
            count=count+1;if count>proof.count then return false end
        end
    end
    return count==proof.count
end
local function mappedUnchanged(live,staged,source,replacement,encoded)
    if type(live)~="table"or getmetatable(live)~=nil then return false end
    local count=0
    for key,native in pairs(live)do
        if type(key)~="number"then return false end
        local id=encoded and(key+3)/2-7 or key
        local expected=rawget(source,id)==native and rawget(replacement,id)or native
        if rawget(staged,key)~=expected then return false end
        count=count+1;if count>16384 then return false end
    end
    local stagedCount=0;for _ in pairs(staged)do stagedCount=stagedCount+1;if stagedCount>count then return false end end
    return count==stagedCount
end
local function eligibilityWorker(work)
    if not eligibilityOwner() or not work.completedProof then retainedEligibility=nil;return end
    local input={completionReady=work.completionReady,accepted=work.accepted,
        context=work.context,keys=keys,specializations=MCR.QuestSpecializations}
    local e=retainedEligibility
    if e and eligibilityOwner(e) and sameCompleted(e,work) and sameInput(e.input,input,{n=0},0) then return e end
    local frozen,ok=inputCopy(input,{n=work.completedCount+1},0)
    if not ok then retainedEligibility=nil;return end
    e={input=frozen,completed=work.completedProof,completedCount=work.completedCount,
        records=records,band=bit.band,offerable={},available={}}
    retainedEligibility=e
    -- This closure captures no native index, current main job or location task.
    e.thread=coroutine.create(function()
        for id in pairs(records) do
            if work:CanOffer(id) then
                e.offerable[id]=true
                if work.completionReady and not work.completed[id] and not work.accepted[id] then e.available[id]=true end
            end
            coroutine.yield()
        end
        e.done=true
    end)
    return e
end

--- Capture native API state once; no native queries are repeated per quest.
function DB:StartRefresh()
    if not Nx.Que.ITQ then return end
    local zone=self:GetPlayerZone()
    local locations=zone~=self.lastZone or self.phaseChanged or self.dirtyLocations
    local dirty=self.dirtyGivers or locations
    local requirements=self.dirtyGivers or self.phaseChanged or not self.offerable
    self.refreshDue=nil
    if not dirty then return end
    local completed,completedProof,completedCount=completionSnapshot(self.pendingCompleted or self.completed,
        requirements and eligibilityOwner())
    local work=setmetatable({completed=completed,completedProof=completedProof,completedCount=completedCount,
        completionReady=self.pendingCompletionReady or self.completionReady,
        bound=self.bound,locationContext={zone=zone},accepted={},metrics=self.metrics}, {__index=self})
    local map=Nx.Map.GeM and Nx.Map:GeM(1)
    if map then work.locationContext.map={RMI=map.RMI,PlX=map.PlX,PlY=map.PlY} end
    if requirements then work:ReadPlayerContext();work:ReadAccepted()
    else work.context=self.context;work.accepted=self.accepted end
    if not self.itemCounts then
        self.itemCounts={}
        for id in pairs(self.watchedItems) do self.itemCounts[id]=GetItemCount(id,false) end
    end
    if requirements then
        work.context.items=copy(self.itemCounts);work.context.spells={}
        for id in pairs(self.watchedSpells or {}) do
            work.context.spells[id]=(IsSpellKnown and IsSpellKnown(id) or IsPlayerSpell and IsPlayerSpell(id)) and true or false
        end
    end
    local generation=self.generation or 0
    local job={generation=generation,work=work,zone=zone,native={},itq={},que1={},groups={},locations=locations}
    if locations then
        job.nativeProof=nativeProof(self.native);job.inputITQ=Nx.Que.ITQ;job.inputQue1=Nx.Que1
        if type(job.inputITQ)~="table"or getmetatable(job.inputITQ)~=nil
            or type(job.inputQue1)~="table"or getmetatable(job.inputQue1)~=nil then job.nativeProof=nil end
    end
    if not locations then job.native=self.native;job.itq=Nx.Que.ITQ;job.que1=Nx.Que1 end
    job.offerable=requirements and {} or self.offerable
    job.available=requirements and {} or self.available
    if requirements then
        job.eligibility=eligibilityWorker(work)
        if job.eligibility then job.offerable=job.eligibility.offerable;job.available=job.eligibility.available end
    end
    self.job=job;self.state="loading"
    job.thread=coroutine.create(function()
        -- Construct complete replacement indexes off to the side. Legacy CuQ
        -- references are rebound at the atomic commit, never half-updated.
        if locations then for id,native in pairs(self.native) do
            job.nativeProof=rememberNative(job.nativeProof,id,native)
            if locations and Nx.Que.ITQ[id]==native and records[id] then
                local staged=copy(native);work:UpdateRecord(id,staged);job.native[id]=staged
            else job.native[id]=native end
            coroutine.yield()
        end
        for id,native in pairs(Nx.Que.ITQ) do
            job.itq[id]=self.native[id]==native and job.native[id] or native
            coroutine.yield()
        end
        local encodedCount=0
        for key,native in pairs(Nx.Que1) do
            encodedCount=encodedCount+1;if encodedCount>16384 then job.nativeProof=nil end
            local id=(key+3)/2-7
            job.que1[key]=self.native[id]==native and job.native[id] or native
            coroutine.yield()
        end end
        job.locationsDone=true
        if job.eligibility then
            while not job.eligibility.done do coroutine.yield() end
        elseif requirements then for id in pairs(records) do
            if work:CanOffer(id) then
                job.offerable[id]=true
                if work.completionReady and not work.completed[id] and not work.accepted[id] then job.available[id]=true end
            end
            coroutine.yield()
        end end
        local proof=nativeProof(job.itq)
        if type(records)~="table"or getmetatable(records)~=nil or getmetatable(job.offerable)~=nil
            or locations and not job.nativeProof then proof=nil end
        if proof then proof.eligible=job.offerable end
        local quest=Nx.Que;local fixes=MCR.Fixes
        local gop,uno,ulpo,ulpr,ulr=quest.GOP,quest.UnO,quest.ULPO,quest.ULPR,quest.ULR
        local finite=fixes and fixes.IsFinite;local skipped=0
        for id,native in pairs(job.itq) do
            local eligible=id>0 and records[id] and job.offerable[id]
            -- Ineligible members contribute no decoded output. Count/admit
            -- every input, but retain headers only for actual GOP calls.
            proof=rememberNative(proof,id,native,eligible and true or false);job.giverProof=proof
            if eligible then
                local name,z,x,y=Nx.Que:GOP(native,native[2])
                if z and x and y then
                    local group=job.groups[z] or {};job.groups[z]=group
                    local key=string.format("%s=%.2f:%.2f",name,x,y)
                    group[key]=(group[key] or "")..string.format("%4x",id)
                end
                skipped=0;coroutine.yield()
            else
                -- Every original condition is still evaluated, in pairs order.
                -- Eligible rows retain their original GOP call and yield.
                skipped=skipped+1
                if not proof or skipped>=32 then skipped=0;coroutine.yield()end
            end
        end
        if proof then
            -- Do not yield between validation and atomic publication: public
            -- native indexes may change at any cooperative scheduling boundary.
            local current=quest==Nx.Que and gop==quest.GOP and uno==quest.UnO and ulpo==quest.ULPO
                and ulpr==quest.ULPR and ulr==quest.ULR and fixes==MCR.Fixes and finite==(fixes and fixes.IsFinite)
                and nativeUnchanged(proof)
            if locations then
                current=current and self.native==job.nativeProof.index and nativeUnchanged(job.nativeProof)
                    and Nx.Que.ITQ==job.inputITQ and Nx.Que1==job.inputQue1
                    and mappedUnchanged(Nx.Que.ITQ,job.itq,self.native,job.native)
                    and mappedUnchanged(Nx.Que1,job.que1,self.native,job.native,true)
            else current=current and Nx.Que.ITQ==job.itq and Nx.Que1==job.que1 and self.native==job.native end
            if not current then scheduleNative(self,0,locations and"locations"or"requirements");return end
        end
    end)
end

--- Bounded work even when debugprofilestop is unavailable; no catch-up loop.
function DB:StepRefresh()
    local job=self.job;if not job then return end
    if job.generation~=(self.generation or 0) then self.job=nil;return end
    if job.eligibility and not eligibilityOwner(job.eligibility) then
        retainedEligibility=nil;self:ScheduleRefresh(0);return
    end
    local started=debugprofilestop and debugprofilestop()
    for _=1,512 do
        local e=job.eligibility
        local eligibility=e and not e.done and (job.locationsDone or not job.eligibilityTurn)
        local thread=eligibility and e.thread or job.thread
        job.eligibilityTurn=eligibility and true or false
        local ok,err=coroutine.resume(thread)
        if not ok then
            if self.job==job then
                retainedEligibility=nil
                self.job=nil;self.state="error";self.lastError=tostring(err)
            end
            if geterrorhandler then geterrorhandler()(err) end
            return
        end
        if eligibility and coroutine.status(thread)=="dead" then e.thread=nil end
        if self.job~=job then return end
        if job.generation~=(self.generation or 0)then self.job=nil;return end
        if coroutine.status(job.thread)=="dead" then
            if job.generation~=(self.generation or 0) then self.job=nil;return end
            self.native=job.native;Nx.Que.ITQ=job.itq;Nx.Que1=job.que1
            for _,cur in pairs(Nx.Que.CuQ or {}) do
                if cur.QId and job.itq[cur.QId] then cur.Q=job.itq[cur.QId] end
            end
            self.completed=job.work.completed;self.completionReady=job.work.completionReady
            self.context=job.work.context;self.accepted=job.work.accepted
            self.offerable=job.offerable;self.available=job.available
            self.pendingCompleted=nil;self.pendingCompletionReady=nil
            Nx.Que.QGi=job.groups
            self.revision=(self.revision or 0)+1
            self.availableEpoch=self.availabilityEpoch or 0
            publishAvailabilityInput(self)
            self.metrics.giverRebuilds=self.metrics.giverRebuilds+1
            self.lastZone=job.zone;self.phaseChanged=nil;self.dirtyLocations=nil;self.dirtyGivers=nil
            self.job=nil;self.state="ready";self.lastError=nil
            if MCR.CharacterBridge then MCR.CharacterBridge:InvalidateQuests(true) end
            if Nx.Que.Map and Nx.Que.Map.Gui then Nx.Que.Map.Gui:UMI1() end
            return
        end
        if started and debugprofilestop()-started>=1 then break end
    end
end

--- Coalesces events without moving an already scheduled refresh into the future.
function DB:ScheduleRefresh(delay, domain)
    local native=scheduleScope==self and self==DB and self.ScheduleRefresh==nativeScheduleFunction
    scheduleScope=nil
    if not native then retainedEligibility=nil end
    self.generation=(self.generation or 0)+1
    if domain~="zone" then self.availabilityEpoch=(self.availabilityEpoch or 0)+1 end
    if domain=="locations" then self.dirtyLocations=true
    elseif domain~="zone" then self.dirtyGivers=true end
    self.job=nil
    local due=GetTime()+(delay or .25)
    if not self.refreshDue or due<self.refreshDue then self.refreshDue=due end
    if frame then frame:Show() end
end
nativeScheduleFunction=DB.ScheduleRefresh

--- Ignores ordinary objective counter changes when the accepted quest set is unchanged.
function DB:QuestLogChanged()
    if not GetNumQuestLogEntries or not GetQuestLogTitle then scheduleNative(self);return end
    local signature={}
    for index=1,GetNumQuestLogEntries() do
        local title,_,_,_,header,_,complete,_,id=GetQuestLogTitle(index)
        if not header then
            if not id and Nx.Que.GLIL then id=Nx.Que:GLIL(index) end
            signature[#signature+1]=tostring(id or title)..":"..tostring(complete or 0)
        end
    end
    table.sort(signature)
    signature=table.concat(signature,"|")
    if signature~=self.logSignature then self.logSignature=signature;scheduleNative(self,nil,"accepted") end
end

--- Refreshes item-conditioned availability only when a relevant bag count changes.
function DB:BagChanged()
    -- BAG_UPDATE is emitted once per changed bag. Keep the first deadline.
    if not self.bagDue then self.bagDue=GetTime()+.25 end
    if frame then frame:Show() end
end
function DB:ScanBags()
    local changed=false
    self.itemCounts=self.itemCounts or {}
    for id in pairs(self.watchedItems) do
        local count=GetItemCount(id,false)
        if count~=self.itemCounts[id] then self.itemCounts[id]=count;changed=true end
    end
    if changed then scheduleNative(self,0,"requirements") end
end

--- Unrelated spellbook notifications must not rescan the whole quest catalog.
function DB:SpellsChanged(initialize)
    self.knownRequirements=self.knownRequirements or {}
    local changed=false
    for id in pairs(self.watchedSpells or {}) do
        local known=(IsSpellKnown and IsSpellKnown(id) or IsPlayerSpell and IsPlayerSpell(id)) and true or false
        if self.knownRequirements[id]~=known then self.knownRequirements[id]=known;changed=true end
    end
    if changed and not initialize then scheduleNative(self) end
end

--- Refreshes selected zones and native pin/route caches outside the render loop.
function DB:RefreshLocations()
    scheduleNative(self,0,"zone")
end

--- Completion is published with the corresponding records and giver groups.
function DB:ReadCompleted()
    local completed={};GetQuestsCompleted(completed)
    self.pendingCompleted={}
    for id,value in pairs(completed) do self.pendingCompleted[id]=value and true or nil end
    self.pendingCompletionReady=true
    local phase=not self.completionReady or self.pendingCompleted[12685]~=self.completed[12685]
    if phase then self.phaseChanged=true end
    scheduleNative(self,0,phase and "locations" or "requirements")
end
function DB:SetCompleted(id,value)
    self.pendingCompleted=self.pendingCompleted or copy(self.completed)
    self.pendingCompleted[id]=value and true or nil
    if id==12685 then self.phaseChanged=true end
    scheduleNative(self,nil,id==12685 and "locations" or "requirements")
end

frame = CreateFrame("Frame");DB.frame=frame;frame:Hide()
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "QUEST_QUERY_COMPLETE", "ZONE_CHANGED_NEW_AREA",
    "ZONE_CHANGED", "QUEST_LOG_UPDATE", "PLAYER_LEVEL_UP", "BAG_UPDATE", "UPDATE_FACTION", "SKILL_LINES_CHANGED", "SPELLS_CHANGED"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function(_, event)
    if event == "QUEST_QUERY_COMPLETE" then
        if MCR.ready then DB:ReadCompleted() else DB.completedDue=true;frame:Show() end
    elseif event == "PLAYER_ENTERING_WORLD" then
        DB.queryDue = GetTime() + 2
        frame:Show()
    elseif event=="QUEST_LOG_UPDATE" then DB:QuestLogChanged()
    elseif event=="BAG_UPDATE" then DB:BagChanged()
    elseif event=="SPELLS_CHANGED" then DB:SpellsChanged()
    elseif event=="ZONE_CHANGED" or event=="ZONE_CHANGED_NEW_AREA" then scheduleNative(DB,nil,"zone")
    else scheduleNative(DB) end
end)
frame:SetScript("OnUpdate", function()
    if not MCR.ready then return end
    if DB.completedDue then DB.completedDue=nil;DB:ReadCompleted() end
    if DB.queryDue and GetTime() >= DB.queryDue then
        DB.queryDue = nil; QueryQuestsCompleted()
    end
    if DB.bagDue and GetTime()>=DB.bagDue then DB.bagDue=nil;DB:ScanBags() end
    if DB.refreshDue and GetTime()>=DB.refreshDue then DB:StartRefresh() end
    DB:StepRefresh()
    if not DB.queryDue and not DB.refreshDue and not DB.bagDue and not DB.job then frame:Hide() end
end)
