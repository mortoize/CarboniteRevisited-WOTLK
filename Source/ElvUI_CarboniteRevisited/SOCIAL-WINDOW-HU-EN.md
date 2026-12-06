# Carbonite 0.3.12-beta1 — Enhanced Social ablak

ENHANCED SOCIAL: MOZGATHATÓ KÜLÖN ABLAK
A /mcr social közvetlenül megnyitja az enhanced social ablakot. A funkcióhoz a Social and sharing oldalon a Use enhanced social window legyen bekapcsolva; ennek kezdeti kapcsolása továbbra is reloadot kér. A Social window / Közösségi ablak csoportban Open és megerősítést kérő Reset window layout gomb is van.

Mozgatás: fogd meg a felső címsort. Átméretezés: húzd az ablak szélét vagy sarkát. A normál kiinduló méret 740×580 UI-egység; szokásos képernyőn a minimum 560×520, kisebb UI-területen ehhez igazodva csökken. A képernyőhatárhoz igazítás segít elkerülni az eltűnt ablakot. A natív ablakmenü zárolását fel kell oldani, ha nem tudod húzni. Harc alatt a mozgatás/átméretezés tiltott, a kért megnyitás vagy visszacsatolás harc után történik.

A Pals/Punks listák oszlopai követik az ablak szélességét. A Friends/Who/Guild/Chat/Raid oldalak a kliens eredeti social felületét használják: a rögzített méretű panel aránytartóan fér be, automatikus felnagyítás nélkül. A belső duplikált X elrejtődik, a külső X és az Esc az ablakot zárja. A natív Friends ablak visszaadásakor az eredeti skála, horgonyok és close gomb visszaállnak.

Az egyedileg mentett méret és pozíció megmarad. Csak a felismerhető régi félképernyős alapméret kap egyszeri kompakt méretet; a pozíciója is megmarad. A Reset kifejezetten ezt az egy ablakot állítja középre és alapméretre, más térképet vagy quest/támadóhistoryt nem töröl. RUIS Carbonite positions modullal a NxSocial elrendezés továbbra is átvihető; ha a követőn visszaugrik a méret, az etalonon állítsd be és készíts új /ruis capture mentést.

## English

ENHANCED SOCIAL: A MOVABLE STANDALONE WINDOW
/mcr social opens enhanced social directly. Enable Use enhanced social window under Social and sharing first; changing that initialization toggle still requires a reload. The Social window group also provides Open and a confirmed Reset window layout action.

Drag the title bar to move; drag an edge or corner to resize. The normal default is 740 by 580 UI units, with a 560 by 520 minimum on ordinary screens; bounds adapt to smaller UI canvases. Screen clamping helps keep the window reachable. Unlock the native window menu if dragging is disabled. Moving/resizing is blocked in combat, and requested opening/reparenting is deferred until combat ends.

Pals/Punks columns follow the window width. Friends/Who/Guild/Chat/Raid reuse the original client social pane: it fits proportionally without automatic enlargement. The duplicate inner X is hidden; the outer X and Escape close the standalone window. Releasing the native Friends frame restores its original scale, anchors and close button.

Custom size and placement are retained. Only the recognizable legacy half-screen default receives a one-time compact size, retaining its location. Reset explicitly centers and resets this window only; other maps and personal quest/attacker history are preserved. The RUIS Carbonite positions module can still transfer NxSocial geometry; if a follower size keeps reverting, adjust and capture it on the configured source.

Offline: 353 geometria/állapot ellenőrzés, 27 méretváltozat, régi natív túlméretezés reprodukciója, valódi Nx.Win Adj/Att/ILD/RLD és RUIS adapter. Élő kliensrender még nem történt.
