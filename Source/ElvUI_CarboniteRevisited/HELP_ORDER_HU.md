# Carbonite 0.3.10-beta1 — súgófejezetek sorrendje

Az ElvUI-fork Dropdown vezérlője explicit sorting lista nélkül nem a cím elé írt fejezetszámot tekinti kötelező rendezésnek. A korábbi súgó számozta a címeket, de nem adta át a sorrendet a vezérlőnek.

Javítás: a chapter select sorting callbackje ugyanabból a topics tömbből készíti az azonosítók rendezett listáját, amelyből a számozott címek származnak. Mindkét nyelven a kézikönyv 01–15 sorrendje érvényes. A kiválasztott fejezet azonosítója és a nyelv megmarad.

Ellenőrzés: az ElvUI helyi AceConfigDialog forrása a sorting értéket közvetlenül a Dropdown:SetList második paramétereként adja át. A regresszió mind a 15 azonosítót és a hozzá tartozó sorszámot összeveti a kézikönyv sorrendjével magyarul és angolul. A négy Carbonite suite és a punk/presentation tesztek sikeresek. Élő kliensbeli renderelés nem történt.

Telepítés: bezárt játék mellett a ZIP addonmappáját másold az Interface/AddOns alá, az azonos mappát felülírva. A személyes mentéseket őrizd meg. Elérés: /mcr help.
