local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local S={};MCR.SocialWindow=S
S.pageSizes={
    pals={680,500,560,400},punks={760,560,560,420},comm={760,560,560,420},
    friends={680,560,560,440},who={780,560,600,440},guild={860,640,700,480},
    chat={620,460,520,360},raid={940,680,740,520},
}
S.nativePages={[0]='friends','who','guild','chat','raid'}
local function combat() return InCombatLockdown and InCombatLockdown() end
function S:CancelNativeRefresh()
    if Nx.Tim and Nx.Tim.Sto and Nx.Tim.Dat then Nx.Tim:Sto('SocialFFUpdate') end
end
function S:MarkClosed()
    self:StorePageSize()
    self.closed=true;self.pendingVisible=nil;self.pendingTab=nil;self.pendingSocialPage=nil
    self:CancelNativeRefresh()
    local view=MCR.SocialViews
    if view then
        if not combat() then view:Leave() else view.infoOpen=nil;view.logOpen=nil;view.memberOpen=nil end
        view.mode=nil
    end
    if not combat() then
        if GuildFrame then GuildFrame:Hide() end
        if RaidFrame then RaidFrame:Hide() end
    end
end
local function canvas()
    return UIParent and UIParent.GetWidth and UIParent:GetWidth() or GetScreenWidth(),
        UIParent and UIParent.GetHeight and UIParent:GetHeight() or GetScreenHeight()
end
function S:PageKey(index)
    local soc=Nx.Soc;index=index or soc.TaS1
    if index==1 then return 'pals'elseif index==2 then return 'punks'end
    if not index or not soc.OTI then return end
    if index<soc.OTI then return 'comm'end
    return self.nativePages[index-soc.OTI]
end
function S:StorePageSize()
    local win=Nx.Soc.Win1
    if not win or not self.sizePage or not self.userSizeChanged or win.LaM=='Max'or win.LaM=='Min'then return end
    local w,h=win.Frm:GetWidth(),win.Frm:GetHeight()
    if w>0 and h>0 then
        local dat=win.SaD;dat.MCRSocialSizes=dat.MCRSocialSizes or {};dat.MCRSocialSizes[self.sizePage]={W=w,H=h}
    end
    self.userSizeChanged=nil
end
function S:Metrics(width,height,nativeW,nativeH,page)
    local sw,sh=canvas();local maxW,maxH=math.max(240,sw-32),math.max(200,sh-48)
    local spec=self.pageSizes[page]
    local w=math.max(math.min(spec and spec[3]or 560,maxW),math.min(width or 740,maxW))
    local h=math.max(math.min(spec and spec[4]or 520,maxH),math.min(height or 580,maxH))
    return w,h,math.min(1,math.max(.01,((width or w)-16)/nativeW),math.max(.01,((height or h)-16)/nativeH))
end
function S:ApplyPageSize()
    local win=Nx.Soc.Win1;local key=self:PageKey()
    if not self.prepared or not key then return end
    if self.lastSizeTab~=key then
        self.lastSizeTab=key
        local view=MCR.SocialViews;if view then view:CloseGuildSidekicks()end
        local query=MCR.ListQuery;local editor=query and query.editor
        if editor and editor.host==win.Frm then editor.frame:Hide()end
        if query and query.pendingOpen then
            local owner=query.pendingOpen;local host=owner.MCRSidekickHost
            local frame=owner.Frm or owner.frame
            while not host and frame do if frame.NxW then host=frame.NxW.Frm end;frame=frame:GetParent()end
            if host==win.Frm then query.pendingOpen=nil end
        end
    end
    if key==self.sizePage or win.LaM=='Max'or win.LaM=='Min'then return end
    self:StorePageSize()
    self.sizePage=key;self.userSizeChanged=nil
    local spec=self.pageSizes[key];local saved=win.SaD.MCRSocialSizes and win.SaD.MCRSocialSizes[key]
    if type(saved)~='table'then saved=nil end
    local width=saved and type(saved.W)=='number'and saved.W>0 and saved.W<math.huge and saved.W or spec[1]
    local height=saved and type(saved.H)=='number'and saved.H>0 and saved.H<math.huge and saved.H or spec[2]
    local w,h=self:Metrics(width,height,384,512,key);local sw,sh=canvas()
    win.Frm:SetMinResize(math.min(spec[3],math.max(240,sw-32)),math.min(spec[4],math.max(200,sh-48)))
    win.Frm:SetWidth(w);win.Frm:SetHeight(h);win:Adj();win:RLD()
end
function S:Layout()
    local soc=Nx.Soc;local win=soc.Win1
    if self.busy or not win or not soc.FFH or combat() then return end
    self.busy=true
    self:ApplyPageSize()
    local host=soc.FFH;local ff=FriendsFrame
    win:SeT("|cff76b8e7Mortoize's|r |cffd7b56dCarbonite Revisited|r |cff76b8e7/ Social|r"..(self.detail and self.detail~='' and ('  -  '..self.detail) or ''))
    local w,h=host:GetWidth(),host:GetHeight()
    local custom=MCR.SocialViews and MCR.SocialViews:Page()
    if not custom and ff:GetParent()==host and not (self.NativePanels and self.NativePanels:Layout(host)) then
        local nw,nh=ff:GetWidth(),ff:GetHeight()
        if nw and nh and nw>0 and nh>0 then
            local scale=math.min(1,math.max(.01,(w-16)/nw),math.max(.01,(h-16)/nh))
            ff:SetScale(scale);ff:ClearAllPoints()
            ff:SetPoint('TOPLEFT',host,'TOPLEFT',math.max(8,(w-nw*scale)/2)/scale,-8/scale)
        end
        if FriendsFrameCloseButton then FriendsFrameCloseButton:Hide() end
    end
    local lis=soc.Lis and soc.Lis.Lis
    if lis and lis.Frm and lis.Col then
        local width=math.max(1,lis.Frm:GetWidth()-16)
        if self.columnWidth~=width then
            self.columnWidth=width
            local used=0;local shares={.10,.24,.05,.14,.20}
            for i=1,6 do
                local col=lis.Col[i]
                if col then local cw=i==6 and width-used or math.floor(width*shares[i]);col.Wid=cw;used=used+cw end
            end
            lis.SSW=nil
            if lis.SeS then lis:SeS(lis.Frm:GetWidth(),lis.Frm:GetHeight()) end
            if lis.Upd then lis:Upd() end
        end
    end
    self.busy=false
end
function S:FinishResize(win)
    if not win then return end
    if combat() then self.pendingResizeFinish=win;return end
    win.Frm:StopMovingOrSizing();win.MoS=false
    self.userSizeChanged=true;self:StorePageSize();win:RLD();win:Adj();self.pendingResizeFinish=nil
end
function S:CreateResizeGrip(win)
    if self.resizeGrip then return end
    local grip=CreateFrame('Button',nil,win.Frm);self.resizeGrip=grip;grip:EnableMouse(true)
    grip:SetWidth(18);grip:SetHeight(18);grip:SetPoint('BOTTOMRIGHT',win.Frm,'BOTTOMRIGHT',-2,2)
    grip:SetFrameLevel(win.Frm:GetFrameLevel()+5)
    grip:SetNormalTexture('Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up')
    grip:SetHighlightTexture('Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight')
    grip:SetPushedTexture('Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down')
    grip:SetScript('OnMouseDown',function(button,mouse)
        if mouse~='LeftButton' or combat() or win.SaD.Lk then return end
        button.resizing=true;win.Frm:StartSizing('BOTTOMRIGHT');win.MoS=true
    end)
    grip:SetScript('OnMouseUp',function(button)
        if not button.resizing then return end
        button.resizing=nil;S:FinishResize(win)
    end)
    grip:SetScript('OnHide',function(button)
        if button.resizing then button.resizing=nil;S:FinishResize(win) end
    end)
    grip:SetScript('OnEnter',function(button)
        if GameTooltip then GameTooltip:SetOwner(button,'ANCHOR_TOPLEFT');GameTooltip:SetText(__m('Drag to resize / Húzd az átméretezéshez'));GameTooltip:Show() end
    end)
    grip:SetScript('OnLeave',function() if GameTooltip then GameTooltip:Hide() end end)
end
function S:Prepare()
    local soc=Nx.Soc;local win=soc.Win1
    if not win or combat() then return end
    local frame=win.Frm;local sw,sh=canvas()
    if not self.prepared then
        self.prepared=true
        win.Sec1=true -- Blizzard friends/guild children cannot be rearranged in combat.
        for _,child in ipairs(win.ChF or {}) do
            if child.Frm==soc.FFH then child.ScW=nil;child.ScH=nil end
        end
        soc.FFH:SetScale(1)
        frame:SetClampedToScreen(true)
        self:CreateResizeGrip(win)
        frame:HookScript('OnSizeChanged',function()
            if not S.busy and not combat()then
                if S.sizePage==S:PageKey()then S.userSizeChanged=true;S:StorePageSize()end
                win:Adj()
            end
        end)
        frame:HookScript('OnHide',function() S:MarkClosed() end)
    end
    local general=MCR.E and MCR.E.db and MCR.E.db.general or {}
    local titleHeight=math.max(18,(tonumber(general.fontSize) or 11)+7)
    win.TLH=titleHeight;win.TiH=titleHeight+2;win.ToH=win.TiH+win.BoH
    for _,text in ipairs(win.TFS or {}) do
        text:SetHeight(titleHeight)
        if MCR.UI then MCR.UI:Font(text)
        elseif MCR.E.media and MCR.E.media.normFont then text:SetFont(MCR.E.media.normFont,general.fontSize or 11,general.fontStyle or '') end
    end
    local dat=win.SaD
    if self.canvasWidth and (self.canvasWidth~=sw or self.canvasHeight~=sh)then self:StorePageSize();self.sizePage=nil end
    self.canvasWidth,self.canvasHeight=sw,sh
    local width,height=frame:GetWidth(),frame:GetHeight()
    -- Migrate only the legacy default fractions; keep custom size/position.
    if not dat.MCRSocialLayout then
        if self.legacyDefault then width=740;height=580 end
        dat.MCRSocialLayout=1
    end
    if not dat.MCRSocialSizes then
        dat.MCRSocialSizes={}
        local key=self:PageKey()
        if key and not self.legacyDefault then dat.MCRSocialSizes[key]={W=width,H=height}end
    end
    local key=self:PageKey();local spec=self.pageSizes[key]
    local w,h=self:Metrics(width,height,384,512,key)
    local resized=frame:GetWidth()~=w or frame:GetHeight()~=h
    self.busy=true
    frame:SetMinResize(math.min(spec and spec[3]or 560,math.max(240,sw-32)),math.min(spec and spec[4]or 520,math.max(200,sh-48)))
    frame:SetWidth(w);frame:SetHeight(h);self.busy=false
    win:Adj()
    if resized or not dat.W or dat.W<0 then win:RLD() end
end
local create=Nx.Soc.Cre
function Nx.Soc:Cre(...)
    if combat() then return end
    if not self.Win1 then
        local windows=Nx:GeD('Win');local dat=windows and windows.NxSocial
        S.legacyDefault=not dat or not dat.W or not dat.MCRSocialLayout and ((dat.W==-.5 and dat.H==-.64) or
            type(dat.W)=='number' and type(dat.H)=='number' and math.abs(dat.W-GetScreenWidth()*.5)<1 and math.abs(dat.H-GetScreenHeight()*.64)<1)
    end
    if not self.Win1 and FriendsFrame and not S.original then
        local points={}
        for i=1,(FriendsFrame.GetNumPoints and FriendsFrame:GetNumPoints() or 0) do points[i]={FriendsFrame:GetPoint(i)} end
        S.original={scale=FriendsFrame:GetScale(),points=points,close=FriendsFrameCloseButton and FriendsFrameCloseButton:IsShown()}
    end
    create(self,...)
    if self.Win1 then S:Prepare() end
end
local adjust=Nx.Win.Adj
function Nx.Win:Adj(...)
    adjust(self,...)
    if self==Nx.Soc.Win1 then S:Layout() end
end
local tab=Nx.Soc.OTB
function Nx.Soc:OTB(ind,...)
    if combat() then S.pendingTab=ind;return end
    tab(self,ind,...);S:Layout()
end
local update=Nx.Soc.Lis.Up_
function Nx.Soc.Lis:Up_(...)
    update(self,...)
    local win=Nx.Soc.Win1;local text=win and win.TFS and win.TFS[1]
    if text and text.GetText then S.detail=text:GetText() end
    S:Layout()
end
local release=Nx.Soc.RFF
function Nx.Soc:RFF(...)
    if combat() then S.releasePending=true;return end
    release(self,...)
    if S.original and FriendsFrame:GetParent()~=self.FFH then
        FriendsFrame:SetScale(S.original.scale)
        if #S.original.points>0 then
            FriendsFrame:ClearAllPoints()
            for _,point in ipairs(S.original.points) do FriendsFrame:SetPoint(unpack(point)) end
        end
        if FriendsFrameCloseButton and S.original.close then FriendsFrameCloseButton:Show() end
    end
end
local show=Nx.Soc.Show
function Nx.Soc:Show(on)
    if on==false then S:MarkClosed() else S.closed=false end
    if combat() then S.pendingVisible=on~=false;return end
    show(self,on)
    if self.Win1 and self.Win1:IsShown() then self.Bar:Sel1(self.TaS1,true);S:Layout() end
end
local showPanel=Nx.Soc.ShowUIPanel
function Nx.Soc:ShowUIPanel(...)
    if self.NoS or S.closing then return end
    S.closed=false
    if combat() then S.pendingVisible=true;return end
    local result=showPanel(self,...)
    if MCR.SocialViews and MCR.SocialViews:Page() then S:CancelNativeRefresh() end
    return result
end
local hidePanel=Nx.Soc.HideUIPanel
function Nx.Soc:HideUIPanel(...)
    if S.closing then return end
    S.closing=true;S:MarkClosed()
    hidePanel(self,...)
    S:MarkClosed();S.closing=nil
end
function S:Open()
    if not MCR.ready or not Nx:GGO().SocialEnable then
        MCR:Print(__m('Enable "Use enhanced social window" under Social and sharing, then reload. / Kapcsold be az enhanced social ablakot a Social and sharing oldalon, majd reload.'));return
    end
    Nx.Soc:Show(true)
end
function S:OpenPage(page)
    if combat() then self.closed=false;self.pendingVisible=true;self.pendingSocialPage=page;return end
    self:Open()
    if Nx.Soc.Bar and Nx.Soc.OTI then Nx.Soc.Bar:Sel1(Nx.Soc.OTI+(page=='guild' and 2 or 4),true) end
end
function S:Reset()
    if combat() then return end
    Nx.Soc:Cre();local win=Nx.Soc.Win1;if not win then return end
    local key=self:PageKey();local spec=self.pageSizes[key]or {740,580}
    win.SaD.MCRSocialSizes={};self.sizePage=nil;self.userSizeChanged=nil
    local sw,sh=canvas();local w,h=self:Metrics(spec[1],spec[2],384,512,key)
    win:SLD('',(sw-w)/2,(sh-h)/2,w,h,false,'TOPLEFT',1)
    win.SaD.Mode='';win.LaM=nil;win:SetLayoutMode(1);self:Prepare()
end
local build=MCR.BuildOptions
function MCR:BuildOptions()
    build(self)
    local root=self.E.Options and self.E.Options.args and self.E.Options.args.carboniteRevisited
    if root and root.args.social then
        root.args.social.args.window={type='group',name=function() return __m('Social window / Közösségi ablak') end,inline=true,order=1,args={
            help={type='description',order=1,name=function() return __m('Each bottom tab remembers its own size. Drag the title bar to move and the corner to resize. Tab sizes are character-local; RUIS imports the active window layout. / Minden alsó tab külön méretet jegyez meg. A címsor mozgat, a sarok átméretez. A tabméretek karakterhelyiek; RUIS az aktív ablakelrendezést tölti be.') end},
            open={type='execute',name=function() return __m('Open / Megnyitás') end,order=2,func=function() S:Open() end,disabled=function() return combat() or not Nx:GGO().SocialEnable end},
            reset={type='execute',name=function() return __m('Reset window layout / Ablakelrendezés alaphelyzetbe') end,order=3,confirm=true,func=function() S:Reset() end,disabled=function() return combat() or not Nx:GGO().SocialEnable end}}}
    end
end
local events=CreateFrame('Frame')
for _,event in ipairs({'PLAYER_REGEN_ENABLED','DISPLAY_SIZE_CHANGED','UI_SCALE_CHANGED'}) do events:RegisterEvent(event) end
events:SetScript('OnEvent',function()
    if combat() then return end
    if S.pendingResizeFinish then S:FinishResize(S.pendingResizeFinish) end
    if S.releasePending then S.releasePending=nil;Nx.Soc:RFF() end
    if S.pendingVisible~=nil then local on=S.pendingVisible;S.pendingVisible=nil;Nx.Soc:Show(on) end
    if S.pendingTab and Nx.Soc.Bar then local ind=S.pendingTab;S.pendingTab=nil;Nx.Soc.Bar:Sel1(ind,true) end
    if Nx.Soc.Win1 then S:Prepare() end
    if S.pendingSocialPage then local page=S.pendingSocialPage;S.pendingSocialPage=nil;S:OpenPage(page) end
end)
