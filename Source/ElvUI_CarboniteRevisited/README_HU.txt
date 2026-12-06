0.4.4-RC2.2 - MotD helyi bevitel megőrzése, 2026-12-05

A Social mezők natív szövegpufferét frissítés előtt beolvassuk. A később érkező
OnTextChanged esemény miatt a roster/layout nem írhatja vissza a korábbi szöveget
a gépelésre. A fókuszhoz rögzített guild/tag és eredeti szöveg megőrzi a piszkozat
célját és szerveres ütközésellenőrzését. Gépelés, Backspace, fókuszváltás és az
explicit mentés ugyanazt a helyi puffert használja; Escape/Cancel eldobja.

A javított MotD-bevitelt a futó 3.3.5a kliensben ellenőriztük: gépelés 109 -> 113,
Backspace -> 112, tagváltás után is megmaradó szöveg, Cancel -> eredeti 109.
Éles MotD-, note- vagy rangmódosítást nem küldtünk. A szerveres mentés/ACK ág
ellenőrzése offline modellben történt; éles mentést ez a próba nem igazol.

RC2.1-ről a SocialViews.lua cseréje és /reload elegendő a kódjavításhoz.
A teljes csomag verziójelölést is frissít. Mentéseket nem kell törölni.
Részletek: Development/SocialTyping_20261205/REPORT_HU.txt.

Korábbi kiadások:

0.4.4-RC2.1 - Social szöveg és menü megjelenítés, MotD-fókusz, 2026-12-05

A kliensben igazolt takarás javítása: a note és MotD inputok saját kitöltött
gyerek-backdropja rejtett; a fókuszkeret külön, kitöltés nélküli testvérframe.
A betöltött szöveget így nem takarja külön háttér. Kattintás explicit fókuszt ad,
a MotD ugyanazzal a natív guildjoggal szerkeszthető, OK/Enter után ACK-ra vár.

A rangválasztó teljes felülete ElvUI gomb, látható szöveggel és v jelöléssel.
A tényleges natív rangmenü UIParent alatt nyílik, a görgethető felületen kívül.
Tagváltás, jogvesztés és combat nem irányíthatja át a választást másik karakterre;
rangváltás továbbra is csak a külön Alkalmazás gombbal és visszaigazolással történik.

0.4.4-RC2-ről a SocialViews.lua cseréje és /reload elegendő a kódjavításhoz;
a teljes csomag a verziójelölést is frissíti. Személyes mentést ne törölj.
Nincs automatikus telepítés vagy guildírás. Offline próba és a korábbi RC2-n
felhasználó által igazolt diagnózis: Development/SocialRender_20261205/REPORT_HU.txt.

Korábbi kiadások:

0.4.4-RC2 - Social textbox és rangválasztó, 2026-12-05

A Social / Guild tagpanel rangválasztója a belső nyílgombbal együtt a megfelelő
rétegre kerül; a dropdown szövege és kattintható területe átméretezéskor is követi
a panelt. Szűk helyen a rangválasztó és az alkalmazás gomb külön sorba rendeződik.
A textbox és fókuszkerete a mezőn, illetve a görgethető tartalmon belül marad.
A natív kurzor, a kék fókusz és a mentetlen note-piszkozat megmarad.

A rangválasztás önmagában nem módosít guildrangot. A Célrang alkalmazása indítja
a korábbi jogosultságellenőrzött, lépésenként visszaigazolt promote/demote folyamatot.
A mentések, guildnote-írás, jogosultságok és a Guide-vendor adatok változatlanok.
0.4.4-RC1-ről /reload használható, régebbi verzióról teljes kliensrestart javasolt.
Offline ellenőrzés; az éles kliens nincs módosítva, natív egér/render próba szükséges.
Bizonyíték: Development/SocialControls_20261205/REPORT_HU.txt.

Korábbi kiadások:

0.4.4-RC1 - Guide mount- és petvendorok

0.4.4-RC1 - 2026-12-04

A Guide külön Mount vendor és Pet vendor kategóriája a teljes Vanilla + BC + WotLK kutatott kínálatát mutatja, a meglévő kattintásos / legközelebbi navigációval. 90 NPC a katalógusban, a speciális beszerzésekkel együtt; 61 mount- és 45 petkategóriás NPC, átfedéssel. Frakció- és kontinensszűrés, NPC/item/currency/reputáció keresés, lapozás és Requirements oszlop. Görgethető Vendor details: itemenkénti ár, reputáció, race/class, level/Riding/szakma, Champion/Crusader; event, készlet, phase és kontroll megjegyzések. A recept, RNG-tojás, TCG, legacy Brewfest és companion upgrade jelölt. Dalaran-emelet megőrzött; belső AV vendor csak az aktív BG-n belül navigálható.

Teljes kliensrestart szükséges az új TOC-fájlokhoz. Egyetlen addon-only ZIP: Mortoizes_Carbonite_Revisited_v0.4.4_RC1.zip. Offline ellenőrzés; nincs automatikus telepítés vagy WTF-írás, élő render-/realmellenőrzés még szükséges. Bizonyíték: Development/GuideVendors_20261204/Implementation/.

## 0.4.3-RC2 – Performance fixes, 2026-12-03

A GRM Quest-nézetének látható célpontjai közös Quest log-indexszel kérdezhetők le. Az elérhető Questek listája a tényleges prerequisite-/Quest-/karaktereseményekig cache-elt; az explicit navigáció mindig friss natív logot ellenőriz. A Social/rangművelet és a korábbi hover-/layout-javítás megmarad.

Offline Lua 5.1 ellenőrzés és élő klienspróba külön kezelendő. Ez a csomag nem telepít automatikusan és nem ír WTF-et. A régi kiadások alább történetiek.

## 0.4.3-RC1 — 2026-12-03

A Social / Guild tagpaneljén célrang választható. Csak az engedélyezett rangok jelennek meg; a promote/demote lépések egyenként, roster-visszaigazolás után folytatódnak. Stop, harc, jogvesztés, guild-/rangváltozás és timeout megállítja a műveletet. Nem ismétel meg vakon elküldött rangváltást.

A GRM Quest logja egy verziózott CharacterBridge-en keresztül olvassa az eredeti Quest-neveket és az ellenőrzött célpontokat. Navigáció kizárólag kifejezett kattintásra, a belépett karakter natív Quest logja / elérhető Questje alapján indul. Az elérhetőséghez lekért completed history szükséges. A WoW-nevek és a Quest / Spellbook fogalmak eredeti alakban maradnak.

A kiadás teljes kliensrestartot igényel az új TOC-modulokhoz. A csomag elkészítése nem telepíti az addont és nem módosítja a WTF-adatokat. Offline és élő kliensellenőrzés külön kezelendő.

ElvUI_CarboniteRevisited 0.4.2-RC2 — 2026-12-03

RC2 release coordination; runtime behavior remains the validated predecessor behavior.
RC2 package; native client verification is separate. Previous dated notes follow.

0.4.1-RC2 — Punk detection szüneteltetése PvE instance-ban

Dungeon- és raid-instance-on belül nincs Punk detection, támadómentés vagy támadóriasztás; az aktív észlelések törlődnek. Kilépés után az eredeti beállítás szerint működik tovább. A szabad világban a party/raid tagság önmagában nem tiltja. A mentett támadóhistory, a kézi punkjegyzetek és a beállítások megmaradnak. A sanctuary tesztkapcsoló nem oldja fel az instance-tiltást.

0.4.0-beta30 — teljes saját Spellbook, harcban is

A gyári Spellbook visszaváltás megszűnt. A megszokott Spellbook/Pet billentyű, microbutton és /mcr spellbook mindig a saját felületet használja. A saját ablak harcban is nyitható, bezárható és Pet könyvre váltható. Az előre bekötött oldal ikonjai, a selfcast és a pet autocast harcban is a kliens secure útján működnek. Keresés, lapozás, szűrés, ranknézetváltás, húzás és méretezés harc után folytatható. A Gyári könyv gomb és fallback opció megszűnt.

Két elkülönült 12-es készlet készül a player és a pet könyvhöz; egyszerre egy látszik. Adatváltozáskor összevont előkészítés, idle driver nélkül. Harc végén bezárt ablak nem nyílik vissza. Offline tesztelt béta; valódi kliensben a harci nyitás/cast/pet/taint/input/render még ellenőrizendő. Telepítés után indítsd újra a klienst. Egyetlen ZIP, kizárólag addonmappákkal; a mentések megmaradnak.

A beta29 megnyitáskor jelentkező AutoCastShine_OnLoad / name=nil hibája javítva: a gyári autocast sablon minden ikonhoz külön nevű keretet kap. Az eredeti 3.3.5 inicializálóval is ellenőrizve.

Korábbi kiadások (a beta29 gyári fallbackje megszűnt):

0.4.0-beta29 — kereshető Spellbook modul

A megszokott Spellbook/Pet billentyű és microbutton az új ElvUI böngészőt nyitja. /mcr spellbook, /mcr spellbook pet, /mcr spellbook native, /mcr spellbook status. Név/rank/kategória és pontos spellID keresés, 12-es lapozás, rendezés és szűrő sidekick. Az ikon használható/húzható, a név részletezőt nyit. EC Spellbook oldal és HU/EN súgó.

Harcban a gyári könyv marad elérhető a megszokott billentyűkkel. Az új ablak harc kezdetén bezáródik és nem nyílik vissza magától. Offline ellenőrzött béta; natív klienspróba szükséges. Telepítés után teljes kliensújraindítás kell az új TOC-fájlokhoz. Egyetlen ZIP, csak addonmappákkal; a mentések megmaradnak.

Korábbi kiadás:

0.4.0-beta28 — egyetlen, közvetlenül telepíthető ZIP

A ZIP gyökere: ElvUI_CarboniteRevisited, MCR_Items, MCR_Nodes. Mindhárom mappát közvetlenül az Interface/AddOns alá másold. Source/Development/Interface/AddOns burkolat és fejlesztői kísérő-ZIP nincs. Részletek: PACKAGING_HU.md.

Korábbi kiadások dokumentációja:

0.4.0-beta27 — tiszta játékbeli csomag

A ZIP az ElvUI_CarboniteRevisited, MCR_Items és MCR_Nodes addonmappát tartalmazza. A két MCR adatmodul megmarad, igény szerinti betöltésüket az eredeti engine-hívásokkal ellenőriztük. A runtime csak TOC/XML-fájlokat, Bindings.xml-t, asseteket, jelenlegi használati útmutatókat és licenceket tartalmaz. Történeti riportok és be nem töltött referenciaforrások a külön developer ZIP-ben. Részletek: PACKAGING_HU.md.

Korábbi kiadások és eredeti dokumentáció:

ElvUI_CarboniteRevisited 0.4.0-beta25 — 2026-11-30

A quest-provider és gather-display driver csak pending munkánál fut; a napló-/világ-/skill-események és minden saját gather-invalidálás felébresztik. Megmarad az earliest-due összevonás és a cache frissítése. Runtime-csomag három addonmappával; MCR_Transfer OptionalDeps és aktív transferbelépők megszüntetve, történeti forrás/mentés megőrzött. Fejlesztői anyag külön kísérő-ZIP-ben, eredeti licencek és referenciaforrások a runtime-ban is megmaradnak.
Részletek: AUDIT-CONTINUATION-HU.md. Korábbi kiadási leírások alább történetiek.

0.4.0-beta24 (2026-11-29): a natív Map minimapikon közvetlenül a Calendar alá került. Sorrend: nagy C alatt óra, majd Calendar, Map, Mail, Dungeon Finder, saját addonok és a többi ikon. A korábbi csoportsorrend/geometry/callback működés megmarad.

0.4.0-beta23 (2026-11-29): automatikus launcher-sorrend. Nagy Carbonite alatt külön óra; utána Calendar, Mail, Dungeon Finder, saját addonok és a többi ikon. Csoporton belüli mentett sorrend megmarad, rejtett jelző nem hagy rést; későn betöltött ikonok és profilváltás kezelve. Méret/térköz/pozíció/átlátszó háttér és kattintások megmaradnak. HU/EN Help frissítve. Offline ellenőrzött; élő klienspróba külön szükséges.

0.4.0-beta22 (2026-11-29): közös aktív textbox kezelés a teljes Carbonite UI-ban. Valódi fókuszra tartós kék keret és natív villogó kurzor; egysoros/többsoros mezők, viewport, EC input és csúszka, színválasztó, mozgató, régi keresők és felugrók. Blur/tiltás/hide/pool után eredeti keret, callback/mentési működés megmarad. Nincs új polling vagy inputfogó overlay. Részletes HU/EN Help; offline ellenőrzés, élő kurzor/kattintás próba még szükséges.

0.4.0-beta21 (2026-11-29): The Culling of Stratholme és natív instance-térképek követése javítva. A party/raid jelölők és a középre igazítás ugyanazt a szinteltolást használják, mint a kirajzolt lap. A fizikai szint elkülönül a kiválasztott szinttől; stabil kontextus félmásodperces ellenőrzéssel. Follow off, húzás és nyitott Blizzard-térkép megmarad; auto zoom off mellett is szintközépre igazít. Bővebb /mcr status és HU/EN súgó. Offline tesztelt, élő klienspróba szükséges.

0.4.0-beta20 – Social tabméretek és Guild Member sidekick (2026-11-28)

Minden alsó Social tab saját alapméretet és külön megjegyzett kézi méretet kap; a közös pozíció megmarad, a méretek karakterhelyiek. A kisebb képernyőre korlátozás nem írja felül a nagyobb kijelzőhöz elmentett méretet. Harc alatti halasztás és bezárási védelem megmarad.
A guildtag adatai, Whisper/Invite, Guild Note és Officer Note külön Member details sidekickben vannak: sorra kattintás vagy a Member details gomb nyitja. Több hely jut a listának. Member details, Guild Info, Guild Log és Filter ugyanazon oldalsó helyen egymást váltja, piszkozatvesztés vagy automatikus mentés nélkül. A Filter a teljes listára ható csatolt panel; Apply/Clear működés megmarad.
Részletes HU/EN súgó az EC Social fejezetében. Offline ellenőrzés; nincs élő telepítés, render- vagy FPS-próba. Mentési/függőségi nevek és Legacy/Engine.lua változatlanok.

0.4.0-beta19 – Egyszerűbb Favourites és Guild szövegmegjelenítés (2026-11-28)

Új Favourites felület: /mcr fav, látható Hozzáadás, gyűjteményválasztó, hely/útvonal/megjegyzés szerkesztő, manuális megállósorrend, explicit navigáció, oszloprendezés, teljes gyűjteményre érvényes keresés/szűrés és közös lapozó. Guide konkrét találat és térképi hely külön menthető. A Record nem gyűjt magától. Régi mappák/NXFav elemek megmaradnak; új leírás/útvonalnév kiegészítő metaadat. A legutóbbi módosítás visszavonható. EN/HU Favourites nyelv külön az EC-ben, a súgó nyelve külön marad.
Guild Log természetes magasságból tördel és görget; Guild Info háttere a viewporton, a szöveg külön mért scroll child. Programozott frissítés nem indít mentést. Teljes részletes HU/EN Favourites súgó az ElvUI konfigurációban.
Offline ellenőrzés, nincs élő telepítés vagy kliensrender/FPS-mérés. SavedVariables-nevek, függőségek és Legacy/Engine.lua változatlanok.

0.4.0-beta18 – Info Window kivezetés, egységes GRM megjelenés (2026-11-28)

Az Info Window 1–10 és a template-editor kivezetett: nincs menüpont, beállítás, HUD, időzítő vagy action-slot vizsgálat. A korábbi mentett sablonok változatlanul megmaradnak, de nem aktiválódnak. A Social Guild Info sidekick, a navigációs nyíl, a quest tracker és a Carbonite óra megmarad.
A felület a GRM közös stílusát használja: aktív ElvUI profilfontok és sötét panelek, natív fehér törzsszöveg, arany fejlécek, egérlevétel után is megmaradó kék kijelölés, finom váltakozó sorháttér, natív gombok és bezárójelek. Social/Guild/Raid, Info/Log/Filter sidekick, Guide, Favorites, Events, Combat Graph, questlista/részletek, menük és saját dialógusok átnézve. A minimapikonok fogadókerete átlátszó marad; class/item/állapotszínek és a térképi grafika megmaradnak.
A betöltött GRM UIStyle forrás csak olvasott designreferencia; új GRM-függőség nincs. A Legacy/Engine.lua, SavedVariables-nevek és a comm-protokoll változatlanok. Offline ellenőrzés; élő telepítés/renderpróba nem történt.

0.4.0-beta17 – Guild Info, Guild Log és Filter sidekick (2026-11-28)

Javítva az üres Guild Info hibafeltétele: a mező programozott OnTextChanged eseménye nem hozhat létre üres piszkozatot. Csak valódi gépelés módosítja a piszkozatot; a Guild Info megnyitása friss adatot kér, az új sor/OK/Cancel működés megmarad. Betöltés, válaszhiány és valóban üres szöveg külön jelzett, az átmeneti adathiány nem törli az ismert szöveget.
Új Guild Log gomb: saját sidekick, a játék szerverétől lekért guildeseményekkel. Újabbak elöl, lapozható és görgethető, Refresh, betöltési/üres/válaszhiány állapotok. Csak olvasható; nem gyűjt külön tartós guildadatbázist.
A Filter az aktuális lista ablakának oldalán nyílik, követi a főablakot és a rétegeit. A lista bezárása vagy kontextusváltása bezárja. A Guild Info, Log és Filter egymást váltja; váltás nem ment és nem dob el felhasználói piszkozatot. Harcban a Filter nyitása halasztott; már bezárt listához nem nyílik vissza.
A natív jogok, szövegkorlátok, ütközés- és szervervisszaigazolás-ellenőrzés, profil/SavedVariables és Legacy/Engine.lua változatlan. Offline ellenőrzés; élő telepítés/renderpróba nem történt.

0.4.0-beta16 – Guild és Social javítások (2026-11-28)

A bezárt Social ablakot a háttérben érkező Guild roster frissítés már nem nyitja vissza. Bezáráskor a korábbi halasztott nyitás és natív Guild timer is törlődik; a kézi megnyitás továbbra is működik.
A Guild Prev/Next, oldalméret és Filter gombok az ablak rétegszintjét követik. Offline névsoron is lapozható/szűrhető; a Status fejléc növekvő/csökkenő/eredeti rendezése működik.
A Guild MotD közvetlenül szerkeszthető, külön Edit nélkül: OK/Enter ment, Cancel/Escape elvet, legfeljebb 128 karakter. Gépelés vagy fókuszvesztés nem ment.
A Guild Info gomb a Social mellé csatolt külön sidekick ablakot nyit. A névsor és a note-ok közben láthatók. Minden guildtag olvashatja; CanEditGuildInfo joggal több sorban szerkeszthető, legfeljebb 500 karakter. Enter új sor, OK ment; Cancel/Escape elvet, X csak a sidekicket zárja. Szervervisszaigazolásra vár, ütközésnél nem ír felül. A Social bezárása ezt is bezárja; a szöveges piszkozat reloadig megmarad.
SavedVariables, függőségek és Legacy/Engine.lua megőrzött. Offline regressziók és csomagellenőrzés; élő render/secure próba és telepítés nem történt.

0.4.0-beta15 – indulási hiba javítása (2026-11-27)

A beta14 Gathering/Resources moduljában az első Guide-létrehozáskor hibás globális MCR hivatkozás szakította meg az indulást. A modul saját helyi M hivatkozását használjuk. A globális MCR nem része az addon publikus névterének, létrehozása nem szükséges.
A félbeszakadt indulás miatt jelentkező Win1/map/GOp/ITQ/UpO hibák ugyanebből következtek. Nincs szükség mentéstörlésre. A beta14 teljesítmény-, oszlopszűrés-, lapozás- és órajavításai megmaradnak.
A regresszió az eredeti beta14 ZIP-ből, globális MCR segédváltozó nélkül reprodukálja az első és mind az öt következményhibát; javítva az inicializálási út és az öt fogyasztóhívás végigér. A natív ADDON_LOADED/Map.Ope sorrend megmarad, a környező UI/map-létrehozás teszthatár. Élő login/render/secure próba külön szükséges.
Részletek a fejlesztői gyökér Development/StartupNamespace_20261127 könyvtárában. A játékba/WTF-be telepítés nem történt.

0.4.0-beta14 – oszlopszűrés, rendezés és panelterhelés javítása (2026-11-27)

A lapozók Filter gombja az adott nézet tényleges oszlopaihoz ad szűrőt: szöveg, számhatár, többválasztós érték, idő vagy zónaszint-tartomány. Például Quest Givers: Level; szolgáltatások: Zone/Position, LVL nélkül; Events: idő/darabszám; Guild: Class/Rank/Zone/Status. Apply alkalmazza, Clear filters alaphelyzetbe állítja. Az aktív ElvUI profil nézetenként tárolja. A fejléc bal kattintása növekvő, csökkenő, majd eredeti sorrendet vált; jobb kattintás a szűrőpanelt nyitja. Shift-fejléchúzás az örökölt oszlopméretezés. A szűrés és rendezés minden oldalt érint.

Változatlan hover alatt nincs ismételt skin/font/listaméretezés. Méret-, skála- és profilfont-változás továbbra is frissít. A kategóriaikon nem indít automatikus nearest keresést; a célpont sor/ikon és Navigate nearest/selected továbbra is navigál. A Guide megtartja a teljes találat- és checkbox-cache-t, lapozáskor csak egy oldalt formáz. Változatlan, questfeltételt nem érintő SPELLS_CHANGED nem építi újra a giverkatalógust.

Favorites rendezése/szűrése nézeti művelet: checkbox/szerkesztés/törlés az eredeti elemre hat. Questek és objective-jaik együtt maradnak; Guild note mentésnél a kiválasztott tag azonossága megmarad. Warehouse továbbra sincs a Carbonite-ban.

Az idő közvetlenül a nagy Carbonite gomb alatt látszik, a profil olvasható alapbetűméretével, az ikonsortól külön. Nem kicsinyül a minimapgombokkal és összecsukott tálcánál is megmarad; az eredeti Time Manager kattintás és láthatóság megmarad.

A részletes offline bizonyíték a fejlesztői gyökér Development/QueryFix_20261127 könyvtárában található. Az élő FPS/render/secure próba külön ellenőrzés; játék/WTF telepítés nem történt.

0.4.0-beta13 – lapozható böngészőlisták és kisebb Guide-terhelés (2026-11-27)

Alapból 25 sor/oldal, Prev / Next (keskeny listán < / >). Az oldalméretet a számos gomb váltja, illetve EC -> Carbonite Revisited -> Lists and paging -> Rows per page alatt 10/25/50/100 választható. Aktív ElvUI profilban mentődik. A keresés és rendezés a teljes listát érinti; Navigate nearest az összes szűrt találatból választ.
A Guide találatok és kategória/item mappák csak egy oldalnyi sort formáznak. A Quest Givers megnyitásakor nincs teljes halmazú útvonalköltség-számítás, az állandó nézet cache-t használ. Nagy nearest keresés frame-budgetelt, megszakítható, a korábbi cél a sikerig megmarad.
Közös natív lapozás a böngészőablakokban (Guide, Favorites, Events, quest/social listák), külön Guild névsor-lapozó stabil member/note azonossággal és cache-sel. A HUD, quest watch és raidcsoport-szerkesztő nem változik böngészőlistává. A többi örökölt lista logikai modellje megmarad; a lapozás nem jelenti az alapadatbázis eltávolítását a memóriából.
Offline összehasonlítás és tesztek: Development/Pagination_20261127/AUDIT_HU.md és FULL_AUDIT_HU.md. Élő CPU/render/taint próba külön; játék/WTF telepítés nincs.

Korábbi kiadási megjegyzések:

0.4.0-beta12 – felvehető questek és tényleges quest giverek (2026-11-27)

/mcr guide -> Quest Givers: Quest, Quest giver, Zone, Level egyszerre. Csak a karakter által felvehető, valós NPC/object helyhez kötött quest kerül ide. Teljesített és már felvett quest nem jelenik meg, teljesített repeatable sem. Hiányzó előfeltétel, kizáró quest és karakterkövetelmény szűrve. A szerveres completion history megérkezéséig várakozó állapot látszik.
Keresés quest/giver/zóna névre vagy pontos quest ID-ra. Sor/ikon, Navigate nearest és Navigate selected a valódi giverhez navigál; a személyes waypointok megmaradnak. Questlog, teljesítés, level, skill, spell, reputation és érintett bag-változás után frissül. Közvetlen navigáció előtt újraellenőrzi a felvehetőséget. A Show Completed Quest Givers (map only) csak térképi megjelenítést szabályoz, a lista ettől nem bővül teljesített questekkel.
A starter-nevek és koordináták külön entitásonként maradnak együtt; item drophely nem quest giver. Az adatbázishely nem bizonyít egyedi élő szerveres script/phase/NPC-állapotot. Offline tesztek és élő klienspróba külön kezelve; játék/WTF telepítés nincs.
Részletek: Development/QuestGivers_20261127/AUDIT_HU.md és FULL_AUDIT_HU.md.

Korábbi kiadási megjegyzések:

0.4.0-beta11 – teljes Guide Gather hierarchia és navigáció (2026-11-27)

A Gather összes alkategóriája a közös atlaszt használja: Herbalism, Mining, Fishing pools, Fishing waters, Skinning, Material drops, Gas clouds, Treasure. A Herb/Ore/Gas és a Resource categories nyolc ága is elérhető. Példa: Gather -> Herb -> Sungrass -> zóna -> Navigate nearest / Navigate selected. Kategóriaszinten is kereshető a legközelebbi hely.
A listában zónaösszesítők vannak; navigációkor minden jogosult pont és a teljes extra spawnfelhő részt vesz. Ritka/rich node külön marad. A nagy keresés több képkockára osztott és megszakítható; korábbi vagy más tulajdonoshoz tartozó célt nem töröl sikertelen keresés. A forrás/megfigyelés/skill szűrők érvényesek. A térképi kategóriaikonok továbbra is réteget kapcsolnak. Névvel ismert vízterülethez nincs kitalált koordináta.
Sungrass: a célzott próba mind a 418 jogosult adatbázispontból ellenőrzi a választást, valódi útvonallal és HUD-átadással. Élő spawn/renderer/taint külön klienspróba; játék/WTF telepítés nincs.
Részletek: Development/GatherGuide_20261127/AUDIT_HU.md és FULL_AUDIT_HU.md.

Korábbi kiadási megjegyzések:

0.4.0-beta10 – működő Guide célpontlista és navigáció (2026-11-27)

Guide: /mcr guide. A Barber/Auctioneer/Banker/Mailbox/Trainer és további service kategóriák tényleges, frakció és kontinens szerint szűrt NPC/célpontlistát adnak. A sor vagy ikon kattintása navigációt indít; Navigate nearest és Navigate selected külön gomb. Keresés névre/zónára. Ismeretlen adat, út vagy pozíció nem marad néma üres panel; a korábbi cél nem vész el. Más személyes/addonos waypoint megmarad.
Az ellenőrzés a valódi szállított Guide/NPC adatokból, listakattintással, tényleges owner-scoped waypointtal, útvonallal és HUD rajzolási átadással fut. Az offline frame/pixel és élő szerver határ külön marad. Warehouse továbbra is kivett funkció.
Részletek: Development/GuideNavigation_20261127/AUDIT_HU.md és FULL_AUDIT_HU.md. Játék/WTF telepítés nincs.

Korábbi kiadási megjegyzések:

0.4.0-beta9 – Warehouse kivétele, Guide és Combat Graph (2026-11-27)

A Warehouse funkció kikerült: nincs Carbonite menüpont, térképgomb, keybinding, konfiguráció vagy inventory/bank/mail/profession adatgyűjtés és tooltipkiegészítés. A régi mentések megmaradnak. A Warehouse szolgáltatást a külön fejlesztett GRM adja majd; Carbonite nem telepít vagy konfigurál GRM-et.
A térképi Riding szint és az Info HUD durability adata külön élő karakterkontextusból jön, Warehouse nélkül.
Guide: /mcr guide, a nagy C jobb gombos menüjében Show Map alatt Show Guide, továbbá a térkép Guide gombja és a meglévő Guide billentyű. Banker/Auctioneer/trainer/vendor kategória és navigáció megmarad.
Combat Graph: állandó cím, Total/DPS/Peak/Time, tengely/rács, adat nélküli állapotmagyarázat. Saját/pet damage-események, helyes critical mező, hosszú harcnál friss idősáv. A slider az időskálát állítja. A grafikon bezárása nem állítja le az eseményfelvételt. Ez a helyi utolsó harc/session grafikonja, nem teljes raidmeter.
Részletek: Development/WarehouseRemoval_20261127/FULL_AUDIT_HU.md és AUDIT_HU.md. Élő klienspróba külön szükséges; automatikus játék/WTF telepítés nincs.

Korábbi kiadási megjegyzések:

# Carbonite Revisited 0.4.0-beta8 — mozgatható gomb, örökölt UI és teljes audit

A /mcr buttons oldalon a Move buttons az ElvUI natív Carbonite buttons horgonyát nyitja. Húzd a kívánt helyre, majd az ElvUI Lock gombjával zárd le. A főgombbal az ikontálca is együtt mozog, pozíciója az ElvUI profilban mentődik. A Reset button position visszateszi jobb felülre; a méretet és térközt nem törli. Normál kattintás továbbra is map/menu/Guide; harcban mozgatás nincs. A képernyő bal/alsó részén a tálca a belső oldal felé nő.

A régi közös ablakok, listák, fejlécek, keresők és menük ElvUI stílust kaptak. A Warehouse, Guide, Favorites és Events külön elrendezése követi az ablakméretet. A Combat Graph és csúszkája is az egységes megjelenítést használja. Az Info HUD sormagassága és személyes tartalma megmarad.

A Help az EC beépített olvasóját nyitja, a főgombból az eszközök fejezetét. A 20 HU/EN fejezet kereshető. Javult a Graph XP/honor eseményolvasása és marker-statisztikája, a letiltott menücheckboxok kezelése és az aukciós egységár megjelenítési hookja. A régi fontméret-sorok a profil által kezelt állapotban nem látszanak aktívnak.

A teljes audit 19 örökölt csoportot, 244 natív sort, 252 descriptor-tábla rekordot és 1344 névvel ellátott függvényt sorol be. Az offline bizonyíték és a szükséges élő próba területenként külön szerepel a Development/LegacyAudit_20261127/FULL_AUDIT_HU.md jelentésben. Ez nem minden függvény minden kliensállapotának élő tesztje. Személyes adatok, protokoll, SavedVariables és a Legacy Engine bájtjai megmaradtak. A játékba nem történt automatikus telepítés.

--- Korábbi kiadási megjegyzések ---

# Carbonite Revisited 0.4.0-beta7 — Minimap buttons beállítóoldal

A /mcr buttons közvetlenül az ElvUI Carbonite Revisited / Minimap buttons oldalát nyitja. Külön csúszka állítja az Icon size, Gap between icons, Gap below Carbonite és Carbonite button size értéket. Itt található a Launcher layout és Launcher grid columns választó is. A beállítások harcon kívül azonnal megjelennek, az ElvUI profilban mentődnek.

Alapból 28 UI-egységes ikonok, nulla köztes rés, nulla főgomb alatti rés és 44-es Carbonite gomb. Kikerült a korábbi fix 34-es ikonlépés és a tálca pluszmargója. Az új lépésköz ikonméret + rés; a főgomb alatti távolság valódi, külön állítható érték. A Reset button layout visszaállítja a méreteket, távolságokat és a függőleges elrendezést; a gombok sorrendje és megjelenítési beállításai megmaradnak.

A háttér továbbra is átlátszó. A harcban módosított értékek harc után érvényesülnek. A profilváltás a méreteket és a tálca nyitott/csukott állapotát is frissíti. A /mcr status a beállított méretet és távolságokat is kiírja.

Az offline próba a natív ElvUI AceConfigDialog csúszkáit és eseménykezelőit futtatja, különböző eredeti gombméretekkel és a jelzett 18 látható / 23 regisztrált állapottal. Élő beta7 megjelenítési próba még szükséges. A játékba nem telepítettünk automatikusan; személyes mentést nem kell törölni.

--- Korábbi kiadási megjegyzések ---

# Carbonite Revisited 0.4.0-beta6 — olvasható vezérlők és választható ikonelrendezés

A gombfeliratok, oszlopfejlécek, kereső- és note-mezők az ElvUI profil alapbetűméretét használják, a névsorral egyezően. Nem a frissen létrehozott vezérlő apró vagy hiányzó induló fontméretéből számolunk. A címek és számlálók kis méretkülönbsége megmarad, a profilváltás és ismételt fontfrissítés is követett.

A nagy Carbonite gomb alatt alapból lefelé, egy oszlopban sorakoznak a minimapikonok. Az ElvUI Carbonite Revisited oldalának ElvUI csoportjában a Launcher layout választja a Vertical (down), Horizontal (left) vagy Grid módot. A Launcher grid columns csak a Grid oszlopszáma, alapértéke négy. A sorrend az első ikon alatt folytatódik, új oszlop balra, új sor lefelé nő. A képernyő szélén automatikus tördelés történik. A korábbi dockColumns érték megmarad a rácshoz; az új elrendezéskapcsoló hiányában a függőleges mód az alap.

A főgomb és az ikontálca mögött továbbra sincs saját fekete panelháttér. A + / - és Shift + bal kattintás nyitja/csukja a tálcát, az állapot megmarad. A közvetlen Guild/Officer Note és a Guild/Raid megnyitási kör beta5 javítása megmaradt.

Offline ellenőrzés készült az eredeti ElvUI FontTemplate és UpdateFontTemplates függvényekkel, valamint a valódi konfigurációs callbackekkel, képernyőméret- és combatváltással. Élő beta6 megjelenítési próba még szükséges. A csomag nem települt automatikusan a játékba; személyes mentést nem kell törölni.

--- Korábbi kiadási megjegyzések ---

# Carbonite Revisited 0.4.0-beta5 — Guild megnyitási kör és közvetlen note-szerkesztés

A saját Guild/Raid tabok leváltják az örökölt FriendsFrame OnClick útját. Amíg ezek az oldalak látszanak, a natív GuildStatus_Update helyett összevont adatfrissítés történik, így a natív Guild-frissítés nem nyitja újra a rejtett FriendsFrame-et. Az ElvUI későbbi skin-hookjaihoz a natív sorok érvényes indexe és ikonobjektuma megmarad.

A Guild Note és Officer Note azonnal szerkeszthető, külön Edit gomb nélkül. Az OK vagy Enter ment, a Cancel vagy Escape elveti a piszkozatot. Gépelés és fókuszvesztés nem ír a guildbe. A natív jogosultság-, identitás-, ütközés- és szervervisszaigazolás-ellenőrzés megmarad; a MotD továbbra is Edit / Save / Cancel műveletet használ.

A külön nagy Carbonite gomb és az összefogott minimapgombok mögött nincs saját fekete panelháttér. A tálca alapból nyitott, a + / - vagy Shift + bal kattintás választását megjegyzi. A látható ikonok tömör, alapból négyoszlopos elrendezése megmarad.

Az offline próba a beta4 csomaggal reprodukálja a natív megnyitási kört, és az eredeti FrameXML függvényekkel, valamint a későn telepített ElvUI Guild skinnel ellenőrzi a javítást. Élő kliensbeli próba még szükséges. Ez a csomag nem települt automatikusan a játékba; WTF/SavedVariables törlése nem szükséges.

--- Korábbi kiadási megjegyzések ---

# Carbonite Revisited 0.4.0-beta4 — saját Social tartalom és kompakt indítótálca

A Guild/Raid a Carbonite saját tartalomkeretében rajzolódik, a natív FriendsFrame elrejtésétől és tabvisszacsatolásától függetlenül. A belső vezérlők rétegsorrendje és hátterei külön rendezettek.

A nagy Carbonite gomb külön, a jobb felső sarokban található. Bal kattintás: térkép; jobb kattintás: natív menü; középső kattintás: Guide. A mellette lévő + / - vagy Shift + bal kattintás nyitja/csukja a tömör, alapból négyoszlopos ikontálcát. Rejtett és már nem telepített ikonok nem hagynak lyukakat. Induláskor csukott tálca, mindig külön főgomb.

Az eredeti Carbonite tab/egérút és az örökölt FrameXML OnClick/OnShow is offline ellenőrzött; valódi kliensbeli újrapróba szükséges. A csomag nem települt automatikusan az élő kliensbe. Személyes mentést nem kell törölni.

--- Korábbi kiadási megjegyzések ---

# Carbonite Revisited 0.4.0-beta3 — Social és minimap láthatóság

A saját Guild/Raid tartalom a natív FriendsFrame gyermekeként, annak aktuális rétege fölött jelenik meg. A későbbi rétegváltást is követi. Visszakerült a minimapgombokat láthatóvá tevő natív indulási lépés; a dokk a térkép bezárásakor is elérhető marad, és képernyőn belülre van korlátozva. A /mcr status kiírja a Social és a dokk tényleges láthatóságát is.

A beta2-vel a hibafeltételek offline reprodukálva; 28 új láthatósági ellenőrzés. A korábbi 885 célzott ellenőrzés is újrafutott. Élő beta3 újrapróba még szükséges; a kliensbe nem telepítettük automatikusan.

--- Korábbi kiadási megjegyzések ---

# Carbonite Revisited 0.4.0-beta2 — Social első megnyitás javítása

Javítva a SocialViews.lua groups=nil indulási hiba, amely a Guild és Raid nézet megnyitását is megszakította. A natív dropdown már létrehozáskor lekéri a csoportlistát; a nyolc üres csoport most a modell betöltésétől rendelkezésre áll. A beta1 hibáját az eredeti 3.3.5 dropdown-kóddal reprodukáltuk, a javítást 176 új startup-ellenőrzés vizsgálja. A korábbi funkciók és mentések megmaradnak. Élő kliensbeli újrapróba még szükséges.

--- Korábbi kiadási megjegyzések ---

# Carbonite Revisited 0.4.0-beta1 — Social, térképpozíció, minimapdokk

Új Guild és Raid nézet; egyszerre Rank és Zone; külön MotD/Public/Officer Note Edit/Save/Cancel; raid áthelyezés/csere. Stabil launcher dock, külön tényleges és böngészett térképkontextus, natív ElvUI megjelenés és 19 fejezetes kereshető HU/EN Help tree.

Használat: /mcr guild, /mcr raid, /mcr help. Részletek: ElvUI_CarboniteRevisited/SOCIAL_MAP_HU.md (illetve az addonmappában SOCIAL_MAP_HU.md). Személyes mentések és társmodulok megmaradnak. 709 célzott offline ellenőrzés; élő klienspróba és telepítés nem történt.

--- Korábbi kiadási megjegyzések ---

# Carbonite Revisited 0.3.20-beta3 – Horgászhelyek, dalarani átjárók és NPC-navigáció

A Gathering oldalon kiválasztható a „Legközelebbi horgászhely” vagy a „Csak halraj” mód. A /mcr farm 41809 a beállított módot használja. A /mcr farm 41809 nearest és a /mcr farm 41809 schools egy kereséshez vált módot. A /mcr farm stop a parancshoz tartozó célt állítja le. A Sewer Carp területneve The Underbelly.

Dalaran felszíne és az Underbelly között a nyíl a keleti vagy a nyugati csatornalépcsőhöz vezet. Az emeletváltás után az eredeti célhoz folytatja az utat. A nem azonosítható emeletet vagy hiányzó átjárót üzenet jelzi. Az addonfejlesztők hívási példái és a válaszmezők leírása a Developer/NAVIGATION_API_HU.md fájlban találhatók.

# Carbonite Revisited 0.3.20-beta2 – Indulási terhelés javítása

A beta1 a teljes, 9090 questet tartalmazó katalógus betöltésekor területgeometriát számolt. Ez hibásan az indulási útvonalra tette a teljes adatbázis feldolgozását. A beta2 csak az aktív questnaplóhoz kötött célok területeit alakítja át; a többi quest eredeti pontadata megmarad. A területképzés csak a valóban érintett sorokon dolgozik, és újrahasználja a szomszédirányokat. A farmréteg változatlan térképnézetnél nem rajzolja újra ugyanazokat a textúrákat.

Az új regressziós próba a kiadott beta1 teljes katalógusbetöltését reprodukálja Lua 5.1 alatt: 20 millió utasításnál 369 quest után állt meg. A beta2 mind a 9090 questet 6,8 millió utasítással, indulási területszámítás nélkül készíti elő. Az aktív quest területjelölését külön ellenőrzi. Ez offline bizonyíték; az élő kliens összeomlását nem reprodukáltuk. SavedVariables-t nem kell törölni.

# Carbonite Revisited 0.3.20-beta1 – Területalapú quest- és farmjelölés

TERÜLETEK ÉS PONTOK
A több ismert előfordulással rendelkező questmobok és gyűjtendő questcélok a Carbonite eredeti területjelölését használják. A cloth és más mobdrop, valamint a Skinning lelőhelyei különálló, lehetséges előfordulási foltokként jelennek meg. A külön táborok közötti üres részt nem színezzük ki. A foltok közelítő határok, nem felmért járható útvonalak vagy garantált élő spawnok; emeletet a kétdimenziós adatokból nem állapítunk meg.

Az Every creature spawn bekapcsolásával a farmterület mellé az egyedi pontokat is megkapod. A vendorok, trainerek, egyetlen pozíciós questcélok, növények, ércek és halrajok pontos helyjelölők maradnak. A horgászterületek korábbi nevei és igazolt partpontjai változatlanok.

A tárgyhoz kért farmútvonal ismert spawnhoz közelít, majd a kijelölt területre érkezést jelzi. A kijelölés és a cél megmarad; ha kilépsz a területről, az útvonal visszatér. A keresést indító felület leállítása vagy új célja csak a saját farmcélt érinti. A területre érkezés nem teljesít questet: annak haladását továbbra is a játék közli.

Offline Lua 5.1 ellenőrizve; élő WoW-próba és telepítés nem történt.

# Carbonite Revisited 0.3.19-beta3 – Farmjelölők frissítés utáni /reload esetén

A térképi farmjelölők és az adataik a beta1 óta betöltött fájlokba kerültek. A nyúzható lények, a horgászhelyek és a többi gyűjtőhely akkor is megjelenhet a kiválasztott szűrők szerint, ha a kliens frissítés után a korábbi fájllistával tölti újra a felületet.

A beta2 kiadással és a beta1 fájllistájával Lua 5.1 alatt reprodukáltuk a DrawFarmMap hibát. A beta3 térképét a beta1, a beta2 és a saját fájllistájával is ellenőriztük, a Skinning és Fishing megfigyelések rögzítésével együtt.

# Carbonite Revisited 0.3.19-beta2 – Gyűjtőhelyek a térképen

Az ElvUI → Mortoize’s Carbonite Revisited → Gathering panelen külön sorba került a megjelenítési mód, a forrásszűrők és a kategóriák. A Choose categories módban nyolc kategória kapcsolható:

- Herbalism és Mining
- Fishing pools és Fishing waters
- Skinning és Material drops
- Gas clouds és Treasure

A Carbonite térképen a Guide → Gather → Resource categories ugyanazt a profilbeállítást szerkeszti. Ha automatikus módból itt kézzel választasz, az eddig megjelenített többi kategóriát is megtartja. A My professions mód a karakter Fishing, Skinning, Mining, Herbalism és Engineering szakmáit olvassa.

A farmjelölő a lelőhely vagy a lény nevét és az ismert alapanyagok közül példákat mutat. A csak területként ismert fogások a tárgykeresőben területnévvel szerepelnek. Az Every creature spawn a közeli, azonos fajú lények közös jelölője helyett minden ismert előfordulást megmutat. A My observations only a realmen igazolt saját megfigyeléseket szűri. A sikeres Skinning és az azonosítatlan víztípusból származó igazolt fogás is rögzíthető.

Az offline ellenőrzés 47 273 térképi helyet vetett össze a tárgyazonosítós atlaszkeresővel. A kategóriaváltás, a forrás- és szakmaszűrés, a fogások rögzítése és a Guide szinkronja mellett az ElvUI 6.09 Flow elrendezését négy panelszélességen ellenőriztük. Az élő Warmane-próba még hátravan.

# Carbonite Revisited 0.3.19-beta1 – Farmhelyek tárgyazonosító alapján

A Carbonite választ célpontot a kért anyaghoz. A halrajokat, növényeket és érceket a megfelelő objektum zsákmánya, a nyúzható lényeket a nyúzási zsákmány, az egyéb alapanyagokat a mob zsákmánya kapcsolja az előfordulási helyhez. A forrás a rögzített AzerothCore-adatbázis és a 3.3.5-ös kliens terepe. Az atlasz a futó játékban csak a kért tárgy pontjait bontja ki.

A régi FarmAtlas:Navigate hívás mód nélkül elsőként a kiválasztott hal elérhető halraját keresi, majd az adott fajt adó vízpartokat vizsgálja. A Glacial Salmon fogható Grizzly Hillsben. A Sewer Carp horgászterülete The Underbelly, ahol az atlasz területnevet ad vissza. A partpontok a terepből származó lehetséges horgászhelyek. A készlet és az aktuális halraj a szervertől függ.

Az atlasz 533 tárgyhoz ad helyet vagy területet. Ebből 208 tárgy horgászattal is megszerezhető. A 218 horgászterülethez 1 155 partpont tartozik. 80 tárgynál egyelőre csak a terület ismert. A farmútvonal az addontól kapott tulajdonosazonosítóhoz tartozik. Egy új cél vagy a leállítás megőrzi a játékos többi útvonalpontját.

A forrás és az újragenerálás leírása a Development/FarmAtlas könyvtárban található. Az AzerothCore-adatok forráskódja és licencszövege a csomag Database könyvtárából követhető.

# Carbonite 0.3.18-beta1 – épületbejárat és beltéri megközelítés

A Cooking útvonalak 67 receptárusa és trainere közelében a nyíl járható átjárókat, ajtókat és lépcsőket követ az NPC felé húzott egyenes helyett. A kontinensközi utazás megmarad: Dalaran → Stormwind portál → utca → Kendor Kabonka emeleti helye.

Forrás: AzerothCore kliensadat v20, https://github.com/wowgaming/client-data/releases/tag/v20.0 ; az NPC-adatok és az offline Detour segédprogram forrása a4b1f8a040fa82782b34578bc37293f215d0e908. A játékban kizárólag generált adatok és saját Lua-kód futnak, mozgásautomatizálás nélkül. A referencia ZIP-ből csak a szükséges tagokat olvastuk HTTP Range kérésekkel és CRC-ellenőrzéssel. Input SHA256: IndoorRouting/BUILD_RESULTS.json.

A builder az NPC ismert XYZ helyét négy yardon belüli járható felülethez illeszti. Körülötte vízszintesen ±120, függőlegesen ±70 yardos régiót vesz. Közös polygonélekből készül a köztes pontsor. 1,5 yardnál nagyobb függőleges tile-illesztési hibát nem használ rövidítésnek. A ciklusmentes útvonalak offline készülnek; játék közben nincs teljes gráfkeresés minden tickben. Csak az aktív cél geometriája bomlik ki. Az összes beépített adat mintegy 9,4 MB szöveg.

Kendor próbája az utcai (-8620, 400, kb. 103) pontból több átjárón át az emeleti (-8606.15, 376.913, 110.28) NPC-hez vezet. A személyes célpont eredeti adatai megmaradnak, a HUD külön köztes pontokat kap, és minden követési tickben továbbléphet. Az emeleti cél nem teljesülhet a lépcső kihagyásával. Auctions alatt a megfelelő NPC megszólítása vagy a kézi Stop változatlanul lezárja a saját navigációt.

## Korlátok

Ez a 67 Cooking-forrás helyi megközelítésének lefedettsége, nem minden épület teljes térképe. A régión kívül a hagyományos utazás működik. A 3.3.5 térképi XY adata nem ad biztos magasságot: ha induláskor több járható szint vetül ugyanoda, a modul jelzi a bizonytalanságot. Ilyenkor az utcáról, a bejárat előtt indítsd a követést. A már megkezdett út átjárósorrendje megtartja a szintet. Az IsOutdoors önmagában sem azonosít egymás fölötti városi platformokat. Ha a referencia nem ad összefüggő járható utat, nincs falon át mutató helyettesítő nyíl. Warmane eltérő geometriája/fázisa és az élő HUD még ellenőrizendő.

## Ellenőrzés

67/67 forrás-adatkészlet, 44 Lua 5.1 viselkedési ellenőrzés, 71 359 átjáró geometriai ellenőrzése: PASS. Kendor ajtó/lépcső, szinttévesztés, érkezésvédelem, célváltás, kikapcsolás, kontinensközi út beltéri átadása. A meglévő utazási/térképi/konfigurációs regressziók eredményei a kiadási auditban vannak. Élő klienspróba és automatikus telepítés nem történt.


--- Korábbi kiadások ---
# Carbonite 0.3.17-beta1 – útvonaltervezés, 2026-11-19

A 0.3.16 kiadáson reprodukált hibák: Dalaranból Stormwindbe a célpont maradt az egyetlen nyíl, a portál kimaradt; a taxi térkép NONE állomásait is ismertnek mentette. A félbeszakadt travel_0317 munka átvétele után a javítás a kanonikus Source fában készült el.

Az új Travel.lua irányított gráfban keresi az ismert összeköttetéseket. A beépített Nx.ZoC / Nx.FlC / NPC rekordokra és a karakter taxiablakban megfigyelt állomásaira támaszkodik. Portálok, hajók, zeppelinek, villamos, gyalogos határátlépések és taxi kapcsolatok; frakció, irány, Dark Portal szintkapu, Cold Weather Flying és Dalaran kristályquest feltételei. Dalaranból felszálláshoz Krasus’ Landing. A Wintergrasp tulajdonlás és Quel’Danas szerverállapot nem igazolt, ezért ezek feltételes portáljai kimaradnak.

A HUD a következő átkeléshez vezet, zónaváltáskor/leszálláskor azonnal újratervez. A célpontok és a gyűjtőpontsor eredeti adatai megmaradnak. Másik térkép azonos világkoordinátája nem teljesítheti a célt. /mcr route kiírja az átszállásokat. A Map / Use travel routing kapcsoló megmarad. A személyes MCRCharacterData.MCRFlights tárolja a megerősített állomásokat; a korábbi Taxi flag nem igazol elérhetőséget. Frissítés után nyisd meg a repülőmester térképét. Nincs SavedVariables-törlés vagy profilimport.

Travel:Estimate olvasó API: becsült költség vagy nil, ha nincs ismert kapcsolat. Egy forráspontból több kereskedő összehasonlításához újrahasznosított keresés. Carbonite Guide és Auctions 0.2.0-beta38 ezt használja. A személyes célok és készlet nem módosulnak a kereséstől.

A költségek tervezési becslések: portál 8 s, hajó 170 s, zeppelin 165 s, villamos 100 s; taxinál beépített/mért idő, hiányában geometriai becslés. Nem valós menetrend, nem akadályokat követő úthálózat, és nem garantált leggyorsabb tényleges út. Új mágusportált, hearthstone-t és ismeretlen feltételes átjárót nem feltételez. Zónán belül továbbra is egyenes iránymutatás.

Ellenőrzés: 17 célzott Lua 5.1 eset, köztük a két régi hiba reprodukciója, Alliance/Horde, két egymást követő hajó, hibás/visszafelé nem létező portál, ismert/ismeretlen taxi, felszállás/leszállás, gyűjtőpontsor megőrzése, hibás koordináta és a valódi Auctions adapter kontinensközi választása. 22 térképi regresszió és négy Carbonite hotfix suite. További eredmények: RESULTS.json. Élő klienspróba és automatikus telepítés nem történt.

Játékbeli próba: Dalaran → Kendor Kabonka (Stormwind); Stormwind → Azuremyst két hajóval; Horde Dalaran → Orgrimmar; ismert taxi megnyitása után Icecrown → Dalaran → főváros. Átkelés/leszállás után ellenőrizd a HUD következő pontját. Auctions Szakmaútmutató → recept → Go To legközelebbi: másik kontinens célpontja is választható, ha van ismert út.


--- Korábbi kiadások ---
0.3.16-beta1 – Ritkább térképfrissítés, városi és raidemeleti fókusz, emeletfüggő yardok.

0.3.15-beta1 – A belső profilozás, a térképi CPU- és memóriamérés és a kényszerített Lua szemétgyűjtés kikerült.

# Carbonite 0.3.14-beta1 — social fejléc és resize grip

SOCIAL FEJLÉCEK ÉS ÁTMÉRETEZŐFÜL
A Friends/Ignore/Pending belső fülek külön felső sorba kerülnek; a státuszvezérlő és a lista ez alatt marad. A guild offline-kapcsolója balra, a nézetváltó nyila és felirata külön jobb oldali helyre kerül. Az oszlopcímek és a sorok szövege azonos bal oldali horgonyhoz igazodik. Az örökölt ButtonText- és belső tabhorgonyok is újrarendeződnek, nem csak a külső gombkeretek.

Átméretezéshez húzd a jól látható jobb alsó fogantyút bal egérgombbal. Az elengedett méret a natív NxSocial elrendezésbe mentődik; a normál keret és címsor továbbra is használható. Zárolt ablaknál a húzófül sem módosít méretet. Harc alatt nem indít protected átméretezést, a folyamatban lévő méretezés lezárása szükség esetén harc után történik. A fogantyú egyetlen újrahasznált példány, nem keletkezik minden megnyitáskor új.

A pozíciót és az egyedi méretet a frissítés nem nullázza. A natív social ablak visszaadásakor az eredeti belső horgonyok és a szövegek igazítása is visszaáll. Frissítéshez nem kell mentést törölni. /mcr social nyitja az ablakot.

## English

SOCIAL HEADERS AND RESIZE GRIP
Friends/Ignore/Pending tabs occupy their own top row, with status controls and list content below. Guild offline controls sit on the left; the view-switch arrow and label have a separate right-hand area. Column-header text and data text share their left edges. Inherited ButtonText and inner-tab anchors are repositioned along with their outer frames.

Drag the visible bottom-right grip with the left mouse button to resize. Releasing stores dimensions in the native NxSocial layout; border/title-bar interactions remain available. A locked window cannot be resized with the grip. Protected resizing cannot start in combat; finishing an existing drag can be deferred until combat ends. A single grip is reused across openings.

Existing position and custom dimensions are retained. Releasing the native social window restores original inner anchors and text alignment. Keep personal saved settings when updating. /mcr social opens the window.

A 0.3.13 ZIP-en reprodukált guild-label és Friends-tab/lista ütközés külön regressziója 146 ellenőrzést végez kilenc méreten, örökölt horgonykoordináták feloldásával. A grip 11 külön ellenőrzése sikeres. Ezek offline UI-modellek, nem új kliensscreenshot vagy élő renderpróba.

--- Korábbi kiadások ---
# Carbonite 0.3.13-beta1 — kitöltő social panelek

SOCIAL BELSŐ PANELEK: A TELJES HELY HASZNÁLATA
A külső ablak átméretezését a Friends, Who, Guild, Chat és Raid tartalma is követi. Nem a betűket vagy a teljes Blizzard felületet nagyítjuk: a panel szélessége/magassága, az oszlopok, a scrollterület és a gombok horgonyai változnak.

A Guild és Who listák több függőleges hely esetén több sort mutatnak, legfeljebb 50-et; a görgetés natív marad. A guild játékosnézet és guild státusznézet külön sorpoolt használ. A Friends dinamikus listája a kliens saját mechanikáját használja, legfeljebb 64 újrahasznált sorhelyig. Az Ignore és Channel listák is a rendelkezésre álló területhez igazodnak. A gombok eredeti műveletei és jogosultságai megmaradnak.

A Raid oldalon a nyolc csoport két- vagy négyoszlopos rácsba rendeződik az ablak arányai szerint. A meglévő 40 játékosgomb a saját natív slotját követi; a drag/drop és a raidparancsok működése nem cserélődik le. Harc alatt nincs protected geometria-átrendezés, a frissítés harc után történik. Később betöltődő Blizzard_RaidUI esetén is felkerülnek a szükséges geometriahookok.

A natív ablak visszaadásakor az eredeti méretek, horgonyok, sorhatárok és scrollállapot visszaállnak; a bővített sorok rejtve maradnak a későbbi újrahasználatig. A karakter saját NxSocial méretét/pozícióját nem reseteljük, a meglévő RUIS Carbonite positions adapter továbbra is használható. Megnyitás /mcr social; a külső keret húzásával minden belső oldal elrendezése frissül.

## English

SOCIAL CONTENT: USING THE AVAILABLE SPACE
Friends, Who, Guild, Chat and Raid content follows the outer window size. This resizes the actual panels, columns, scroll viewports and control anchors; it does not enlarge the fonts or scale the entire Blizzard UI.

Guild and Who show more rows when vertical space permits, capped at 50, using native scrolling. Guild player/status views retain separate row parents and pools. Friends uses the client's dynamic-list mechanism with at most 64 reusable row slots. Ignore and Channel layouts adapt too. Existing button actions and permissions are retained.

Raid arranges all eight groups into a two- or four-column grid according to the available aspect ratio. The original 40 member buttons follow their native slots; drag/drop and raid actions are retained. Protected geometry is deferred during combat. Load-on-demand Blizzard_RaidUI receives layout hooks when available.

Releasing the native window restores original dimensions, anchors, row limits and dynamic-scroll state; additional rows stay hidden for reuse. The character's NxSocial size/position is retained and the existing RUIS Carbonite positions adapter remains usable. Open /mcr social and resize the outer border to reflow the inner pages.

Ellenőrzés: a 3.3.5 natív GuildStatus_Update, WhoList_Update és DynamicScrollFrame függvényekkel, az eredeti XML template-nevek alapján. Kilenc méretváltozat / öt natív fül; geometria, listafeltöltés, eredeti állapot visszaadása és pool-újrahasználat. Élő kliensrender még nem történt.

--- Korábbi kiadások ---
# Carbonite 0.3.12-beta1 — Enhanced Social ablak

ENHANCED SOCIAL: MOZGATHATÓ KÜLÖN ABLAK
A /mcr social közvetlenül megnyitja az enhanced social ablakot. A funkcióhoz a Social and sharing oldalon a Use enhanced social window legyen bekapcsolva; ennek kezdeti kapcsolása továbbra is reloadot kér. A Social window / Közösségi ablak csoportban Open és megerősítést kérő Reset window layout gomb is van.

Mozgatás: fogd meg a felső címsort. Átméretezés: húzd az ablak szélét vagy sarkát. A normál kiinduló méret 740×580 UI-egység; szokásos képernyőn a minimum 560×520, kisebb UI-területen ehhez igazodva csökken. A képernyőhatárhoz igazítás segít elkerülni az eltűnt ablakot. A natív ablakmenü zárolását fel kell oldani, ha nem tudod húzni. Harc alatt a mozgatás/átméretezés tiltott, a kért megnyitás vagy visszacsatolás harc után történik.

A Pals/Punks listák oszlopai követik az ablak szélességét. A Friends/Who/Guild/Chat/Raid oldalak a kliens eredeti social felületét használják: a rögzített méretű panel aránytartóan fér be, automatikus felnagyítás nélkül. A belső duplikált X elrejtődik, a külső X és az Esc az ablakot zárja. A natív Friends ablak visszaadásakor az eredeti skála, horgonyok és close gomb visszaállnak.

Az egyedileg mentett méret és pozíció megmarad. Csak a felismerhető régi félképernyős alapméret kap egyszeri kompakt méretet; a pozíciója is megmarad. A Reset kifejezetten ezt az egy ablakot állítja középre és alapméretre, más térképet vagy quest/támadóhistoryt nem töröl. RUIS Carbonite positions modullal a NxSocial elrendezés továbbra is átvihető; ha a követőn visszaugrik a méret, az etalonon állítsd be és készíts új /ruis capture mentést.

## English

ENHANCED SOCIAL: A MOVABLE STANDALONE WINDOW
/mcr social opens enhanced social directly. Enable Use enhanced social window under Social and sharing first; changing that initialization toggle still requires a reload. The Social window group also provides Open and a confirmed Reset window layout action.

Drag the title bar to move; drag an edge or corner to resize. The normal default is 740 by 580 UI units, with a 560 by 520 minimum on ordinary screens; bounds adapt to smaller UI canvases. Screen clamping helps keep the window reachable. Unlock the native window menu if dragging is disabled. Moving/resizing is blocked in combat, and requested opening/reparenting is deferred until combat ends.

Pals/Punks columns follow the window width. Friends/Who/Guild/Chat/Raid reuse the original client social pane: it fits proportionally without automatic enlargement. The duplicate inner X is hidden; the outer X and Escape close the standalone window. Releasing the native Friends frame restores its original scale, anchors and close button.

Custom size and placement are retained. Only the recognizable legacy half-screen default receives a one-time compact size, retaining its location. Reset explicitly centers and resets this window only; other maps and personal quest/attacker history are preserved. The RUIS Carbonite positions module can still transfer NxSocial geometry; if a follower size keeps reverting, adjust and capture it on the configured source.

Offline: 353 geometria/állapot ellenőrzés, 27 méretváltozat, régi natív túlméretezés reprodukciója, valódi Nx.Win Adj/Att/ILD/RLD és RUIS adapter. Élő kliensrender még nem történt.

--- Korábbi kiadások ---
# Carbonite 0.3.11-beta1 — karakterelrendezés importja

KARAKTERELRENDEZÉS ÉS ROLEUISYNC
A Tools and maintenance / Eszközök és karbantartás oldalon a Source character listából realm.karakter szerint válassz forrást, majd Import window layout. A megerősítés után reload történik. Ez ablak-, lista- és eszköztárelrendezést másol külön táblákba; quest, taxi, node, social és támadóhistory nem kerül át. Későbbi mozgatás nem módosítja a forráskarakter mentését.

RUIS-követőnél a kézi Carbonite importot a következő RUIS alkalmazás felülírhatja. Tartós etalonhoz a közös forrás karakteren/talenten készíts mentést. A Carbonite positions és Carbonite Revisited settings modul COMMON módban a common source etalonját használja. Hiányzó snapshot esetén a státusz most megnevezi a hiányzó modult; nem állít teljes visszaállítást. A punk kapcsolók, limit, TTL, figyelmeztetés és HUD-méret is átvihető. A valódi támadólista és személyes történet helyi marad.

Mortoize → Khamadore tank példa: Mortoize 1. talentjén a RUIS áttekintésében oldd fel a Tank/DPS etalont. A /ruis wa save all az ÖSSZES WA geometriáját menti és publikálja; az előző csoportkijelölést nem törli. Ez explicit master-művelet, nem automatikus mentés, és zárolt etalonnál megáll. Ezután /ruis capture menti a többi modult, köztük a Carbonite-ot. /reload vagy kijelentkezés írja lemezre. Khamadore tank talentjén /ruis apply, majd ha kéri, /reload. A WA triggerek, scriptek és load szabályok nem változnak. Új import eltérő UID-jaihoz a külön /ruis wa restore használható, a szigorú automatikus UID-egyezés megmarad.

--- Korábbi kiadások ---
# Carbonite 0.3.10-beta1 — súgófejezetek sorrendje

Az ElvUI-fork Dropdown vezérlője explicit sorting lista nélkül nem a cím elé írt fejezetszámot tekinti kötelező rendezésnek. A korábbi súgó számozta a címeket, de nem adta át a sorrendet a vezérlőnek.

Javítás: a chapter select sorting callbackje ugyanabból a topics tömbből készíti az azonosítók rendezett listáját, amelyből a számozott címek származnak. Mindkét nyelven a kézikönyv 01–15 sorrendje érvényes. A kiválasztott fejezet azonosítója és a nyelv megmarad.

Ellenőrzés: az ElvUI helyi AceConfigDialog forrása a sorting értéket közvetlenül a Dropdown:SetList második paramétereként adja át. A regresszió mind a 15 azonosítót és a hozzá tartozó sorszámot összeveti a kézikönyv sorrendjével magyarul és angolul. A négy Carbonite suite és a punk/presentation tesztek sikeresek. Élő kliensbeli renderelés nem történt.

Telepítés: bezárt játék mellett a ZIP addonmappáját másold az Interface/AddOns alá, az azonos mappát felülírva. A személyes mentéseket őrizd meg. Elérés: /mcr help.

--- Korábbi kiadási megjegyzések ---
# Carbonite 0.3.9-beta1 — látható súgóvezérlők és alcímek

A 0.3.8 fejezetfájában a nyelvváltó csak a szülőoldalhoz tartozott, a kiválasztott fejezet már nem rajzolta ki. A korábbi teszt a nyelvi callbackot és az útvonalat ellenőrizte, a vezérlő látható helyét nem. A teljes fejezetszöveg egyetlen description widget volt, ezért a szöveges alcímek sem valódi UI-fejlécként jelentek meg.

Javítás: egyetlen olvasóoldal, legfelül Nyelv / Language és Fejezet / Chapter legördülő választóval; mindkettő ugyanabban a csoportban marad a szöveggel. Alatta fejezetcím, külön header típusú alcímek és teljes szélességű bekezdések. A 15 fejezet tartalma megmarad. Fejezetváltás és nyelvváltás nem navigál el a vezérlőktől, a kiválasztott fejezetet megőrzi. Nincs a nyelvváltót elrejtő tree-gyerekcsoport.

Ellenőrzés: minden fejezet mindkét nyelven, a két vezérlő ugyanazon az olvasóoldalon; nincs rejtett gyerekcsoport, valódi header/description tagolás; a szövegek egyeznek a standalone könyvekkel. A natív ElvUI-fork konfigurációs teszt és a négy Carbonite suite sikeres; 2875 punk/presentation ellenőrzés és a 27 geometriai eset sikeres. Élő WoW-renderelés nem történt, ezt továbbra sem állítjuk.

Telepítés: bezárt kliensnél írd felül a ZIP ElvUI_CarboniteRevisited mappájával az Interface/AddOns alatti azonos mappát. A személyes mentések megmaradnak. /mcr help nyitja az olvasóoldalt.

--- Korábbi kiadási megjegyzések ---
# Carbonite 0.3.8-beta1 — részletes HU/EN kézikönyv

A beépített súgó és a HELP_HU.md / HELP_EN.md azonos tartalmú, 15 fejezetes használati kézikönyv. Fejezetek: telepítés és parancsok; első tíz perc; beállítástérkép; térkép/minimap/ablakok; quest/gather alapok; questmunka; gatheringpéldák; punk működés; punk beállításreferencia; dalarani teszt; mentett támadók/RW; mentések és karbantartás; tünet szerinti hibakeresés; fogalomtár; általános beállítások.

Elérés: /mcr help → Nyelv / Language → fejezet a fából. A fejezetfa a 15 fülből álló zsúfolt sor helyett használható. Az angol kontrollnevek megmaradnak a magyar magyarázatban, hogy a felületen könnyen azonosíthatók legyenek. A dokumentum nem ígér nem létező funkciót: távolságkorlátok, secure halasztás, sanctuary/BG viselkedés, helyi RW és snapshot/észlelés megkülönböztetés szerepel benne.

Ez a kiadás a súgót és navigációját bővíti; a 0.3.7 geometriajavítását tartalmazza. Személyes mentéshez és élő telepítéshez nem nyúltunk. Az offline teszt a valódi ElvUI konfigurációs könyvtárral ellenőrzi minden fejezet kiválasztását és nyelvváltását; az élő kliensben a hosszú szövegek megjelenítését és görgetését még ellenőrizni kell.

Telepítés: bezárt kliensnél a ZIP ElvUI_CarboniteRevisited mappájával írd felül az Interface/AddOns alatti azonos mappát. A WTF/SavedVariables maradjon meg.

--- Korábbi kiadási megjegyzések ---
# Carbonite 0.3.7-beta1 – punkablak geometria és egyszerű konfiguráció

A felhasználó screenshotján a névsor a keret fölött kezdődött és a keret alján üres rész maradt. A 0.3.6 tényleges ApplyHUDLayout függvényével reprodukálva: GCO() pozitív topmargóját pozitív TOPLEFT-y eltolásként adta át, ami a tartalmat felfelé vitte. Ez saját layout-hiba volt, nem javítandó személyes mentés.

Javítás: explicit TOPLEFT horgony minden gombnál a saját ablakframe-hez; x=bal margó+2, y=-(címsor+felső keret)-2. A szöveg explicit módon a saját sorhoz horgonyzott, sortörés nélkül. A keret szélessége és magassága a sorok mellett/alatt is két-két egység paddinggel számol. A cím-/keretmargó változását layoutkulcs észleli és újrahorgonyozza a tartalmat. Ugyanaz a skála érvényesül keretre és sorokra, nincs önálló screen-koordinátás korrekció.

A mentett ablakpozíciót, skálát, támadólistát és kézi jegyzeteket nem reseteli. Harcban továbbra sincs secure gombgeometria- vagy célbind-változtatás; függőben marad és harcon kívül alkalmazódik. Méret/sorszám állítása továbbra is reload nélkül működik a már betöltött javított addonon belül. A kódcseréhez a játékot zárd be és lépj be újra.

A felhasználó pontosítása szerint az Advanced/Legacy kapcsoló TELJESEN KIKERÜLT. A korábbi haladó módra utaló dokumentáció történeti. Minden támogatott beállítás normál témacsoportban elérhető: Map and minimap (térkép/minimap/követő HUD), Quests and tracker, Gathering, Punk detection, Fonts and window style, Social and sharing, General, Tools and maintenance, valamint Súgó / Help. A stílus- és fontkontrollok továbbra is az ElvUI tulajdonlását tükrözik, a felesleges/ellentmondó vezérlők nincsenek a felületen. Nincs rejtett advanced lap vagy kapcsolótól függő menüpont.

A parancsok és régi Carbonite-menük a témacsoport megfelelő fülét nyitják, az ElvUI saját AceConfig-forkjával. A magyar és angol súgó az új elrendezést írja le. A korábbi minimap-integráció, rendezés, GUID-class, sanctuary teszt, SW működés, BG-tiltás és helyi RW/támadómentés változatlan. Ez a javítócsomag csak a Carbonite főaddonmappáját cseréli; az előző SpecializedAbsorbs libraryjavítás megmaradhat.

Ellenőrzés: valódi Carbonite GCO/SeS méretfüggvényekkel 27 geometriai eset (1/10/30 sor, változó címsor és keret, 0.5/1/2 skála), minden látható gomb teljes határolótéglalapja a keret tartalmi területén belül. Külön eredeti 0.3.6 layout-reprodukció, dinamikus keretváltás és harci halasztás. A négy korábbi Carbonite suite, a közös modulsuite és a tényleges ElvUI-fork fa-/fülválasztása is ellenőrzött. A régi egyetlen string útvonal helyett a natív fa- és fülállapotot külön vizsgáljuk.

Élő WoW-renderelés nem történt: a screenshot hibáját kódból és geometriai regresszióval javítottuk, a kliensbeli megjelenítést frissítés után kell megerősíteni. A pozíció- és SavedVariables-reset nem része a javításnak. Bezárt játék mellett a ZIP ElvUI_CarboniteRevisited mappájával írd felül az azonos nevű mappát az Interface/AddOns alatt; WTF-et ne törölj.

--- Történeti dokumentáció ---
# Carbonite 0.3.6-beta1 – class, sorrend, élő méretezés, UI és súgó

Automatikus class: célpont/egér esetén UnitClass, combat logból észlelt GUID esetén GetPlayerInfoByGUID. Ehhez nem kell kattintás, célváltás vagy inspect. Nem elérhető natív adatnál legfeljebb három, minimum öt másodperccel elválasztott próbálkozás; a class maradhat ismeretlen. A GUID-váltást ellenőrzi, az aktív rekordokhoz kötött metaadatok a listával együtt elévülnek.

Rendezés: meglévő LibRangeCheck-2.0 könyvtárból elérhető távolságtartományok, legközelebbi véges felső határ előre, azon belül alsó határ. Azonos tartomány esetén név szerinti ABC, majd az első észlelés ideje (régebbi előbb), végül stabil névkulcs. Csak alsó távolságkorláttal ismert egységek a véges tartományok után, teljesen ismeretlenek a legvégén. Combat-log-névből nem talál ki pontos távolságot, az észlelési térképpontot nem használja hamis nullás ellenfél-távolságnak. Native tokenek egyszeri, legfeljebb tíz elemű indexe készül frissítésenként, nem játékosonként újra. A secure targetgombok tényleges újrakötése harc után alkalmazza az új sorrendet; harcban a kiírt név és kattintási cél nem válhat ketté.

Méret: /mcr → Punk detection → Visible rows / Window width / Row height. Harcon kívül AZONNAL, reload nélkül működnek. Harcban halasztottak. Induláskor fixen 30 rejtett secure gomb a pool; nem keletkezik új frame minden csúszkamozgatáskor. A látható sorok száma ezen belül és az aktív listakorláton belül változik. Az általános ablakskála korábban sem igényelt reloadot; a minimap-átvétel és más valódi újrainicializálási opció ettől különbözik. Ismételt, már listában lévő észlelés nem kényszerít újabb secure bindet minden képkockán.

UI-audit: a teljes eredeti opcióleírás áttekintve. Az üres Welcome/Favorites oldalak és a nem elérhető Cartographer Notes import nem jelennek meg. Törölve a látható UI-ból a kötelező BG-tilalomnak ellentmondó punk kapcsolók, a duplikált sanctuary és sorlimit, a régiónkénti Northrend-tiltás, valamint a figyelmen kívül hagyott legacy quest-history login kapcsoló. A globális mentések nincsenek tömegesen törölve. Punk lock/hide/sorméret, támadólista, cooldown és sanctuary egyetlen lapon; a régi térképszínek és manuális figyelmeztetések ugyanitt külön stíluscsoportban maradtak.

Ritkább legacy/kompatibilitási lapok Show advanced / legacy options kapcsoló mögött. Működő beállítások megmaradtak. ElvUI-font használatakor a felülírt natív fontface, ElvUI skin esetén a régi skin kontrolljai letiltottak. A fontméret és sortávolság külön állítható; a korábbi FontS/Size jellegű címkék értelmes megnevezést kaptak. Duplikált Reload gomb nincs két oldalon. A valódi reloadigényű opciók leírása ezt jelzi.

Súgó: /mcr help vagy /mcr → Súgó / Help. Magyar/English választó, hat részletes fejezet: telepítés/parancsok, térkép/minimap/mozgatás, questek/gathering, punk/class/sorrend, támadólista/RW, beállítások/hibakeresés. Önálló HELP_HU.md és HELP_EN.md is a csomagban. A nyelvváltás a súgót kapcsolja, nem ígér teljes legacy UI-fordítást.

A jelentett SpecializedAbsorbs UnitHealthMax(nil) külön javítása öt helyben talált librarymásolatra készült (_Patches/SpecializedAbsorbs_UnitDispatch). Az eredeti v4 és v7 UnitDispatch hibája reprodukálva. Validált unit+GUID nélkül nincs natív health/level API hívás; hiány esetén az eredeti effect handlerek által kezelt 0 tér vissza. Nem helyettesíti globálisan a UnitHealthMax API-t. A library saját LibStub minorjai változatlanok, ezért minden érintett helyi másolat javítása fontos. A későbbi DBM/Cell/WeakAuras stb. frissítés visszahozhatja a hibás saját libraryt. Az eredeti fájlok és a hash-ek a patch Development/Originals és MANIFEST.json alatt megmaradnak; az élő példányok nem módosultak.

Az összes korábbi sanctuary/SW/BG/arena, automatikus támadómentés, helyi RW és minimap-funkció megmarad. Nincs hostile inspect vagy GS/GLS próbálkozás. SavedVariables séma ebben a kiadásban nem változott. Bezárt kliens mellett másold a megfelelő ZIP addonmappáit az Interface/AddOns alá. A WTF maradjon meg.

Az offline vizsgálat valódi Lua 5.1 forrásokat, UI-sémát és a telepített ElvUI AceConfig-fork könyvtárait használja. A tényleges képernyőn renderelt elrendezés, gombmozgatás, hang és server/playerinfo elérhetőség élő játékbeli ellenőrzést igényel. Sem WoW indítás, sem élő telepítés nem történt automatikusan. UI-tételek és aktuális teszteredmények: UI_AUDIT.json és PUNK_RESULTS.json.

--- Korábbi dokumentáció ---
# Carbonite 0.3.5-beta1 – punk detection, támadómentés és helyi RW

Aktuális felhasználói szabály: BG-ben, arénában és a kliens által combat státuszú szervezett világ-PvP területen a punk detection, aktív lista, automatikus támadómentés és RW-riasztás KIKAPCSOLVA. Ez a sanctuary tesztkapcsolótól független, kötelező kizárás. A már mentett history és kézi jegyzetek megmaradnak, kilépés után a normál észlelés automatikusan visszatér. A friendly város (például Stormwind) önmagában nem kizárás, a saját PvP flag sem kapcsolja ki a funkciót.

Beállítások: /mcr → Punk detection.
- Sanctuary teszt: Detect in sanctuary areas too / Sanctuary teszt. Alapból off; Dalaranban bekapcsolva célponttal/egérrel nem támadható ellenkező frakciójú játékoson is tesztelhető.
- Aktív lista: alapból 20 játékos, konfigurálható 1–50; inaktivitási elévülés alapból 60 mp, konfigurálható 10–180 mp.
- Raid Warning for saved attackers: alapból on. A warning helyi RaidWarningFrame üzenet és RaidWarning hang, NEM raid chat vagy SendChatMessage.
- Attacker warning cooldown: alapból 60 mp ugyanarra a GUID-ra, konfigurálható 30–300 mp. Külön globális 5 mp védi a képernyőt a több támadó miatti áradattól.
- Maximum saved attackers: alapból 200, konfigurálható 20–500. Túltöltéskor a legrégebben támadók kerülnek ki.
- Saved attackers / Mentett támadók: a GUID-hoz kötött mentett lista áttekinthető. Forget selected attacker: egy bejegyzés törölhető, a kézi Carbonite punkjegyzetek érintése nélkül.

Automatikus mentés csak az eredeti 3.3.5 combat log alapján, ha HOSTILE PLAYER forrásból a saját karakter GUID-jára támadó esemény érkezik: ütés/lövés/sebző spell/DoT, miss, drain/leech, interrupt vagy DEBUFF felrakása. Heal, NPC, saját forrás és másik játékost érő támadás nem hoz létre saját támadót. Ha a látható unit alapján saját frakciójú duel-résztvevő azonosítható, az sem mentődik. A pet/guardian forrás nem lesz kitalált tulajdonoshoz rendelve. Ugyanannak a támadónak ismételt sebzése O(1) rekordfrissítés; nem rendez teljes historyt minden ütésnél.

A támadók az új, elkülönített MCRPunkAttackers SavedVariablesPerCharacter táblában, realmenként GUID alapján tárolódnak (név, utolsó támadás ideje, eseményszámláló). A lista megmarad újraindítás után és a BG-be belépéskor is; az aktív közeli észlelések ettől külön, korlátos és elévülő adatok. A már ismert támadó újabb helyi target/mouseover vagy combat-log észlelése erős, nagybetűs RW-t ad. A név önmagában, illetve egy távoli peerjelentés nem elég az RW-hez; GUID-os helyi észlelés kell. A stale, már nem látható target nem vált ki közelségi riasztást.

Nincs inspect/CanInspect próba, InspectData vagy GearLens függőség, GS/GLS kérés. A forrás target/mouseover és combat log, nem korlátlan közeli vagy stealth-radar. A térképi pont megfigyelési hely, nem mért ellenfél-koordináta/távolság. A 0.3.3-as integrált minimap, gombdokk és player follow, valamint a korábbi nil-T és startup javítások megmaradnak.

Combat alatt nincs secure targetbutton SetAttribute/Show/Hide módosítás. Tiltott területre belépve az adatfeldolgozás azonnal leáll és az aktív lista törlődik, a HUD vizuális tartalma ürül; a védett keret végleges elrejtése és újrakötése harc után történik. A többi addon normál raid- vagy harci funkcióját ez nem tiltja.

Telepítés: bezárt WoW mellett másold a javító ZIP ElvUI_CarboniteRevisited mappáját az Interface/AddOns alá, a meglévő azonos mappát felülírva. WTF/SavedVariables nem törlendő. Más addon frissítése ehhez nem szükséges.

Offline ellenőrzés: 76 célzott Lua 5.1 punk/támadó/RW assert, a négy Carbonite regressziós suite és a közös modulsuite. A teszt SendChatMessage hívásra hibát dob, és igazolja a helyi RW-keretet/hangot, per-player cooldown-t, forrásszűrést, BG/arena tilalmát sanctuary-override mellett is, kilépés utáni visszaállást, history korlátot és kézi törlést. Élő kliensben a hang/renderelés és a szerveres combat log még nincs kipróbálva; telepítés nem történt automatikusan.

--- Korábbi dokumentáció ---
# Carbonite 0.3.4-beta1 – punk detection

A punk detection helyreállítása: külön ElvUI konfigurációs csoport, korlátos aktív lista, sanctuary tesztkapcsoló és combatbiztos HUD. A legacy Northrend- és térképi megjelenítés alapértékei egyszeri migrációban engedélyezve vannak. A HUD combatellenőrzése a false és nil állapotot is helyesen kezeli; a false ~= nil összehasonlítás többé nem blokkolhatja állandóan a gombok frissítését.

Beállítás: /mcr → Punk detection.
- Enable detection: főkapcsoló, alapból bekapcsolva.
- Detect in sanctuary areas too / Sanctuary teszt: alapból kikapcsolva; Dalaranban bekapcsolható teszteléshez. A detektort, riasztási feltételt és a térképi megjelenítést együtt engedélyezi. A régi párhuzamos safe-area kapcsoló eltávolítva az opciókból.
- Maximum tracked players: alapból 20, állítható 1–50. Túltöltésnél a legrégebbi észlelések kerülnek ki.
- Expire after inactivity: alapból 60 mp, állítható 10–180 mp.

A sanctuary státuszt a kliens GetZonePVPInfo válasza dönti el, nem a városnév vagy a friendly területjelzés. Stormwind és más friendly/hostile/contested terület továbbra is működik. Target és mouseover esetén az ismert frakcióeltérés a döntő, nem a pillanatnyi UnitIsEnemy válasz vagy a saját PvP flag. Így Dalaranban is tesztelhető, ahol az ellenkező frakciójú karakter nem támadható. Saját frakciójú duel-célpont és NPC nem lesz ebből punk.

A kliens által megfigyelt target/mouseover és a legacy combat log hostile-player eseményei az észlelés forrásai; a meglévő Carbonite peerjelentések is a létszám-/sanctuary-kapukon haladnak át. Ez nem minden közeli, láthatatlan/stealth játékost felfedő radar. A térképi pont a megfigyelő/észlelés közelítő helye, nem az ellenfél élő koordinátája vagy mért távolsága. Dalaran-teszthez a kapcsoló bekapcsolása után jelölj ki egy ellenkező frakciójú játékost vagy vidd fölé az egeret.

A felhasználó kifejezett módosítása alapján NINCS inspect, CanInspect próba, InspectData/GearLens függőség, GS/GLS lekérés vagy pontszámkijelzés a punk detectorban. A kezdeti scoreötlet elvetett terv, nem maradt runtime próbálkozásként. A többi addon saját scorefunkciója változatlan.

Az aktív észlelések, comm ideiglenes nevei és a HUD sorrendlistája együtt takarítódnak. A kézzel mentett állandó punklista és jegyzetek megmaradnak. A HUD látható sorainak számát a korábbi Social & Punks maximum-gomb beállítás adja; ez a keretek létrehozása miatt reloadot igényel. A követett aktív játékosok maximuma élőben állítható. Combat alatt nincs secure targetbutton SetAttribute/Show/Hide módosítás; a sanctuary-tiltás vizuálisan azonnali, a védett keret teljes elrejtése harc után történik. Új, harc közben észlelt játékosok targetgombjainak feltöltése szintén harc után történik.

Megmarad a 0.3.3 integrált minimap/gombdokk és követés, a nil-T comm javítás és a lineáris questlista. Telepítés: bezárt WoW mellett a ZIP ElvUI_CarboniteRevisited mappájával írd felül a jelenlegi addonmappát. A WTF/SavedVariables nem törlendő.

Ellenőrzés: külön 43 célzott Lua 5.1 assert (sanctuary alaptiltás és opt-in, Dalaranban nem támadható frakcióellenfél, Stormwind target/mouseover, duelfilter, max/TTL, secure HUD, hibás/hiányzó koordináták, jegyzetmegőrzés és 0 inspectút), a négy korábbi Carbonite regresszió és a közös ökoszisztéma-suite. Élő WoW indítás/renderelés és szerveres teszt nem történt; a Source és ZIP egyezése ellenőrzött. A nyilvános kutatásban az eredeti inspectkorlátot a TrinityCore 3.3.5 InspectHandler mutatja; a felhasználó megerősítette a helyi szerver korlátját, ezért nincs próbálkozás: https://github.com/TrinityCore/TrinityCore/blob/3.3.5/src/server/game/Handlers/InspectHandler.cpp

--- Korábbi dokumentáció ---
# Carbonite 0.3.3-beta1 – integrált minimap helyreállítása

A felhasználó pontosítása felülírja a 0.3.2-ben túl szélesen alkalmazott önálló ElvUI-minimap szabályt. A cél a korábbi Carbonite-integráció és minimapgomb-rendezés, normális négyzetes mérettel és játékoskövetéssel. A 0.3.2 átvételtiltása saját implementációs döntés volt, nem a felhasználó kérése.

Egyszeri, jelölt migráció kapcsolja össze a MapMMOwn és MapMMButOwn módot, a négyzetes maszkot és a régi minimapcluster elrejtését. A később kézzel megváltoztatott kapcsolókat nem írja felül minden belépéskor. A meglévő natív Minimap kerül a Carbonite-ba, második Minimap frame nem keletkezik. Az integrált módban az eredeti ElvUI MMHolder rejtett, önálló módba kapcsolva a korábbi láthatósága helyreáll. Az ElvUI saját minimap-profilja nincs átírva. Az ElvUI későbbi UpdateSettings hívása után a Carbonite-integráció mérete újra érvényesül.

A korábbi MDF1 és MBSU gombgyűjtő/dokkoló funkció ismét aktív; a saját ElvUI holder és backdrop nem kerül gombként a gyűjtőbe. A legacy minimapbeállítások ismét elérhetők az /mcr alatt. A gombkeresés az eredeti késleltetett Carbonite-scan szerint fut; néhány másodpercet igényelhet belépés után.

Az integrált térkép megvárja az első valódi karakterkoordinátát, engedélyezi a játékoskövetést, a natív GCZ funkcióval a jelenlegi zónára zoomol, majd a karakter helyére középre áll. Nyitott világtérképet nem ír felül; addig a fókusz függőben marad. Ez kezdeti fókusz, nem képkockánként ismételt, a kézi mozgatással versengő újraközpontosítás.

A dokkolt négyzet legfeljebb 140 képernyőegység, illetve az aktuális Carbonite-view szélessége/magassága. A korrupt vagy extrém mentett skála nem növelheti óriásira; a jobb/alsó dokk pozíciója is a korlátozott mérettel számol. A térképre illesztett natív overlay saját világkoordinátás skálája megmarad, különben a terep és a pozíció elcsúszna.

Megmarad: a nil-T peerhiba javítása, atomikus státuszfeldolgozás, lineáris questlista és ciklusvédelem. GearLens változatlanul 0.11.1-beta1. A WTF/SavedVariables nem törlendő; karakter-, quest- és node-adatot nem távolít el a frissítés.

Offline: négy meglévő Carbonite regressziós suite, 32 célzott crash/integráció/méret/holder/fókusz/gombteszt, teljes questlista sorrend-egyezés, valamint a közös modulregresszió. A teljes legacy UI startup és a tényleges képernyőn látható minimap/gombpozíció nincs élő kliensben ellenőrizve. Telepítés nem történt automatikusan.

Frissítés: bezárt WoW mellett a javító ZIP ElvUI_CarboniteRevisited mappájával írd felül az ugyanilyen nevű mappát az Interface/AddOns alatt, majd lépj be újra. A már frissített GearLens és InspectData maradhat.

--- Történeti dokumentáció ---
# Carbonite 0.3.2-beta1 + GearLens 0.11.1-beta1 – 2026-11-09

A jelentett UPI nil-T hiba az eredeti 0.3.1 csomaggal reprodukálva. Ok: a comm fogadó a PPS ellenőrzése ELŐTT közzétett egy üres játékosrekordot. Elutasított/csonka csomag után a térképi renderer minden frissítéskor a hiányzó T mezővel számolt. A PPS most ideiglenes rekordot ellenőriz, és csak sikeres, teljes koordinátájú státuszt commitol. A fogadók sikertelen csomagot nem publikálnak, a renderer pedig a hiányos, hibás vagy lejárt átmeneti peerpozíciót törli. A személyes térkép-, quest-, node- és WTF-adatok nem törlődnek.

A natív minimap kezelője az ElvUI. A Carbonite többé nem állít kerek maszkot akkor sem, ha a régi minimap-átvétel nem aktív, nem vesz át méretezést/szülőt/dokkolást, és nem pakolja át az ElvUI minimap gombjait. A régi MapMMOwn/MapMMButOwn beállítások megmaradnak a mentésben, de a Revisited nem alkalmazza őket; az elavult minimap-tulajdonosi kapcsolók nincsenek az opciók között. A Carbonite saját térképe és saját minimapgombja megmarad. Az ElvUI minimap profil mérete, alakja, moverhelye és farm módja nem lesz átírva.

Indulási javítás: a questlista 101 teljes adatbázisbejárása helyett egyetlen menet készít szintcsoportokat. A sorrend és a questláncok megmaradnak, a ciklikus láncok végtelen feldolgozása is védett. GearLens natív cache 12 → 32, hogy egy teljes felszerelés ismételt olvasásakor ne szorítsa ki önmagát. Aura/inventory/skill/login eseményhullámok legfeljebb 0,2 másodperces összevont frissítésre kerülnek; explicit felszerelés-/talentváltozás továbbra is azonnali. A worker munka nélkül leáll, harc alatti auraáradat nem indít teljes olvasást.

Telepítés: bezárt WoW mellett a ZIP azonos nevű addonmappáit másold az Interface/AddOns alá. A kis HOTFIX csomag két főmappát tartalmaz: ElvUI_CarboniteRevisited és ElvUI_GearLens. A meglévő MCR társmodulok és InspectData 0.4.6-RC1 maradnak. SavedVariables/WTF nem törlendő. Teljes új belépéssel az ElvUI a saját minimap-beállításait alkalmazhatja; a forró fájlcsere nem tesztelt telepítési mód.

Offline tesztek: az eredeti nil-T crash reprodukálása; üres/hibás/lejárt rekord eltávolítása; rossz csomag után a korábbi jó státusz megőrzése; party/zone rekord atomikus publikálása; minimap méret/mask/szülő/dokkolás védelme; teljes questlista régi/új sorrend-egyezése; ciklusvédelem; cache és eseményvihar. A korábbi Carbonite adat-, quest-, gathering-, csomagfuzz-, térkép- és valódi ElvUI AceConfig-könyvtáras regressziók is sikeresek. Részletek: HOTFIX_RESULTS.json és _Knowledge/EcosystemAudit/RESULTS.json.

Mért részfeladat: 9090 quest rendezése 918090 helyett 9090 fejlécbontás. A helyi Lua 5.1 próbában körülbelül 0,55 s → 0,009 s, azonos sorrenddel. Ez NEM a teljes WoW betöltési ideje. 380 natív itemlookup 19 scannerolvasásra csökkent; 301 indulási esemény egyetlen contextfrissítést okozott. A teljes kliens kezdő homokórázásának megszűnését élő méréssel még ellenőrizni kell, más addon terhelése nincs kizárva.

A GearLens numerikus modellje változatlanul 4; a proc/relic/szett lefedettség a korábbi natív bétához képest nem bővült. A 32 elemű session cache nem tartós felszerelés-katalógus. Élő kliens/WTF ebben a javításban nincs módosítva.

--- Korábbi dokumentáció ---
MORTOIZE'S CARBONITE REVISITED
0.3.1-beta1 | WotLK 3.3.5a / 12340 | ElvUI 6.09

ÚJ A 0.3.1-BEN
A questadatbázis teljesen beépített: sem a Questie, sem a Carbonite,
sem az Ackis Recipe List futtatására nincs szükség. ElvUI a kötelező függőség.
A korábbi 441 hely nélküli objective részletesen át lett vizsgálva.
6 objective kapott forrással ellenőrzött eseményindító helyet (Power
Converters, Skettis Offensive, Escape from Silverbrook). Ezek eseményhelyek,
nem az idézett ellenfél állandó spawnpontjai.
65 tárgyas cél gyártási recepttel azonosított, 179 reputációs feltétel
külön megjelölt; ezekhez nem készül hamis térképi koordináta. További
19 célhoz ellenőrzött esemény-/loot-/használati útmutató került.
Részletek és források: QUEST_RESEARCH_HU.txt. A /mcr quest ID parancs
már ezeket az útmutatókat és a követelmények típusát is megmutatja.

FRISSÍTÉS
Bezárt WoW mellett másold a csomag négy addonmappáját az Interface/AddOns
alá, a korábbi azonos nevű mappákat felülírva:
ElvUI_CarboniteRevisited, MCR_Items, MCR_Nodes, MCR_Transfer.
A WTF/SavedVariables fájlokat hagyd meg. A beállításokat nem kell újra
importálni. Indítsd el újra a játékot.

Az ElvUI és a Revisited legyen engedélyezve. Az eredeti Carbonite és
Questie-335 maradjon kikapcsolva. GatherMate vagy GatherMate_Data futtatása
nem szükséges. A gatheringadatok közvetlenül a fő addonban vannak.
A MCR_Nodes a régi csomag kompatibilitási része; a saját új adatbázis
működése nem igényli a betöltését vagy külön node-importot.

JAVÍTOTT ELVUI-KONFIGURÁCIÓ
A 0.2.0-beta1 általános AceConfig-könyvtárat keresett, miközben az ElvUI
6.09 a saját AceConfig...-ElvUI változatában regisztrál. Ez okozta az
"ElvUI isn't registed with AceConfigRegistry" hibát.
A megnyitás és a változásértesítés most az ElvUI saját könyvtárát használja,
és a szükség szerinti betöltés után újra lekéri azt. Nyitott beállításoknál
a kategóriaváltás nem zárja be az ablakot. Harcban az ElvUI kezelése érvényes.
A régi Carbonite-konfigurációs ablak továbbra sem jön létre.

QUESTCÉLOK ÖSSZEFÉSÜLÉSE
- A bemásolt Questie-335 9.9.4-335 és saját korrekciói az elsődlegesek.
- A külön tárolt extra objective adatbázis-hivatkozások is feldolgozásra
  kerülnek. További 591 kiegészítő cél jelenhet meg, például event questnél.
- A Questie helyszín nélküli objective-jeit a régi Carbonite azonos questjének
  azonosított céljaival egészítjük ki. A típus és entity ID szerinti, más
  questben már azonosított lelőhelyek is összekapcsolhatók.
- A Questie által már ismert cél nem cserélődik automatikusan régi adatra.
  A kiegészítések eredete megmarad a rekordokban és a gépi jelentésben.
- Az item forrásánál a dokumentált jutalomquest leadója is figyelembe vehető.
- Négy régi quest, amely nincs a Questie-ban, csak akkor használható
  kiegészítő rekordként, ha a szerver szerint már felvetted.
- Nem párosított kliens-objective nem kapja meg egy másik objective célját.
- A forrás nélküli célhoz továbbra sem találunk ki koordinátát. A maradék
  hiányok pontos listája a Database-Import-Report.json fájlban található.

SAJÁT GATHERING-ADATBÁZIS
/mcr gather -> ElvUI / Carbonite Revisited / Gathering.
A fő addon egyetlen összevont, 46 207 lelőhelyes adatbázist tartalmaz:
Questie korrigált resource-spawnok, GatherMate-adatok és CarboniteNodes.
98 216 bemeneti pontból 52 009 közeli duplikátumot egyesít a build.
A Titanium, Gold, Silver, Rich Cobalt és Rich Saronite külön típus marad.

A külön addon kiválasztása és az importgombok megszűntek. A beépített
helyek alapból engedélyezettek. Resources to show:
  My professions: a karakter ismert gyűjtőszakmái; ez az alapbeállítás.
  All resources: herb, ore, fishing pool, gas és treasure megjelenítése.
  Choose categories: a külön típuskapcsolókkal válogathatsz.
A megszokott Guide herb/ore kiválasztás szintén működik.

Use built-in resource locations: a beépített lehetséges lelőhelyek.
Only my confirmed observations: kizárólag a saját, adott realmhez rögzített
találatok. Only nodes I can gather: opcionális szakmaszintszűrés.
A korábbi Revisited-kategóriaválasztásaid frissítéskor megmaradnak.

A saját sikeres gyűjtéseid, a régi mentett pontok és a beépített adatbázis
eredete külön marad. Korábbi importált mentésed is megmarad, de most nincs
szükség másik addonra vagy kézi importálásra. Sikeres herb/ore/gas/treasure
interakciót rögzít; a fishing valódi fishing loot eseményre vár. Más játékos
castja vagy megszakított interakció nem igazol saját találatot.

A helyszínek lehetséges spawnpontok: az élő jelenlétet, respawnt és pooled
alternatívát a Warmane szervere dönti el. A források összevonása nem jelent
élő szerverkapcsolatot. A saját találat koordinátája a játékos rögzített
pozíciójának közelítése, nem közvetlen objektumkoordináta.

PARANCSOK
/mcr                 ElvUI / Carbonite Revisited
/mcr gather          Gathering
/mcr quest <ID>      Egy quest céljainak helyszín- és forrásdiagnosztikája
/mcr status          Verzió, questszám és inicializálási állapot
/mcr map             Carbonite térkép megnyitása/elrejtése
/mcr quests          Questnapló
/mcr refresh         Questhelyszínek frissítése

A /carb options és /nx options szintén az ElvUI-t nyitja. A /way, /goto,
billentyűműveletek, map/minimap, Punks, Guide, Warehouse és többi örökölt
modul megmaradt. Az ablakpozíciók és méretezés a Carbonite rendszerét követi.

ELSŐ TELEPÍTÉS
Ha még nem volt Revisited-mentésed, az első indulás ELŐTT, bezárt WoW
mellett használható a Tools/MCR_Settings_Importer alatti .NET 10 importáló
a régi Carbonite-mentésekhez. Meglévő Revisited-mentést és eredeti fájlt
nem ír felül. Frissítéshez nem szükséges.

TESZTEK ÉS JÁTÉKBELI PRÓBA
AUDIT_HU.txt: részletes eredmények és ismert korlátok.
Developer: a futtatható build- és tesztforrások.
Config-Verification.json: az ElvUI saját és standard AceConfigjával, a
valódi ElvUI megnyitófüggvénnyel ellenőrzött regressziók.
Target-Verification.json: visszapótolt célok és önálló gathering tesztjei.
Verification.json és Audit-Verification.json: teljes adat-/regressziós kör.
A tesztek valódi Lua 5.1 alatt futnak; a WoW renderelést nem helyettesítik.

Játékban ellenőrizd: /mcr, a térkép Options menüje, /mcr gather; majd egy
korábban cél nélküli quest és egy sikeres/sikertelen gyűjtés. A /mcr quest ID
kimenete segít elkülöníteni a hiányzó forrást a megjelenítési hibától.
Hibánál az első Lua-hiba, a quest ID, zóna, realm és pontos lépések szükségesek.

Ismert korlátok: egyes instance-floor/phase/szezonális/craft célok továbbra
sem képezhetők le teljesen. Többzónás célból az adapter egy megfelelő zónát
választ. A nagy útvonalak közelítőek, 2048 pont felett nem tervez útvonalat.
A régi motor által Saronite-ként eltárolt Titanium eredeti típusa utólag nem
állítható vissza biztosan. Gáz/pool eseménysor Warmane alatt ellenőrzendő.

Az eredeti szerzői megjelölések és licencek megmaradnak; ThirdParty.
