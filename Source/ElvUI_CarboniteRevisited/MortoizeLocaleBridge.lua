-- Original 3.3.5a locale and EC adapter. No collector locale mutation.
local ADDON,NS=...
local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"]
local A=MortoizeCarboniteRevisited
if not A then return end
L.legacySelection=function()return nil end
L.rootKey="carboniteRevisited";L.helpKey="help"
L.standalone=false
L.title="|cff76b8e7Mortoize's|r |cffd7b56dCarbonite Revisited|r"
A.DocumentationLocale=L
local function text(en,hu,language)return L:Text(en,hu,language)end
local function branch()return L:Language()=="huHU"and"hu"or"en"end
local function open(first,second)return L:OpenHelp(first==A and second or first)end
local legacyProfiles,legacyProfileKeys={},{}
L.prepareLegacy=function()
 local db=ElvDB
 for key,value in pairs(db and db.profileKeys or{})do legacyProfileKeys[key]=value end
 for key,profile in pairs(db and db.profiles or{})do
  local p=type(profile)=="table"and profile.carboniteRevisited
  if type(p)=="table"then legacyProfiles[key]=p.helpLanguage or p.favoritesLanguage or p.spellbook and p.spellbook.language end
 end
end
L.legacySelection=function()
 local key=(UnitName("player")or"").." - "..(GetRealmName()or"")
 return legacyProfiles[legacyProfileKeys[key]or"Default"]
end
L.legacyReady=function()return UnitName("player")~=nil end
A.Text=function(_,en,hu)return text(en,hu)end
if A.Favorites then A.Favorites.T=function(_,en,hu)return text(en,hu)end end
if A.Spellbook then A.Spellbook.Text=function(_,en,hu)return text(en,hu)end end
if A.SocialData then A.SocialData.RankText=function(_,en,hu)return text(en,hu)end end
A.OpenHelp=open
local function wrap(object,name)
 local old=object and object[name]
 if type(old)~="function"then return end
 object[name]=function(...)
  local function pack(...)return{n=select("#",...),...}end
  local result=pack(old(...));L:InstallOptions();return unpack(result,1,result.n)
 end
end
for _,name in ipairs({"InstallOptions","BuildOptions","InsertOptions","RebuildOptions","RegisterOptions"})do wrap(A,name)end
L:Start()
