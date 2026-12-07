local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local Q={states=setmetatable({},{__mode='k'})};MCR.ListQuery=Q
local U=MCR.UI
local function finite(v)return type(v)=='number' and v==v and v>-math.huge and v<math.huge end
function Q:Plain(value)
    if value==nil then return '' end
    return (tostring(value):gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''))
end
local function known(v)return v~=nil and v~=''end
local function settings()
    local s=MCR:Settings();s.listQueries=s.listQueries or {};return s.listQueries
end
function Q:State(owner,key,schema,changed)
    local state=self.states[owner]
    if not state then state={owner=owner,revision=0,builds=0};self.states[owner]=state end
    local profile=settings()
    if state.key~=key or state.profile~=profile then
        if self.editor and self.editor.owner==owner then self.editor.frame:Hide() end
        if self.pendingOpen==owner then self.pendingOpen=nil end
        state.profile=profile
        state.key=key;state.source=nil;state.revision=state.revision+1
        local saved=profile[key] or {};state.filters=saved.filters or {};state.sort=saved.sort
    end
    state.schema=schema;state.changed=changed;state.fields={}
    for _,field in ipairs(schema) do state.fields[field.key]=field end
    return state
end
local function enumKey(value)return value==nil and '__unknown' or type(value)..':'..tostring(value)end
function Q:Compare(a,b,field)
    if type(a)=='table' and type(b)=='table' then
        for i=1,math.max(#a,#b) do if a[i]~=b[i] then
            if a[i]==nil then return 1 elseif b[i]==nil then return -1 end
            return a[i]<b[i] and -1 or 1
        end end
        return 0
    end
    if type(a)=='string' then a=a:lower() end
    if type(b)=='string' then b=b:lower() end
    if a==b then return 0 end
    if type(a)~=type(b) then a,b=tostring(a),tostring(b) end
    return a<b and -1 or 1
end
function Q:Matches(value,filter,field)
    if not filter then return true end
    if field.kind=='enum' or field.kind=='boolean' then
        return not filter.values or filter.values[enumKey(value)]==true
    end
    if field.kind=='number' or field.kind=='time' or field.kind=='range' then
        if not filter.min and not filter.max then return true end
        if not known(value) then return filter.unknown==true end
        local low,high=value,value
        if type(value)=='table' then low,high=value[1],value[2] end
        if not finite(low) or not finite(high) then return filter.unknown==true end
        return not (filter.min and high<filter.min or filter.max and low>filter.max)
    end
    local text=filter.text or ''
    if text=='' then return true end
    if type(value)=='table' then value=value.text or table.concat(value,' ') end
    return self:Plain(value):lower():find(text:lower(),1,true)~=nil
end
function Q:Run(owner,rows,key,schema,getter,changed,version)
    local state=self:State(owner,key,schema,changed)
    if state.source~=rows or state.sourceVersion~=version then
        state.source=rows;state.sourceVersion=version;state.data={};state.byRow={}
        for index,row in ipairs(rows) do
            local data={row=row,index=index,values={},order={}}
            for _,field in ipairs(schema) do
                local value=getter(row,field)
                if field.kind=='text' then value=self:Plain(value) end
                data.values[field.key]=value
                data.order[field.key]=field.order and field.order(row) or value
            end
            state.data[index]=data;state.byRow[row]=data
        end
        state.applied=nil
    end
    if state.applied==state.revision then return state.result,state end
    local accepted={}
    for _,data in ipairs(state.data) do
        local show=true
        for field,filter in pairs(state.filters) do
            local descriptor=state.fields[field]
            if descriptor and not self:Matches(data.values[field],filter,descriptor) then show=false;break end
        end
        if show then accepted[data.index]=true end
    end
    local groups={}
    for _,data in ipairs(state.data) do if accepted[data.index] and data.row.group then groups[data.row.group]=true end end
    for _,data in ipairs(state.data) do if data.row.group and groups[data.row.group] then accepted[data.index]=true end end
    -- Hierarchical native lists retain their parent/header rows and sort siblings.
    for _,data in ipairs(state.data) do if accepted[data.index] then
        local parent=data.row.parent
        while parent do accepted[parent]=true;parent=rows[parent] and rows[parent].parent end
    end end
    local sort=state.sort;local field=sort and state.fields[sort.key]
    local function compare(a,b)
        if a.row.group and a.row.group==b.row.group then return a.index<b.index end
        if field then
            local av,bv=a.order[field.key],b.order[field.key]
            if known(av)~=known(bv) then return known(av) end
            if known(av) then local result=Q:Compare(av,bv,field)
                if result~=0 then return sort.descending and result>0 or not sort.descending and result<0 end
            end
        end
        return a.index<b.index
    end
    local children={};local hierarchy=false
    for _,data in ipairs(state.data) do if data.row.parent then hierarchy=true;break end end
    local result={}
    if hierarchy then
        for _,data in ipairs(state.data) do if accepted[data.index] then
            local parent=data.row.parent or 0;children[parent]=children[parent] or {};children[parent][#children[parent]+1]=data
        end end
        local function visit(parent)
            local branch=children[parent] or {};table.sort(branch,compare)
            for _,data in ipairs(branch) do result[#result+1]=data.row;visit(data.index) end
        end
        visit(0)
    else
        local ordered={};for _,data in ipairs(state.data) do if accepted[data.index] then ordered[#ordered+1]=data end end
        table.sort(ordered,compare);for _,data in ipairs(ordered) do result[#result+1]=data.row end
    end
    state.result=result;state.applied=state.revision;state.builds=state.builds+1
    if owner.MCRPager then owner.MCRPager.query=state end
    return result,state
end
function Q:Set(owner,filters,sort)
    local state=self.states[owner];if not state then return false,'List is not ready.' end
    local clean={}
    for key,filter in pairs(filters or {}) do
        local field=state.fields[key]
        if not field then return false,'Column not present: '..key end
        if filter.min~=nil and not finite(filter.min) or filter.max~=nil and not finite(filter.max) then return false,'Enter a valid number.' end
        if filter.min and filter.max and filter.min>filter.max then return false,'Minimum cannot exceed maximum.' end
        clean[key]={min=filter.min,max=filter.max,text=filter.text,values=filter.values,unknown=filter.unknown}
    end
    if sort and not state.fields[sort.key] then return false,'Column not present: '..sort.key end
    if owner.MCRFullSource and owner.MCRViewIndices then owner.MCRFullSource.selected=owner.MCRViewIndices[owner.Sel] or owner.MCRFullSource.selected end
    state.filters=clean;state.sort=sort;state.revision=state.revision+1
    settings()[state.key]={filters=clean,sort=sort}
    if owner.MCRPager then owner.MCRPager.page=1;owner.Top=1 end
    if state.changed then state.changed() elseif owner.Upd then owner:Upd() end
    return true
end
function Q:Sort(owner,column)
    local state=self.states[owner];if not state then return end
    local key=column
    if type(column)=='number' then
        key=nil;for _,field in ipairs(state.schema) do if field.column==column then key=field.key;break end end
    end
    if not key or not state.fields[key] then return end
    local old=state.sort;local sort={key=key}
    if old and old.key==key then if old.descending then sort=nil else sort.descending=true end end
    return self:Set(owner,state.filters,sort)
end
function Q:Header(owner)
    local state=self.states[owner];if not state or not owner.Col then return end
    for index,column in ipairs(owner.Col) do
        local label=column.Nam or ''
        if label=='' then for _,field in ipairs(state.schema) do if field.column==index and field.kind~='boolean' then label=field.label;break end end end
        if state.sort and state.fields[state.sort.key] and state.fields[state.sort.key].column==index then label=label..(state.sort.descending and ' v' or ' ^') end
        if column.FSt and column.FSt:GetText()~=label then column.FSt:SetText(label) end
    end
end
function Q:Count(state)local n=0;for _ in pairs(state.filters) do n=n+1 end;return n end
function Q:Pager(list,pager)
    if pager.filter then return end
    pager.filter=U:NewButton(pager.frame,'Filter',function()Q:Open(list)end)
    if pager.layout then pager.layout() end
end
local function input(parent)
    local box=CreateFrame('EditBox',nil,parent);box:SetAutoFocus(false);box:SetHeight(24);U:Edit(box)
    box:SetScript('OnEscapePressed',function(self)self:ClearFocus();Q.editor.frame:Hide()end)
    return box
end
local function rectangle(frame,parent,x,y,w,h)
    frame:ClearAllPoints();frame:SetPoint('TOPLEFT',parent,'TOPLEFT',x,-y);frame:SetWidth(w);frame:SetHeight(h)
    if frame.IsObjectType and frame:IsObjectType('Frame') then
        frame:SetFrameStrata(parent:GetFrameStrata());frame:SetFrameLevel(parent:GetFrameLevel()+1)
    end
end
function Q:Editor()
    if self.editor then return self.editor end
    local editor={rows={}};self.editor=editor
    local frame=CreateFrame('Frame','MCRListFilters',UIParent);editor.frame=frame;U:Frame(frame)
    frame:SetFrameStrata('DIALOG');frame:EnableMouse(true);frame:SetClampedToScreen(true);frame:SetWidth(550)
    editor.title=U:Label(frame,'Column filters and sorting',12,'gold');rectangle(editor.title,frame,10,8,465,24)
    editor.close=U:NewButton(frame,'X',function()frame:Hide()end);rectangle(editor.close,frame,510,6,28,24)
    U:Close(editor.close)
    editor.message=U:Label(frame,'',11,'blue')
    editor.apply=U:NewButton(frame,'Apply',function()Q:ApplyEditor()end)
    editor.clear=U:NewButton(frame,'Clear filters',function()Q:Set(editor.owner,{},nil);frame:Hide()end)
    frame:HookScript('OnHide',function() CloseDropDownMenus() end)
    if UISpecialFrames then table.insert(UISpecialFrames,'MCRListFilters') end
    return editor
end
function Q:PositionEditor()
    local editor=self.editor;if not editor or not editor.host then return end
    local frame,host=editor.frame,editor.host
    U:PlaceSidekick(frame,host,550,editor.height or 350)
    frame:SetFrameStrata(host:GetFrameStrata());frame:SetFrameLevel(host:GetFrameLevel()+60)
    local function children(parent)
        for _,child in ipairs({parent:GetChildren()}) do
            child:SetFrameStrata(parent:GetFrameStrata())
            child:SetFrameLevel(math.max(0,parent:GetFrameLevel()+(child==parent.backdrop and -1 or 1)))
            if child~=parent.backdrop then children(child) end
        end
    end
    children(frame)
end
function Q:Open(owner)
    local state=self.states[owner];if not state then return end
    if InCombatLockdown and InCombatLockdown() then self.pendingOpen=owner;return end
    local social=MCR.SocialViews
    local editor=self:Editor();editor.owner=owner;editor.sort=state.sort and {key=state.sort.key,descending=state.sort.descending}
    local context=owner.Frm or owner.frame;local host=owner.MCRSidekickHost
    local ancestor=context
    while not host and ancestor do
        if ancestor.NxW then host=ancestor.NxW.Frm end
        ancestor=ancestor:GetParent()
    end
    host=host or context or UIParent
    if social and Nx.Soc.Win1 and host==Nx.Soc.Win1.Frm then social:CloseGuildSidekicks()end
    local frame=editor.frame;editor.host=host;editor.context=context;frame:SetParent(host)
    editor.hostHooks=editor.hostHooks or setmetatable({},{__mode='k'})
    if not editor.hostHooks[host] then
        editor.hostHooks[host]=true
        for _,method in ipairs({'SetFrameLevel','SetFrameStrata'}) do hooksecurefunc(host,method,function()
            if Q.editor.host==host and Q.editor.frame:IsShown() then Q:PositionEditor() end
        end) end
    end
    if context and not context.MCRFilterCloseHook then
        context.MCRFilterCloseHook=true
        context:HookScript('OnHide',function() if Q.editor.context==context then Q.editor.frame:Hide() end end)
    end
    local width=math.max(180,math.min(550,UIParent:GetWidth()-24))
    local labelWidth=math.min(150,math.floor(width*.28));local inputX=labelWidth+13
    local inputWidth=math.max(30,width-inputX-80);local half=math.floor((inputWidth-7)/2)
    rectangle(editor.title,frame,10,8,width-65,24);rectangle(editor.close,frame,width-40,6,28,24)
    for index,field in ipairs(state.schema) do
        local slot=editor.rows[index]
        if not slot then
            slot={};editor.rows[index]=slot
            slot.label=U:Label(frame,'',11,'gold');slot.first=input(frame);slot.second=input(frame)
            slot.dropdown=CreateFrame('Frame','MCRListFilter'..index,frame,'UIDropDownMenuTemplate');slot.values={}
            local target=slot
            UIDropDownMenu_Initialize(slot.dropdown,function()
                local info=UIDropDownMenu_CreateInfo();info.text='All';info.isNotRadio=true;info.checked=not target.values or not next(target.values)
                info.func=function()target.values={};UIDropDownMenu_SetText(target.dropdown,'All')end;UIDropDownMenu_AddButton(info)
                for _,choice in ipairs(target.choices or {}) do
                    local item=UIDropDownMenu_CreateInfo();local key=choice.key
                    item.text=choice.label;item.isNotRadio=true;item.keepShownOnClick=true;item.checked=target.values and target.values[key] or false
                    item.func=function()target.values=target.values or {};target.values[key]=not target.values[key] or nil;UIDropDownMenu_SetText(target.dropdown,'Selected values')end
                    UIDropDownMenu_AddButton(item)
                end
            end)
            local skin=MCR.E.GetModule and MCR.E:GetModule('Skins',true);if skin and skin.HandleDropDownBox then skin:HandleDropDownBox(slot.dropdown) end
            slot.ascending=U:NewButton(frame,'^',function()editor.sort={key=target.field.key};editor.message:SetText(__m('Sort: ')..target.field.label..__m(' (ascending)'))end)
            slot.descending=U:NewButton(frame,'v',function()editor.sort={key=target.field.key,descending=true};editor.message:SetText(__m('Sort: ')..target.field.label..__m(' (descending)'))end)
        end
        slot.field=field;slot.label:SetText(field.label);local y=39+(index-1)*33
        rectangle(slot.label,frame,10,y+4,labelWidth,24);rectangle(slot.first,frame,inputX,y,half,24);rectangle(slot.second,frame,inputX+half+7,y,half,24)
        rectangle(slot.dropdown,frame,inputX-16,y-3,inputWidth+11,28);rectangle(slot.ascending,frame,width-69,y,26,24);rectangle(slot.descending,frame,width-38,y,26,24)
        local button=_G['MCRListFilter'..index..'Button']
        if button then button:SetFrameStrata(slot.dropdown:GetFrameStrata());button:SetFrameLevel(slot.dropdown:GetFrameLevel()+1) end
        local filter=state.filters[field.key] or {};slot.first:Hide();slot.second:Hide();slot.dropdown:Hide();slot.label:Show();slot.ascending:Show();slot.descending:Show()
        if field.kind=='enum' or field.kind=='boolean' then
            slot.values={};for key,value in pairs(filter.values or {}) do slot.values[key]=value end
            local choices={};for _,data in ipairs(state.data or {}) do local value=data.values[field.key];choices[enumKey(value)]=value==nil and 'Unknown' or tostring(value) end
            slot.choices={};for key,label in pairs(choices) do slot.choices[#slot.choices+1]={key=key,label=label} end
            table.sort(slot.choices,function(a,b)return a.label<b.label end)
            UIDropDownMenu_SetText(slot.dropdown,next(slot.values) and 'Selected values' or 'All');slot.dropdown:Show()
        elseif field.kind=='number' or field.kind=='time' or field.kind=='range' then
            slot.first:SetText(filter.min and (field.kind=='time' and date('%Y-%m-%d %H:%M',filter.min) or tostring(filter.min)) or '')
            slot.second:SetText(filter.max and (field.kind=='time' and date('%Y-%m-%d %H:%M',filter.max) or tostring(filter.max)) or '')
            slot.first:Show();slot.second:Show()
        else
            slot.first:SetWidth(inputWidth);slot.first:SetText(filter.text or '');slot.first:Show()
        end
    end
    for index=#state.schema+1,#editor.rows do local slot=editor.rows[index];for _,name in ipairs({'label','first','second','dropdown','ascending','descending'}) do slot[name]:Hide() end end
    local y=43+#state.schema*33;editor.height=y+68
    rectangle(editor.message,frame,10,y,width-22,24);editor.message:SetText(__m('Numbers: minimum / maximum. Dates: YYYY-MM-DD HH:MM.'))
    local actionWidth=math.min(145,math.floor((width-30)/2))
    rectangle(editor.clear,frame,10,y+30,actionWidth,26);rectangle(editor.apply,frame,width-12-actionWidth,y+30,actionWidth,26)
    self:PositionEditor();frame:Show()
end
function Q:ParseNumber(text,kind)
    if text=='' then return nil end
    local number=tonumber(text);if finite(number) then return number end
    if kind=='time' then
        local year,month,day,hour,minute=text:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)%s+(%d%d):(%d%d)$')
        if year and tonumber(month)>=1 and tonumber(month)<=12 and tonumber(day)>=1 and tonumber(day)<=31 and tonumber(hour)<24 and tonumber(minute)<60 then
            return time({year=tonumber(year),month=tonumber(month),day=tonumber(day),hour=tonumber(hour),min=tonumber(minute),sec=0})
        end
    end
    return false
end
function Q:ApplyEditor()
    local editor=self.editor;local state=self.states[editor.owner];local filters={}
    for index,field in ipairs(state.schema) do
        local slot=editor.rows[index]
        if field.kind=='enum' or field.kind=='boolean' then if next(slot.values) then filters[field.key]={values=slot.values} end
        elseif field.kind=='number' or field.kind=='time' or field.kind=='range' then
            local minimum=self:ParseNumber(slot.first:GetText(),field.kind);local maximum=self:ParseNumber(slot.second:GetText(),field.kind)
            if minimum==false or maximum==false then editor.message:SetText(__m('Invalid value: ')..field.label);return end
            if minimum or maximum then filters[field.key]={min=minimum,max=maximum} end
        else local text=slot.first:GetText();if text~='' then filters[field.key]={text=text} end end
    end
    local ok,message=self:Set(editor.owner,filters,editor.sort)
    if ok then editor.frame:Hide() else editor.message:SetText(message) end
end
local header=Nx.Lis.OHMD
function Nx.Lis.OHMD(frame,button)
    local list=this and this.NxI
    if list and Q.states[list] and not IsShiftKeyDown() then
        local x=Nx.U_IMO(this);local column=x and list:CHT(x)
        if column then if button=='LeftButton' then Q:Sort(list,column) elseif button=='RightButton' then Q:Open(list) end;return end
    end
    return header(frame,button)
end
local events=CreateFrame('Frame')
for _,event in ipairs({'PLAYER_REGEN_ENABLED','DISPLAY_SIZE_CHANGED','UI_SCALE_CHANGED'}) do events:RegisterEvent(event) end
events:SetScript('OnEvent',function()
    if InCombatLockdown and InCombatLockdown() then return end
    local owner=Q.pendingOpen;Q.pendingOpen=nil
    local context=owner and (owner.Frm or owner.frame)
    if context and context:IsVisible() then Q:Open(owner) end
    if Q.editor and Q.editor.frame:IsVisible() then Q:PositionEditor() end
end)
