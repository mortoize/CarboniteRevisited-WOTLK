local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local U,E=MCR.UI,MCR.E
local L={windows=setmetatable({},{__mode='k'}),busy=false}
MCR.LegacyUI=L
local function combat() return InCombatLockdown and InCombatLockdown() end
local function hideTexture(frame) if frame and frame.tex then frame.tex:Hide() end end
local function rect(frame,parent,x,y,w,h)
    frame:ClearAllPoints();frame:SetPoint('TOPLEFT',parent,'TOPLEFT',x,-y)
    frame:SetWidth(math.max(1,w));frame:SetHeight(math.max(1,h))
end
function L:Owned(win)
    local name=win and win.Nam or ''
    return name=='NxFav' or name=='NxEventsList' or name=='NxCombat'
        or name:match('^NxGuide%d+$')
end
function L:ListAppearance(list)
    local frame=list.Frm;U:Frame(frame);hideTexture(frame)
    if list.HdF then U:Raised(list.HdF);hideTexture(list.HdF) end
    if list.SeF2 and list.SeF2.tex then
        U:Frame(list.SeF2)
        if list.SeF2.SetBackdropColor then list.SeF2:SetBackdropColor(0,0,0,0);list.SeF2:SetBackdropBorderColor(118/255,184/255,231/255,1) end
        list.SeF2.tex:SetTexture(E.media.blankTex);list.SeF2.tex:SetVertexColor(118/255,184/255,231/255,.16)
        list.SeF2.tex:SetBlendMode('BLEND')
    end
    if list.Sli then
        local track,thumb=list.Sli.Frm,list.Sli.ThF
        U:Frame(track);hideTexture(track);U:Frame(thumb);hideTexture(thumb)
        if thumb.SetBackdropColor then thumb:SetBackdropColor(.6,.6,.6,1) end
        list.Sli:STLO(list.HdH)
    end
    for _,col in ipairs(list.Col) do if col.FSt then U:Font(col.FSt,11,'gold') end end
    for _,font in ipairs(list.Str) do U:Font(font,11) end
end
function L:List(list,width,height,weights)
    if not list then return end
    self:ListAppearance(list)
    local frame=list.Frm;local fontSize=E.db.general.fontSize or 11
    local oldHeader,oldPadding=list.HdH,list.LHP
    if list.HdH>0 then list.HdH=math.max(22,fontSize+9) end
    local changed
    list.LHP=math.max(0,math.max(22,fontSize+9)-Nx.Fon:GeH(list.Fon))
    if weights then
        local available=math.max(1,width-12);local used=0
        for i,col in ipairs(list.Col) do
            local spec=weights[i] or 1
            local proposed=spec<1 and math.floor(available*spec) or spec
            local value=i==#list.Col and math.max(1,available-used) or math.max(1,math.min(proposed,available-used-(#list.Col-i)))
            if col.Wid~=value then changed=true;col.Wid=value end
            used=used+col.Wid
        end
    end
    if list.Sli then list.Sli:STLO(list.HdH) end
    if changed or oldHeader~=list.HdH or oldPadding~=list.LHP then list.SSW=nil end
    list:SeS(width,height)
    for _,col in ipairs(list.Col) do if col.FSt then U:Font(col.FSt,11,'gold') end end
    for _,font in ipairs(list.Str) do U:Font(font,11) end
end
function L:Stable(win)
    local data=win.MCRLayout;local general=E.db.general or {};local owner=win.Frm.NxI
    return data and not win.MCRLayoutDirty and data.width==win.Frm:GetWidth() and data.height==win.Frm:GetHeight()
        and data.scale==win.Frm:GetScale() and data.revision==U.revision and data.font==general.font
        and data.fontSize==general.fontSize and data.fontStyle==general.fontStyle and data.children==#win.ChF
        and data.mode==(owner and owner.MCRGuideFilter) and data.owner==owner
end
function L:Remember(win)
    local general=E.db.general or {};local owner=win.Frm.NxI
    win.MCRLayout={width=win.Frm:GetWidth(),height=win.Frm:GetHeight(),scale=win.Frm:GetScale(),revision=U.revision,
        font=general.font,fontSize=general.fontSize,fontStyle=general.fontStyle,children=#win.ChF,mode=owner and owner.MCRGuideFilter,owner=owner}
    win.MCRLayoutDirty=nil
end
function L:Invalidate(win) if win then win.MCRLayoutDirty=true end end
function L:Style(win)
    if self.busy or combat() then return end
    if self:Owned(win) and self:Stable(win) then return end
    self.busy=true;self.windows[win]=true
    U:Window(win);win.Frm:SetClampedToScreen(true)
    if not self:Owned(win) then self.busy=false;return end
    do
        local small=win.Nam=='NxCombat' or win.Nam=='NxEventsList'
        local minW=math.min(small and 360 or 560,UIParent:GetWidth()-20)
        local minH=math.min(win.Nam=='NxCombat' and 230 or small and 160 or 320,UIParent:GetHeight()-20)
        if win.Frm.SetMinResize then win.Frm:SetMinResize(minW,minH) end
        if win.Frm:GetWidth()<minW then win.Frm:SetWidth(minW) end
        if win.Frm:GetHeight()<minH then win.Frm:SetHeight(minH) end
    end
    do
        win:STLH(math.max(22,(E.db.general.fontSize or 11)+10))
    end
    for _,font in ipairs(win.TFS or {}) do U:Font(font,12,'gold') end
    local width=math.max(1,win.Frm:GetWidth()-16)
    local top=(win.ToH or 20)+8;local height=math.max(1,win.Frm:GetHeight()-top-8)
    local owner=win.Frm.NxI
    if win.Nam=='NxFav' and MCR.FavoritesWindow then
        MCR.FavoritesWindow:Layout();self:Remember(win);self.busy=false;return
    end
    if owner and owner.Lis and (win.Nam=='NxFav' or win.Nam:match('^NxGuide')) then
        local guide=win.Nam:match('^NxGuide')
        local left=math.floor((width-8)*(guide and .30 or .32));local right=width-left-8
        rect(owner.Lis.Frm,win.Frm,8,top,left,height)
        self:List(owner.Lis,left,height,{guide and 30 or 22,1})
        local list=owner.ItL or owner.Li2;local search=owner.EdB
        local inset=search and 30 or 0
        if search then
            hideTexture(search.Frm);U:Edit(search.Frm);rect(search.Frm,win.Frm,left+16,top,right,24)
        end
        if list and (not guide or not (MCR.Guide and MCR.Guide.Layout)) then
            rect(list.Frm,win.Frm,left+16,top+inset,right,height-inset)
            self:List(list,right,height-inset,guide and {28,.42,.15,.15,1} or {22,65,.30,1})
        end
        if guide then
            win:STXO(80)
            for _,child in ipairs(win.ChF) do
                if child.ScW==100 and child.ScH==24 then
                    child.Frm:SetScale(1);rect(child.Frm,win.Frm,8,3,64,22)
                end
            end
            if MCR.Guide then MCR.Guide:Layout(owner,left,top,right,height) end
        end
    elseif win.Nam=='NxEventsList' and owner and owner.Lis then
        rect(owner.Lis.Frm,win.Frm,8,top,width,height)
        self:List(owner.Lis,width,height,{70,.45,32,1})
    elseif win.Nam=='NxCombat' and Nx.Com1.GrH then
        if MCR.CombatGraph then MCR.CombatGraph:Layout(win,top,width,height);self:Remember(win);self.busy=false;return end
        local graph=Nx.Com1.GrH
        rect(graph.MaF,win.Frm,8,top,width,math.max(30,height-24))
        U:Frame(graph.MaF);hideTexture(graph.MaF)
        local skin=E.GetModule and E:GetModule('Skins',true)
        if not graph.mcrSliderSkinned and skin and skin.HandleSliderFrame then skin:HandleSliderFrame(graph.SlF);graph.mcrSliderSkinned=true end
        graph.SlF:ClearAllPoints();graph.SlF:SetPoint('TOPLEFT',graph.MaF,'BOTTOMLEFT',0,-6);graph.SlF:SetWidth(width)
        if graph.MaF.NSS then graph.MaF:NSS(width,math.max(30,height-24)) end
    elseif owner and owner.Lis then
        self:List(owner.Lis,owner.Lis.Frm:GetWidth(),owner.Lis.Frm:GetHeight())
    end
    self:Remember(win);self.busy=false
end
local create=Nx.Win.Cre
function Nx.Win:Cre(...)
    local win=create(self,...)
    L.windows[win]=true
    win.Frm:HookScript('OnShow',function() L:Style(win) end)
    return win
end
function L:QuestDetails(owner)
    U:Frame(owner.DeF);hideTexture(owner.DeF)
    local skin=E.GetModule and E:GetModule('Skins',true)
    local bar=_G.NxQuestDScrollBar
    if bar and skin and skin.HandleScrollBar and not bar.mcrStyled then skin:HandleScrollBar(bar);bar.mcrStyled=true end
    for _,suffix in ipairs({'TitleHeader','DescriptionHeader','ObjectivesHeader','RewardsHeader','DescriptionText','ObjectivesText',
        'GroupSize','RewardText','ItemChooseText','ItemReceiveText','SpellLearnText','HonorFrameReceiveText','ArenaPointsFrameReceiveText',
        'TalentFrameReceiveText','XPFrameReceiveText'}) do
        U:Font(_G['QuestInfo'..suffix],suffix:find('Header',1,true) and 12 or 11,suffix:find('Header',1,true) and 'gold' or 'body')
    end
    for index=1,10 do U:Font(_G['QuestInfoObjective'..index],11,'body') end
end
function L:QuestList(owner)
    if owner.Win1 then U:Window(owner.Win1) end
    if owner.FiF2 then hideTexture(owner.FiF2);U:Edit(owner.FiF2) end
    if owner.DeF then self:QuestDetails(owner) end
end
local questOpen,questLayout=Nx.Que.Lis.Ope,Nx.Que.Lis.AtF
function Nx.Que.Lis:Ope(...)
    local result=questOpen(self,...)
    if not combat() then L:QuestList(self) end
    return result
end
function Nx.Que.Lis:AtF(...)
    local result=questLayout(self,...)
    if not combat() then L:QuestList(self) end
    return result
end
local questDetails=Nx.Que.UQDT
function Nx.Que:UQDT(...)
    local result=questDetails(self,...)
    if self.Lis and self.Lis.DeF and not combat() then L:QuestDetails(self.Lis) end
    return result
end
local adjust=Nx.Win.Adj
function Nx.Win:Adj(...)
    if L:Owned(self) and L:Stable(self) then return end
    adjust(self,...);L:Style(self)
end
local rows=Nx.Lis.CrS
function Nx.Lis:CrS(...)
    rows(self,...)
    if not combat() then L:ListAppearance(self) end
end
local addColumn=Nx.Lis.CoA
function Nx.Lis:CoA(...)
    addColumn(self,...)
    local parent=self.Frm and self.Frm:GetParent();if parent then L:Invalidate(parent.NxW) end
    if not combat() then L:ListAppearance(self) end
end
local createEdit=Nx.EdB.Cre
function Nx.EdB:Cre(...)
    local box=createEdit(self,...)
    if not combat() then hideTexture(box.Frm);U:Edit(box.Frm) end
    return box
end
-- Texture rows sit behind the native font/icon pools and do not alter IDs,
-- sorted payloads, hit targets or paging. One stripe per visible pooled row.
local listUpdate=Nx.Lis.Upd
function Nx.Lis:Upd(...)
    local result=listUpdate(self,...)
    if combat() then return result end
    self.MCRStripes=self.MCRStripes or {}
    local count=math.min(self.Vis or 0,math.max(0,(self.Num or 0)-(self.Top or 1)+1))
    local h=self:GLH();local color=E.media and E.media.backdropcolor or {.1,.1,.1}
    local r,g,b=color[1],color[2],color[3]
    for i=1,count do
        local stripe=self.MCRStripes[i]
        if not stripe then stripe=self.Frm:CreateTexture(nil,'BACKGROUND');self.MCRStripes[i]=stripe end
        stripe:ClearAllPoints();stripe:SetPoint('TOPLEFT',self.Frm,'TOPLEFT',0,-(self.HdH or 0)-(i-1)*h)
        stripe:SetWidth(math.max(1,self.Frm:GetWidth()-12));stripe:SetHeight(h)
        local raised=((self.Top or 1)+i-1)%2==0
        stripe:SetTexture(r*1.22,g*1.22,b*1.22,raised and 1 or 0);stripe:Show()
    end
    for i=count+1,#self.MCRStripes do self.MCRStripes[i]:Hide() end
    return result
end
local selectTab=Nx.TaB.Sel1
function Nx.TaB:Sel1(index,...)
    local result=selectTab(self,index,...)
    for i,tab in pairs(self.Tab1 or {}) do
        local button=tab.But2
        if button and button.Frm then
            button:SetText(tab.Nam,0,0)
            U:Select(button.Frm,i==index,false)
            if button.FSt then U:Font(button.FSt,11,i==index and 'blue' or 'body') end
        end
    end
    return result
end
local refresh=U.Refresh
function U:Refresh(...)
    refresh(self,...);for win in pairs(L.windows) do L:Style(win) end
end
local updateFonts=Nx.Fon.Upd
function Nx.Fon:Upd(...)
    updateFonts(self,...);U:Refresh()
end
function Nx.Hel:Ope() MCR:OpenHelp() end

function L:EnhanceMenu()
    local menu=Nx.NXMiniMapBut.Men
    if not menu or menu.mcrLauncher then return end
    menu.mcrLauncher=true
    for _,item in ipairs(menu.Ite1) do
        if item.Tex=='Help' then item.Fun=function() MCR:OpenHelp('legacyTools') end end
    end
    local guide=menu:AdI1(0,'Show Guide',function() MCR:OpenGuide(true) end)
    table.remove(menu.Ite1,#menu.Ite1)
    local index=4
    for i,item in ipairs(menu.Ite1) do if item.Tex=='Show Map' then index=i+1;break end end
    table.insert(menu.Ite1,index,guide)
    menu:AdI1(0,'Minimap buttons',function() MCR:OpenOptions('Buttons') end)
    menu:AdI1(0,'Move buttons',function() MCR.MinimapDock:MoveButtons() end)
end
-- Keep historical commands available while the minimap itself has direct actions.
local minimapClick=Nx.NXMiniMapBut.NXOnClick
function Nx.NXMiniMapBut:NXOnClick(button,...)
    if button=="RightButton" then return MCR:OpenOptions() end
    return minimapClick(self,button,...)
end
function Nx.NXMiniMapBut:NXOnEnter()
    local tip=GameTooltip;tip:SetOwner(this or MCR_NXMiniMapBut,"ANCHOR_LEFT")
    tip:SetText("|cff76b8e7Mortoize's|r |cffd7b56dCarbonite Revisited|r")
    tip:AddLine(MCR:Text("Left click: map","Bal kattintás: térkép"),1,1,1)
    tip:AddLine(MCR:Text("Middle click: Guide","Középső kattintás: Guide"),1,1,1)
    tip:AddLine(MCR:Text("Right click: settings","Jobb kattintás: beállítások"),1,1,1)
    if MCR.MinimapDock and MCR.MinimapDock.enabled then
        tip:AddLine(MCR:Text("Shift-left: button dock | Alt-left: Quest tracker","Shift-bal: addongombok | Alt-bal: Quest tracker"),1,1,1)
    else
        tip:AddLine(MCR:Text("Shift-left: minimize | Alt-left: Quest tracker","Shift-bal: összecsukás | Alt-bal: Quest tracker"),1,1,1)
    end
    tip:Show()
end
local initialize=Nx.NXMiniMapBut.Ini
function Nx.NXMiniMapBut:Ini(...) initialize(self,...);L:EnhanceMenu() end
L:EnhanceMenu()
-- Preserve the existing tools and callbacks as ordinary EC controls. The
-- minimap right click goes straight to settings, never to this legacy menu.
function MCR:LauncherToolsOptions()
    local args = {}
    local menu = Nx.NXMiniMapBut.Men
    for index, item in ipairs(menu and menu.Ite1 or {}) do
        if item.Fun and not item.Spa and not item.Sli and not item.SuM then
            local entry = item
            local function unavailable()
                return combat() or entry.ShS and entry.ShS < 0
                    or entry.Tex=='Move buttons' and not (Nx:GGO().MapMMButOwn and E.CreateMover)
            end
            local function run(value)
                if unavailable() then return end
                if entry.Che1 then
                    local checked=value==true or value==1
                    if checked==(entry.Che==true or entry.Che==1) then return end
                    entry:SetChecked(checked);Nx.Men:ChU(entry)
                end
                if not entry.Che1 and (entry.Tex:match('^Show ') or entry.Tex=='Start Demo') and E.Config_CloseWindow then E:Config_CloseWindow() end
                return entry.Fun(entry.Use, entry, entry.Use)
            end
            args['tool'..index] = {
                type=entry.Che1 and 'toggle' or 'execute', order=index,
                name=function() return __m(entry.Tex) end, disabled=unavailable,
            }
            if entry.Che1 then
                args['tool'..index].get=function() return entry.Che==true or entry.Che==1 end
                args['tool'..index].set=function(_, value) run(value) end
            else args['tool'..index].func=run end
        end
    end
    return {type='group',inline=true,order=2.5,name=self:Text('Tools and shortcuts','Eszközök és gyorsműveletek'),args=args}
end
local menuUpdate=Nx.Men.Upd
function Nx.Men:Upd(...)
    local height=menuUpdate(self,...)
    U:Frame(self.MaF)
    local color=E.media and E.media.backdropcolor or {.1,.1,.1}
    self.MaF:SetBackdropColor(color[1],color[2],color[3],1)
    local y=8;local rowHeight=math.max(22,(E.db.general.fontSize or 11)+10)
    for _,item in ipairs(self.Ite1) do
        if item.ShS then
            if item.Spa then y=y+8
            elseif item.Frm then
                local itemHeight=rowHeight+(item.Sli and 14 or 0)
                rect(item.Frm,self.MaF,8,y,self.Wid-16,itemHeight)
                if item.TFS1 then U:Font(item.TFS1,11);rect(item.TFS1,item.Frm,20,3,self.Wid-42,rowHeight-4);item.TFS1:SetWordWrap(false) end
                item.mcrClipped=(item.mcrNaturalWidth or 0)>self.Wid-42
                if not item.mcrCaptionHook then
                    item.mcrCaptionHook=true
                    local entry=item
                    item.Frm:HookScript('OnEnter',function(frame)
                        if entry.mcrClipped then GameTooltip:SetOwner(frame,'ANCHOR_RIGHT');GameTooltip:SetText(entry.Tex,1,1,1,true);GameTooltip:Show() end
                    end)
                    item.Frm:HookScript('OnLeave',function(frame)
                        if GameTooltip:GetOwner()==frame then GameTooltip:Hide() end
                    end)
                end
                if item.ChF1 then item.ChF1:ClearAllPoints();item.ChF1:SetPoint('LEFT',item.Frm,'LEFT',1,0) end
                if item.SlF then item.SlF:ClearAllPoints();item.SlF:SetPoint('TOPLEFT',item.Frm,'TOPLEFT',12,-rowHeight) end
                y=y+itemHeight+2
            end
        end
    end
    return y-6
end
local openMenu=Nx.Men.Ope
function Nx.Men:Ope(...)
    if self==Nx.NXMiniMapBut.Men then
        L:EnhanceMenu()
        for _,item in ipairs(self.Ite1) do
            if item.Tex=='Move buttons' then
                item.ShS=not combat() and Nx:GGO().MapMMButOwn and E.CreateMover and 1 or -1
            end
        end
    end
    if not self.mcrMeasure then self.mcrMeasure=self.MaF:CreateFontString(nil,'OVERLAY');self.mcrMeasure:Hide() end
    U:Font(self.mcrMeasure,11,'semantic')
    local width=math.max(240,self.Wid)
    for _,item in ipairs(self.Ite1) do
        if item.ShS and item.Tex then
            self.mcrMeasure:SetText(item.Tex)
            item.mcrNaturalWidth=self.mcrMeasure:GetStringWidth()
            width=math.max(width,item.mcrNaturalWidth+64)
        end
    end
    self.Wid=math.min(width,UIParent:GetWidth()-24)
    local result=openMenu(self,...)
    self.MaF:SetFrameStrata('FULLSCREEN_DIALOG');self.MaF:SetFrameLevel(180);self.MaF:Raise()
    return result
end
local menuMouseDown=Nx.Men.I_OMD
function Nx.Men:I_OMD(button,...)
    local frame=self and self.NMI and self or this
    if frame and frame.NMI and frame.NMI.ShS and frame.NMI.ShS<0 then return end
    return menuMouseDown(self,button,...)
end
local menuHover=Nx.Men.I_OU
function Nx.Men:I_OU(...)
    menuHover(self,...)
    local frame=self and self.NMI and self or this
    if frame and frame.NMI and frame.tex then
        frame.tex:SetVertexColor(118/255,184/255,231/255,frame.NMI.Alp or 0)
    end
end
local events=CreateFrame('Frame')
events:RegisterEvent('PLAYER_REGEN_ENABLED')
events:SetScript('OnEvent',function() for win in pairs(L.windows) do L:Style(win) end end)

-- Original 3.3.5 passes chat payloads in OnEvent arguments, not global arg1.
local combatEvent=Nx.Com1.OnE
function Nx.Com1:OnE(event,...)
    local message=...
    if event=='CHAT_MSG_COMBAT_XP_GAIN' then
        if type(message)~='string' then return end
        local amount=message:match('gain (%d+) ex')
        if amount then Nx.Com1:SeL(-1,'20e020',message);Nx.UEv:AdI('+'..amount..' xp') end
    elseif event=='CHAT_MSG_COMBAT_HONOR_GAIN' then
        if type(message)~='string' then return end
        local amount=message:match('Points: (%d+)') or message:match('(%d+) %aonor')
        if amount then Nx.UEv:AdH1('+'..amount..' honor') end
    else return combatEvent(self,event,...) end
end
local graphLine=Nx.Com1.SeL
function Nx.Com1:SeL(value,color,text)
    if type(value)~='number' or value~=value or value==math.huge or value==-math.huge or not self.GrH then return end
    if value<0 then
        self:EnC();self.GrH:SeL(GetTime()-self.TiS+.001,value,color,text);return
    end
    self.HiB=self.HiB or 0
    return graphLine(self,value,color,text)
end

-- Preserve the native unit-price display while using the FontString API.
function Nx.AuA.AuctionFrameBrowse_Update()
    if not Nx.ASBOP then return end
    local total=GetNumAuctionItems('list');local offset=FauxScrollFrame_GetOffset(BrowseScrollFrame)
    local low,lowest,lowestName=math.huge
    for i=1,math.min(total,NUM_AUCTION_ITEMS_PER_PAGE) do
        local name,_,count,quality,_,_,minBid,minIncrement,buyout,bid=GetAuctionItemInfo('list',i)
        if name and type(count)=='number' and count>0 and type(buyout)=='number' then
            local nextBid=(bid or 0)==0 and (minBid or 0) or bid+(minIncrement or 0)
            if nextBid>=MAXIMUM_BID_PRICE then buyout=nextBid end
            if buyout>0 then
                local price=math.floor(buyout/count);local label
                if i>offset and i<=offset+NUM_BROWSE_TO_DISPLAY then label=_G['BrowseButton'..(i-offset)..'Name'] end
                if price<low then low=price;lowest=label;lowestName=name end
                if count>1 and label then
                    label:SetText(name..' *');local color=ITEM_QUALITY_COLORS[quality]
                    if color then label:SetTextColor(color.r,color.g,color.b) end
                    local money=_G['BrowseButton'..(i-offset)..'BuyoutFrameMoney']
                    if money then MoneyFrame_Update(money:GetName(),price) end
                end
            end
        end
    end
    if lowest then lowest:SetText(lowestName..__m(' * low')) end
end
