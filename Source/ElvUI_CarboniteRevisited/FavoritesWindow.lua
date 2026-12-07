local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizeCarboniteRevisited
if not M or M.blocked then return end
local F,U,P,Q=M.Favorites,M.UI,M.Pagination,M.ListQuery
local W={rows={},libraryButtons={},stopButtons={},labels={},drafts={},offset=0,libraryOffset=0}
M.FavoritesWindow=W
local function t(en,hu)return F:T(en,hu)end
local function button(parent,en,hu,click)
    local frame=U:NewButton(parent,t(en,hu),click);W.labels[#W.labels+1]={frame=frame,en=en,hu=hu};return frame
end
local function label(parent,en,hu,size,role)
    local frame=U:Label(parent,t(en,hu),size,role);W.labels[#W.labels+1]={frame=frame,en=en,hu=hu};return frame
end
local function combat()return InCombatLockdown and InCombatLockdown()end
local function above(frame,parent,extra)
    if frame.SetFrameLevel and (not frame.IsObjectType or frame:IsObjectType('Frame'))then
        frame:SetFrameStrata(parent:GetFrameStrata());frame:SetFrameLevel(parent:GetFrameLevel()+(extra or 1))
        if frame.backdrop then frame.backdrop:SetFrameLevel(math.max(0,frame:GetFrameLevel()-1))end
        if frame.GetChildren then for _,child in ipairs({frame:GetChildren()})do if child~=frame.backdrop and child~=frame then above(child,frame)end end end
    end
end
local function rect(frame,parent,x,y,w,h)
    frame:ClearAllPoints();frame:SetPoint('TOPLEFT',parent,'TOPLEFT',x,-y);frame:SetWidth(math.max(1,w));frame:SetHeight(math.max(1,h));above(frame,parent)
end
local function show(frame,on)if on then frame:Show()else frame:Hide()end end
local function enable(frame,on)if on then frame:Enable()else frame:Disable()end end
local function edit(parent,limit)
    local box=CreateFrame('EditBox',nil,parent);box:SetAutoFocus(false);box:SetMaxLetters(limit or 100);U:Edit(box)
    box:SetScript('OnEscapePressed',function(b)b:ClearFocus()end);return box
end
local function scroll(parent,name,changed)
    local frame=CreateFrame('ScrollFrame',name,parent,'FauxScrollFrameTemplate')
    frame:SetScript('OnVerticalScroll',function(f,value)FauxScrollFrame_OnVerticalScroll(f,value,W.rowHeight or 24,changed)end)
    local bar=_G[name..'ScrollBar'];local skin=M.E:GetModule('Skins',true)
    if skin and skin.HandleScrollBar and bar then skin:HandleScrollBar(bar)end
    return frame
end
function W:Message(text)if self.status then self.status:SetText(text or '')end end
function W:Kind(row)return row.kind=='place'and t('Place','Hely')or row.kind=='route'and t('Route','Útvonal')or row.kind=='comment'and t('Comment','Megjegyzés')or t('Legacy entry','Régi elem')end
function W:EnsureCollection()
    if not F:Collection(F.collection)then
        F.collection=nil;for _,row in ipairs(F:Library())do if not row.folder then F.collection=row.value;break end end
    end
    Nx.Fav.CuF=F.collection
end
function W:QueryKey()
    local parts={};local current=F.collection;local seen={}
    while current and not seen[current]do
        seen[current]=true;local _,row=F:Attached(current);if not row then break end
        table.insert(parts,1,tostring(row.index));current=row.parent
    end
    return 'Favourites/'..table.concat(parts,'/')..'/'..(M:Settings().favoritesLanguage or 'en')
end
function W:Refresh(index)
    if not self.root or not Nx.Fav.Win1:IsShown()then return end
    if self.rendering then return end
    self:EnsureCollection()
    if index then self.librarySelection=F.collection;self.selected=nil;for _,row in ipairs(F:Rows(F.collection))do if row.index==index then self.selected=row;break end end
    elseif self.selected and not F:Valid(self.selected)then self.selected=nil end
    self:Render()
end
function W:SelectOriginal(collection,index)
    if not F:Collection(collection)then return end
    F.collection=collection;Nx.Fav.CuF=collection;Nx.Fav.CII=index;self.selected=nil
    for _,row in ipairs(F:Rows(collection))do if index>=row.index and index<=row.last then self.selected=row;break end end
    self.offset=0;self.pager.page=1
    if self.selected then self.panel='detail'end;self:Refresh()
end
function W:Choose(row)
    self.pick=nil
    self.selected=row;Nx.Fav.CuF=row.collection;Nx.Fav.CII=row.index
    if not(self.panel=='edit'and self.draft and self.draft.kind=='route')then self.panel='detail'end
    self:Render();self:Message(t('Selected. Use Navigate to start tracking.','Kijelölve. A navigációt külön indíthatod.'))
end
function W:Dropdown(parent,name,choices,select)
    local frame=CreateFrame('Frame',name,parent,'UIDropDownMenuTemplate');UIDropDownMenu_SetWidth(frame,250)
    local skin=M.E:GetModule('Skins',true);if skin and skin.HandleDropDownBox then skin:HandleDropDownBox(frame,250)end
    UIDropDownMenu_Initialize(frame,function()
        for _,choice in ipairs(choices())do
            local value=choice;local info=UIDropDownMenu_CreateInfo();info.text=value.name;info.notCheckable=true
            info.func=function()select(value.value);CloseDropDownMenus()end;UIDropDownMenu_AddButton(info)
        end
    end)
    return frame
end
function W:Create()
    if self.root then return end
    local win=Nx.Win:Cre('NxFav',240,nil,nil,1);Nx.Fav.Win1=win;win.Frm.NxI=Nx.Fav
    win:CrB(true,true);win:STLH(24);win:STXO(4);win:ILD(nil,-.2,-.2,-.55,-.65)
    win.Frm:SetClampedToScreen(true);if win.Frm.SetMinResize then win.Frm:SetMinResize(620,420)end
    local root=CreateFrame('Frame',nil,win.Frm);self.root=root;root:EnableMouse(true);U:Frame(root)
    self.heading=U:Label(root,'',12,'gold');self.count=U:Label(root,'',11)
    self.libraryTitle=label(root,'Collections','Gyűjtemények',11,'gold')
    self.newCollection=button(root,'+ Collection','+ Gyűjtemény',function()W:CreateCollection(false)end)
    self.manage=button(root,'Organize...','Rendezés...',function()W:Manage()end)
    self.add=button(root,'+ Add','+ Hozzáadás',function()W:BeginAdd()end)
    self.search=edit(root,100);self.search:SetScript('OnTextChanged',function()W.offset=0;W.pager.page=1;W:Render()end)
    self.searchLabel=label(root,'Search name, zone or comment','Keresés: név, zóna vagy megjegyzés',11)
    self.clear=button(root,'Clear','Törlés',function()W.search:SetText('');Q:Set(W.query,{},nil)end)
    self.headers={}
    for i,key in ipairs({'name','kind','zone'})do
        local field=key;self.headers[i]=U:NewButton(root,({'Name','Type','Location'})[i],function()Q:Sort(W.query,field)end);U:Header(self.headers[i])
    end
    self.libraryScroll=scroll(root,'MCRFavoritesLibraryScroll',function()W.libraryOffset=FauxScrollFrame_GetOffset(W.libraryScroll);W:RenderLibrary()end)
    self.itemScroll=scroll(root,'MCRFavoritesItemScroll',function()W.offset=FauxScrollFrame_GetOffset(W.itemScroll);W:RenderItems()end)
    for i=1,40 do
        local button=U:NewButton(root,'',function(b)
            local row=b.row;if not row then return end
            W.librarySelection=row.value
            W.pick=nil
            if row.folder then W:Manage()else F.collection=row.value;Nx.Fav.CuF=row.value;W.selected=nil;W.offset=0;W.pager.page=1;W:Refresh()end
        end);self.libraryButtons[i]=button;U:Row(button,i,false)
        local row=U:NewButton(root,'',function(b)if b.row then W:Choose(b.row)end end);row.cols={}
        for j=1,3 do row.cols[j]=U:Label(row,'',11)end
        self.rows[i]=row;U:Row(row,i,false)
    end
    self.empty=U:Label(root,'',12,'blue')
    self.firstAdd=button(root,'Save a place','Hely mentése',function()W:BeginAdd()end)
    self.pager=P:Controls(root,function(delta)
        W.pager.page=math.max(1,math.min(W.pager.pages or 1,W.pager.page+delta));W.offset=0;W:RenderItems()
    end)
    self.query={Frm=root,MCRSidekickHost=win.Frm};self.query.MCRPager=self.pager;self.pager.owner=self.query
    Q:Pager(self.query,self.pager)
    self.pager.filter:SetScript('OnClick',function()
        W.pick=nil;W.panel=nil;if W.side then W.side:Hide()end;Q:Open(W.query)
    end)
    self.status=U:Label(root,'',11,'blue');self.undo=button(root,'Undo','Visszavonás',function()if F:Undo()then W:Message(t('Change undone.','Módosítás visszavonva.'))end end)
    self.navLabel=U:Label(root,'',11,'blue')
    self.navPrevious=button(root,'Previous stop','Előző megálló',function()W:Result(F:Step(-1))end)
    self.navNext=button(root,'Next stop','Következő megálló',function()W:Result(F:Step(1))end)
    self.navStop=button(root,'Stop','Leállítás',function()F:Stop();W:Render()end)
    win.Frm:HookScript('OnShow',function()W:Layout();W:Refresh()end)
    win.Frm:HookScript('OnHide',function()
        W.pick=nil;W.pendingOpen=nil;if W.side then W.side:Hide()end
        if Q.editor and Q.editor.owner==W.query then Q.editor.frame:Hide()end
        W.search:ClearFocus()
    end)
    if UISpecialFrames then table.insert(UISpecialFrames,win.Frm:GetName())end
    win:Show(false);self:Layout()
end
function W:Open(toggle)
    if toggle and self.pendingOpen and not(Nx.Fav.Win1 and Nx.Fav.Win1:IsShown())then self.pendingOpen=nil;return end
    if toggle and Nx.Fav.Win1 and Nx.Fav.Win1:IsShown()then self.pendingOpen=nil;Nx.Fav.Win1:Show(false);return end
    if combat()then self.pendingOpen=true;return end
    if not F:Root()then return end
    self:Create();local win=Nx.Fav.Win1
    if toggle and win:IsShown()then win:Show(false);return end
    win:SeT("|cff76b8e7Mortoize's|r |cffd7b56dCarbonite Revisited|r / Favourites")
    win:Show(true);self:Layout();self:Refresh()
end
function W:ProfileChanged()
    if self.root and Nx.Fav.Win1:IsShown()and not combat()then self:Layout();self:Refresh()end
end
function W:LanguageChanged()
    for _,entry in ipairs(self.labels)do entry.frame:SetText(t(entry.en,entry.hu))end
    self:ProfileChanged()
end
function W:Layout()
    if not self.root or self.layingOut or combat()then return end;self.layingOut=true
    local host=Nx.Fav.Win1.Frm
    local width=math.max(1,host:GetWidth()-16);local height=math.max(1,host:GetHeight()-(Nx.Fav.Win1.ToH or 24)-16)
    rect(self.root,host,8,(Nx.Fav.Win1.ToH or 24)+8,width,height);above(self.root,host,10)
    local left=math.min(180,math.floor(width*.26));local x=left+12;local right=math.max(1,width-x)
    self.left,self.bodyX,self.bodyWidth,self.bodyHeight=left,x,right,height
    self.rowHeight=math.max(24,(M.E.db.general.fontSize or 11)+10)
    rect(self.libraryTitle,self.root,0,0,left,22);rect(self.newCollection,self.root,0,26,left,26);rect(self.manage,self.root,0,56,left,26)
    local libH=math.max(24,height-140);self.libraryVisible=math.max(1,math.min(40,math.floor(libH/self.rowHeight)))
    rect(self.libraryScroll,self.root,0,88,left-20,self.libraryVisible*self.rowHeight)
    for i,button in ipairs(self.libraryButtons)do rect(button,self.root,0,88+(i-1)*self.rowHeight,left-20,self.rowHeight-1)end
    rect(self.heading,self.root,x,0,math.max(1,right-135),22);rect(self.add,self.root,width-128,0,128,26)
    rect(self.searchLabel,self.root,x,28,right,18);rect(self.search,self.root,x,49,math.max(1,right-66),24);rect(self.clear,self.root,width-60,49,60,24)
    local active=F.active;local top=active and 133 or 81
    rect(self.navLabel,self.root,x,78,right,20)
    rect(self.navPrevious,self.root,x,100,math.min(110,right*.34),26);rect(self.navNext,self.root,x+math.min(114,right*.35),100,math.min(110,right*.34),26);rect(self.navStop,self.root,width-78,100,78,26)
    self.tableTop=top+26;local tableH=math.max(24,height-self.tableTop-96)
    self.visible=math.max(1,math.min(40,math.floor(tableH/self.rowHeight)))
    local widths={right*.44,right*.21,right*.35};local cx=x
    for i,header in ipairs(self.headers)do rect(header,self.root,cx,top,widths[i],24);cx=cx+widths[i]end
    rect(self.itemScroll,self.root,x,self.tableTop,right-22,self.visible*self.rowHeight)
    for i,row in ipairs(self.rows)do
        rect(row,self.root,x,self.tableTop+(i-1)*self.rowHeight,right-22,self.rowHeight-1);local at=4
        for j,font in ipairs(row.cols)do rect(font,row,at,0,math.max(1,widths[j]-(j==3 and 28 or 8)),self.rowHeight-1);at=at+widths[j]end
    end
    rect(self.empty,self.root,x+8,self.tableTop+16,right-30,58);rect(self.firstAdd,self.root,x+8,self.tableTop+78,150,26)
    rect(self.pager.frame,self.root,x,height-92,right,28);rect(self.count,self.root,x,height-60,right,18)
    rect(self.status,self.root,0,height-38,math.max(1,width-115),36);rect(self.undo,self.root,width-108,height-30,108,26)
    if self.side and self.side:IsShown()then self:SideLayout()end
    if Q.editor and Q.editor.owner==self.query and Q.editor.frame:IsShown()then Q:PositionEditor()end
    self.layingOut=nil
end
function W:RenderLibrary()
    local rows=F:Library();self.libraryOffset=math.max(0,math.min(self.libraryOffset,#rows-self.libraryVisible))
    FauxScrollFrame_Update(self.libraryScroll,#rows,self.libraryVisible,self.rowHeight)
    for i,button in ipairs(self.libraryButtons)do
        local row=i<=self.libraryVisible and rows[self.libraryOffset+i];button.row=row
        if row then
            local indent=string.rep('  ',math.min(6,row.depth));button:SetText(indent..(row.folder and t('[Folder] ','[Mappa] ')or '')..row.name)
            U:Row(button,i,row.value==(self.librarySelection or F.collection));button:Show()
        else button:Hide()end
    end
end
function W:RenderItems()
    if not self.root or self.drawingItems then return end;self.drawingItems=true
    local all=F:Rows(F.collection);local search=(self.search:GetText()or ''):lower()
    if self.searchRows~=all or self.searchValue~=search then
        self.searchRows,self.searchValue=all,search;self.filtered={}
        for _,row in ipairs(all)do
            if search==''or row.searchText:find(search,1,true)then self.filtered[#self.filtered+1]=row end
        end
    end
    local schema={{key='name',label=t('Name','Név'),kind='text'},{key='kind',label=t('Type','Típus'),kind='enum'},{key='zone',label=t('Zone','Zóna'),kind='enum'}}
    local rows,state=Q:Run(self.query,self.filtered,self:QueryKey(),schema,function(row,field)return field.key=='kind'and W:Kind(row)or row[field.key]end,function()W.pager.page=1;W.offset=0;W:RenderItems()end,F.revision)
    local first,last=P:Range(self.pager,#rows,state.key)
    local length=math.max(0,last-first+1);self.offset=math.max(0,math.min(self.offset,length-self.visible))
    FauxScrollFrame_Update(self.itemScroll,length,self.visible,self.rowHeight)
    for i,button in ipairs(self.rows)do
        local row=i<=self.visible and rows[first+self.offset+i-1]
        if first+self.offset+i-1>last then row=nil end;button.row=row
        if row then
            button.cols[1]:SetText(row.name);button.cols[2]:SetText(self:Kind(row))
            U:Font(button.cols[1],11,self.selected==row and 'blue'or 'body')
            local p=row.point;button.cols[3]:SetText(p and string.format(__m('%s %.1f, %.1f%s'),row.zone,p.x,p.y%100,p.floor>0 and ' / '..p.floor or '')or '')
            U:Row(button,i,self.selected==row);button:Show()
        else button:Hide()end
    end
    self.count:SetText(string.format(__m('%d / %d %s'),#rows,#all,t('entries','elem')))
    self.empty:SetText(#all==0 and t('Save your first place, route or comment.','Mentsd el az első helyedet, útvonaladat vagy megjegyzésedet.')or t('No matching entries. Clear search and filters.','Nincs találat. Töröld a keresést és a szűrést.'))
    show(self.empty,#rows==0);show(self.firstAdd,#all==0);P:RefreshControls(self.pager)
    for i,key in ipairs({'name','kind','zone'})do self.headers[i]:SetText(schema[i].label..(state.sort and state.sort.key==key and(state.sort.descending and __m(' v')or ' ^')or ''))end
    self.drawingItems=nil
end
function W:Render()
    if self.rendering or not self.root then return end;self.rendering=true
    if self.hadActive~=(F.active~=nil)then self.hadActive=F.active~=nil;self:Layout()end
    self.heading:SetText(F.collection and F.collection.Name or t('Create a collection to begin','Először hozz létre egy gyűjteményt'))
    self:RenderLibrary();self:RenderItems();enable(self.add,F.collection~=nil);show(self.undo,F.undo~=nil)
    local active=F.active
    for _,frame in ipairs({self.navLabel,self.navPrevious,self.navNext,self.navStop})do show(frame,active~=nil)end
    if active then
        self.navLabel:SetText(string.format(__m('%s: %s · %d/%d · %s'),t('Navigation','Navigáció'),active.name,active.index,#active.stops,active.stops[active.index].name))
        enable(self.navPrevious,active.index>1);enable(self.navNext,active.index<#active.stops)
    end
    if self.panel then self:Side()end
    self.rendering=nil
end
function W:Result(ok,message)
    self:Layout();self:Refresh();self:Message(message or(ok and t('Done.','Kész.')or t('Choose a destination.','Válassz úticélt.')));return ok
end
function W:Navigate()
    local ok,err=F:Navigate(self.selected);self:Result(ok,err or t('Navigation started.','Navigáció elindítva.'))
end
function W:MapPoint(point)
    local map=Nx.Map:GeM(1);if not map or not point then return end
    local x,y=map:GWP(point.mapID,point.x,point.y)
    if map.Frm then map.Frm:Show()end
    if map.Mov then map:Mov(x,y,map.Sca,30)end
    self:Message(t('Location shown on the map.','A hely megjelölve a térképen.'))
end
function W:CreateCollection(folder)
    self:Open();self.panel='create';self.newFolder=folder;self.destination=self.librarySelection and self.librarySelection.T=='F'and self.librarySelection or F:Root();self:Side()
end
function W:Manage()
    self.panel='manage';self.managed=self.librarySelection or F.collection;self.destination=F:Root();self.confirmDelete=nil;self:Side()
end
function W:BeginAdd(point)
    self:Open();self:EnsureCollection()
    if not F.collection then self:CreateCollection(false);self:Message(t('Create a collection, then add a place.','Hozz létre gyűjteményt, majd adj hozzá helyet.'));return end
    local key=F.collection;self.draft=self.drafts[key]or {collection=key,kind='place',name='',description='',stops={}}
    self.drafts[key]=self.draft;self.panel='edit';self.stopIndex=nil
    if point then self.draft.point=point;if self.draft.name==''then self.draft.name=point.name end end
    self:Side()
end
function W:Edit(row)
    row=row or self.selected;if not F:Valid(row)or row.kind=='legacy'then return end
    self.draft=self.drafts[row]or {collection=row.collection,row=row,kind=row.kind,name=row.name,description=row.description or '',point=F.Copy(row.point),stops=F.Copy(row.stops or {})}
    self.drafts[row]=self.draft;self.panel='edit';self.stopIndex=nil;self:Side()
end
function W:SetPoint(point)
    if not point then return end;self.pick=nil;self.draft.point=point
    if self.draft.kind=='route'then self.pointName:SetText(point.name or '')elseif self.draft.name==''then self.draft.name=point.name or '';self.name:SetText(self.draft.name)end
    self.zone:SetText(tostring(point.mapID));self.floor:SetText(tostring(point.floor));self.x:SetText(string.format(__m('%.2f'),point.x));self.y:SetText(string.format(__m('%.2f'),point.y%100))
    self.pointHint:SetText(point.zone..' (#'..point.mapID..')')
    self.draft.coordinates={zone=self.zone:GetText(),floor=self.floor:GetText(),x=self.x:GetText(),y=self.y:GetText()}
    self.draft.pointName=self.pointName:GetText()
end
function W:ImportPoint(point)
    local picking=self.pick;self.pick=nil
    self:Open()
    if picking and self.draft==picking and F:Collection(picking.collection)then self.panel='edit';self:Side();self:SetPoint(point)
    else self:BeginAdd(point)end
end
function W:PickMap()
    self.pick=self.draft;local map=Nx.Map:GeM(1);if map and map.Frm then map.Frm:Show()end
    self:Message(t('On the map: right click -> Save to Favourites. Cancel closes this pick mode.','A térképen: jobb kattintás -> Mentés a kedvencekhez. A Mégse megszakítja a kiválasztást.'))
end
function W:ReadPoint()
    return F:Resolve(self.zone:GetText(),self.floor:GetText(),self.x:GetText(),self.y:GetText(),self.draft.kind=='route'and self.pointName:GetText()or self.name:GetText())
end
function W:SaveDraft()
    local d=self.draft;if not d then return end
    local ok,err
    if d.kind=='route'then ok,err=F:SaveRoute(d.collection,d.row,d.name,d.stops,d.description)
    else
        local point;if d.kind=='place'then point,err=self:ReadPoint();if not point then self:Message(err);return end end
        ok,err=F:Save(d.collection,d.row,d.kind,d.name,point,d.description)
    end
    if ok then self.drafts[d.row or d.collection]=nil;self.draft=nil;self.pick=nil;self.panel='detail';self:Refresh();self:Message(t('Saved. Navigation unchanged.','Elmentve. A navigáció változatlan.'))else self:Message(err)end
end
function W:CancelDraft()
    if self.draft then self.drafts[self.draft.row or self.draft.collection]=nil end
    self.draft=nil;self.pick=nil;self.panel=self.selected and 'detail'or nil;if self.side then self.side:Hide()end
    self:Refresh()
end
function W:AddStop()
    local point,err=self:ReadPoint();local name=F:Name(self.pointName:GetText())
    if not point or not name then self:Message(err or t('Name the stop.','Nevezd el a megállót.'));return end
    point.name=name;local index=self.stopIndex or #self.draft.stops+1
    self.draft.stops[index]=point;self.stopIndex=nil;self:RouteRows()
end
function W:MoveStop(delta)
    local index=self.stopIndex;local stops=self.draft and self.draft.stops
    if not index or not stops[index+delta]then return end
    stops[index],stops[index+delta]=stops[index+delta],stops[index];self.stopIndex=index+delta;self:RouteRows()
end
function W:Folders()
    local result={{value=F:Root(),name=t('Root','Gyökér')}}
    for _,row in ipairs(F:Library())do if row.folder then result[#result+1]={value=row.value,name=string.rep('  ',row.depth)..row.name}end end;return result
end
function W:CreateSide()
    if self.side then return end
    local side=CreateFrame('Frame',nil,Nx.Fav.Win1.Frm);self.side=side;U:Frame(side);side:EnableMouse(true)
    self.sideTitle=U:Label(side,'',12,'gold');self.sideHint=U:Label(side,'',11,'blue')
    self.sideClose=U:NewButton(side,'X',function()W.pick=nil;W.panel=nil;side:Hide()end);U:Close(self.sideClose)
    self.detailScroll=CreateFrame('ScrollFrame','MCRFavoritesDetailScroll',side,'UIPanelScrollFrameTemplate')
    self.detailContent=CreateFrame('Frame',nil,self.detailScroll);self.detailScroll:SetScrollChild(self.detailContent)
    self.detailText=U:Label(self.detailContent,'',11)
    local detailBar=_G.MCRFavoritesDetailScrollScrollBar;local detailSkin=M.E:GetModule('Skins',true)
    if detailBar and detailSkin and detailSkin.HandleScrollBar then detailSkin:HandleScrollBar(detailBar)end
    self.navigate=button(side,'Navigate','Navigáció ide',function()W:Navigate()end)
    self.showMap=button(side,'Show on map','Térképen mutat',function()if W.selected then W:MapPoint(W.selected.point)end end)
    self.editButton=button(side,'Edit','Szerkesztés',function()W:Edit()end)
    self.delete=button(side,'Delete','Törlés',function()
        local ok,err=F:Delete(W.selected);if ok then W.selected=nil;W.panel=nil;side:Hide()end;W:Result(ok,err)
    end)
    self.nameLabel=label(side,'Name','Név',11,'gold');self.name=edit(side,100)
    self.name:SetScript('OnTextChanged',function(_,user)if user and W.draft and W.panel=='edit'then W.draft.name=W.name:GetText()end end)
    self.descriptionLabel=label(side,'Comment','Megjegyzés',11,'gold')
    self.descriptionScroll=CreateFrame('ScrollFrame','MCRFavoritesDescriptionScroll',side,'UIPanelScrollFrameTemplate')
    self.description=edit(self.descriptionScroll,500);self.description:SetMultiLine(true);self.description:SetJustifyH('LEFT');self.description:SetJustifyV('TOP');self.descriptionScroll:SetScrollChild(self.description)
    self.descriptionMeasure=U:Label(side,'',11);self.descriptionMeasure:Hide()
    self.description:SetScript('OnCursorChanged',ScrollingEdit_OnCursorChanged)
    self.description:SetScript('OnUpdate',function(box,elapsed)if box.handleCursorChange and box.cursorOffset and box.cursorHeight then ScrollingEdit_OnUpdate(box,elapsed,W.descriptionScroll)end end)
    self.description:SetScript('OnTextChanged',function(_,user)
        if user and W.draft then W.draft.description=W.description:GetText()end
        if W.descriptionScroll:GetWidth()>0 then U:ScrollEdit(W.description,W.descriptionScroll,W.descriptionMeasure)end
    end)
    local bar=_G.MCRFavoritesDescriptionScrollScrollBar;local skin=M.E:GetModule('Skins',true);if bar and skin and skin.HandleScrollBar then skin:HandleScrollBar(bar)end
    self.typeLabel=label(side,'Type','Típus',11,'gold')
    self.collectionPicker=self:Dropdown(side,'MCRFavoritesCollection',function()
        local choices={};for _,row in ipairs(F:Library())do if not row.folder then choices[#choices+1]={name=row.name,value=row.value}end end;return choices
    end,function(value)
        local d=W.draft;if not d or d.row then return end
        if W.drafts[value]and W.drafts[value]~=d then W:Message(t('This collection already has an unfinished draft.','Ehhez a gyűjteményhez már van mentetlen piszkozat.'));return end
        W.drafts[d.collection]=nil;d.collection=value;W.drafts[value]=d;W:Side()
    end)
    self.typePicker=self:Dropdown(side,'MCRFavoritesType',function()return {{name=t('Place','Hely'),value='place'},{name=t('Route','Útvonal'),value='route'},{name=t('Comment','Megjegyzés'),value='comment'}}end,function(kind)if W.draft and not W.draft.row then W.draft.kind=kind;W:Side()end end)
    self.sourceCurrent=button(side,'My position','Saját helyem',function()local p,e=F:Current();if p then W:SetPoint(p)else W:Message(e)end end)
    self.sourceTarget=button(side,'Current target','Aktuális cél',function()local p,e=F:Target();if p then W:SetPoint(p)else W:Message(e)end end)
    self.sourceMap=button(side,'Pick on map','Térképről',function()W:PickMap()end)
    self.sourceSaved=button(side,'Selected place','Kijelölt hely',function()if W.selected and W.selected.point then W:SetPoint(F.Copy(W.selected.point))end end)
    self.zoneLabel=label(side,'Zone or Carbonite map ID','Zóna vagy Carbonite térképazonosító',11,'gold');self.zone=edit(side,100)
    self.floorLabel=label(side,'Floor','Emelet',11,'gold');self.floor=edit(side,2)
    self.xLabel=U:Label(side,'X (%)',11,'gold');self.x=edit(side,8);self.yLabel=U:Label(side,'Y (%)',11,'gold');self.y=edit(side,8)
    self.pointHint=U:Label(side,'',11,'blue');self.pointNameLabel=label(side,'Stop name','Megálló neve',11,'gold');self.pointName=edit(side,100)
    for _,box in ipairs({self.zone,self.floor,self.x,self.y,self.pointName})do box:SetScript('OnTextChanged',function(_,user)
        if user and W.draft then
            W.draft.coordinates={zone=W.zone:GetText(),floor=W.floor:GetText(),x=W.x:GetText(),y=W.y:GetText()};W.draft.pointName=W.pointName:GetText()
            W.pointHint:SetText(t('Coordinates are checked on Save.','A koordináták mentéskor ellenőrizve.'))
        end
    end)end
    self.stopScroll=scroll(side,'MCRFavoritesStopsScroll',function()W:RouteRows()end)
    for i=1,6 do
        local button=U:NewButton(side,'',function(b)W.stopIndex=b.index;W:SetPoint(F.Copy(W.draft.stops[b.index]));W:RouteRows()end)
        self.stopButtons[i]=button;U:Row(button,i,false)
    end
    self.stopNew=button(side,'New stop','Új megálló',function()W.stopIndex=nil;W:RouteRows()end)
    self.stopUp=button(side,'Up','Fel',function()W:MoveStop(-1)end);self.stopDown=button(side,'Down','Le',function()W:MoveStop(1)end)
    self.stopRemove=button(side,'Remove','Eltávolítás',function()if W.stopIndex then table.remove(W.draft.stops,W.stopIndex);W.stopIndex=nil;W:RouteRows()end end)
    self.stopAdd=button(side,'Add stop','Megálló hozzáadása',function()W:AddStop()end)
    self.save=button(side,'Save','Mentés',function()W:SaveDraft()end);self.cancel=button(side,'Cancel','Mégse',function()W:CancelDraft()end)
    self.destinationLabel=label(side,'Destination folder','Célmappa',11,'gold')
    self.destinationPicker=self:Dropdown(side,'MCRFavoritesDestination',function()return W:Folders()end,function(value)W.destination=value;UIDropDownMenu_SetText(W.destinationPicker,value.Name or t('Root','Gyökér'))end)
    self.createButton=button(side,'Create','Létrehozás',function()local v,e=F:Create(W.destination,W.name:GetText(),W.newFolder);if v then W.librarySelection=v;W.panel=nil;side:Hide();W:Refresh()else W:Message(e)end end)
    self.newFolderButton=button(side,'New folder','Új mappa',function()W:CreateCollection(true)end)
    self.renameButton=button(side,'Rename','Átnevezés',function()W:Result(F:Manage(W.managed,'rename',nil,W.name:GetText()))end)
    self.copyButton=button(side,'Copy','Másolás',function()W:Result(F:Manage(W.managed,'copy',W.destination))end)
    self.moveButton=button(side,'Move','Áthelyezés',function()W:Result(F:Manage(W.managed,'move',W.destination))end)
    self.removeCollection=button(side,'Delete collection / folder','Gyűjtemény / mappa törlése',function()
        if W.confirmDelete~=W.managed then W.confirmDelete=W.managed;W.removeCollection:SetText(t('Confirm deletion','Törlés megerősítése'));W:Message(t('Deletes the selected folder/collection and its contents. Undo is available.','A kijelölt mappa/gyűjtemény tartalma is törlődik. Visszavonható.'));return end
        local ok,e=F:Manage(W.managed,'delete');if ok then W.librarySelection=nil;W.panel=nil;side:Hide()end;W:Result(ok,e)
    end)
    self.sideControls={self.collectionPicker,self.detailScroll,self.navigate,self.showMap,self.editButton,self.delete,self.nameLabel,self.name,self.descriptionLabel,self.descriptionScroll,self.typeLabel,self.typePicker,self.sourceCurrent,self.sourceTarget,self.sourceMap,self.sourceSaved,self.zoneLabel,self.zone,self.floorLabel,self.floor,self.xLabel,self.x,self.yLabel,self.y,self.pointHint,self.pointNameLabel,self.pointName,self.stopScroll,self.stopNew,self.stopUp,self.stopDown,self.stopRemove,self.stopAdd,self.save,self.cancel,self.destinationLabel,self.destinationPicker,self.createButton,self.newFolderButton,self.renameButton,self.copyButton,self.moveButton,self.removeCollection}
end
function W:SideLayout()
    if not self.side then return end
    local w,h=U:PlaceSidekick(self.side,Nx.Fav.Win1.Frm,390,self.panel=='edit'and self.draft and self.draft.kind=='route'and 710 or 560)
    above(self.side,Nx.Fav.Win1.Frm,50);self.sideWidth,self.sideHeight=w,h
    rect(self.sideTitle,self.side,10,8,w-52,23);rect(self.sideClose,self.side,w-34,5,28,26);rect(self.sideHint,self.side,10,35,w-20,35)
    rect(self.collectionPicker,self.side,-6,35,w-8,32)
    local width=w-20;rect(self.nameLabel,self.side,10,76,width,18);rect(self.name,self.side,10,96,width,25)
    rect(self.typeLabel,self.side,10,125,65,20);rect(self.typePicker,self.side,65,120,w-80,30)
    rect(self.descriptionLabel,self.side,10,155,width,18);rect(self.descriptionScroll,self.side,10,176,width-24,58)
    local route=self.panel=='edit'and self.draft and self.draft.kind=='route'
    local pointY=route and 410 or 242
    if route then
        local available=math.max(70,h-526);self.stopVisible=math.max(1,math.min(6,math.floor(available/self.rowHeight)))
        rect(self.stopScroll,self.side,10,241,width-22,self.stopVisible*self.rowHeight)
        for i,button in ipairs(self.stopButtons)do rect(button,self.side,10,241+(i-1)*self.rowHeight,width-22,self.rowHeight-1)end
        local y=245+self.stopVisible*self.rowHeight;pointY=y+64
        rect(self.stopNew,self.side,10,y,100,24);rect(self.stopUp,self.side,114,y,48,24);rect(self.stopDown,self.side,166,y,48,24);rect(self.stopRemove,self.side,218,y,width-208,24)
        rect(self.pointNameLabel,self.side,10,y+30,105,20);rect(self.pointName,self.side,115,y+28,width-105,24)
    end
    local bw=(width-6)/2
    rect(self.sourceCurrent,self.side,10,pointY,bw,24);rect(self.sourceTarget,self.side,16+bw,pointY,bw,24)
    rect(self.sourceMap,self.side,10,pointY+28,bw,24);rect(self.sourceSaved,self.side,16+bw,pointY+28,bw,24)
    rect(self.zoneLabel,self.side,10,pointY+59,width,18);rect(self.zone,self.side,10,pointY+79,width,24)
    local part=(width-12)/3
    for i,pair in ipairs({{self.floorLabel,self.floor},{self.xLabel,self.x},{self.yLabel,self.y}})do rect(pair[1],self.side,10+(i-1)*(part+6),pointY+107,part,18);rect(pair[2],self.side,10+(i-1)*(part+6),pointY+127,part,24)end
    rect(self.pointHint,self.side,10,pointY+154,width,20)
    rect(self.save,self.side,w-116,h-35,106,25);rect(self.cancel,self.side,10,h-35,90,25)
    if route then
        local actionWidth=(width-12)/3
        rect(self.stopAdd,self.side,10,h-35,actionWidth,25);rect(self.cancel,self.side,16+actionWidth,h-35,actionWidth,25);rect(self.save,self.side,22+actionWidth*2,h-35,actionWidth,25)
    end
    rect(self.detailScroll,self.side,10,78,width-24,h-202);self.detailContent:SetWidth(width-28)
    above(self.detailContent,self.detailScroll)
    self.detailText:ClearAllPoints();self.detailText:SetPoint('TOPLEFT',self.detailContent,'TOPLEFT',0,0)
    self.detailContent:SetHeight(U:TextHeight(self.detailText,self.detailText:GetText(),width-28));self.detailScroll:UpdateScrollChildRect()
    rect(self.navigate,self.side,10,h-108,bw,26);rect(self.showMap,self.side,16+bw,h-108,bw,26)
    rect(self.editButton,self.side,10,h-71,bw,26);rect(self.delete,self.side,16+bw,h-71,bw,26)
    rect(self.destinationLabel,self.side,10,139,width,20);rect(self.destinationPicker,self.side,-6,160,width,32)
    rect(self.createButton,self.side,10,207,width,26);rect(self.newFolderButton,self.side,10,322,width,26)
    rect(self.renameButton,self.side,10,207,width,26);rect(self.copyButton,self.side,10,246,bw,26);rect(self.moveButton,self.side,16+bw,246,bw,26);rect(self.removeCollection,self.side,10,283,width,26)
    U:ScrollEdit(self.description,self.descriptionScroll,self.descriptionMeasure)
end
function W:RouteRows()
    if not self.draft or self.draft.kind~='route'then for _,b in ipairs(self.stopButtons)do b:Hide()end;return end
    local stops=self.draft.stops;local offset=FauxScrollFrame_GetOffset(self.stopScroll)
    offset=math.max(0,math.min(offset,#stops-(self.stopVisible or 1)));FauxScrollFrame_Update(self.stopScroll,#stops,self.stopVisible or 1,self.rowHeight)
    for i,button in ipairs(self.stopButtons)do
        local index=offset+i;local p=i<=(self.stopVisible or 1)and stops[index];button.index=index
        if p then button:SetText(index..'. '..p.name..' - '..p.zone);U:Row(button,i,index==self.stopIndex);button:Show()else button:Hide()end
    end
    enable(self.stopUp,self.stopIndex and self.stopIndex>1);enable(self.stopDown,self.stopIndex and self.stopIndex<#stops);enable(self.stopRemove,self.stopIndex~=nil)
    self.stopAdd:SetText(self.stopIndex and t('Update stop','Megálló módosítása')or t('Add stop','Megálló hozzáadása'));enable(self.save,#stops>0)
end
function W:Side()
    if not self.panel then return end
    if self.panel~='edit'then self.pick=nil end
    if Q.editor and Q.editor.owner==self.query then Q.editor.frame:Hide()end
    self:CreateSide();for _,frame in ipairs(self.sideControls)do frame:Hide()end;for _,button in ipairs(self.stopButtons)do button:Hide()end
    self:SideLayout();self.side:Show()
    self.sideHint:Show()
    if self.panel=='detail'then
        local row=self.selected;if not F:Valid(row)then self.side:Hide();return end
        self.sideTitle:SetText(row.name);self.sideHint:SetText(self:Kind(row));self.detailScroll:Show()
        local lines={row.description or ''}
        if row.stops then for i,p in ipairs(row.stops)do lines[#lines+1]=string.format('%d. %s - %s (%.1f, %.1f / %d)',i,p.name,p.zone,p.x,p.y%100,p.floor)end
        elseif row.point then local p=row.point;lines[#lines+1]=string.format('%s (%.1f, %.1f / %d)',p.zone,p.x,p.y%100,p.floor)end
        self.detailContent:SetHeight(U:TextHeight(self.detailText,table.concat(lines,'\n'),self.detailContent:GetWidth()));self.detailScroll:UpdateScrollChildRect()
        show(self.navigate,row.point~=nil);show(self.showMap,row.point~=nil);show(self.editButton,row.kind~='legacy');self.delete:Show()
        self.navigate:SetText(row.kind=='route'and t('Start route','Útvonal indítása')or t('Navigate','Navigáció ide'))
    elseif self.panel=='edit'then
        local d=self.draft;if not d then self.side:Hide();return end
        self.sideTitle:SetText(d.row and t('Edit','Szerkesztés')or t('Add','Hozzáadás'));self.sideHint:SetText(t('Save into: ','Mentés ide: ')..(d.collection.Name or '?'))
        if not d.row then self.collectionPicker:Show();self.sideHint:Hide();UIDropDownMenu_SetText(self.collectionPicker,t('Save into: ','Mentés ide: ')..(d.collection.Name or '?'))end
        for _,frame in ipairs({self.nameLabel,self.name,self.descriptionLabel,self.descriptionScroll,self.save,self.cancel})do frame:Show()end
        self.name:SetText(d.name);self.description:SetText(d.description);self.description:SetCursorPosition(0)
        show(self.typeLabel,not d.row);show(self.typePicker,not d.row);UIDropDownMenu_SetText(self.typePicker,self:Kind(d))
        local point=d.kind~='comment'
        for _,frame in ipairs({self.sourceCurrent,self.sourceTarget,self.sourceMap,self.sourceSaved,self.zoneLabel,self.zone,self.floorLabel,self.floor,self.xLabel,self.x,self.yLabel,self.y,self.pointHint})do show(frame,point)end
        enable(self.sourceTarget,F:Target()~=nil);enable(self.sourceSaved,self.selected and self.selected.point~=nil)
        if d.coordinates then
            for _,key in ipairs({'zone','floor','x','y'})do self[key]:SetText(d.coordinates[key]or '')end;self.pointName:SetText(d.pointName or '')
            self.pointHint:SetText(t('Coordinates are checked on Save.','A koordináták mentéskor ellenőrizve.'))
        elseif d.point then self:SetPoint(d.point)else self.zone:SetText('');self.floor:SetText('0');self.x:SetText('');self.y:SetText('');self.pointHint:SetText(t('Choose a source or enter coordinates.','Válassz forrást, vagy adj meg koordinátákat.'))end
        for _,frame in ipairs({self.stopScroll,self.stopNew,self.stopUp,self.stopDown,self.stopRemove,self.stopAdd,self.pointNameLabel,self.pointName})do show(frame,d.kind=='route')end
        enable(self.save,d.kind~='route'or #d.stops>0);self:RouteRows()
    else
        local create=self.panel=='create';self.sideTitle:SetText(create and(self.newFolder and t('New folder','Új mappa')or t('New collection','Új gyűjtemény'))or t('Organize','Rendezés'))
        self.sideHint:SetText(create and ''or self.managed and self.managed.Name or t('Select a collection or folder.','Válassz gyűjteményt vagy mappát.'))
        for _,frame in ipairs({self.nameLabel,self.name,self.destinationLabel,self.destinationPicker})do frame:Show()end
        self.name:SetText(not create and self.managed and self.managed.Name or '');UIDropDownMenu_SetText(self.destinationPicker,self.destination and self.destination.Name or t('Root','Gyökér'))
        if create then self.createButton:Show()else
            for _,frame in ipairs({self.newFolderButton,self.renameButton,self.copyButton,self.moveButton,self.removeCollection})do frame:Show()end
            self.removeCollection:SetText(t('Delete collection / folder','Gyűjtemény / mappa törlése'))
        end
    end
end
Nx.Fav.Cre=function()W:Create()end
Nx.Fav.TS_=function()W:Open(true)end
Nx.Fav.ToS=function()W:Open(true)end
local events=CreateFrame('Frame')
events:RegisterEvent('PLAYER_REGEN_ENABLED');events:RegisterEvent('DISPLAY_SIZE_CHANGED');events:RegisterEvent('UI_SCALE_CHANGED')
events:SetScript('OnEvent',function()
    if combat()then return end
    if W.pendingOpen then W.pendingOpen=nil;W:Open()end
    W:ProfileChanged()
end)
