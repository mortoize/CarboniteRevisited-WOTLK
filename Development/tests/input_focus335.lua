-- Explicit C frame/focus/caret boundary for the original 3.3.5 Lua widgets.
-- This records blink requests; it does not render or animate a WoW caret.
local make=TestFrame
local focused
function TestFrame(...)
    local f=make(...)
    local fire=f.Fire
    function f:Fire(event,...)
        local saved=this;this=self;fire(self,event,...);this=saved
    end
    f.Point=f.SetPoint;f.Width=f.SetWidth;f.Height=f.SetHeight
    function f:Size(w,h)self:SetWidth(w);self:SetHeight(h or w)end
    function f:SetInside(frame)self.inside=frame end
    function f:GetBackdropBorderColor()return unpack(self.borderColor or {.2,.3,.4,.7})end
    function f:SetBackdropBorderColor(...)self.borderColor={...}end
    function f:SetBackdropColor(...)self.background={...}end
    local template=f.SetTemplate
    function f:SetTemplate(...)
        template(self,...)
        self:SetBackdropBorderColor(unpack(MCR.E.media.bordercolor or {.2,.3,.4,.7}))
    end
    function f:HasFocus()return self.focus==true end
    function f:SetFocus()
        if self.focus then return end
        if focused then focused:ClearFocus()end
        focused=self;self.focus=true;self:Fire('OnEditFocusGained')
    end
    function f:ClearFocus()
        if not self.focus then return end
        self.focus=false;if focused==self then focused=nil end;self:Fire('OnEditFocusLost')
    end
    function f:SetBlinkSpeed(value)self.blinkSpeed=value;self.blinkCalls=(self.blinkCalls or 0)+1 end
    function f:IsKeyboardEnabled()return self.keyboard~=false end
    function f:IsMouseEnabled()return self.mouseEnabled~=false end
    function f:HighlightText(first,last)self.selection={first,last}end
    function f:GetStringWidth()return #self:GetText()*6 end
    function f:SetCountInvisibleLetters()end
    function f:SetNumeric(value)self.numeric=value end
    function f:SetMaxBytes(value)self.maxBytes=value end
    function f:SetNumLetters()end
    function f:SetMultiLine(value)self.multiline=value end
    function f:SetOrientation()end
    function f:SetHitRectInsets()end
    function f:EnableMouseWheel()end
    function f:GetValue()return self.value or 0 end
    function f:SetThumbTexture()end
    function f:GetThumbTexture()return TestFrame(nil,self,'Texture')end
    function f:GetTexture()return self.texture end
    function f:SetTexture(v)self.texture=v end
    function f:SetTexCoord()end
    function f:SetVertexColor()end
    function f:SetDesaturated()end
    function f:SetDrawLayer()end
    function f:SetMinMaxValues(lo,hi)self.min=lo;self.max=hi end
    function f:SetValueStep(value)self.step=value end
    function f:GetVerticalScroll()return self.verticalScroll or 0 end
    function f:SetVerticalScroll(value)self.verticalScroll=value end
    function f:GetVerticalScrollRange()return 0 end
    function f:GetNumLetters()return #self:GetText()end
    function f:GetCursorPosition()return self.cursorPosition or 0 end
    return f
end
local create=CreateFrame
function CreateFrame(kind,name,parent,template)
    local f=create(kind,name,parent,template)
    if kind=='Button'and template and template:find('UIPanelButtonTemplate',1,true)and not f:GetFontString()then
        f:SetFontString(f:CreateFontString())
    end
    return f
end
function FocusBorder(frame,r,g,b,a)
    local x,y,z,w=frame:GetBackdropBorderColor()
    return math.abs(x-r)<1e-6 and math.abs(y-g)<1e-6 and math.abs(z-b)<1e-6 and math.abs((w or 1)-(a or 1))<1e-6
end
function FocusActive(box,border)
    local data=MCR and MCR.UI and MCR.UI.inputs and MCR.UI.inputs[box]
    return FocusBorder(border or data and data.border or box.backdrop or box,118/255,184/255,231/255,1)
end
function EditBox_ClearFocus(box)box:ClearFocus()end
function ChatEdit_InsertLink()end
function GetCursorInfo()end
function ClearCursor()end
function MouseIsOver()return false end
function PlaySound()end
function wipe(t)for k in pairs(t)do t[k]=nil end;return t end
table.wipe=wipe
geterrorhandler=function()return error end
ChatFontNormal='ChatFontNormal';GameFontHighlightSmall={GetFont=function()return 'font.ttf',11,''end}
ACCEPT='Accept';UNKNOWN='Unknown'
