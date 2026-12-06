# Carbonite 0.3.13-beta1 — kitöltő social panelek

SOCIAL BELSŐ PANELEK: A TELJES HELY HASZNÁLATA
A külső ablak átméretezését a Friends, Who, Guild, Chat és Raid tartalma is követi. Nem a betűket vagy a teljes Blizzard felületet nagyítjuk: a panel szélessége/magassága, az oszlopok, a scrollterület és a gombok horgonyai változnak.

A Guild és Who listák több függőleges hely esetén több sort mutatnak, legfeljebb 50-et; a görgetés natív marad. A guild játékosnézet és guild státusznézet külön sorpoolt használ. A Friends dinamikus listája a kliens saját mechanikáját használja, legfeljebb 64 újrahasznált sorhelyig. Az Ignore és Channel listák is a rendelkezésre álló területhez igazodnak. A gombok eredeti műveletei és jogosultságai megmaradnak.

A Raid oldalon a nyolc csoport két- vagy négyoszlopos rácsba rendeződik az ablak arányai szerint. A meglévő 40 játékosgomb a saját natív slotját követi; a drag/drop és a raidparancsok működése nem cserélődik le. Harc alatt nincs protected geometria-átrendezés, a frissítés harc után történik. Később betöltődő Blizzard_RaidUI esetén is felkerülnek a szükséges geometriahookok.

A natív ablak visszaadásakor az eredeti méretek, horgonyok, sorhatárok és scrollállapot visszaállnak; a bővített sorok rejtve maradnak a későbbi újrahasználatig. A karakter saját NxSocial méretét/pozícióját nem reseteljük, a meglévő RUIS Carbonite positions adapter továbbra is használható. Megnyitás /mcr social; a külső keret húzásával minden belső oldal elrendezése frissül.

## English

SOCIAL CONTENT: USING THE AVAILABLE SPACE
Friends, Who, Guild, Chat and Raid content follows the outer window size. This resizes the actual panels, columns, scroll viewports and control anchors; it does not enlarge the fonts or scale the entire Blizzard UI.

Guild and Who show more rows when vertical space permits, capped at 50, using native scrolling. Guild player/status views retain separate row parents and pools. Friends uses the client's dynamic-list mechanism with at most 64 reusable row slots. Ignore and Channel layouts adapt too. Existing button actions and permissions are retained.

Raid arranges all eight groups into a two- or four-column grid according to the available aspect ratio. The original 40 member buttons follow their native slots; drag/drop and raid actions are retained. Protected geometry is deferred during combat. Load-on-demand Blizzard_RaidUI receives layout hooks when available.

Releasing the native window restores original dimensions, anchors, row limits and dynamic-scroll state; additional rows stay hidden for reuse. The character's NxSocial size/position is retained and the existing RUIS Carbonite positions adapter remains usable. Open /mcr social and resize the outer border to reflow the inner pages.

Ellenőrzés: a 3.3.5 natív GuildStatus_Update, WhoList_Update és DynamicScrollFrame függvényekkel, az eredeti XML template-nevek alapján. Kilenc méretváltozat / öt natív fül; geometria, listafeltöltés, eredeti állapot visszaadása és pool-újrahasználat. Élő kliensrender még nem történt.
