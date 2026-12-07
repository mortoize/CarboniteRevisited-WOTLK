# Hibaelhárítás tünetek szerint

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
