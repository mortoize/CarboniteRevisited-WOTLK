max=math.max;min=math.min;UISpecialFrames={};fighting=false
function InCombatLockdown()return fighting end
function GetScreenWidth()return 1920 end
function GetScreenHeight()return 1080 end
local count=0
function TestFrame(name,parent)
 count=count+1
 local f={name=name,parent=parent,width=384,height=512,scale=1,visible=true,hooks={},scripts={},points={}}
 function f:GetWidth()return self.width end
 function f:GetHeight()return self.height end
 function f:SetWidth(v) local old=self.width;self.width=v;if old~=v then self:Fire('OnSizeChanged',v,self.height) end end
 function f:SetHeight(v)local old=self.height;self.height=v;if old~=v then self:Fire('OnSizeChanged',self.width,v) end end
 function f:SetScale(v)self.scale=v end
 function f:GetScale()return self.scale end
 function f:GetName()return self.name end
 function f:SetParent(v)self.parent=v end
 function f:GetParent()return self.parent end
 function f:SetPoint(...) local p={...};if #p==3 and type(p[2])=='number' then p={p[1],UIParent,p[1],p[2],p[3]} end;self.point=p;self.points[#self.points+1]=p end
 function f:GetPoint(i)return unpack(self.points[i or 1] or {'TOPLEFT',UIParent,'TOPLEFT',100,-100}) end
 function f:GetNumPoints()return #self.points end
 function f:ClearAllPoints()self.points={} end
 function f:Show()self.visible=true end
 function f:Hide()self.visible=false end
 function f:IsShown()return self.visible end
 function f:IsVisible()return self.visible end
 function f:SetScript(e,fn)self.scripts[e]=fn end
 function f:HookScript(e,fn)self.hooks[e]=self.hooks[e] or {};table.insert(self.hooks[e],fn) end
 function f:Fire(e,...)if self.scripts[e]then self.scripts[e](self,...) end;for _,fn in ipairs(self.hooks[e]or {})do fn(self,...)end end
 function f:SetMinResize(w,h)self.minW=w;self.minH=h end
 function f:SetClampedToScreen(v)self.clamped=v end
 function f:SetAlpha(v)self.alpha=v end
 function f:SetToplevel()end
 function f:RegisterEvent()end
 function f:GetFrameLevel()return self.level or 5 end
 function f:SetFrameLevel(v)self.level=v end
 function f:EnableMouse(v)self.mouseEnabled=v end
 function f:SetNormalTexture(v)self.normal=v end
 function f:SetHighlightTexture(v)self.highlight=v end
 function f:SetPushedTexture(v)self.pushed=v end
 function f:StartSizing(v)self.sizing=v end
 function f:StopMovingOrSizing()self.sizing=nil;self.stops=(self.stops or 0)+1 end
 function f:Raise()end
 return f
end
function FrameCount()return count end
UIParent=TestFrame('UIParent');UIParent.width=1920;UIParent.height=1080
FriendsFrame=TestFrame('FriendsFrame',UIParent);FriendsFrame:SetPoint('TOPLEFT',UIParent,'TOPLEFT',111,-99)
FriendsFrameCloseButton=TestFrame('FriendsFrameCloseButton',FriendsFrame)
CreateFrame=function(_,name,parent) local f=TestFrame(name,parent);if name then _G[name]=f end;table.insert(frames,f);return f end
MCR=MortoizeCarboniteRevisited;MCR.ready=true
local settings={elvSkin=true,elvFonts=true}
function MCR:Settings()return settings end
function MCR:BuildOptions()self.E.Options={args={carboniteRevisited={args={social={args={}}}}}} end
local options={SocialEnable=true}
function Nx:GGO()return options end
Nx.CuC={W={NxSocial={X=150,Y=120,W=-.5,H=-.64,Mode='',S=1}},Q={personalQuest=true}}
function Nx.Win:Cre(name)
 local f=TestFrame(name,UIParent)
 local title={SetWidth=function()end,SetText=function(self,s)self.text=s end,SetHeight=function()end,SetFont=function()end}
 local win=setmetatable({Frm=f,SaD=Nx.CuC.W.NxSocial,Nam=name,BoW=2,BoH=2,TiH=12,ToH=14,BuW=30,TFS={title},ChF={},LoD=true,LaM=false},{__index=Nx.Win})
 Nx.Win.Win2=Nx.Win.Win2 or {};Nx.Win.Win2[win]=true
 return win
end
function Nx.Win:CrB()end
function Nx.Win:SeU(owner,fn)self.owner=owner;self.user=fn end
function Nx.Win:RegisterEvent()end
function Nx.Win:Show(on)if on==false then self.Frm:Hide()else self.Frm:Show()end end
function Nx.Win:IsShown()return self.Frm:IsShown()end
function Nx.Win:SFS()end
Nx.TaB.GetHeight=function()return 24 end
function Nx.TaB:Cre(_,parent)
 local bar={Frm=TestFrame('Tabs',parent),tabs={}}
 function bar:SeU(owner,fn)self.owner=owner;self.fn=fn end
 function bar:AdT1(label,index)self.tabs[index]=label end
 function bar:Sel1(index)self.fn(self.owner,index)end
 function bar:Enable()end
 return bar
end
function Nx.Soc.Lis:Cre()
 local lis={Frm=TestFrame('SocialList',Nx.Soc.Win1.Frm),Col={}}
 for i=1,6 do lis.Col[i]={Wid=i==6 and 500 or 80}end
 function lis:SeS(w,h)self.Frm:SetWidth(w);self.Frm:SetHeight(h)end
 function lis:Upd()end
 self.Lis=lis;self.FriendsFrame=FriendsFrame
 Nx.Soc.Win1:Att(lis.Frm,0,1,0,-24)
end
function Nx.Soc.Lis:Upd()end
function Nx.Soc.Lis:Up_()end
function Nx.Soc:SBT2()end
