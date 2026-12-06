-- Native mover methods run against a small geometric frame boundary.
local function geometry(f)
    function f:GetSize() return self:GetWidth(),self:GetHeight() end
    function f:Size(w,h)self:SetWidth(w);self:SetHeight(h)end
    function f:Point(point,relative,secondary,x,y)
        if type(relative)=='number' then x,y=relative,secondary;relative=self:GetParent();secondary=point
        elseif type(secondary)=='number' then x,y=secondary,x;secondary=point end
        if type(relative)=='string' then relative=_G[relative] end
        self:SetPoint(point,relative or self:GetParent(),secondary or point,tonumber(x) or 0,tonumber(y) or 0)
    end
    function f:GetRect()
        local w,h=self:GetWidth()*self:GetScale(),self:GetHeight()*self:GetScale()
        if self==UIParent then return 0,0,w,h end
        local point,parent,relative,x,y=self:GetPoint()
        if type(parent)=='string' then parent=_G[parent] end
        parent=parent or UIParent
        local l,b,pw,ph=parent:GetRect()
        local function anchor(p)
            return p:find('LEFT') and 0 or p:find('RIGHT') and 1 or .5,p:find('BOTTOM') and 0 or p:find('TOP') and 1 or .5
        end
        local ax,ay=anchor(relative);local sx,sy=anchor(point)
        return l+pw*ax+(tonumber(x) or 0)*self:GetScale()-w*sx,b+ph*ay+(tonumber(y) or 0)*self:GetScale()-h*sy,w,h
    end
    function f:GetLeft()return self:GetRect()end
    function f:GetBottom()local _,b=self:GetRect();return b end
    function f:GetRight()local l,_,w=self:GetRect();return l+w end
    function f:GetTop()local _,b,_,h=self:GetRect();return b+h end
    function f:GetCenter()local l,b,w,h=self:GetRect();return l+w/2,b+h/2 end
    function f:SetMovable(v)self.movable=v end
    function f:EnableMouseWheel(v)self.mouseWheel=v end
    function f:SetUserPlaced(v)self.userPlaced=v end
    function f:StartMoving()self.moving=true end
    function f:StopMovingOrSizing()self.moving=false end
    function f:GetAlpha()return self.alpha or 1 end
    function f:SetBackdropBorderColor(...)self.borderColor={...}end
    return f
end
local factory=TestFrame
function TestFrame(...)return geometry(factory(...))end
geometry(UIParent)
local E=MCR.E
E.UIParent=CreateFrame('Frame','ElvUIParent',UIParent)
E.UIParent:Size(UIParent:GetSize());E.UIParent:Point('CENTER',UIParent,'CENTER',0,0)
E.Libs={SimpleSticky={}};E.snapBars={E.UIParent};E.LayoutMoverPositions={ALL={}}
E.ConfigModeLayouts={'ALL','GENERAL'};E.ConfigModeLocalizedStrings={ALL='All',GENERAL='General'}
E.media.rgbvaluecolor={.46,.72,.91};E.db.general.stickyFrames=false
E.Round=function(_,v)return math.floor(v+.5)end
E.Print=function(self,message)self.lastPrint=message end
E.GetScreenQuadrant=function()return 'TOPRIGHT'end
E.UIFrameFadeIn=function(_,f,_,_,alpha)f:SetAlpha(alpha)end
E.UIFrameFadeOut=E.UIFrameFadeIn
function E:Grid_Show()
    if not ElvUIGrid then ElvUIGrid=CreateFrame('Frame','ElvUIGrid',UIParent) end
    ElvUIGrid:Show()
end
function E:Grid_Hide()if ElvUIGrid then ElvUIGrid:Hide()end end
function E:CreateMoverPopup()
    ElvUIMoverPopupWindow=CreateFrame('Frame','ElvUIMoverPopupWindow',UIParent)
    ElvUIMoverPopupWindowDropDown=CreateFrame('Frame','ElvUIMoverPopupWindowDropDown',ElvUIMoverPopupWindow)
end
function E:Config_CloseWindow()self.configClosed=true end
function UIDropDownMenu_SetSelectedValue(frame,value)frame.selectedValue=value end
IsControlKeyDown=function()return false end
ERR_NOT_IN_COMBAT='Not in combat'
