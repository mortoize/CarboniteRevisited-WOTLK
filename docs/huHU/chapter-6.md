# Térkép, minimap és ablakkezelés

Az integrált minimap ugyanazt a natív Minimap frame-et használja a Carbonite térképében. Integrált módban az eredeti ElvUI-keret nem marad második minimapként látható; a Carbonite gombdokkolója összerendezi a gombokat. A scan belépés után néhány másodperces késéssel indulhat. A minimap és gombdokk átvételének ki-/bekapcsolása továbbra is reloadot igényelhet; ezek eltérnek a punkablak sor- és méretbeállításaitól.

Az első érvényes játékospozíciónál a térkép a jelenlegi zónára zoomol és a karakterhez középre áll, bekapcsolt követéssel. Ha közben a világtérkép nyitva van, ezt elhalasztja. A térkép jobb gombos menüjében a játékoskövetés és az automatikus skálázás külön funkció: a követés a középpontot, a skálázás a látható terület nagyságát befolyásolja. Ha a térkép rossz helyet mutat, ellenőrizd a követést, a kiválasztott zónát és a kézi térképmozgatást.

A dokkolt minimap mérete korlátos. A térképre illesztett natív overlay viszont világkoordinátákhoz igazodik; mérete a térkép zoomját követi, különben a terep és az ikonok elcsúsznának.

A punkablak mozgatása: /mcr -> Punk detection -> Lock window kikapcsolása, harcon kívül. A címsornál vagy szabad keretrésznél bal gombbal húzd a helyére, majd zárold vissza. A névsorok célzógombok. Az ablak skálája a saját ablakmenüben állítható; a Visible rows, Window width és Row height közvetlenül a Punk detection oldalon található. Ezek nem igényelnek reloadot. Harc közben a védett gombok geometriájának és célzásának módosítása halasztott.


ENHANCED SOCIAL: MOZGATHATÓ KÜLÖN ABLAK
A /mcr social közvetlenül megnyitja az enhanced social ablakot. A funkcióhoz a Social and sharing oldalon a Use enhanced social window legyen bekapcsolva; ennek kezdeti kapcsolása továbbra is reloadot kér. A Social window / Közösségi ablak csoportban Open és megerősítést kérő Reset window layout gomb is van.

Mozgatás: fogd meg a felső címsort. Átméretezés: húzd a jobb alsó fogantyút, vagy az ablak szélét/sarkát. A normál kiinduló méret 740×580 UI-egység; szokásos képernyőn a minimum 560×520, kisebb UI-területen ehhez igazodva csökken. A képernyőhatárhoz igazítás segít elkerülni az eltűnt ablakot. A natív ablakmenü zárolását fel kell oldani, ha nem tudod húzni. Harc alatt a mozgatás/átméretezés tiltott, a kért megnyitás vagy visszacsatolás harc után történik.

A Pals/Punks listák oszlopai követik az ablak szélességét. A Friends/Who/Guild/Chat/Raid oldalak tényleges átméretezéssel töltik ki a keretet; az oszlopok, a scrollterület és a látható sorok száma is igazodik. A betűméret változatlan marad. A belső duplikált X elrejtődik, a külső X és az Esc az ablakot zárja. A natív Friends ablak visszaadásakor az eredeti skála, horgonyok és close gomb visszaállnak.

Az egyedileg mentett méret és pozíció megmarad. Csak a felismerhető régi félképernyős alapméret kap egyszeri kompakt méretet; a pozíciója is megmarad. A Reset kifejezetten ezt az egy ablakot állítja középre és alapméretre, más térképet vagy quest/támadóhistoryt nem töröl. RUIS Carbonite positions modullal a NxSocial elrendezés továbbra is átvihető; ha a követőn visszaugrik a méret, az etalonon állítsd be és készíts új /ruis capture mentést.

SOCIAL BELSŐ PANELEK: A TELJES HELY HASZNÁLATA
A külső ablak átméretezését a Friends, Who, Guild, Chat és Raid tartalma is követi. Nem a betűket vagy a teljes Blizzard felületet nagyítjuk: a panel szélessége/magassága, az oszlopok, a scrollterület és a gombok horgonyai változnak.

A Guild és Who listák több függőleges hely esetén több sort mutatnak, legfeljebb 50-et; a görgetés natív marad. A guild játékosnézet és guild státusznézet külön sorpoolt használ. A Friends dinamikus listája a kliens saját mechanikáját használja, legfeljebb 64 újrahasznált sorhelyig. Az Ignore és Channel listák is a rendelkezésre álló területhez igazodnak. A gombok eredeti műveletei és jogosultságai megmaradnak.

A Raid oldalon a nyolc csoport két- vagy négyoszlopos rácsba rendeződik az ablak arányai szerint. A meglévő 40 játékosgomb a saját natív slotját követi; a drag/drop és a raidparancsok működése nem cserélődik le. Harc alatt nincs protected geometria-átrendezés, a frissítés harc után történik. Később betöltődő Blizzard_RaidUI esetén is felkerülnek a szükséges geometriahookok.

A natív ablak visszaadásakor az eredeti méretek, horgonyok, sorhatárok és scrollállapot visszaállnak; a bővített sorok rejtve maradnak a későbbi újrahasználatig. A karakter saját NxSocial méretét/pozícióját nem reseteljük, a meglévő RUIS Carbonite positions adapter továbbra is használható. Megnyitás /mcr social; a külső keret húzásával minden belső oldal elrendezése frissül.

SOCIAL FEJLÉCEK ÉS ÁTMÉRETEZŐFÜL
A Friends/Ignore/Pending belső fülek külön felső sorba kerülnek; a státuszvezérlő és a lista ez alatt marad. A guild offline-kapcsolója balra, a nézetváltó nyila és felirata külön jobb oldali helyre kerül. Az oszlopcímek és a sorok szövege azonos bal oldali horgonyhoz igazodik. Az örökölt ButtonText- és belső tabhorgonyok is újrarendeződnek, nem csak a külső gombkeretek.

Átméretezéshez húzd a jól látható jobb alsó fogantyút bal egérgombbal. Az elengedett méret a natív NxSocial elrendezésbe mentődik; a normál keret és címsor továbbra is használható. Zárolt ablaknál a húzófül sem módosít méretet. Harc alatt nem indít protected átméretezést, a folyamatban lévő méretezés lezárása szükség esetén harc után történik. A fogantyú egyetlen újrahasznált példány, nem keletkezik minden megnyitáskor új.

A pozíciót és az egyedi méretet a frissítés nem nullázza. A natív social ablak visszaadásakor az eredeti belső horgonyok és a szövegek igazítása is visszaáll. Frissítéshez nem kell mentést törölni. /mcr social nyitja az ablakot.
