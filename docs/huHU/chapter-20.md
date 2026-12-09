# Minimap: gombméret, térköz és ikontálca

Bal kattintás: térkép. Jobb kattintás: ElvUI-beállítások. Középső kattintás: Guide. A minimapgombnak nincs kontextmenüje. A korábbi eszközök az addon beállításainál, az Eszközök és gyorsműveletek szakasz gombjairól érhetők el.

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
