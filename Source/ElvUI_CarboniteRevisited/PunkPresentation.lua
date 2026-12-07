local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local P=MCR.Punks
local classes={WARRIOR=true,PALADIN=true,HUNTER=true,ROGUE=true,PRIEST=true,DEATHKNIGHT=true,SHAMAN=true,MAGE=true,WARLOCK=true,DRUID=true}
local function base(name) return type(name)=="string" and name:match("^[^-]+") end
local function combat() return InCombatLockdown and not not InCombatLockdown() end
local tokens={"target","mouseover","focus","targettarget","focustarget","arena1","arena2","arena3","arena4","arena5"}
local previousSettings=P.Settings
function P:Settings()
    local s=previousSettings(self)
    s.hudWidth=math.max(100,math.min(400,math.floor(tonumber(s.hudWidth) or 160)))
    s.hudRowHeight=math.max(12,math.min(28,math.floor(tonumber(s.hudRowHeight) or 14)))
    return s
end
function P:Classify(guid,name)
    local r=Nx.Soc.PuA and Nx.Soc.PuA[base(name)]
    if not r or type(guid)~="string" or not guid:match("^0x%x+$") then return end
    if r.MCRGuid and r.MCRGuid~=guid then r.Cla=nil;r.MCRClassAttempts=nil;r.MCRClassNext=nil end
    r.MCRGuid=guid
    if r.Cla or not GetPlayerInfoByGUID or (r.MCRClassAttempts or 0)>=3 or GetTime()<(r.MCRClassNext or 0) then return end
    r.MCRClassAttempts=(r.MCRClassAttempts or 0)+1;r.MCRClassNext=GetTime()+5
    local ok,label,class=pcall(GetPlayerInfoByGUID,guid)
    if ok and classes[class] then
        r.Cla=label or (LOCALIZED_CLASS_NAMES_MALE or {})[class] or class
        r.MCRClass=class;Nx.Soc.PHUD.Cha=true;self.classDirty=true
    end
end
function P:UnitFor(name,r)
    for _,unit in ipairs(tokens) do
        if base(UnitName(unit))==name and self:IsOpposingUnit(unit) then
            local guid=UnitGUID and UnitGUID(unit)
            if guid and (not r.MCRGuid or guid==r.MCRGuid) then return unit,guid end
        end
    end
end
function P:SortHUD()
    if self:Blocked() or not Nx.Soc.PHUD.Pun then return end
    local range
    if LibStub then local ok,lib=pcall(LibStub,"LibRangeCheck-2.0",true);if ok then range=lib end end
    local observed={}
    for _,unit in ipairs(tokens) do
        local name=base(UnitName(unit))
        if name and self:IsOpposingUnit(unit) then observed[name]={unit=unit,guid=UnitGUID and UnitGUID(unit)} end
    end
    local rows={}
    for name,r in pairs(Nx.Soc.PuA or {}) do
        r.MCRFirstSeen=r.MCRFirstSeen or r.Tim1
        local observation=observed[name]
        local unit,guid
        if observation and observation.guid and (not r.MCRGuid or observation.guid==r.MCRGuid) then
            unit,guid=observation.unit,observation.guid
        end
        if guid then self:Classify(guid,name) end
        r.MCRRangeMin=nil;r.MCRRangeMax=nil
        if unit and range and range.GetRange then
            local ok,lower,upper=pcall(range.GetRange,range,unit)
            if ok and MCR.Fixes:IsFinite(lower) and lower>=0 and
                (upper==nil or MCR.Fixes:IsFinite(upper) and upper>=lower) then
                r.MCRRangeMin=lower;r.MCRRangeMax=upper
            end
        end
        if r.MCRGuid and not r.Cla then self:Classify(r.MCRGuid,name) end
        if r.Cla~=r.MCRShownClass then Nx.Soc.PHUD.Cha=true;r.MCRShownClass=r.Cla end
        rows[#rows+1]={name=name,range=r.MCRRangeMax or r.MCRRangeMin or math.huge,
            kind=r.MCRRangeMax and 0 or r.MCRRangeMin and 1 or 2,lower=r.MCRRangeMin or math.huge,stamp=r.MCRFirstSeen or 0}
    end
    table.sort(rows,function(a,b)
        if a.kind~=b.kind then return a.kind<b.kind end
        if a.range~=b.range then return a.range<b.range end
        if a.lower~=b.lower then return a.lower<b.lower end
        local an,bn=a.name:lower(),b.name:lower()
        if an~=bn then return an<bn end
        if a.stamp~=b.stamp then return a.stamp<b.stamp end
        return a.name<b.name
    end)
    local hud=Nx.Soc.PHUD;local changed=#hud.Pun~=#rows
    for i,row in ipairs(rows) do if hud.Pun[i]~=row.name then changed=true end end
    if changed then
        for key in pairs(hud.Pun) do hud.Pun[key]=nil end
        for i,row in ipairs(rows) do hud.Pun[i]=row.name;hud.Pun[row.name]=true end
        hud.Cha=true
    end
end
function P:ApplyHUDLayout()
    local hud=Nx.Soc.PHUD;hud.Cha=true
    if combat() or not hud.Win1 or not hud.But1 then self.layoutPending=true;return false end
    self.layoutPending=nil
    local s=self:Settings();local left,top=hud.Win1:GCO()
    local x,y=left+2,-top-2
    for i,button in ipairs(hud.But1) do
        button:ClearAllPoints();button:SetPoint("TOPLEFT",hud.Win1.Frm,"TOPLEFT",x,y-(i-1)*s.hudRowHeight)
        button:SetWidth(s.hudWidth);button:SetHeight(s.hudRowHeight)
        local text=button.NXFStr
        if text.ClearAllPoints then text:ClearAllPoints();text:SetPoint("TOPLEFT",button,"TOPLEFT",0,0) end
        text:SetWidth(s.hudWidth);text:SetHeight(s.hudRowHeight)
        if text.SetWordWrap then text:SetWordWrap(false) end
    end
    self.hudLayoutKey=table.concat({s.hudWidth,s.hudRowHeight,left,top,#hud.But1},":")
    return true
end
local previousHUDUpdate=Nx.Soc.PHUD.Upd
Nx.Soc.PHUD.Upd=function(self)
    previousHUDUpdate(self)
    if not self.Win1 or not self.But1 or combat() then return end
    local s=P:Settings();local left,top=self.Win1:GCO()
    local key=table.concat({s.hudWidth,s.hudRowHeight,left,top,#self.But1},":")
    if key~=P.hudLayoutKey then P:ApplyHUDLayout() end
end
local previousCombat=Nx.Com.OC___
Nx.Com.OC___=function(self,event,...)
    local result=previousCombat(self,event,...)
    if P:Blocked() then return result end
    local _,_,sg,sn,sf,dg,dn,df=...
    if type(sf)=="number" and bit.band(sf,0x440)==0x440 then P:Classify(sg,sn) end
    if type(df)=="number" and bit.band(df,0x440)==0x440 then P:Classify(dg,dn) end
    return result
end
local previousTick=P.Tick
function P:Tick()
    previousTick(self)
    if not MCR.ready then return end
    self:SortHUD()
    if self.layoutPending and not combat() then self:ApplyHUDLayout() end
end
local previousCreate=Nx.Soc.PHUD.Cre
Nx.Soc.PHUD.Cre=function(self) previousCreate(self);P:ApplyHUDLayout() end
local previousOptions=MCR.PunkOptions
function MCR:PunkOptions()
    local options=previousOptions(self)
    options.args.showHUD={type="toggle",name=function() return __m("Show detection window") end,order=2.6,
        get=function() return P:Settings().hudEnabled end,set=function(_,v) P:Settings().hudEnabled=v;P.hudDirty=true end}
    options.args.lockHUD={type="toggle",name=function() return __m("Lock window") end,order=2.7,
        disabled=function() return combat() end,
        get=function() return Nx.Soc.PHUD.Win1 and Nx.Soc.PHUD.Win1:IsL() end,
        set=function(_,v) if not combat() and Nx.Soc.PHUD.Win1 then Nx.Soc.PHUD.Win1:Loc1(v) end end}
    options.args.rows={type="range",name=function() return __m("Visible rows") end,order=3.1,min=1,max=30,step=1,
        get=function() return Nx:GGO().PunkTWinMaxButs or 5 end,
        set=function(_,v) Nx:GGO().PunkTWinMaxButs=v;P:ApplyHUDLayout() end}
    for _,field in ipairs({{"hudWidth","Window width",100,400},{"hudRowHeight","Row height",12,28}}) do
        local key,label,lower,upper=unpack(field)
        options.args[key]={type="range",name=label,order=3.2+(key=="hudRowHeight" and .1 or 0),min=lower,max=upper,step=1,
            get=function() return P:Settings()[key] end,set=function(_,v) P:Settings()[key]=v;P:ApplyHUDLayout() end}
    end
    options.args.sortInfo={type="description",order=3.5,name=function() return __m("Nearest available range bracket first, then name (ABC), then first detection time. Unknown distances are last. Class resolves from observed GUIDs without clicks or inspection. Layout changes apply outside combat without reload.") end}
    return options
end

local previousAdd=Nx.Soc.PHUD.Add
Nx.Soc.PHUD.Add=function(self,name)
    if self.Pun and self.Pun[name] then return end
    return previousAdd(self,name)
end
