# Beállítások és hibakeresés

A beállítások rendes témacsoportokban vannak: térkép és minimap; questek és követő; gathering; punk detection; betűk és ablakstílus; közösségi megosztás; általános működés; eszközök és karbantartás. Nincs külön Advanced/Legacy kapcsoló: ami támogatott, a hozzá tartozó csoportban elérhető. A saját felületek a natív ElvUI skint és a profil fontját használják. A vele ütköző régi fontface- és skinválasztók le vannak tiltva. A betűméret és sortávolság ettől külön maradhat állítható.

A kötelezően tiltott BG-punk kapcsolók, duplikált sanctuary-vezérlő és figyelmen kívül hagyott régi questhistory-kapcsoló kikerült. A beállításértékek nem lettek tömegesen törölve. A reset és a valóban új inicializálást igénylő opciók az Eszközök és karbantartás témakörben találhatók. Csak az explicit reloadot igénylő beállításoknál indokolt a /reload.

Ha nincs punkablak: ellenőrizd a főkapcsolót, Show detection window, sanctuary/BG státuszt, a friss észlelést és a maximális sorok számát. Ha harcban vagy, a célzógombok újrarendezése késhet. Ha hiányzik class vagy távolság, az lehet kliensadat-hiány. Ha Lua-hiba jelenik meg, az első teljes stack trace-et és a verziót küldd el; a kétszázadik ismétlődés önmagában kevésbé informatív.

A SpecializedAbsorbs könyvtár hibája külön harmadik fél komponensből is jöhet. A hozzá adott javítócsomag az érintett könyvtárfájlokat frissíti, nem írja át globálisan a WoW UnitHealthMax függvényét. A Carbonite- és librarycsomagok telepítése után a hangot, secure viselkedést és a tényleges elrendezést élő kliensben is ellenőrizni kell.
