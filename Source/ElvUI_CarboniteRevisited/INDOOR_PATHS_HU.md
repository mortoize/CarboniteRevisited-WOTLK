# Carbonite 0.3.18-beta1 – épületbejárat és beltéri megközelítés

A Cooking útvonalak 67 receptárusa és trainere közelében a nyíl járható átjárókat, ajtókat és lépcsőket követ az NPC felé húzott egyenes helyett. A kontinensközi utazás megmarad: Dalaran → Stormwind portál → utca → Kendor Kabonka emeleti helye.

Forrás: AzerothCore kliensadat v20, https://github.com/wowgaming/client-data/releases/tag/v20.0 ; az NPC-adatok és az offline Detour segédprogram forrása a4b1f8a040fa82782b34578bc37293f215d0e908. A játékban kizárólag generált adatok és saját Lua-kód futnak, mozgásautomatizálás nélkül. A referencia ZIP-ből csak a szükséges tagokat olvastuk HTTP Range kérésekkel és CRC-ellenőrzéssel. Input SHA256: IndoorRouting/BUILD_RESULTS.json.

A builder az NPC ismert XYZ helyét négy yardon belüli járható felülethez illeszti. Körülötte vízszintesen ±120, függőlegesen ±70 yardos régiót vesz. Közös polygonélekből készül a köztes pontsor. 1,5 yardnál nagyobb függőleges tile-illesztési hibát nem használ rövidítésnek. A ciklusmentes útvonalak offline készülnek; játék közben nincs teljes gráfkeresés minden tickben. Csak az aktív cél geometriája bomlik ki. Az összes beépített adat mintegy 9,4 MB szöveg.

Kendor próbája az utcai (-8620, 400, kb. 103) pontból több átjárón át az emeleti (-8606.15, 376.913, 110.28) NPC-hez vezet. A személyes célpont eredeti adatai megmaradnak, a HUD külön köztes pontokat kap, és minden követési tickben továbbléphet. Az emeleti cél nem teljesülhet a lépcső kihagyásával. Auctions alatt a megfelelő NPC megszólítása vagy a kézi Stop változatlanul lezárja a saját navigációt.

## Korlátok

Ez a 67 Cooking-forrás helyi megközelítésének lefedettsége, nem minden épület teljes térképe. A régión kívül a hagyományos utazás működik. A 3.3.5 térképi XY adata nem ad biztos magasságot: ha induláskor több járható szint vetül ugyanoda, a modul jelzi a bizonytalanságot. Ilyenkor az utcáról, a bejárat előtt indítsd a követést. A már megkezdett út átjárósorrendje megtartja a szintet. Az IsOutdoors önmagában sem azonosít egymás fölötti városi platformokat. Ha a referencia nem ad összefüggő járható utat, nincs falon át mutató helyettesítő nyíl. Warmane eltérő geometriája/fázisa és az élő HUD még ellenőrizendő.

## Ellenőrzés

67/67 forrás-adatkészlet, 44 Lua 5.1 viselkedési ellenőrzés, 71 359 átjáró geometriai ellenőrzése: PASS. Kendor ajtó/lépcső, szinttévesztés, érkezésvédelem, célváltás, kikapcsolás, kontinensközi út beltéri átadása. A meglévő utazási/térképi/konfigurációs regressziók eredményei a kiadási auditban vannak. Élő klienspróba és automatikus telepítés nem történt.
