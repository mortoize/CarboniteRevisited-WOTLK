# Guild: Rang és Zóna, MotD és note-szerkesztés

MEGNYITÁS ÉS NÉVSOR
/mcr guild vagy /mcr social, majd Guild. Name, Class, Level, Rank, Zone és Status egyszerre látszik; a Rang és Zóna között nem kell váltani. A fejlécgombok rendeznek, a kereső névben, classban és rangban keres. Prev / Next lapoz; a méretgomb 10/25/50/100 között vált. A Filter az oszlopok szerint szűr, a teljes névsoron; Apply alkalmaz, Clear filters töröl. A Status fejléc is rendez: növekvő, csökkenő, eredeti sorrend. Az Offline kapcsoló megmutatja a rendelkezésre álló offline adatokat. A korábbi zóna ilyenkor last known jelölésű, nem élő helyzet.

GUILD MOTD
A Guild MotD a névsor fölött olvasható. Közvetlenül módosítható mező, Edit gomb nélkül. OK vagy Enter ment, Cancel vagy Escape elvet. A natív korlát 128 karakter. Szerkesztés kizárólag CanEditMOTD jogosultsággal lehetséges. A program nem a rang nevéből találja ki ezt.

GUILD INFO
A Guild Info gomb külön, a Social mellé nyíló sidekick panelt nyit. Minden guildtag olvashatja; CanEditGuildInfo joggal közvetlenül szerkeszthető, legfeljebb 500 karakterben. Az Enter új sort szúr be, az OK ment, Cancel vagy Escape elvet. Az X csak ezt a panelt zárja; a névsor látható marad, a tag szerkesztőjének piszkozata megőrződik. A piszkozat bezárás után is megmarad ugyanebben a munkamenetben. A Refresh friss adatot kér. Betöltéskor még nincs mentési lehetőség; a valóban üres szöveg külön jelzést kap. A Member details, Guild Info, Guild Log és Filter egymást váltó sidekickek; az egyik megnyitása nem menti a másik piszkozatát. A Social bezárásával a sidekick is eltűnik.

GUILD LOG
A Guild Log gomb a játék saját guildeseményeit kéri le: invite, join, promote, demote, remove és quit. Az újabbak felül jelennek meg. Prev/Next lapoz, az oldalméret a közös 10/25/50/100 értéket követi, a szöveg görgethető. Refresh újra lekéri; a betöltés, a válaszhiány és az üres napló külön jelzett. A napló csak olvasható.

GUILD NOTE ÉS OFFICER NOTE
Kattints a tag nevére vagy a Member details gombra: külön sidekick nyílik a tag adataival, Whisper/Invite és note mezőkkel. A Guild Note (Public Note) és Officer Note külön, azonnal szerkeszthető mező, Edit gomb nélkül. Az OK vagy Enter ment, a Cancel vagy Escape elveti a piszkozatot. Mindkét natív korlát 31 karakter. Az Officer Note olvasásához CanViewOfficerNote, írásához CanEditOfficerNote kell; a Public Note CanEditPublicNote jogot használ. Jogosultság nélkül a privát tartalom nem látszik. A class-, spec-, spell- és itemnevek eredeti angol elnevezése megmarad.

PISZKOZAT ÉS MENTÉS
A piszkozat az adott guildhez és valódi karakterhez kötődik. Rendezés vagy másik tag kiválasztása nem irányítja át másik játékosra. A Cancel vagy Escape elveti a kiválasztott piszkozatot; gépelés önmagában nem ír a guildbe. Az OK/Enter előtt frissen ellenőrizzük a jogot, a tagot és az eredeti szöveget. Közben más által módosított note nem íródik felül csendben. Mentés után a szerver visszaigazolására várunk; timeout esetén frissíts, nincs automatikus újraküldés. A piszkozatok memóriában vannak, reloadra nem mentődnek.

PÉLDA
Válaszd ki a tagot, írd át közvetlenül a Public Note mezőt, majd OK vagy Enter. Várd meg a Saved állapotot. Az Officer Note külön mező; a kettő mentése nem közös művelet.
