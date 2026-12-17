-- Route only this addon's ElvUI pages through the optional owned adapter.
local function MortoizeSelectGroup(dialog, app, ...)
 local engine = ElvUI and ElvUI[1]
 if app == 'ElvUI' and engine and engine.Mortoize and type(engine.Mortoize.SelectOptionsPath) == 'function' and type(engine.MortoizeOpenOptions) == 'function' then
  return engine:MortoizeOpenOptions({...})
 end
 return dialog:SelectGroup(app, ...)
end
-- End owned options route adapter.
local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
-- Mortoize's Carbonite Revisited. Original Carbonite notices remain in Legacy/.
local addonName, private = ...
MortoizeCarboniteRevisited = private
private.name = addonName
private.title = "|cff76b8e7Mortoize's|r |cffd7b56dCarbonite Revisited|r"
private.version = "0.4.13-RC1"
private.databaseVersion = "Questie-335 9.9.4-335"
private.E = ElvUI and ElvUI[1]
private.blocked = IsAddOnLoaded("Carbonite") or not private.E
private.ready = false
private.questieSnapshotReady = false
private.stats = { boundQuests = 0, unmatchedObjectives = 0 }

--- Prints a message in the standard addon accent color.
function private:Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff1784d1MCR:|r " .. tostring(message))
end

--- Withdraw initialization before any native frame/event owner is started.
function private:FailInitialization(message)
    self.initializationError = self.initializationError or message
    self.ready = false
    self.blocked = true
    self.questieSnapshotReady = false
    self.pendingOptions, self.pendingOptionsPage = nil, nil
    self.pendingHelp, self.pendingHelpTopic = nil, nil
end

function private:ReportInitializationError()
    if not self.initializationError or self.initializationErrorReported then return end
    self.initializationErrorReported = true
    self:Print(__m(self.initializationError))
end

--- Opens the ElvUI configuration section or reports a load conflict.
function private:OpenOptions(page)
    if self.initializationError then self:ReportInitializationError(); return end
    if self.blocked then
        self:Print(__m("Disable the original Carbonite, enable ElvUI, then reload the UI."))
        return
    end
    if not self.ready then
        self:Print(__m("Initialization has not finished. Check the first Lua error."))
        return
    end
    if InCombatLockdown() then self.pendingOptions=true;self.pendingOptionsPage=page;return end
    -- ElvUI 6.09 loads its own AceConfig fork on demand. Resolve it again
    -- after opening; other addons' standard AceConfig has a separate registry.
    local dialog = self.E.Libs and self.E.Libs.AceConfigDialog
    if not dialog or not dialog.OpenFrames or not dialog.OpenFrames.ElvUI then
        self.E:MortoizeOpenOptions()
        dialog = self.E.Libs and self.E.Libs.AceConfigDialog
    end
    local registry = self.E.Libs and self.E.Libs.AceConfigRegistry
    if not dialog or not dialog.OpenFrames or not dialog.OpenFrames.ElvUI
        or not registry or not registry:GetOptionsTable("ElvUI") then return end
    if not self.E.Options.args.carboniteRevisited then self:BuildOptions() end
    local key=page and self.optionPages and self.optionPages[page]
    if type(key)=="table" then MortoizeSelectGroup(dialog, "ElvUI", "carboniteRevisited",unpack(key))
    elseif key then MortoizeSelectGroup(dialog, "ElvUI", "carboniteRevisited",key)
    else MortoizeSelectGroup(dialog, "ElvUI", "carboniteRevisited") end
end

--- Reports the actual embedded database and runtime state.
function private:PrintStatus()
    local count = 0
    if Nx and Nx.Que and Nx.Que.ITQ and not self.blocked then
        for id in pairs(Nx.Que.ITQ) do if id > 0 then count = count + 1 end end
    end
    self:Print(self.version .. "; " .. self.databaseVersion .. __m("; loaded quests: ") .. count
        .. __m("; ready: ") .. tostring(self.ready == true)
        .. __m("; server completion history: ") .. tostring(self.Database and self.Database.completionReady == true))
    local map=Nx and Nx.Map and Nx.Map.Map1 and Nx.Map:GeM(1)
    if map then
        self:Print(__m('Map: real=')..tostring(map.RMI)..__m('; view=')..tostring(map.MaI)..__m('; sample=')..tostring(map.MCRSampleMap)
            ..__m('; floor=')..tostring(map.MCRSampleFloor)..__m('; ready=')..tostring(map.MCRPositionReady)..__m('; issue=')..tostring(map.MCRPositionIssue or 'none'))
        if map.InI then
            self:Print(__m('Instance: native=')..tostring(GetMapInfo())..__m('; selected floor=')..tostring(GetCurrentMapDungeonLevel())
                ..__m('; artwork=')..tostring(map.IMI)..__m('; follow=')..tostring(map.CuO and map.CuO.NXPlyrFollow)
                ..__m('; auto zoom=')..tostring(map.LOp and map.LOp.NXAutoScaleOn))
        end
    end
    local social=self.SocialViews
    if social and social.root then
        self:Print(__m('Social: mode=')..tostring(social.mode)..__m('; last=')..tostring(social.lastPage)..__m('; tab=')..tostring(Nx.Soc.TaS1)..__m('; native visible=')..tostring(FriendsFrame:IsVisible())
            ..__m('; content visible=')..tostring(social.root:IsVisible())..__m('; layer=')..social.root:GetFrameStrata()..'/'..social.root:GetFrameLevel())
    end
    local dock=self.MinimapDock
    if dock and dock.frame then
        local icon=_G.MCR_NXMiniMapBut
        self:Print(__m('Launchers: enabled=')..tostring(dock.enabled)..__m('; visible=')..tostring(dock.frame:IsVisible())
            ..__m('; tray=')..tostring(dock.tray and dock.tray:IsVisible())..__m('; count=')..tostring(dock.visibleCount)..__m('; registered=')..#dock.ordered..__m('; Carbonite visible=')..tostring(icon and icon:IsVisible()))
        if dock.Value then
            self:Print(__m('Buttons: layout=')..dock:LayoutMode()..__m('; size=')..dock:Value('dockIconSize')..__m('; gap=')..dock:Value('dockGap')
                ..__m('; below Carbonite=')..dock:Value('dockTrayGap')..__m('; Carbonite size=')..dock:Value('dockMainSize'))
        end
    end
end

SLASH_MCR1 = "/mcr"
SlashCmdList.MCR = function(message)
    local command = (message or ""):match("^%s*(%S*)") or ""
    command = command:lower()
    if command == "status" then private:PrintStatus()
    elseif command == "help" then
        if private.OpenHelp then private:OpenHelp() else private:OpenOptions('Help') end
    elseif private.blocked then private:OpenOptions()
    elseif command == "route" and private.Travel then private.Travel:PrintRoute()
    elseif command == "farm" and private.Navigation then private.Navigation:FarmCommand(message)
    elseif command == "social" and private.SocialWindow then private.SocialWindow:Open()
    elseif (command=='guild' or command=='raid') and private.SocialWindow then private.SocialWindow:OpenPage(command)
    elseif command == "map" and Nx and Nx.Map then Nx:NXMapKeyTogNoneNormal()
    elseif command == "guide" and private.OpenGuide then private:OpenGuide()
    elseif (command=='spellbook' or command=='spells')and private.Spellbook then
        local sub=(message or ''):match('^%s*%S+%s+(%S+)')
        local book=private.Spellbook
        if sub=='status'then private:Print(__m('Spellbook: replacement=true; book=')..book.book..__m('; records=')..#book.records..__m('; results=')..#book.results..__m('; builds=')..(book.buildCount or 0)..__m('; dirty=')..tostring(book.dirty))
        elseif private.ready then book:Open(sub=='pet'and 'pet'or 'spell')end
    elseif (command=='favorites' or command=='favourites' or command=='fav') and private.FavoritesWindow then private.FavoritesWindow:Open()
    elseif command == "quests" and Nx and Nx.Que and Nx.Que.Lis then ShowUIPanel(QuestLogFrame)
    elseif command == "original" then private:OpenOptions()
    elseif command == "gather" then
        local sub=(message or ''):match('^%s*%S+%s+(%S+)')
        if private.ready and private.Gathering and (sub=='status' or sub=='refresh') then
            if sub=='refresh' then private.Gathering:Refresh() end
            private.Gathering:PrintStatus()
        else private:OpenOptions("Gathering") end
    elseif command == "buttons" then private:OpenOptions("Buttons")
    elseif command == "quest" and private.ready then
        local id=tonumber((message or ""):match("^%s*%S+%s+(%d+)"))
        if id then private.Database:PrintTargets(id) else private:Print(__m("Usage: /mcr quest <quest ID>")) end
    elseif command == "refresh" and private.ready then
        private.Database:RefreshLocations()
        if Nx.Que.Lis and Nx.Que.Lis.Upd then Nx.Que.Lis:Upd() end
    else private:OpenOptions() end
end

local eventFrame = CreateFrame("Frame")
private.eventFrame = eventFrame
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent('PLAYER_REGEN_ENABLED')
eventFrame:SetScript("OnEvent", function(_,event)
    if event=='PLAYER_REGEN_ENABLED' then
        if private.pendingHelp then local topic=private.pendingHelpTopic;private.pendingHelp=nil;private.pendingHelpTopic=nil;private:OpenHelp(topic)
        elseif private.pendingOptions then local page=private.pendingOptionsPage;private.pendingOptions=nil;private.pendingOptionsPage=nil;private:OpenOptions(page) end
        return
    end
    if private.initializationError then
        private:ReportInitializationError()
    elseif private.blocked then
        private:Print(__m("Original Carbonite is active or ElvUI is missing. Revisited has not started."))
    elseif IsAddOnLoaded("Questie-335") then
        private:Print(__m("Questie is also enabled. Disable it for testing; Revisited already embeds its database."))
    end
end)
