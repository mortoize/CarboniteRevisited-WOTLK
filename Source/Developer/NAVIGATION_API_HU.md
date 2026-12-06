# Carbonite navigáció addonoknak

A `MortoizeCarboniteRevisited.Navigation` a 0.3.20-beta3 verziótól érhető el. Az útvonal indításához adj át stabil, a hívóhoz tartozó `owner` értéket. Használható az addon saját Lua-táblája vagy egy egyedi karakterlánc. Egy tulajdonoshoz egy cél tartozik a Carbonite célsorában. Egy új sikeres indítás előre hozza a célt és lecseréli a tulajdonos korábbi célját.

## Példa az Auctions számára

```lua
local mcr = MortoizeCarboniteRevisited
local nav = mcr and mcr.ready and mcr.Navigation
if not nav then return end
local owner = MortoizesAuctions

local farm = nav:Farm(41809, {owner=owner, fishingMode="nearest"})
-- A "schools" kizárólag az adott tárgyat adó halrajokat engedi.

-- Az Auctions a saját ellenőrzött, a recepthez tartozó spawnjait adja át.
local spawns = {}
for _, row in ipairs(recipeVendorRows) do
    spawns[#spawns+1] = row.vendor
end
local preview = nav:NPC(spawns, {owner=owner, preview=true})
if preview.state == "preview" then
    local row = recipeVendorRows[preview.candidateIndex]
    -- A panel a row sorra és a preview helyére mutathat.
end
-- A játékos útvonalindító kattintásakor új értékelés történik.
local npc = nav:NPC(spawns, {owner=owner})
local active = nav:GetActive(owner)
-- A játékos leállításkor, vagy az azonos NPC megnyitásakor:
-- nav:Stop(owner)
```

A `Farm` és az `NPC` azonos módon fogadja a `preview=true` kapcsolót. Az előnézethez az `owner` elhagyható. Minden hívás az aktuális térképmintával választ. Ha a hívó hosszú keresést több képkockára oszt, az `options.checkpoint` függvényben átadhatja a vezérlést. A keresés közbeni térképváltás vagy a tulajdonos közbeni leállítása megszakítja a cél beállítását.

## Bemenetek

- `Farm(itemID, options)` az atlaszban keresi a tárgyat. A `fishingMode="nearest"` közösen rangsorolja a halrajokat és az adott fogáshoz tartozó parti pontokat. A `"schools"` kizárólag rajt választ. Az új felület a horgászterülettel rendelkező tárgyakhoz alaphelyzetben a Gathering profilban kiválasztott módot használja. Más anyagoknál hagyd el a horgászmódot. A felirat az `options.name`, `waterLabel`, `schoolLabel` és `dropLabel` mezőkkel fordítható.
- `NPC(candidates, options)` sorrendtartó tömböt fogad. Minden sor egy ellenőrzött, álló spawn, pozitív numerikus `id` (NPC ID), `name`, `zone`, `x` és `y` mezőkkel. A koordináta **0–1** közötti zónaarány. A `zone` a Carbonite térképfájlneve vagy megjelenített neve. A `floor` kültéren 0 vagy elhagyható, Dalaranban kötelező, 1 a felszín, 2 az Underbelly. A `faction` lehet `Alliance`, `Horde` vagy `Neutral`. Az elhagyott frakció mindkét oldal számára engedélyezett. A válasz megőrzi a megadott `spawn` azonosítót és a `kind` szerepkört.
- Az NPC-jelöltek recepthez kötését, a mozgó NPC-k adatminőségét és az esetleges további jogosultságokat a hívó ellenőrzi. A kiválasztás a térképi útvonalra és a frakcióra vonatkozik. Az NPC-cél megmarad a közelében is, így a hívó az NPC-interakcióhoz kötheti a leállítást.

## Válasz és célállapot

| Mező | Jelentés |
| --- | --- |
| `state` | `preview` választott hely, `active` indított cél, `failed` sikertelen keresés. |
| `id`, `name`, `mapID`, `mapName`, `zone`, `floor`, `x`, `y`, `label` | Forrásazonosító és -név, Carbonite-térképazonosító és -név, bemeneti zóna, emelet, 0–1 arányú hely és a tényleges célfelirat. Farmnál `itemID` is jár. |
| `targetType` | `shore` parti nyílt víz, `school` halraj, `npc` NPC. Más farmforrásnál `Mining`, `Herbalism`, `Drop` vagy `Skinning`. `area` csak névvel ismert horgászterület. |
| `selectionBasis`, `cost`, `costUnit` | `travel-time` becsült út másodpercben (`seconds`), kikapcsolt útvonaltervezésnél `same-continent-distance` közelítő térképi távolság yardban (`yards`). Azonos költségű NPC-knél a tömb első alkalmas sora nyer. |
| `candidateIndex`, `spawn` | A kiválasztott NPC eredeti sorindexe és a megadott spawnazonosító. |
| `queueIndex`, `current` | A tulajdonos céljának helye a sorban. `current=true` esetén ezt követi a nyíl. Másik tulajdonos célja közben a sorban várhat. |

Sikertelen keresésnél a `reason` gépi hibakód, a `message` a játékosnak megjeleníthető szöveg. Az `active` mező tartalmazza az adott tulajdonos még meglévő célját. A `GetActive(owner)` ugyanazt a célt adja vissza, vagy `nil` értéket, ha már kikerült a sorból. Átmenetileg elérhetetlen térképnél a még azonosítható korábbi cél `state="last-known"` és `routeIssue="unavailable"` jelzést kap. A `Stop(owner)` visszatérési értéke igaz, ha saját célpontot távolított el.

- `area` esetén az `areas` tömb és a `label` tartalmazza a helyneveket. A `selectionBasis` ilyenkor `named-area`. A Sewer Carp eredménye **The Underbelly**, koordináta és útpont nélkül. A `no_school` a raj hiányát jelzi a csak halrajos keresésben.
- `unmapped`, `unreachable`, `position`, `floor`, `passage`, `routing_disabled`, `unavailable`, `waypoint` rendre ismeretlen farmforrást, elérhető jelölt hiányát, hibás vagy régi helymintát, bizonytalan emeletet, hiányzó igazolt átjárót, kikapcsolt útvonaltervezést, elérhetetlen szolgáltatást és sikertelen útpontlétrehozást jelöl. A `mode` hibás horgászmódot, az `owner` hiányzó tulajdonost, a `superseded` közben leállított vagy újabb kereséssel felváltott műveletet jelez.
- A már követett cél problémáját a `GetActive(owner).routeIssue` jelzi. Dalaranban az átjáró ideiglenes nyíl, a tulajdonos célja továbbra is az eredeti NPC vagy farmhely. Bizonytalan emeletnél a nyíl szünetel.
- A régi `FarmAtlas:Navigate(itemID, options)` siker esetén helyet, hibánál `nil, reason` értékpárt ad. Kifejezett `fishingMode` nélkül megőrzi a korábbi halraj → part → egyéb forrás sorrendet. A `FarmAtlas:StopNavigation(owner)` továbbra is ugyanazt a saját célt törli.

## A dalarani bejáratok eredete és ellenőrzése

Az AzerothCore őrök keleti és nyugati csatornabejárata a 126-os és 127-es útbaigazítási pont. A felszíni és az alsó lépcsővéget külön vetítettük a `DungeonMap.dbc` 27-es, illetve 26-os rekordjára. A két gyalogutat a v20 Northrend-járhatósági hálón mindkét irányban visszaellenőrzi a `Development/IndoorRouting/test_dalaran.py`. Az addon a következő bejáratot mutatja, majd a kliens emeletváltása után újratervez a megőrzött célig. [Rögzített őradatok](https://github.com/azerothcore/azerothcore-wotlk/blob/a4b1f8a040fa82782b34578bc37293f215d0e908/data/sql/base/db_world/points_of_interest.sql) · [v20 referenciaadatok](https://github.com/wowgaming/client-data/releases/tag/v20.0)


## Erőforrás-navigáció – 0.4.0-beta11

`Navigation:Resource(kind, key, options)` a közös nyers erőforrás- és farmadatbázist keresi. `kind`: H, M, F, W, S, D, G vagy T; `key` a `MortoizeCarboniteRevisited.Resources:Catalog()[kind]` stabil kulcsa (például `sungrass`), vagy nil az egész típushoz. Mindkét paraméter nil az összes típushoz. A katalógus metadatahivatkozásokat tart, koordinátamásolatot nem.

Az owner, preview és checkpoint szerződése azonos a többi művelettel; `options.maps` opcionális Carbonite-mapID halmazzal szűkíti a keresést. Az összes jogosult referencia, extra spawn, megfigyelt és mentett pont részt vesz. A Built-in locations / My observations only / Within my skill level politikák érvényesek; a Guide explicit választását a térképi kategórialáthatóság nem tiltja. `resourceKind`, `resourceKey`, `source`, `observed` és `targetType=resource` jelöli a választ; `id` itt forrásazonosító, nem egységesen NPC-entry. Sűrű S/D felhőhöz farmterület tartozhat. `filters` hibakód esetén nincs megfelelő hely a választott forrás/skill szűrővel. Csak névvel ismert vízterület `area` választ ad, koordináta nélkül.

A Guide több képkockán futtatja a nagy keresést; új kategória/keresés, ablakbezárás, hely-/forráspolitika-váltás megszakíthatja a műveletet. Sikerig a korábbi tulajdonosi cél és más hívók céljai megmaradnak. Az előfordulási adat nem bizonyít élő, lootolható node-ot vagy sikeres farmolást.
