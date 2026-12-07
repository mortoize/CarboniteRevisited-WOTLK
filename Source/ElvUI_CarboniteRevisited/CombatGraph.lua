local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local U,E=MCR.UI,MCR.E
local C=Nx.Com1
local G={damageCount=0}
MCR.CombatGraph=G

function G:Refresh()
    local graph,win=C.GrH,C.Win1
    if not graph or not win or not self.summary then return end
    local last=graph.Val and graph.Val.Nex and graph.Val[-(graph.Val.Nex-1)] or 0
    local duration=math.max(.001,C.InC and GetTime()-(C.TiS or GetTime()) or self.lastDamage or last or 0)
    local total=C.HiT or 0
    self.summary:SetText(string.format(__m('Total %.0f  |  DPS %.1f\nPeak hit %.0f  |  Time %.1fs'),total,total/duration,self.damageCount>0 and C.HiP or 0,duration))
    self.status:SetText(self.damageCount==0 and 'Waiting for damage (player + pet).'
        or C.InC and 'Recording player + pet. Hover for details.'
        or __m('Last combat. Slider: time scale.'))
    self.empty:SetText(__m('No damage recorded\nDeal damage to start the graph.'))
    if self.damageCount==0 then self.empty:Show() else self.empty:Hide() end
    self.peak:SetText(string.format(__m('%.0f'),graph.Pea or 1));self.zero:SetText('0')
    local start=graph.mcrViewStart or 0
    self.from:SetText(string.format(__m('%.0fs'),start))
    self.to:SetText(string.format(__m('%.0fs'),start+math.max(1,graph.Wid-2)/math.max(.1,graph.ScX1)))
end

function G:Attach()
    local graph,win=C.GrH,C.Win1
    if not graph or graph.mcrAttached then return end
    graph.mcrAttached=true
    self.damageCount=0
    for index=1,graph.Val.Nex-1 do if graph.Val[index]>=0 then self.damageCount=self.damageCount+1 end end
    self.summary=U:Label(win.Frm,'',12,'gold')
    self.status=U:Label(win.Frm,'',11)
    self.empty=U:Label(graph.MaF,'',12,'blue');self.empty:SetJustifyH('CENTER');self.empty:SetJustifyV('MIDDLE')
    self.peak=U:Label(win.Frm,'',10);self.peak:SetJustifyH('RIGHT')
    self.zero=U:Label(win.Frm,'0',10);self.zero:SetJustifyH('RIGHT')
    self.from=U:Label(win.Frm,'',10);self.to=U:Label(win.Frm,'',10);self.to:SetJustifyH('RIGHT')
    self.grid={}
    for index=1,3 do
        local line=graph.MaF:CreateTexture(nil,'BACKGROUND');line:SetTexture(1,1,1,.12);self.grid[index]=line
    end
    local updateLine,updateAll,getFrame=graph.UpL,graph.UpF,graph.GeF3
    function graph:UpL(index)
        local time=self.Val[-index]
        self.Val[-index]=time-(self.mcrViewStart or 0)
        updateLine(self,index)
        self.Val[-index]=time -- Tooltips keep the original combat timestamp.
    end
    function graph:UpF()
        local latest=self.Val[-(self.Val.Nex-1)] or 0
        self.mcrViewStart=math.max(0,latest-math.max(1,self.Wid-math.max(4,self.ScX1*.25+1))/math.max(.1,self.ScX1))
        updateAll(self);G:Refresh()
    end
    function graph:GeF3()
        local frame=getFrame(self)
        frame:SetFrameStrata(win.Frm:GetFrameStrata());frame:SetFrameLevel(self.MaF:GetFrameLevel()+1)
        return frame
    end
    local add=graph.SeL
    function graph:SeL(time,...)
        add(self,time,...)
        if time-(self.mcrViewStart or 0)>=math.max(1,self.Wid-3)/math.max(.1,self.ScX1) then self:UpF() end
    end
    win.Frm:HookScript('OnUpdate',function(_,elapsed)
        G.elapsed=(G.elapsed or 0)+(elapsed or 0)
        if G.elapsed>=.25 then G.elapsed=0;G:Refresh() end
    end)
end

local function place(frame,parent,x,y,width,height)
    frame:ClearAllPoints();frame:SetPoint('TOPLEFT',parent,'TOPLEFT',x,-y)
    frame:SetWidth(math.max(1,width));frame:SetHeight(math.max(1,height))
end
function G:Layout(win,top,width,height)
    self:Attach()
    local graph=C.GrH
    win:SeT('Combat Graph')
    place(self.summary,win.Frm,8,top,width,34)
    place(self.status,win.Frm,8,top+36,width,18)
    local plotWidth,plotHeight=math.max(80,width-52),math.max(48,height-98)
    graph.MaF:SetParent(win.Frm)
    place(graph.MaF,win.Frm,60,top+60,plotWidth,plotHeight)
    graph.MaF:SetFrameStrata(win.Frm:GetFrameStrata());graph.MaF:SetFrameLevel(win.Frm:GetFrameLevel()+2)
    U:Frame(graph.MaF)
    if graph.MaF.tex then graph.MaF.tex:Hide() end
    if C.Frm and C.Frm.tex then C.Frm.tex:Hide() end
    self.empty:ClearAllPoints();self.empty:SetAllPoints(graph.MaF)
    place(self.peak,win.Frm,8,top+60,46,16);place(self.zero,win.Frm,8,top+60+plotHeight-16,46,16)
    place(self.from,win.Frm,60,top+61+plotHeight,plotWidth/2,16)
    place(self.to,win.Frm,60+plotWidth/2,top+61+plotHeight,plotWidth/2,16)
    for index,line in ipairs(self.grid) do place(line,graph.MaF,1,plotHeight*index/4,plotWidth-2,1) end
    local skin=E.GetModule and E:GetModule('Skins',true)
    if not graph.mcrSliderSkinned and skin and skin.HandleSliderFrame then skin:HandleSliderFrame(graph.SlF);graph.mcrSliderSkinned=true end
    graph.SlF:SetParent(win.Frm)
    graph.SlF:SetFrameStrata(win.Frm:GetFrameStrata());graph.SlF:SetFrameLevel(graph.MaF:GetFrameLevel()+2)
    place(graph.SlF,win.Frm,60,top+82+plotHeight,plotWidth,10)
    if graph.MaF.NSS then graph.MaF:NSS(plotWidth,plotHeight) end
    graph:UpF();self:Refresh()
end

local openGraph=C.OpG
function C:OpG(...)
    openGraph(self,...);G:Attach()
    if MCR.LegacyUI then MCR.LegacyUI:Style(self.Win1) end
end
local enter=C.EnC
function C:EnC(...)
    if not self.InC then G.damageCount=0;G.lastDamage=nil end
    enter(self,...);G:Refresh()
end
local line=C.SeL
function C:SeL(value,...)
    if type(value)~='number' or value~=value or value==math.huge or value==-math.huge or not self.GrH then return end
    line(self,value,...)
    if value>=0 then G.damageCount=G.damageCount+1;G.lastDamage=GetTime()-(self.TiS or GetTime()) end
    if self.Win1 then self.Win1:SeT('Combat Graph') end
    G:Refresh()
end
local event=C.OnE
function C:OnE(kind,...)
    if kind=='COMBAT_LOG_EVENT_UNFILTERED' then
        local _,sub,_,source,flags,_,target,targetFlags=...
        if type(sub)~='string' or type(flags)~='number' or type(targetFlags)~='number' then return end
        if bit.band(flags,1)>0 and (sub=='SWING_DAMAGE' or sub=='SPELL_DAMAGE' or sub=='SPELL_PERIODIC_DAMAGE'
            or sub=='RANGE_DAMAGE' or sub=='DAMAGE_SHIELD' or sub=='DAMAGE_SPLIT') then
            local index=sub=='SWING_DAMAGE' and 9 or 12
            local amount=select(index,...);local critical=select(index+6,...)
            if type(amount)~='number' or amount<0 then return end
            local spell=sub=='SWING_DAMAGE' and 'Swing' or select(10,...)
            local pet=bit.band(flags,0x3000)>0
            local description=string.format('%s: %s -> %s (%d%s)',source or 'Player',spell or sub,target or '?',amount,critical and ', critical' or '')
            Nx.Com1:SeL(amount,critical and 'd7b56d' or pet and '90a8b8' or '76b8e7',description)
            return
        end
    end
    event(self,kind,...);G:Refresh()
end
