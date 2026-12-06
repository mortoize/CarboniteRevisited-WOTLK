## Spellbook — 0.4.0-beta30: teljes csere

A saját Spellbook harcban is megnyitható és bezárható; nincs eredeti Spellbook fallback. A megszokott Spellbook/Pet billentyűk, microbutton, /mcr spellbook és /mcr spellbook pet az új felületet használják. A player és pet könyv külön előkészített oldallal rendelkezik. Harcban az oldal rögzített; az ikonok, a selfcast és a pet autocast használható. Keresés, szűrés, lapozás, ranknézetváltás, húzás és méretezés harc után folytatható. A Gyári könyv gomb és visszaállítási opció megszűnt. Harc végén bezárt ablak nem nyílik vissza. A részletes, aktuális HU/EN leírás az EC / Carbonite Revisited / Súgó oldalon található. Az alábbi beta29 leírás történeti; gyári fallbackre vonatkozó része már nem érvényes.

## Spellbook — 0.4.0-beta29

/mcr spellbook; pet könyv: /mcr spellbook pet. A megszokott gyári billentyűk és microbutton is működnek. Ikon: használat/húzás; név: teljes natív tooltip részletező. Keresés név/rank/kategória és pontos spellID szerint, 12-es lapozás, gyári/név rendezés, aktív/passzív és pet autocast szűrő. Az Összes rank a kliens CVar-ja. A szűrő Alkalmazásra lép életbe. Ctrl+F csak a nyitott panel keresőjét fókuszálja; Enter nem castol. A kereső kék fókuszkeretet és natív kurzort használ.

Harcban a gyári könyv érhető el. Az új ablak a natív secure state driverrel bezáródik, a kereső helyi kötése megszűnik; harc végén nincs önvisszanyitás. Gyári felület egyszer: /mcr spellbook native. Modul kikapcsolása, nyelv, kompakt nézet és mozgatók: EC / Carbonite Revisited / Spellbook. A három részletes HU/EN fejezet a beépített súgóban van. Teljes kliensújraindítás szükséges az új fájlok betöltéséhez. Natív render/cast/pet/drag/harc és teljesítmény élő próbája még szükséges.

# Carbonite Revisited - Használati útmutató

## Kezdés, telepítés és parancsok


A Revisited az eredeti WoW 3.3.5a klienshez és az ElvUI WotLK-változatához készült. Saját quest- és gatheringadatbázist tartalmaz. A működéséhez nem kell külön Questie, Carbonite vagy GatherMate; a régi teljes Carbonite-ot ne futtasd vele együtt. A már telepített MCR társmodulokat nem kell törölni egy főmodulos javítócsomag miatt.

Frissítéskor zárd be a játékot. A ZIP tényleges addonmappáját másold az Interface/AddOns alá, a meglévő azonos mappát felülírva. A WTF/SavedVariables fájlokat őrizd meg. Hibakeresés előtt készíthetsz másolatot róluk, de az addon újratelepítése nem indokolja a törlésüket. A forrásgyűjtemény nem az élő játék telepítése: a letöltött csomagot külön kell telepíteni.

/mcr: ElvUI beállítások. /mcr help: ez a kétnyelvű súgó. /mcr status: verzió és adatbázisállapot. /mcr map: térkép. /mcr quests: questnapló. /mcr buttons: minimapgombok mérete és távolsága. /mcr gather: gatheringbeállítások. /mcr quest ID: egy konkrét quest céljainak magyarázata. /mcr refresh: questhelyszínek frissítése. Az ElvUI /ec parancsával is megnyitható a Carbonite Revisited oldala.

A súgó nyelve a Help/Súgó oldalon választható. Ez a súgó nyelvét kapcsolja, nem fordítja le a teljes régi Carbonite felületet. A beállítások témák szerint csoportosítva érhetők el, külön haladó/legacy mód nélkül.


Útvonaltervezés: a Map / Use travel routing kapcsolóval a következő ismert portálhoz, hajóhoz, zeppelinhez, villamoshoz vagy repülőponthoz vezet. A /mcr route felsorolja az átszállásokat. A repülőmester térképét nyisd meg, hogy a karakter ténylegesen elérhető állomásai frissüljenek; a régi mentés önmagában nem igazolja ezeket. A becsült utazási költség nem menetrend vagy terepakadályokat követő útvonal. Ismeretlen összeköttetésnél a cél megmarad, de nincs félrevezető egyenes nyíl a másik kontinensre. A portálok iránya és frakciója számít; a Wintergrasp és Quel’Danas feltételes portáljait nem feltételezi elérhetőnek.


Épületek: a Cooking útvonalak 67 kereskedője és trainere közelében a nyíl az ismert járható átjárókat és lépcsőket követi. Nem a játék összes épületének lefedettsége. Több egymásra vetülő szintnél, ha a kezdőszint nem azonosítható, az utcáról, a bejárat előtt indítsd a követést. A modul nem talál ki emeletet. A már követett átjárók tartják meg a szintet. Ismeretlen vagy megszakadt beltéri út helyett nem rajzol falon át vezető nyilat.


## Első tíz perc: beállítási forgatókönyv

1. NYISD MEG ÉS ELLENŐRIZD
Belépés után írd be: /mcr status. Jegyezd fel a verziót és az adatbázisállapotot. A /mcr az ElvUI beállításait nyitja meg; a Carbonite Revisited alatt válaszd ki a feladatodhoz tartozó témát. A súgó angol vezérlőneveit szándékosan megtartjuk, hogy megtaláld őket az angol beállításfelületen.

2. TÉRKÉP ÉS KÖVETÉS
/mcr map: nézd meg, a jelenlegi zónád látszik-e. Hagyd megérkezni a karakterpozíciót. Mozdulj néhány lépést; bekapcsolt követés mellett a karakter környezete marad a térkép közepén. Ha kézzel elhúztad a térképet, ellenőrizd a térképmenü játékoskövetését. A nagyítás és a követés két külön beállítás.

3. OLVASHATÓ MEGJELENÍTÉS
A saját ablakok a profil fontját és a natív ElvUI stílust használják. A gombok, oszlopfejlécek és note/keresőmezők a névsor alapbetűméretével egyeznek. A címek egy ponttal nagyobbak, a számlálók egy ponttal kisebbek lehetnek. A Fonts and window style csoportban keresd a méret- és sortávolság-vezérlőket. Először egyetlen ablakon ellenőrizd a méretet; ne változtass egyszerre skálát, betűméretet és sormagasságot, mert nehezebb megállapítani az eredményt.

4. A SZÁMODRA FONTOS FUNKCIÓK
Questeléshez: Quests and tracker. Gyűjtéshez: Gathering, kezdetnek My professions. Ellenfelekhez: Punk detection, Enable detection és Show detection window. A két punkkapcsoló külön feladatot végez: a detektálás és a névsor láthatósága nem ugyanaz.

5. ELLENŐRZÉS ÉS MENTÉS
Állítsd helyre és zárold az ablakokat harcon kívül. Dalaranban a punkok próbájához ideiglenesen engedélyezd a sanctuary észlelést, majd a teszt után állítsd vissza a neked megfelelő értékre. Normál kilépéssel hagyd, hogy a kliens kiírja a beállításokat. Egy egyszerű méretváltoztatás miatt nem kell minden alkalommal újratölteni.

## Beállítástérkép: mit hol találok?

ELVUI
A saját ablakok a natív ElvUI skint és a profil fontját használják. Print diagnostic status: állapotkiírás hibajelentéshez. /mcr buttons: külön Minimap buttons oldal méret- és réscsúszkákkal. Launcher layout: a jobb felső ikontálca függőleges, vízszintes vagy rácsos elrendezése. Launcher grid columns: csak a Grid oszlopszáma. A régi skin/font kapcsolók helyett az ElvUI profilja az irányadó.

MAP AND MINIMAP
A térkép megjelenítése és működése, a natív minimap beillesztése és gombjai, valamint a Tracking HUD ide tartozik. A Tracking HUD az útirány/követés felülete; nem azonos a Punk detection ellenfélnévsorával. A térkép helyi jobb gombos menüjében is lehetnek az adott ablakhoz tartozó műveletek.

QUESTS AND TRACKER
Questadatok megjelenítése, Quest Watch és Quest Sounds. A questkövető sorainak olvashatóságát itt keresd, az általános ablakbetűket a Fonts and window style alatt. A /mcr quests a questnaplót nyitja; a /mcr quest ID egy adott quest céljainak diagnosztikája.

GATHERING ÉS PUNK DETECTION
A Gatheringben válassz forráskategóriát és szakmaszűrést. A Punk detectionben találod az észlelést, sanctuary tesztet, listaélettartamot, látható sorokat, méretezést és mentett támadókat. A Map appearance and manual alerts alcsoport a térképi megjelenítés és kézi jelzések vezérlőit tartalmazza.

FONTS AND WINDOW STYLE; GENERAL
Az előbbi betűk, skinek és információs ablakok; az utóbbi általános, menü- és harci beállítások csoportja. A pontosan elérhető kapcsolók a betöltött moduloktól is függhetnek.

SOCIAL AND SHARING; TOOLS AND MAINTENANCE
Közösségi/csapatablakok, kommunikáció és adatvédelem az elsőben; Guide, Favorites ahol elérhető, Modules és Reset a másodikban. A Reset karbantartó művelet, nem szokásos frissítési lépés. A Súgó / Help külön nyelvválasztót és fejezeteket kínál. Nincs Advanced/Legacy megjelenítési mód.

## Térkép, minimap és ablakkezelés


Az integrált minimap ugyanazt a natív Minimap frame-et használja a Carbonite térképében. Integrált módban az eredeti ElvUI-keret nem marad második minimapként látható; a Carbonite gombdokkolója összerendezi a gombokat. A scan belépés után néhány másodperces késéssel indulhat. A minimap és gombdokk átvételének ki-/bekapcsolása továbbra is reloadot igényelhet; ezek eltérnek a punkablak sor- és méretbeállításaitól.

Az első érvényes játékospozíciónál a térkép a jelenlegi zónára zoomol és a karakterhez középre áll, bekapcsolt követéssel. Ha közben a világtérkép nyitva van, ezt elhalasztja. A térkép jobb gombos menüjében a játékoskövetés és az automatikus skálázás külön funkció: a követés a középpontot, a skálázás a látható terület nagyságát befolyásolja. Ha a térkép rossz helyet mutat, ellenőrizd a követést, a kiválasztott zónát és a kézi térképmozgatást.

A dokkolt minimap mérete korlátos. A térképre illesztett natív overlay viszont világkoordinátákhoz igazodik; mérete a térkép zoomját követi, különben a terep és az ikonok elcsúsznának.

A punkablak mozgatása: /mcr -> Punk detection -> Lock window kikapcsolása, harcon kívül. A címsornál vagy szabad keretrésznél bal gombbal húzd a helyére, majd zárold vissza. A névsorok célzógombok. Az ablak skálája a saját ablakmenüben állítható; a Visible rows, Window width és Row height közvetlenül a Punk detection oldalon található. Ezek nem igényelnek reloadot. Harc közben a védett gombok geometriájának és célzásának módosítása halasztott.


ENHANCED SOCIAL: MOZGATHATÓ KÜLÖN ABLAK
A /mcr social közvetlenül megnyitja az enhanced social ablakot. A funkcióhoz a Social and sharing oldalon a Use enhanced social window legyen bekapcsolva; ennek kezdeti kapcsolása továbbra is reloadot kér. A Social window / Közösségi ablak csoportban Open és megerősítést kérő Reset window layout gomb is van.

Mozgatás: fogd meg a felső címsort. Átméretezés: húzd a jobb alsó fogantyút, vagy az ablak szélét/sarkát. A normál kiinduló méret 740×580 UI-egység; szokásos képernyőn a minimum 560×520, kisebb UI-területen ehhez igazodva csökken. A képernyőhatárhoz igazítás segít elkerülni az eltűnt ablakot. A natív ablakmenü zárolását fel kell oldani, ha nem tudod húzni. Harc alatt a mozgatás/átméretezés tiltott, a kért megnyitás vagy visszacsatolás harc után történik.

A Pals/Punks listák oszlopai követik az ablak szélességét. A Friends/Who/Guild/Chat/Raid oldalak tényleges átméretezéssel töltik ki a keretet; az oszlopok, a scrollterület és a látható sorok száma is igazodik. A betűméret változatlan marad. A belső duplikált X elrejtődik, a külső X és az Esc az ablakot zárja. A natív Friends ablak visszaadásakor az eredeti skála, horgonyok és close gomb visszaállnak.

Az egyedileg mentett méret és pozíció megmarad. Csak a felismerhető régi félképernyős alapméret kap egyszeri kompakt méretet; a pozíciója is megmarad. A Reset kifejezetten ezt az egy ablakot állítja középre és alapméretre, más térképet vagy quest/támadóhistoryt nem töröl. RUIS Carbonite positions modullal a NxSocial elrendezés továbbra is átvihető; ha a követőn visszaugrik a méret, az etalonon állítsd be és készíts új /ruis capture mentést.

SOCIAL BELSŐ PANELEK: A TELJES HELY HASZNÁLATA
A külső ablak átméretezését a Friends, Who, Guild, Chat és Raid tartalma is követi. Nem a betűket vagy a teljes Blizzard felületet nagyítjuk: a panel szélessége/magassága, az oszlopok, a scrollterület és a gombok horgonyai változnak.

A Guild és Who listák több függőleges hely esetén több sort mutatnak, legfeljebb 50-et; a görgetés natív marad. A guild játékosnézet és guild státusznézet külön sorpoolt használ. A Friends dinamikus listája a kliens saját mechanikáját használja, legfeljebb 64 újrahasznált sorhelyig. Az Ignore és Channel listák is a rendelkezésre álló területhez igazodnak. A gombok eredeti műveletei és jogosultságai megmaradnak.

A Raid oldalon a nyolc csoport két- vagy négyoszlopos rácsba rendeződik az ablak arányai szerint. A meglévő 40 játékosgomb a saját natív slotját követi; a drag/drop és a raidparancsok működése nem cserélődik le. Harc alatt nincs protected geometria-átrendezés, a frissítés harc után történik. Később betöltődő Blizzard_RaidUI esetén is felkerülnek a szükséges geometriahookok.

A natív ablak visszaadásakor az eredeti méretek, horgonyok, sorhatárok és scrollállapot visszaállnak; a bővített sorok rejtve maradnak a későbbi újrahasználatig. A karakter saját NxSocial méretét/pozícióját nem reseteljük, a meglévő RUIS Carbonite positions adapter továbbra is használható. Megnyitás /mcr social; a külső keret húzásával minden belső oldal elrendezése frissül.

SOCIAL FEJLÉCEK ÉS ÁTMÉRETEZŐFÜL
A Friends/Ignore/Pending belső fülek külön felső sorba kerülnek; a státuszvezérlő és a lista ez alatt marad. A guild offline-kapcsolója balra, a nézetváltó nyila és felirata külön jobb oldali helyre kerül. Az oszlopcímek és a sorok szövege azonos bal oldali horgonyhoz igazodik. Az örökölt ButtonText- és belső tabhorgonyok is újrarendeződnek, nem csak a külső gombkeretek.

Átméretezéshez húzd a jól látható jobb alsó fogantyút bal egérgombbal. Az elengedett méret a natív NxSocial elrendezésbe mentődik; a normál keret és címsor továbbra is használható. Zárolt ablaknál a húzófül sem módosít méretet. Harc alatt nem indít protected átméretezést, a folyamatban lévő méretezés lezárása szükség esetén harc után történik. A fogantyú egyetlen újrahasznált példány, nem keletkezik minden megnyitáskor új.

A pozíciót és az egyedi méretet a frissítés nem nullázza. A natív social ablak visszaadásakor az eredeti belső horgonyok és a szövegek igazítása is visszaáll. Frissítéshez nem kell mentést törölni. /mcr social nyitja az ablakot.

## Questek és gathering


A beépített questadatbázis referencia, a szerver questnaplója és készültségi válasza az aktuális állapot. Ismeretlen vagy hibásan illeszkedő objective nem kaphat egy másik célhoz tartozó pontot. A /mcr quest ID megmutatja, milyen cél vagy követelmény tartozik az adott questhez. Egyes célok eventindító pontok, tárgygyártás, reputáció vagy használati feltétel; ezekhez nem mindig tartozik ellenség-spawnpont.

A térképi objective-pont lehet több lehetséges forrás egyike. Egy lánc korábbi questjét az addon nem tekinti pusztán a lánc alapján bizonyítottan teljesítettnek. Zóna- és questváltozáskor a szükséges helyszínek frissülnek; az ismételt objective-számlálók nem indítanak folyamatos teljes adatbázis-újraépítést.

Gathering: a My professions mód a tanult szakmák alapján választ; All resources mindent, Choose categories kézi kategóriákat enged. Herbalism, Mining, Skinning, Fishing pools, Fishing waters, Material drops, Gas clouds és Treasure külön csoport. A Within my skill level a képzettség szerinti szűrés. A beépített pont lehetséges lelőhely, nem biztosan éppen ott lévő node. A saját sikeres gyűjtési megfigyelések realmenként elkülönülnek. A My observations only ezeket szűri. A korábbi importálási vagy törlési eszközöket ne használd pusztán egy verziófrissítéshez.


A /mcr farm 41809 a Gathering oldalon választott horgászmódot használja. A /mcr farm 41809 nearest a partokat és rajokat együtt rangsorolja, a /mcr farm 41809 schools csak halrajt keres. A /mcr farm stop leállítja ezt a célt. A csak területként ismert fogásnál a terület neve jelenik meg.

## Questmunka: célpontok és hibás markerek

INDULJ A SZERVER QUESTNAPLÓJÁBÓL
Vedd fel a questet, olvasd el a teljes szövegét és ellenőrizd a követelményt. A térképi jelölés tájékozódást segít: nem helyettesíti a szerver objektívállapotát. A begyűjtendő tárgy lehet több mob lootja, megvehető, elkészítendő vagy egy tárgy használatával létrehozható; ezek eltérő feladatok.

HA NINCS PONT
Futtasd: /mcr quest ID, az ID helyére a számszerű questazonosítót írd, például a quest linkjéből vagy ellenőrzött adatforrásból. Ne a quest nevét illeszd az ID helyére. Nézd meg, a feladat milyen objective-ot tartalmaz. Hiányzó/eltérő objective, eventfeltétel és egyszerű helyhiány más hibát jelent. A /mcr refresh újrafrissíti a questhelyszíneket; nem javítja ki magát a referencia-adatbázist.

HA ROSSZNAK TŰNIK A PONT
Hasonlítsd össze a zónát, a feladat lépését és a cél megnevezését. Több lehetséges spawn közül nem mind lesz aktív, az event helyén pedig lehet, hogy előbb beszélgetni vagy tárgyat használni kell. Privát szerver eltérő spawnja önmagában nem bizonyítja, hogy a referencia ugyanarra a szerverállapotra készült. Bizonytalan helyhez nem találunk ki koordinátát.

JÓ QUEST-HIBAJELENTÉS
Kell a quest ID és név, a napló pontos objective-szövege, a zóna és lehetőleg koordináta, a /mcr quest ID kimenete, valamint az elvárt és tényleges eredmény. Írd le, hogy a quest aktív, befejezett vagy leadott-e. Ha a questlánc előző tagjára hivatkozol, külön jelezd, mit igazolt a szerver és mit feltételeztél a láncból. Frissítéskor a questelőzményt ne töröld általános javításként.

## Gathering: értelmezés és beállítási példák

TERÜLETEK ÉS PONTOK
A több ismert előfordulással rendelkező questmobok és gyűjtendő questcélok a Carbonite eredeti területjelölését használják. A cloth és más mobdrop, valamint a Skinning lelőhelyei különálló, lehetséges előfordulási foltokként jelennek meg. A külön táborok közötti üres részt nem színezzük ki. A foltok közelítő határok, nem felmért járható útvonalak vagy garantált élő spawnok; emeletet a kétdimenziós adatokból nem állapítunk meg.

Az Every creature spawn bekapcsolásával a farmterület mellé az egyedi pontokat is megkapod. A vendorok, trainerek, egyetlen pozíciós questcélok, növények, ércek és halrajok pontos helyjelölők maradnak. A horgászterületek korábbi nevei és igazolt partpontjai változatlanok.

A tárgyhoz kért farmútvonal ismert spawnhoz közelít, majd a kijelölt területre érkezést jelzi. A kijelölés és a cél megmarad; ha kilépsz a területről, az útvonal visszatér. A keresést indító felület leállítása vagy új célja csak a saját farmcélt érinti. A területre érkezés nem teljesít questet: annak haladását továbbra is a játék közli.

KÉT ELTÉRŐ ADATFORRÁS
A beépített lelőhelylista lehetséges forráshelyeket mutat. A saját igazolt megfigyelés a sikeres gyűjtésből származó személyes adat, realmenként elkülönítve. Egyik sem garantálja, hogy a node most is ott áll: elvihették, más spawn aktív, vagy más a szerver kiosztása. A térképi sűrűség nem élő készletjelentés.

SZAKMÁHOZ IGAZÍTOTT NÉZET
Válaszd a My professions módot, ha a tanult gyűjtőszakmáid érdekelnek. A Within my skill level tovább szűrhet a képzettség szerint. Ha emiatt kevés a pont, ellenőrizd a szakmát és a képzettséget, mielőtt adatbázishibára gondolsz. Szakmaváltás után vizsgáld meg újra a szűrést.

TERVEZÉS ÉS SAJÁT TAPASZTALAT
Útvonal tervezéséhez az All resources vagy a Choose categories megfelelőbb lehet. Az utóbbi kézi kategóriaválasztás: Herbalism, Mining, Skinning, Fishing pools, Fishing waters, Material drops, Gas clouds és Treasure. Csak a saját igazolt helyeidhez válaszd a My observations only kapcsolót. Új karakteren/realmen a saját megfigyelési készlet kezdetben üres lehet; ez nem jelenti a beépített adatok hiányát.

MIÉRT HIÁNYZIK EGY PONT?
Először ellenőrizd a megjelenítési módot, kategóriát, képzettségi szűrést és a csak saját megfigyelések kapcsolót, majd a zónát és nagyítást. Egyszerre egy szűrőt változtass. A sikeresen begyűjtött, mégsem rögzülő node jelentéséhez írd le a node nevét, a realmet, zónát, koordinátát, szakmát és képzettséget. Importálás/törlés előtt gondold végig, melyik adatforrást akarod módosítani; normál verziófrissítéshez egyik sem szükséges.

## Punk detection, sorrend és class


Enable detection a főkapcsoló. A forrás a kliens által megfigyelt target, mouseover és hostile-player combat log; a meglévő Carbonite peerjelentések külön megfigyelési helyet adhatnak. Ez nem minden közeli játékost vagy stealth karaktert felfedő radar. A pontok közelítő észlelési helyek, nem az ellenfél élő GPS-koordinátái.

Sanctuaryban alapból nincs észlelés. A Detect in sanctuary areas too / Sanctuary teszt kapcsolóval Dalaranban is tesztelhetsz: jelölj ki egy ellenkező frakciójú játékost vagy vidd fölé az egeret. A friendly város nem sanctuary-tiltás: Stormwindben az észlelés a saját PvP flagtől és az ellenfél pillanatnyi támadhatóságától függetlenül működhet. Saját frakciójú duel-célpont és NPC nem lesz ebből punk.

Dungeon- és raid-instance-ban, BG-ben, arénában és combat státuszú szervezett világ-PvP területen a funkció automatikusan tiltott, sanctuary tesztkapcsolóval sem írható felül. Az aktív észlelések törlődnek, a mentett támadók és kézi jegyzetek megmaradnak. Kilépés után az eredeti beállítás szerint működik; a szabad világban a party/raid tagság önmagában nem tiltja. Az aktív lista alapból 20, legfeljebb 50 játékos. A TTL alapból 60 másodperc: a friss észlelés meghosszabbítja, a nem észlelt régi játékos kiesik. A kézzel mentett punkjegyzetek nem törlődnek ettől.

A HUD a legközelebbi rendelkezésre álló távolságtartományokat teszi előre. Egyezésnél név szerinti ABC, majd az első észlelés ideje dönt, régebbi előbb. A csak alsó távolságkorláttal ismert játékosok a véges tartományok után, a teljesen ismeretlenek a végére kerülnek. A 3.3.5 kliens nem ad minden ellenfélről pontos távolságot: combat-log-névhez unit token nélkül ez sokszor nem állapítható meg. Az addon meglévő LibRangeCheck könyvtárból olvas tartományt, nem talál ki méter/yard értéket. Harcban a secure célzógombok sorrendjének tényleges újrakötése harc végéig vár, hogy a kiírt név és a kattintási cél ne csússzon szét.

A class target/mouseover esetén UnitClass alapján ismert. Combat logból észlelt GUID esetén a GetPlayerInfoByGUID automatikusan próbálja feloldani, kattintás és inspect nélkül. Ha a kliens még nem tudja, rövid, korlátos újrapróbálás történik; ismeretlen class-t nem talál ki. Nincs hostile inspect vagy GS/GLS próbálkozás.


## Punk beállításreferencia és minták

ÉSZLELÉS ÉS MEGŐRZÉS
Enable detection: főkapcsoló, alapból be. Kikapcsolva a támadómentés és figyelmeztetés sem működik. Show detection window: csak a külön névsor láthatósága. Detect in sanctuary areas too: alapból ki; Dalaran és más sanctuary területek engedélyezése, dungeon/raid-instance és BG/aréna tiltását nem oldja fel.

Maximum tracked players: 1–50, alapérték 20. Ez az aktív észlelések korlátja, nem a képernyőn megjelenő sorok száma. Expire after inactivity: 10–180 másodperc, alapérték 60. A legutóbbi észlelés óta számít; új megfigyelés frissíti. Betelt aktív listánál a régebben észlelt rekordok kerülnek ki előbb. A lista kapacitás szerinti ritkítása és a HUD távolság szerinti rendezése külön szabály.

MEGJELENÍTÉS
Visible rows: 1–30, hiányzó korábbi értéknél 5. Window width: 100–400, alapérték 160. Row height: 12–28, alapérték 14. Ezek ablakon belüli méretek; a képernyőn látható nagyságot az ablak/UI skálája is módosítja. A hosszú név levágódhat, nem több sorba törik. A nagyobb sormagasság önmagában nem választ nagyobb betűtípust.

PÉLDA: KIS ABLAK, TÖBB AKTÍV NÉV
Maximum tracked players = 20 és Visible rows = 5 esetén legfeljebb 20 aktív megfigyelés maradhat meg, de a HUD legfeljebb az első ötöt rajzolja. Ez nem elveszett adat. Ha Maximum tracked players = 3 és Visible rows = 10, három különböző aktív játékosból nem lesz tíz kitöltött sor. Az ablak nem ígér helykitöltő tíz sort.

PÉLDA: OLVASHATÓ NÉVSOR
Harcon kívül válassz például 220 szélességet és 18 sormagasságot, majd figyeld meg néhány hosszabb néven. Csak ezután állíts skálát vagy betűméretet. Lock window kikapcsolásával mozgasd a címsornál, aztán zárold. Harc közben várd meg a combat végét: a secure célzógombok elrendezése addig változatlan maradhat. A méret új értékének alkalmazásához normál esetben nincs reload.

## Dalaran-teszt és a jelzések ellenőrzése

1. Harcon kívül, BG-n és arénán kívül nyisd meg a Punk detection csoportot. Enable detection és Show detection window legyen be, a sanctuary kapcsolót is engedélyezd. Dalaranban ez utóbbi nélkül a lista hiánya szándékos.
2. Jelölj ki egy látható, ellenkező frakciójú játékost, vagy vidd fölé az egeret. A kliens target/mouseover adatait használjuk; nem kell rákattintani a punkablak sorára a class kiderítéséhez. Várj röviden az esemény- és listafrissítésre.
3. Nézd meg a nevet és a classt. Ha class még nincs, a kliens GUID-feloldása nem feltétlenül kész. Távolság csak akkor rendezhető hasznosan, ha az adott unit tokenhez a rendelkezésre álló tartománykönyvtár adatot ad. Két ismeretlen távolságú név ABC sorrendje nem bizonyít hibás közelségi rangsort.
4. Méretezd és mozgasd az ablakot harcon kívül. Az első névnek a kereten belül, a címsor alatt kell kezdődnie. Nézd meg rövid és hosszú nevekkel, több sorszámmal és a saját UI-skáládon is. Eltérésnél képernyőkép, verzió, szélesség/sormagasság/sorszám és skála segíti a javítást.
5. Az elévülés próbájához vedd le a targetet és ne tartsd az egeret a játékoson. Ha más észlelési forrás továbbra is látja, az idő frissülhet. A TTL nem attól indul, amikor a nevet először megláttad.

MIT NEM TESZTEL EZ?
Egy békés dalarani célpont nem lesz automatikusan mentett támadó. A támadóhistoryhoz saját karakteredet célzó, megfelelő ellenséges játékosesemény kell engedélyezett területen. NPC-támadás, mások harca vagy BG-s sebzés erre nem megfelelő próba. A sima észlelés chatüzenete nem azonos a mentett támadó helyi Raid Warningjával.

RW-PRÓBA
Korábban már igazoltan elmentett támadó újabb helyi észlelésekor legyen bekapcsolva a Raid Warning for saved attackers. Vedd figyelembe a személyenkénti és globális cooldown-t, valamint a kliens hangbeállításait. Nincs mesterséges támadó-bejegyzést létrehozó tesztparancs ígérve. A teszt után a sanctuary kapcsolót igény szerint állítsd vissza.

## Támadólista és Raid Warning


A saját karaktert ért hostile player támadás mentett támadót hoz létre GUID alapján. Ide tartozik többek között az ütés, lövés, sebző spell/DoT, miss, drain/leech, interrupt és debuff. Heal, NPC és két másik játékos egymás elleni harca nem jelöl meg saját támadót. Pet/guardian tulajdonost nem talál ki a forrásból.

Újabb helyi észlelésnél a mentett támadó erős Raid Warning üzenettel és hanggal jelezhet. Ez csak a saját képernyődre kerül; nincs raid chat-küldés. A cooldown alapból 60 másodperc támadónként, globálisan legalább 5 másodperc két riasztás között. A Raid Warning for saved attackers kapcsolóval a jelzés kikapcsolható, a cooldown 30–300 másodperc között állítható.

A Saved attackers listában áttekinthető és a Forget selected attacker gombbal egyenként törölhető a history. Alapból 200, legfeljebb 500 mentett támadó van, külön az aktív 20-as listától. A mentés karakterenként és realmenként elkülönül, kilépés után is megmarad. BG/aréna belépés nem törli, de ott nincs új támadómentés vagy warning.


## Mentések, frissítés és biztonságos karbantartás

FRISSÍTÉS MENETE
1. Lépj ki a játékból. 2. Készíts másolatot a személyes WTF/SavedVariables mentésekről, ha visszaállítási pontot szeretnél. 3. A ZIP tényleges addonmappájával írd felül az azonos nevű mappát az Interface/AddOns alatt. 4. Indítsd a klienst, ellenőrizd az AddOns-listát és a /mcr status verzióját. Ne legyen véletlenül AddOns/ElvUI_CarboniteRevisited/ElvUI_CarboniteRevisited dupla könyvtár.

MI MARAD MEG?
A fő SavedVariables-nevek: MCRLegacyData, MCRCombatOpts, MCRMapOpts és MCRGatherDB. A karakterhez tartozó nevek: MCRCharacterData és MCRPunkAttackers. A fájlban több változó is lehet; nem mindegyik név külön fájlnév. Az aktív punkészlelések rövid életűek, a mentett támadók tartósak. A kézi punkjegyzet külön adat a támadóhistorytól. A Forget selected attacker nem általános beállításreset.

MIÉRT KELL BEZÁRNI A KLIENST?
A kliens kilépéskor menti a memóriában lévő állapotát. Nyitott játék mellett kézzel átírt SavedVariables fájlt visszaírhat. A frissítés és a személyes adatvisszaállítás ezért bezárt klienssel történjen. Normál beállításmódosítást a felületen végezz.

RESET ÉS VISSZAÁLLÍTÁS
A Tools and maintenance resetműveleteit csak a kívánt hatás ismeretében használd. Egy elcsúszott ablak miatt előbb a zárolást, pozíciót, méretet és skálát ellenőrizd. Teljes WTF-törlés nem szokásos javítás. Korábbi kódcsomag visszamásolása nem állítja vissza automatikusan a személyes adatok korábbi állapotát; arra a saját mentésed szolgál. Ne keverd a régi teljes Carbonite runtime-ját a Revisiteddel.

KARAKTERELRENDEZÉS ÉS ROLEUISYNC
A Tools and maintenance / Eszközök és karbantartás oldalon a Source character listából realm.karakter szerint válassz forrást, majd Import window layout. A megerősítés után reload történik. Ez ablak-, lista- és eszköztárelrendezést másol külön táblákba; quest, taxi, node, social és támadóhistory nem kerül át. Későbbi mozgatás nem módosítja a forráskarakter mentését.

RUIS-követőnél a kézi Carbonite importot a következő RUIS alkalmazás felülírhatja. Tartós etalonhoz a közös forrás karakteren/talenten készíts mentést. A Carbonite positions és Carbonite Revisited settings modul COMMON módban a common source etalonját használja. Hiányzó snapshot esetén a státusz most megnevezi a hiányzó modult; nem állít teljes visszaállítást. A punk kapcsolók, limit, TTL, figyelmeztetés és HUD-méret is átvihető. A valódi támadólista és személyes történet helyi marad.

Mortoize -> Khamadore tank példa: Mortoize 1. talentjén a RUIS áttekintésében oldd fel a Tank/DPS etalont. A /ruis wa save all az ÖSSZES WA geometriáját menti és publikálja; az előző csoportkijelölést nem törli. Ez explicit master-művelet, nem automatikus mentés, és zárolt etalonnál megáll. Ezután /ruis capture menti a többi modult, köztük a Carbonite-ot. /reload vagy kijelentkezés írja lemezre. Khamadore tank talentjén /ruis apply, majd ha kéri, /reload. A WA triggerek, scriptek és load szabályok nem változnak. Új import eltérő UID-jaihoz a külön /ruis wa restore használható, a szigorú automatikus UID-egyezés megmarad.

## Hibaelhárítás tünetek szerint

NEM LÁTSZIK A MODUL / RÉGI VERZIÓ TÖLTŐDIK
Ellenőrizd az AddOns-listában az ElvUI-t és a Revisitedet, a tényleges kliens telepítési útját, a ZIP kicsomagolási szintjét és a /mcr status verzióját. Másik WoW-mappa frissítése nem módosítja az éppen indított kliens addonállományait.

DUPLA VAGY ROSSZ MÉRETŰ MINIMAP
Ellenőrizd, integrált módot használsz-e és más addon is átveszi-e a natív minimapot. A minimap-tulajdonos váltása újrainicializálást/reloadot igényelhet. A gombok felderítése belépés után késhet. Ne módosíts egyszerre több addon minimapkezelésén. Ha a térkép nem téged követ, külön a follow módot ellenőrizd; ez nem ugyanaz, mint a minimap mérete.

NINCS PUNK / ELTŰNT A LISTA
Főkapcsoló, Show detection window, sanctuary kapcsoló és BG/aréna státusz az első ellenőrzés. Utána legyen friss ellenkező frakciójú target/mouseover megfigyelés. A TTL lejárta és a kapacitáskorlát szándékosan csökkenti az aktív listát. A támadóhistory megléte nem jelenti, hogy az illető jelenleg észlelhető.

CLASS VAGY TÁVOLSÁG HIÁNYZIK
Class: a kliens nem oldotta fel a GUID-ot, az addon nem talál ki értéket. Távolság: a combat log neve önmagában nem unit token; a tartománykönyvtár sem tud minden játékosra adatot adni. Ezeket nem oldja meg egy hostile inspect. Harcban a rendezés késhet a név/célpont összerendelés védelme miatt.

NINCS RW VAGY HANG
Az illető valóban szerepel a Saved attackers listában? Új helyi észlelés történt? A warning kapcsoló be van kapcsolva, letelt a személyes és az 5 másodperces globális cooldown, nem tiltott a terület? Hangnál a kliens hangbeállításait is vizsgáld. A helyi RW-hez nem kell raidjogosultság, és nem kerül üzenet a raid chatbe.

ELCSÚSZOTT SOROK / NEM VÁLTOZIK A MÉRET
Ellenőrizd a verziót és várd meg a combat végét. Harcon kívül változtass egy méretértéken, majd nézd meg a címsor és az első sor viszonyát. Hibajelentéshez teljes ablakos screenshot és a méret/skála értékek kellenek. A 0.3.7 javítása nem reseteli a mentett ablakpozíciót.

AKADOZÁS VAGY LUA-HIBA
Az első teljes stack trace, időpont, helyzet és verzió a kiindulás. Írd le, induláskor, zónaváltáskor, harcban vagy konfiguráció megnyitásakor történt-e. Ugyanannak a hibának a több száz ismétlése önmagában nem mutatja az okát. A SpecializedAbsorbs fájlra mutató stack más addon beágyazott könyvtárából is jöhet; a fájlútvonalat is őrizd meg.

## Fogalomtár és működési határok

AKTÍV ÉSZLELÉS: frissen megfigyelt játékos átmeneti rekordja. TTL és létszámkorlát vonatkozik rá.
MENTETT TÁMADÓ: saját karaktered elleni megfelelő játékostámadás tartós GUID-os rekordja. Nem az aktív lista másolata.
KÉZI PUNKJEGYZET: kézzel fenntartott személyes megjegyzés; nem keverendő az automatikus támadóhistoryval.
GUID: a kliens játékosazonosítója; a tartós támadóazonosítás nem csupán névegyezés.
UNIT TOKEN: a kliens által lekérdezhető egység, például target vagy mouseover. Egy chatben/combat logban szereplő név önmagában nem ilyen egység.
TTL: az utolsó észlelés utáni élettartam; friss adatnál újraindul.
COOLDOWN: két ismételt figyelmeztetés közti minimumidő; nem listaélettartam.
SANCTUARY: kliens által sanctuaryként jelzett terület, például Dalaran; nem minden baráti város ilyen.
SECURE / COMBAT LOCKDOWN: a kliens védett célzógombokra vonatkozó harci korlátozása. A geometria/célkötés módosítását ilyenkor elhalasztjuk.
RANGE BRACKET: becsült tartomány, nem garantált pontos yard. Az ismeretlen érték nem nulla távolság.
PEERJELENTÉS: más Carbonite-felhasználótól kapott megfigyelés. Nem bizonyítja, hogy a te kliensed most ugyanott látja az ellenfelet, és nem helyettesíti a helyi GUID-os támadóazonosítást.

AMIT A RENDSZER NEM ÍGÉR
Nincs korlátlan környékletapogatás, stealth-felfedés vagy minden névhez élő koordináta. Nincs ellenséges inspect, GS/GLS kérés vagy GearScoreLite-függőség a punkfunkcióhoz. A referencia-node nem garantált spawn; a questmarker nem bizonyít szerveroldali teljesítést. A súgó nyelvváltója csak a súgót fordítja. Az offline teszt a kódviselkedést ellenőrzi, nem helyettesíti a saját kliensbeli megjelenítés, hang és harci működés kipróbálását.

## Beállítások és hibakeresés


A beállítások rendes témacsoportokban vannak: térkép és minimap; questek és követő; gathering; punk detection; betűk és ablakstílus; közösségi megosztás; általános működés; eszközök és karbantartás. Nincs külön Advanced/Legacy kapcsoló: ami támogatott, a hozzá tartozó csoportban elérhető. A saját felületek a natív ElvUI skint és a profil fontját használják. A vele ütköző régi fontface- és skinválasztók le vannak tiltva. A betűméret és sortávolság ettől külön maradhat állítható.

A kötelezően tiltott BG-punk kapcsolók, duplikált sanctuary-vezérlő és figyelmen kívül hagyott régi questhistory-kapcsoló kikerült. A beállításértékek nem lettek tömegesen törölve. A reset és a valóban új inicializálást igénylő opciók az Eszközök és karbantartás témakörben találhatók. Csak az explicit reloadot igénylő beállításoknál indokolt a /reload.

Ha nincs punkablak: ellenőrizd a főkapcsolót, Show detection window, sanctuary/BG státuszt, a friss észlelést és a maximális sorok számát. Ha harcban vagy, a célzógombok újrarendezése késhet. Ha hiányzik class vagy távolság, az lehet kliensadat-hiány. Ha Lua-hiba jelenik meg, az első teljes stack trace-et és a verziót küldd el; a kétszázadik ismétlődés önmagában kevésbé informatív.

A SpecializedAbsorbs könyvtár hibája külön harmadik fél komponensből is jöhet. A hozzá adott javítócsomag az érintett könyvtárfájlokat frissíti, nem írja át globálisan a WoW UnitHealthMax függvényét. A Carbonite- és librarycsomagok telepítése után a hangot, secure viselkedést és a tényleges elrendezést élő kliensben is ellenőrizni kell.


## Beviteli mezők: aktív keret és kurzor

AKTÍV BEVITELI MEZŐK
A kattintással vagy billentyűvel tényleges fókuszt kapott szerkeszthető mezőt tartós Mortoize-kék (76b8e7) keret jelzi. A beviteli pontot a WoW saját villogó kurzora mutatja; a támogatott klienshívással 0,5 másodperces ütemet kérünk. A puszta egér-rámutatás nem jelenti a mező aktiválását. Egyszerre a ténylegesen fókuszos mező kap aktív jelzést. A visszatérő layout/stílusfrissítés nem indítgatja újra a kurzor ütemét.

LEFEDETTSÉG
A közös kezelés a saját Guild keresőre, MotD/Public/Officer/Guild Info mezőkre, Favourites szerkesztőkre és keresőre, a Filter ablak mezőire, a Guide és questlisták régi keresőire, valamint a régi Carbonite szerkesztő-felugrókra vonatkozik. Többsoros görgethető mezőnél a látható viewport kap keretet, a háttér nem takarja el a szöveget. Az EC egysoros/többsoros inputjai, a csúszkák közvetlen számszerkesztői, a Carbonite színválasztójának R/G/B/HEX/alpha mezői és a Carbonite minimapgomb mozgatójának rács/X/Y mezői is ide tartoznak. A Social natív szerkesztői csak a Carbonite tulajdonában lévő nézetben kapják ezt a jelzést.

FÓKUSZVÁLTÁS ÉS MENTÉS
Fókuszvesztéskor, tiltáskor, bezáráskor és egy widget újbóli felhasználásakor az eredeti/profil szerinti keret áll vissza, az eredeti átlátszósággal. Fókusz vagy keretszín megváltozása önmagában nem ment adatot. A kijelölés, másolás, gépelés és az adott mező Enter/Escape/OK/Mégse működése változatlan. Guild note-ot továbbra is csak a meglévő explicit mentéssel írunk. A fókuszkeret nem új kattintást elfogó réteg, és nincs folyamatos kurzorfigyelő polling.

ELLENŐRZÉS
Kattints két szomszédos mezőre, írj és jelölj ki szöveget, majd próbáld az Escape-et, bezárást és újranyitást. Ellenőrizd a Guild Info és Favourites hosszú szövegén a görgetést is. A natív kurzor tényleges villogását és a kattinthatóságot játékban kell ellenőrizni; az offline widgetpróba a Lua-kódot és a kért C-hívásokat igazolja.

## Térképpozíció, zóna és instance-szint

SAJÁT HELYZET ÉS NÉZET
A saját helyzet nem azonos a böngészett térképpel. A játékosmintát a tényleges zónában olvassuk, majd visszaállítjuk a böngészett natív térképet és szintet. A nyitott Blizzard World Map böngészését nem írjuk felül.

ÉRVÉNYTELEN VAGY RÉGI ADAT
A 0,0 vagy hibás minta nem élő pozíció: ilyenkor a saját nyíl rejtett, a követés és a navigáció megvárja az érvényes mintát. A /mcr status kiírja a zónát, a mintavétel térképét, a szintet és a pozíció állapotát. Zónaváltás vagy teleport után először ezeket ellenőrizd.

PARTY ÉS RAID
A saját pozíció és a csoporttagok adatai külön forrásból származnak. A Carbonite üzenete megtartja az eredeti formátumát; a fogadó kezeli a szóközzel kitöltött számokat és az instance-szintet is. Egy másik szinten lévő tag nem kerül az aktuális szint azonos XY pontjára. A lejárt peerpozíció nem jelenik meg élőként.

INSTANCE-KÖVETÉS: THE CULLING OF STRATHOLME
A natív instance-térkép szintjét külön ellenőrizzük a böngészett szinttől. A CoT két térképlapjának eltérő eltolását a saját karakter, party/raid jelölői, a középre igazítás és a mentett célpontok is követik. Követés bekapcsolva a nagy térkép visszatér az aktuális szintre; az automatikus nagyítás kikapcsolása mellett a méretarány megmarad, a szintváltáskor a középre igazítás működik. Kikapcsolt követésnél és húzás közben a választott térképszint megmarad. A nyitott Blizzard-térképet nem állítgatjuk. Stabil instance-ban a fizikai szint ellenőrzése legfeljebb fél másodperc után megismétlődik; zóna-, subzone-, file- és szintválasztás változása azonnal érvénytelenít. Érvénytelen vagy nem támogatott szinten nem készül igazolt pozíció.

Ha a nagy térkép ismét eltér a minimaptól, az instance-ban futtasd a /mcr status parancsot. A Map sor a real/view/sample/floor/ready/issue állapotot, az Instance sor a natív térképfile-t, a kiválasztott szintet, az artwork azonosítót és a követés/automatikus nagyítás beállítását mutatja. Az artworknek a fizikai instance-hoz kell tartoznia követéskor. A tesztek offline modellek; az adott szerver/kliens élő mapválaszai külön ellenőrzendők.

## Minimap: gombméret, térköz és ikontálca

JOBB FELSŐ SAROK
A nagy Carbonite gomb alapból külön, a képernyő jobb felső sarkában jelenik meg. Bal kattintás: térkép; jobb kattintás: natív Carbonite menü; középső kattintás: Guide. A térkép bezárása nem rejti el.

MOZGATÁS ÉS POZÍCIÓ
A /mcr buttons oldalon kattints a Move buttons gombra. Az ElvUI mozgatómódjában húzd a Carbonite buttons horgonyt, majd kattints a natív Lock gombra. A nagy C és az ikontálca együtt mozog. A hely az ElvUI profilban mentődik. A Reset button position csak a helyet állítja vissza jobb felülre; a Reset button layout a méretet/rést/alakot. Harcban a mozgatás tiltott. A bal és alsó képernyőrészben a tálca a szabad, belső oldal felé nő.

MINIMAP BUTTONS BEÁLLÍTÓOLDAL
A /mcr buttons közvetlenül az ElvUI Carbonite Revisited / Minimap buttons oldalát nyitja. Ugyanez az oldal a /mcr konfigurációban is kiválasztható. Az Icon size az összefogott ikonok mérete: 16–48, alapból 28 UI-egység. A Gap between icons a gombkeretek szélei közötti rés: 0–20, alapból 0. A Gap below Carbonite a főgomb alatti rés: 0–32, alapból 0. A Carbonite button size a nagy C mérete: 28–64, alapból 44. Nincs hozzáadott rejtett keretmargó. Példa tömör oszlopra: Icon size 28, mindkét Gap 0, Carbonite button size 44.

ELRENDEZÉS
A Launcher layout alapértéke Vertical (down): az ikonok lefelé követik egymást a C alatt. Horizontal (left) balra futó sort ad; Grid módban a Launcher grid columns választja az oszlopszámot, 1–6 között, alapból 4. Az oszlopválasztó csak Grid módban aktív. Képernyőszélen új oszlop balra vagy új sor lefelé folytatódik. A látható ikonok sorrendje stabil; rejtett vagy eltávolított gomb nem hagy üres helyet. A térképi pin/POI/node/quest jelölők nem addongombok.

ALKALMAZÁS ÉS VISSZAÁLLÍTÁS
A változtatás harcon kívül rögtön látszik, reload nem kell. Harcban a profilérték módosul, a gombok geometriája harc után frissül. A méret és az elrendezés ElvUI-profilonként mentődik. A Reset button layout visszaállítja a méreteket, réseket és a függőleges elrendezést, de megtartja az ikonok sorrendjét, a tálca nyitott állapotát és a megjelenítési preferenciákat. A régi dockSide/oszlopszám/térköz adatok megmaradnak, az új tálcát az itt látható vezérlők kezelik.

NYITÁS ÉS MEGJELENÍTÉS
A + nyitja, a - csukja a tálcát. Ugyanez Shift + bal kattintással elérhető a nagy Carbonite gombon. A tálca alapból nyitott, a választást megjegyzi. A főgomb, a nyitógomb és a tálca mögött nincs fekete panelháttér. A Hide launcher tray a tálcát és nyitógombját rejti el; a főgombhoz külön Show Carbonite minimap button opció tartozik. A gombkezelés kikapcsolásakor az eredeti parent, horgony, scale és réteg visszaáll. A /mcr status kiírja a beállított méreteket és távolságokat is.

AUTOMATIKUS GOMBSORREND
A nagy Carbonite gomb külön marad. Közvetlenül alatta az óra az első, normál profilfonttal és saját mérettel; nem kerül az apró ikontálcába, összecsukáskor is látható marad, ha a natív óra engedélyezett. Az ikontálca sorrendje: Calendar, Map, Mail jelző, Dungeon Finder jelző, saját Mortoize addonok, majd a többi launcher. A nem látható Mail/Dungeon Finder vagy más gomb nem foglal helyet. Amikor újra megjelenik, visszakapja a megfelelő elsőbbséget.

A saját addonok felismerése a tényleges launcher/broker nevek és a Mortoize névcsalád alapján történik, nem minden ElvUI plugin kap automatikus elsőbbséget. Ide tartozik például GRM, GearLens, GuildDKP, Auctions, Raid Cooldowns, Raid Fails és DeathRollMate, ha az ikonjuk látható és begyűjthető. Nem készül új ikon olyan addonhoz, amelyik nem ad launchert.

Az egyes csoportokon belül a korábbi mentett sorrend megmarad. A később betöltött saját ikonok is a többi addon elé kerülnek; újraolvasás és profilváltás nem keveri össze őket. Az automatikus elsőbbség minden layoutban és profilban érvényes. Vertical esetén az első ikonok lefelé követik egymást; Horizontal/Grid azonos logikai sorrendet tart, a képernyőszélen a meglévő tördeléssel. A méret, térköz, pozíció és átlátszó fogadóháttér megmarad. Harc alatti átrendezés későbbre halasztódik; a natív kattintások és jelzőállapotok nem változnak.

## Guild: Rang és Zóna, MotD és note-szerkesztés

MEGNYITÁS ÉS NÉVSOR
/mcr guild vagy /mcr social, majd Guild. Name, Class, Level, Rank, Zone és Status egyszerre látszik; a Rang és Zóna között nem kell váltani. A fejlécgombok rendeznek, a kereső névben, classban és rangban keres. Prev / Next lapoz; a méretgomb 10/25/50/100 között vált. A Filter az oszlopok szerint szűr, a teljes névsoron; Apply alkalmaz, Clear filters töröl. A Status fejléc is rendez: növekvő, csökkenő, eredeti sorrend. Az Offline kapcsoló megmutatja a rendelkezésre álló offline adatokat. A korábbi zóna ilyenkor last known jelölésű, nem élő helyzet.

GUILD MOTD
A Guild MotD a névsor fölött olvasható. Közvetlenül módosítható mező, Edit gomb nélkül. OK vagy Enter ment, Cancel vagy Escape elvet. A natív korlát 128 karakter. Szerkesztés kizárólag CanEditMOTD jogosultsággal lehetséges. A program nem a rang nevéből találja ki ezt.

GUILD INFO
A Guild Info gomb külön, a Social mellé nyíló sidekick panelt nyit. Minden guildtag olvashatja; CanEditGuildInfo joggal közvetlenül szerkeszthető, legfeljebb 500 karakterben. Az Enter új sort szúr be, az OK ment, Cancel vagy Escape elvet. Az X csak ezt a panelt zárja; a névsor látható marad, a tag szerkesztőjének piszkozata megőrződik. A piszkozat bezárás után is megmarad ugyanebben a munkamenetben. A Refresh friss adatot kér. Betöltéskor még nincs mentési lehetőség; a valóban üres szöveg külön jelzést kap. A Member details, Guild Info, Guild Log és Filter egymást váltó sidekickek; az egyik megnyitása nem menti a másik piszkozatát. A Social bezárásával a sidekick is eltűnik.

GUILD LOG
A Guild Log gomb a játék saját guildeseményeit kéri le: invite, join, promote, demote, remove és quit. Az újabbak felül jelennek meg. Prev/Next lapoz, az oldalméret a közös 10/25/50/100 értéket követi, a szöveg görgethető. Refresh újra lekéri; a betöltés, a válaszhiány és az üres napló külön jelzett. A napló csak olvasható.

GUILD NOTE ÉS OFFICER NOTE
Kattints a tag nevére vagy a Member details gombra: külön sidekick nyílik a tag adataival, Whisper/Invite és note mezőkkel. A Guild Note (Public Note) és Officer Note külön, azonnal szerkeszthető mező, Edit gomb nélkül. Az OK vagy Enter ment, a Cancel vagy Escape elveti a piszkozatot. Mindkét natív korlát 31 karakter. Az Officer Note olvasásához CanViewOfficerNote, írásához CanEditOfficerNote kell; a Public Note CanEditPublicNote jogot használ. Jogosultság nélkül a privát tartalom nem látszik. A class-, spec-, spell- és itemnevek eredeti angol elnevezése megmarad.

PISZKOZAT ÉS MENTÉS
A piszkozat az adott guildhez és valódi karakterhez kötődik. Rendezés vagy másik tag kiválasztása nem irányítja át másik játékosra. A Cancel vagy Escape elveti a kiválasztott piszkozatot; gépelés önmagában nem ír a guildbe. Az OK/Enter előtt frissen ellenőrizzük a jogot, a tagot és az eredeti szöveget. Közben más által módosított note nem íródik felül csendben. Mentés után a szerver visszaigazolására várunk; timeout esetén frissíts, nincs automatikus újraküldés. A piszkozatok memóriában vannak, reloadra nem mentődnek.

PÉLDA
Válaszd ki a tagot, írd át közvetlenül a Public Note mezőt, majd OK vagy Enter. Várd meg a Saved állapotot. Az Officer Note külön mező; a kettő mentése nem közös művelet.

## Raid: csoportok áthelyezése és játékoscsere

MEGNYITÁS
/mcr raid vagy a Social Raid füle. Nyolc, legfeljebb öt játékost tartalmazó csoport látszik. Keskeny ablaknál a rács két oszlopos, görgethető; a nevek nem zsugorodnak olvashatatlanra. L: raid leader, A: assistant, MT: Main Tank, MA: Main Assist. Nem következtetünk healer/DPS szerepre pusztán a classból.

ÁTHELYEZÉS ÉS CSERE
Kapcsold be az Edit groups módot. Húzd a játékost egy másik csoport üres helyére az áthelyezéshez; egy másik játékosra húzva helyet cserélnek. A csoporton belüli sorindex nem külön raidbeállítás. Húzás nélkül: kattints a játékosra, válassz Group célcsoportot, majd Move. Tele csoportnál válassz Swap with partnert, majd Swap. Öt főnél nagyobb csoport nem hozható létre.

JOG ÉS VISSZAIGAZOLÁS
A raid leader és assistant szerkeszthet, a többi tag megtekint. Minden művelet előtt újraolvassuk a névsort és az aktuális indexeket. A kijelölt játékos valódi azonosítója számít, nem egy korábban eltárolt raid1 index. A panel a RAID_ROSTER_UPDATE visszaigazolását várja; közben nincs második író művelet. Ez a Social editor harcon kívül szerkeszt; a védett geometria is harc után frissül.

NORMÁL PARTY
A normál party egyetlen ötös csoport. A party leader Convert to Raid művelettel alakíthatja raiddé, ha a natív szint- és LFG-feltételek ezt engedik. A többi partytag nem konvertálhat. A Ready check és Raid Info a megfelelő natív műveleteket nyitja; a jobb kattintás a tag natív raidmenüjét használja.

## Örökölt eszközök: Guide, Graph, Events, Info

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

## Favourites: saját helyek és útvonalak

FAVOURITES: SAJÁT HELYEK ÉS ÚTVONALAK
Megnyitás: /mcr favourites, /mcr favorites vagy /mcr fav; a Carbonite gomb jobb kattintásos menüjében Show Favorites; ElvUI -> Carbonite Revisited -> Favourites -> Open. Az ablak mentett helyeket, útvonalakat és koordináta nélküli megjegyzéseket kezel. A mappa gyűjteményeket és almappákat rendszerez; a gyűjtemény az elemeket tartalmazza. A felület EN/HU nyelve a Favourites saját opciója, a súgó nyelvétől külön.

HELY MENTÉSE
Válassz vagy hozz létre gyűjteményt, majd Add / Hozzáadás. Type / Típus: Place / Hely. A Save into / Mentés ide választóban ellenőrizd a célgyűjteményt. Adj nevet, majd válassz forrást: My position / Saját helyem, Current target / Aktuális cél, Pick on map / Térképről, Selected place / Kijelölt hely. Kézzel a zóna neve vagy Carbonite map ID, az emelet és X/Y százalék is megadható. A térképen kijelölt és a játékos fizikai helyzete külön adat: saját helyet csak friss, ellenőrzött mintából mentünk. Ismeretlen cél vagy rossz emelet konkrét hibát ad, nem gyárt 0,0 pontot.

A Térképről mód után a térképen jobb kattintás -> Mentés a kedvencekhez. A pont visszakerül a szerkesztőbe; csak a Mentés írja az adatot. A bezárás vagy Mégse megszakítja a térképi kiválasztást. A Guide-ban válassz konkrét úticélt, majd Save to Favourites: előre kitöltött szerkesztő nyílik. A Gather egész zónát összegző sora nem konkrét pont, ezért onnan nem készül kitalált hely. Mentés önmagában nem indít navigációt.

ÚTVONAL ÉPÍTÉSE
Hozzáadás -> Route / Útvonal, név és opcionális megjegyzés. Nevezd el a megállót, válassz forrást vagy koordinátákat, majd Add stop / Megálló hozzáadása. Több mentett hely is felhasználható: a főlistában jelölj ki egy helyet, és a szerkesztő Kijelölt hely gombjával töltsd be. A kijelölés ilyenkor nyitva hagyja az útvonal piszkozatát. A megálló sorát kijelölve Fel / Le, Eltávolítás vagy Megálló módosítása érhető el. A Save / Mentés az egész útvonalat rögzíti. Üres útvonal nem menthető.

A régi, globális Record mód nem szükséges, és nem rögzít magától Guide-, quest- vagy más addon célpontot. A régi Target 1st és folytató Target elemek együtt, egy útvonalként látszanak; az adatok megmaradnak.

KIJELÖLÉS, TÉRKÉP ÉS NAVIGÁCIÓ
A sor kijelölése részleteket mutat, nem módosít navigációt. Show on map / Térképen mutat a mentett helyhez fókuszál. Navigate / Navigáció ide vagy Start route / Útvonal indítása indítja a követést. Útvonalnál a főablakban látszik az aktuális megálló és i/n; az Előző és Következő kézzel léptet. Automatikus érkezésfelismerést ez a kiadás nem ígér. Leállítás csak a Favourites saját célját veszi ki, más waypointot nem töröl. A futó útvonal pillanatfelvétel: egy mentett útvonal szerkesztése után a változat explicit újraindítással vehető használatba.

KERESÉS, SZŰRÉS ÉS RENDEZÉS
A keresés a teljes gyűjtemény neveiben, megjegyzéseiben és zónáiban, valamint az útvonal megállóiban keres. A fejléc Név / Típus / Hely alapján rendez; ugyanarra ismét kattintva növekvő, csökkenő, majd eredeti sorrend áll vissza. A Filter a közös csatolt oszlopszűrő, a lapméret a közös 10/25/50/100 beállítás. Az útvonal összes megállója együtt marad; a nézeti rendezés sosem írja át a mentett pontsorrendet. A hosszú oldalon külön görgetés érhető el.

RENDEZÉS, PISZKOZAT ÉS VISSZAVONÁS
A Rendezés / Organize gomb új mappát, átnevezést, másolást, áthelyezést és gyűjtemény/mappa törlést ad. A célmappa látható választóban állítható; a mappa nem mozgatható saját leszármazottjába. Gyűjtemény/mappa törlése külön megerősítéses. Egy elem törlése és a legutóbbi adatmódosítás az Undo / Visszavonás gombbal visszavonható. Az oldalpanel bezárása megőrzi a piszkozatot; a Mégse explicit elvetés. A piszkozat a konkrét elemhez és célgyűjteményhez kötött, szűrés vagy rendezés nem irányítja át. A nem értelmezhető régi adat látható marad, nem törlődik automatikusan.

MEGŐRZÖTT ADATOK ÉS ELLENŐRZÉS
Az NXFav mappák, régi N/T/t/comment elemek és emeletkódolás megmaradnak. Az új leírás és útvonalnév a gyűjtemény MCRFavorites kiegészítő metaadata; a régi tömbformátum változatlan. A Notes zónajegyzeteinek eredeti térképi rajzolása megmarad. Ez nem Warehouse vagy az eltávolított Info Window HUD. Harc alatt az új megnyitás halasztható; bezárás nem kér későbbi visszanyitást. Az offline Lua és widgetellenőrzés nem WoW render- vagy élő FPS-próba.

## Social: tabméretek és oldalablakok

SOCIAL: MÉRET TABONKÉNT
A Pals, Punks, Friends, Who, Guild, Chat és Raid alsó tab külön alapméretet kap. A debug Com tab is támogatott. Tabváltáskor az ablak ehhez vagy az adott tabon korábban kézzel beállított mérethez igazodik. Húzd a jobb alsó sarkot vagy a keretet: az új méret csak a megnyitott tabhoz mentődik. A címsor továbbra is a közös ablakot mozgatja. A tabméretek karakterhelyiek; más tab átméretezése nem írja át őket.

KÉPERNYŐMÉRET ÉS ALAPHELYZET
A méret képernyőn belülre korlátozott. Kisebb UI-felbontás nem törli a nagyobb kijelzőhöz elmentett méretet; nagyobb helyen az ismét használható. Harcban a tabváltás és átrendezés a natív szabályok szerint halasztódik. A Social bezárása törli a függő megnyitást, nem nyitja vissza a következő rosterfrissítés. Az ElvUI Social window / Reset window layout művelete a tabok saját méreteit is alaphelyzetbe állítja, megerősítés után. A RUIS az aktív ablak pozícióját és méretét tölti be; az inaktív tabok karakterhelyi méretei megmaradnak.

GUILDTAG OLDALABLAKA
A Guild nézetben kattints egy tag sorára, vagy a Member details gombra. Külön csatolt sidekick jelenik meg a név/class/level, Rank, Zone, online/last known állapot, Whisper, Invite, Guild Note és Officer Note vezérlőkkel. A névsor nagyobb területet kap; alatta a lapozó és a találatszám van. Az X csak a tag oldalablakát zárja. A note közvetlenül szerkeszthető, az OK/Enter ment, Cancel/Escape elvet. A natív jogok és 31 karakteres korlátok továbbra is érvényesek.

EGY OLDALHELY, NÉGY PANEL
Member details, Guild Info, Guild Log és Filter ugyanazon a csatolt oldalhelyen egymást váltják. A Filter gomb valódi sidekicket nyit a Social mellé; Apply és Clear filters a teljes megfelelő listára hat. Az egyik panel megnyitása nem menti és nem veti el a másik piszkozatát. A taglista új sorára kattintva a Member details nyílik meg; egy félbehagyott Guild Info piszkozat később újranyitható. Másik tag kiválasztása saját note-jait mutatja; visszaváltva a régi tag mentetlen piszkozata megmarad. A nézetváltás és a Social bezárása bezárja a sidekicket; passzív rosterfrissítés nem nyitja vissza. Az ablakmozgatást, átméretezést, felbontást és profilfontot a sidekick követi.

## Guide vendors - 0.4.4-RC1

MOUNT ÉS PET VENDOROK
A Guide Mount vendor és Pet vendor kategóriája a teljes Vanilla + BC + WotLK kínálatot tartalmazza az eredeti 3.3.5a klienshez. A lista frakció- és kontinensszűrése a többi Guide-kategóriához hasonló. Az új fájlok betöltéséhez frissítés után teljes kliensrestart szükséges.

KERESÉS ÉS NAVIGÁCIÓ
Keress NPC-, mount-, pet-, zóna- vagy currency-névre, reputációra, illetve item-/NPC-ID-ra. A keresés és a lapozás a teljes listán működik. Sorkattintás vagy Navigate selected navigációt indít; a Navigate nearest az aktuális találatok között keres. A Guide más waypointokat megőriz. Dalaran és The Underbelly külön emelet. Az Alterac Valley belső vendorai csak a BG-n belül navigálhatók; kívül Thanthaldis Snowgleam vagy Jekyll Flandring használható.

KÍNÁLAT ÉS FELTÉTELEK
A Requirements oszlop rövid feltételt mutat. Sorkattintáskor megnyílik a Vendor details panel; a gombbal később újranyitható navigáció indítása nélkül. A görgethető panel minden ide tartozó item árát és követelményeit mutatja: gold, currency, reputáció, race vagy faction, level, Riding, szakma és Champion/Crusader. A racial feltétel általában saját race VAGY a városnál Exalted. A vendor hozzáférése és az item tanulási/használati feltétele külön szerepel. Ez követelménylista, nem az aktuális karakter vásárlási jogosultságának élő ellenőrzése.

SPECIÁLIS BESZERZÉSEK
Event, limitált készlet, mozgó NPC, Halaa/Wintergrasp területkontroll és szükséges questfázis külön megjegyzés. Geen tojása véletlen tartalmú, a recipe-vendor receptet ad, Landro TCG-beváltást kezel. A történeti Brewfest mountok és az Argent Pony Bridle companionfejlesztése külön jelölést kapnak; nem mind általános, azonnali mount-/petvásárlás. Az ár kedvezmény előtti alapár; a szerver és a készlet eltérhet. A Close és a Guide bezárása bezárja a részletpanelt; újranyitás nem indít navigációt.
