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
