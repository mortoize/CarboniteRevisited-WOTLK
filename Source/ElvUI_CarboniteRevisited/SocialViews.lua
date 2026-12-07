local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local S,U,D=MCR.SocialWindow,MCR.UI,MCR.SocialData
local V={query='',offline=false,sort='name',offset=0,target=1,editRaid=true,fields={},guildRows={},raidSlots={},layered={},layerOrder={}}
MCR.SocialViews=V
local function combat() return InCombatLockdown and InCombatLockdown() end
local function layer(frame)
    if not frame or frame==V.root or not frame.SetFrameLevel or frame.IsObjectType and not frame:IsObjectType('Frame') then return end
    if not V.layered[frame] then V.layered[frame]=true;V.layerOrder[#V.layerOrder+1]=frame end
    local parent=frame:GetParent()
    if parent then frame:SetFrameStrata(parent:GetFrameStrata());frame:SetFrameLevel(parent:GetFrameLevel()+(frame.mcrSocialLayer or ((frame==V.infoPane or frame==V.logPane or frame==V.memberPane) and 10 or 1))) end
    if frame.backdrop and frame.backdrop.SetFrameLevel then frame.backdrop:SetFrameLevel(math.max(0,frame:GetFrameLevel()-1)) end
end
local function rect(frame,parent,x,y,w,h)
    frame:ClearAllPoints();frame:SetPoint('TOPLEFT',parent,'TOPLEFT',x,-y);frame:SetWidth(math.max(1,w));frame:SetHeight(math.max(1,h))
    layer(frame)
end
local function enable(button,on) if on then button:Enable() else button:Disable() end end
local function visible(frame,on) if on then frame:Show() else frame:Hide() end end
local color
local function className(record)
    local names={WARRIOR='Warrior',PALADIN='Paladin',HUNTER='Hunter',ROGUE='Rogue',PRIEST='Priest',DEATHKNIGHT='Death Knight',SHAMAN='Shaman',MAGE='Mage',WARLOCK='Warlock',DRUID='Druid'}
    return names[record.class] or record.className or record.class or '?'
end

function V:Page()
    if not Nx:GGO().SocialEnable then return end
    local soc=Nx.Soc
    local tab=soc.OTI and soc.TaS1 and soc.TaS1-soc.OTI
    return tab==2 and 'guild' or tab==4 and 'raid' or nil
end
function V:OwnsNativeGuild()
    -- Passive roster events retain ownership after close. An explicit native
    -- handoff releases it; hiding the Carbonite window alone must not do so.
    return MCR.ready and not self.nativeReleased and Nx:GGO().SocialEnable and self:Page() and Nx.Soc.Win1
end
function V:InstallNativeGuards()
    if self.guildGuard or type(GuildStatus_Update)~='function' then return end
    local native=GuildStatus_Update
    self.guildGuard=function(...)
        if V:OwnsNativeGuild() then
            -- Late ElvUI post-hooks still inspect these hidden native rows.
            for i=1,(GUILDMEMBERS_TO_DISPLAY or 13) do
                local player=_G['GuildFrameButton'..i];if player then player.guildIndex=i end
                local status=_G['GuildFrameGuildStatusButton'..i];if status then status.guildIndex=i end
            end
            V.guildDirty=true;return
        end
        return native(...)
    end
    GuildStatus_Update=self.guildGuard
end
function V:BindTabs()
    local soc=Nx.Soc;local bar=soc.Bar
    if not bar or not bar.Tab1 or not soc.OTI then return end
    self.tabClicks=self.tabClicks or {}
    for _,offset in ipairs({2,4}) do
        local index=soc.OTI+offset;local tab=bar.Tab1[index]
        local frame=tab and tab.But2 and tab.But2.Frm
        if frame then
            local click=self.tabClicks[frame]
            if not click then click=function() bar:Sel1(index,true) end;self.tabClicks[frame]=click end
            if frame:GetScript('OnClick')~=click then frame:SetScript('OnClick',click) end
        end
    end
end
function V:Layer()
    if not self.root then return end
    if combat() then self.dirty=true;return end
    local window=Nx.Soc.Win1.Frm
    self.root:SetFrameStrata(window:GetFrameStrata())
    self.root:SetFrameLevel(window:GetFrameLevel()+30)
    for _,frame in ipairs(self.layerOrder) do layer(frame) end
    if self.guildPager then MCR.Pagination:LayerControls(self.guildPager) end
    if self.logPager then MCR.Pagination:LayerControls(self.logPager) end
    if MCR.ListQuery and MCR.ListQuery.editor and MCR.ListQuery.editor.host==window then MCR.ListQuery:PositionEditor() end
end
function V:Layout()
    if not self.root or combat() then return end
    self:Layer()
    local host=Nx.Soc.FFH;local w,h=math.max(240,host:GetWidth()-8),math.max(240,host:GetHeight()-8)
    rect(self.root,host,4,4,w,h);rect(self.status,self.root,8,h-20,w-16,18)
    rect(self.guild,self.root,0,0,w,h-24);rect(self.raid,self.root,0,0,w,h-24)
    local gh=h-24;local bodyWidth=w-36
    self.rowHeight=math.max(24,(MCR.E.db.general and MCR.E.db.general.fontSize or 11)+9)
    local titleWidth=math.min(150,w*.30)
    rect(self.guildTitle,self.guild,8,7,titleWidth,23)
    rect(self.search,self.guild,titleWidth+16,4,math.max(40,w-titleWidth-144),24)
    rect(self.offlineButton,self.guild,w-120,4,112,24)
    rect(self.memberButton,self.guild,8,35,110,24)
    rect(self.guildInfoButton,self.guild,124,35,110,24);rect(self.guildLogButton,self.guild,240,35,110,24)
    self:LayoutField(self.fields.motd,self.guild,8,70,w-16,76)
    local x=8
    for i,column in ipairs(self.columns) do
        local width=bodyWidth*column[3];rect(self.headings[i],self.guild,x,147,width,23);x=x+width
    end
    self.tableY=173;self.detailY=gh
    self.visibleGuild=math.max(1,math.min(40,math.floor((gh-self.tableY-60)/self.rowHeight)))
    rect(self.scroll,self.guild,8,self.tableY,bodyWidth,self.visibleGuild*self.rowHeight)
    layer(_G.MCRSocialGuildScrollScrollBar)
    for i,row in ipairs(self.guildRows) do
        rect(row,self.guild,8,self.tableY+(i-1)*self.rowHeight,bodyWidth,self.rowHeight-1)
        local cx=4
        for n,column in ipairs(self.columns) do local width=bodyWidth*column[3];rect(row.cols[n],row,cx,0,width-7,self.rowHeight-1);cx=cx+width end
    end
    rect(self.guildCount,self.guild,8,gh-22,w-16,18)
    if self.guildPager then
        rect(self.guildPager.frame,self.guild,8,gh-54,bodyWidth,28)
        MCR.Pagination:LayerControls(self.guildPager)
    end
    self:LayoutMember()
    local rh=gh
    rect(self.raidTitle,self.raid,8,7,w-178,24);rect(self.editButton,self.raid,w-166,4,158,24)
    rect(self.raidScroll,self.raid,8,36,w-35,math.max(80,rh-143))
    layer(_G.MCRSocialRaidScrollScrollBar);layer(self.board)
    local boardW=w-39;local columns=w>=640 and 4 or 2
    local groupWidth=(boardW-(columns-1)*8)/columns;local groupHeight=25+5*(self.rowHeight+3)+8
    self.board:SetWidth(boardW);self.board:SetHeight(math.ceil(8/columns)*groupHeight)
    for group=1,8 do
        local gx=((group-1)%columns)*(groupWidth+8);local gy=math.floor((group-1)/columns)*groupHeight
        rect(self.groupLabels[group],self.board,gx,gy,groupWidth,20)
        for slot=1,5 do
            local button=self.raidSlots[(group-1)*5+slot];button.group=group
            rect(button,self.board,gx,gy+23+(slot-1)*(self.rowHeight+3),groupWidth,self.rowHeight)
            rect(button.name,button,5,0,math.max(20,groupWidth-52),self.rowHeight)
            rect(button.meta,button,groupWidth-48,0,43,self.rowHeight)
        end
    end
    rect(self.raidSelected,self.raid,8,rh-99,w-16,18)
    rect(self.groupSelect,self.raid,-8,rh-77,150,32);rect(self.swapSelect,self.raid,140,rh-77,170,32)
    layer(_G.MCRSocialGroupSelectButton);layer(_G.MCRSocialSwapSelectButton)
    rect(self.move,self.raid,w-98,rh-74,90,24);rect(self.convert,self.raid,8,rh-74,150,24)
    rect(self.ready,self.raid,8,rh-35,105,24);rect(self.raidInfo,self.raid,119,rh-35,105,24);rect(self.help,self.raid,230,rh-35,70,24)
    if self.infoPane then self:LayoutInfo() end
    if self.logPane then self:LayoutLog() end
    self:GuildRows();self:RefreshRaid();self:RefreshFields()
end
function V:ResetGuildScroll()
    if self.guildPager then self.guildPager.page=1 end
    self.scroll.offset=0
    local bar=_G.MCRSocialGuildScrollScrollBar
    if bar then bar:SetValue(0) end
end
function V:GuildRows()
    if not self.root or not self.visibleGuild then return end
    if combat() then self.dirty=true;return end
    local list=D:GuildList(self.query,self.offline,self.sort,self.descending)
    if MCR.ListQuery and self.guildPager then list=MCR.ListQuery:Guild(self,list) end
    local state=MCR.ListQuery and self.guildPager and MCR.ListQuery.states[self.guildPager]
    for index,column in ipairs(self.columns) do
        local key=column[2]=='online' and 'status' or column[2]
        local sorted=state and state.sort
        self.headings[index]:SetText(column[1]..(sorted and sorted.key==key and (sorted.descending and __m(' v') or ' ^') or ''))
    end
    if not D.guildByKey[D.selectedGuild] then D.selectedGuild=list[1] and list[1].key end
    self.guildTitle:SetText(GetGuildInfo('player') or __m('No guild'))
    self.offlineButton:SetText(self.offline and __m('Offline: On') or __m('Offline: Off'))
    local first,last=1,#list
    if self.guildPager then
        first,last=MCR.Pagination:Range(self.guildPager,#list,table.concat({self.query,tostring(self.offline),self.sort,tostring(self.descending)},'|'))
        MCR.Pagination:RefreshControls(self.guildPager)
    end
    local count=math.max(0,last-first+1)
    FauxScrollFrame_Update(self.scroll,count,self.visibleGuild,self.rowHeight)
    local offset=FauxScrollFrame_GetOffset(self.scroll) or 0
    offset=math.max(0,math.min(offset,math.max(0,count-self.visibleGuild)))
    for i,row in ipairs(self.guildRows) do
        local p=i<=math.min(self.visibleGuild,count) and list[first+offset+i-1]
        row.record=p
        if p then
            local zone=p.online and p.zone or (p.zone~='' and p.zone..' (last known)' or '?')
            local text={p.name,className(p),p.level,p.rank,zone,p.online and 'Online' or p.last or 'Offline'}
            for n,font in ipairs(row.cols) do font:SetText(text[n]);if n==1 then color(font,p) end end
            U:Row(row,first+offset+i-1,p.key==D.selectedGuild)
            row:Show()
        else row:Hide() end
    end
    local online=0;for _,p in ipairs(D.guild) do if p.online then online=online+1 end end
    self.guildCount:SetText(#list..__m(' shown / ')..online..__m(' online / ')..#D.guild..__m(' members'))
    local p=D.guildByKey[D.selectedGuild]
    enable(self.memberButton,p~=nil)
    self.memberTitle:SetText(p and (p.name..' / '..className(p)..' / '..p.level) or __m('Select a guild member'))
    self.memberDetails:SetText(p and (__m('Rank: ')..p.rank..__m('\nZone: ')..p.zone..(p.online and '' or __m(' (last known)'))..'\n'..(p.online and 'Online' or p.last or __m('Offline'))) or '')
    local me=UnitName('player');enable(self.whisper,p and p.online and p.name~=me);enable(self.invite,p and p.online and p.name~=me)
    self:RefreshFields()
end
function V:RefreshRaid()
    if not self.root or combat() then return end
    local inRaid=GetNumRaidMembers()>0
    local allowed=inRaid and self.editRaid and D:CanEditRaid() and not D.pendingRaid
    self.raidTitle:SetText(inRaid and (__m('Raid / ')..#D.raid..' / 40'..(D:CanEditRaid() and '' or __m(' / View only'))) or __m('Party / convert to Raid to edit groups'))
    self.editButton:SetText(self.editRaid and __m('Edit groups: On') or __m('Edit groups: Off'));enable(self.editButton,inRaid and D:CanEditRaid())
    for group=1,8 do
        local members=D.groups and D.groups[group] or {}
        self.groupLabels[group]:SetText(__m('Group ')..group..' / '..#members..'/5')
        for slot=1,5 do
            local button=self.raidSlots[(group-1)*5+slot];local p=members[slot];button.key=p and p.key
            button.name:SetText(p and p.name or '-');button.meta:SetText(p and (p.rank==2 and 'L ' or p.rank==1 and 'A ' or p.role=='MAINTANK' and 'MT ' or p.role=='MAINASSIST' and 'MA ' or '') or '')
            if p then color(button.name,p) else button.name:SetTextColor(.45,.45,.45) end
            U:Row(button,slot,p and p.key==D.selectedRaid)
            button:Show()
        end
    end
    if not inRaid then
        for slot=1,5 do
            local unit=slot==1 and 'player' or 'party'..(slot-1);local name=UnitName(unit)
            local button=self.raidSlots[slot];button.name:SetText(name or '-');button.meta:SetText('')
        end
    end
    local p=D.raidByKey[D.selectedRaid]
    self.raidSelected:SetText(p and (p.name..' / '..className(p)..__m(' / Group ')..p.group..(p.online and '' or __m(' / Offline'))) or __m('Select a raid member. Drag onto an empty slot to move; onto another member to swap.'))
    local full=#(D.groups and D.groups[self.target] or {})>=5
    visible(self.groupSelect,inRaid);visible(self.swapSelect,inRaid and full)
    UIDropDownMenu_SetText(self.groupSelect,'Group '..self.target)
    local other=self.swap and D.raidByKey[self.swap];UIDropDownMenu_SetText(self.swapSelect,other and other.name or 'Swap with...')
    visible(self.move,inRaid);self.move:SetText(full and __m('Swap') or __m('Move'))
    enable(self.move,allowed and p and p.group~=self.target and (not full or other and other.group==self.target))
    visible(self.convert,not inRaid);enable(self.convert,not inRaid and IsPartyLeader() and GetNumPartyMembers()>0 and UnitLevel('player')>=10 and not (HasLFGRestrictions and HasLFGRestrictions()))
    enable(self.ready,inRaid and D:CanEditRaid())
    self.status:SetText(D.message or '')
end
function V:Leave()
    if self.root then self.root:Hide() end
    if self.ghost then self.ghost:Hide() end
    self.dragKey=nil;self.drop=nil
    for _,field in pairs(self.fields) do field.box:ClearFocus() end
    self.infoOpen=nil;if self.infoPane then self.infoPane:Hide() end
    self.logOpen=nil;if self.logPane then self.logPane:Hide() end
    self:CloseMember()
    local editor=MCR.ListQuery and MCR.ListQuery.editor
    if editor and editor.owner==self.guildPager then editor.frame:Hide() end
    if MCR.ListQuery and MCR.ListQuery.pendingOpen==self.guildPager then MCR.ListQuery.pendingOpen=nil end
    if self.oldOffline~=nil and SetGuildRosterShowOffline then SetGuildRosterShowOffline(self.oldOffline);self.oldOffline=nil end
end
function V:Sync()
    if self.busy then return end
    if combat() then self.dirty=true;return end
    local soc=Nx.Soc;local host=soc.FFH
    local mode=host and self:Page()
    if not mode or not soc.Win1 or not soc.Win1:IsShown() then self:Leave();self.mode=nil;return end
    self.busy=true;self.nativeReleased=nil;self:Create(host);self:BindTabs()
    if mode~=self.mode then
        self:Leave();self.mode=mode;D.message=''
        if mode=='guild' then
            self.oldOffline=GetGuildRosterShowOffline and GetGuildRosterShowOffline()
            if SetGuildRosterShowOffline then SetGuildRosterShowOffline(true) end
            D:ReadGuild();if GuildRoster then GuildRoster() end
        else
            if not RaidGroupButton_ShowMenu and type(UIParentLoadAddOn)=='function' then UIParentLoadAddOn('Blizzard_RaidUI') end
            D:ReadRaid()
        end
    end
    -- Guild/Raid are owned views, independent of native FriendsFrame visibility.
    host:Show()
    if soc.Lis and soc.Lis.Lis then soc.Lis.Lis.Frm:Hide() end
    FriendsFrame:Hide()
    if GuildFrame and mode=='guild' then GuildFrame:Hide() end
    if RaidFrame and mode=='raid' then RaidFrame:Hide() end
    self.root:Show();visible(self.guild,mode=='guild');visible(self.raid,mode=='raid')
    if self.infoPane then visible(self.infoPane,mode=='guild' and self.infoOpen) end
    if self.logPane then visible(self.logPane,mode=='guild' and self.logOpen) end
    if self.memberPane then visible(self.memberPane,mode=='guild' and self.memberOpen) end
    self:Layout();self.lastPage=mode;self.renderedAt=GetTime();self.busy=false
end
local layout=S.Layout
function S:Layout(...) layout(self,...);V:Sync() end
local nativeTab=Nx.Soc.OTB
function Nx.Soc:OTB(index,...)
    if self.IOTB then return end
    if combat() then S.pendingTab=index;return end
    if Nx:GGO().SocialEnable and self.OTI and (index==self.OTI+2 or index==self.OTI+4) and self.Win1 and self.Win1:IsShown() then
        -- Do not run the native FriendsFrame show/hide and tab feedback path.
        self.IOTB=true;self.TaS1=index;S.detail='';S:Layout();self.IOTB=false;return
    end
    return nativeTab(self,index,...)
end
local release=Nx.Soc.RFF
function Nx.Soc:RFF(...)
    if not combat() then
        local old=V.mode;V:Leave();V.mode=nil
        if not S.closed and not S.closing then
            V.nativeReleased=true
            if old=='guild' and GuildFrame then GuildFrame:Show() elseif old=='raid' and RaidFrame then RaidFrame:Show() end
        else
            V.nativeReleased=nil
            if GuildFrame then GuildFrame:Hide() end;if RaidFrame then RaidFrame:Hide() end
        end
    end
    return release(self,...)
end
local events=CreateFrame('Frame')
for _,event in ipairs({'GUILD_ROSTER_UPDATE','GUILD_MOTD','PLAYER_GUILD_UPDATE','GUILD_EVENT_LOG_UPDATE','RAID_ROSTER_UPDATE','PARTY_MEMBERS_CHANGED','PARTY_LEADER_CHANGED','PLAYER_REGEN_ENABLED','READY_CHECK','READY_CHECK_CONFIRM','READY_CHECK_FINISHED','ADDON_LOADED'}) do events:RegisterEvent(event) end
V:InstallNativeGuards()
events:SetScript('OnEvent',function(_,event)
    if event=='ADDON_LOADED' then V:InstallNativeGuards();V.dirty=true;return end
    if event=='GUILD_EVENT_LOG_UPDATE' then V.logDirty=true;return end
    if event=='GUILD_ROSTER_UPDATE' or event=='GUILD_MOTD' or event=='PLAYER_GUILD_UPDATE' then V.guildDirty=true else V.raidDirty=true end
    if event=='PLAYER_REGEN_ENABLED' then V.dirty=true end
end)
events:SetScript('OnUpdate',function(_,elapsed)
    V.elapsed=(V.elapsed or 0)+elapsed;if V.elapsed<.2 or not MCR.ready then return end;V.elapsed=0
    if V.guildDirty then
        D:ReadGuild();V.guildDirty=nil
        if V.root and not D:Permissions().viewOfficer then
            local field=V.fields.officer;field.loading=true;field.box:SetText('');field.value:SetText(__m('No permission to view Officer Note.'));field.loading=nil
        end
        if V.mode=='guild' then V:GuildRows() end
        if V.logOpen then V:RefreshLog() end
    end
    if V.logDirty then V.logDirty=nil;D:ReadGuildLog();V.logTimedOut=nil;if V.logOpen then V:RefreshLog() end end
    if V.logOpen and D.logRequestedAt and GetTime()-D.logRequestedAt>=8 and not V.logTimedOut then V.logTimedOut=true;V:RefreshLog() end
    if V.infoOpen and not D.infoReady and D.infoRequestedAt and GetTime()-D.infoRequestedAt>=8 and not V.infoTimedOut then V.infoTimedOut=true;V:FieldState(V.fields.info) end
    if V.raidDirty then D:ReadRaid();V.raidDirty=nil;if V.mode=='raid' then V:RefreshRaid() end end
    for _,kind in ipairs({'Guild','Raid'}) do
        local key='pending'..kind;local pending=D[key]
        if pending and GetTime()-pending.at>8 then D[key]=nil;D.message='No server confirmation. Refresh before retrying.';V:RefreshFields();V:RefreshRaid() end
    end
    if D.pendingRank then local before=D.rankMessage;D:RankTick();if before~=D.rankMessage then V:RefreshFields()end end
    if V.dirty and not combat() then V.dirty=nil;V:Sync() end
end)
color=function(font,record)
    local colors=CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS
    local c=record.online and colors and colors[record.class]
    if c then font:SetTextColor(c.r,c.g,c.b) else font:SetTextColor(.65,.65,.65) end
end
local function editBox(parent,maxLetters)
    local box=CreateFrame('EditBox',nil,parent);box:SetAutoFocus(false);box:SetMaxLetters(maxLetters or 128);box:SetHeight(24);U:Edit(box)
    box:SetScript('OnEscapePressed',function(self) self:ClearFocus() end)
    return box
end
function V:ShowMessage(text) D.message=text;if self.status then self.status:SetText(text or '') end end
function V:StyleInputSurface(surface)
    U:Frame(surface)
    -- Keep only the native ElvUI edge: no opaque fill may cover the C edit's
    -- text even if a scroll render surface composites child frames differently.
    surface.ignoreFrameTemplates=true;surface.ignoreBackdropColors=true
    local old=surface.GetBackdrop and surface:GetBackdrop()
    if old and old.bgFile then
        local edge={};for key,value in pairs(old)do if key~='bgFile'then edge[key]=value end end
        surface:SetBackdrop(edge)
    end
end
function V:SaveField(field)
    self:CaptureField(field)
    local ok,err=D:CommitEdit(field.kind,field.key);self:ShowMessage(err or D.message)
    if ok then field.box:ClearFocus();if GuildRoster then GuildRoster() end end
    self:RefreshFields()
end
function V:CaptureField(field,nativeInput)
    if field.loading then return end
    local kind,key=field.kind,field.key
    local owner=field.inputOwner
    -- Some original-client text notifications arrive after a roster/layout
    -- refresh. Read the owned C buffer before projecting model text into it.
    -- A focus snapshot also preserves the original base for conflict checking.
    if not owner and nativeInput then
        owner={key=key,identity=D.guildIdentity,value=D:Value(kind,key)or ''}
    end
    if not owner or owner.key~=key or owner.identity~=D.guildIdentity or owner.identity~=D:GuildIdentity()then return end
    local focus=field.box:HasFocus()
    if not nativeInput and focus~=true and focus~=1 then return end
    local id=D:DraftKey(kind,key)
    if D.pendingGuild and D.pendingGuild.draftKey==id or not D:Allowed(kind)then return end
    local draft=D.drafts[id];local value=field.box:GetText()
    if value==(draft and draft.value or owner.value)then return end
    if not draft then
        draft=D:BeginEdit(kind,key)
        if draft then draft.base=owner.value end
    end
    if draft then draft.value=value;return true end
end
function V:Field(parent,kind)
    local field=CreateFrame('Frame',nil,parent);field.kind=kind;field.inline=true
    field.title=U:Label(field,kind=='motd' and 'Guild MotD' or kind=='info' and 'Guild Info' or kind=='public' and 'Guild Note (Public Note)' or 'Officer Note',11,'gold')
    field.value=U:Label(field,'',11);field.box=editBox(field,D:TextLimit(kind))
    if kind~='info' then
        -- An opaque backdrop CHILD of a native edit can cover its text in the
        -- original client's scroll render surface. Paint on a sibling instead.
        layer(field)
        field.inputSurface=CreateFrame('Frame',nil,field);self:StyleInputSurface(field.inputSurface)
        field.inputSurface:EnableMouse(false);layer(field.inputSurface)
        field.box.mcrSocialLayer=2;layer(field.box)
        if field.box.backdrop then field.box.backdrop:Hide() end
        U:FocusInput(field.box,field.inputSurface)
    end
    field.counter=U:Label(field,'',10)
    if not field.inline then
        field.edit=U:NewButton(field,'Edit',function() D:BeginEdit(kind,field.key);V:RefreshFields();field.box:SetFocus() end)
    end
    field.save=U:NewButton(field,field.inline and 'OK' or 'Save',function() V:SaveField(field) end)
    field.cancel=U:NewButton(field,'Cancel',function() field.box:ClearFocus();D:CancelEdit(kind,field.key);V:RefreshFields() end)
    field.box:SetScript('OnTextChanged',function(box,userInput)
        if field.loading then return end
        local native=userInput==true or userInput==1
        local focus=box:HasFocus()
        if not native and focus~=true and focus~=1 then return end
        V:CaptureField(field,native);V:FieldState(field)
    end)
    field.box:HookScript('OnEditFocusGained',function(box)
        field.inputOwner={key=field.key,identity=D.guildIdentity,value=box:GetText()}
    end)
    field.box:HookScript('OnEditFocusLost',function()
        if field.inputOwner then V:CaptureField(field,true)end;field.inputOwner=nil
    end)
    field.box:SetScript('OnChar',function()
        if V:CaptureField(field)then V:FieldState(field)end
    end)
    field.box:SetScript('OnMouseDown',function(box)
        local pending=D.pendingGuild and D.pendingGuild.draftKey==D:DraftKey(kind,field.key)
        if not pending and (D:Allowed(kind)or kind=='info'and D.infoReady)then box:SetFocus()end
    end)
    if kind~='info' then field.box:SetScript('OnEnterPressed',function()
        V:CaptureField(field)
        local draft=D.drafts[D:DraftKey(kind,field.key)]
        if draft and draft.value~=draft.base and D:Allowed(kind) and not D.pendingGuild then V:SaveField(field) end
    end) end
    field.box:SetScript('OnEscapePressed',function(box) box:ClearFocus();D:CancelEdit(kind,field.key);V:RefreshFields() end)
    self.fields[kind]=field;return field
end
function V:FieldState(field)
    self:CaptureField(field)
    local kind,key=field.kind,field.key
    local rights=D:Permissions();local view=kind~='officer' or rights.viewOfficer
    local draft=D.drafts[D:DraftKey(kind,key)]
    local pending=D.pendingGuild and D.pendingGuild.draftKey==D:DraftKey(kind,key)
    local allowed=view and D:Allowed(kind) and (D:GuildField(kind) or D.guildByKey[key]~=nil)
    if not view then
        field.loading=true;field.box:SetText('');field.loading=nil
        field.box:ClearFocus();field.box:Hide();field.save:Hide();field.cancel:Hide();field.counter:Hide()
        if field.inputSurface then field.inputSurface:Hide() end
        if field.edit then field.edit:Show();enable(field.edit,false) end
        field.value:Show();field.value:SetText(__m('No permission to view Officer Note.'));return
    end
    if draft or field.inline then
        if field.edit then field.edit:Hide() end
        field.value:Hide();field.box:Show();field.save:Show();field.counter:Show()
        if field.inputSurface then field.inputSurface:Show();if field.box.backdrop then field.box.backdrop:Hide()end end
        local value=draft and draft.value or D:Value(kind,key) or ''
        field.loading=true
        if field.box:GetText()~=value then
            field.box:SetText(value)
            if kind=='info' and not draft then field.box:SetCursorPosition(0) end
        end
        local owner=field.inputOwner
        if owner and owner.key==key and owner.identity==D.guildIdentity then owner.value=value end
        local readable=kind=='info' and D.infoReady
        field.loading=nil;field.box:EnableMouse((allowed or readable) and not pending)
        if (allowed or readable) and not pending then field.box:EnableKeyboard(true) else field.box:ClearFocus();field.box:EnableKeyboard(false) end
        if field.hint then
            local waiting=not D.infoReady
            local timeout=waiting and D.infoRequestedAt and GetTime()-D.infoRequestedAt>=8
            field.hint:SetText(not D.guildIdentity and 'No guild.' or timeout and 'No server response. Use Refresh.' or waiting and 'Loading Guild Info...' or value=='' and 'No Guild Info text.' or '')
        end
        local _,length=value:gsub('[^\128-\191]','')
        field.counter:SetText(length..' / '..D:TextLimit(kind)..(pending and '  Saving...' or not allowed and '  Read only' or ''))
        enable(field.save,allowed and not D.pendingGuild and draft and draft.value~=draft.base)
        visible(field.cancel,draft~=nil);enable(field.cancel,not pending)
    else
        field.edit:Show();enable(field.edit,allowed);field.value:Show()
        field.value:SetText(D:Value(kind,key) or '');field.box:Hide();field.save:Hide();field.cancel:Hide();field.counter:Hide()
        if field.inputSurface then field.inputSurface:Hide() end
    end
end
function V:RefreshFields()
    if not self.root then return end
    for kind,field in pairs(self.fields) do
        local key;if not D:GuildField(kind) then key=D.selectedGuild end
        if field.key~=key then field.box:ClearFocus() end
        field.key=key;self:FieldState(field)
    end
    self.status:SetText(D.message or '')
    if self.memberStatus then self.memberStatus:SetText(D.message or '')end
    self:RefreshRank()
end
function V:RefreshRank()
    if not self.rankChoice then return end
    local p=D.guildByKey[D.selectedGuild]
    if not self.rankSelection or self.rankSelection.key~=D.selectedGuild then self.rankSelection={key=D.selectedGuild,target=p and p.rankIndex}end
    local target=self.rankSelection.target;local names=D:RankNames()
    self.rankCurrent:SetText(D:RankText('Current rank: ','Aktuális rang: ')..(p and p.rank or '-'))
    UIDropDownMenu_SetText(self.rankChoice,D:RankText('Target: ','Cél: ')..(names[(target or -1)+1]or '-'))
    enable(self.rankApply,p and not D.pendingRank and D:CanSetRank(p.key,target));visible(self.rankStop,D.pendingRank~=nil)
    self.rankProgress:SetText(D.rankMessage or (p and target and math.abs(p.rankIndex-target)..D:RankText(' steps; one confirmation at a time',' lépés; egyenkénti visszaigazolás')or ''))
end
function V:LayoutField(field,parent,x,y,width,height)
    rect(field,parent,x,y,width,height)
    rect(field.title,field,0,0,field.edit and math.max(60,width-72) or width,17)
    if field.edit then rect(field.edit,field,width-66,0,66,22) end
    -- Keep native edit/focus decoration inside the field and scroll viewport.
    rect(field.value,field,4,25,math.max(1,width-8),math.max(16,height-25))
    if field.inputSurface then
        self:StyleInputSurface(field.inputSurface);rect(field.inputSurface,field,4,23,math.max(1,width-8),24)
    end
    rect(field.box,field,4,23,math.max(1,width-8),24)
    field.box:SetJustifyH('LEFT');field.box:SetJustifyV('MIDDLE')
    local border=field.box.backdrop
    if border then
        border:ClearAllPoints();border:SetPoint('TOPLEFT',field.box,'TOPLEFT',0,0)
        border:SetPoint('BOTTOMRIGHT',field.box,'BOTTOMRIGHT',0,0)
        if field.inputSurface then border:Hide();U:FocusInput(field.box,field.inputSurface)end
    end
    rect(field.counter,field,0,52,math.max(40,width-122),16)
    rect(field.cancel,field,width-116,50,56,22);rect(field.save,field,width-56,50,56,22)
end
function V:OpenInfo()
    if combat() or self.mode~='guild' then return end
    if self.infoOpen then self:CloseInfo();return end
    self:CloseGuildSidekicks()
    if not self.infoPane then
        local pane=CreateFrame('Frame',nil,self.root);self.infoPane=pane;U:Frame(pane);pane:EnableMouse(true);pane:SetClampedToScreen(true);layer(pane)
        self.infoClose=U:NewButton(pane,'X',function() V:CloseInfo() end)
        U:Close(self.infoClose)
        self.infoRefresh=U:NewButton(pane,'Refresh',function() V.infoTimedOut=nil;D:RequestInfo();V:RefreshFields() end)
        local field=self:Field(pane,'info')
        field.hint=U:Label(field,'',11,'blue')
        local scroll=CreateFrame('ScrollFrame','MCRSocialGuildInfoScroll',field,'UIPanelScrollFrameTemplate');self.infoScroll=scroll
        field.loading=true
        field.box:SetParent(scroll);field.box:SetMultiLine(true);field.box:SetJustifyH('LEFT');field.box:SetJustifyV('TOP');scroll:SetScrollChild(field.box)
        field.loading=nil
        field.measure=U:Label(field,'',11);field.measure:Hide()
        -- Use the client's multiline cursor/scroll helpers. Enter inserts a
        -- newline; only the explicit OK button submits Guild Info.
        field.box:SetScript('OnCursorChanged',ScrollingEdit_OnCursorChanged)
        field.box:SetScript('OnUpdate',function(box,elapsed)
            if box.handleCursorChange and box.cursorOffset and box.cursorHeight then ScrollingEdit_OnUpdate(box,elapsed,scroll) end
        end)
        field.box:HookScript('OnTextChanged',function() if field.measure and scroll:GetWidth()>0 then U:ScrollEdit(field.box,scroll,field.measure) end end)
        field.box:SetScript('OnSizeChanged',function() scroll:UpdateScrollChildRect() end)
        local bar=_G.MCRSocialGuildInfoScrollScrollBar
        local skin=MCR.E.GetModule and MCR.E:GetModule('Skins',true)
        if skin and skin.HandleScrollBar and bar then skin:HandleScrollBar(bar) end
    end
    self.infoOpen=true;self.infoTimedOut=nil;D:RequestInfo();self.infoScroll:SetVerticalScroll(0);self:Sync()
end
function V:CloseInfo()
    self.infoOpen=nil;self.infoPane:Hide();self.fields.info.box:ClearFocus()
end
function V:LayoutInfo()
    local width,height=U:PlaceSidekick(self.infoPane,Nx.Soc.Win1.Frm,460,420);layer(self.infoPane)
    rect(self.infoClose,self.infoPane,width-32,6,24,24)
    rect(self.infoRefresh,self.infoPane,width-116,6,78,24)
    local field=self.fields.info;local fw,fh=width-16,height-16
    rect(field,self.infoPane,8,8,fw,fh);rect(field.title,field,0,0,fw-116,20)
    rect(field.hint,field,0,28,fw,20)
    rect(self.infoScroll,field,0,52,fw-24,math.max(40,fh-94))
    U:ScrollEdit(field.box,self.infoScroll,field.measure);layer(field.box)
    layer(_G.MCRSocialGuildInfoScrollScrollBar)
    rect(field.counter,field,0,fh-28,math.max(40,fw-160),22)
    rect(field.cancel,field,fw-150,fh-28,72,24);rect(field.save,field,fw-72,fh-28,72,24)
end
function V:CloseGuildSidekicks()
    self:CloseMember()
    if self.infoPane then self:CloseInfo() end
    self.logOpen=nil;if self.logPane then self.logPane:Hide() end
    local editor=MCR.ListQuery and MCR.ListQuery.editor
    if editor and editor.owner==self.guildPager then editor.frame:Hide() end
end
function V:CloseMember()
    if self.rankMenu and UIDROPDOWNMENU_OPEN_MENU==self.rankMenu then CloseDropDownMenus()end
    self.memberOpen=nil
    if self.memberPane then self.memberPane:Hide()end
    for _,kind in ipairs({'public','officer'})do local field=self.fields[kind];if field then field.box:ClearFocus()end end
end
function V:OpenMember(force)
    if combat()or self.mode~='guild'or not D.guildByKey[D.selectedGuild]then return end
    if self.memberOpen and not force then self:CloseMember();return end
    self:CloseGuildSidekicks();self.memberOpen=true;self:LayoutMember();self.memberPane:Show();self:GuildRows()
end
function V:LayoutMember()
    if not self.memberPane then return end
    local w,h=U:PlaceSidekick(self.memberPane,Nx.Soc.Win1.Frm,440,570);layer(self.memberPane)
    rect(self.memberClose,self.memberPane,w-32,6,24,24)
    rect(self.memberTitle,self.memberPane,10,8,w-54,24)
    rect(self.memberScroll,self.memberPane,10,40,w-38,h-50);layer(self.memberContent);self.memberContent:SetWidth(w-38)
    local parent=self.memberContent;local width=w-38;rect(self.memberDetails,parent,0,0,width,66)
    local half=(width-6)/2
    rect(self.whisper,parent,0,72,half,24);rect(self.invite,parent,6+half,72,half,24)
    local narrow=width<340;local rankHeight=narrow and 184 or 111
    rect(self.rankSection,parent,0,113,width,rankHeight);rect(self.rankCurrent,self.rankSection,10,8,width-20,20)
    self:LayoutDropdown(self.rankChoice,self.rankSection,10,34,narrow and width-20 or width-160,24)
    rect(self.rankApply,self.rankSection,narrow and 10 or width-140,narrow and 64 or 34,narrow and width-20 or 130,24)
    rect(self.rankProgress,self.rankSection,10,narrow and 96 or 70,narrow and width-20 or width-105,34)
    rect(self.rankStop,self.rankSection,narrow and 10 or width-88,narrow and 144 or 78,78,24)
    local noteY=113+rankHeight+18
    self:LayoutField(self.fields.public,parent,0,noteY,width,80)
    self:LayoutField(self.fields.officer,parent,0,noteY+92,width,80)
    rect(self.memberStatus,parent,0,noteY+194,width,54);self.memberContent:SetHeight(noteY+256)
    if self.memberScroll.UpdateScrollChildRect then self.memberScroll:UpdateScrollChildRect()end
end
function V:LayoutDropdown(frame,parent,x,y,width,height)
    rect(frame,parent,x,y,width,height)
    if frame.mcrRankButton then
        local text=frame:GetFontString();text:ClearAllPoints()
        text:SetPoint('LEFT',frame,'LEFT',5,0);text:SetPoint('RIGHT',frame,'RIGHT',-22,0)
        text:SetWidth(math.max(1,width-27));text:SetJustifyH('LEFT');text:SetJustifyV('MIDDLE')
        if text.SetWordWrap then text:SetWordWrap(false)end
        frame.arrow:ClearAllPoints();frame.arrow:SetPoint('RIGHT',frame,'RIGHT',-6,0)
        frame.arrow:SetWidth(10);frame.arrow:SetHeight(height);frame.arrow:SetJustifyV('MIDDLE')
        frame:Show();return
    end
    -- SetWidth also sizes the native text/texture regions. Passing zero padding
    -- keeps its outer width equal to our layout rectangle on original 3.3.5a.
    UIDropDownMenu_SetWidth(frame,math.max(1,width),0)
    local name=frame:GetName();local button=name and _G[name..'Button'];local text=name and _G[name..'Text']
    if button then
        rect(button,frame,math.max(0,width-20),(height-16)/2,16,16);button:Show()
    end
    if text then
        text:ClearAllPoints();text:SetPoint('LEFT',frame,'LEFT',5,0)
        text:SetPoint('RIGHT',button or frame,button and 'LEFT' or 'RIGHT',-5,0)
        text:SetWidth(math.max(1,width-30));text:SetJustifyH('LEFT');text:SetJustifyV('MIDDLE')
    end
    if frame.backdrop then
        frame.backdrop:ClearAllPoints();frame.backdrop:SetPoint('TOPLEFT',frame,'TOPLEFT',0,0)
        frame.backdrop:SetPoint('BOTTOMRIGHT',frame,'BOTTOMRIGHT',0,0)
    end
    frame:Show()
end
function V:RankDropdown(parent,name)
    -- Ordinary ElvUI buttons already render/click correctly on this scroll
    -- surface. The actual native popup belongs to UIParent, outside its clip.
    local button=CreateFrame('Button',name,parent)
    local text=button:CreateFontString(name..'Text','OVERLAY');_G[name..'Text']=text
    button:SetFontString(text);U:Button(button);_G[name..'Button']=button
    button.mcrRankButton=true;button.arrow=U:Label(button,'v',11);layer(button)
    local menu=CreateFrame('Frame',name..'Menu',UIParent);menu:Hide();self.rankMenu=menu
    UIDropDownMenu_Initialize(menu,function(_,level)
        local key=V.rankMenuKey;if not key or key~=D.selectedGuild then return end
        for _,record in ipairs(D:RankTargets(key))do
            local target=record.value;local info=UIDropDownMenu_CreateInfo()
            info.text=record.text;info.value=target;info.notCheckable=true
            info.func=function()
                if key==D.selectedGuild and not combat()and not D.pendingRank and not D.pendingGuild and D:CanSetRank(key,target)then
                    V.rankSelection={key=key,target=target};V:RefreshRank()
                end
                CloseDropDownMenus()
            end
            UIDropDownMenu_AddButton(info,level)
        end
    end)
    button:SetScript('OnClick',function()
        if combat()or D.pendingRank or D.pendingGuild then return end
        D:ReadGuild();V:RefreshFields();V.rankMenuKey=D.selectedGuild
        ToggleDropDownMenu(1,nil,menu,button,0,0)
    end)
    return button
end
function V:OpenLog()
    if combat() or self.mode~='guild' then return end
    if self.logOpen then self.logOpen=nil;self.logPane:Hide();return end
    self:CloseGuildSidekicks()
    if not self.logPane then
        local pane=CreateFrame('Frame',nil,self.root);self.logPane=pane;U:Frame(pane);pane:EnableMouse(true);layer(pane)
        self.logTitle=U:Label(pane,'Guild Log',12,'gold')
        self.logClose=U:NewButton(pane,'X',function() V.logOpen=nil;pane:Hide() end)
        U:Close(self.logClose)
        self.logRefresh=U:NewButton(pane,'Refresh',function() V.logTimedOut=nil;D:RequestGuildLog();V:RefreshLog() end)
        self.logStatus=U:Label(pane,'',11,'blue')
        self.logScroll=CreateFrame('ScrollFrame','MCRSocialGuildLogScroll',pane,'UIPanelScrollFrameTemplate')
        self.logContent=CreateFrame('Frame',nil,self.logScroll);self.logScroll:SetScrollChild(self.logContent)
        self.logText=U:Label(self.logContent,'',11)
        local bar=_G.MCRSocialGuildLogScrollScrollBar;local skin=MCR.E:GetModule('Skins',true)
        if skin and skin.HandleScrollBar and bar then skin:HandleScrollBar(bar) end
        self.logPager=MCR.Pagination:Controls(pane,function(delta)
            local pager=V.logPager;pager.page=math.max(1,math.min(pager.pages or 1,pager.page+delta));V.logScroll:SetVerticalScroll(0);V:RefreshLog()
        end)
    end
    self.logOpen=true;self.logTimedOut=nil;D:RequestGuildLog();self:LayoutLog();self.logPane:Show();self:RefreshLog()
end
function V:LayoutLog()
    local w,h=U:PlaceSidekick(self.logPane,Nx.Soc.Win1.Frm,460,420);layer(self.logPane)
    rect(self.logTitle,self.logPane,8,8,w-132,22);rect(self.logClose,self.logPane,w-32,6,24,24)
    rect(self.logRefresh,self.logPane,w-116,6,78,24);rect(self.logStatus,self.logPane,8,38,w-16,22)
    rect(self.logScroll,self.logPane,8,66,w-38,h-110);layer(_G.MCRSocialGuildLogScrollScrollBar)
    layer(self.logContent);self.logContent:SetWidth(w-42)
    rect(self.logPager.frame,self.logPane,8,h-34,w-16,28);MCR.Pagination:LayerControls(self.logPager)
    self:RefreshLog()
end
function V:RefreshLog()
    if not self.logPane then return end
    if combat() then self.dirty=true;return end
    local rows=D.guildLog or {};local waiting=D.logRequestedAt and GetTime()-D.logRequestedAt<8
    local timeout=D.logRequestedAt and not waiting
    self.logStatus:SetText(not D.guildIdentity and 'No guild.' or timeout and 'No server response. Use Refresh.' or waiting and 'Loading Guild Log...' or not D.logReady and 'Use Refresh to load Guild Log.' or #rows==0 and 'No guild events.' or #rows..__m(' guild events'))
    local first,last=MCR.Pagination:Range(self.logPager,#rows,D.guildIdentity)
    local text={};for i=first,last do local row=rows[i];text[#text+1]=row.message..'\n|cff76b8e7'..row.ago..'|r' end
    local content=table.concat(text,'\n\n')
    self.logText:ClearAllPoints()
    self.logText:SetPoint('TOPLEFT',self.logContent,'TOPLEFT',0,0)
    local height=U:TextHeight(self.logText,content,self.logContent:GetWidth())
    self.logContent:SetHeight(height)
    self.logScroll:UpdateScrollChildRect();MCR.Pagination:RefreshControls(self.logPager)
end
function V:Dropdown(parent,name,width,values,select)
    local frame=CreateFrame('Frame',name,parent,'UIDropDownMenuTemplate')
    UIDropDownMenu_SetWidth(frame,width)
    local skin=MCR.E.GetModule and MCR.E:GetModule('Skins',true)
    if skin and skin.HandleDropDownBox then skin:HandleDropDownBox(frame,width) end
    if _G[name..'Text'] then U:Font(_G[name..'Text'],11) end
    UIDropDownMenu_Initialize(frame,function(_,level)
        for _,record in ipairs(values()) do
            local choice=record;local info=UIDropDownMenu_CreateInfo()
            info.text=choice.text;info.value=choice.value;info.disabled=choice.disabled;info.notCheckable=true
            info.func=function() select(choice.value);CloseDropDownMenus() end
            UIDropDownMenu_AddButton(info,level)
        end
    end)
    -- XML children do not participate in our rect() calls. Register them in
    -- parent-before-child order so outer-window level changes cannot bury them.
    layer(frame);layer(_G[name..'Button']);frame:Show()
    return frame
end
function V:Create(host)
    if self.root then return end
    local window=Nx.Soc.Win1.Frm
    local root=CreateFrame('Frame',nil,window);self.root=root;U:Frame(root)
    root:EnableMouse(true);self:Layer()
    if hooksecurefunc then
        for _,method in ipairs({'SetFrameStrata','SetFrameLevel'}) do
            hooksecurefunc(window,method,function() V:Layer() end)
        end
    end
    self.status=U:Label(root,'',10)
    local guild=CreateFrame('Frame',nil,root);self.guild=guild;layer(guild)
    self.guildTitle=U:Label(guild,'Guild',12,'gold')
    self.search=editBox(guild,120)
    self.search:SetScript('OnTextChanged',function(box) self.query=box:GetText();self:ResetGuildScroll();self:GuildRows() end)
    self.offlineButton=U:NewButton(guild,'Offline: Off',function() self.offline=not self.offline;self:ResetGuildScroll();self:GuildRows() end)
    self.guildInfoButton=U:NewButton(guild,'Guild Info',function() self:OpenInfo() end)
    self.guildLogButton=U:NewButton(guild,'Guild Log',function() self:OpenLog() end)
    self.memberButton=U:NewButton(guild,'Member details',function()V:OpenMember()end)
    self:Field(guild,'motd')
    local headings={{'Name','name',.19},{'Class','class',.15},{'Level','level',.07},{'Rank','rank',.18},{'Zone','zone',.25},{'Status','online',.16}}
    self.columns=headings;self.headings={}
    for i,entry in ipairs(headings) do
        local key=entry[2];self.headings[i]=U:NewButton(guild,entry[1],function()
            if MCR.ListQuery and self.guildPager and MCR.ListQuery.states[self.guildPager] then return MCR.ListQuery:Sort(self.guildPager,key=='online' and 'status' or key) end
            if self.sort==key then self.descending=not self.descending else self.sort=key;self.descending=false end
            self:ResetGuildScroll()
            self:GuildRows()
        end)
        U:Header(self.headings[i])
    end
    self.scroll=CreateFrame('ScrollFrame','MCRSocialGuildScroll',guild,'FauxScrollFrameTemplate')
    if MCR.Pagination then
        self.guildPager=MCR.Pagination:Controls(guild,function(delta)
            local pager=self.guildPager;pager.page=math.max(1,math.min(pager.pages or 1,pager.page+delta))
            self.scroll.offset=0;local bar=_G.MCRSocialGuildScrollScrollBar;if bar then bar:SetValue(0) end
            self:GuildRows()
        end)
        self.guildPager.MCRSidekickHost=window
        if MCR.ListQuery then self.guildPager.owner=self.guildPager;MCR.ListQuery:Pager(self.guildPager,self.guildPager) end
    end
    self.scroll:SetScript('OnVerticalScroll',function(frame,value)
        FauxScrollFrame_OnVerticalScroll(frame,value,self.rowHeight or 24,function() self:GuildRows() end)
    end)
    local bar=_G.MCRSocialGuildScrollScrollBar;local skin=MCR.E.GetModule and MCR.E:GetModule('Skins',true)
    if skin and skin.HandleScrollBar and bar then skin:HandleScrollBar(bar) end
    for i=1,40 do
        local row=U:NewButton(guild,'',function(button)
            if button.record then D.selectedGuild=button.record.key;self:GuildRows();self:RefreshFields();self:OpenMember(true) end
        end)
        row.cols={};for n=1,6 do row.cols[n]=U:Label(row,'',11);row.cols[n]:SetJustifyV('MIDDLE') end
        U:Font(row.cols[1],11,'semantic')
        U:Row(row,i,false)
        self.guildRows[i]=row
    end
    self.guildCount=U:Label(guild,'',10)
    local member=CreateFrame('Frame',nil,root);self.memberPane=member;U:Frame(member);member:EnableMouse(true);layer(member);member:Hide()
    self.memberClose=U:NewButton(member,'X',function()V:CloseMember()end);U:Close(self.memberClose)
    self.memberTitle=U:Label(member,'',12,'gold')
    self.memberScroll=CreateFrame('ScrollFrame','MCRSocialMemberScroll',member,'UIPanelScrollFrameTemplate')
    self.memberContent=CreateFrame('Frame',nil,self.memberScroll);self.memberContent:SetPoint('TOPLEFT');self.memberScroll:SetScrollChild(self.memberContent)
    layer(self.memberScroll);layer(self.memberContent)
    local memberContent=self.memberContent
    self.memberDetails=U:Label(memberContent,'',11);self.memberStatus=U:Label(memberContent,'',11,'blue')
    self.rankSection=CreateFrame('Frame',nil,memberContent);U:Frame(self.rankSection);layer(self.rankSection);if self.rankSection.SetBackdropBorderColor then self.rankSection:SetBackdropBorderColor(215/255,181/255,109/255)end
    self.rankCurrent=U:Label(self.rankSection,'',11,'gold');self.rankProgress=U:Label(self.rankSection,'',11,'blue')
    self.rankChoice=self:RankDropdown(self.rankSection,'MCRSocialTargetRank')
    self.rankApply=U:NewButton(self.rankSection,D:RankText('Apply target rank','Célrang alkalmazása'),function()
        local selected=V.rankSelection;if selected and selected.key==D.selectedGuild then local ok,err=D:SetTargetRank(selected.key,selected.target);if not ok and err then D.rankMessage=err end;V:RefreshFields()end
    end)
    self.rankStop=U:NewButton(self.rankSection,D:RankText('Stop','Megállítás'),function()D:StopRank();V:RefreshFields()end)
    local skin=MCR.E.GetModule and MCR.E:GetModule('Skins',true);if skin and skin.HandleScrollBar and _G.MCRSocialMemberScrollScrollBar then skin:HandleScrollBar(_G.MCRSocialMemberScrollScrollBar)end
    self.whisper=U:NewButton(memberContent,'Whisper',function()
        local p=D.guildByKey[D.selectedGuild];if p and p.online then ChatFrame_SendTell(p.name) end
    end)
    self.invite=U:NewButton(memberContent,'Invite',function()
        local p=D.guildByKey[D.selectedGuild];if p and p.online then InviteUnit(p.name) end
    end)
    self:Field(memberContent,'public');self:Field(memberContent,'officer')
    local raid=CreateFrame('Frame',nil,root);self.raid=raid;layer(raid)
    self.raidTitle=U:Label(raid,'Raid',12,'gold')
    self.editButton=U:NewButton(raid,'Edit groups: On',function() self.editRaid=not self.editRaid;self:RefreshRaid() end)
    self.raidScroll=CreateFrame('ScrollFrame','MCRSocialRaidScroll',raid,'UIPanelScrollFrameTemplate')
    self.board=CreateFrame('Frame',nil,self.raidScroll);self.raidScroll:SetScrollChild(self.board)
    local raidBar=_G.MCRSocialRaidScrollScrollBar;if skin and skin.HandleScrollBar and raidBar then skin:HandleScrollBar(raidBar) end
    self.groupLabels={}
    for group=1,8 do self.groupLabels[group]=U:Label(self.board,'Group '..group,11,'gold') end
    for index=1,40 do
        local slot=U:NewButton(self.board,'',function(button,mouse)
            if not button.key then return end
            D.selectedRaid=button.key
            if mouse=='RightButton' and RaidGroupButton_ShowMenu then
                local p=D.raidByKey[button.key];if p then RaidGroupButton_ShowMenu({id=p.index,name=p.name,unit='raid'..p.index}) end
            end
            self:RefreshRaid()
        end)
        slot.name=U:Label(slot,'',11,'semantic');slot.meta=U:Label(slot,'',10);slot.meta:SetJustifyH('RIGHT')
        slot:RegisterForClicks('LeftButtonUp','RightButtonUp');slot:RegisterForDrag('LeftButton')
        slot:SetScript('OnDragStart',function(button)
            if not self.editRaid or combat() or not D:CanEditRaid() or not button.key or D.pendingRaid then return end
            self.dragKey=button.key;self.drop=nil;self.ghost.label:SetText(D.raidByKey[button.key].name);self.ghost:Show()
        end)
        slot:SetScript('OnDragStop',function()
            local source,target=self.dragKey,self.drop;self.dragKey=nil;self.drop=nil;self.ghost:Hide()
            if source and target then local ok,err=D:MoveRaid(source,target.group,target.key);self:ShowMessage(err or D.message) end
            self:RefreshRaid()
        end)
        slot:SetScript('OnEnter',function(button)
            if self.dragKey then self.drop={group=button.group,key=button.key};U:Select(button,true,true) end
            if button.key then local p=D.raidByKey[button.key];if p then GameTooltip:SetOwner(button,'ANCHOR_RIGHT');GameTooltip:SetText(p.name..' / '..className(p));GameTooltip:AddLine(__m('Group ')..p.group..(p.online and '' or __m(' / Offline')));GameTooltip:Show() end end
        end)
        slot:SetScript('OnLeave',function(button)
            if self.drop and self.drop.group==button.group and self.drop.key==button.key then self.drop=nil end
            U:Row(button,button.mcrRowIndex or 1,button.key and button.key==D.selectedRaid);GameTooltip:Hide()
        end)
        self.raidSlots[index]=slot
    end
    self.ghost=CreateFrame('Frame',nil,UIParent);U:Frame(self.ghost);self.ghost:SetWidth(145);self.ghost:SetHeight(25);self.ghost:SetFrameStrata('TOOLTIP');self.ghost:EnableMouse(false)
    self.ghost.label=U:Label(self.ghost,'',11);self.ghost.label:SetPoint('LEFT',6,0);self.ghost:Hide()
    self.ghost:SetScript('OnUpdate',function(frame)
        local x,y=GetCursorPosition();local scale=UIParent:GetEffectiveScale();frame:ClearAllPoints();frame:SetPoint('BOTTOMLEFT',UIParent,'BOTTOMLEFT',x/scale+10,y/scale+10)
    end)
    self.raidSelected=U:Label(raid,'Select a player',11,'blue')
    self.groupSelect=self:Dropdown(raid,'MCRSocialGroupSelect',120,function()
        local options={};for i=1,8 do options[#options+1]={value=i,text='Group '..i..' / '..#(D.groups[i] or {})..'/5'} end;return options
    end,function(value) self.target=value;self.swap=nil;self:RefreshRaid() end)
    self.swapSelect=self:Dropdown(raid,'MCRSocialSwapSelect',140,function()
        local options={};for _,p in ipairs(D.groups[self.target] or {}) do options[#options+1]={value=p.key,text=p.name} end;return options
    end,function(key) self.swap=key;self:RefreshRaid() end)
    self.move=U:NewButton(raid,'Move',function()
        local full=#(D.groups[self.target] or {})>=5
        local ok,err=D:MoveRaid(D.selectedRaid,self.target,full and self.swap or nil);self:ShowMessage(err or D.message);self:RefreshRaid()
    end)
    self.convert=U:NewButton(raid,'Convert to Raid',function() local ok,err=D:ConvertParty();self:ShowMessage(err or D.message) end)
    self.ready=U:NewButton(raid,'Ready check',function() if D:CanEditRaid() then DoReadyCheck() end end)
    self.raidInfo=U:NewButton(raid,'Raid Info',function() if RaidInfoFrame then RequestRaidInfo();RaidInfoFrame:Show() end end)
    self.help=U:NewButton(raid,'Help',function() MCR:OpenHelp('raidEditor') end)
end
