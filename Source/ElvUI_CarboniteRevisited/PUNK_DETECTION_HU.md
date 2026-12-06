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
