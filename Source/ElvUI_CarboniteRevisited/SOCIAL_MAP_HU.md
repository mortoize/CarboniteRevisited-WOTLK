# Carbonite Revisited 0.4.0-beta11 — Social, mozgatható gomb és örökölt eszközök

Eredeti WoW 3.3.5a / build 12340, Interface 30300 és ElvUI WotLK fork. A Guild/Raid a Carbonite ablak saját tartalmi rétegében működik. Az örökölt Guild/Raid OnClick leváltása és a saját oldal alatt összevont natív Guild-frissítés megszakítja a FriendsFrame ismétlődő megnyitását. A rejtett natív sorok az ElvUI későbbi skin-hookjaival is kompatibilisek. A korábbi próbákból hiányzó teljes natív frissítési út most külön regressziót kapott.

## Guild

A `/mcr guild` a Social Guild nézetét nyitja. A Name, Class, Level, Rank, Zone és Status egyszerre látszik. A fejléc rendez, a kereső név, class és rank alapján szűr. Az Offline gomb az elérhető offline tagokat mutatja; az ő zónájuk last known adat. A classnevek angolul maradnak, például Warrior és Mage.

A lista fölött a Guild MotD, a kijelölt tag mellett a Guild Note (Public Note) és Officer Note szerkeszthető. A MotD Edit / Save / Cancel műveletet használ. A két note-mező azonnal szerkeszthető, külön Edit gomb nélkül: OK vagy Enter ment, Cancel vagy Escape elveti a piszkozatot. A MotD legfeljebb 128, a note 31 karakter. A natív CanEditMOTD, CanEditPublicNote, CanViewOfficerNote és CanEditOfficerNote jogok külön érvényesülnek. Megtekintési jog nélkül az Officer Note és a hozzá tartozó piszkozat eltűnik.

A gépelés nem ír a guildbe. A note-mezőnél az OK vagy Enter, a MotD-nél a Save indít natív írást; előtte frissen ellenőrzi a guildet, a játékost, az indexet, a jogot és az eredeti szöveget. A rendezés vagy másik játékos kiválasztása nem irányít át piszkozatot. Közben módosított szerveradatot nem ír felül. A Saved jelzéshez az új értéknek ténylegesen meg kell érkeznie a rosterben. Nyolc másodperces timeout után a piszkozat megmarad, automatikus újraküldés nincs. A piszkozatok reloadkor elvesznek.

## Raid és Party

A `/mcr raid` nyolc, legfeljebb öt játékosos csoportot nyit. A raid leader és assistant szerkeszthet. Az Edit groups bekapcsolása után másik csoport üres helyére húzva áthelyezés, egy másik tagra húzva csere történik. Alternatíva: tag kiválasztása, Group célcsoport, majd Move; tele csoportnál Swap with és Swap. A művelet friss rosterből oldja fel a játékos indexét, és visszaigazolásig nem küld újabb módosítást.

A Social editor harcon kívül szerkeszt. Harc közben a nézet rendezése és a védett geometria frissítése halasztott. L = leader, A = assistant, MT = Main Tank, MA = Main Assist; a classból nem következtet healer/DPS szerepre. A jobb kattintás natív tagmenüt nyit; Ready check és Raid Info külön gomb.

A normál Party egyetlen ötös csoport. A party leader Convert to Raid gombbal alakíthatja raiddé, ha a natív szint- és LFG-feltételek megengedik. Keskeny ablaknál a Raid két oszlopban görgethető.

## Térkép és minimap

A pozíciómintavétel külön kezeli a karakter tényleges zónáját/szintjét és a böngészett térképet. A natív térképkontextust a mintavétel visszaállítja; bizonytalan vagy hiányzó minta nem jelenik meg élő karakterjelként és nem kerül új pozíciócsomagba. Dalaran és The Underbelly külön map ID-t használ. Az instance-szintet a natív Carbonite wire formátum továbbra is az Y koordinátában viszi.

A csoportüzenet-fogadó elfogadja a natív küldő szóközzel kitöltött hexamezőit, de továbbra is ellenőrzi a mezőhosszakat, a zónát, a koordinátát és az adat korát. A protokoll formátuma változatlan.

A nagy Carbonite gomb alapból külön, a képernyő jobb felső sarkában jelenik meg, nem a többi ikon egyikeként. Bal kattintásra a térkép, jobb kattintásra a natív menü, középső kattintásra a Guide nyílik. A mellette lévő + / - gomb vagy Shift + bal kattintás nyitja/csukja az ikontálcát. A tálca alapból nyitott, és megjegyzi a nyitott/csukott állapotot. A főgomb, a nyitógomb és a minimapgombok közös fogadókerete mögött nincs fekete panelháttér.

A /mcr buttons oldal Move buttons gombja a natív ElvUI Carbonite buttons horgonyt nyitja. Húzd arrébb, majd Lock. A főgomb és a tálca együtt mozog; a pozíció az ElvUI profil mover-adatában mentődik. A Reset button position csak a jobb felső pozíciót állítja vissza. A korábbi Reset button layout csak a méreteket/réseket/alakot kezeli. Harcban a mozgatás és pozícióreset tiltott. A bal/alsó képernyőrészben a tálca az ellenkező, szabad oldal felé nő.

A Launcher layout alapértéke Vertical (down): az első ikon a nagy C alatt, a többi lefelé sorakozik. Horizontal (left) esetén balra folytatódó sor, Grid módban többoszlopos rács látszik. A Launcher grid columns csak Grid esetén aktív, alapértéke négy. A képernyő alsó szélén új oszlop balra, vízszintes módban a bal szélen új sor lefelé indul. Ezek a /mcr buttons által nyitott Carbonite Revisited / Minimap buttons oldalon állíthatók. A látható ikonok tömören, stabil relatív sorrendben helyezkednek el; rejtett vagy eltávolított addon nem hagy lyukat. A nagy főgomb és a tálca a térképtől függetlenül elérhető. A Hide launcher tray a tálcát és nyitógombját kezeli; a főgombot külön Show Carbonite minimap button opció kapcsolja. A régi dockSide/oszlopszám/térköz mentések megmaradnak, a saját Launcher layout és Launcher grid columns kezeli az új tálcát. A korábban mentett dockColumns rácsoszlopszám megmarad; hiányzó elrendezésválasztásnál a függőleges mód az alap.

Az Icon size 16–48, alapból 28; a Gap between icons 0–20, alapból 0. A Gap below Carbonite 0–32, alapból 0; a Carbonite button size 28–64, alapból 44. Az értékek UI-egységek. A köztes rés a gombkeretek szélei között értendő, és nincs hozzáadott tálcamargó. A méret vagy távolság változtatása harcon kívül rögtön látszik, harcban csak a profilérték változik, a geometria később frissül. A Reset button layout csak a méretet, rést és elrendezést állítja vissza, a sorrendet és megjelenítési preferenciákat megőrzi. A tálca fekete hátteret továbbra sem kap.

A külső SetPoint/SetParent/SetScale callback nem ragadhatja el a kezelt indítót. Kikapcsoláskor eredeti parent, horgony, scale és réteg áll vissza. Harcban a tálcaváltás és a tulajdonváltás halasztott. A /mcr status a legutóbb rajzolt Social oldalt és a tálca láthatóságát is jelzi.

## Guide, Combat Graph és más örökölt eszközök

A Warehouse kikerült; ezt a külön fejlesztett GRM adja majd. A régi mentések megmaradnak, Carbonite inventory/bank/mail/profession gyűjtés és Warehouse-tooltip már nem fut. A Guide továbbra is a Carbonite navigációs keresője: `/mcr guide`, a C menü Show Map alatti Show Guide sora, a térkép Guide gombja és a meglévő billentyű nyitja. Banker/Auctioneer/trainer/vendor kategóriákból térképcélt lehet indítani. A közös ablak-, lista-, fejléc-, kereső- és menüstílus az ElvUI profilhoz igazodik. Guide, Favorites és Events panelje az ablakméretet követi.

A Help innen az eszközök EC-fejezetét nyitja. Az Options az EC konfigurációt, a Show Guide a Guide-ot, a Minimap buttons a gomboldalt, a Move buttons az ElvUI horgonyt választja. A Combat Graph saját damage-eseményeket és markereket rajzol; nem raid-wide damage meter. Az Events napló, az Info 1/2 HUD és a Demo megőrzi saját működését. A Show Auction Buyout Per Item csak a natív aukciós lista egységár-megjelenítését módosítja, vásárlást nem indít.

## ElvUI és Help

A módosított saját ablakok, gombok, editboxok és listák a fork natív skinjeit, a profil fontját és a közös arany/kék jelöléseket használják. A gombok, oszlopfejlécek, kereső- és note-mezők alapbetűmérete megegyezik a névsoréval. A cím egy ponttal nagyobb, a számláló egy ponttal kisebb lehet. Az ElvUI fontfrissítése a létrehozott vezérlőkre is érvényesül; ismételt frissítés nem növeli tovább a méretet.

A `/mcr help` az ElvUI konfiguráció Súgó / Help oldalát választja. A 20 HU/EN fejezet tree-ben navigálható; minden olvasóoldalon látszik a nyelv és a keresés. A szülőpont is olvasható, üres találatnál külön tájékoztatás jelenik meg. Ismételt megnyitás nem csukja be a konfigurációt; harc alatti kérés harc után teljesül.

## Telepítés és ellenőrzési állapot

Bezárt kliens mellett a ZIP tényleges ElvUI_CarboniteRevisited, MCR_Items, MCR_Nodes és MCR_Transfer mappáit kell az Interface/AddOns alá másolni. ElvUI külön szükséges. WTF/SavedVariables törlése nem szükséges. Ez a kiadás nem települt automatikusan az élő kliensbe.

Az offline ellenőrzések sikeresek; pontos lista és eredmény a Development/GatherGuide_20261127 könyvtárban. A natív függvénytestekkel és widgetmodellel végzett próba nem a WoW renderere. Élő kliensbeli újrapróba szükséges: Guild/Raid kattintás, a sorok és note-szerkesztők láthatósága; jobb felső főgomb; + / - és Shift-kattintás; rejtett ikonok, combat/regen és reload. Két klienses térképi szinkron továbbra is külön élő próba.

Combat Graph: cím, Total/DPS/Peak/Time, tengelyek/rács. No damage recorded / Waiting for damage jelzi a saját/pet damage előtti állapotot. A slider az időskálát állítja, hosszú harcnál a friss minták láthatók. A grafikon bezárása nem állítja le a felvételt.

Guide célpontlista: kattints egy service kategóriára (Barber, Auctioneer, Banker, Mailbox, Trainer). Jobbra név/zóna/pozíció/útvonal oszlopok jelennek meg. Kattints a célpont sorára vagy ikonjára, vagy használd a Navigate nearest / Navigate selected gombot. Keresés név és zóna alapján. A Show On All Continents menüopció a lista kontinenshatárát is kezeli. Adat nélküli keresés, hiányzó kategóriaadat, pozíció és útvonal külön jelzést kap. A Guide csak saját navigációs célját cseréli, más waypointokat megőriz.

Gather: mind a nyolc kategória és alág a közös atlaszból böngészhető, a Resource categories útvonalon is. Herb -> Sungrass után zónaösszesítők látszanak; Navigate nearest minden látható zónát, Navigate selected a kiválasztott zóna teljes ponthalmazát keresi. Kategóriaszintű nearest is van. A nagy keresés megszakítható; megmaradnak a source/skill/realm szűrők és a térképi kapcsolók.
