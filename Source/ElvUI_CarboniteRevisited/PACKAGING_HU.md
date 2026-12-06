# Telepíthető csomag — 0.4.4-RC1

A kiadás egyetlen ZIP. A gyökerében kizárólag ez a három addonmappa található:

    ElvUI_CarboniteRevisited/
    MCR_Items/
    MCR_Nodes/

Ezeket közvetlenül a játék Interface/AddOns könyvtárába másold. Nincs Source, Development, Interface vagy AddOns burkolómappa. A csomagoló nem készít külön fejlesztői ZIP-et. A teljes fejlesztői forrás, kutatás és eszközök a helyi munkakönyvtárban maradnak. A régebben készített fejlesztői ZIP-ek az Archive/DeveloperPackages előzménytárba kerültek, nem aktuális telepítők.

A két MCR adatmodul LoadOnDemand betöltése megmarad. A két régi TOC-hoz szükséges kompatibilitási fájl, Bindings.xml, dinamikus Gfx/Snd assetek és licencek is a telepíthető addon részei. A Warehouse régi MCR_Transfer forrása helyben megmarad; személyes mentést ez a kiadás nem töröl.

Az új vendor-adatmodulokhoz teljes kliensrestart szükséges; a /reload önmagában nem feltétlenül frissíti a kliens TOC-cache-ét.
