# Carbonite 0.3.3-beta1 – integrált minimap helyreállítása

A felhasználó pontosítása felülírja a 0.3.2-ben túl szélesen alkalmazott önálló ElvUI-minimap szabályt. A cél a korábbi Carbonite-integráció és minimapgomb-rendezés, normális négyzetes mérettel és játékoskövetéssel. A 0.3.2 átvételtiltása saját implementációs döntés volt, nem a felhasználó kérése.

Egyszeri, jelölt migráció kapcsolja össze a MapMMOwn és MapMMButOwn módot, a négyzetes maszkot és a régi minimapcluster elrejtését. A később kézzel megváltoztatott kapcsolókat nem írja felül minden belépéskor. A meglévő natív Minimap kerül a Carbonite-ba, második Minimap frame nem keletkezik. Az integrált módban az eredeti ElvUI MMHolder rejtett, önálló módba kapcsolva a korábbi láthatósága helyreáll. Az ElvUI saját minimap-profilja nincs átírva. Az ElvUI későbbi UpdateSettings hívása után a Carbonite-integráció mérete újra érvényesül.

A korábbi MDF1 és MBSU gombgyűjtő/dokkoló funkció ismét aktív; a saját ElvUI holder és backdrop nem kerül gombként a gyűjtőbe. A legacy minimapbeállítások ismét elérhetők az /mcr alatt. A gombkeresés az eredeti késleltetett Carbonite-scan szerint fut; néhány másodpercet igényelhet belépés után.

Az integrált térkép megvárja az első valódi karakterkoordinátát, engedélyezi a játékoskövetést, a natív GCZ funkcióval a jelenlegi zónára zoomol, majd a karakter helyére középre áll. Nyitott világtérképet nem ír felül; addig a fókusz függőben marad. Ez kezdeti fókusz, nem képkockánként ismételt, a kézi mozgatással versengő újraközpontosítás.

A dokkolt négyzet legfeljebb 140 képernyőegység, illetve az aktuális Carbonite-view szélessége/magassága. A korrupt vagy extrém mentett skála nem növelheti óriásira; a jobb/alsó dokk pozíciója is a korlátozott mérettel számol. A térképre illesztett natív overlay saját világkoordinátás skálája megmarad, különben a terep és a pozíció elcsúszna.

Megmarad: a nil-T peerhiba javítása, atomikus státuszfeldolgozás, lineáris questlista és ciklusvédelem. GearLens változatlanul 0.11.1-beta1. A WTF/SavedVariables nem törlendő; karakter-, quest- és node-adatot nem távolít el a frissítés.

Offline: négy meglévő Carbonite regressziós suite, 32 célzott crash/integráció/méret/holder/fókusz/gombteszt, teljes questlista sorrend-egyezés, valamint a közös modulregresszió. A teljes legacy UI startup és a tényleges képernyőn látható minimap/gombpozíció nincs élő kliensben ellenőrizve. Telepítés nem történt automatikusan.

Frissítés: bezárt WoW mellett a javító ZIP ElvUI_CarboniteRevisited mappájával írd felül az ugyanilyen nevű mappát az Interface/AddOns alatt, majd lépj be újra. A már frissített GearLens és InspectData maradhat.
