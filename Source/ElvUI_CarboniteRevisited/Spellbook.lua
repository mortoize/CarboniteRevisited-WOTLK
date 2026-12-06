local M=MortoizeCarboniteRevisited
if not M or M.blocked then return end
local S={dirty=true,generation=0,records={},tabs={},results={},book='spell',category=0,page=1,query='',scope='all',sort='native',filter='all',autofilter='all',memory={}}
M.Spellbook=S
local function combat()return InCombatLockdown()end
local function sid(link)local id=type(link)=='string'and tonumber(link:match('spell:(%d+)'));return id and id>0 and id or nil end
local function full(name,rank)return name..(rank and rank~=''and '('..rank..')'or '')end
function S:Settings()
    local db=M:Settings();db.spellbook=db.spellbook or {}
    return db.spellbook
end
function S:Text(en,hu)return self:Settings().language=='en'and en or hu end
function S:Views()
    if Nx and Nx.CuC then Nx.CuC.MCRSpellbookViews=Nx.CuC.MCRSpellbookViews or {};return Nx.CuC.MCRSpellbookViews end
    return self.memory
end
function S:Remember()
    self:Views()[self.book]={category=self.category,page=self.page,query=self:Settings().rememberSearch~=false and self.query or '',scope=self.scope,sort=self.sort}
end
function S:Record(slot,book,tab,highest)
    local name,rank=GetSpellName(slot,book)
    local texture=GetSpellTexture(slot,book)
    if not name or name==''or not texture or texture==''then return end
    rank=rank or ''
    local link=GetSpellLink(slot,book);local id=sid(link)
    return {slot=slot,book=book,name=name,rank=rank,texture=texture,id=id,link=link,full=full(name,rank),
        category=tab.index,categoryName=tab.name,passive=IsPassiveSpell(slot,book)and true or false,highest=highest,
        key=book..':'..(id or name..'/'..rank)..':'..tab.index,
        search=(name..' '..rank..' '..tab.name):lower(),generation=self.generation,pet=self.pet}
end
function S:Build()
    if combat()then return false end
    local selected=self.selected and self.selected.key
    self.generation=self.generation+1;self.records={};self.tabs={};self.pet=UnitGUID('pet')
    if self.book=='pet'then
        local count,token=HasPetSpells();count=tonumber(count)or 0
        local tab={index=1,name=_G['PET_TYPE_'..tostring(token)]or PET or 'Pet'};self.tabs[1]=tab
        for slot=1,math.min(count,MAX_SPELLS or 1024)do local row=self:Record(slot,'pet',tab,true);if row then self.records[#self.records+1]=row end end
    else
        for index=1,GetNumSpellTabs()do
            local name,texture,offset,count,highOffset,highCount=GetSpellTabInfo(index)
            if name and type(offset)=='number'and type(count)=='number'then
                local tab={index=index,name=name,texture=texture};self.tabs[#self.tabs+1]=tab
                local highest={};local hasHigh=type(highOffset)=='number'and type(highCount)=='number'and GetKnownSlotFromHighestRankSlot
                if hasHigh then
                    for h=highOffset+1,math.min(highOffset+highCount,MAX_SPELLS or 1024)do
                        local raw=GetKnownSlotFromHighestRankSlot(h);if raw then highest[raw]=true end
                    end
                end
                for slot=offset+1,math.min(offset+count,MAX_SPELLS or 1024)do
                    local row=self:Record(slot,'spell',tab,not hasHigh or highest[slot]==true)
                    if row then self.records[#self.records+1]=row end
                end
            end
        end
    end
    self.selected=nil
    for _,row in ipairs(self.records)do if row.key==selected then self.selected=row;break end end
    local found=self.category==0;for _,tab in ipairs(self.tabs)do if tab.index==self.category then found=true end end
    if not found then self.category=0 end
    self.dirty=false;self.buildCount=(self.buildCount or 0)+1
    return true
end
function S:Valid(row)
    if not row or row.generation~=self.generation or row.book~=self.book then return false end
    if row.book=='pet'and(row.pet~=UnitGUID('pet')or not HasPetSpells())then return false end
    local name,rank=GetSpellName(row.slot,row.book)
    if name~=row.name or(rank or '')~=row.rank then return false end
    return not row.id or sid(GetSpellLink(row.slot,row.book))==row.id
end
function S:RankVisible()
    local _,class=UnitClass('player')
    return self.book=='spell'and class~='WARRIOR'and class~='ROGUE'
end
function S:Query()
    local ranks=self.book=='pet'or GetCVarBool('ShowAllSpellRanks')
    local exactID=tonumber(self.query:match('^%s*(%d+)%s*$'));local exactRank
    local words=self.query:lower():gsub('rank%s+(%d+)',function(n)exactRank=tonumber(n);return ''end)
    local tokens={};if not exactID then for word in words:gmatch('%S+')do tokens[#tokens+1]=word end end
    local result={};local low=false;local known=0
    for _,row in ipairs(self.records)do
        local visible=ranks or row.highest
        if visible then known=known+1 end
        local match=(self.category==0 or row.category==self.category or self.query~=''and self.scope=='all')
        if exactID and row.id~=exactID or exactRank and tonumber(row.rank:match('%d+'))~=exactRank then match=false end
        for _,word in ipairs(tokens)do if not row.search:find(word,1,true)then match=false;break end end
        if self.filter=='active'and row.passive or self.filter=='passive'and not row.passive then match=false end
        if self.book=='pet'and self.autofilter~='all'then
            local allowed,enabled=GetSpellAutocast(row.slot,row.book)
            if not allowed or self.autofilter=='enabled'and not enabled then match=false end
        end
        if match then if visible then result[#result+1]=row elseif self.query~=''then low=true end end
    end
    if self.sort=='name'then table.sort(result,function(a,b)
        if a.name==b.name then return a.slot<b.slot end
        return a.name:lower()<b.name:lower()
    end)end
    self.results=result;self.known=known;self.lowerMatch=low;self.pages=math.max(1,math.ceil(#result/12))
    self.page=math.max(1,math.min(self.pages,tonumber(self.page)or 1));self:Remember()
    self.queryCount=(self.queryCount or 0)+1
end
function S:Request(delay,rebuild)
    self.dirty=self.dirty or rebuild
    local W=self.window or M.SpellbookWindow
    if not W or not W.root or combat()or not W.root:IsShown()and not self.dirty and not self.viewDirty then return end
    local model=self
    self.due=GetTime()+(delay or 0)
    self.events:SetScript('OnUpdate',function(f)
        if not model.due or combat()then model.due=nil;f:SetScript('OnUpdate',nil);return end
        if GetTime()>=model.due then model.due=nil;f:SetScript('OnUpdate',nil);model:Refresh()end
    end)
end
function S:Refresh()
    if combat()then return end
    if self.dirty then self:Build()end
    self:Query()
    local W=self.window or M.SpellbookWindow;if W and W.root then W:Render(not W.root:IsShown())end
    self.viewDirty=nil
end
function S:Change(field,value)
    if combat()then return end
    self[field]=value;self.page=1;self:Request()
end
function S:Prepare()
    if combat()then return end
    if not self.loadedView then
        local saved=self:Views()[self.book]or {};self.loadedView=true
        self.category=tonumber(saved.category)or 0;self.page=tonumber(saved.page)or 1
        self.query=self:Settings().rememberSearch~=false and tostring(saved.query or ''):sub(1,120)or ''
        self.scope=(saved.scope or self:Settings().scope)=='category'and 'category'or 'all'
        self.sort=(saved.sort or self:Settings().sort)=='name'and 'name'or 'native'
    end
    self.window:Labels();self.window:Layout();self:Refresh()
end
function S:Open(book)
    book=book=='pet'and 'pet'or 'spell'
    if not S.initialized then S:Initialize()end
    local model=book=='pet'and S.petModel or S
    if not model or not model.toggle then S.pendingOpen=book;return end
    if not combat()then model:Prepare()end
    if not model.window.root:IsShown()then model.toggle:Click()end
end
function S:Toggle(book)
    book=book=='pet'and 'pet'or 'spell'
    if not S.initialized then S:Initialize()end
    local model=book=='pet'and S.petModel or S
    if not model or not model.toggle then S.pendingOpen=S.pendingOpen~=book and book or nil;return end
    if not combat()then model:Prepare()end
    model.toggle:Click()
end
-- All gameplay attributes are filled by the native restricted PreClick wrapper.
-- The untrusted part only supplies immutable snapshot identities outside combat.
S.secureAction=[[
    local target=self:GetAttribute('mcr-target')
    local book=self:GetAttribute('mcr-book')
    local chat=IsModifiedClick('CHATLINK')
    local pickup=not chat and IsModifiedClick('PICKUPACTION')
    local own=not chat and not pickup and IsModifiedClick('SELFCAST')
    local other=not chat and not pickup and not own and IsModifiedClick()
    local kind=target and not self:GetAttribute('mcr-passive')and not chat and not pickup and not other and 'spell'or nil
    if book=='pet'and not UnitExists('pet')then kind=nil end
    self:SetAttribute('*type1',kind);self:SetAttribute('*type2',kind)
    self:SetAttribute('*spell1',target);self:SetAttribute('*spell2',target)
    self:SetAttribute('*unit1',own and 'player'or nil);self:SetAttribute('*unit2',own and 'player'or nil)
    self:SetAttribute('*macrotext2',nil)
    if kind and book=='pet'and not own then
        self:SetAttribute('*type2',self:GetAttribute('mcr-auto')and 'macro'or nil)
        self:SetAttribute('*macrotext2','/petautocasttoggle '..(self:GetAttribute('mcr-full')or ''))
    end
]]
function S:BindClick(button,row)
    if combat()then return end
    local valid=row and self:Valid(row)
    button:SetAttribute('mcr-target',valid and(row.book=='pet'and row.full or row.id or row.full)or nil)
    button:SetAttribute('mcr-book',row and row.book or nil);button:SetAttribute('mcr-full',row and row.full or nil)
    button:SetAttribute('mcr-passive',row and row.passive or nil)
    button:SetAttribute('mcr-auto',valid and row.book=='pet'and GetSpellAutocast(row.slot,row.book)and true or nil)
    local allowed=valid and(not button.suppressUntil or GetTime()>button.suppressUntil)
    local chat=IsModifiedClick('CHATLINK');local pickup=not chat and IsModifiedClick('PICKUPACTION')
    local selfcast=not chat and not pickup and IsModifiedClick('SELFCAST')
    local otherModifier=not chat and not pickup and not selfcast and IsModifiedClick()
    button.clickMode=chat and 'chat'or pickup and 'pickup'or nil;button.clickValid=allowed
    local target=row and(row.book=='pet'and row.full or row.id or row.full)
    local kind=allowed and not row.passive and not chat and not pickup and not otherModifier and 'spell'or nil
    button:SetAttribute('*spell1',target);button:SetAttribute('*spell2',target)
    button:SetAttribute('*unit1',selfcast and 'player'or nil);button:SetAttribute('*unit2',selfcast and 'player'or nil)
    button:SetAttribute('*type1',kind);button:SetAttribute('*type2',kind)
    button:SetAttribute('*macrotext2',nil)
    if kind and row.book=='pet'and not selfcast then
        local autocast=GetSpellAutocast(row.slot,'pet')
        button:SetAttribute('*type2',autocast and 'macro'or nil)
        if autocast then button:SetAttribute('*macrotext2','/petautocasttoggle '..row.full)end
    end
    if row and not valid then self:Request(0,true)end
end
function S:AfterClick(button)
    local row=button.record;if not self:Valid(row)then self:Request(0,true);return end
    if IsModifiedClick('CHATLINK')then
        if MacroFrame and MacroFrame:IsShown()then if not row.passive then ChatEdit_InsertLink(row.full)end
        else local link,trade=GetSpellLink(row.slot,row.book);if trade or link then ChatEdit_InsertLink(trade or link)end end
    elseif not combat()and IsModifiedClick('PICKUPACTION')then PickupSpell(row.slot,row.book)end
    self:Effects()
end
function S:Pickup(button)
    if combat()or not self:Valid(button.record)then self:Request(0,true);return end
    button.suppressUntil=GetTime()+.2
    PickupSpell(button.record.slot,button.record.book)
end
function S:Effects()
    local W=self.window or M.SpellbookWindow
    if not W or not W.root or not W.root:IsShown()then return end
    for _,row in ipairs(W.rows)do
        local record=row.icon.record
        if record and row:IsShown()then
            if self:Valid(record)then W:Effect(row,record)else self:Request(0,true)end
        end
    end
    if self.book=='pet'and self.autofilter~='all'then self:Request()end
end
function S:UpdateBindings()
    if combat()or not self.bindingOwner then self.bindingsDirty=true;return end
    ClearOverrideBindings(self.bindingOwner)
    for _,pair in ipairs({{'TOGGLESPELLBOOK',S.toggle},{'TOGGLEPETBOOK',S.petModel.toggle}})do
        for _,key in ipairs({GetBindingKey(pair[1])})do SetOverrideBindingClick(self.bindingOwner,true,key,pair[2]:GetName(),'LeftButton')end
    end
    self.bindingsDirty=nil
end
function S:Initialize()
    if self.initialized or not M.ready or not M.SpellbookWindow or not SpellBookFrame or combat()then return end
    self.initialized=true
    local W=M.SpellbookWindow;self.window=W;W.model=self
    local pet=setmetatable({book='pet',dirty=true,generation=0,records={},tabs={},results={},page=1,category=0,query='',scope='all',sort='native',filter='all',autofilter='all',memory={},events=CreateFrame('Frame')},{__index=function(_,key)local value=S[key];if type(value)=='function'then return value end end})
    self.petModel=pet;pet.window=W:New(pet,'MCRSpellbookPet');self.models={self,pet}
    W:Create();pet.window:Create()
    local toggleBody=[[if self:GetAttribute('pet-book')and not UnitExists('pet')then return end;local w=self:GetFrameRef('window');local other=self:GetFrameRef('other');if w:IsShown()then w:Hide()else other:Hide();w:Show()end]]
    local showBody=[[if self:GetAttribute('pet-book')and not UnitExists('pet')then return end;self:GetFrameRef('other'):Hide();self:GetFrameRef('window'):Show()]]
    for _,model in ipairs(self.models)do
        local other=model==self and pet or self
        local toggle=model.window:SecureButton(UIParent,'',model.window.prefix..'Toggle');model.toggle=toggle
        toggle:SetAttribute('pet-book',model.book=='pet'and true or nil)
        toggle:SetFrameRef('window',model.window.root);toggle:SetFrameRef('other',other.window.root);toggle:SetAttribute('_onclick',toggleBody)
        for _,view in ipairs(self.models)do
            local tab=model==self and view.window.spell or view.window.pet
            tab:SetAttribute('pet-book',model.book=='pet'and true or nil)
            tab:SetFrameRef('window',model.window.root);tab:SetFrameRef('other',other.window.root);tab:SetAttribute('_onclick',showBody)
        end
        model:Prepare()
    end
    -- The public entry, normal key bindings and microbutton all use this UI.
    self.bindingOwner=CreateFrame('Frame');self:UpdateBindings()
    if SpellbookMicroButton then
        local proxy=CreateFrame('Button','MCRSpellbookMicroProxy',SpellbookMicroButton,'SecureHandlerClickTemplate')
        self.microProxy=proxy;proxy:SetAllPoints(SpellbookMicroButton);proxy:SetFrameLevel(SpellbookMicroButton:GetFrameLevel()+5)
        proxy:SetFrameRef('window',W.root);proxy:SetFrameRef('other',pet.window.root);proxy:SetAttribute('_onclick',toggleBody)
        for _,event in ipairs({'OnEnter','OnLeave'})do proxy:SetScript(event,function(_,...)local fn=SpellbookMicroButton:GetScript(event);if fn then fn(SpellbookMicroButton,...)end end)end
    end
    -- Suppress even third-party references to the old stock Show path.
    W.gate:SetFrameRef('replacement',W.root)
    W.gate:SetAttribute('replacement-show',[[self:GetFrameRef('replacement'):Show()]])
    W.gate:WrapScript(SpellBookFrame,'OnShow',[[self:Hide();control:RunAttribute('replacement-show');return false]])
    if SpellBookFrame:IsShown()then HideUIPanel(SpellBookFrame)end
    hooksecurefunc('UpdateMicroButtons',function()
        if SpellbookMicroButton then SpellbookMicroButton:SetButtonState((W.root:IsShown()or pet.window.root:IsShown())and 'PUSHED'or 'NORMAL',true)end
    end)
end
function S:ProfileChanged()
    if combat()then return end
    for _,model in ipairs(S.models or {self})do
        local W=model.window
        if W and W.root then W:Labels();W:Layout();model.viewDirty=true;model:Request()end
    end
end
function S:Event(event,unit)
    local W=self.window
    if event=='PLAYER_REGEN_DISABLED'then
        if self.due then self.viewDirty=true end
        self.due=nil;self.events:SetScript('OnUpdate',nil);if W then W:CombatState()end;return
    end
    if event=='PLAYER_REGEN_ENABLED'then
        if W then W:CombatState()end
        if self.dirty or self.viewDirty then self:Request(0,self.dirty)end
        return
    end
    if event=='UNIT_PET'and unit~='player'then return end
    if event=='CVAR_UPDATE'and tostring(unit):lower()~='showallspellranks'then return end
    if event=='LEARNED_SPELL_IN_TAB'then self.newTabs=self.newTabs or {};self.newTabs[tonumber(unit)or 1]=true end
    if event=='SPELL_UPDATE_COOLDOWN'or event=='CURRENT_SPELL_CAST_CHANGED'or event=='UPDATE_SHAPESHIFT_FORM'or event=='TRADE_SKILL_SHOW'or event=='TRADE_SKILL_CLOSE'or event=='PET_BAR_UPDATE'then self:Effects();return end
    if event=='DISPLAY_SIZE_CHANGED'or event=='UI_SCALE_CHANGED'then if not combat()and W and W.root then W:Layout();W:Render(not W.root:IsShown())end;return end
    self.viewDirty=true;self:Request(.12,event~='CVAR_UPDATE')
end
local events=CreateFrame('Frame');S.events=events
for _,event in ipairs({'PLAYER_LOGIN','UPDATE_BINDINGS','PLAYER_REGEN_DISABLED','PLAYER_REGEN_ENABLED','SPELLS_CHANGED','LEARNED_SPELL_IN_TAB','UNIT_PET','PET_BAR_UPDATE','SPELL_UPDATE_COOLDOWN','CURRENT_SPELL_CAST_CHANGED','UPDATE_SHAPESHIFT_FORM','TRADE_SKILL_SHOW','TRADE_SKILL_CLOSE','CVAR_UPDATE','DISPLAY_SIZE_CHANGED','UI_SCALE_CHANGED'})do events:RegisterEvent(event)end
events:SetScript('OnEvent',function(_,event,unit)
    if event=='PLAYER_LOGIN'then if M.ready then S:Initialize()end;return end
    if event=='PLAYER_REGEN_ENABLED'and not S.initialized then S:Initialize()end
    if event=='UPDATE_BINDINGS'then S:UpdateBindings();return end
    if event=='PLAYER_REGEN_ENABLED'and S.bindingsDirty then S:UpdateBindings()end
    for _,model in ipairs(S.models or {S})do model:Event(event,unit)end
    if event=='PLAYER_REGEN_ENABLED'and S.pendingOpen then local book=S.pendingOpen;S.pendingOpen=nil;S:Open(book)end
end)
-- Install the replacement entry even if login occurs during combat. Preparation
-- then waits for regen; normal stock bindings cannot open the old book meanwhile.
ToggleSpellBook=function(book)S:Toggle(book)end
