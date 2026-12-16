local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local Lease=MCR.E and MCR.E.Mortoize and MCR.E.Mortoize.MinimapLease
local D={items={},ordered={},expanded=true};MCR.MinimapDock=D
local native={MCR_NXMiniMapBut=true,GameTimeFrame=true,TimeManagerClockButton=true,MiniMapWorldMapButton=true,
    MiniMapMailFrame=true,MiniMapTracking=true,MiniMapInstanceDifficulty=true,MiniMapVoiceChatFrame=true,MiniMapBattlefieldFrame=true,MiniMapLFGFrame=true}
local services={MiniMapTracking=true,MiniMapInstanceDifficulty=true,TimeManagerClockButton=true}
local persistent={MiniMapTracking=true,TimeManagerClockButton=true}
-- Actual launcher/broker names in the maintained Mortoize addon family.
-- Do not promote every ElvUI plugin or infer ownership from its tooltip.
local ownLaunchers={grm335minimapbutton=true,deathrollmateminimapbutton=true,
    elvuigrm=true,elvuigearlens=true,elvuiguilddkp=true,elvuiinspectdata=true,elvuiplayeralias=true,
    elvuicarboniterevisited=true,roleuisync=true,deathrollmate=true,vudohysteria=true,
    mrcraidcomposition=true,mrccompositionminimap=true,mrtvicc=true,mtrvisualplan=true,mcrtransfer=true}
function D:LauncherPriority(key)
    if key=='TimeManagerClockButton' then return 0 end -- separate header below Carbonite
    if key=='GameTimeFrame' then return 10 end
    if key=='MiniMapWorldMapButton' then return 15 end
    if key=='MiniMapMailFrame' then return 20 end
    if key=='MiniMapLFGFrame' then return 30 end
    local name=(key:gsub('^LibDBIcon%d+_',''):gsub('[^%w]','')):lower()
    if ownLaunchers[name] or name:match('^mortoize') then return 40 end
    return 50
end
local function combat() return InCombatLockdown and InCombatLockdown() end
D.moverName='MCRCarboniteButtonsMover'
D.moverLabel='Carbonite buttons'
function D:EnsureMover()
    local E=MCR.E
    if not self.frame or not E.CreateMover then return end
    if self.frame.mover then return true end
    if E.ConfigModeLayouts and E.ConfigModeLocalizedStrings then
        local found
        for _,mode in ipairs(E.ConfigModeLayouts) do if mode=='MCR_CARBONITE' then found=true end end
        if not found then E.ConfigModeLayouts[#E.ConfigModeLayouts+1]='MCR_CARBONITE' end
        E.ConfigModeLocalizedStrings.MCR_CARBONITE=self.moverLabel
    end
    E:CreateMover(self.frame,self.moverName,self.moverLabel,true,nil,function() D:RequestLayout() end,
        'ALL,GENERAL,MCR_CARBONITE',function() return not Nx:GGO().MapMMButOwn end,'carboniteRevisited,minimapButtons')
    if not self.moverHook and E.SetMoversPositions and hooksecurefunc then
        hooksecurefunc(E,'SetMoversPositions',function() D:RequestLayout() end);self.moverHook=true
    end
    return self.frame.mover~=nil
end
function D:UpdateMover()
    local E=MCR.E;local name=self.moverName
    if not self.frame or not self.frame.mover then return end
    if self.enabled then
        if E.DisabledMovers and E.DisabledMovers[name] then E:EnableMover(name) end
    elseif E.CreatedMovers and E.CreatedMovers[name] then E:DisableMover(name) end
end
function D:MoveButtons()
    if combat() or not Nx:GGO().MapMMButOwn then return end
    self:Tick(Nx.Map:GeM(1))
    if self:EnsureMover() and MCR.E.ToggleMoveMode then MCR.E:ToggleMoveMode('MCR_CARBONITE') end
    if MCR.UI then MCR.UI:MoverInputs() end
end
function D:ResetPosition()
    if combat() or not Nx:GGO().MapMMButOwn then return end
    self:Tick(Nx.Map:GeM(1))
    if self:EnsureMover() and MCR.E.ResetMovers then MCR.E:ResetMovers(self.moverLabel);self:RequestLayout() end
end
D.geometryOptions={
    dockIconSize={name='Icon size',default=28,min=16,max=48,order=4,desc='Size of collected addon buttons, in UI units.'},
    dockGap={name='Gap between icons',default=0,min=0,max=20,order=5,desc='Space between button edges. Zero packs the buttons together.'},
    dockTrayGap={name='Gap below Carbonite',default=0,min=0,max=32,order=6,desc='Space between the Carbonite button and the first row of addon buttons.'},
    dockMainSize={name='Carbonite button size',default=44,min=28,max=64,order=7,desc='Size of the separate Carbonite launcher.'},
}
function D:Value(key)
    local option=self.geometryOptions[key]
    local value=tonumber(MCR:Settings()[key])
    if not value or value~=value or value==math.huge or value==-math.huge then return option.default end
    return math.max(option.min,math.min(option.max,math.floor(value)))
end
function D:LayoutMode()
    local value=MCR:Settings().dockLayout
    return (value=='horizontal' or value=='grid') and value or 'vertical'
end
function D:GridColumns()
    local value=tonumber(MCR:Settings().dockColumns)
    if not value or value~=value or value==math.huge or value==-math.huge then return 4 end
    return math.max(1,math.min(6,math.floor(value)))
end
function D:RequestLayout()
    self.dirty=true
    if self.frame and not combat() then self:Layout() end
end
function D:SetSetting(key,value)
    if key=='dockLayout' then
        if value~='vertical' and value~='horizontal' and value~='grid' then return end
    else
        local option=self.geometryOptions[key] or key=='dockColumns' and {min=1,max=6}
        value=tonumber(value)
        if not option or not value or value~=value or value==math.huge or value==-math.huge then return end
        value=math.max(option.min,math.min(option.max,math.floor(value)))
    end
    MCR:Settings()[key]=value;self:RequestLayout()
end
function D:ResetLayout()
    local settings=MCR:Settings()
    for key in pairs(self.geometryOptions) do settings[key]=nil end
    settings.dockLayout=nil;settings.dockColumns=nil;self:RequestLayout()
end
function D:IsLauncher(frame)
    if not frame or not frame.GetName then return false end
    local name=frame:GetName();if not name then return false end
    if native[name] or name:match('^LibDBIcon10_') or name:match('^MortoizesAuctionsMinimap') then return true end
    local lower=name:lower()
    if lower:find('pin') or lower:find('node') or lower:find('gather') or lower:find('poi') or lower:find('note')
        or lower:find('ping') or lower:find('blob') or lower:find('quest') then return false end
    return frame.IsObjectType and frame:IsObjectType('Button') and lower:find('minimap')~=nil
        and frame.GetScript and (frame:GetScript('OnClick') or frame:GetScript('OnMouseUp'))~=nil
end
function D:Create(map)
    if self.frame or not map or not map.Frm then return end
    self.map=map
    self.profile=MCR:Settings()
    local expanded=self.profile.dockExpanded
    self.expanded=expanded~=false
    local frame=CreateFrame('Frame',nil,UIParent);self.frame=frame
    frame:SetWidth(44);frame:SetHeight(44);frame:SetClampedToScreen(true)
    frame:SetPoint('TOPRIGHT',UIParent,'TOPRIGHT',-6,-6);frame:SetFrameStrata('HIGH');frame:SetFrameLevel(100)
    self.tray=CreateFrame('Frame',nil,frame)
    self.tray:SetFrameStrata('HIGH');self.tray:SetFrameLevel(101)
    self.tray:SetClampedToScreen(true)
    self.toggle=MCR.UI:NewButton(frame,'+',function() D:Toggle() end)
    frame.mcrTransparent=true;self.tray.mcrTransparent=true;self.toggle.mcrTransparent=true
    self.toggle:SetBackdrop(nil)
    if hooksecurefunc and self.toggle.SetTemplate then
        hooksecurefunc(self.toggle,'SetTemplate',function(button)
            button:SetBackdrop(nil)
            if button.backdrop and button.backdrop.SetBackdrop then button.backdrop:SetBackdrop(nil) end
        end)
    end
    self.toggle:SetFrameStrata('HIGH');self.toggle:SetFrameLevel(102)
    self.toggle:SetWidth(25);self.toggle:SetHeight(25);self.toggle:SetPoint('TOPRIGHT',frame,'TOPLEFT',-3,0)
    self.toggle:SetScript('OnEnter',function(button)
        GameTooltip:SetOwner(button,'ANCHOR_LEFT');GameTooltip:SetText(__m('Addon buttons / Addongombok'))
        GameTooltip:AddLine(__m('Click to expand or collapse the launcher tray.'));GameTooltip:Show()
    end)
    self.toggle:SetScript('OnLeave',function() GameTooltip:Hide() end)
    self.tray:Hide()
    self:EnsureMover()
end
function D:Toggle()
    if combat() then self.pendingExpanded=not (self.pendingExpanded==nil and self.expanded or self.pendingExpanded);return end
    self.expanded=not self.expanded;MCR:Settings().dockExpanded=self.expanded;self:Layout()
end
function D:Place(item)
    if not item.target then return end
    local frame= item.frame;local target=item.target
    if Lease then
        if not(item.lease and item.lease.active)then item.lease=Lease:Acquire(frame,'CarboniteDock',100)end
        if not item.lease then self.dirty=true;return end
    end
    frame:SetParent(target.parent);frame:ClearAllPoints();frame:SetScale(target.scale)
    frame:SetPoint('CENTER',target.parent,'TOPLEFT',target.x/target.scale,-target.y/target.scale)
    frame:SetFrameStrata('HIGH');frame:SetFrameLevel(target.parent:GetFrameLevel()+1)
    if Lease then Lease:Commit(item.lease)end
end
function D:RegisterButton(frame,key)
    if combat() or self.items[frame] then return end
    key=key or frame:GetName();if not key then return end
    local lease
    if Lease and Nx:GGO().MapMMButOwn then lease=Lease:Acquire(frame,'CarboniteDock',100);if not lease then return end end
    local item={lease=lease,frame=frame,key=key,priority=self:LauncherPriority(key),parent=frame:GetParent(),scale=frame:GetScale(),strata=frame:GetFrameStrata(),level=frame:GetFrameLevel(),shown=frame:IsShown(),points={}}
    if key=='TimeManagerClockButton' then item.width,item.height=frame:GetWidth(),frame:GetHeight() end
    for i=1,frame:GetNumPoints() do item.points[i]={frame:GetPoint(i)} end
    self.items[frame]=item;self.ordered[#self.ordered+1]=item
    local function defend()
        if not D.busy and D.enabled and item.target and(not Lease or item.lease and item.lease.active)and not combat() then D.busy=true;D:Place(item);D.busy=false end
    end
    if hooksecurefunc then
        hooksecurefunc(frame,'SetPoint',function()
            if services[key] and not D.busy and(not Lease or item.lease and item.lease.active)then
                item.points={};for i=1,frame:GetNumPoints()do item.points[i]={frame:GetPoint(i)}end
            end
            defend()
        end)
        hooksecurefunc(frame,'SetParent',function(_,parent)
            if services[key] and not D.busy and(not Lease or item.lease and item.lease.active)then item.parent=parent end
            defend()
        end)
        hooksecurefunc(frame,'SetScale',function(_,scale)
            if services[key] and not D.busy and(not Lease or item.lease and item.lease.active)then item.scale=scale end
            defend()
        end)
        if persistent[key] then
            hooksecurefunc(frame,'Show',function()if not D.busy then item.shown=true end end)
        end
    end
    if services[key] and frame.HookScript then
        local function visibility()
            if D.busy then return end
            if persistent[key] then item.shown=frame:IsShown() end
            D:RequestLayout()
        end
        frame:HookScript('OnShow',visibility);frame:HookScript('OnHide',visibility)
    end
    self.dirty=true
end
local function children(parent)
    if parent:GetNumChildren()<=1024 then
        local ok,list=pcall(function()return {parent:GetChildren()}end);if ok then return list end
    end
    return nil -- vararg overflow is completed by the sliced scanner below.
end
function D:Scan()
    if combat()or not Minimap then return end
    local candidates,seen={},{}
    local function add(frame)if frame and not seen[frame]then seen[frame]=true;candidates[#candidates+1]=frame end end
    for name in pairs(native)do add(_G[name])end
    local direct=children(Minimap);local overflow=not direct
    for _,frame in ipairs(direct or{})do
        if self:IsLauncher(frame)then add(frame)
        elseif frame.GetChildren then local nested=children(frame);overflow=overflow or not nested;for _,child in ipairs(nested or{})do if self:IsLauncher(child)then add(child)end end end
    end
    table.sort(candidates,function(a,b)return(a:GetName()or'')<(b:GetName()or'')end)
    for _,frame in ipairs(candidates)do self:RegisterButton(frame)end
    if overflow and not self.treeScan and MCR.E.Mortoize then
        self.treeScan=MCR.E.Mortoize:NewTreeScan('CarboniteDock.children',{Minimap},2,function(frame)
            local parent=frame:GetParent()
            if self:IsLauncher(frame)and(parent==Minimap or not self:IsLauncher(parent))then self:RegisterButton(frame)end
        end)
        self.scanFrame=self.scanFrame or CreateFrame('Frame')
        self.scanFrame:SetScript('OnUpdate',function(frame)
            if combat()then return end
            if not Nx:GGO().MapMMButOwn or D.treeScan:Step()then D.treeScan=nil;frame:SetScript('OnUpdate',nil)end
        end)
    end
end

function D:Release()
    self.enabled=false;if combat() then return end
    self.busy=true
    for frame,item in pairs(self.items) do
        if item.owned then
            frame:SetParent(item.parent);frame:ClearAllPoints()
            for _,point in ipairs(item.points) do frame:SetPoint(unpack(point)) end
            frame:SetScale(item.scale);frame:SetFrameStrata(item.strata);frame:SetFrameLevel(item.level)
            if item.width then frame:SetWidth(item.width);frame:SetHeight(item.height) end
            if item.clockFont and item.originalFont then
                MCR.UI.fonts[item.clockFont]=nil;item.clockFont:SetFont(unpack(item.originalFont))
            end
            if persistent[item.key] then if item.shown then frame:Show()else frame:Hide()end end
            if Lease and item.lease and item.lease.active then Lease:Release(item.lease)end
            item.lease=nil;item.owned=nil;item.target=nil
        end
    end
    if self.frame then self.frame:Hide() end
    self:UpdateMover()
    self.busy=false
end
function D:Layout()
    if self.busy or combat() or not self.frame then return end
    self.enabled=Nx:GGO().MapMMButOwn==true
    if not self.enabled then self:Release();return end
    self.busy=true
    local settings=MCR:Settings();local order=settings.dockOrder or {};settings.dockOrder=order
    local size,gap=self:Value('dockIconSize'),self:Value('dockGap')
    local mainSize,trayGap=self:Value('dockMainSize'),self:Value('dockTrayGap')
    local clock=self.items[TimeManagerClockButton]
    -- ElvUI hides these native controls in favour of its own minimap menu.
    -- Only while owning the dock do we expose the original controls again.
    for frame,item in pairs(self.items)do if persistent[item.key] then frame:Show()end end
    local clockHeight=clock and clock.frame:IsShown() and math.max(20,(MCR.E.db.general.fontSize or 11)+8) or 0
    local serviceItems={}
    for _,key in ipairs({'MiniMapInstanceDifficulty','MiniMapTracking'})do
        local frame=_G[key];local item=frame and self.items[frame]
        if item and frame:IsShown()then serviceItems[#serviceItems+1]=item end
    end
    local serviceHeight=#serviceItems>0 and size or 0
    local headerWidth=math.max(mainSize,#serviceItems*size)
    local headerHeight=mainSize+clockHeight+serviceHeight
    local spacing,half=size+gap,size/2
    self.frame:SetWidth(headerWidth);self.frame:SetHeight(headerHeight)
    local screenW,screenH=UIParent:GetWidth(),UIParent:GetHeight()
    local left,bottom
    if self.frame.GetLeft then left,bottom=self.frame:GetLeft(),self.frame:GetBottom() end
    left=left or screenW-6-headerWidth;bottom=bottom or screenH-6-headerHeight
    local centerX,centerY=left+headerWidth/2,bottom+headerHeight/2
    local growRight,growUp=centerX<screenW/2,centerY<screenH/2
    local side=growRight and 'LEFT' or 'RIGHT'
    local anchorX=(size-headerWidth)/2*(growRight and -1 or 1)
    self.tray:ClearAllPoints();self.tray:SetPoint((growUp and 'BOTTOM' or 'TOP')..side,self.frame,
        (growUp and 'TOP' or 'BOTTOM')..side,anchorX,growUp and trayGap or -trayGap)
    self.toggle:ClearAllPoints()
    if growRight then self.toggle:SetPoint('TOPLEFT',self.frame,'TOPRIGHT',3,0)
    else self.toggle:SetPoint('TOPRIGHT',self.frame,'TOPLEFT',-3,0) end
    local indices={};for i,key in ipairs(order) do indices[key]=i end
    for _,item in ipairs(self.ordered) do if not indices[item.key] then order[#order+1]=item.key;indices[item.key]=#order end end
    local active={}
    for frame,item in pairs(self.items) do
        item.owned=true
        if item.key=='MCR_NXMiniMapBut' then
            item.target={parent=self.frame,x=headerWidth/2,y=mainSize/2,scale=mainSize/math.max(frame:GetWidth(),frame:GetHeight(),1)}
            self:Place(item)
        elseif item==clock and clockHeight>0 then
            local font=TimeManagerClockTicker or frame.GetFontString and frame:GetFontString()
            if font then
                if not item.clockFont then
                    item.clockFont=font;item.originalFont={font:GetFont()}
                end
                MCR.UI:Font(font,11)
            end
            frame:SetWidth(math.max(mainSize,font and font.GetStringWidth and font:GetStringWidth()+8 or mainSize));frame:SetHeight(clockHeight)
            item.target={parent=self.frame,x=headerWidth/2,y=mainSize+clockHeight/2,scale=1}
            self:Place(item)
        elseif services[item.key] then
            item.target={parent=self.frame,x=headerWidth/2,y=mainSize+clockHeight+serviceHeight/2,scale=size/math.max(frame:GetWidth(),frame:GetHeight(),1)}
            for i,service in ipairs(serviceItems)do
                if item==service then item.target.x=(headerWidth-#serviceItems*size)/2+(i-.5)*size end
            end
            self:Place(item)
        elseif frame:IsShown() then active[#active+1]=item
        else item.target=nil;frame:SetParent(self.tray) end
    end
    table.sort(active,function(a,b)
        if a.priority~=b.priority then return a.priority<b.priority end
        return indices[a.key]<indices[b.key]
    end)
    local mode=self:LayoutMode();local count=math.max(1,#active)
    local availableH=(growUp and screenH-bottom-headerHeight or bottom)-trayGap
    local availableW=growRight and screenW-centerX+half or centerX+half
    local maxRows=math.max(1,math.floor((availableH+gap)/spacing))
    local maxColumns=math.max(1,math.floor((availableW+gap)/spacing))
    local columns,rows
    if mode=='vertical' then
        rows=math.min(count,maxRows);columns=math.ceil(count/rows)
    else
        columns=mode=='horizontal' and count or self:GridColumns()
        columns=math.min(count,maxColumns,math.max(columns,math.ceil(count/maxRows)))
        rows=math.ceil(count/columns)
    end
    local width=columns*spacing-gap
    self.tray:SetWidth(width);self.tray:SetHeight(rows*spacing-gap)
    for i,item in ipairs(active) do
        local frame=item.frame;local n=i-1
        local column=mode=='vertical' and math.floor(n/rows) or n%columns
        local row=mode=='vertical' and n%rows or math.floor(n/columns)
        item.target={parent=self.tray,x=growRight and half+column*spacing or width-half-column*spacing,
            y=growUp and rows*spacing-gap-half-row*spacing or half+row*spacing,
            scale=size/math.max(frame:GetWidth(),frame:GetHeight(),1)}
        self:Place(item)
    end
    local doc=Nx.Map.Doc
    if doc.Win1 then doc.Win1.Frm:Hide() end
    local hidden=doc.Win1 and doc.Win1.SaD.Hide
    if self.expanded and not hidden and #active>0 then self.tray:Show() else self.tray:Hide() end
    self.toggle:SetText(self.expanded and '-' or '+')
    if hidden then self.toggle:Hide() else self.toggle:Show() end
    self.frame:Show();self.visibleCount=#active;self.busy=false;self.dirty=false
    self:UpdateMover()
end
function D:Tick(map)
    if combat() then return end
    self:Create(map);if not self.frame then return end
    self:EnsureMover()
    local profile=MCR:Settings()
    if self.profile~=profile then
        self.profile=profile;self.expanded=profile.dockExpanded~=false
        self.pendingExpanded=nil;self.dirty=true
    end
    if self.pendingExpanded~=nil then self.expanded=self.pendingExpanded;self.pendingExpanded=nil;MCR:Settings().dockExpanded=self.expanded;self.dirty=true end
    local now=GetTime()
    if now>=(self.scanAt or 0) then self.scanAt=now+5;if Nx:GGO().MapMMButOwn then self:Scan() end;self.dirty=true end
    if now>=(self.visibilityAt or 0) then
        self.visibilityAt=now+.25
        local signature={};for _,item in ipairs(self.ordered) do signature[#signature+1]=item.frame:IsShown() and '1' or '0' end
        signature=table.concat(signature)
        if signature~=self.visibilitySignature then self.visibilitySignature=signature;self.dirty=true end
    end
    if self.dirty then self:Layout() end
end
local nativeScan=Nx.Map.MDF1
Nx.Map.MDF1=function(self)
    if self.MaI3~=1 then return end
    local doc=Nx.Map.Doc;local old=doc.MMF1;doc.MMF1=nil
    nativeScan(self);doc.MMF1=old;D:Tick(self)
end
Nx.Map.Doc.MOI=function(self)
    self.InP=nil;self.MMF1={};local map=Nx.Map:GeM(1)
    if map and map.Win1 then map.Win1:Show(map.StS) end
    Nx.Map:MBSU();if Nx:GGO().MapMMButOwn and MiniMapTracking then MiniMapTracking:Show() end
    D:Tick(map)
end
Nx.Map.Doc.MDF1=function()if D.map then D:Tick(D.map)end end
local events=CreateFrame('Frame')
for _,event in ipairs({'ADDON_LOADED','PLAYER_REGEN_ENABLED','DISPLAY_SIZE_CHANGED','UI_SCALE_CHANGED'})do events:RegisterEvent(event)end
events:SetScript('OnEvent',function()D.scanAt=0;D.dirty=true end)

local nativeClick=Nx.NXMiniMapBut.NXOnClick
function Nx.NXMiniMapBut:NXOnClick(button,down)
    if button=='LeftButton' and IsShiftKeyDown() and D.enabled then D:Toggle();return end
    return nativeClick(self,button,down)
end
