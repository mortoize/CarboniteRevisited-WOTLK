local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local S=MCR.SocialWindow
local N={saved={},order={},added={},globals={},hooks={}};S.NativePanels=N
local nativePoint=UIParent.SetPoint
local function point(f,...)
    local setter=f.SetPoint
    if setter==MCR.E.noop then setter=nativePoint end -- Local ElvUI locks the guild view toggle's SetPoint.
    return setter(f,...)
end
local function combat() return InCombatLockdown and InCombatLockdown() end
local function embedded() return Nx.Soc.FFH and FriendsFrame:GetParent()==Nx.Soc.FFH end
local function object(value) if type(value)=='string' then return _G[value] end;return value end
function N:Remember(f)
    f=object(f);if not f or self.saved[f] then return self.saved[f] end
    local data={width=f:GetWidth(),height=f:GetHeight(),scale=f.GetScale and f:GetScale(),justifyH=f.GetJustifyH and f:GetJustifyH(),points={}}
    for i=1,(f.GetNumPoints and f:GetNumPoints() or 0) do data.points[i]={f:GetPoint(i)} end
    self.saved[f]=data;self.order[#self.order+1]=f;return data
end
function N:Rect(f,parent,x,y,w,h)
    f=object(f);parent=object(parent)
    if not f or not parent then return end
    self:Remember(f);f:ClearAllPoints();point(f,'TOPLEFT',parent,'TOPLEFT',x,-y)
    if w then f:SetWidth(math.max(1,w)) end
    if h then f:SetHeight(math.max(1,h)) end
    if MCR.UI and f.IsObjectType and f:IsObjectType('FontString') then MCR.UI:Font(f,11,'semantic') end
end
function N:Hide(f)
    f=object(f);if not f then return end
    local old=self:Remember(f)
    if old.shown==nil then old.shown=f:IsShown() end
    f:Hide()
end
function N:Show(f)
    f=object(f);if not f then return end
    local old=self:Remember(f)
    if old.shown==nil then old.shown=f:IsShown() end
    f:Show()
end
function N:Constant(name,value)
    if self.globals[name]==nil then self.globals[name]=_G[name] end
    _G[name]=value
end
function N:Rows(prefix,template,parent,count)
    local rows={}
    for i=1,count do
        local name=prefix..i;local row=_G[name]
        if not row then
            row=CreateFrame('Button',name,parent,template);row:SetID(i);row:Hide();self.added[row]=true
            local skin=MCR.E.GetModule and MCR.E:GetModule('Skins',true)
            if skin and skin.HandleButtonHighlight then skin:HandleButtonHighlight(row) end
        end
        -- ElvUI's native GuildStatus post-hook dereferences every row.icon.
        if prefix=='GuildFrameButton' and not row.icon and row.CreateTexture then
            row.icon=row:CreateTexture(nil,'ARTWORK');row.icon:Hide()
        end
        rows[i]=row
        if MCR.UI and row.CreateTexture then MCR.UI:Row(row,i,row.mcrSelected) end
    end
    return rows
end
function N:Scrollbar(name,scroll)
    local bar=_G[name];if not bar or not scroll then return end
    self:Remember(bar);bar:ClearAllPoints()
    point(bar,'TOPLEFT',scroll,'TOPRIGHT',3,-16);point(bar,'BOTTOMLEFT',scroll,'BOTTOMRIGHT',3,16)
end
function N:AlignLeft(f)
    f=object(f);if not f or not f.SetJustifyH then return end
    self:Remember(f);f:SetJustifyH('LEFT')
end
function N:Header(f,parent,x,y,w,h)
    f=object(f);if not f then return end
    self:Rect(f,parent,x,y,w,h)
    local text=f.GetFontString and f:GetFontString()
    if text then self:Rect(text,f,4,0,w-8,h);self:AlignLeft(text) end
    local name=f.GetName and f:GetName()
    if name then
        self:Rect(name..'Left',f,0,0,5,h)
        self:Rect(name..'Middle',f,5,0,w-9,h)
        self:Rect(name..'Right',f,w-4,0,4,h)
    end
end
function N:Columns(prefix,parent,y,width,fields,shares,headers)
    local x=0
    for i,field in ipairs(fields) do
        local cw=i==#fields and width-x or math.floor(width*shares[i])
        self:Rect(prefix..field,parent,x+4,y,cw-5,16);self:AlignLeft(prefix..field)
        if headers then self:Header(headers[i],parent,x,y-24,cw,20) end
        x=x+cw
    end
end
function N:FauxList(prefix,template,panel,scrollName,y,height,width,rowHeight,constant,fields,shares,headers)
    local scroll=_G[scrollName];if not panel or not scroll then return end
    local heightKey=constant=='WHOS_TO_DISPLAY' and 'FRIENDS_FRAME_WHO_HEIGHT' or constant=='GUILDMEMBERS_TO_DISPLAY' and 'FRIENDS_FRAME_GUILD_HEIGHT' or constant=='IGNORES_TO_DISPLAY' and 'FRIENDS_FRAME_IGNORE_HEIGHT'
    local nativeHeight=heightKey and self.globals[heightKey] or rowHeight
    local baseline=self.globals[constant] or _G[constant] or 1
    local count=math.max(math.min(50,baseline),math.min(50,math.floor(height/nativeHeight)))
    rowHeight=math.min(nativeHeight,height/count)
    if heightKey then self:Constant(heightKey,rowHeight) end
    local rowParent=prefix=='GuildFrameButton' and (GuildPlayerStatusFrame or panel) or panel
    local rows=self:Rows(prefix,template,rowParent,count)
    self:Constant(constant,count)
    self:Rect(scroll,panel,12,y,width,height);self:Scrollbar(scrollName..'ScrollBar',scroll)
    for i,row in ipairs(rows) do
        self:Rect(row,panel,12,y+(i-1)*rowHeight,width,rowHeight)
        if row.icon then self:Hide(row.icon) end -- Show textual class consistently in old and pooled rows.
        local x=0
        for k,field in ipairs(fields) do
            local cw=k==#fields and width-x or math.floor(width*shares[k])
            self:Rect(prefix..i..field,row,x+4,0,cw-5,rowHeight);self:AlignLeft(prefix..i..field)
            if field=='Class' then self:Show(prefix..i..field) end
            if i==1 and headers then self:Header(headers[k],panel,12+x,y-24,cw,20) end
            x=x+cw
        end
    end
    for i=count+1,math.max(50,self.globals[constant] or 0) do local row=_G[prefix..i];if row then row:Hide() end end
end
function N:Friends(w,h)
    local scroll=FriendsFrameFriendsScrollFrame
    if not scroll then return end
    self:Rect(scroll,FriendsFrame,12,80,w-42,h-126);self:Scrollbar('FriendsFrameFriendsScrollFrameScrollBar',scroll)
    self:Rect(FriendsTabHeader,FriendsFrame,0,0,w,h)
    for i=1,3 do
        local tab=_G['FriendsTabHeaderTab'..i]
        if tab then self:Header(tab,FriendsFrame,12+(i-1)*106,8,i==3 and math.min(180,w-248) or 100,26) end
    end
    self:Rect(FriendsFrameStatusDropDown,FriendsFrame,8,38,80,28)
    self:Rect(FriendsFrameBroadcastInput,FriendsFrame,100,40,w-116,22)
    self:Rect(FriendsFrameAddFriendButton,FriendsFrame,12,h-32,(w-30)/2,24)
    self:Rect(FriendsFrameSendMessageButton,FriendsFrame,18+(w-30)/2,h-32,(w-30)/2,24)
    if scroll.buttons then
        if not self.friendRuntime then self.friendRuntime={scrollHeight=scroll.scrollHeight,numButtons=scroll.numButtons} end
        local needed=math.min(64,math.ceil(scroll:GetHeight()/16)+3)
        for i=#scroll.buttons+1,needed do
            local b=CreateFrame('Button',scroll:GetName()..'Button'..i,scroll.scrollChild,'FriendsFrameButtonTemplate')
            b:SetPoint('TOPLEFT',scroll.buttons[i-1],'BOTTOMLEFT',0,0)
            scroll.buttons[i]=b;self.added[b]=true
        end
        scroll.numButtons=#scroll.buttons;scroll.scrollHeight=scroll:GetHeight();scroll.lastOffset=-1;scroll.topIndex=-1
        for _,b in ipairs(scroll.buttons) do
            self:Remember(b);b:SetWidth(w-42)
            if b.name then self:Remember(b.name);b.name:SetWidth(w-120) end
            if b.info then self:Remember(b.info);b.info:SetWidth(w-120) end
        end
    end
    self:FauxList('FriendsFrameIgnoreButton','FriendsFrameIgnoreButtonTemplate',IgnoreListFrame,'FriendsFrameIgnoreScrollFrame',80,h-126,w-42,FRIENDS_FRAME_IGNORE_HEIGHT or 16,'IGNORES_TO_DISPLAY',{}, {})
    self:Rect(FriendsFrameIgnorePlayerButton,FriendsFrame,12,h-32,(w-30)/2,24)
    self:Rect(FriendsFrameUnsquelchButton,FriendsFrame,18+(w-30)/2,h-32,(w-30)/2,24)
end
function N:Who(w,h)
    local p=WhoFrame;if not p then return end
    self:FauxList('WhoFrameButton','FriendsFrameWhoButtonTemplate',p,'WhoListScrollFrame',70,h-164,w-42,FRIENDS_FRAME_WHO_HEIGHT or 16,'WHOS_TO_DISPLAY',{'Level','Class','Name','Variable'},{.08,.22,.30,.40},{'WhoFrameColumnHeader3','WhoFrameColumnHeader4','WhoFrameColumnHeader1','WhoFrameColumnHeader2'})
    self:Rect(WhoFrameTotals,p,12,h-86,w-24,18)
    self:Rect(WhoFrameEditBox,p,12,h-64,w-24,24)
    for i,name in ipairs({'WhoFrameWhoButton','WhoFrameAddFriendButton','WhoFrameGroupInviteButton'}) do self:Rect(name,p,12+(i-1)*(w-24)/3,h-32,(w-30)/3,24) end
end
function N:Guild(w,h)
    local p=GuildFrame;if not p then return end
    self:FauxList('GuildFrameButton','FriendsFrameGuildPlayerStatusButtonTemplate',p,'GuildListScrollFrame',74,h-230,w-42,FRIENDS_FRAME_GUILD_HEIGHT or 14,'GUILDMEMBERS_TO_DISPLAY',{'Level','Class','Name','Zone'},{.08,.22,.30,.40},{'GuildFrameColumnHeader3','GuildFrameColumnHeader4','GuildFrameColumnHeader1','GuildFrameColumnHeader2'})
    local count=GUILDMEMBERS_TO_DISPLAY or 13
    local rows=self:Rows('GuildFrameGuildStatusButton','FriendsFrameGuildStatusButtonTemplate',GuildStatusFrame or p,count)
    for i,row in ipairs(rows) do
        self:Rect(row,p,12,74+(i-1)*(FRIENDS_FRAME_GUILD_HEIGHT or 14),w-42,FRIENDS_FRAME_GUILD_HEIGHT or 14)
        self:Columns('GuildFrameGuildStatusButton'..i,row,0,w-42,{'Name','Rank','Note','Online'},{.28,.22,.32,.18})
    end
    for i=count+1,50 do if _G['GuildFrameGuildStatusButton'..i] then _G['GuildFrameGuildStatusButton'..i]:Hide() end end
    local x=12
    for i,share in ipairs({.28,.22,.32,.18}) do local cw=(w-42)*share;self:Header('GuildFrameGuildStatusColumnHeader'..i,p,x,50,cw,20);x=x+cw end
    self:Rect(GuildFrameLFGFrame,p,12,8,w-224,32)
    self:Rect(GuildFrameLFGButton,p,20,14,20,20)
    self:Rect(GuildFrameLFGButtonText,p,48,14,math.max(80,w-280),20);self:AlignLeft(GuildFrameLFGButtonText)
    self:Rect(GuildFrameGuildListToggleButton,p,w-36,12,24,24)
    local toggleText=GuildFrameGuildListToggleButton and GuildFrameGuildListToggleButton.GetFontString and GuildFrameGuildListToggleButton:GetFontString()
    if toggleText then self:Rect(toggleText,p,w-192,12,148,24);self:AlignLeft(toggleText) end
    self:Rect(GuildFrameTotals,p,12,h-145,w*.48,16)
    self:Rect(GuildFrameOnlineTotals,p,w*.52,h-145,w*.46,16)
    self:Rect(GuildFrameNotesLabel,p,12,h-120,w-24,18)
    self:Rect(GuildFrameNotesText,p,12,h-99,w-24,58)
    for i,name in ipairs({'GuildFrameGuildInformationButton','GuildFrameAddMemberButton','GuildFrameControlButton'}) do self:Rect(name,p,12+(i-1)*(w-24)/3,h-32,(w-30)/3,24) end
end
function N:Channels(w,h)
    local p=ChannelFrame;if not p then return end
    local left=math.floor(w*.38)
    self:Rect(ChannelListScrollFrame,p,12,44,left-34,h-90);self:Scrollbar('ChannelListScrollFrameScrollBar',ChannelListScrollFrame)
    self:Rect(ChannelRosterScrollFrame,p,left+12,44,w-left-46,h-90);self:Scrollbar('ChannelRosterScrollFrameScrollBar',ChannelRosterScrollFrame)
    self:Constant('MAX_DISPLAY_CHANNEL_BUTTONS',math.min(20,math.max(1,math.floor((h-90)/24))))
    for i=1,20 do self:Rect('ChannelButton'..i,ChannelListScrollFrame,0,(i-1)*24,left-34,24);self:Rect('ChannelButton'..i..'Text',_G['ChannelButton'..i],6,0,left-58,24) end
    if ChannelRosterScrollFrame then
        local count=math.min(50,math.max(1,math.floor((h-90)/(CHANNEL_ROSTER_HEIGHT or 15))))
        self:Constant('MAX_CHANNEL_MEMBER_BUTTONS',count)
        local rows=self:Rows('ChannelMemberButton','ChannelRosterButtonTemplate',p,count)
        for i,row in ipairs(rows) do self:Rect(row,ChannelRosterScrollFrame,0,(i-1)*(CHANNEL_ROSTER_HEIGHT or 15),w-left-46,CHANNEL_ROSTER_HEIGHT or 15);self:Rect('ChannelMemberButton'..i..'Name',row,4,0,w-left-90,16) end
        for i=count+1,50 do if _G['ChannelMemberButton'..i] then _G['ChannelMemberButton'..i]:Hide() end end
    end
    self:Rect(ChannelFrameVerticalBar,p,left,36,2,h-78)
    self:Rect(ChannelFrameNewButton,p,12,h-32,math.min(140,left-16),24)
end
function N:Raid(w,h)
    local p=RaidFrame;if not p then return end
    local columns=(w>=700 or h<500) and 4 or 2;local rows=8/columns
    local cw=(w-88)/columns;local ch=(h-104)/rows;local slotH=math.max(9,(ch-30)/5)
    for i=1,8 do
        local group=_G['RaidGroup'..i]
        if group then
            self:Rect(group,p,12+((i-1)%columns)*(cw+8),64+math.floor((i-1)/columns)*ch,cw,ch-10)
            self:Rect('RaidGroup'..i..'Label',group,0,0,cw,18)
            for j=1,5 do self:Rect('RaidGroup'..i..'Slot'..j,group,0,20+(j-1)*slotH,cw,slotH) end
        end
    end
    for i=1,40 do
        local b=_G['RaidGroupButton'..i]
        if b and b.slot and b~=MOVING_RAID_MEMBER then
            self:Rect(b,b.slot,0,0,cw,slotH)
            self:Rect('RaidGroupButton'..i..'Name',b,6,0,math.max(20,cw-40),slotH)
            self:Rect('RaidGroupButton'..i..'Level',b,cw-30,0,24,slotH)
            self:Hide('RaidGroupButton'..i..'Class')
        end
    end
    for i,name in ipairs({'RaidFrameReadyCheckButton','RaidFrameConvertToRaidButton','RaidFrameRaidInfoButton'}) do self:Rect(name,p,12+(i-1)*(w-24)/3,h-32,(w-30)/3,24) end
    self:Rect(RaidFrameRaidBrowserButton,p,12,24,math.min(200,w-32),24)
    self:Rect(RaidFrameRaidDescription,p,12,68,w-24,80)
    for i=1,13 do self:Rect('RaidClassButton'..i,p,w-30,62+(i-1)*22,20,20) end
end
function N:Geometry(w,h)
    for _,name in ipairs({'FriendsListFrame','IgnoreListFrame','WhoFrame','GuildFrame','ChannelFrame','RaidFrame','GuildPlayerStatusFrame','GuildStatusFrame'}) do self:Rect(name,FriendsFrame,0,0,w,h) end
    self:Friends(w,h);self:Who(w,h);self:Guild(w,h);self:Channels(w,h);self:Raid(w,h)
end
function N:Layout(host,dataOnly)
    if MCR.SocialViews and MCR.SocialViews:Page() then return true end
    if self.busy or combat() or not embedded() or not (FriendsListFrame or GuildFrame or WhoFrame or RaidFrame) then return false end
    self.busy=true
    local w,h=math.max(220,host:GetWidth()-8),math.max(180,host:GetHeight()-8)
    local key=w..':'..h..':'..tostring(Nx.Soc.TaS1)
    local changed=key~=self.key;self.key=key
    self:Remember(FriendsFrame);FriendsFrame:SetScale(1);self:Rect(FriendsFrame,host,4,4,w,h)
    for _,name in ipairs({'FriendsFrameTitleText','FriendsFramePortrait','FriendsFrameTopLeft','FriendsFrameTopRight','FriendsFrameBottomLeft','FriendsFrameBottomRight'}) do self:Hide(name) end
    self:Hide(FriendsFrame.backdrop);self:Hide(FriendsFrameCloseButton)
    self:Geometry(w,h)
    local tab=(Nx.Soc.TaS1 or 1)-(Nx.Soc.OTI or 3)
    local dataKey=tostring(tab)..':'..tostring(tab==2 and GUILDMEMBERS_TO_DISPLAY or tab==1 and WHOS_TO_DISPLAY or tab==3 and MAX_CHANNEL_MEMBER_BUTTONS or '')
        ..':'..tostring(tab==2 and FRIENDS_FRAME_GUILD_HEIGHT or tab==1 and FRIENDS_FRAME_WHO_HEIGHT or tab==0 and FriendsFrameFriendsScrollFrame and FriendsFrameFriendsScrollFrame.scrollHeight or '')
    if not dataOnly and dataKey~=self.dataKey and Nx.Soc.Win1 and Nx.Soc.Win1:IsShown() then
        local refresh=tab==0 and FriendsList_Update or tab==1 and WhoList_Update or tab==2 and GuildStatus_Update or tab==3 and ChannelFrame_Update or tab==4 and RaidGroupFrame_Update
        if tab==0 and self.dataTab==0 and DynamicScrollFrame_Update then refresh=function() DynamicScrollFrame_Update(FriendsFrameFriendsScrollFrame) end end
        self.dataKey=dataKey;self.dataTab=tab
        if refresh then refresh() end
        self:Geometry(w,h) -- Native and skin callbacks restore fixed column widths.
    end
    self.busy=false;return true
end
function N:Restore()
    if self.busy or combat() then return end
    self.busy=true
    for i=#self.order,1,-1 do
        local f=self.order[i];local d=self.saved[f]
        f:ClearAllPoints();for _,p in ipairs(d.points) do point(f,unpack(p)) end
        f:SetWidth(d.width);f:SetHeight(d.height)
        if d.scale and f.SetScale then f:SetScale(d.scale) end
        if d.justifyH and f.SetJustifyH then f:SetJustifyH(d.justifyH) end
        if d.shown~=nil then if d.shown then f:Show() else f:Hide() end end
    end
    for name,value in pairs(self.globals) do _G[name]=value end
    for f in pairs(self.added) do f:Hide() end
    if self.friendRuntime and FriendsFrameFriendsScrollFrame then
        local f=FriendsFrameFriendsScrollFrame
        f.scrollHeight=self.friendRuntime.scrollHeight;f.numButtons=self.friendRuntime.numButtons;f.lastOffset=-1;f.topIndex=-1
    end
    self.key=nil;self.dataKey=nil;self.dataTab=nil;self.busy=false
end
local release=Nx.Soc.RFF
function Nx.Soc:RFF(...)
    if not combat() and embedded() then N:Restore() end
    local result=release(self,...)
    if MCR.UI then MCR.UI:RefreshInputOwners()end
    return result
end
function N:InstallHooks()
    if MCR.UI then MCR.UI:NativeSocialInputs() end
    if not hooksecurefunc then return end
    for _,name in ipairs({'GuildStatus_Update','WhoList_Update','FriendsList_Update','IgnoreList_Update','ChannelFrame_Update','ChannelRoster_Update','RaidGroupFrame_Update'}) do
        if type(_G[name])=='function' and not self.hooks[name] then
            self.hooks[name]=true
            hooksecurefunc(name,function() if not N.busy and not S.busy and embedded() then N:Layout(Nx.Soc.FFH,true) end end)
        end
    end
end
N:InstallHooks()
local events=CreateFrame('Frame');events:RegisterEvent('ADDON_LOADED');events:RegisterEvent('PLAYER_REGEN_ENABLED')
events:SetScript('OnEvent',function()
    N:InstallHooks()
    if not combat() and embedded() then N:Layout(Nx.Soc.FFH) end
end)
