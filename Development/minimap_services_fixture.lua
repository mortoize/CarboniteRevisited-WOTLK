-- Native Frame/child Button contract and installed ElvUI Kill semantics.
-- FrameXML: wowgaming/3.3.5-interface-files Minimap.xml. No native game API runs.
local W=getmetatable(UIParent)
function W:SetParent(parent)
 if self.parent then for i,f in ipairs(self.parent.children)do if f==self then table.remove(self.parent.children,i);break end end end
 self.parent=parent;if parent then parent.children[#parent.children+1]=self end
end
function W:IsVisible()return self:IsShown()and(not self.parent or self.parent:IsVisible())end
function W:IsObjectType(kind)return self.kind==kind or kind=='Frame'and self.kind=='Button'end
function W:GetScale()return self.scale or 1 end
function W:SetScale(value)self.scale=value end
function W:GetFont()return self.face or'ProfileFont',self.fontSize or 11,self.flags or''end
function W:SetFont(face,size,flags)self.face,self.fontSize,self.flags=face,size,flags end
function W:UnregisterAllEvents()self.events={}end
function hooksecurefunc(object,key,callback)
 local fn=assert(object[key],key);object[key]=function(...)local result={fn(...)};callback(...);return unpack(result)end
end
Now=10;Locked=false
function GetTime()return Now end
function InCombatLockdown()return Locked end
function IsShiftKeyDown()return false end
Settings={};Options={MapMMButOwn=true}
MCR={E=ElvUI[1],UI={fonts={}}};MortoizeCarboniteRevisited=MCR
function MCR:Settings()return Settings end
function MCR.UI:NewButton(parent,text,callback)local f=CreateFrame('Button',nil,parent);f:SetText(text);f:SetScript('OnClick',callback);return f end
function MCR.UI:Font(f,size)f:FontTemplate(nil,size)end
MCR.E.HiddenFrame=CreateFrame('Frame',nil,UIParent);MCR.E.HiddenFrame:Hide()
function ElvUIKill(object)
 if object.UnregisterAllEvents then object:UnregisterAllEvents();object:SetParent(MCR.E.HiddenFrame)
 else object.Show=object.Hide end
 object:Hide()
end
Nx={Map={Doc={},MDF1=function()end},NXMiniMapBut={NXOnClick=function()end}}
function Nx:GGO()return Options end
function Nx.Map:GeM()return Map end
function Nx.Map:MBSU()end
Minimap=CreateFrame('Frame','Minimap',UIParent)
Map={Frm=CreateFrame('Frame',nil,UIParent),MaI3=1}
function Native(kind,name,w,h)
 local f=CreateFrame(kind,name,Minimap);f:SetSize(w or 32,h or 32)
 f:SetPoint('TOPLEFT',Minimap,'TOPLEFT',4,-5);f:SetScale(.9);return f
end
Native('Button','MCR_NXMiniMapBut')
Native('Frame','MiniMapTracking')
local tracking=CreateFrame('Button','MiniMapTrackingButton',MiniMapTracking)
tracking:RegisterEvent('MINIMAP_UPDATE_TRACKING')
tracking:SetScript('OnClick',function()DropdownOpened=(DropdownOpened or 0)+1 end)
tracking:SetScript('OnEvent',function()TrackingUpdates=(TrackingUpdates or 0)+1 end)
Native('Frame','MiniMapInstanceDifficulty',38,46):Hide()
MiniMapInstanceDifficulty:RegisterEvent('PLAYER_DIFFICULTY_CHANGED')
MiniMapInstanceDifficulty:SetScript('OnEvent',function(self)if InInstance then self:Show()else self:Hide()end end)
Native('Button','LibDBIcon10_Test')
function Clock()
 local f=Native('Button','TimeManagerClockButton',56,20)
 TimeManagerClockTicker=f:CreateFontString();TimeManagerClockTicker:SetText('12:34');f:SetScript('OnClick',function()ClockClicked=true end)
 ElvUIKill(f);return f
end
function Tick()Now=Now+6;MCR.MinimapDock:Tick(Map)end

function W:GetNumChildren()return select("#",self:GetChildren())end
