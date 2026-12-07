local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local P={lists=setmetatable({},{__mode='k'}),sizes={10,25,50,100}}
MCR.Pagination=P
local U=MCR.UI
local function settings()
    if MCR.Settings then return MCR:Settings() end
    local db=MCR.E.db;db.carboniteRevisited=db.carboniteRevisited or {};return db.carboniteRevisited
end
function P:Size()
    local size=tonumber(settings().listPageSize)
    for _,value in ipairs(self.sizes) do if size==value then return size end end
    return 25
end
function P:SetSize(size)
    local valid
    for _,value in ipairs(self.sizes) do if size==value then valid=true end end
    if not valid then return end
    settings().listPageSize=size
    if InCombatLockdown and InCombatLockdown() then self.pendingSize=size;return end
    for list,state in pairs(self.lists) do
        state.page=1
        if state.rows then self:Draw(list) else list:Upd() end
    end
    if MCR.SocialViews and MCR.SocialViews.guildPager then MCR.SocialViews:ResetGuildScroll();MCR.SocialViews:GuildRows() end
    if MCR.SocialViews and MCR.SocialViews.logPager then MCR.SocialViews:RefreshLog() end
    if MCR.FavoritesWindow and MCR.FavoritesWindow.pager then
        MCR.FavoritesWindow.pager.page=1;MCR.FavoritesWindow.offset=0;MCR.FavoritesWindow:Refresh()
    end
    if MCR.RefreshConfig then MCR:RefreshConfig() end
end
function P:Range(state,total,key)
    local size=self:Size()
    if state.key~=key or state.size~=size then state.page=1;state.key=key;state.size=size end
    state.total=total;state.pages=math.max(1,math.ceil(total/size))
    state.page=math.max(1,math.min(state.page or 1,state.pages))
    state.first=(state.page-1)*size+1;state.last=math.min(total,state.first+size-1)
    return state.first,state.last
end
function P:Controls(parent,change)
    local state={page=1};local frame=CreateFrame('Frame',nil,parent);state.frame=frame
    frame:SetHeight(28);frame:EnableMouse(true)
    state.previous=U:NewButton(frame,'Prev',function()change(-1)end)
    state.next=U:NewButton(frame,'Next',function()change(1)end)
    state.label=U:Label(frame,'',11,'blue')
    state.sizeButton=U:NewButton(frame,tostring(self:Size()),function()
        local size=P:Size();for i,value in ipairs(P.sizes) do if value==size then P:SetSize(P.sizes[i%#P.sizes+1]);break end end
    end)
    local function layout()
        local width=frame:GetWidth();local button=width<220 and 22 or 38
        state.previous:SetText(width<220 and '<' or __m('Prev'));state.next:SetText(width<220 and '>' or __m('Next'))
        local function place(f,x,w) f:ClearAllPoints();f:SetPoint('TOPLEFT',frame,'TOPLEFT',x,-2);f:SetWidth(w);f:SetHeight(24) end
        place(state.previous,0,button);place(state.next,button+3,button)
        place(state.sizeButton,math.max(button*2+6,width-30),30)
        if state.filter then place(state.filter,math.max(button*2+6,width-82),48) end
        place(state.label,button*2+8,math.max(1,width-button*2-(state.filter and 94 or 44)))
    end
    state.layout=layout
    frame:SetScript('OnSizeChanged',layout);layout()
    return state
end
function P:LayerControls(state)
    local frame=state.frame;local parent=frame:GetParent()
    local function above(child,owner)
        if child:GetFrameStrata()~=owner:GetFrameStrata() then child:SetFrameStrata(owner:GetFrameStrata()) end
        if child:GetFrameLevel()~=owner:GetFrameLevel()+1 then child:SetFrameLevel(owner:GetFrameLevel()+1) end
    end
    if parent then above(frame,parent) end
    for _,key in ipairs({'previous','next','sizeButton','filter'}) do if state[key] then above(state[key],frame) end end
end
function P:RefreshControls(state)
    self:LayerControls(state)
    state.label:SetText(state.page..' / '..state.pages)
    state.sizeButton:SetText(tostring(self:Size()))
    if state.page>1 then state.previous:Enable() else state.previous:Disable() end
    if state.page<state.pages then state.next:Enable() else state.next:Disable() end
    state.frame:Show()
    if state.filter then
        local query=MCR.ListQuery and MCR.ListQuery.states[state.list or state.owner]
        state.filter:SetText(query and MCR.ListQuery:Count(query)>0 and (__m('F:')..MCR.ListQuery:Count(query)) or __m('Filter'))
    end
end
function P:Attach(list,force)
    if list.MCRPager then return list.MCRPager end
    if not force then
        if list.ShA or list.FrD then return end
        local frame=list.Frm;local win
        while frame do win=frame.NxW;if win then break end;frame=frame:GetParent() end
        local name=win and win.Nam or ''
        if name=='' or name:match('^NxInfo') or name:match('^NxQuestWatch') then return end
    end
    local state
    state=self:Controls(list.Frm,function(delta)P:Change(list,delta)end)
    state.frame:SetPoint('BOTTOMLEFT',list.Frm,'BOTTOMLEFT',0,0)
    state.frame:SetPoint('BOTTOMRIGHT',list.Frm,'BOTTOMRIGHT',-11,0)
    -- Explicit width also supports the narrow offline frame contract.
    state.frame:SetWidth(math.max(1,list.Frm:GetWidth()-11))
    list.MCRPager=state;self.lists[list]=state
    state.list=list
    if MCR.ListQuery then MCR.ListQuery:Pager(list,state) end
    return state
end
function P:Change(list,delta)
    local state=list.MCRPager
    if not state then return end
    local page=math.max(1,math.min(state.pages or 1,state.page+delta))
    if page==state.page then return end
    state.page=page;list.Top=state.rows and 1 or (page-1)*self:Size()+1
    if state.rows then self:Draw(list) else list:Upd() end
end
function P:Bind(list,rows,key,render,selected)
    local state=self:Attach(list,true)
    local unchanged=state.rows==rows and state.key==key and state.size==self:Size()
    self:Range(state,#rows,key)
    state.rows,state.render,state.selected=rows,render,selected
    if unchanged then return end
    self:Draw(list)
end
function P:Draw(list)
    local state=list.MCRPager
    if not state or not state.rows then return end
    self:Range(state,#state.rows,state.key)
    local oldTop=list.Top or 1;local selected=list:IGD();list:Emp();list.SCI=nil;list.Sel=0
    for index=state.first,state.last do
        local row=state.rows[index];list:ItA(index);state.render(list,row,index)
        if state.selected and state.selected(row,index) or not state.selected and list.Dat[list.Num]==selected then list.Sel=list.Num end
    end
    list.Top=math.max(1,math.min(oldTop,math.max(1,list.Num-list.Vis+1)))
    list:Upd();state.draws=(state.draws or 0)+1
end
local update=Nx.Lis.Upd
function Nx.Lis:Upd(...)
    local state=P:Attach(self)
    if not state then return update(self,...) end
    if MCR.ListQuery and MCR.ListQuery.Legacy and not state.rows then MCR.ListQuery:Legacy(self) end
    if self.FrD then state.frame:Hide();return update(self,...) end
    if self.Col[1] and not self.Col[1].ClW then self:Res1(self.Frm:GetWidth(),self.Frm:GetHeight()) end
    local total=state.rows and #state.rows or self.Num
    local key=state.key
    if not state.rows then
        local owner=self.Use
        key=type(owner)=='table' and owner.EdB and owner.EdB.GetText and owner.EdB:GetText() or ''
    end
    P:Range(state,total,key)
    state.frame:SetWidth(math.max(1,self.Frm:GetWidth()-11))
    local footer=28
    local visible=math.max(0,math.floor((self.Frm:GetHeight()-self.HdH-footer)/self:GLH()))
    visible=math.min(visible,P:Size(),state.rows and self.Num or math.max(0,state.last-state.first+1))
    local changed=self.Vis~=visible;self.Vis=visible
    if changed then self:CrS();self:CrB() end
    -- Sort the complete legacy model once, before temporarily bounding Num.
    if self.SCI and not self.Sor then self:Sor1() end
    local saved=self.Num
    local first=state.rows and 1 or state.first
    local last=state.rows and self.Num or state.last
    self.Top=math.max(first,math.min(self.Top,math.max(first,last-visible+1)))
    self.Num=last
    local ok,result=pcall(update,self,...)
    self.Num=saved
    if not ok then error(result,0) end
    if self.Sli then self.Sli:Set(self.Top,first,last,visible);self.Sli:Upd() end
    P:RefreshControls(state)
    if MCR.ListQuery then MCR.ListQuery:Header(self) end
    return result
end
local selectRow=Nx.Lis.Sel1
function Nx.Lis:Sel1(index,...)
    local state=self.MCRPager
    if state and not state.rows and index>0 then state.page=math.floor((index-1)/P:Size())+1 end
    return selectRow(self,index,...)
end
local mouseDown=Nx.Lis.OMD
function Nx.Lis.OMD(frame,button)
    local list=this and this.NxI
    if list and list.MCRPager then
        local x,y=Nx.U_IMO(this)
        if x then
            local offset=this:GetHeight()-y-list.HdH
            if offset<0 or offset>=list.Vis*list:GLH() then return end
        end
    end
    return mouseDown(frame,button)
end
local sort=Nx.Lis.CoS2
function Nx.Lis:CoS2(...)
    if MCR.ListQuery and MCR.ListQuery.states[self] then return MCR.ListQuery:Sort(self,...) end
    if self.MCRPager then self.MCRPager.page=1;self.Top=1 end
    return sort(self,...)
end
function MCR:ListOptions()
    return {type='group',name=function() return __m('Lists and paging') end,order=4,args={
        size={type='select',name=function() return __m('Rows per page') end,order=1,values={[10]='10',[25]='25',[50]='50',[100]='100'},
            get=function()return P:Size()end,set=function(_,value)P:SetSize(value)end},
        help={type='description',order=2,name=function() return __m('Prev / Next pages apply to browsing lists. The number button cycles page size. Filter opens context-specific column controls. Headings cycle ascending / descending / source order; right-click opens filters, Shift-drag resizes columns. Queries cover every page; Navigate nearest searches all filtered results. Quest watch and Info HUD stay compact.') end}}}
end
local events=CreateFrame('Frame');events:RegisterEvent('PLAYER_REGEN_ENABLED')
events:SetScript('OnEvent',function()
    if P.pendingSize then local size=P.pendingSize;P.pendingSize=nil;P:SetSize(size) end
end)
