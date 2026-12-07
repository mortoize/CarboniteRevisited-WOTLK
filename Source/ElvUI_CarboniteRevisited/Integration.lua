local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR = MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local E, P = MCR.E, ElvUI[4]
local obsoleteGatherControls={NXCmdDeleteHerb=true,NXCmdDeleteMine=true,NXCmdImportCarbHerb=true,
    NXCmdImportCarbMine=true,NXCmdImportCartHerb=true,NXCmdImportCartMine=true}

-- Keep working native options; suppress controls contradicted by current policy.
local hiddenLegacy={PunkShowInSafeArea=true,PunkShowInBG=true,PunkBGAreaColor=true,PunkBGAreaSize=true,
    PunkShowInNorthrend=true,PunkTWinMaxButs=true,PunkTWinHide=true,PunkTWinLock=true,QHCheckCompleted=true,
    MapMMButLock=true,MapMMButCorner=true,MapMMButColumns=true,MapMMButSpacing=true,
    WarehouseEnable=true,WarehouseAddTooltip=true,FontWarehouseI=true,FontWarehouseISize=true,FontWarehouseIH=true,
    IWinEnable=true,IWinLock=true,IWinListCol=true,FontInfo=true,FontInfoSize=true,FontInfoH=true,
    QDetailBC=true,QDetailTC=true}
local fontLabels={FontS="Small text",FontM="Medium text",FontInfo="Info window",FontMap="Map",FontMapLoc="Map location",FontMenu="Menu",FontQuest="Quest",FontWatch="Quest watch"}
local function optionLabel(key,fallback)
    if key=='MapMMButHide' then return 'Hide launcher tray' end
    for prefix,label in pairs(fontLabels) do
        if key==prefix then return label.." font" end
        if key==prefix.."Size" then return label.." size" end
        if key==prefix.."H" then return label.." line spacing" end
    end
    return fallback
end
local function expose(category,entry)
    if hiddenLegacy[entry.V] or obsoleteGatherControls[entry.F] then return false end
    if category=="Modules" and entry.F=="NXCmdReload" then return false end
    if entry.F=="NXCmdFavCartImport" and not _G.Cartographer_Notes then return false end
    return true
end
P.carboniteRevisited = { elvSkin = true, elvFonts = true,listPageSize=25 }

--- Refreshes displayed values without recreating the configuration tree.
function MCR:RefreshConfig()
    local registry=E.Libs and E.Libs.AceConfigRegistry
    if registry and registry:GetOptionsTable("ElvUI") then registry:NotifyChange("ElvUI") end
end

--- Returns the active ElvUI profile settings, including the pre-login defaults.
function MCR:Settings()
    if E.db then
        E.db.carboniteRevisited = E.db.carboniteRevisited or { elvSkin = true, elvFonts = true }
        if not E.db.carboniteRevisited.nativeStyleVersion then
            E.db.carboniteRevisited.elvSkin=true;E.db.carboniteRevisited.elvFonts=true
            E.db.carboniteRevisited.nativeStyleVersion=1
        end
        E.db.carboniteRevisited.elvSkin=true;E.db.carboniteRevisited.elvFonts=true
        return E.db.carboniteRevisited
    end
    return P.carboniteRevisited
end

--- Converts normalized color channels to Carbonite's original RGBA integer.
local function packed(r, g, b, a)
    return math.floor(r * 255 + .5) * 16777216 + math.floor(g * 255 + .5) * 65536
        + math.floor(b * 255 + .5) * 256 + math.floor((a or 1) * 255 + .5)
end

--- Applies ElvUI media to the native frame engine without replacing map interaction.
function MCR:ApplyAppearance()
    if not self.ready or not E.media then return end
    local settings = self:Settings()
    if settings.elvSkin and Nx.Ski.GOp then
        local border, background = E.media.bordercolor or {.1,.1,.1}, E.media.backdropcolor or {.06,.06,.06}
        local options = Nx.Ski.GOp
        if not self.originalColors then
            self.originalColors = {options.SkinWinBdColor, options.SkinWinSizedBgColor, options.SkinWinFixedBgColor}
        end
        options.SkinWinBdColor = packed(border[1], border[2], border[3], 1)
        options.SkinWinSizedBgColor = packed(background[1], background[2], background[3], 1)
        options.SkinWinFixedBgColor = options.SkinWinSizedBgColor
        Nx.Ski:Upd()
    elseif self.originalColors and Nx.Ski.GOp then
        local options = Nx.Ski.GOp
        options.SkinWinBdColor, options.SkinWinSizedBgColor, options.SkinWinFixedBgColor = unpack(self.originalColors)
        self.originalColors = nil
        Nx.Ski:Upd()
    end
    if settings.elvFonts and Nx.Fon.Fon1 then
        local font = E.media.normFont
        if font then
            for _, entry in pairs(Nx.Fon.Fon1) do
                local object = entry.Fon
                local _, size, flags = object:GetFont()
                if size then
                    if self.UI then self.UI:Font(object) else object:SetFont(font,size,flags) end
                end
            end
        end
    end
    if self.UI then self.UI:Refresh() end
    if self.SocialViews and self.SocialViews.root then self.SocialViews.dirty=true end
end

local originalBackdrop = Nx.Ski.GetBackdrop
Nx.Ski.GetBackdrop = function(self)
    if MCR:Settings().elvSkin then
        return {bgFile = E.media and E.media.blankTex or "Interface\\Buttons\\WHITE8X8",
            edgeFile = E.media and E.media.blankTex or "Interface\\Buttons\\WHITE8X8",
            tile = false, edgeSize = E.mult or 1, insets = {left=1,right=1,top=1,bottom=1}}
    end
    return originalBackdrop(self)
end

--- Executes the same option change callback as Carbonite's own configuration window.
local function changed(entry)
    if entry.V=="PunkTWinMaxButs" and MCR.Punks and MCR.Punks.ApplyHUDLayout then
        MCR.Punks:ApplyHUDLayout()
    elseif entry.VF and type(Nx.Opt[entry.VF]) == "function" then
        Nx.Opt[entry.VF](Nx.Opt, entry, Nx.Opt:GeV(entry.V))
    end
    Nx.Opt:Upd()
end

--- Creates an AceConfig control backed by a native Carbonite option descriptor.
local function optionFor(entry, order)
    local key, descriptor = entry.V, entry.V and Nx.OpV[entry.V]
    if not descriptor then return end
    local scope, kind, default, lower, upper = strsplit("~", descriptor)
    local option = { name = function()return __m(optionLabel(key,entry.N ~= "" and entry.N or key))end, order = order, width = "full", arg=key }
    if entry.VF=="NXCmdReload" then option.desc="Changing this option requires /reload." end
    local function get()
        if kind == "W" then local _, value = Nx.Opt:PaV(key); return value end
        return Nx.Opt:GeV(key)
    end
    local function set(_, value)
        if kind=="I" then value=math.floor(value) end
        Nx.Opt:SeV(key, value); changed(entry)
    end
    if kind == "B" or kind == "W" then
        option.type, option.get, option.set = "toggle", get, set
    elseif kind == "S" then
        option.type, option.get, option.set = "input", get, set
    elseif kind == "F" or kind == "I" then
        if tonumber(lower) and tonumber(upper) then
            option.type, option.min, option.max = "range", tonumber(lower), tonumber(upper)
            option.step, option.get, option.set = kind == "I" and 1 or .1, get, set
        else
            option.type = "input"
            option.get = function() return tostring(get() or "") end
            option.validate = function(_, value)
                local number=tonumber(value)
                if not number or number~=number or number==math.huge or number==-math.huge then return "Enter a finite number." end
                if kind=="I" and number~=math.floor(number) then return "Enter a whole number." end
                return true
            end
            option.set = function(info, value) set(info, tonumber(value)) end
        end
    elseif kind == "CH" then
        option.type, option.get, option.set = "select", get, set
        option.values = function()
            local values = {}
            for _, value in ipairs(Nx.Opt:CaC(lower, "Get") or {}) do values[value] = value end
            return values
        end
    elseif kind == "C" or kind == "RGB" then
        option.type, option.hasAlpha = "color", kind == "C"
        option.get = function()
            local store = scope == "-" and Nx.Opt.COp or Nx.Opt.Opt
            return Nx.U_23(store[key] or 255)
        end
        option.set = function(_, r, g, b, a)
            local store = scope == "-" and Nx.Opt.COp or Nx.Opt.Opt
            store[key] = packed(r,g,b, kind == "RGB" and 1 or a)
            changed(entry)
        end
    else return end
    option.disabled = function()
        local profileFont=key and (fontLabels[key] or fontLabels[key:gsub('Size$','')])
        return not MCR.ready or InCombatLockdown() or profileFont and MCR:Settings().elvFonts
            or key and key:match("^Skin") and MCR:Settings().elvSkin
    end
    return option
end

-- Native import selection lives in AceConfig; Nx.Opt.Lis no longer exists.
function MCR:CharacterImportOptions()
    local function values()
        local out={}
        for key,record in pairs(MCRLegacyData and MCRLegacyData.Characters or {}) do
            if type(key)=='string' and type(record)=='table' and record~=Nx.CuC and type(record.W)=='table' then out[key]=key end
        end
        return out
    end
    return {
        source={type='select',name=function() return __m('Source character / Forráskarakter') end,order=1,values=values,
            sorting=function() local keys={};for key in pairs(values()) do keys[#keys+1]=key end;table.sort(keys);return keys end,
            get=function() return self.importCharacter end,set=function(_,v) self.importCharacter=v end},
        import={type='execute',name=function() return __m('Import window layout / Ablakelrendezés importálása') end,order=2,
            disabled=function() return not self.ready or InCombatLockdown() or not values()[self.importCharacter] end,
            confirm=function() return __m('Import the selected character window layout and reload? RoleUISync can reapply its template. / A kiválasztott karakter ablakelrendezésének importálása és reload? A RoleUISync újra alkalmazhatja az etalont.') end,
            func=function()
                if InCombatLockdown() or not values()[self.importCharacter] then return end
                local target
                for key,record in pairs(MCRLegacyData.Characters) do if record==Nx.CuC then target=key;break end end
                if target and Nx:CCD(self.importCharacter,target) then ReloadUI() end
            end},
        help={type='description',order=3,name=function() return __m('Copies window/list/toolbar layout only. Quest progress, travel, gathered nodes and attacker history stay local. For RUIS followers, capture on the role source instead. / Csak ablak-, lista- és eszköztárelrendezést másol. A quest, utazás, gyűjtés és támadólista helyi marad. RUIS-követőnél a szerepkör masterén mentsd az etalont.') end}}
end
function MCR:MinimapButtonOptions()
    local dock=self.MinimapDock
    if not dock then return end
    local args={
        intro={type='description',order=1,name=function() return __m('Move buttons opens the ElvUI anchor. Drag Carbonite buttons, then use the ElvUI lock button. Position, sizes and spacing are saved in the ElvUI profile. Clock stays below Carbonite; tray order: Calendar, Map, Mail, Dungeon Finder, Mortoize addons, other launchers. Hidden indicators leave no gaps; existing order is kept within each group.') end},
        move={type='execute',name=function() return __m('Move buttons') end,order=1.5,
            disabled=function() return InCombatLockdown() or not Nx:GGO().MapMMButOwn or not E.CreateMover end,
            func=function() dock:MoveButtons() end},
        dockLayout={type='select',name=function() return __m('Launcher layout') end,order=2,
            desc=function() return __m('Starts below Carbonite. Vertical grows down; Horizontal grows left. Layouts wrap at the screen edge.') end,
            values={vertical='Vertical (down)',horizontal='Horizontal (left)',grid='Grid'},sorting={'vertical','horizontal','grid'},
            get=function() return dock:LayoutMode() end,set=function(_,value) dock:SetSetting('dockLayout',value);self:RefreshConfig() end},
        dockColumns={type='select',name=function() return __m('Launcher grid columns') end,order=3,values={[1]='1',[2]='2',[3]='3',[4]='4',[5]='5',[6]='6'},
            disabled=function() return dock:LayoutMode()~='grid' end,
            get=function() return dock:GridColumns() end,set=function(_,value) dock:SetSetting('dockColumns',value) end},
        reset={type='execute',name=function() return __m('Reset button layout') end,order=8,
            desc=function() return __m('Restores vertical layout, default sizes and zero gaps. Button visibility and order are retained.') end,
            func=function() dock:ResetLayout();self:RefreshConfig() end},
        resetPosition={type='execute',name=function() return __m('Reset button position') end,order=8.5,
            desc=function() return __m('Returns the Carbonite button group to the top-right corner. Sizes, spacing and icon order are retained.') end,
            disabled=function() return InCombatLockdown() or not Nx:GGO().MapMMButOwn or not E.CreateMover end,
            func=function() dock:ResetPosition() end},
        help={type='execute',name=function() return __m('Help') end,order=9,func=function() if self.OpenHelp then self:OpenHelp('minimapDock') end end},
    }
    for key,option in pairs(dock.geometryOptions) do
        local setting=key
        args[setting]={type='range',name=option.name,desc=option.desc,order=option.order,min=option.min,max=option.max,step=1,
            get=function() return dock:Value(setting) end,set=function(_,value) dock:SetSetting(setting,value) end}
    end
    return {type='group',name=function() return __m('Minimap buttons') end,order=3,args=args}
end
--- Exposes the original option categories inside the standard ElvUI configuration.
function MCR:BuildOptions()
    if not E.Options or not self.ready then return end
    local args = {
        intro = {type="description",order=1,fontSize="medium",name=self.title .. "\n"
            .. self.version .. " | " .. self.databaseVersion
            .. "\nMaps, quests, gathering and social tools."},
        appearance = {type="group",name=function() return __m("ElvUI") end,order=2,inline=true,args={
            theme={type='description',order=1,name=function() return __m('Uses the active ElvUI profile theme, fonts and controls.') end},
            status={type="execute",name=function() return __m("Print diagnostic status") end,order=4,func=function() self:PrintStatus() end},
        }},
    }
    args.minimapButtons=self:MinimapButtonOptions()
    if self.ListOptions then args.lists=self:ListOptions() end
    args.gathering=self:GatherOptions()
    args.favorites={type='group',name=function() return __m('Favourites') end,order=58,args={
        open={type='execute',name=function() return __m('Open Favourites / Kedvencek megnyitása') end,order=1,func=function()if MCR.FavoritesWindow then MCR.FavoritesWindow:Open()end end},
        language={type='select',name=function() return __m('Interface language / Felület nyelve') end,order=2,values={en='English',hu='Magyar'},sorting={'en','hu'},
            get=function()return MCR:Settings().favoritesLanguage or 'en'end,
            set=function(_,value)MCR:Settings().favoritesLanguage=value;if MCR.FavoritesWindow then MCR.FavoritesWindow:LanguageChanged()end end},
        help={type='description',order=3,name=function() return __m('Add a place, route or comment to a collection. Selection opens details; Navigate starts tracking. / Hely, útvonal vagy megjegyzés menthető gyűjteménybe. A kijelölés részleteket mutat; a navigáció külön indul.') end}}}
    if self.PunkOptions then args.punks=self:PunkOptions() end
    if self.SpellbookOptions then args.spellbook=self:SpellbookOptions() end
    if self.HelpOptions then args.help=self:HelpOptions() end
    self.optionPages={Gathering="gathering",Help="help",Punks="punks",Buttons='minimapButtons',Spellbook='spellbook'}
    local controlCount, categoryCount = 0, 0
    for categoryIndex, category in ipairs(Nx.OpD) do
        local controls = {};local actions=0
        local categoryName=category.N
        for entryIndex, entry in ipairs(category) do
            local name = "entry" .. entryIndex
            if type(entry) == "table" and entry.N and expose(categoryName,entry) then
                local option = optionFor(entry, entryIndex)
                if option then
                    controls[name] = option; controlCount = controlCount + 1;actions=actions+1
                elseif entry.F=="NXCmdImportCharSettings" then
                    controls[name]={type="group",name=function() return __m("Import character layout / Karakterelrendezés") end,order=entryIndex,inline=true,args=self:CharacterImportOptions()}
                    controlCount=controlCount+2;actions=actions+1
                elseif entry.F and type(Nx.Opt[entry.F]) == "function" then
                    controls[name] = {type="execute",name=function()return __m(entry.N)end,order=entryIndex,
                        confirm=entry.N:find("Delete") ~= nil or entry.N:find("Reset") ~= nil,
                        disabled=function() return InCombatLockdown() or entry.F=="NXCmdSkin" and MCR:Settings().elvSkin end,
                        func=function() Nx.Opt[entry.F](Nx.Opt,entry,Nx.Opt:GeV(entry.V)) end}
                    controlCount = controlCount + 1;actions=actions+1
                end
            elseif type(entry) == "string" and entry ~= "" and entry~='Warehouse Item Font' then
                controls[name] = {type="description",name=function()return __m(entry)end,order=entryIndex}
            end
        end
        if actions>0 then
            if categoryName=='Font' then
                controls.profileFonts={type='description',order=0,
                    name=function() return __m('Font face and size follow the ElvUI profile. The old face/size values below are read-only; line spacing remains available for legacy lists.') end}
            end
            if categoryName=="Social & Punks" and args.punks then
                local social,punk={},{}
                for key,option in pairs(controls) do
                    local index=tonumber(key:match("entry(%d+)"));local entry=index and category[index]
                    if type(entry)=="table" and (entry.V=="MapShowPunks" or type(entry.V)=="string" and entry.V:match("^Punk")) then punk[key]=option
                    else social[key]=option end
                end
                args.punks.args.legacyStyle={type="group",name=function() return __m("Map appearance and manual alerts") end,order=99,args=punk}
                controls=social
            end
            args["category" .. categoryIndex] = {type="group",name=categoryName,order=categoryIndex+10,args=controls,
                disabled=function() return categoryName=="Skin" and MCR:Settings().elvSkin end}
            self.optionPages[categoryName]="category"..categoryIndex
            categoryCount = categoryCount + 1
        end
    end
    -- Plain topical groups, with every supported setting directly reachable.
    local destinations={
        Map={key="maps",name="Map and minimap",order=10},["Map Minimap"]={key="maps",name="Map and minimap",order=10},
        ["Tracking HUD"]={key="maps",name="Map and minimap",order=10},
        Quest={key="quests",name="Quests and tracker",order=20},["Quest Watch"]={key="quests",name="Quests and tracker",order=20},
        ["Quest Sounds"]={key="quests",name="Quests and tracker",order=20},
        General={key="general",name="General",order=30},Menu={key="general",name="General",order=30},Combat={key="general",name="General",order=30},
        Font={key="style",name="Fonts and window style",order=40},Skin={key="style",name="Fonts and window style",order=40},
        ["Info Windows"]={key="style",name="Fonts and window style",order=40},
        ["Social & Punks"]={key="social",name="Social and sharing",order=50},["Privacy & Com"]={key="social",name="Social and sharing",order=50},
        Guide={key="tools",name="Tools and maintenance",order=60},Favorites={key="tools",name="Tools and maintenance",order=60},
        Modules={key="tools",name="Tools and maintenance",order=60},Reset={key="tools",name="Tools and maintenance",order=60}}
    local move={}
    for key,node in pairs(args) do if key:match("^category") then move[#move+1]={key=key,node=node} end end
    for _,item in ipairs(move) do
        local destination=destinations[item.node.name]
        if destination then
            local group=args[destination.key]
            if not group then group={type="group",name=function()return __m(destination.name)end,order=destination.order,childGroups="tab",args={}};args[destination.key]=group end
            group.args[item.key]=item.node;args[item.key]=nil
            self.optionPages[item.node.name]={destination.key,item.key}
            if item.node.name=="Social & Punks" then item.node.name="Social and team windows" end
            local sourceCaption=item.node.name;item.node.name=function()return __m(sourceCaption)end
        end
    end
    for _,item in ipairs(move)do if type(item.node.name)=="string"then local caption=item.node.name;item.node.name=function()return __m(caption)end end end
    E.Options.args.carboniteRevisited = {type="group",name=function() return __m("|cff76b8e7Mortoize's|r |cffd7b56dCarbonite Revisited|r") end,
        order=99,childGroups="tree",args=args}
    if self.UI then self.UI:InputOptions(E.Options.args.carboniteRevisited) end
    self.stats.options, self.stats.categories = controlCount, categoryCount
end

--- Completes integration only after the original engine has initialized all modules.
function MCR:AfterLegacyInitialize()
    self.ready = true
    if self.Spellbook then self.Spellbook:Initialize() end
    self.Gathering:Initialize()
    if self.Punks then self.Punks:Initialize() end
    BINDING_HEADER_Nx = self.title
    NXTITLEFULL = self.title
    -- A linear display chain is not evidence that a prerequisite was completed.
    Nx.Que.CPD1 = function() return 0 end
    local originalSetQuest = Nx.SeQ
    Nx.SeQ = function(engine, id, state, stamp)
        originalSetQuest(engine, id, state, stamp)
        if type(id) == "number" and (state == "C" or state == "c") then
            self.Database.completed[id] = state == "C" or nil
            self.Database.phaseChanged = true
            self.Database:ScheduleRefresh()
        end
    end
    if Nx.CuC then Nx.CuC.QHAskedGet = true end
    self.Database:RebuildGivers()
    self:ApplyAppearance()
    self:BuildOptions()
    local minimap=E.GetModule and E:GetModule("Minimap",true)
    if minimap and minimap.UpdateSettings and hooksecurefunc then
        hooksecurefunc(minimap,"UpdateSettings",function()
            if InCombatLockdown and InCombatLockdown() then return end
            local map=Nx.Map:GeM(1)
            MCR.Fixes:SyncMinimapHolder(map)
            if map and map.MMO1 and MCR.Fixes:IsFinite(map.MMFS) and map.MMZT~=nil then
                map.MMZC=true;map:MUE()
            end
            if MCR.MinimapDock then MCR.MinimapDock.dirty=true;MCR.MinimapDock:Tick(map) end
        end)
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
    if MCR.ready then
        MCR:ApplyAppearance(); MCR:BuildOptions()
        MCR:Print(MCR.version .. __m(" loaded. /mcr opens ElvUI options; /mcr status shows diagnostics."))
    end
end)
local plugin = LibStub and LibStub("LibElvUIPlugin-1.0", true)
if plugin then plugin:RegisterPlugin(MCR.name, function() MCR:BuildOptions() end) end
if E.RegisterCallback then
    E:RegisterCallback("MediaUpdate", function() if MCR.ready then MCR:ApplyAppearance() end end)
end
