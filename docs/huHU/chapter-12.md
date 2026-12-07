# Dalaran-teszt és a jelzések ellenőrzése

1. Harcon kívül, BG-n és arénán kívül nyisd meg a Punk detection csoportot. Enable detection és Show detection window legyen be, a sanctuary kapcsolót is engedélyezd. Dalaranban ez utóbbi nélkül a lista hiánya szándékos.
2. Jelölj ki egy látható, ellenkező frakciójú játékost, vagy vidd fölé az egeret. A kliens target/mouseover adatait használjuk; nem kell rákattintani a punkablak sorára a class kiderítéséhez. Várj röviden az esemény- és listafrissítésre.
3. Nézd meg a nevet és a classt. Ha class még nincs, a kliens GUID-feloldása nem feltétlenül kész. Távolság csak akkor rendezhető hasznosan, ha az adott unit tokenhez a rendelkezésre álló tartománykönyvtár adatot ad. Két ismeretlen távolságú név ABC sorrendje nem bizonyít hibás közelségi rangsort.
4. Méretezd és mozgasd az ablakot harcon kívül. Az első névnek a kereten belül, a címsor alatt kell kezdődnie. Nézd meg rövid és hosszú nevekkel, több sorszámmal és a saját UI-skáládon is. Eltérésnél képernyőkép, verzió, szélesség/sormagasság/sorszám és skála segíti a javítást.
5. Az elévülés próbájához vedd le a targetet és ne tartsd az egeret a játékoson. Ha más észlelési forrás továbbra is látja, az idő frissülhet. A TTL nem attól indul, amikor a nevet először megláttad.

MIT NEM TESZTEL EZ?
Egy békés dalarani célpont nem lesz automatikusan mentett támadó. A támadóhistoryhoz saját karakteredet célzó, megfelelő ellenséges játékosesemény kell engedélyezett területen. NPC-támadás, mások harca vagy BG-s sebzés erre nem megfelelő próba. A sima észlelés chatüzenete nem azonos a mentett támadó helyi Raid Warningjával.

RW-PRÓBA
Korábban már igazoltan elmentett támadó újabb helyi észlelésekor legyen bekapcsolva a Raid Warning for saved attackers. Vedd figyelembe a személyenkénti és globális cooldown-t, valamint a kliens hangbeállításait. Nincs mesterséges támadó-bejegyzést létrehozó tesztparancs ígérve. A teszt után a sanctuary kapcsolót igény szerint állítsd vissza.
