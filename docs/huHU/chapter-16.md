# Fogalomtár és működési határok

AKTÍV ÉSZLELÉS: frissen megfigyelt játékos átmeneti rekordja. TTL és létszámkorlát vonatkozik rá.
MENTETT TÁMADÓ: saját karaktered elleni megfelelő játékostámadás tartós GUID-os rekordja. Nem az aktív lista másolata.
KÉZI PUNKJEGYZET: kézzel fenntartott személyes megjegyzés; nem keverendő az automatikus támadóhistoryval.
GUID: a kliens játékosazonosítója; a tartós támadóazonosítás nem csupán névegyezés.
UNIT TOKEN: a kliens által lekérdezhető egység, például target vagy mouseover. Egy chatben/combat logban szereplő név önmagában nem ilyen egység.
TTL: az utolsó észlelés utáni élettartam; friss adatnál újraindul.
COOLDOWN: két ismételt figyelmeztetés közti minimumidő; nem listaélettartam.
SANCTUARY: kliens által sanctuaryként jelzett terület, például Dalaran; nem minden baráti város ilyen.
SECURE / COMBAT LOCKDOWN: a kliens védett célzógombokra vonatkozó harci korlátozása. A geometria/célkötés módosítását ilyenkor elhalasztjuk.
RANGE BRACKET: becsült tartomány, nem garantált pontos yard. Az ismeretlen érték nem nulla távolság.
PEERJELENTÉS: más Carbonite-felhasználótól kapott megfigyelés. Nem bizonyítja, hogy a te kliensed most ugyanott látja az ellenfelet, és nem helyettesíti a helyi GUID-os támadóazonosítást.

AMIT A RENDSZER NEM ÍGÉR
Nincs korlátlan környékletapogatás, stealth-felfedés vagy minden névhez élő koordináta. Nincs ellenséges inspect, GS/GLS kérés vagy GearScoreLite-függőség a punkfunkcióhoz. A referencia-node nem garantált spawn; a questmarker nem bizonyít szerveroldali teljesítést. A súgó nyelvváltója csak a súgót fordítja. Az offline teszt a kódviselkedést ellenőrzi, nem helyettesíti a saját kliensbeli megjelenítés, hang és harci működés kipróbálását.
