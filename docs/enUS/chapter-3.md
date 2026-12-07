# Getting started, installation and commands

Revisited targets the original WoW 3.3.5a client and the WotLK ElvUI fork. Quest and gathering reference data are included. Separate Questie, Carbonite or GatherMate installations are not required; do not run the old full Carbonite alongside Revisited. Existing MCR companion folders can remain when installing a main-module hotfix.

Close WoW before updating. Copy the actual addon folder from the ZIP into Interface/AddOns, replacing the matching folder. Keep WTF/SavedVariables. Backing up settings before troubleshooting is useful; reinstalling the addon does not require deleting them. The canonical development collection and the live client installation are separate locations: release ZIPs still need to be installed.

/mcr opens ElvUI settings. /mcr help opens this bilingual help. /mcr status prints version and database state. /mcr map opens the map. /mcr quests opens the quest log. /mcr guild and /mcr raid open the redesigned Social views. /mcr buttons opens minimap button size and spacing settings. /mcr gather opens gathering settings. /mcr quest ID explains a particular quest's targets. /mcr refresh refreshes quest locations. The Carbonite Revisited page is also available through ElvUI's /ec command.

Choose Magyar or English on the Help page. This changes help content, not every historical Carbonite interface string. Supported settings are organized by topic without an advanced/legacy mode switch.


Travel routing: enable Map / Use travel routing to follow the next known portal, boat, zeppelin, tram or flight station. /mcr route lists transfers. Open the flight master map to refresh stations actually available to this character; old saved flags alone are not proof. Travel costs are estimates, not timetables or terrain-aware pathfinding. An unknown connection keeps the destination without a misleading straight arrow across continents. Portal direction and faction are respected; conditional Wintergrasp and Quel’Danas portals are not assumed available.


Buildings: near the 67 Cooking-route vendors and trainers, the arrow follows known walkable passages and stairs. This does not cover every building. When multiple floors overlap and the starting floor cannot be identified, start tracking on the street outside the entrance. The addon does not guess altitude. Following the passage sequence preserves the floor. An unknown or disconnected interior route is not replaced with an arrow through walls.
