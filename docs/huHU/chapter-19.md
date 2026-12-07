# Térképpozíció, zóna és instance-szint

SAJÁT HELYZET ÉS NÉZET
A saját helyzet nem azonos a böngészett térképpel. A játékosmintát a tényleges zónában olvassuk, majd visszaállítjuk a böngészett natív térképet és szintet. A nyitott Blizzard World Map böngészését nem írjuk felül.

ÉRVÉNYTELEN VAGY RÉGI ADAT
A 0,0 vagy hibás minta nem élő pozíció: ilyenkor a saját nyíl rejtett, a követés és a navigáció megvárja az érvényes mintát. A /mcr status kiírja a zónát, a mintavétel térképét, a szintet és a pozíció állapotát. Zónaváltás vagy teleport után először ezeket ellenőrizd.

PARTY ÉS RAID
A saját pozíció és a csoporttagok adatai külön forrásból származnak. A Carbonite üzenete megtartja az eredeti formátumát; a fogadó kezeli a szóközzel kitöltött számokat és az instance-szintet is. Egy másik szinten lévő tag nem kerül az aktuális szint azonos XY pontjára. A lejárt peerpozíció nem jelenik meg élőként.

INSTANCE-KÖVETÉS: THE CULLING OF STRATHOLME
A natív instance-térkép szintjét külön ellenőrizzük a böngészett szinttől. A CoT két térképlapjának eltérő eltolását a saját karakter, party/raid jelölői, a középre igazítás és a mentett célpontok is követik. Követés bekapcsolva a nagy térkép visszatér az aktuális szintre; az automatikus nagyítás kikapcsolása mellett a méretarány megmarad, a szintváltáskor a középre igazítás működik. Kikapcsolt követésnél és húzás közben a választott térképszint megmarad. A nyitott Blizzard-térképet nem állítgatjuk. Stabil instance-ban a fizikai szint ellenőrzése legfeljebb fél másodperc után megismétlődik; zóna-, subzone-, file- és szintválasztás változása azonnal érvénytelenít. Érvénytelen vagy nem támogatott szinten nem készül igazolt pozíció.

Ha a nagy térkép ismét eltér a minimaptól, az instance-ban futtasd a /mcr status parancsot. A Map sor a real/view/sample/floor/ready/issue állapotot, az Instance sor a natív térképfile-t, a kiválasztott szintet, az artwork azonosítót és a követés/automatikus nagyítás beállítását mutatja. Az artworknek a fizikai instance-hoz kell tartoznia követéskor. A tesztek offline modellek; az adott szerver/kliens élő mapválaszai külön ellenőrzendők.
