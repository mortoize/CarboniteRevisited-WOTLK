local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local D={guild={},guildByKey={},raid={},raidByKey={},groups={},drafts={}};MCR.SocialData=D
-- UIDropDownMenu_Initialize invokes its builder during widget creation, even
-- before the first roster event or when Guild is the first Social page opened.
for group=1,8 do D.groups[group]={} end
local function combat() return InCombatLockdown and InCombatLockdown() end
local function can(name) return type(_G[name])=='function' and _G[name]() and true or false end
function D:Message(text) self.message=text;if self.changed then self:changed() end end
function D:GuildIdentity()
    local name=GetGuildInfo and GetGuildInfo('player')
    return name and ((GetRealmName() or '')..'/'..name)
end
function D:Permissions()
    return {motd=can('CanEditMOTD'),info=can('CanEditGuildInfo'),public=can('CanEditPublicNote'),officer=can('CanEditOfficerNote'),viewOfficer=can('CanViewOfficerNote')}
end
function D:ReadGuild()
    self.guildRevision=(self.guildRevision or 0)+1;self.guildListCache=nil
    local identity=self:GuildIdentity()
    if identity~=self.guildIdentity then
        self.drafts={};self.pendingGuild=nil;self.pendingRank=nil;self.guildIdentity=identity;self.selectedGuild=nil
        self.info=nil;self.infoReady=false;self.infoRequestedAt=nil
        self.guildLog=nil;self.logReady=false;self.logRequestedAt=nil;self.logIdentity=nil
    end
    self.guild={};self.guildByKey={}
    self.permissions=self:Permissions()
    if not self.permissions.viewOfficer then
        for id,draft in pairs(self.drafts) do if draft.kind=='officer' then self.drafts[id]=nil end end
        if self.pendingGuild and self.pendingGuild.kind=='officer' then self.pendingGuild=nil end
    end
    self.motd=identity and GetGuildRosterMOTD and GetGuildRosterMOTD() or ''
    local info=identity and GetGuildInfoText and GetGuildInfoText()
    self.infoReady=type(info)=='string'
    if self.infoReady then self.info=info;self.infoRequestedAt=nil end
    if not identity then return end
    for index=1,GetNumGuildMembers() do
        local name,rank,rankIndex,level,class,zone,note,officer,online,status,file=GetGuildRosterInfo(index)
        if name then
            local key=identity..'\031'..name
            local p={key=key,index=index,name=name,rank=rank or '',rankIndex=rankIndex or 99,level=level or 0,
                class=file or class,className=class,zone=zone or '',note=note or '',online=online,status=status}
            if self.permissions.viewOfficer then p.officer=officer or '' end
            if not online and GetGuildRosterLastOnline then
                local years,months,days,hours=GetGuildRosterLastOnline(index)
                if years then p.last=string.format('%dy %dm %dd %dh',years,months or 0,days or 0,hours or 0) end
            end
            self.guild[#self.guild+1]=p;self.guildByKey[key]=p
        end
    end
    if self.pendingGuild and self.pendingGuild.identity==identity then
        local pending=self.pendingGuild
        local actual=self:Value(pending.kind,pending.key)
        if actual==pending.value then
            self.drafts[pending.draftKey]=nil;self.pendingGuild=nil;self.message='Saved: '..pending.label
        elseif GetTime()-pending.at>8 then
            self.pendingGuild=nil;self.message='No server confirmation. Refresh before retrying.'
        end
    end
    self:ObserveRank()
end
function D:RankText(en,hu)
    local settings=MCR.Settings and MCR:Settings();return settings and settings.helpLanguage~='en'and hu or en
end
function D:RankNames()
    local names={};for i=1,(GuildControlGetNumRanks and GuildControlGetNumRanks()or 0)do names[i]=GuildControlGetRankName(i)or ''end
    return names,table.concat(names,'\031')
end
function D:CanSetRank(key,target)
    local p=self.guildByKey[key];local _,_,own=GetGuildInfo('player');local names=self:RankNames()
    if not p or type(own)~='number'or type(target)~='number'or target%1~=0 or target<1 or target>=#names or target<=own or p.rankIndex<=own then return false end
    if p.name:match('^[^%-]+'):lower()==tostring(UnitName('player')or ''):lower()then return false end
    if target<p.rankIndex then return can('CanGuildPromote')and p.rankIndex>1 and p.rankIndex>own+1 end
    if target>p.rankIndex then return can('CanGuildDemote')and p.rankIndex>=1 and p.rankIndex<#names-1 end
    return false
end
function D:RankTargets(key)
    local list={};local names=self:RankNames()
    for i=1,#names-1 do if self:CanSetRank(key,i)then list[#list+1]={value=i,text=names[i+1]}end end
    return list
end
function D:StopRank(message)
    self.pendingRank=nil;self.rankMessage=message or self:RankText('Rank change stopped. Last confirmed rank retained.','Rangváltás megállítva. Az utolsó igazolt rang megmaradt.');self.message=self.rankMessage
end
function D:ObserveRank()
    local op=self.pendingRank;if not op then return end
    local p=self.guildByKey[op.key];local _,_,own=GetGuildInfo('player');local _,signature=self:RankNames()
    if self.guildIdentity~=op.identity or not p or own~=op.actorRank or signature~=op.ranks then self:StopRank(self:RankText('Guild, member or rank definitions changed.','A guild, a tag vagy a rangok megváltoztak.'));return end
    if op.waiting and p.rankIndex==op.expected then
        op.confirmed=op.confirmed+1;op.current=p.rankIndex;op.waiting=nil;op.nextAt=GetTime()+.4
        self.rankMessage=p.rank..self:RankText(' confirmed: ',' visszaigazolva: ')..op.confirmed..' / '..op.total
        if p.rankIndex==op.target then self.pendingRank=nil;self.rankMessage=self:RankText('Rank confirmed: ','Rang visszaigazolva: ')..p.rank end
        self.message=self.rankMessage
    elseif p.rankIndex~=op.current then self:StopRank(self:RankText('Unexpected rank change. Refresh before retrying.','Váratlan rangváltozás. Új próbálkozás előtt frissíts.'))end
end
function D:RankTick()
    local op=self.pendingRank;if not op then return end
    if combat()then self:StopRank(self:RankText('Rank change stopped in combat.','A rangváltás harc miatt megállt.'));return end
    if self:GuildIdentity()~=op.identity then self:StopRank();return end
    if op.waiting then
        if GetTime()-op.sentAt>8 then self:StopRank(self:RankText('No rank confirmation. Refresh before retrying.','Nincs rang-visszaigazolás. Új próbálkozás előtt frissíts.'))end
        return
    end
    if GetTime()<(op.nextAt or 0)then return end
    self:ReadGuild();if self.pendingRank~=op then return end
    if not self:CanSetRank(op.key,op.target)then self:StopRank(self:RankText('Rank permission changed.','A rangmódosítási jog megváltozott.'));return end
    local p=self.guildByKey[op.key];local direction=op.target<p.rankIndex and -1 or 1
    op.expected=p.rankIndex+direction;op.sentAt=GetTime();op.waiting=true
    local fn=direction<0 and GuildPromote or GuildDemote
    local ok,err=pcall(fn,p.name)
    if not ok then self:StopRank(tostring(err));return end
    self.rankMessage=self:RankText('Waiting for rank confirmation: ','Rang-visszaigazolásra vár: ')..p.name..' ('..op.confirmed..' / '..op.total..')';self.message=self.rankMessage
end
function D:SetTargetRank(key,target)
    if self.pendingRank or self.pendingGuild or combat()then return false,self:RankText('Finish the pending operation outside combat.','Előbb fejezd be a függő műveletet, harcon kívül.')end
    self:ReadGuild();if not self:CanSetRank(key,target)then return false,self:RankText('This target rank is not permitted.','Ez a célrang nem engedélyezett.')end
    local p=self.guildByKey[key];local _,_,own=GetGuildInfo('player');local _,signature=self:RankNames()
    self.pendingRank={identity=self.guildIdentity,key=key,target=target,current=p.rankIndex,actorRank=own,ranks=signature,total=math.abs(p.rankIndex-target),confirmed=0}
    self:RankTick();return self.pendingRank~=nil or self.guildByKey[key].rankIndex==target
end
function D:GuildList(query,offline,sortKey,descending)
    query=(query or ''):lower()
    local key=table.concat({query,tostring(offline),tostring(sortKey),tostring(descending),tostring(self.guildRevision)},'|')
    if self.guildListCache and self.guildListCache.key==key then return self.guildListCache.rows end
    local list={}
    for _,p in ipairs(self.guild) do
        local text=(p.name..' '..(p.className or '')..' '..(p.class or '')..' '..p.rank..' '..(p.zone or '')):lower()
        if (offline or p.online) and (query=='' or text:find(query,1,true)) then list[#list+1]=p end
    end
    table.sort(list,function(a,b)
        local av,bv
        if sortKey=='rank' then av,bv=a.rankIndex,b.rankIndex
        elseif sortKey=='online' then av,bv=a.online and 0 or 1,b.online and 0 or 1
        else av,bv=a[sortKey or 'name'] or '',b[sortKey or 'name'] or '' end
        if av==bv then av,bv=a.name,b.name end
        if descending then return av>bv end
        return av<bv
    end)
    self.guildListCache={key=key,rows=list}
    return list
end
function D:Value(kind,key)
    if kind=='motd' then return self.motd or '' end
    if kind=='info' then return self.info or '' end
    local p=self.guildByKey[key]
    if p then return kind=='public' and p.note or p.officer end
end
function D:GuildField(kind) return kind=='motd' or kind=='info' end
function D:TextLimit(kind) return kind=='info' and 500 or kind=='motd' and 128 or 31 end
function D:DraftKey(kind,key) return self:GuildField(kind) and kind or kind..':'..(key or '') end
function D:Allowed(kind)
    local rights=self:Permissions()
    return self:GuildIdentity()~=nil and rights[kind] and (kind~='officer' or rights.viewOfficer) and (kind~='info' or self.infoReady)
end
function D:RequestInfo()
    self:ReadGuild()
    if not self.guildIdentity then return end
    if not self.infoReady then self.infoRequestedAt=GetTime() end
    if GuildRoster then GuildRoster() end
end
function D:RequestGuildLog()
    if self:GuildIdentity()~=self.guildIdentity then self:ReadGuild() end
    if not self.guildIdentity then return end
    if self.logRequestedAt and GetTime()-self.logRequestedAt<8 then return end
    self.logIdentity=self.guildIdentity;self.logRequestedAt=GetTime()
    if QueryGuildEventLog then QueryGuildEventLog() end
end
function D:ReadGuildLog()
    if not self.logIdentity or self.logIdentity~=self:GuildIdentity() or self.logIdentity~=self.guildIdentity then return end
    local rows={}
    for index=GetNumGuildEvents(),1,-1 do
        local kind,player,target,rank,years,months,days,hours=GetGuildEventInfo(index)
        local templates={invite=GUILDEVENT_TYPE_INVITE,join=GUILDEVENT_TYPE_JOIN,promote=GUILDEVENT_TYPE_PROMOTE,
            demote=GUILDEVENT_TYPE_DEMOTE,remove=GUILDEVENT_TYPE_REMOVE,quit=GUILDEVENT_TYPE_QUIT}
        local template=templates[kind];local message
        if template then message=string.format(template,player or UNKNOWN or '?',target or UNKNOWN or '?',rank or UNKNOWN or '?')
        else message=table.concat({kind or 'Unknown event',player or '',target or '',rank or ''},' / ') end
        local ago=RecentTimeDate and RecentTimeDate(years or 0,months or 0,days or 0,hours or 0)
            or string.format('%dy %dm %dd %dh',years or 0,months or 0,days or 0,hours or 0)
        rows[#rows+1]={message=message,ago=ago}
    end
    self.guildLog=rows;self.logReady=true;self.logRequestedAt=nil
end
function D:BeginEdit(kind,key)
    if not self:Allowed(kind) then return false end
    local value=self:Value(kind,key)
    if value==nil then return false end
    local id=self:DraftKey(kind,key)
    self.drafts[id]=self.drafts[id] or {kind=kind,key=key,identity=self.guildIdentity,base=value,value=value}
    return self.drafts[id]
end
function D:CancelEdit(kind,key)
    local id=self:DraftKey(kind,key)
    if self.pendingGuild and self.pendingGuild.draftKey==id then return end
    self.drafts[id]=nil
end
function D:CommitEdit(kind,key)
    local id=self:DraftKey(kind,key);local draft=self.drafts[id]
    if not draft or self.pendingGuild then return false,'A save is already pending.' end
    self:ReadGuild() -- Resolve the native index again after sorting/roster changes.
    if draft.identity~=self.guildIdentity or not self:Allowed(kind) then return false,'Guild or permissions changed.' end
    if not self:GuildField(kind) and not self.guildByKey[key] then return false,'Member is no longer in this guild.' end
    if self:Value(kind,key)~=draft.base then return false,'Changed on the server. Cancel and reload before editing.' end
    local _,letters=draft.value:gsub('[^\128-\191]','')
    if letters>self:TextLimit(kind) or kind~='info' and draft.value:find('[\r\n]') then return false,'Text exceeds the native limit.' end
    if draft.value==draft.base then self.drafts[id]=nil;return true end
    local label=kind=='motd' and 'Guild MotD' or kind=='info' and 'Guild Info' or (kind=='public' and 'Public Note' or 'Officer Note')..' / '..self.guildByKey[key].name
    self.pendingGuild={draftKey=id,kind=kind,key=key,value=draft.value,identity=self.guildIdentity,label=label,at=GetTime()}
    local ok,err
    if kind=='motd' then ok,err=pcall(GuildSetMOTD,draft.value)
    elseif kind=='info' then ok,err=pcall(SetGuildInfoText,draft.value)
    elseif kind=='public' then ok,err=pcall(GuildRosterSetPublicNote,self.guildByKey[key].index,draft.value)
    else ok,err=pcall(GuildRosterSetOfficerNote,self.guildByKey[key].index,draft.value) end
    if not ok then self.pendingGuild=nil;return false,tostring(err) end
    self.message='Waiting for server: '..label
    return true
end
function D:ReadRaid()
    self.raid={};self.raidByKey={};self.groups={}
    for i=1,8 do self.groups[i]={} end
    for index=1,GetNumRaidMembers() do
        local name,rank,group,level,class,file,zone,online,dead,role=GetRaidRosterInfo(index)
        if name and group and group>=1 and group<=8 then
            local key=UnitGUID and UnitGUID('raid'..index) or name
            local p={key=key,name=name,index=index,group=group,rank=rank or 0,level=level,className=class,class=file,
                zone=zone,online=online,role=role,dead=dead}
            self.raid[#self.raid+1]=p;self.raidByKey[key]=p;self.groups[group][#self.groups[group]+1]=p
        end
    end
    if self.pendingRaid then
        local pending=self.pendingRaid;local a=self.raidByKey[pending.source];local b=pending.other and self.raidByKey[pending.other]
        if a and a.group==pending.target and (not pending.other or b and b.group==pending.old) then
            self.pendingRaid=nil;self.message='Raid roster confirmed.'
        elseif GetTime()-pending.at>8 or not a or pending.other and not b then
            self.pendingRaid=nil;self.message='Raid changed or was not confirmed. Check the current roster.'
        end
    end
end
function D:CanEditRaid() return can('IsRaidLeader') or can('IsRaidOfficer') end
function D:MoveRaid(sourceKey,target,otherKey)
    if combat() then return false,'Raid editing is available outside combat.' end
    if self.pendingRaid then return false,'Waiting for the previous raid change.' end
    self:ReadRaid()
    if not self:CanEditRaid() then return false,'Raid leader or assistant required.' end
    local source=self.raidByKey[sourceKey];local other=otherKey and self.raidByKey[otherKey]
    if not source or type(target)~='number' or target%1~=0 or target<1 or target>8 or source.group==target then return false,'Invalid group selection.' end
    if otherKey and (not other or other.group~=target or other.key==source.key) then return false,'Swap target changed.' end
    if not other and #self.groups[target]>=5 then return false,'Group is full. Select a player to swap.' end
    self.pendingRaid={source=sourceKey,other=otherKey,target=target,old=source.group,at=GetTime()}
    local ok,err
    if other then ok,err=pcall(SwapRaidSubgroup,source.index,other.index)
    else ok,err=pcall(SetRaidSubgroup,source.index,target) end
    if not ok then self.pendingRaid=nil;return false,tostring(err) end
    self.message='Waiting for raid roster confirmation.'
    return true
end
function D:ConvertParty()
    if combat() or not can('IsPartyLeader') or GetNumRaidMembers()>0 or GetNumPartyMembers()<1
        or UnitLevel('player')<10 or can('HasLFGRestrictions') then return false,'This party cannot be converted.' end
    ConvertToRaid();self.message='Waiting for raid conversion.';return true
end
