# Kezdés, telepítés és parancsok

A Revisited az eredeti WoW 3.3.5a klienshez és az ElvUI WotLK-változatához készült. Saját quest- és gatheringadatbázist tartalmaz. A működéséhez nem kell külön Questie, Carbonite vagy GatherMate; a régi teljes Carbonite-ot ne futtasd vele együtt. A már telepített MCR társmodulokat nem kell törölni egy főmodulos javítócsomag miatt.

Frissítéskor zárd be a játékot. A ZIP tényleges addonmappáját másold az Interface/AddOns alá, a meglévő azonos mappát felülírva. A WTF/SavedVariables fájlokat őrizd meg. Hibakeresés előtt készíthetsz másolatot róluk, de az addon újratelepítése nem indokolja a törlésüket. A forrásgyűjtemény nem az élő játék telepítése: a letöltött csomagot külön kell telepíteni.

/mcr: ElvUI beállítások. /mcr help: ez a kétnyelvű súgó. /mcr status: verzió és adatbázisállapot. /mcr map: térkép. /mcr quests: questnapló. /mcr buttons: minimapgombok mérete és távolsága. /mcr gather: gatheringbeállítások. /mcr quest ID: egy konkrét quest céljainak magyarázata. /mcr refresh: questhelyszínek frissítése. Az ElvUI /ec parancsával is megnyitható a Carbonite Revisited oldala.

A súgó nyelve a Help/Súgó oldalon választható. Ez a súgó nyelvét kapcsolja, nem fordítja le a teljes régi Carbonite felületet. A beállítások témák szerint csoportosítva érhetők el, külön haladó/legacy mód nélkül.


Útvonaltervezés: a Map / Use travel routing kapcsolóval a következő ismert portálhoz, hajóhoz, zeppelinhez, villamoshoz vagy repülőponthoz vezet. A /mcr route felsorolja az átszállásokat. A repülőmester térképét nyisd meg, hogy a karakter ténylegesen elérhető állomásai frissüljenek; a régi mentés önmagában nem igazolja ezeket. A becsült utazási költség nem menetrend vagy terepakadályokat követő útvonal. Ismeretlen összeköttetésnél a cél megmarad, de nincs félrevezető egyenes nyíl a másik kontinensre. A portálok iránya és frakciója számít; a Wintergrasp és Quel’Danas feltételes portáljait nem feltételezi elérhetőnek.


Épületek: a Cooking útvonalak 67 kereskedője és trainere közelében a nyíl az ismert járható átjárókat és lépcsőket követi. Nem a játék összes épületének lefedettsége. Több egymásra vetülő szintnél, ha a kezdőszint nem azonosítható, az utcáról, a bejárat előtt indítsd a követést. A modul nem talál ki emeletet. A már követett átjárók tartják meg a szintet. Ismeretlen vagy megszakadt beltéri út helyett nem rajzol falon át vezető nyilat.
