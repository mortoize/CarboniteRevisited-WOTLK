# Beviteli mezők: aktív keret és kurzor

AKTÍV BEVITELI MEZŐK
A kattintással vagy billentyűvel tényleges fókuszt kapott szerkeszthető mezőt tartós Mortoize-kék (76b8e7) keret jelzi. A beviteli pontot a WoW saját villogó kurzora mutatja; a támogatott klienshívással 0,5 másodperces ütemet kérünk. A puszta egér-rámutatás nem jelenti a mező aktiválását. Egyszerre a ténylegesen fókuszos mező kap aktív jelzést. A visszatérő layout/stílusfrissítés nem indítgatja újra a kurzor ütemét.

LEFEDETTSÉG
A közös kezelés a saját Guild keresőre, MotD/Public/Officer/Guild Info mezőkre, Favourites szerkesztőkre és keresőre, a Filter ablak mezőire, a Guide és questlisták régi keresőire, valamint a régi Carbonite szerkesztő-felugrókra vonatkozik. Többsoros görgethető mezőnél a látható viewport kap keretet, a háttér nem takarja el a szöveget. Az EC egysoros/többsoros inputjai, a csúszkák közvetlen számszerkesztői, a Carbonite színválasztójának R/G/B/HEX/alpha mezői és a Carbonite minimapgomb mozgatójának rács/X/Y mezői is ide tartoznak. A Social natív szerkesztői csak a Carbonite tulajdonában lévő nézetben kapják ezt a jelzést.

FÓKUSZVÁLTÁS ÉS MENTÉS
Fókuszvesztéskor, tiltáskor, bezáráskor és egy widget újbóli felhasználásakor az eredeti/profil szerinti keret áll vissza, az eredeti átlátszósággal. Fókusz vagy keretszín megváltozása önmagában nem ment adatot. A kijelölés, másolás, gépelés és az adott mező Enter/Escape/OK/Mégse működése változatlan. Guild note-ot továbbra is csak a meglévő explicit mentéssel írunk. A fókuszkeret nem új kattintást elfogó réteg, és nincs folyamatos kurzorfigyelő polling.

ELLENŐRZÉS
Kattints két szomszédos mezőre, írj és jelölj ki szöveget, majd próbáld az Escape-et, bezárást és újranyitást. Ellenőrizd a Guild Info és Favourites hosszú szövegén a görgetést is. A natív kurzor tényleges villogását és a kattinthatóságot játékban kell ellenőrizni; az offline widgetpróba a Lua-kódot és a kért C-hívásokat igazolja.
