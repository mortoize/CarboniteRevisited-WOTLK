-- Explicit C/widget boundary. Native Lua secure actions run separately in tests.
COMBAT=false;SECURE=false;NOW=1;CASTS={};PICKUPS={};INSERTS={};MODS={};PETGUID='Pet-A';CLASS='DEATHKNIGHT'
function GetTime()return NOW end
function InCombatLockdown()return COMBAT end
function UnitGUID(unit)return unit=='pet'and PETGUID or 'Player-A'end
function UnitClass()return 'Death Knight',CLASS end
function UnitLevel()return 80 end
function GetCVarBool()return ALLRANKS==true end
function SetCVar(name,v)ALLRANKS=v==1 or v==true end
function IsModifiedClick(k)if not k then return next(MODS)~=nil end;return MODS[k]end
function IsAltKeyDown()return false end;function IsControlKeyDown()return false end;function IsShiftKeyDown()return false end
function UnitCanAttack()return false end;function UnitCanAssist()return false end;function UnitExists(unit)return unit~='pet'or PETGUID~=nil end
function UnitHasVehicleUI()return false end
function SpellCanTargetItem()return false end
strmatch=string.match;strsub=string.sub;strlower=string.lower;gsub=string.gsub;strlen=string.len;ceil=math.ceil;tinsert=table.insert;tremove=table.remove
function SecureCmdOptionParse(s)return s end
function CastSpellByID(id,unit)table.insert(CASTS,{id=id,unit=unit})end
function CastSpellByName(name,unit)table.insert(CASTS,{name=name,unit=unit})end
function RunMacroText(text)assert(text:match('^/petautocasttoggle '));SecureCmdList.PET_AUTOCASTTOGGLE(text:sub(20))end
function PickupSpell(slot,book)table.insert(PICKUPS,{slot=slot,book=book})end
function ChatEdit_InsertLink(s)table.insert(INSERTS,s)end
function GetSpellName(slot,book)local s=(book=='pet'and PETSPELLS or SPELLS)[slot];if s then return s.name,s.rank or ''end end
function GetSpellTexture(slot,book)local n=GetSpellName(slot,book);if n then return 'Interface/Icons/'..n end end
function GetSpellLink(slot,book)local s=(book=='pet'and PETSPELLS or SPELLS)[slot];if s then return '|Hspell:'..s.id..'|h['..s.name..']|h',s.trade end end
function IsPassiveSpell(slot,book)local s=(book=='pet'and PETSPELLS or SPELLS)[slot];return s and s.passive end
function GetSpellCooldown()return 0,0,1 end
function IsSelectedSpell(slot,book)return slot==SELECTED and book=='spell'end
function GetSpellAutocast(slot,book)local s=book=='pet'and PETSPELLS[slot];if s then return s.auto,s.on end end
function ToggleSpellAutocast(name)
    for _,s in ipairs(PETSPELLS)do if name==s.name or name==s.name..'('..(s.rank or '')..')'then assert(s.auto);s.on=not s.on;return end end
    error('Wrong pet target '..tostring(name))
end
function HasPetSpells()if PETGUID then return #PETSPELLS,'PET'end end
function GetNumSpellTabs()return #SPELLTABS end
function GetSpellTabInfo(i)local s=SPELLTABS[i];if s then return s.name,'tab',s.offset,s.count,s.highOffset,s.highCount end end
function GetKnownSlotFromHighestRankSlot(slot)return HIGHEST[slot]end
function CooldownFrame_SetTimer(f,...)f.timer={...}end
function AutoCastShine_AutoCastStart(f)f.shining=true end
function AutoCastShine_AutoCastStop(f)f.shining=false end
function PlaySound()end
function MultiActionBar_ShowAllGrids()GRID=true end
function MultiActionBar_HideAllGrids()GRID=false end
function UpdateMicroButtons()end
SPELLS={};SPELLTABS={};HIGHEST={};PETSPELLS={{name='Claw',id=501,auto=true,on=true},{name='Gnaw',id=502},{name='Leap',id=503}}
local function tab(name,count)
    local row={name=name,offset=#SPELLS,count=count,highOffset=#HIGHEST,highCount=0}
    for i=1,count do
        local s={name=name..' Spell '..i,id=1000+#SPELLS+1}
        if name=='Frost'and i<=5 then s.name='Icy Touch';s.rank='Rank '..i;s.lower=i<5 end
        if i==count then s.passive=true end
        if name=='General'and i==1 then s.name='Engineering';s.trade='|Htrade:engineering|h[Engineering]|h'end
        SPELLS[#SPELLS+1]=s
        if not s.lower then HIGHEST[#HIGHEST+1]=#SPELLS;row.highCount=row.highCount+1 end
    end
    SPELLTABS[#SPELLTABS+1]=row
end
tab('General',4);tab('Frost',29);tab('Unholy',4)
LOCALIZED_CLASS_NAMES_MALE={DEATHKNIGHT='Death Knight',WARRIOR='Warrior',ROGUE='Rogue'}
MCR.E.TexCoords={0,1,0,1};UISpecialFrames={};SECURE_STATES={};SECURE_BINDINGS={}
local make=TestFrame
function TestFrame(name,parent,kind)
    local f=make(name,parent,kind);f.attrs={};f.refs={};f.secureWraps={}
    local inheritedFire=f.Fire
    function f:Fire(event,...)
        local wrap=self.secureWraps[event]
        if wrap then local result=self:ProtectedBody(wrap.body,wrap.header,...)if result==false then return end end
        return inheritedFire(self,event,...)
    end
    function f:WrapScript(frame,event,body)frame.secureWraps[event]={body=body,header=self}end
    function f:ProtectedBody(body,header,...)
        local env={IsModifiedClick=IsModifiedClick,UnitExists=UnitExists,control={RunAttribute=function(_,key)return header:Snippet(key)end}}
        local factory=assert(loadstring('return function(self,button,down,newstate) '..body..' end'));setfenv(factory,env)
        local fn=factory();local old=SECURE;SECURE=true;local result=fn(self,...);SECURE=old;return result
    end
    function f:Click(button)if self:IsEnabled()then Click(self,button)end end
    function f:SetSize(w,h)self:SetWidth(w);self:SetHeight(h)end
    function f:SetAllPoints(p)p=p or self.parent;self:SetWidth(p:GetWidth());self:SetHeight(p:GetHeight())end
    function f:SetMovable(v)self.movable=v end;function f:SetResizable(v)self.resizable=v end
    function f:SetChecked(v)self.checked=v end;function f:GetChecked()return self.checked end
    function f:SetBlendMode()end;function f:StartMoving()self.moving=true end
    function f:GetCenter()return self:GetWidth()/2+50,self:GetHeight()/2+50 end
    function f:GetLeft()return 500 end;function f:GetRight()return 500+self:GetWidth()end
    function f:GetTextColor()return unpack(self.textColor or {1,1,1,1})end
    function f:SetAttribute(k,v)assert(not COMBAT or SECURE,'insecure attribute mutation in combat');self.attrs[k]=v end
    function f:GetAttribute(a,b,c)
        if not b then return self.attrs[a]end
        return self.attrs[a..b..c]or self.attrs['*'..b..c]or self.attrs[a..b..'*']or self.attrs['*'..b..'*']or self.attrs[b..c]or self.attrs[b]
    end
    function f:SetFrameRef(k,v)self.refs[k]=v end;function f:GetFrameRef(k)return self.refs[k]end
    function f:ClearBindings()SECURE_BINDINGS[self]=nil end
    function f:SetBindingClick(_,key,button)SECURE_BINDINGS[self]={key=key,button=button}end
    local function snippet(self,key,newstate)
        local code=self.attrs[key];if not code then return end
        return self:ProtectedBody(code,self,nil,nil,newstate)
    end
    function f:Snippet(key,value)return snippet(self,key,value)end
    local function children(frame,event)
        for _,c in ipairs({frame:GetChildren()})do if c:IsShown()then c:Fire(event);if c.attrs then snippet(c,event=='OnShow'and '_onshow'or '_onhide')end;children(c,event)end end
    end
    function f:Show()
        assert(not COMBAT or not self.protected or SECURE,'insecure protected Show')
        if not self.visible then self.visible=true;self:Fire('OnShow');snippet(self,'_onshow');children(self,'OnShow')end
    end
    function f:Hide()
        assert(not COMBAT or not self.protected or SECURE,'insecure protected Hide')
        if self.visible then self:Fire('OnHide');snippet(self,'_onhide');children(self,'OnHide');self.visible=false end
    end
    function f:SetButtonState(v)self.buttonState=v end
    function f:ClearLines()self.lines=0 end
    function f:NumLines()return self.lines or 0 end
    function f:SetOwner()end
    function f:SetSpell(slot,book)
        local name,rank=GetSpellName(slot,book);self.lines=2
        for i,text in ipairs({name..' '..rank,'Native tooltip: full spell details.'})do
            local key=self:GetName()..'TextLeft'..i
            _G[key]=_G[key]or TestFrame(key,self,'FontString');_G[key]:SetText(text)
        end
        return true
    end
    f.UpdateScrollChildRect=function()end
    return f
end
local originalCreate=CreateFrame
function CreateFrame(kind,name,parent,template)
    local f=originalCreate(kind,name,parent,template)
    if template and(template:find('SecureAction')or template:find('SecureHandler'))then
        f.protected=true;local p=parent;while p do p.protected=true;p=p:GetParent()end
        if template:find('SecureAction')then f:SetScript('OnClick',function(self,button)SecureActionButton_OnClick(self,button)end)end
        if template:find('SecureHandlerClick')then f:SetScript('OnClick',function(self,button)self:ProtectedBody(self.attrs._onclick or '',self,button)end)end
    end
    return f
end
function RegisterStateDriver(f,state,condition)SECURE_STATES[#SECURE_STATES+1]={f=f,state=state,condition=condition};f:SetAttribute('state-'..state,'0')end
function SetCombat(on)
    COMBAT=on
    for _,s in ipairs(SECURE_STATES)do
        local value=s.state=='pet'and(PETGUID and '1'or '0')or(on and '1'or '0');local old=SECURE;SECURE=true;s.f:SetAttribute('state-'..s.state,value);s.f:Snippet('_onstate-'..s.state,value);SECURE=old
    end
end
GameTooltip=TestFrame('GameTooltip',UIParent,'GameTooltip')
SpellbookMicroButton=TestFrame('SpellbookMicroButton',UIParent)
SpellBookFrame=CreateFrame('Frame','SpellBookFrame',UIParent);SpellBookFrame.bookType='spell';SpellBookFrame.visible=false
function HideUIPanel(f)f:Hide()end;function ShowUIPanel(f)f:Show()end
function NativeToggle(book)
    if book=='pet'and not HasPetSpells()then return end
    local shown=SpellBookFrame:IsShown();local old=SpellBookFrame.bookType;SpellBookFrame:Hide()
    if not shown or old~=book then SpellBookFrame.bookType=book;SpellBookFrame:Show()end
end
ToggleSpellBook=NativeToggle
local skin=MCR.E:GetModule('Skins',true)
skin.HandleCheckBox=function(_,f)f.nativeCheckbox=true end
skin.HandleScrollBar=function()end
MCR.E.GetModule=function()return skin end
function Tick(dt)
    NOW=NOW+(dt or .2)
    for _,model in ipairs(MCR.Spellbook.models or {MCR.Spellbook})do local f=model.events;local fn=f:GetScript('OnUpdate');if fn then fn(f,.2)end end
end
function Click(b,which)
    which=which or 'LeftButton';b:Fire('PreClick',which);b:Fire('OnClick',which);b:Fire('PostClick',which)
end

function GetBindingKey(command)
 if command=='TOGGLESPELLBOOK'then return 'P','ALT-P'elseif command=='TOGGLEPETBOOK'then return 'SHIFT-P'end
end
function ClearOverrideBindings(owner)assert(not COMBAT or SECURE,'insecure binding edit');SECURE_BINDINGS[owner]=nil end
function SetOverrideBindingClick(owner,priority,key,name,button)
 assert(not COMBAT or SECURE,'insecure binding edit');SECURE_BINDINGS[owner]=SECURE_BINDINGS[owner]or {keys={}}
 SECURE_BINDINGS[owner].keys[key]={name=name,button=button}
end
function PressBinding(key)
 for _,map in pairs(SECURE_BINDINGS)do
  local row=map.keys and map.keys[key]
  if row then return _G[row.name]:Click(row.button)end
  if map.key==key then return _G[map.button]:Click('LeftButton')end
 end
 error('Missing binding '..key)
end
SpellBookFrame.protected=true
