local M=MortoizeCarboniteRevisited
if not M or M.blocked then return end
local S,U,E=M.Spellbook,M.UI,M.E
local W={rows={},categories={},detailLines={}};M.SpellbookWindow=W
local function t(en,hu)return S:Text(en,hu)end
local function rect(f,p,x,y,w,h)
    f:ClearAllPoints();f:SetPoint('TOPLEFT',p,'TOPLEFT',x,-y);f:SetWidth(math.max(1,w));f:SetHeight(math.max(1,h))
end
local function visible(f,on)if on then f:Show()else f:Hide()end end
local function enabled(f,on)if on then f:Enable()else f:Disable()end end
local function section(parent,text)
    local frame=CreateFrame('Frame',nil,parent);U:Frame(frame);frame:EnableMouse(false)
    frame:SetBackdropBorderColor(unpack(U.colors.gold));frame.title=U:Label(frame,text,11,'gold')
    frame.title:SetPoint('TOPLEFT',8,8);return frame
end
local function button(parent,text,func)return U:NewButton(parent,text,func)end
function W:New(model,prefix)
    return setmetatable({model=model,prefix=prefix,rows={},categories={},detailLines={}},{__index=function(_,key)local value=W[key];if type(value)=='function'then return value end end})
end
function W:SecureButton(parent,text,name)
    local b=CreateFrame('Button',name,parent,'SecureHandlerClickTemplate')
    local label=b:CreateFontString(nil,'OVERLAY');b:SetFontString(label);label:SetPoint('CENTER');b:SetText(text)
    U:Button(b);return b
end
function W:CombatState()
    if not self.root then return end
    local locked=InCombatLockdown()
    self.search:ClearFocus();self.search:EnableKeyboard(not locked);self.search:EnableMouse(not locked)
    for _,b in ipairs({self.options,self.clear,self.scope,self.filter,self.ranks,self.sort,self.allRanks,self.reset,self.prev,self.next,self.resize,self.sideClose,self.sideBack,self.kind,self.auto,self.cat,self.apply,self.resetFilter})do enabled(b,not locked)end
    for _,b in ipairs(self.categories)do enabled(b,not locked)end
    for _,row in ipairs(self.rows)do enabled(row.name,not locked)end
    self.combatNotice:SetText(locked and t('Combat: fixed page; icons remain usable.','Harc: rögzített oldal; az ikonok használhatók.')or '')
    if not locked then enabled(self.prev,(self.model.page or 1)>1);enabled(self.next,(self.model.page or 1)<(self.model.pages or 1))end
end
function W:Create()
    if self.root then return end
    local W,S=self,self.model or M.Spellbook
    self.prefix=self.prefix or 'MCRSpellbook'
    local root=CreateFrame('Frame',self.prefix..'Window',UIParent);self.root=root
    root:SetPoint('CENTER',UIParent,'CENTER',-100,0);root:SetSize(800,610);root:Hide();root:SetFrameStrata('MEDIUM');root:SetFrameLevel(30)
    U:Frame(root);root:EnableMouse(true);root:SetMovable(true);root:SetResizable(true);root:SetMinResize(600,500);root:SetClampedToScreen(true)
    self.title=U:Label(root,"|cff76b8e7Mortoize's|r |cffd7b56dCarbonite Revisited|r / Spellbook",13,'semantic')
    self.character=U:Label(root,'',11,'blue')
    self.options=button(root,t('Settings','Beállítások'),function()root:Hide();M:OpenOptions('Spellbook')end)
    self.close=self:SecureButton(root,'');U:Close(self.close)
    self.header=CreateFrame('Frame',nil,root);self.header:EnableMouse(true);self.header:RegisterForDrag('LeftButton')
    self.header:SetScript('OnDragStart',function()if not InCombatLockdown()then root:StartMoving()end end)
    self.header:SetScript('OnDragStop',function()
        root:StopMovingOrSizing()
        if not InCombatLockdown()and root.mover then
            local x,y=root:GetCenter();local ux,uy=UIParent:GetCenter()
            root.mover:ClearAllPoints();root.mover:SetPoint('CENTER',UIParent,'CENTER',x-ux,y-uy)
            root:ClearAllPoints();root:SetPoint('CENTER',root.mover,'CENTER',0,0);E:SaveMoverPosition(W.prefix..'Mover')
        end
        W:PlaceSide()
    end)
    self.searchSection=section(root,t('Search','Keresés'));self.searchLabel=U:Label(self.searchSection,'',11)
    local search=CreateFrame('EditBox',self.prefix..'Search',self.searchSection);self.search=search
    search:SetAutoFocus(false);search:SetMaxLetters(120);U:Edit(search)
    search:SetScript('OnTextChanged',function(b,user)if not W.rendering and user then S.query=b:GetText();S.page=1;S:Request(.12)end end)
    search:SetScript('OnEnterPressed',function(b)b:ClearFocus()end)
    search:SetScript('OnEscapePressed',function(b)b:ClearFocus()end)
    self.focus=CreateFrame('Button',self.prefix..'SearchFocus',root)
    self.focus:SetScript('OnClick',function()if not InCombatLockdown()and root:IsShown()then search:SetFocus()end end)
    self.clear=button(self.searchSection,t('Clear','Törlés'),function()S.query='';S.page=1;search:SetText('');S:Request();search:SetFocus()end)
    self.scope=button(self.searchSection,'',function()S:Change('scope',S.scope=='all'and 'category'or 'all')end)
    self.filter=button(self.searchSection,t('Filter','Szűrő'),function()W.panel=W.panel=='filter'and nil or 'filter';W:Side()end)
    self.nav=section(root,t('Categories','Kategóriák'));self.list=section(root,t('Abilities','Spellek'))
    for i=1,9 do
        local b=button(self.nav,'',function(self)
            S.category=self.category;S.scope='category';S.query='';S.page=1
            if S.newTabs then S.newTabs[self.category]=nil end;S:Request()
        end);self.categories[i]=b
    end
    self.ranks=CreateFrame('CheckButton',self.prefix..'RanksCheck',self.list,'UICheckButtonTemplate')
    local skin=E:GetModule('Skins',true);if skin then skin:HandleCheckBox(self.ranks)end
    self.ranksLabel=U:Label(self.list,t('All ranks','Összes rank'),11)
    self.ranks:SetScript('OnClick',function(b)if not InCombatLockdown()then SetCVar('ShowAllSpellRanks',b:GetChecked()and 1 or 0);S.page=1;S:Request()end end)
    self.sort=button(self.list,'',function()S:Change('sort',S.sort=='name'and 'native'or 'name')end)
    for i=1,12 do
        local row=CreateFrame('Frame',nil,self.list);self.rows[i]=row;U:Frame(row)
        local icon=CreateFrame('CheckButton',self.prefix..'Action'..i,row,'SecureActionButtonTemplate');row.icon=icon
        U:Frame(icon);icon:RegisterForClicks('LeftButtonUp','RightButtonUp');icon:RegisterForDrag('LeftButton')
        icon.texture=icon:CreateTexture(nil,'ARTWORK');icon.texture:SetAllPoints();icon.texture:SetTexCoord(unpack(E.TexCoords or {0,1,0,1}))
        icon.cooldown=CreateFrame('Cooldown',nil,icon,'CooldownFrameTemplate');icon.cooldown:SetAllPoints()
        if E.RegisterCooldown then E:RegisterCooldown(icon.cooldown)end
        icon.active=icon:CreateTexture(nil,'OVERLAY');icon.active:SetAllPoints();icon.active:SetTexture('Interface/Buttons/CheckButtonHilight');icon.active:SetBlendMode('ADD');icon.active:Hide()
        icon.autocast=icon:CreateTexture(nil,'OVERLAY');icon.autocast:SetAllPoints();icon.autocast:SetTexture('Interface/Buttons/UI-AutoCastableOverlay');icon.autocast:Hide()
        -- The 3.3.5 OnLoad resolves $parent1..16 through this frame's name.
        icon.shine=CreateFrame('Frame',icon:GetName()..'AutoCastShine',icon,'AutoCastShineTemplate');icon.shine:SetAllPoints();icon.shine:Hide()
        icon:SetScript('PreClick',function(b)b:SetChecked(false);S:BindClick(b,b.record)end)
        icon:HookScript('PostClick',function(b)S:AfterClick(b)end)
        icon:SetScript('OnDragStart',function(b)S:Pickup(b)end);icon:SetScript('OnReceiveDrag',function(b)S:Pickup(b)end)
        icon:SetScript('OnEnter',function(b)
            if S:Valid(b.record)then GameTooltip:SetOwner(b,'ANCHOR_RIGHT');GameTooltip:SetSpell(b.record.slot,b.record.book);b.UpdateTooltip=b:GetScript('OnEnter')end
        end)
        icon:SetScript('OnLeave',function(b)b.UpdateTooltip=nil;GameTooltip:Hide()end)
        row.name=button(row,'',function()if row.icon.record then S.selected=row.icon.record;W.panel='detail';W:Render()end end)
        row.name:GetFontString():SetJustifyH('LEFT');row.name:GetFontString():SetWordWrap(true)
        row.meta=U:Label(row,'',10,'muted')
    end
    self.empty=U:Label(self.list,'',12,'gold')
    self.allRanks=button(self.list,t('Show all ranks','Összes rank mutatása'),function()SetCVar('ShowAllSpellRanks',1);S.page=1;S:Request()end)
    self.reset=button(self.list,t('Reset search and filters','Keresés és szűrők törlése'),function()
        S.query='';S.category=0;S.scope='all';S.filter='all';S.autofilter='all';S.page=1;S:Request()
    end)
    self.prev=button(self.list,t('Previous','Előző'),function()S.page=math.max(1,S.page-1);S:Refresh()end)
    self.next=button(self.list,t('Next','Következő'),function()S.page=math.min(S.pages or 1,S.page+1);S:Refresh()end)
    self.page=U:Label(self.list,'',11,'blue');self.count=U:Label(self.list,'',11,'muted')
    self.spell=self:SecureButton(root,'Spellbook');self.pet=self:SecureButton(root,'Pet')
    self.combatNotice=U:Label(root,'',11,'warning')
    self.hint=U:Label(root,'',10,'muted')
    self.side=CreateFrame('Frame',nil,root);U:Frame(self.side);self.side:SetFrameLevel(root:GetFrameLevel()+10);self.side:EnableMouse(true);self.side:Hide()
    self.sideTitle=U:Label(self.side,'',12,'gold');self.sideClose=button(self.side,'',function()W.panel=nil;W:Side()end);U:Close(self.sideClose)
    self.sideBack=button(self.side,t('<- Back','<- Vissza'),function()W.panel=nil;W:Side()end)
    self.details=section(self.side,t('Spell details','Spell részletek'))
    self.detailScroll=CreateFrame('ScrollFrame',self.prefix..'DetailsScroll',self.details,'UIPanelScrollFrameTemplate')
    self.detailChild=CreateFrame('Frame',nil,self.detailScroll);self.detailScroll:SetScrollChild(self.detailChild)
    if skin then skin:HandleScrollBar(_G[self.prefix..'DetailsScrollScrollBar'])end
    self.measure=CreateFrame('GameTooltip',self.prefix..'MeasureTooltip',UIParent,'GameTooltipTemplate')
    self.filters=section(self.side,t('Filters','Szűrés'));self.filterKind='all';self.filterAuto='all';self.filterCategory=0
    self.kindLabel=U:Label(self.filters,'',11,'gold');self.kind=button(self.filters,'',function()
        W.filterKind=({all='active',active='passive',passive='all'})[W.filterKind]or 'all';W:FilterText()
    end)
    self.autoLabel=U:Label(self.filters,'Autocast',11,'gold');self.auto=button(self.filters,'',function()
        W.filterAuto=({all='allowed',allowed='enabled',enabled='all'})[W.filterAuto]or 'all';W:FilterText()
    end)
    self.catLabel=U:Label(self.filters,t('Category','Kategória'),11,'gold');self.cat=button(self.filters,'',function()
        W.filterCategory=(W.filterCategory+1)%(#S.tabs+1);W:FilterText()
    end)
    self.apply=button(self.filters,t('Apply','Alkalmazás'),function()
        S.filter=W.filterKind;S.autofilter=W.filterAuto;S.category=W.filterCategory;S.scope='category';S.page=1;S:Request()
    end)
    self.resetFilter=button(self.filters,t('Reset','Alaphelyzet'),function()
        W.filterKind='all';W.filterAuto='all';W.filterCategory=0;S.filter='all';S.autofilter='all';S.category=0;S.page=1;W:FilterText();S:Request()
    end)
    self.resize=CreateFrame('Button',nil,root);self.resize:SetNormalTexture('Interface/ChatFrame/UI-ChatIM-SizeGrabber-Up');self.resize:RegisterForClicks('LeftButtonUp')
    self.resize:SetScript('OnMouseDown',function()if not InCombatLockdown()then root:StartSizing('BOTTOMRIGHT')end end)
    self.resize:SetScript('OnMouseUp',function()
        if InCombatLockdown()then return end
        root:StopMovingOrSizing();local db=S:Settings();db.width=root:GetWidth();db.height=root:GetHeight();W:Layout();W:Render()
    end)
    root:SetScript('OnSizeChanged',function()if not W.layoutBusy and not InCombatLockdown()and root:IsShown()then W:Layout(true);W:Render()end end)
    root:SetScript('OnShow',function()
        if not InCombatLockdown()then MultiActionBar_ShowAllGrids();UpdateMicroButtons()end;W:CombatState();if not S.handoffSound then PlaySound(S.book=='pet'and 'igAbilityOpen'or 'igSpellBookOpen')end
    end)
    root:SetScript('OnHide',function()
        S:Remember();S.due=nil;S.events:SetScript('OnUpdate',nil);W.search:ClearFocus();W.panel=nil;W.side:Hide();W.measure:Hide();GameTooltip:Hide()
        for _,row in ipairs(W.rows)do row.icon.UpdateTooltip=nil;AutoCastShine_AutoCastStop(row.icon.shine)end
        if not InCombatLockdown()then MultiActionBar_HideAllGrids();UpdateMicroButtons();if not S.handoffSound then PlaySound('igSpellBookClose')end end
    end)
    self.gate=CreateFrame('Frame',nil,root,'SecureHandlerStateTemplate,SecureHandlerShowHideTemplate')
    self.gate:SetPoint('TOPLEFT',root,'TOPLEFT',0,0);self.gate:SetFrameRef('window',root)
    self.gate:SetAttribute('_onstate-combat',[[
        if newstate == '1' then self:ClearBindings()
        elseif self:GetFrameRef('window'):IsShown()then self:SetBindingClick(true,'CTRL-F',self:GetAttribute('focus-name'))end
    ]])
    self.gate:SetAttribute('focus-name',self.prefix..'SearchFocus')
    self.gate:SetAttribute('_onshow',[[if self:GetAttribute('state-combat')~='1'then self:SetBindingClick(true,'CTRL-F',self:GetAttribute('focus-name'))end]])
    self.gate:SetAttribute('_onhide',[[self:ClearBindings()]])
    RegisterStateDriver(self.gate,'combat','[combat] 1; 0')
    self.gate:SetFrameRef('pet-tab',self.pet);self.gate:SetAttribute('pet-window',S.book=='pet'and true or nil)
    self.gate:SetAttribute('_onstate-pet',[[
        if newstate=='0'then self:GetFrameRef('pet-tab'):Hide();if self:GetAttribute('pet-window')then self:GetFrameRef('window'):Hide()end
        else self:GetFrameRef('pet-tab'):Show()end
    ]])
    RegisterStateDriver(self.gate,'pet','[pet] 1; 0')
    self.close:SetFrameRef('window',root);self.close:SetAttribute('_onclick',[[self:GetFrameRef('window'):Hide()]])
    for _,row in ipairs(self.rows)do self.gate:WrapScript(row.icon,'PreClick',M.Spellbook.secureAction)end
    UISpecialFrames[#UISpecialFrames+1]=self.prefix..'Window'
    if E.CreateMover then E:CreateMover(root,self.prefix..'Mover','Carbonite Spellbook '..S.book,true,nil,function()W:PlaceSide()end,'ALL,GENERAL',function()return false end,'carboniteRevisited,spellbook')end
end
function W:Labels()
    local S=self.model or M.Spellbook
    for _,entry in ipairs({
        {self.options,'Settings','Beállítások'},{self.clear,'Clear','Törlés'},{self.filter,'Filter','Szűrő'},
        {self.searchSection.title,'Search','Keresés'},{self.nav.title,'Categories','Kategóriák'},{self.list.title,'Abilities','Spellek'},
        {self.ranksLabel,'All ranks','Összes rank'},{self.allRanks,'Show all ranks','Összes rank mutatása'},
        {self.reset,'Reset search and filters','Keresés és szűrők törlése'},{self.prev,'Previous','Előző'},{self.next,'Next','Következő'},
        {self.details.title,'Spell details','Spell részletek'},
        {self.filters.title,'Filters','Szűrés'},{self.catLabel,'Category','Kategória'},{self.apply,'Apply','Alkalmazás'},
        {self.resetFilter,'Reset','Alaphelyzet'},{self.sideBack,'<- Back','<- Vissza'},
    })do entry[1]:SetText(t(entry[2],entry[3]))end
end
function W:Layout(keepSize)
    local S=self.model or M.Spellbook
    if not self.root or InCombatLockdown()then return end
    self.layoutBusy=true
    local db=S:Settings();local compact=db.compact==true
    local width=math.min(UIParent:GetWidth()-24,db.width or(compact and 660 or 800))
    local height=math.min(UIParent:GetHeight()-48,db.height or(compact and 710 or 610))
    if not keepSize then self.root:SetSize(math.max(500,width),math.max(440,height))end
    width,height=self.root:GetWidth(),self.root:GetHeight()
    rect(self.title,self.root,12,12,width-185,21);rect(self.character,self.root,12,36,width-40,18)
    rect(self.header,self.root,8,4,width-165,51);self.header:SetFrameLevel(self.root:GetFrameLevel()+1)
    rect(self.options,self.root,width-153,12,112,25);rect(self.close,self.root,width-34,10,25,25)
    rect(self.searchSection,self.root,12,72,width-24,86);rect(self.searchLabel,self.searchSection,10,8,width-130,16)
    rect(self.search,self.searchSection,10,26,width-121,25);rect(self.clear,self.searchSection,width-105,26,71,25)
    rect(self.scope,self.searchSection,10,56,width-135,23);rect(self.filter,self.searchSection,width-119,56,85,23)
    local bodyY,bodyH=178,height-260;local navWidth=135
    rect(self.nav,self.root,12,bodyY,navWidth,bodyH);rect(self.list,self.root,159,bodyY,width-171,bodyH)
    for i,b in ipairs(self.categories)do rect(b,self.nav,7,10+(i-1)*29,navWidth-14,25)end
    local lw=self.list:GetWidth();rect(self.ranks,self.list,8,7,22,22);rect(self.ranksLabel,self.list,34,11,110,18)
    rect(self.sort,self.list,lw-162,8,152,24)
    local columns=compact and 1 or 2;local count=12/columns;local rowH=math.max(26,(bodyH-83)/count);local rw=(lw-20-(columns-1)*8)/columns
    for i,row in ipairs(self.rows)do
        local col=(i-1)%columns;local line=math.floor((i-1)/columns)
        rect(row,self.list,10+col*(rw+8),39+line*rowH,rw,rowH-3)
        local size=math.min(compact and 25 or 34,rowH-7);rect(row.icon,row,4,3,size,size)
        rect(row.name,row,size+10,2,rw-size-14,compact and rowH-7 or math.max(20,rowH-21))
        if compact then row.meta:Hide()else rect(row.meta,row,size+14,rowH-19,rw-size-20,16)end
    end
    rect(self.empty,self.list,15,65,lw-30,55);rect(self.allRanks,self.list,15,125,lw-30,26);rect(self.reset,self.list,15,162,lw-30,26)
    rect(self.prev,self.list,10,bodyH-33,68,25);rect(self.page,self.list,84,bodyH-29,65,18);rect(self.next,self.list,154,bodyH-33,80,25)
    rect(self.count,self.root,12,height-72,width-25,18)
    rect(self.spell,self.root,12,height-46,94,25);rect(self.pet,self.root,113,height-46,75,25);rect(self.combatNotice,self.root,204,height-46,width-235,28)
    rect(self.hint,self.root,204,height-20,math.max(1,width-225),18);rect(self.resize,self.root,width-17,height-17,16,16)
    self.compact=compact;self.layoutBusy=nil;self:PlaceSide()
end
function W:PlaceSide()
    local S=self.model or M.Spellbook
    if not self.root or InCombatLockdown()then return end
    local width,height=280,math.min(self.root:GetHeight(),UIParent:GetHeight()-48)
    local right,left=self.root:GetRight(),self.root:GetLeft();local screen=UIParent:GetWidth()
    self.internal=not right or not left or screen-right<width+8 and left<width+8
    self.side:ClearAllPoints()
    if self.internal then width=self.root:GetWidth()-24;height=self.root:GetHeight()-200;self.side:SetPoint('TOPLEFT',self.root,'TOPLEFT',12,-178)
    else local onRight=screen-right>=width+8;self.side:SetPoint(onRight and 'TOPLEFT'or 'TOPRIGHT',self.root,onRight and 'TOPRIGHT'or 'TOPLEFT',onRight and 8 or -8,0)end
    self.side:SetSize(width,height);rect(self.sideTitle,self.side,12,12,width-45,23);rect(self.sideClose,self.side,width-33,9,24,24)
    visible(self.sideBack,self.internal);rect(self.sideBack,self.side,10,10,95,26)
    if self.internal then rect(self.sideTitle,self.side,114,12,width-158,23)end
    rect(self.details,self.side,12,55,width-24,height-68);rect(self.filters,self.side,12,55,width-24,height-68)
    rect(self.detailScroll,self.details,8,12,width-65,height-95);self.detailChild:SetWidth(math.max(1,width-66))
    rect(self.kindLabel,self.filters,10,13,width-46,18);rect(self.kind,self.filters,10,36,width-46,27)
    rect(self.catLabel,self.filters,10,82,width-46,18);rect(self.cat,self.filters,10,105,width-46,27)
    rect(self.autoLabel,self.filters,10,150,width-46,18);rect(self.auto,self.filters,10,173,width-46,27)
    rect(self.apply,self.filters,10,226,width-46,27);rect(self.resetFilter,self.filters,10,262,width-46,27)
    visible(self.nav,not self.panel or not self.internal);visible(self.list,not self.panel or not self.internal)
end
function W:Effect(row,record)
    local S=self.model or M.Spellbook
    row.icon.texture:SetTexture(GetSpellTexture(record.slot,record.book)or record.texture)
    local start,duration,on=GetSpellCooldown(record.slot,record.book)
    CooldownFrame_SetTimer(row.icon.cooldown,start or 0,duration or 0,on)
    row.icon.texture:SetVertexColor(on==0 and .4 or 1,on==0 and .4 or 1,on==0 and .4 or 1)
    visible(row.icon.active,IsSelectedSpell(record.slot,record.book))
    local allowed,active=GetSpellAutocast(record.slot,record.book);visible(row.icon.autocast,allowed)
    if active then row.icon.shine:Show();AutoCastShine_AutoCastStart(row.icon.shine)else AutoCastShine_AutoCastStop(row.icon.shine);row.icon.shine:Hide()end
    if record.book=='pet'and allowed then row.meta:SetText('Autocast: '..(active and t('On','Be')or t('Off','Ki')))end
end
function W:Render(preparing)
    local S=self.model or M.Spellbook
    if InCombatLockdown()or not self.root or not preparing and not self.root:IsShown()then return end
    self.rendering=true
    local name=UnitName('player')or '';local class=select(2,UnitClass('player'))or ''
    self.character:SetText(name..' / '..(LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class]or class)..' / '..UnitLevel('player'))
    self.searchLabel:SetText(t('Spell name, rank, category or ID','Spell neve, rank, kategória vagy ID'))
    if self.search:GetText()~=S.query then self.search:SetText(S.query)end
    self.scope:SetText(S.scope=='all'and t('Search: all categories','Keresés: minden kategória')or t('Search: selected category','Keresés: kijelölt kategória'))
    for i,b in ipairs(self.categories)do
        local tab=i==1 and {index=0,name=t('All','Összes')}or S.tabs[i-1]
        visible(b,tab~=nil)
        if tab then b.category=tab.index;b:SetText(tab.name..(S.newTabs and S.newTabs[tab.index]and ' *'or ''));U:Select(b,S.category==tab.index)end
    end
    visible(self.ranks,S:RankVisible());visible(self.ranksLabel,S:RankVisible());self.ranks:SetChecked(GetCVarBool('ShowAllSpellRanks'))
    self.sort:SetText(S.sort=='native'and t('Order: native','Sorrend: gyári')or t('Order: name','Sorrend: név'))
    for i,row in ipairs(self.rows)do
        local record=S.results[(S.page-1)*12+i];row.icon.record=record;row.icon.suppressUntil=nil
        if record then
            row:Show();U:Row(row,math.floor((i-1)/(self.compact and 1 or 2))+1,S.selected and S.selected.key==record.key)
            row.name:SetText(record.name..(self.compact and(record.rank~=''and ' - '..record.rank or record.passive and ' - '..t('Passive','Passzív')or '')or ''))
            row.meta:SetText(record.passive and t('Passive','Passzív')or record.rank~=''and record.rank or t('Active','Aktív'))
            visible(row.meta,not self.compact);S:BindClick(row.icon,record);self:Effect(row,record)
        else
            S:BindClick(row.icon,nil);row.icon.UpdateTooltip=nil;AutoCastShine_AutoCastStop(row.icon.shine);row:Hide()
        end
    end
    visible(self.empty,#S.results==0);visible(self.reset,#S.results==0);visible(self.allRanks,#S.results==0 and S.lowerMatch and S:RankVisible())
    self.empty:SetText(t('No results. Change the search or reset the filters.','Nincs találat. Módosítsd a keresést, vagy töröld a szűrőket.'))
    self.page:SetText(S.page..' / '..S.pages);enabled(self.prev,S.page>1);enabled(self.next,S.page<S.pages)
    local first=#S.results>0 and(S.page-1)*12+1 or 0;local last=math.min(S.page*12,#S.results)
    self.count:SetText(first..'-'..last..' / '..#S.results..t(' matches; known entries: ',' találat; ismert bejegyzés: ')..S.known)
    visible(self.pet,HasPetSpells());U:Select(self.spell,S.book=='spell');U:Select(self.pet,S.book=='pet')
    self.hint:SetText(t('Icon: use/drag. Name: details. Ctrl+F: search.','Ikon: használat/húzás. Név: részletek. Ctrl+F: keresés.'))
    self.rendering=nil;self:Side()
end
function W:FilterText()
    local S=self.model or M.Spellbook
    self.kindLabel:SetText(t('Type (click to cycle)','Típus (kattintással váltható)'))
    self.kind:SetText(self.filterKind=='active'and t('Active','Aktív')or self.filterKind=='passive'and t('Passive','Passzív')or t('Active and passive','Aktív és passzív'))
    self.cat:SetText(self.filterCategory==0 and t('All','Összes')or S.tabs[self.filterCategory]and S.tabs[self.filterCategory].name or t('All','Összes'))
    self.auto:SetText(self.filterAuto=='allowed'and t('Autocast allowed','Autocastra alkalmas')or self.filterAuto=='enabled'and t('Autocast enabled','Autocast bekapcsolva')or t('All pet spells','Minden pet spell'))
    visible(self.auto,S.book=='pet');visible(self.autoLabel,S.book=='pet')
end
function W:Side()
    local S=self.model or M.Spellbook
    if InCombatLockdown()or not self.root then return end
    self:PlaceSide();visible(self.side,self.panel~=nil);visible(self.filters,self.panel=='filter');visible(self.details,self.panel=='detail')
    if self.panel=='filter'then
        self.sideTitle:SetText(t('Filter','Szűrő'))
        if not self.filterOpened then self.filterKind=S.filter;self.filterAuto=S.autofilter;self.filterCategory=S.category end
        self.filterOpened=true;self:FilterText()
    elseif self.panel=='detail'then self.filterOpened=nil;self.sideTitle:SetText(t('Details','Részletek'));self:Detail()
    else self.filterOpened=nil end
end
function W:Detail()
    local S=self.model or M.Spellbook
    local record=S.selected
    for _,line in ipairs(self.detailLines)do line:Hide()end
    if not S:Valid(record)then
        local line=self.detailLines[1]
        if not line then line=U:Label(self.detailChild,'',11);self.detailLines[1]=line end
        line:Show();local h=U:TextHeight(line,t('Select a known spell. The previous selection may have changed.','Válassz egy ismert spellt. A korábbi kijelölés időközben változhatott.'),self.detailChild:GetWidth()-8)
        rect(line,self.detailChild,4,4,self.detailChild:GetWidth()-8,h);self.detailChild:SetHeight(h+8);self.measure:Hide();return
    end
    self.measure:SetOwner(self.root,'ANCHOR_NONE');self.measure:ClearLines();self.measure:SetSpell(record.slot,record.book)
    local width=self.detailChild:GetWidth();local y=4;local index=0
    for n=1,math.min(self.measure:NumLines(),48)do
        local left=_G[self.prefix..'MeasureTooltipTextLeft'..n];local right=_G[self.prefix..'MeasureTooltipTextRight'..n]
        local rh=0;local hasRight=right and right:GetText()and right:GetText()~=''
        for col,source in ipairs({left,right})do
            if source and source:GetText()and source:GetText()~=''then
                index=index+1
                local line=self.detailLines[index]
                if not line then line=U:Label(self.detailChild,'',11,'semantic');self.detailLines[index]=line end
                line:Show();U:Font(line,11,'semantic');line:SetTextColor(source:GetTextColor())
                local lw=hasRight and(width-8)*.55 or width-8
                local x=col==1 and 4 or lw+4;local span=col==1 and lw or width-lw-8
                local h=U:TextHeight(line,source:GetText(),span);rect(line,self.detailChild,x,y,span,h)
                rh=math.max(rh,h)
            end
        end
        y=y+rh+5
    end
    self.detailChild:SetHeight(math.max(1,y));self.detailScroll:UpdateScrollChildRect();self.measure:Hide()
end
