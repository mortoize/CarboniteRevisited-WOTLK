-- Read-only character-view facts and explicit, player-only native quest navigation.
local M=MortoizeCarboniteRevisited
if not M or M.blocked then return end
local B={apiVersion=1};M.CharacterBridge=B
function B:QuestName(id)
    local row=M.QuestieRecords and M.QuestieRecords[tonumber(id)]
    return row and row.r and row.r[M.QuestieKeys.name]
end
function B:QuestLogIndex()
    local index={}
    for i=1,(GetNumQuestLogEntries and GetNumQuestLogEntries()or 0)do
        local _,_,_,_,header,_,_,_,id=GetQuestLogTitle(i)
        if not header and id then index[id]=i end
    end
    return index
end
function B:QuestTarget(id,logIndex)
    id=tonumber(id);local db=M.Database;local q=Nx and Nx.Que
    if not id or not M.ready or not db or not q then return nil,'unavailable'end
    local log=(logIndex or self:QuestLogIndex())[id]
    if not log and not db:CanOffer(id,true)then return nil,'requirements'end
    if log then db:BindLogQuest(id,log)end
    local native=db.native and db.native[id];if not native then return nil,'quest'end
    local objective=0
    if log and GetNumQuestLeaderBoards and GetQuestLogLeaderBoard then
        for i=1,GetNumQuestLeaderBoards(log)do local _,_,done=GetQuestLogLeaderBoard(i,log);if not done then objective=i;break end end
    end
    local wire=objective>0 and native[objective+3]or native[log and 3 or 2]
    if not wire then return nil,'location'end
    local _,zone=q:UnO(wire);local mapID=zone and Nx.Map and Nx.Map.NTMI and Nx.Map.NTMI[zone]
    if not mapID then return nil,'location'end
    return {id=id,objective=objective,log=log,mapID=mapID,zone=Nx.Map.MWI[mapID]and Nx.Map.MWI[mapID].Nam,native=native}
end
function B:NavigateQuest(id)
    if InCombatLockdown and InCombatLockdown()then return false,'combat'end
    local target,why=self:QuestTarget(id);if not target then return false,why end
    local q=Nx.Que;if not q.ITQ or not q.Tra1 or type(q.TOM)~='function'then return false,'unavailable'end
    local previous,tracking=q.ITQ[target.id],q.Tra1[target.id];q.ITQ[target.id]=target.native
    q.Tra1[target.id]=bit.bor(tracking or 0,bit.lshift(1,target.objective))
    local ok=pcall(q.TOM,q,target.id,target.objective,target.log~=nil,true)
    if not ok then q.ITQ[target.id]=previous;q.Tra1[target.id]=tracking;return false,'navigation'end
    return true,target
end
function B:AvailableQuests()
    local db=M.Database;if not M.ready or not db or not db.completionReady then return nil,'history'end
    local revision=self.availableRevision or 0
    local generation=db.revision
    if self.availableCache and self.availableCache.revision==revision and self.availableCache.generation==generation and self.availableCache.database==db then return self.availableCache.rows end
    local snapshot=setmetatable({context=db.context,accepted=db.accepted,completed=db.completed,
        completionReady=db.completionReady},{__index=db})
    local availability=db.available
    local rows={};local count=0
    for id,row in pairs(M.QuestieRecords or {})do
        local available
        if availability then available=availability[id]and not(snapshot.accepted and snapshot.accepted[id])
        else available=snapshot:CanOffer(id,true)end
        if available then rows[#rows+1]={id=id,name=row.r[M.QuestieKeys.name],level=row.r[M.QuestieKeys.questLevel]}end
        count=count+1;if count%64==0 and coroutine.running()then coroutine.yield()end
        if generation~=db.revision or revision~=(self.availableRevision or 0)then return nil,'changed'end
    end
    table.sort(rows,function(a,b)return tostring(a.name)<tostring(b.name)end)
    if revision==(self.availableRevision or 0)and generation==db.revision then self.availableCache={revision=revision,generation=generation,database=db,rows=rows}end
    return rows
end
local changes=CreateFrame('Frame')
function B:RegisterCallback(owner,callback)
    if owner==nil or type(callback)~='function'then return false end
    self.listeners=self.listeners or {};self.listeners[owner]=callback;return true
end
function B:UnregisterCallback(owner)if self.listeners then self.listeners[owner]=nil end end
function B:InvalidateQuests(published)
    self.availableRevision=(self.availableRevision or 0)+1;self.availableCache=nil
    if published then for owner,callback in pairs(self.listeners or {})do
        local ok,err=pcall(callback,owner,M.Database.revision)
        if not ok and geterrorhandler then geterrorhandler()(err)end
    end end
end
for _,event in ipairs({'QUEST_LOG_UPDATE','QUEST_QUERY_COMPLETE','PLAYER_LEVEL_UP','SKILL_LINES_CHANGED','UPDATE_FACTION','SPELLS_CHANGED','BAG_UPDATE','PLAYER_ENTERING_WORLD'})do changes:RegisterEvent(event)end
changes:SetScript('OnEvent',function()B:InvalidateQuests()end)
