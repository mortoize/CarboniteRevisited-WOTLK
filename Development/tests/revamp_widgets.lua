-- Narrow 3.3.5 frame contract; names remain immutable when Lua fields change.
local original=TestFrame
local function nop() end
function TestFrame(name,parent,kind)
    local f=original(name,parent);f.nativeName=name;f.kind=kind or 'Frame';f.strata='MEDIUM';f.enabled=true
    function f:GetName() return self.nativeName end
    function f:GetScript(event) return self.scripts[event] end
    function f:IsVisible()
        if not self:IsShown() then return false end
        local parent=self:GetParent()
        return not parent or not parent.IsVisible or parent:IsVisible()
    end
    function f:GetFrameStrata() return self.strata end
    function f:SetFrameStrata(value) self.strata=value end
    function f:SetText(text)
        local changed=self.text~=tostring(text or '');self.text=tostring(text or '')
        if self.fontString then self.fontString:SetText(self.text) end
        if changed then self:Fire('OnTextChanged',false) end
    end
    function f:GetText() return self.text or '' end
    function f:UserText(text) self:SetText(text);self:Fire('OnTextChanged',true) end
    function f:SetCursorPosition(value) self.cursorPosition=value end
    function f:SetFontString(font) self.fontString=font end
    function f:GetFontString() return self.fontString end
    function f:SetFont(face,size,flags) self.face=face;self.fontSize=size;self.fontFlags=flags end
    function f:GetFont() return self.face or 'font.ttf',self.fontSize or 11,self.fontFlags or '' end
    function f:FontTemplate(face,size,flags) self:SetFont(face or MCR.E.media.normFont,size or 11,flags or 'OUTLINE') end
    function f:SetTextColor(...) self.textColor={...} end
    function f:SetTemplate(template) self.template=template;self.backdropInfo={bgFile='elvui-blank',edgeFile='elvui-blank'} end
    function f:SetBackdrop(value) self.backdropInfo=value end
    function f:GetBackdrop() return self.backdropInfo end
    function f:CreateFontString() local font=TestFrame(nil,self,'FontString');font:SetHeight(12);font:SetWidth(0);return font end
    function f:CreateTexture() local t=TestFrame(nil,self,'Texture');t.SetTexture=nop;t.SetTexCoord=nop;t.SetVertexColor=nop;return t end
    function f:Enable() self.enabled=true end
    function f:Disable() self.enabled=false end
    function f:IsEnabled() return self.enabled end
    function f:SetAutoFocus(value) self.autoFocus=value end
    function f:SetMaxLetters(value) self.maxLetters=value end
    function f:SetFocus()
        if self.focus then return end
        self.focus=true;self:Fire('OnEditFocusGained')
    end
    function f:ClearFocus()
        if not self.focus then return end
        self.focus=false;self:Fire('OnEditFocusLost')
    end
    function f:HasFocus() return self.focus or false end
    function f:EnableKeyboard(value) self.keyboard=value end
    function f:SetJustifyH(value) self.justifyH=value end
    function f:SetJustifyV(value) self.justifyV=value end
    function f:SetWordWrap(value) self.wordWrap=value end
    function f:SetNonSpaceWrap(value) self.nonSpaceWrap=value end
    function f:SetTextInsets(...) self.insets={...} end
    function f:GetStringHeight()
        local text=self:GetText():gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')
        local chars=math.max(1,math.floor(self:GetWidth()/6));local lines=0
        for line in (text..'\n'):gmatch('(.-)\n')do lines=lines+math.max(1,math.ceil(#line/chars))end
        return (self.wordWrap and lines or 1)*(self.fontSize or 11)
    end
    function f:LockHighlight() self.locked=true end
    function f:UnlockHighlight() self.locked=false end
    function f:SetValue(value) self.value=value end
    function f:SetScrollChild(child) self.scrollChild=child end
    function f:GetEffectiveScale() return self.scale end
    function f:GetChildren()
        local children={};for _,c in ipairs(frames) do if c.parent==self and c.kind~='FontString' and c.kind~='Texture' then children[#children+1]=c end end
        return unpack(children)
    end
    function f:IsObjectType(typ) return self.kind==typ or typ=='Frame' and self.kind~='FontString' and self.kind~='Texture' end
    f.RegisterForClicks=nop;f.RegisterForDrag=nop
    return f
end
function CreateFrame(kind,name,parent,template)
    local f=TestFrame(name,parent,kind);table.insert(frames,f);if name then _G[name]=f end
    if kind=='ScrollFrame'then
        function f:UpdateScrollChildRect()self.scrollRange=math.max(0,(self.scrollChild and self.scrollChild:GetHeight()or 0)-self:GetHeight())end
        function f:SetVerticalScroll(value)self.verticalScroll=math.max(0,math.min(value,self.scrollRange or 0))end
        function f:GetVerticalScroll()return self.verticalScroll or 0 end
    end
    if template and template:find('ScrollFrame') and name then _G[name..'ScrollBar']=TestFrame(name..'ScrollBar',f,'Slider') end
    return f
end
function hooksecurefunc(object,name,callback)
    if type(object)=='string' then callback=name;name=object;object=_G end
    local fn=object[name];object[name]=function(...)local result={fn(...)};callback(...);return unpack(result)end
end
function FauxScrollFrame_Update(frame,total,visible,height) frame.total=total;frame.visibleRows=visible;frame.rowHeight=height end
function FauxScrollFrame_GetOffset(frame) return frame.offset or 0 end
function FauxScrollFrame_OnVerticalScroll(frame,value,height,update) frame.offset=math.floor(value/height);update() end
function UIDropDownMenu_SetWidth(frame,width) frame.menuWidth=width end
function UIDropDownMenu_Initialize(frame,fn) frame.initialize=fn;if fn then fn(frame,nil,frame.menuList) end end
function UIDropDownMenu_SetText(frame,text) frame.menuText=text end
function UIDropDownMenu_CreateInfo() return {} end
function UIDropDownMenu_AddButton() end
function CloseDropDownMenus() end
function GetRealmName() return 'Realm' end
function GetGuildInfo() return 'Guild' end
function GetGuildRosterMOTD() return 'MotD' end
function GetNumGuildMembers() return 60 end
function GetGuildRosterInfo(i) return 'Member'..i,'Raider',2,80,'Mage','Dalaran','Public '..i,'Officer '..i,true,0,'MAGE' end
function CanEditMOTD() return true end
function CanEditPublicNote() return true end
function CanEditOfficerNote() return true end
function CanViewOfficerNote() return true end
function GetGuildRosterShowOffline() return showOffline or false end
function SetGuildRosterShowOffline(value) showOffline=value end
function GuildRoster() end
function UnitName(unit) return unit=='player' and 'Self' or nil end
function GetNumRaidMembers() return 25 end
function GetRaidRosterInfo(i) return 'Raider'..i,i==1 and 2 or 0,math.ceil(i/5),80,'Mage','MAGE','Dalaran',true,false,'' end
function UnitGUID(unit) return 'GUID'..unit end
function IsRaidLeader() return true end
function IsRaidOfficer() return false end
function GetNumPartyMembers() return 4 end
function IsPartyLeader() return true end
function HasLFGRestrictions() return false end
function SetRaidSubgroup() end
function SwapRaidSubgroup() end
function GetCursorPosition() return 300,300 end
function ChatFrame_SendTell() end
function InviteUnit() end
GameTooltip={SetOwner=nop,SetText=nop,AddLine=nop,Show=nop,Hide=nop}
MCR.E.db.general={fontSize=11,fontStyle='OUTLINE'}
MCR.E.media.textcolor={.9,.9,.9};RAID_CLASS_COLORS={MAGE={r=.4,g=.7,b=1}}
MCR.E.GetModule=function() return {HandleButton=function(_,f)f.nativeButton=true end,HandleEditBox=function(_,f)f.nativeEdit=true end,HandleScrollBar=nop,HandleDropDownBox=nop} end

-- These native roots predate the enhanced CreateFrame fixture.
for _,frame in ipairs({UIParent,FriendsFrame,FriendsFrameCloseButton}) do
    function frame:GetFrameStrata() return self.strata or 'MEDIUM' end
    function frame:SetFrameStrata(value) self.strata=value end
    function frame:IsVisible()
        if not self:IsShown() then return false end
        local parent=self:GetParent()
        return not parent or not parent.IsVisible or parent:IsVisible()
    end
end
function getglobal(name) return _G[name] end
