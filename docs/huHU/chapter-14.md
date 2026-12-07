# Mentések, frissítés és biztonságos karbantartás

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
