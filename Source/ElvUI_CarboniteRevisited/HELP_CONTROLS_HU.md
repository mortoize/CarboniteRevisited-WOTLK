# Carbonite 0.3.9-beta1 — látható súgóvezérlők és alcímek

A 0.3.8 fejezetfájában a nyelvváltó csak a szülőoldalhoz tartozott, a kiválasztott fejezet már nem rajzolta ki. A korábbi teszt a nyelvi callbackot és az útvonalat ellenőrizte, a vezérlő látható helyét nem. A teljes fejezetszöveg egyetlen description widget volt, ezért a szöveges alcímek sem valódi UI-fejlécként jelentek meg.

Javítás: egyetlen olvasóoldal, legfelül Nyelv / Language és Fejezet / Chapter legördülő választóval; mindkettő ugyanabban a csoportban marad a szöveggel. Alatta fejezetcím, külön header típusú alcímek és teljes szélességű bekezdések. A 15 fejezet tartalma megmarad. Fejezetváltás és nyelvváltás nem navigál el a vezérlőktől, a kiválasztott fejezetet megőrzi. Nincs a nyelvváltót elrejtő tree-gyerekcsoport.

Ellenőrzés: minden fejezet mindkét nyelven, a két vezérlő ugyanazon az olvasóoldalon; nincs rejtett gyerekcsoport, valódi header/description tagolás; a szövegek egyeznek a standalone könyvekkel. A natív ElvUI-fork konfigurációs teszt és a négy Carbonite suite sikeres; 2875 punk/presentation ellenőrzés és a 27 geometriai eset sikeres. Élő WoW-renderelés nem történt, ezt továbbra sem állítjuk.

Telepítés: bezárt kliensnél írd felül a ZIP ElvUI_CarboniteRevisited mappájával az Interface/AddOns alatti azonos mappát. A személyes mentések megmaradnak. /mcr help nyitja az olvasóoldalt.
