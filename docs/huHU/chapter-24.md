# Favourites: saját helyek és útvonalak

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
