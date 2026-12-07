local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local categories={
    {"H","Herbalism","INV_Misc_Flower_02"},{"M","Mining","INV_Ore_Copper_01"},
    {"F","Fishing pools","Trade_Fishing"},{"W","Fishing waters","INV_Fishingpole_02"},
    {"S","Skinning","INV_Misc_Pelt_Wolf_01"},{"D","Material drops","INV_Misc_Bag_10"},
    {"G","Gas clouds","INV_Gizmo_ZapThrottleGasCollector"},{"T","Treasure","INV_Misc_Chest_01"},
}
local defaults={builtin=true,mode="professions",observedOnly=false,skillFilter=false,allCreatures=false,fishingMode="nearest"}
for _,entry in ipairs(categories) do defaults["show"..entry[1]]=false end

function MCR:GatherSettings()
    local parent=self:Settings()
    local settings=parent.gathering or {}
    parent.gathering=settings
    if not settings.schema then
        for _,entry in ipairs(categories) do
            if settings["show"..entry[1]] then settings.mode="custom";break end
        end
        settings.schema=2
    end
    for key,value in pairs(defaults) do
        if settings[key]==nil then settings[key]=value end
    end
    return settings
end

function MCR:GatherOptions()
    local function set(key,value)
        self:GatherSettings()[key]=value
        self.Gathering:Refresh()
    end
    local function toggle(key,order,name,desc)
        return {type="toggle",name=name,desc=desc,order=order,width="double",
            get=function() return self:GatherSettings()[key] end,
            set=function(_,value) set(key,value) end}
    end
    local args={
        display={type="header",order=1,name=function() return __m("Map display") end},
        mode={type="select",order=2,name=function() return __m("Resources to show") end,width="double",
            values={professions="My professions",all="All resources",custom="Choose categories"},
            get=function() return self:GatherSettings().mode end,
            set=function(_,value) set("mode",value) end},
        filters={type="header",order=3,name=function() return __m("Sources and filters") end},
        builtin=toggle("builtin",4,__m("Built-in locations"),__m("Include Carbonite reference locations on the map.")),
        observedOnly=toggle("observedOnly",5,__m("My observations only"),__m("Show gathering locations you have personally confirmed on this realm.")),
        skillFilter=toggle("skillFilter",6,__m("Within my skill level"),__m("Show locations within your current gathering skill. For Skinning, use the highest creature level at that spawn.")),
        allCreatures=toggle("allCreatures",7,__m("Every creature spawn"),__m("Show individual Skinning and material-drop spawns in addition to possible spawn areas. Separate camps remain separate; areas do not guarantee a live spawn.")),
        fishingMode={type="select",order=8,width="full",name=function() return __m("Horgászcél / Fishing destination") end,
            values={nearest="Legközelebbi horgászhely / Nearest fishing spot",schools="Csak halraj / Schools only"},
            desc=function() return __m("/mcr farm <itemID> [nearest|schools]") end,
            get=function() return self:GatherSettings().fishingMode end,
            set=function(_,value) self:GatherSettings().fishingMode=value end},
        kinds={type="header",order=9,name=function() return __m("Resource categories") end},
    }
    for i,entry in ipairs(categories) do
        local kind=entry[1]
        local option=toggle("show"..kind,10+i,entry[2])
        option.disabled=function() return self:GatherSettings().mode~="custom" end
        option.get=function() return self.Gathering:Enabled(kind,self:GatherSettings()) and true or false end
        args["show"..kind]=option
    end
    args.guide={type="description",order=25,width="full",name=function() return __m("Choose categories to edit these switches. Fishing waters include mapped shorelines. Material drops mark creatures that drop crafting supplies. Herbs and ore selected individually in the Carbonite Guide can also appear.") end}
    return {type="group",name=function() return __m("Gathering") end,order=3,args=args}
end

-- The Guide and ElvUI edit the same profile switches. Native Herb and Ore
-- folders retain their individual resource choices alongside this folder.
local guide=Nx.Map.Gui
local gather=guide:FiF("Gather")
local folder={Nam="Resource categories",Tx="INV_Misc_Bag_10",MCRCategories=true}
for _,entry in ipairs(categories) do
    folder[#folder+1]={Nam=entry[2],Tx=entry[3],MCRGatherKind=entry[1]}
end
gather[#gather+1]=folder

local isSelected=guide.ISF2
function guide:ISF2(row)
    if row.MCRGatherKind then
        return MCR.Gathering:Enabled(row.MCRGatherKind,MCR:GatherSettings())
    end
    return isSelected(self,row)
end

local listEvent=guide.OLED
function guide:OLED(list,event,selected,checked,...)
    if event=="button" then
        local depth=#self.PaH
        local parent=self.PaH[list==self.Li2 and depth or math.max(1,depth-1)]
        local row=parent and parent[list:IGD(selected) or 0]
        if type(row)=="table" and (row.MCRCategories or row.MCRGatherKind) then
            local settings=MCR:GatherSettings()
            if settings.mode~="custom" then
                for _,entry in ipairs(categories) do
                    settings["show"..entry[1]]=MCR.Gathering:Enabled(entry[1],settings) and true or false
                end
                settings.mode="custom"
            end
            for _,entry in ipairs(categories) do
                if row.MCRCategories or row.MCRGatherKind==entry[1] then settings["show"..entry[1]]=checked and true or false end
            end
            MCR.Gathering:Refresh()
            MCR:RefreshConfig()
            return
        end
    end
    return listEvent(self,list,event,selected,checked,...)
end
