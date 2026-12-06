local factory=TestFrame
function UIParent:GetEffectiveScale()return self:GetScale()end
function wipe(t)for key in pairs(t)do t[key]=nil end;return t end
function TestFrame(...)
    local f=factory(...)
    function f:SetAllPoints(parent)self.allPoints=parent or self:GetParent()end
    function f:SetFontObject(name)self.fontObject=name;self:SetFont('native-font',11,'OUTLINE')end
    function f:SetBlendMode(mode)self.blendMode=mode end
    function f:GetStringWidth()return #self:GetText()*6 end
    if not f:IsObjectType('FontString')then function f:GetStringHeight()return 11 end end
    function f:SetTextInsets(...)self.insets={...}end
    function f:EnableMouseWheel(value)self.mouseWheel=value end
    function f:SetBackdropColor(...)self.backdropColor={...}end
    function f:SetBackdropBorderColor(...)self.borderColor={...}end
    function f:SetOrientation(value)self.orientation=value end
    function f:SetMinMaxValues(a,b)self.minValue=a;self.maxValue=b end
    function f:SetValueStep(value)self.valueStep=value end
    function f:GetValue()return self.value end
    local texture=f.CreateTexture
    function f:CreateTexture(...)
        local t=texture(self,...)
        function t:SetTexture(...)self.texture={...}end
        function t:SetVertexColor(...)self.vertex={...}end
        return t
    end
    return f
end
Nx.Fon.GeH=function()return 11 end
Nx.Fon.GeO=function()return 'NxFontM'end
Nx.Lis.SaD={};Nx.Lis.Lis1={}
function Nx.Win:STLH(height)self.TLH=height;self.TiH=height+2;self.ToH=height+4 end
function Nx.Win:STXO(value)self.STX=value end

function LegacyList(parent,columns)
    Nx.Lis:SCF1('FontM',16)
    local list=Nx.Lis:Cre(false,0,0,320,180,parent)
    for i,name in ipairs(columns)do list:CoA(name,i,60)end
    return list
end
function LegacyWindow(name)
    local frame=CreateFrame('Frame',name,UIParent);frame:SetWidth(800);frame:SetHeight(540)
    local win={Nam=name,Frm=frame,ToH=20,TFS={frame:CreateFontString()},ChF={}}
    setmetatable(win,{__index=Nx.Win});frame.NxW=win
    return win
end
