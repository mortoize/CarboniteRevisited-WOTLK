# Carbonite 0.3.14-beta1 — social fejléc és resize grip

SOCIAL FEJLÉCEK ÉS ÁTMÉRETEZŐFÜL
A Friends/Ignore/Pending belső fülek külön felső sorba kerülnek; a státuszvezérlő és a lista ez alatt marad. A guild offline-kapcsolója balra, a nézetváltó nyila és felirata külön jobb oldali helyre kerül. Az oszlopcímek és a sorok szövege azonos bal oldali horgonyhoz igazodik. Az örökölt ButtonText- és belső tabhorgonyok is újrarendeződnek, nem csak a külső gombkeretek.

Átméretezéshez húzd a jól látható jobb alsó fogantyút bal egérgombbal. Az elengedett méret a natív NxSocial elrendezésbe mentődik; a normál keret és címsor továbbra is használható. Zárolt ablaknál a húzófül sem módosít méretet. Harc alatt nem indít protected átméretezést, a folyamatban lévő méretezés lezárása szükség esetén harc után történik. A fogantyú egyetlen újrahasznált példány, nem keletkezik minden megnyitáskor új.

A pozíciót és az egyedi méretet a frissítés nem nullázza. A natív social ablak visszaadásakor az eredeti belső horgonyok és a szövegek igazítása is visszaáll. Frissítéshez nem kell mentést törölni. /mcr social nyitja az ablakot.

## English

SOCIAL HEADERS AND RESIZE GRIP
Friends/Ignore/Pending tabs occupy their own top row, with status controls and list content below. Guild offline controls sit on the left; the view-switch arrow and label have a separate right-hand area. Column-header text and data text share their left edges. Inherited ButtonText and inner-tab anchors are repositioned along with their outer frames.

Drag the visible bottom-right grip with the left mouse button to resize. Releasing stores dimensions in the native NxSocial layout; border/title-bar interactions remain available. A locked window cannot be resized with the grip. Protected resizing cannot start in combat; finishing an existing drag can be deferred until combat ends. A single grip is reused across openings.

Existing position and custom dimensions are retained. Releasing the native social window restores original inner anchors and text alignment. Keep personal saved settings when updating. /mcr social opens the window.

A 0.3.13 ZIP-en reprodukált guild-label és Friends-tab/lista ütközés külön regressziója 146 ellenőrzést végez kilenc méreten, örökölt horgonykoordináták feloldásával. A grip 11 külön ellenőrzése sikeres. Ezek offline UI-modellek, nem új kliensscreenshot vagy élő renderpróba.
