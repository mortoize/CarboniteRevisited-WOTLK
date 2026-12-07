local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizeCarboniteRevisited
if not M or M.blocked then return end
local S=M.Spellbook
local leases=setmetatable({},{__mode='k'});local owners=setmetatable({},{__mode='k'});local hooked=setmetatable({},{__mode='k'})
function S:SectionRelease(owner)
    local surface=owners[owner];if not surface then return end;owners[owner]=nil
    local lease=leases[surface];if not lease then return end
    lease.count=lease.count-1
    if lease.count==0 then leases[surface]=nil;surface:SetBackdropBorderColor(unpack(lease.color))end
end
function S:SectionAcquire(owner,surface)
    if not surface or not surface.GetBackdropBorderColor or not surface.SetBackdropBorderColor then return end
    if owners[owner]~=surface then
        self:SectionRelease(owner)
        leases[surface]=leases[surface]or {count=0,color={surface:GetBackdropBorderColor()}}
        leases[surface].count=leases[surface].count+1;owners[owner]=surface
    end
    if not hooked[surface]then
        hooked[surface]=true
        hooksecurefunc(surface,'SetBackdropBorderColor',function(f)
            local lease=leases[f]
            if lease and not lease.painting then
                lease.color={f:GetBackdropBorderColor()};lease.painting=true;f:SetBackdropBorderColor(215/255,181/255,109/255,1);lease.painting=nil
            end
        end)
    end
    local lease=leases[surface];lease.painting=true;surface:SetBackdropBorderColor(215/255,181/255,109/255,1);lease.painting=nil
end
function S:RegisterSections()
    local gui=M.E.Libs and M.E.Libs.AceGUI or LibStub and LibStub('AceGUI-3.0',true)
    if not gui or not gui.GetWidgetVersion or not gui.RegisterWidgetType or gui:GetWidgetVersion('MCRSpellbookSection')then return end
    gui:RegisterWidgetType('MCRSpellbookSection',function()
        local w=gui:Create('Label');w.type='MCRSpellbookSection'
        local release,parent=w.OnRelease,w.SetParent
        local function style()local p=w.parent;S:SectionAcquire(w,p and p.content and p.content:GetParent())end
        w.frame:EnableMouse(false);w.frame:HookScript('OnShow',style);w.frame:HookScript('OnHide',function()S:SectionRelease(w)end)
        w.SetParent=function(self,p)parent(self,p);style()end
        w.OnRelease=function(self)S:SectionRelease(self);if release then release(self)end end
        return w
    end,1)
end
function M:SpellbookOptions()
    S:RegisterSections()
    local function set(key,value)
        if InCombatLockdown()then return end
        S:Settings()[key]=value
        for _,model in ipairs(S.models or {S})do
            local W=model.window
            if W and W.root then if key=='language'then W.root:Hide()else W:Labels();W:Layout();model:Refresh()end end
        end
        M:RefreshConfig()
    end
    local function group(name,order,args)
        args.sectionBorder={type='description',name=' ',order=0,width='full',dialogControl='MCRSpellbookSection'}
        return {type='group',name='|cffd7b56d'..name..'|r',order=order,inline=true,args=args}
    end
    return {type='group',name=function() return __m('Spellbook') end,order=57,childGroups='tree',disabled=function()return InCombatLockdown()end,args={
        general=group('Általános / General',1,{
            open={type='execute',order=2,name=function() return __m('Megnyitás / Open') end,func=function()S:Open('spell')end},
            language={type='select',order=4,name=function() return __m('Felület nyelve / Interface language') end,values={hu='Magyar',en='English'},sorting={'hu','en'},get=function()return S:Settings().language or 'hu'end,set=function(_,v)set('language',v)end},
            combat={type='description',order=5,width='full',name=function() return __m('A saját Spellbook harcban is nyitható/zárható és Pet könyvre váltható. A rögzített oldal ikonjai használhatók; keresés, szűrés, lapozás és átméretezés harc után folytatható. / The replacement opens, closes and switches to the Pet book in combat. Prepared page icons remain usable; search/filter/paging/resize resume outside combat.') end},
        }),
        appearance=group('Megjelenés / Appearance',2,{
            compact={type='toggle',order=1,name=function() return __m('Kompakt, egyoszlopos lista / Compact single column') end,get=function()return S:Settings().compact==true end,set=function(_,v)S:Settings().width=nil;S:Settings().height=nil;set('compact',v)end},
            mover={type='execute',order=2,name=function() return __m('ElvUI mozgatók / ElvUI movers') end,func=function()M.SpellbookWindow:Create();M.E:ToggleMovers(true,'GENERAL')end},
            reset={type='execute',order=3,name=function() return __m('Alapméret / Default size') end,func=function()S:Settings().width=nil;S:Settings().height=nil;local W=M.SpellbookWindow;if W.root then W:Layout();S:Refresh()end end},
            theme={type='description',order=4,name=function() return __m('A profil saját ElvUI fontjait, médiáját és vezérlőit használja; arany szakaszok, kék kijelölés/fókusz, natív villogó kurzor. A fejléc húzható, a jobb alsó sarok méretezhető. / Uses profile fonts/media and native ElvUI controls, gold sections, blue selection/focus and the native caret. Drag the header or resize the lower right corner.') end},
        }),
        search=group('Keresés és listák / Search and lists',3,{
            remember={type='toggle',order=1,name=function() return __m('Kereső megjegyzése karakterenként / Remember search per character') end,get=function()return S:Settings().rememberSearch~=false end,set=function(_,v)set('rememberSearch',v)end},
            scope={type='select',order=2,name=function() return __m('Alap keresési hatókör / Default search scope') end,values={all='Minden kategória / All categories',category='Kijelölt kategória / Selected category'},get=function()return S:Settings().scope or 'all'end,set=function(_,v)set('scope',v)end},
            sort={type='select',order=3,name=function() return __m('Alap rendezés / Default order') end,values={native='Gyári / Native',name='Név / Name'},get=function()return S:Settings().sort or 'native'end,set=function(_,v)set('sort',v)end},
            rules={type='description',order=4,name=function() return __m('12 bejegyzés oldalanként. A keresés/rendezés/szűrés a teljes találathalmazon fut. Az Összes rank a gyári ShowAllSpellRanks beállítást követi. / 12 entries per page; search/sort/filter operate on all results. All ranks follows the native ShowAllSpellRanks preference.') end},
        }),
        help={type='execute',order=4,name=function() return __m('Súgó / Help') end,func=function()M:OpenHelp('spellbookSearch')end},
    }}
end
function M:SpellbookHelpTopics()
    return {
        {id='spellbookSearch',hu='Spellbook: megnyitás, keresés és szűrés',en='Spellbook: opening, search and filters',
            huText='MEGNYITÁS\nA megszokott Spellbook/Pet billentyű, a microbutton vagy /mcr spellbook nyitja a modult. Nincs új minimap ikon. Megnyitáskor a kereső nem kap automatikus fókuszt; Ctrl+F a nyitott ablak keresőjét fókuszálja. Enter csak befejezi a gépelést.\n\nKERESÉS ÉS LISTÁK\nNév, rank/alcím, kategória és ismert spellID kereshető, kis-/nagybetűtől függetlenül. A szóközzel elválasztott szavaknak együtt kell teljesülniük. A saját és pet könyv külön nézet. Alapból minden kategóriában keres; a Keresés gombbal a kijelölt kategóriára szűkíthető. A lista 12-es lapozású, a rendezés és szűrés a teljes halmazra hat. Nincs tooltip-szövegscan vagy jövőbeli spellek adatbázisa.\n\nSZŰRŐ\nA Szűrő külön sidekick. Típus és kategória, petnél autocast alapján szűr. A választógombok kattintással váltanak; Alkalmazás lépteti életbe a választást. Bezárás nem ment. Alaphelyzet törli a szűrést. A részletek és a szűrő ugyanazt a sidekick helyet használja.',
            enText='OPENING\nUse your normal Spellbook/Pet key, microbutton or /mcr spellbook. No additional minimap icon is created. Opening never captures typing focus. Ctrl+F focuses search inside the open window; Enter only ends typing.\n\nSEARCH AND LISTS\nSearch names, rank/subtext, category and verified spell IDs, case-insensitively. Space-separated words must all match. Player and pet books are separate. All categories are searched by default; the search scope button can limit results to the selected category. Pages contain 12 entries; sorting and filtering apply to the whole result set. There is no tooltip-text scan or unlearned-spell database.\n\nFILTER\nFilter opens a sidekick. Choose type/category and, for pets, autocast state. Click choice buttons to cycle values; Apply commits them. Closing does not apply. Reset clears the filter. Details and filters share one sidekick slot.'},
        {id='spellbookActions',hu='Spellbook: rank, action bar, chat és makró',en='Spellbook: ranks, action bars, chat and macros',
            huText='RANKOK\nAz Összes rank a kliens saját beállítása. Legmagasabb rank nézetben az alacsonyabb rankok rejtve maradnak; kifejezett alacsony-rank keresésnél látható gomb kapcsolhatja be őket. Warrior, Rogue és Pet esetén a vezérlő a gyári szabály szerint rejtett. A spellID, a spellbook-slot és a lista sorszáma külön fogalom.\n\nHASZNÁLAT\nAz ikon bal/jobb kattintása a saját könyvben használja a képességet. A névre kattintás csak a teljes natív tooltip részletezőjét nyitja. Az ikon az action barra húzható; a húzás elengedése nem castol. A passzív képesség olvasható és chatbe linkelhető.\n\nMÓDOSÍTÓK\nA tényleges CHATLINK, PICKUPACTION és SELFCAST beállítások érvényesek, ebben az elsőbbségi sorrendben. Nyitott MacroFrame esetén a natív kivétel szerint nem passzív spell neve és rankja kerül a szerkesztőbe. Chatben tradeskill link élvez elsőbbséget. A keresés vagy kijelölés soha nem castol és nem helyez spellt automatikusan az action barra.',
            enText='RANKS\nAll ranks is the client preference. Lower ranks stay hidden in highest-rank mode; a matching lower-rank search offers an explicit button to reveal them. Warrior, Rogue and Pet hide the control according to native rules. Spell ID, spellbook slot and result position are distinct.\n\nACTIONS\nLeft/right clicking a player-book icon uses the ability. Clicking its name only opens full native tooltip details. Drag icons to action bars; releasing a drag does not cast. Passive abilities remain readable and chat-linkable.\n\nMODIFIERS\nThe actual CHATLINK, PICKUPACTION and SELFCAST preferences apply in that precedence order. With MacroFrame open, the native exception inserts a non-passive spell name and rank. Tradeskill links take precedence in chat. Searching and selecting never casts or automatically populates action bars.'},
        {id='spellbookPetCombat',hu='Spellbook: Pet és harci nézet',en='Spellbook: pets and combat view',
            huText='PET\nA saját Spellbook és Pet könyv külön előkészített, 12-es műveleti készletet használ. A Pet fül jobb kattintásos autocastja és bal kattintásos használata a kliens védett útján fut. A jelzések a natív állapotot mutatják.\n\nHARC\nA saját felület harcban is megnyitható és bezárható a megszokott bindingokkal és microbuttonnal. A Spellbook/Pet fülek a megfelelő saját könyvre váltanak; gyári fallback nincs. A rögzített oldal ikonjai használhatók, az autocast és selfcast módosító is a secure kezelőben fut. Keresés, lapozás, szűrés, ranknézetváltás, húzás és átméretezés harc után folytatható. Harc végén csak a még nyitott nézet frissül; zárt ablak nem nyílik vissza.\n\nADATFRISSÍTÉS\nSpell/pet változáskor az előkészített adatok összevontan, harcon kívül frissülnek; nincs állandó idle driver. Harc közben újonnan tanult vagy lecserélt pet képességei harc után kerülnek a listába. A régi Gyári könyv gomb és visszaállítási opció megszűnt. /mcr spellbook és /mcr spellbook pet mindig a saját felületet kéri; status a modul állapotát írja. Mount/companion, Glyphs és Talent továbbra a saját gyári paneljében érhető el.',
            enText='PETS\nPlayer and Pet books use separate prepared sets of 12 action slots. Pet left click and right-click autocast use the client secure dispatcher; indicators follow native state.\n\nCOMBAT\nThe replacement opens and closes in combat through normal bindings and the microbutton. Spellbook/Pet tabs switch between replacement books; there is no stock-book fallback. Prepared page icons, autocast and selfcast remain usable through secure handlers. Search, paging, filters, rank-view changes, dragging and resizing resume outside combat. Combat end refreshes an already open view only; closed windows never reopen.\n\nDATA REFRESH\nSpell and pet changes coalesce into bounded preparation outside combat; there is no permanent idle driver. Newly learned abilities or a replacement pet update the prepared list after combat. Native-book and restore controls have been removed. /mcr spellbook and /mcr spellbook pet always request the replacement; status prints module state. Mounts/companions, Glyphs and Talents retain their own native panels.'},
    }
end
