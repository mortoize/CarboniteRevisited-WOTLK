# Telepítés és frissítés

Célkliens: eredeti World of Warcraft Wrath of the Lich King 3.3.5a, build 12340, Interface 30300. A Retail és a Wrath Classic más kliens.

Zárd be teljesen a WoW-ot. Az alábbi összes mappát közvetlenül az `Interface/AddOns` alá bontsd ki, a karakterválasztón engedélyezd az addont és a függőségeit, majd indítsd újra a klienst. A saját WTF/SavedVariables megőrzendő. Kötelező függőségek: ElvUI.

Addonmappák:

- `ElvUI_CarboniteRevisited`
- `MCR_Items`
- `MCR_Nodes`
- `MCR_IndoorData`
- `ElvUI_CarboniteRevisited_Documentation`

Frissítés előtt bezárt kliens mellett mentsd a SavedVariables-fájlokat. A fő mentett változók: MCRLegacyData, MCRCombatOpts, MCRMapOpts, MCRGatherDB, MCRCharacterData, MCRPunkAttackers. A modulmappák és beállítások megőrzendők; más játékos WTF-fájljaival ne írd felül őket.

Letöltés és hibajelentés: https://github.com/mortoize/CarboniteRevisited-WOTLK. Ha hasznosak az addonok, a fejlesztést a [Buy Me a Coffee](https://buymeacoffee.com/mortoize) oldalon támogathatod. Köszönöm! A támogatás önkéntes.

További nyelvi beállítás: `MortoizeLocale_ElvUI_CarboniteRevisited`. Az addon az eredeti SavedVariables mellett tárolja; az eredeti adatformátum és a kliens natív nyelve megmarad.

A difficulty jelzés és a tracking vezérlő az addongombok feletti fejlécben marad, összecsukott tálcánál is. A tracking eredeti menüje és a natív instance-állapot változatlan. A `/mcr gather status` kiírja az aktív módot, szűrőket, térképet, pontszámot és zoomküszöböt; a `/mcr gather refresh` a mentett beállítások módosítása nélkül újraépíti a réteget. A beállított zoomküszöb alatti pontok továbbra is rejtve maradnak.
