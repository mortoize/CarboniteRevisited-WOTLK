# Örökölt eszközök: Guide, Graph, Events, Info

OSZLOPSZŰRÉS ÉS RENDEZÉS
A lapozó Filter gombja az aktuális nézet valódi oszlopaihoz nyit sidekick szűrőt a lista ablakának oldalán. A lista közben látható marad; bezárásával a szűrő is eltűnik. Harcban a nyitás halasztott, és csak a még látható listához történik meg. Szöveg: részlet; szám: minimum/maximum; dátum: YYYY-MM-DD HH:MM; többválasztós mező: All vagy kiválasztott értékek. Egy oszlop értékei VAGY, külön oszlopok feltételei ÉS kapcsolatban állnak. Apply alkalmazza, Clear filters törli a feltételeket és rendezést. Az F:n felirat az aktív oszlopszűrők száma. Nézetenként az aktív ElvUI profil menti.

Bal kattintás a fejlécen: növekvő (^), csökkenő (v), eredeti sorrend. Jobb kattintás: Filter panel; Shift-fejléchúzás: oszlopméret. A számok és idők eredeti értékük szerint rendeződnek, az ismeretlen érték a végére kerül. A Quest/objective és Favorites mappacsoportok együtt maradnak. Level csak ott szerepel, ahol a nézet valóban megjelenít szintet. Szűrés és rendezés a teljes találathalmazra vonatkozik, oldalváltás nem kérdez újra minden questfeltételt vagy útvonalat.

A Guide kategóriaikon a térképi kijelölést kezeli, automatikus nearest nélkül. Navigáció a célpont sorával/ikonjával vagy a Navigate nearest/selected gombbal indul. A nagy Carbonite gomb alatt külön, normál profilfonttal jelenik meg az eredeti óra; nem a gombsor végére rendeződik és nem zsugorodik az ikonmérettel. A tálca összecsukása nem rejti el.

LAPOZHATÓ LISTÁK
A böngészőlisták alapból 25 sort tartalmaznak oldalanként. Prev / Next, keskeny panelen < / > lapoz; a számozott gomb 10/25/50/100 oldalméretet vált. EC -> Carbonite Revisited -> Lists and paging -> Rows per page: közös, aktív ElvUI profilba mentett beállítás. A keresés és rendezés minden találatra érvényes, a Navigate nearest minden szűrt oldalt bejár.

A Guide találatai és kategória/item listái csak az aktuális oldal sorait formázzák. A questlista megnyitása nem számol minden giverhez útvonalat; a nagy nearest keresés több képkockán fut és új keresésre megszakad. A Guild névsor is lapozható, a kijelölt játékos és kézi note-mentés azonossága megmarad. A quest watch kompakt marad, a raidcsoport-tábla továbbra is együtt szerkeszthető.

QUEST GIVERS - CSAK FELVEHETŐ QUESTEK
A Guide -> Quest Givers a karakter által felvehető questeket mutatja: Quest, Quest giver, Zone, Level. Teljesített és felvett quest nem szerepel, teljesített repeatable sem. Hiányzó quest-előfeltétel, kizáró quest, faj/class/level, skill/specializáció, reputation, item és spell követelmény szűrve. A szerveres completion history megérkezéséig várakozást jelez.

Keress quest/giver/zóna névre vagy pontos quest ID-ra. A sor/ikon és a Navigate nearest / selected a tényleges NPC/object giverhez navigál. Item drophelyet nem jelölünk givernek. Questlog és karakterkövetelmény változásakor frissül; kattintáskor újraellenőriz. A Show Completed Quest Givers (map only) kizárólag a térképi rétegre vonatkozik. Egyedi élő szerveres script/phase és NPC-jelenlét külön kliensadat.

FŐGOMB ÉS MENÜ
Jobb kattintás a Carbonite gombon nyitja az eszközmenüt. A Help ezt az EC-fejezetet, az Options az ElvUI konfigurációt nyitja. Show Map: térkép, Show Guide: Guide. Minimap buttons: méret/rés/elrendezés; Move buttons: natív ElvUI horgony. A normál bal kattintás a térképet, középső kattintás a Guide-ot nyitja.

GUIDE ÉS FAVORITES
/mcr guide vagy a C menü Show Guide sora nyitja a keresőt. Válassz például Barber, Auctioneer, Banker, Mailbox vagy Trainer kategóriát. Jobbra valódi célpontlista jelenik meg névvel, zónával, koordinátával és útvonalállapottal. A kereső a nevet és zónát szűri. Egy célpont sorára vagy ikonjára kattintva navigáció indul; Navigate nearest a látható találatok közül a ténylegesen elérhető legközelebbit választja. Navigate selected a kijelölt célra indul. A Class/Trainer mappák továbbra is böngészhetők.

Ha nincs helyi célpont, a Guide menü Show On All Continents opciójával más kontinensek ellenőrzött adatai is láthatók. Üres keresés, hiányzó kategóriaadat vagy bizonytalan játékospozíció külön magyarázatot kap. Ismeretlen út vagy emelet esetén nem készül kitalált cél; a korábbi cél megmarad. A Guide saját célját cseréli, más addon vagy személyes waypoint megmarad. A lista forrása az örökölt Guide/NPC adat és a megfigyelt vendor, nem a kivett Warehouse.

Favourites: Hozzáadás, saját helyek, útvonalépítő és külön indítható navigáció. Részletes használat a Favourites fejezetben; nincs rejtett globális Record mód. A Warehouse kikerült a Carbonite-ból; ezt a külön fejlesztett GRM adja majd, a korábbi mentések megmaradnak.

GATHER ÉS ALKATEGÓRIÁK
A Gather Herb, Ore, Gas, Fishing pools, Fishing waters, Skinning, Material drops és Treasure ágai, valamint a Resource categories alatti mind a nyolc kategória tényleges erőforrás-listát ad. Példa: Gather -> Herb -> Sungrass. Válassz zónát, majd Navigate selected, vagy Navigate nearest az összes látható zónához. A kategória szintjén a Navigate nearest az adott típus egész adatbázisában keres. A kereső a név mellett az elérhető anyagelőnézetre is szűr.

A zónasor egy forráscsoport összesítője, nem egyetlen pont. Navigációkor az összes jogosult koordináta és a teljes extra spawnfelhő részt vesz; ritka és rich node külön marad, a sűrű Skinning/drop táborok farmterületet kapnak. A nagy keresés több képkockán fut; más keresés/kategória vagy ablakbezárás megszakítja, a korábbi cél törlése nélkül. A Resource categories ikonjai továbbra is a térképréteget kapcsolják, soruk megnyitja az alágat; az egyedi Herb/Ore ikon a kijelölést is megőrzi.

A Built-in locations, My observations only és Within my skill level forrásszűrők érvényesek. Explicit Guide-választáskor a térképréteg kategóriakapcsolója nem tiltja a keresést. Csak névvel ismert horgászterülethez nem találunk ki koordinátát. A hely lehetséges előfordulás, nem igazolt élő spawn vagy sikeres gyűjtés.

COMBAT GRAPH
A Show Combat Graph a saját player/pet/guardian damage-eseményeket és XP/kill markereket rajzolja. A panel címet, Total/DPS/Peak/Time összesítést, tengelyeket és rácsot mutat. Adat nélkül No damage recorded / Waiting for damage jelzi, hogy saját vagy pet damage-eseményre vár. A slider az időskálát kezeli; hosszú harcnál a friss minták maradnak láthatók, a tooltip eredeti időbélyeggel. Az ablak bezárása nem állítja le a helyi felvételt. Ez helyi eseménygrafikon, nem Skada-szerű teljes raidmeter. A marker nem számít negatív sebzésnek. A valós grafikon csak megfigyelt klienseseményekből töltődik.

EVENTS ÉS INFO
A Show Events a megfigyelt eseménynaplót nyitja, idő/esemény/darabszám/hely oszlopokkal. Az örökölt Info Window 1–10 és a template-editor kivezetett funkció: nincs hozzá menüpont, opció, ablak vagy frissítési időzítő. A régi mentett sablonok megmaradnak, de nem aktiválódnak. A Social Guild Info sidekick és a navigációs nyíl külön funkció, továbbra is elérhető.

DEMO ÉS AUKCIÓS EGYSÉGÁR
A Start Demo megőrzi a régi bemutató animációját; Help hívása már az EC olvasót használja. A Show Auction Buyout Per Item a natív AuctionFrame stackenkénti buyoutját darabárként jeleníti meg. A jelölés nem indít bidet vagy vásárlást. Más aukciós addon saját nézete külön működhet.

MEGJELENÍTÉS ÉS ELLENŐRZÉS
A közös régi ablakok, listák, keresők és menük ElvUI skint és profilfontot használnak. Guide, Favorites és Events saját panelje az ablakmérethez igazodik. A font face és size régi opciói profilvezérelt állapotban csak olvashatók; a line spacing a legacy listákhoz megmarad. Az offline audit teljességi leltárt és területi próbákat ad; a valódi renderer, secure mód, friss szerveradat és több kliens külön játékbeli ellenőrzés.
