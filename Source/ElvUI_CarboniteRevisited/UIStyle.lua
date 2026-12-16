-- Select only at the native constructor boundary; base retains its semantic kind.
local function MortoizeNativeWidget(gui,kind)
 if gui and gui.GetWidgetVersion and gui:GetWidgetVersion(kind..'-ElvUI')then return kind..'-ElvUI'end
 return kind
end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local E=MCR.E
local U={fonts=setmetatable({},{__mode='k'}),frames=setmetatable({},{__mode='k'}),inputs=setmetatable({},{__mode='k'}),revision=1}
MCR.UI=U
local colors={gold={215/255,181/255,109/255},blue={118/255,184/255,231/255}}
U.colors=colors
local function rgb(color)
    return color and (color.r or color[1]) or 1,color and (color.g or color[2]) or 1,color and (color.b or color[3]) or 1
end
function U:TextColor(role)
    if role=='muted' then return rgb(GRAY_FONT_COLOR or {.65,.65,.65}) end
    if role=='success' then return rgb(GREEN_FONT_COLOR or {.2,1,.2}) end
    if role=='warning' then return rgb(NORMAL_FONT_COLOR or {1,.82,0}) end
    return rgb(colors[role] or E.media and E.media.textcolor or HIGHLIGHT_FONT_COLOR)
end
function U:Font(font,size,role)
    if not font then return end
    local old=self.fonts[font]
    -- Fresh controls can have an unset or tiny font. Use a stable profile-relative
    -- reference size rather than inheriting that transient widget state.
    local data=old or {};data.size=size or data.size or 11;data.role=role or data.role
    local general=E.db and E.db.general or {}
    local height=math.max(8,(general.fontSize or 11)+data.size-11)
    local face=general.font or E.media and E.media.normFont
    local actualFace,actualHeight,actualStyle
    if font.GetFont then actualFace,actualHeight,actualStyle=font:GetFont() end
    if old and data.face==face and data.height==height and data.style==general.fontStyle and data.appliedRole==data.role and data.revision==self.revision
        and actualFace==data.actualFace and actualHeight==data.actualHeight and actualStyle==data.actualStyle then
        if data.role~='semantic' and font.GetTextColor and font.SetTextColor then
            local r,g,b=font:GetTextColor();local cr,cg,cb=self:TextColor(data.role)
            if r~=cr or g~=cg or b~=cb then font:SetTextColor(cr,cg,cb) end
        end
        return
    end
    data.face=face;data.height=height;data.style=general.fontStyle;data.appliedRole=data.role;data.revision=self.revision
    self.fonts[font]=data
    if font.FontTemplate then font:FontTemplate(nil,height)
    elseif font.SetFont and E.media and E.media.normFont then font:SetFont(E.media.normFont,height,general.fontStyle or '') end
    if font.GetFont then data.actualFace,data.actualHeight,data.actualStyle=font:GetFont() end
    if font.SetTextColor and data.role~='semantic' then
        font:SetTextColor(self:TextColor(data.role))
    end
end
function U:Frame(frame)
    if not frame or frame.mcrTransparent then return end
    if self.frames[frame]==self.revision then return end
    self.frames[frame]=self.revision
    if frame.SetTemplate then frame:SetTemplate('Default') end
end
function U:Raised(frame)
    self:Frame(frame)
    local r,g,b=rgb(E.media and E.media.backdropcolor or E.db and E.db.general and E.db.general.backdropcolor or {.1,.1,.1})
    if frame.SetBackdropColor then frame:SetBackdropColor(math.min(1,r*1.22),math.min(1,g*1.22),math.min(1,b*1.22),1) end
end
function U:Button(button)
    self:Frame(button)
    local skin=E.GetModule and E:GetModule('Skins',true)
    if not button.mcrSkinned and skin and skin.HandleButton and button.SetNormalTexture then
        if button.StripTextures then button:StripTextures() end
        skin:HandleButton(button,true);button.mcrSkinned=true
    end
    local label=button.GetFontString and button:GetFontString()
    if label then self:Font(label);local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];if L then L:FitButton(button,label)end end
end
function U:Select(frame,selected,quiet)
    frame.mcrSelected=selected==true;frame.mcrQuiet=quiet==true
    if not frame.mcrSelection then
        local fill=frame:CreateTexture(nil,'BACKGROUND');fill:SetPoint('TOPLEFT',1,-1);fill:SetPoint('BOTTOMRIGHT',-1,1)
        fill:SetTexture(unpack(colors.blue));fill:SetAlpha(.16);frame.mcrSelection=fill
        local line=frame:CreateTexture(nil,'OVERLAY');line:SetPoint('BOTTOMLEFT',1,1);line:SetPoint('BOTTOMRIGHT',-1,1);line:SetHeight(1)
        line:SetTexture(unpack(colors.blue));frame.mcrSelectionLine=line
        frame:HookScript('OnLeave',function(button) if button.mcrSelected and button.SetBackdropBorderColor then button:SetBackdropBorderColor(unpack(colors.blue)) end end)
    end
    if selected then frame.mcrSelection:Show() else frame.mcrSelection:Hide() end
    if selected and not quiet then frame.mcrSelectionLine:Show() else frame.mcrSelectionLine:Hide() end
    local r,g,b=rgb(E.media and E.media.backdropcolor or E.db and E.db.general and E.db.general.backdropcolor or {.1,.1,.1})
    if frame.SetBackdropColor then frame:SetBackdropColor(r,g,b,quiet and not selected and 0 or 1) end
    r,g,b=rgb(E.media and E.media.bordercolor)
    if selected then r,g,b=unpack(colors.blue) end
    if frame.SetBackdropBorderColor then frame:SetBackdropBorderColor(r,g,b,quiet and not selected and 0 or 1) end
    if frame.GetFontString then self:Font(frame:GetFontString(),nil,selected and 'blue' or 'body') end
end
function U:Row(frame,index,selected)
    frame.mcrRowIndex=index
    self:Select(frame,selected,true)
    if not selected and index%2==0 then self:Raised(frame) end
    local hover=frame.GetHighlightTexture and frame:GetHighlightTexture()
    if hover and hover.SetVertexColor then hover:SetVertexColor(118/255,184/255,231/255,.16) end
end
function U:Header(frame)
    self:Raised(frame)
    if frame.GetFontString then self:Font(frame:GetFontString(),11,'gold') end
end
function U:Close(frame)
    if not frame or frame.mcrClose then return end
    local skin=E.GetModule and E:GetModule('Skins',true)
    if skin and skin.HandleCloseButton then
        if frame.SetText then frame:SetText('') end
        skin:HandleCloseButton(frame);frame.mcrClose=true
        if frame.SetHitRectInsets then frame:SetHitRectInsets(0,0,0,0) end
    end
end
function U:Window(win)
    self:Frame(win.Frm)
    if win.Frm.tex then win.Frm.tex:Hide() end
    local name=win.Nam or ''
    if name=='NxSocial' or name=='NxFav' or name=='NxEventsList' or name=='NxCombat' or name=='NxQuestList' or name:match('^NxGuide') then
        win.BAM=1;win.BAD=0
    end
    if win.Clo and win.BuC then self:Close(win.BuC.Frm) end
end
local function inputVisible(box)
    return not box.IsVisible or box:IsVisible()
end
function U:InputFocus(box,focused)
    local data=self.inputs[box];if not data then return end
    if focused~=nil then data.focused=focused==true end
    local active=(box.HasFocus and box:HasFocus() or not box.HasFocus and data.focused)
        and inputVisible(box) and data.keyboard~=false and data.mouse~=false and not data.disabled
        and (not data.owner or data.owner())
    local border=data.border or box.backdrop or box
    local old=data.active
    if old and (not active or old.frame~=border) then
        data.painting=true;old.frame:SetBackdropBorderColor(unpack(old.color));data.painting=nil;data.active=nil
    end
    if active and box.SetBlinkSpeed and not data.blinkConfigured then
        box:SetBlinkSpeed(.5);data.blinkConfigured=true
    end
    if active and border.GetBackdropBorderColor and border.SetBackdropBorderColor then
        if not data.active then
            local r,g,b,a=border:GetBackdropBorderColor()
            if r then data.active={frame=border,color={r,g,b,a or 1}} end
        end
        if data.active then
            data.painting=true;border:SetBackdropBorderColor(unpack(colors.blue));data.painting=nil
        end
    end
end
function U:InputLayer(box)
    local data=self.inputs[box];if not data or data.layering or not box.GetFrameLevel then return end
    data.layering=true
    local backdrop=box.backdrop;local parent=box:GetParent()
    local host=parent==backdrop and backdrop and backdrop:GetParent() or parent
    local minimum=host and host.GetFrameLevel and host:GetFrameLevel()+2 or 2
    if parent==backdrop then minimum=minimum+1 end
    local level=math.max(box:GetFrameLevel(),minimum)
    if backdrop then
        if backdrop.EnableMouse then backdrop:EnableMouse(false) end
        if backdrop.GetFrameLevel and backdrop.SetFrameLevel and backdrop:GetFrameLevel()~=level-1 then backdrop:SetFrameLevel(level-1) end
    end
    if box.SetFrameLevel and box:GetFrameLevel()~=level then box:SetFrameLevel(level) end
    data.layering=nil
end
function U:FocusInput(box,border,owner)
    local data=self.inputs[box]
    if not data then
        data={focused=box.HasFocus and box:HasFocus() or false,borders=setmetatable({},{__mode='k'})};self.inputs[box]=data
        if box.IsKeyboardEnabled then data.keyboard=box:IsKeyboardEnabled() end
        if box.IsMouseEnabled then data.mouse=box:IsMouseEnabled() end
        if box.IsEnabled then data.disabled=not box:IsEnabled() end
        local function refresh() U:InputFocus(box) end
        box:HookScript('OnEditFocusGained',function() U:InputFocus(box,true) end)
        box:HookScript('OnEditFocusLost',function() U:InputFocus(box,false) end)
        box:HookScript('OnHide',function()
            U:InputFocus(box,false)
            if box.ClearFocus then box:ClearFocus() end
        end)
        box:HookScript('OnShow',function() U:InputLayer(box);refresh() end)
        box:HookScript('OnEnter',refresh);box:HookScript('OnLeave',refresh)
        if hooksecurefunc then
            for _,method in ipairs({'EnableKeyboard','EnableMouse'}) do
                if box[method] then
                    local key=method=='EnableKeyboard' and 'keyboard' or 'mouse'
                    hooksecurefunc(box,method,function(_,enabled)
                        data[key]=enabled~=false and enabled~=0
                        if not data[key] and box.ClearFocus then box:ClearFocus() end
                        refresh()
                    end)
                end
            end
            if box.Disable then hooksecurefunc(box,'Disable',function()data.disabled=true;box:ClearFocus();refresh()end) end
            if box.Enable then hooksecurefunc(box,'Enable',function()data.disabled=nil;refresh()end) end
            if box.SetFrameLevel then hooksecurefunc(box,'SetFrameLevel',function()U:InputLayer(box)end)end
            if box.SetParent then hooksecurefunc(box,'SetParent',function()U:InputLayer(box);refresh()end)end
        end
    end
    if border then data.border=border end
    if owner then data.owner=owner end
    local target=data.border or box.backdrop or box
    if target.GetBackdropBorderColor and target.SetBackdropBorderColor and not data.borders[target] and hooksecurefunc then
        data.borders[target]=true
        hooksecurefunc(target,'SetBackdropBorderColor',function(_,r,g,b,a)
            if data.painting then return end
            -- Preserve a real theme refresh while keeping the focus border
            -- visible across native hover/profile callbacks.
            if data.active and data.active.frame==target then data.active.color={r,g,b,a or 1} end
            U:InputFocus(box)
        end)
    end
    self:InputLayer(box);self:InputFocus(box)
end
function U:Edit(box,border,owner)
    local skin=E.GetModule and E:GetModule('Skins',true)
    if box.mcrEditRevision~=self.revision then
        if box.StripTextures then box:StripTextures() end
        if skin and skin.HandleEditBox then skin:HandleEditBox(box) else self:Frame(box) end
        box.mcrEditRevision=self.revision
        if box.SetTextInsets then box:SetTextInsets(5,5,0,0) end
    end
    self:Font(box)
    self:FocusInput(box,border,owner)
end
function U:Label(parent,text,size,role)
    local font=parent:CreateFontString(nil,'OVERLAY')
    self:Font(font,size or 11,role);font:SetJustifyH('LEFT');font:SetJustifyV('TOP');font:SetText(text or '')
    return font
end
function U:TextHeight(font,text,width)
    font:SetWidth(math.max(1,width));font:SetHeight(0)
    if font.SetWordWrap then font:SetWordWrap(true) end
    if font.SetNonSpaceWrap then font:SetNonSpaceWrap(true) end
    font:SetText(text or '')
    local height=math.max(1,font:GetStringHeight());font:SetHeight(height);return height
end
function U:ScrollEdit(box,scroll,measure)
    -- Keep the backdrop on the viewport, outside the scroll child's render
    -- surface. An EditBox's opaque backdrop child can cover its text there.
    if box.backdrop then box.backdrop:Hide() end
    self:Frame(scroll);self:Font(box,11,'body');self:Font(measure,11,'body')
    box:SetFrameStrata(scroll:GetFrameStrata());box:SetFrameLevel(scroll:GetFrameLevel()+1)
    box:ClearAllPoints();box:SetPoint('TOPLEFT',scroll,'TOPLEFT',0,0)
    box:SetWidth(math.max(1,scroll:GetWidth()-4))
    if box.SetTextInsets then box:SetTextInsets(5,5,5,5) end
    local height=self:TextHeight(measure,box:GetText(),math.max(1,box:GetWidth()-10))+10
    box:SetHeight(math.max(scroll:GetHeight(),height));scroll:UpdateScrollChildRect()
    self:FocusInput(box,scroll)
end
function U:NewButton(parent,text,click)
    local button=CreateFrame('Button',nil,parent)
    button:SetHeight(24)
    local label=button:CreateFontString(nil,'OVERLAY');button:SetFontString(label);label:SetPoint('CENTER')
    button:SetText(text);self:Button(button)
    if click then button:SetScript('OnClick',click) end
    return button
end
function U:PlaceSidekick(frame,host,width,height)
    local sw,sh=UIParent:GetWidth(),UIParent:GetHeight()
    width=math.max(180,math.min(width,sw-24));height=math.max(120,math.min(height,sh-48))
    local right,left=host.GetRight and host:GetRight() or sw,host.GetLeft and host:GetLeft() or 0
    local onRight=sw-right>=width+8 or left<width+8 and sw-right>=left
    frame:ClearAllPoints()
    frame:SetPoint(onRight and 'TOPLEFT' or 'TOPRIGHT',host,onRight and 'TOPRIGHT' or 'TOPLEFT',onRight and 8 or -8,0)
    frame:SetWidth(width);frame:SetHeight(height);frame:SetClampedToScreen(true)
    return width,height
end
function U:Refresh()
    self.revision=self.revision+1
    for font,data in pairs(self.fonts) do self:Font(font,data.size,data.role) end
    if MCR.SocialViews and MCR.SocialViews.root then MCR.SocialViews.dirty=true end
    if MCR.MinimapDock then MCR.MinimapDock:RequestLayout() end
    if MCR.FavoritesWindow then MCR.FavoritesWindow:ProfileChanged() end
    if MCR.Spellbook then MCR.Spellbook:ProfileChanged() end
    for box in pairs(self.inputs) do self:InputLayer(box);self:InputFocus(box) end
end

-- Carbonite-only AceGUI types retain native callbacks, focus manager and
-- pooling. Shared EditBox constructors and other addons are left untouched.
function U:RegisterInputWidgets()
    local gui=E.Libs and E.Libs.AceGUI or LibStub and LibStub('AceGUI-3.0',true)
    if not gui or not gui.GetWidgetVersion or not gui.RegisterWidgetType or not gui:GetWidgetVersion(MortoizeNativeWidget(gui,'EditBox')) then return end
    for _,spec in ipairs({{'MCRInput','EditBox'},{'MCRMultilineInput','MultiLineEditBox'},{'MCRSlider','Slider'}}) do
        local name,base=spec[1],spec[2]
        if not gui:GetWidgetVersion(name) and gui:GetWidgetVersion(MortoizeNativeWidget(gui,base)) then
            gui:RegisterWidgetType(name,function()
                local widget=gui:Create(MortoizeNativeWidget(gui,base));widget.type=name
                local box=widget.editbox or widget.editBox
                local acquire,release,setParent,setDisabled=widget.OnAcquire,widget.OnRelease,widget.SetParent,widget.SetDisabled
                local function style()
                    if base=='Slider' then U:FocusInput(box,box,function()return widget.mcrInputAcquired end)
                    elseif base=='EditBox' then U:Edit(box,nil,function()return widget.mcrInputAcquired end)
                    else
                        local viewport=widget.scrollBG or widget.scrollFrame or widget.scrollframe
                        if viewport then U:Frame(viewport) end
                        U:Font(box);U:FocusInput(box,viewport,function()return widget.mcrInputAcquired end)
                    end
                end
                widget.OnAcquire=function(self)self.mcrInputAcquired=true;acquire(self);style()end
                widget.OnRelease=function(self)
                    self.mcrInputAcquired=nil;box:ClearFocus();U:InputFocus(box,false)
                    if release then release(self) end
                end
                widget.SetParent=function(self,parent)setParent(self,parent);U:InputLayer(box);U:InputFocus(box)end
                widget.SetDisabled=function(self,value)
                    setDisabled(self,value)
                    local data=U.inputs[box];if data then data.disabled=value==true end
                    if value then box:ClearFocus()end
                    U:InputFocus(box)
                end
                return widget
            end,1)
        end
    end
    if gui:GetWidgetVersion('ColorPicker-ElvUI') and not gui:GetWidgetVersion('MCRColorPicker') then
        gui:RegisterWidgetType('MCRColorPicker',function()
            local widget=gui:Create('ColorPicker-ElvUI');widget.type='MCRColorPicker'
            local release=widget.OnRelease
            widget.frame:HookScript('OnClick',function()
                if not widget.disabled and ColorPickerFrame and ColorPickerFrame:IsShown() then U:ColorInputs(widget) end
            end)
            widget.OnRelease=function(self)
                if U.colorWidget==self then U:ColorInputs() end
                if release then release(self)end
            end
            return widget
        end,1)
    end
    return gui
end
function U:InputOptions(option)
    local gui=self:RegisterInputWidgets();if not gui then return end
    local function visit(node)
        if node.type=='input' and not node.dialogControl and not node.control then
            local name=node.multiline and 'MCRMultilineInput' or 'MCRInput'
            if gui:GetWidgetVersion(name) then node.dialogControl=name end
        elseif node.type=='range' and not node.dialogControl and not node.control and gui:GetWidgetVersion('MCRSlider') then
            node.dialogControl='MCRSlider'
        elseif node.type=='color' and not node.dialogControl and not node.control and gui:GetWidgetVersion('MCRColorPicker') then
            node.dialogControl='MCRColorPicker'
        end
        for _,child in pairs(node.args or {})do visit(child)end
    end
    visit(option)
end
function U:ColorInputs(widget)
    self.colorWidget=widget;self.colorFunction=widget and ColorPickerFrame.func or nil
    local function owned()return U.colorWidget and ColorPickerFrame.func==U.colorFunction end
    if not self.colorHideHook and ColorPickerFrame then
        self.colorHideHook=true;ColorPickerFrame:HookScript('OnHide',function()U:ColorInputs()end)
    end
    for _,suffix in ipairs({'R','G','B','H','A'}) do
        local box=_G['ColorPPBox'..suffix]
        if box then
            if widget then self:FocusInput(box,nil,owned)
            elseif self.inputs[box] then self:InputFocus(box) end
        end
    end
end
function U:RefreshInputOwners()
    for box,data in pairs(self.inputs)do if data.owner then self:InputFocus(box)end end
end
function U:SocialInputOwner()
    local social=Nx.Soc
    return social and social.Win1 and social.Win1:IsShown() and social.FFH
        and FriendsFrame and FriendsFrame:GetParent()==social.FFH
end
function U:NativeSocialInputs()
    local viewports={GuildInfoEditBox='GuildInfoFrameScrollFrame',AddFriendNoteEditBox='AddFriendNoteFrameScrollFrame',FriendsFriendsNoteEditBox='FriendsFriendsNoteFrameScrollFrame'}
    for _,name in ipairs({'FriendsFrameBroadcastInput','WhoFrameEditBox','GuildControlWithdrawGoldEditBox','GuildControlPopupFrameEditBox',
        'GuildControlWithdrawItemsEditBox','GuildInfoEditBox','AddFriendNameEditBox','AddFriendNoteEditBox','FriendsFriendsNoteEditBox'}) do
        local box=_G[name]
        if box then
            if not box.mcrNativeInput then
                box.mcrNativeInput=true
                box:HookScript('OnShow',function() U:NativeSocialInputs() end)
            end
            if self:SocialInputOwner() then
                local viewport=viewports[name] and _G[viewports[name]]
                if viewport then self:Frame(viewport);self:Font(box);self:FocusInput(box,viewport,function()return U:SocialInputOwner()end)
                else self:Edit(box,nil,function()return U:SocialInputOwner()end)end
            elseif self.inputs[box] then self:InputFocus(box) end
        end
    end
end
function U:MoverInputs()
    local popup,nudge=ElvUIMoverPopupWindow,ElvUIMoverNudgeWindow
    local function ownNudge()
        local dock=MCR.MinimapDock
        return nudge and dock and dock.frame and dock.frame.mover and nudge.child==dock.frame.mover
    end
    local function ownGrid()
        return popup and popup:IsShown() and UIDropDownMenu_GetSelectedValue
            and UIDropDownMenu_GetSelectedValue(ElvUIMoverPopupWindowDropDown)=='MCR_CARBONITE'
    end
    local grid=popup and _G[popup:GetName()..'EditBox']
    if grid then self:FocusInput(grid,nil,ownGrid)end
    for _,box in ipairs({nudge and nudge.xOffset,nudge and nudge.yOffset})do self:FocusInput(box,nil,ownNudge)end
end
if hooksecurefunc and E.UpdateNudgeFrame then hooksecurefunc(E,'UpdateNudgeFrame',function()U:MoverInputs()end)end
local inputLoader=CreateFrame('Frame');inputLoader:RegisterEvent('ADDON_LOADED')
inputLoader:SetScript('OnEvent',function(_,_,name)
    if name=='ElvUI_Options' then U:RegisterInputWidgets();if MCR.ready then MCR:BuildOptions()end end
end)
local window=Nx.Win.Cre
Nx.Win.Cre=function(self,...)
    local win=window(self,...);U:Window(win)
    for _,font in ipairs(win.TFS or {}) do U:Font(font,nil,'gold') end
    return win
end
local buttons=Nx.Win.CrB
function Nx.Win:CrB(...) local result=buttons(self,...);U:Window(self);return result end
local button=Nx.But.Cre
Nx.But.Cre=function(self,...)
    local result=button(self,...)
    if result.FSt then U:Button(result.Frm);U:Font(result.FSt) end
    return result
end
local update=Nx.But.Upd
Nx.But.Upd=function(self,...)
    update(self,...)
    if self.FSt and self.Frm and self.Frm.tex and self.Frm.SetTemplate then self.Frm.tex:Hide() end
end
local updateFonts=Nx.Fon.Upd
Nx.Fon.Upd=function(self,...)
    updateFonts(self,...)
    for name,data in pairs(self.Fon1 or {}) do U:Font(data.Fon,Nx:GGO()[name..'Size']) end
end
if E.UpdateFontTemplates and hooksecurefunc then hooksecurefunc(E,'UpdateFontTemplates',function() U:Refresh() end) end
-- Keep legacy edit/confirmation dialogs inside the same native ElvUI skin.
-- Never invoke their callbacks; only style this addon's currently shown popup.
if hooksecurefunc and type(StaticPopup_Show)=='function' then
    local socialPopups={ADD_FRIEND=true,SET_FRIENDNOTE=true,ADD_IGNORE=true,ADD_MUTE=true,ADD_GUILDMEMBER=true,
        SET_GUILDMOTD=true,ADD_GUILDRANK=true,SET_GUILDPLAYERNOTE=true,SET_GUILDOFFICERNOTE=true}
    hooksecurefunc('StaticPopup_Show',function(which)
        if which~='NxEdit' and which~='NxMsg' and not (socialPopups[which] and U:SocialInputOwner()) then return end
        for index=1,(STATICPOPUP_NUMDIALOGS or 4) do
            local popup=_G['StaticPopup'..index]
            if popup and popup.which==which and popup:IsShown() then
                U:Frame(popup)
                local name=popup:GetName()
                U:Font(popup.text or _G[name..'Text'],11)
                for n=1,3 do local b=popup['button'..n] or _G[name..'Button'..n];if b then U:Button(b) end end
                local box=popup.editBox or _G[name..'EditBox']
                if box then U:Edit(box,nil,function()
                    return popup.which=='NxEdit' or socialPopups[popup.which] and U:SocialInputOwner()
                end)end
            end
        end
    end)
end
