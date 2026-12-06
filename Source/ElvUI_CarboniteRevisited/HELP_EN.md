## Spellbook — 0.4.0-beta30: complete replacement

The replacement opens and closes in combat; there is no original-book fallback. Normal Spellbook/Pet bindings, the microbutton and /mcr spellbook use the new UI. Player and Pet books have separate prepared pages. In combat the page is fixed; icons, selfcast and pet autocast remain usable. Search, filter, paging, rank-view changes, dragging and resizing resume outside combat. Native-book/restore controls have been removed. Combat ending never reopens a closed window. Current HU/EN documentation is embedded in EC / Carbonite Revisited / Help. The beta29 section below is historical; its native-combat fallback no longer applies.

## Spellbook — 0.4.0-beta29

Use /mcr spellbook, /mcr spellbook pet, your normal bindings or the microbutton. Icons use/pick up abilities; names open full native tooltip details. Search names, ranks, categories or exact verified spell IDs. Twelve entries per page, native/name sorting, active/passive and pet autocast filters. All ranks follows the native CVar. Filter applies explicitly. Ctrl+F focuses the open panel search; Enter never casts. Inputs use native caret and blue focus feedback.

In combat the original book remains available. The native secure state driver closes the new window and releases its local search binding; combat end never reopens it. /mcr spellbook native opens the original UI once. Enable/language/compact/movers: EC / Carbonite Revisited / Spellbook. Three detailed HU/EN chapters are embedded in Help. Fully restart the client after installing new TOC files. Native rendering, casts, pets, drag/drop, combat security and performance still require live verification.

# Carbonite Revisited - User guide

## Getting started, installation and commands


Revisited targets the original WoW 3.3.5a client and the WotLK ElvUI fork. Quest and gathering reference data are included. Separate Questie, Carbonite or GatherMate installations are not required; do not run the old full Carbonite alongside Revisited. Existing MCR companion folders can remain when installing a main-module hotfix.

Close WoW before updating. Copy the actual addon folder from the ZIP into Interface/AddOns, replacing the matching folder. Keep WTF/SavedVariables. Backing up settings before troubleshooting is useful; reinstalling the addon does not require deleting them. The canonical development collection and the live client installation are separate locations: release ZIPs still need to be installed.

/mcr opens ElvUI settings. /mcr help opens this bilingual help. /mcr status prints version and database state. /mcr map opens the map. /mcr quests opens the quest log. /mcr guild and /mcr raid open the redesigned Social views. /mcr buttons opens minimap button size and spacing settings. /mcr gather opens gathering settings. /mcr quest ID explains a particular quest's targets. /mcr refresh refreshes quest locations. The Carbonite Revisited page is also available through ElvUI's /ec command.

Choose Magyar or English on the Help page. This changes help content, not every historical Carbonite interface string. Supported settings are organized by topic without an advanced/legacy mode switch.


Travel routing: enable Map / Use travel routing to follow the next known portal, boat, zeppelin, tram or flight station. /mcr route lists transfers. Open the flight master map to refresh stations actually available to this character; old saved flags alone are not proof. Travel costs are estimates, not timetables or terrain-aware pathfinding. An unknown connection keeps the destination without a misleading straight arrow across continents. Portal direction and faction are respected; conditional Wintergrasp and Quel’Danas portals are not assumed available.


Buildings: near the 67 Cooking-route vendors and trainers, the arrow follows known walkable passages and stairs. This does not cover every building. When multiple floors overlap and the starting floor cannot be identified, start tracking on the street outside the entrance. The addon does not guess altitude. Following the passage sequence preserves the floor. An unknown or disconnected interior route is not replaced with an arrow through walls.


## Your first ten minutes: setup walkthrough

1. OPEN AND CHECK
After login, run /mcr status. Note the version and database state. /mcr opens ElvUI settings; select the relevant topic under Carbonite Revisited. English control labels are retained throughout this manual so they match the configuration interface.

2. MAP AND FOLLOWING
Use /mcr map and check the current zone. Allow player coordinates to arrive. Move a few steps: with following enabled, your surroundings should stay centered. If you panned manually, check player following in the map menu. Zoom and following are separate controls.

3. MAKE IT READABLE
Custom windows use the ElvUI profile font and native styling. Buttons, headings and note/search fields match roster body size. Titles can be one point larger and counters one point smaller. Additional size and spacing controls are under Fonts and window style. Check one window first. Change scale, font size and row height separately so you can identify which adjustment helped.

4. CHOOSE YOUR FUNCTIONS
For questing, open Quests and tracker. For gathering, open Gathering and start with My professions. For enemy observations, enable both Enable detection and Show detection window under Punk detection. Detection and list visibility are separate functions.

5. VERIFY AND SAVE
Position and lock windows outside combat. To test detection in Dalaran, temporarily enable sanctuary detection; afterwards choose the setting you want for normal use. Exit normally so the client writes settings. Ordinary size adjustments do not require reloading after every change.

## Settings directory: where to find things

ELVUI
Custom windows use native ElvUI skins and the profile font. Print diagnostic status prints information for a bug report. /mcr buttons opens the dedicated Minimap buttons size/spacing page. Launcher layout selects Vertical (down), Horizontal (left) or Grid for the top-right tray. Launcher grid columns changes the Grid column count. Conflicting legacy font and skin controls are disabled.

MAP AND MINIMAP
Map appearance and behavior, native minimap integration and buttons, and Tracking HUD belong here. Tracking HUD is the direction/following interface, not the enemy list under Punk detection. A window's right-click menu may also contain local actions.

QUESTS AND TRACKER
Quest display, Quest Watch and Quest Sounds. Look here for tracker behavior and under Fonts and window style for shared window fonts. /mcr quests opens the quest log; /mcr quest ID diagnoses one quest's targets.

GATHERING AND PUNK DETECTION
Gathering controls resource categories and profession filtering. Punk detection contains detection, sanctuary testing, expiry, visible rows, dimensions and saved attackers. Its Map appearance and manual alerts subgroup contains map styling and manual alert controls.

FONTS AND WINDOW STYLE; GENERAL
The former groups fonts, skins and information windows. The latter groups general, menu and combat settings. The exact available controls can also depend on loaded modules.

SOCIAL AND SHARING; TOOLS AND MAINTENANCE
Social/team windows, communication and privacy are in the first group. Guide, Favorites where available, Modules and Reset are in the second. Reset is a maintenance action, not a normal update step. Help has its own language selector and chapters. There is no Advanced/Legacy display mode.

## Map, minimap and moving windows


Integrated mode uses the existing native Minimap inside Carbonite, with the old ElvUI holder hidden and Carbonite's button dock enabled. Button scanning may take a few seconds after login. Changing native minimap or button ownership may still require a reload; these settings are separate from punk-window row and size controls.

After the first valid player coordinates arrive, the map zooms to the current zone, centers on your character and enables player following. An open world map delays this initial action. Player following controls the map center; automatic scaling controls how much area is visible. If the map shows the wrong area, check follow mode, the selected zone and any manual panning.

The docked minimap has a size limit. The native overlay placed over the world map retains its world-coordinate scale so terrain and markers remain aligned.

To move the punk window, open /mcr -> Punk detection, turn off Lock window outside combat, drag its title or a free border area with the left mouse button, and lock it again. Player rows are targeting buttons. The window menu offers scaling. Visible rows, Window width and Row height are available directly under Punk detection and do not require a reload. Protected-button geometry and targeting updates wait until combat ends.


ENHANCED SOCIAL: A MOVABLE STANDALONE WINDOW
/mcr social opens enhanced social directly. Enable Use enhanced social window under Social and sharing first; changing that initialization toggle still requires a reload. The Social window group also provides Open and a confirmed Reset window layout action.

Drag the title bar to move; use the bottom-right grip or an edge/corner to resize. The normal default is 740 by 580 UI units, with a 560 by 520 minimum on ordinary screens; bounds adapt to smaller UI canvases. Screen clamping helps keep the window reachable. Unlock the native window menu if dragging is disabled. Moving/resizing is blocked in combat, and requested opening/reparenting is deferred until combat ends.

Pals/Punks columns follow the window width. Friends/Who/Guild/Chat/Raid resize to fill the available space, adapting columns, scroll viewports and visible row counts while retaining the font size. The duplicate inner X is hidden; the outer X and Escape close the standalone window. Releasing the native Friends frame restores its original scale, anchors and close button.

Custom size and placement are retained. Only the recognizable legacy half-screen default receives a one-time compact size, retaining its location. Reset explicitly centers and resets this window only; other maps and personal quest/attacker history are preserved. The RUIS Carbonite positions module can still transfer NxSocial geometry; if a follower size keeps reverting, adjust and capture it on the configured source.

SOCIAL CONTENT: USING THE AVAILABLE SPACE
Friends, Who, Guild, Chat and Raid content follows the outer window size. This resizes the actual panels, columns, scroll viewports and control anchors; it does not enlarge the fonts or scale the entire Blizzard UI.

Guild and Who show more rows when vertical space permits, capped at 50, using native scrolling. Guild player/status views retain separate row parents and pools. Friends uses the client's dynamic-list mechanism with at most 64 reusable row slots. Ignore and Channel layouts adapt too. Existing button actions and permissions are retained.

Raid arranges all eight groups into a two- or four-column grid according to the available aspect ratio. The original 40 member buttons follow their native slots; drag/drop and raid actions are retained. Protected geometry is deferred during combat. Load-on-demand Blizzard_RaidUI receives layout hooks when available.

Releasing the native window restores original dimensions, anchors, row limits and dynamic-scroll state; additional rows stay hidden for reuse. The character's NxSocial size/position is retained and the existing RUIS Carbonite positions adapter remains usable. Open /mcr social and resize the outer border to reflow the inner pages.

SOCIAL HEADERS AND RESIZE GRIP
Friends/Ignore/Pending tabs occupy their own top row, with status controls and list content below. Guild offline controls sit on the left; the view-switch arrow and label have a separate right-hand area. Column-header text and data text share their left edges. Inherited ButtonText and inner-tab anchors are repositioned along with their outer frames.

Drag the visible bottom-right grip with the left mouse button to resize. Releasing stores dimensions in the native NxSocial layout; border/title-bar interactions remain available. A locked window cannot be resized with the grip. Protected resizing cannot start in combat; finishing an existing drag can be deferred until combat ends. A single grip is reused across openings.

Existing position and custom dimensions are retained. Releasing the native social window restores original inner anchors and text alignment. Keep personal saved settings when updating. /mcr social opens the window.

## Quests and gathering


The embedded quest database is reference material; the server quest log and completion response describe current progress. An unknown or mismatched objective must not borrow another objective's location. /mcr quest ID explains the targets and requirements. Some entries are event-start locations, crafted-item requirements, reputation gates or item-use instructions rather than enemy spawn points.

A marker can represent one of several possible sources. Earlier quests are not treated as completed merely because they are part of a chain. Zone and quest changes refresh relevant locations; repeated objective-counter updates do not continuously rebuild the whole database.

In gathering settings, My professions selects learned gathering professions, All resources displays all categories, and Choose categories enables the individual switches. Herbalism, Mining, Skinning, Fishing pools, Fishing waters, Material drops, Gas clouds and Treasure are separate categories. Within my skill level applies skill filtering. Built-in markers indicate possible locations, not guaranteed currently spawned nodes. Successful personal observations are isolated by realm. My observations only restricts the display to those observations. Old import and delete tools are not necessary for a normal version update.


Use /mcr farm 41809 with the fishing mode selected in Gathering. Use /mcr farm 41809 nearest to compare shores and schools together, or /mcr farm 41809 schools to find a school. /mcr farm stop removes this destination. Area-only catches show the name of the fishing area.

## Quest workflow: objectives and wrong markers

START WITH THE SERVER QUEST LOG
Accept the quest, read its full text and check the requirement. Map markers assist navigation; they do not replace server objective progress. An item may drop from several enemies, be purchased or crafted, or require using another item. These are different tasks.

IF NO MARKER APPEARS
Run /mcr quest ID, replacing ID with the numeric quest identifier from a quest link or a verified source. Do not substitute the quest name. Check what kind of objective is reported. Missing/mismatched objectives, event requirements and unavailable locations are different cases. /mcr refresh refreshes quest locations; it does not repair the reference database itself.

IF A MARKER LOOKS WRONG
Compare the zone, quest stage and objective name. Not every possible spawn is currently active; an event location may require dialogue or item use. A private server's different spawn does not establish that the reference describes the same server state. Coordinates are not invented for uncertain locations.

A USEFUL QUEST BUG REPORT
Include quest ID and name, exact objective text from the log, zone and coordinates when available, /mcr quest ID output, and expected versus actual behavior. Say whether the quest is active, completed or already turned in. For a chain, distinguish server-confirmed progress from assumptions about earlier steps. Do not clear quest history as a general update repair.

## Gathering: interpretation and practical setups

AREAS AND POINTS
Quest creatures and collection objectives with multiple known locations use Carbonite's native area display. Cloth, other creature drops and Skinning use separate possible-spawn footprints, without filling the empty space between camps. Boundaries are approximate, not surveyed walkable paths or guaranteed live spawns. Two-dimensional records cannot identify an indoor floor.

Every creature spawn adds individual farm positions to the area view. Vendors, trainers, single-location quest objectives, herbs, ore and fishing schools keep precise markers. Existing fishing area names and verified shore points are unchanged.

Item-based farm navigation approaches a known spawn and reports arrival in the selected area. The target and highlight remain; leaving restores guidance. Stopping or replacing the search removes only its owned farm target. Entering an area never completes a quest; progress still comes from the game.

TWO DIFFERENT DATA SOURCES
Built-in nodes are possible resource locations. Personal confirmed observations come from successful gathering and are isolated by realm. Neither guarantees a node is currently present: somebody may have gathered it, another spawn may be active, or server placement may differ. Map density is not a live stock report.

PROFESSION-FOCUSED VIEW
Choose My professions for your learned gathering professions. Within my skill level adds skill filtering. If few markers remain, check profession and skill before assuming a database failure. Recheck the filters after changing professions.

PLANNING AND PERSONAL EXPERIENCE
For route planning, All resources or Choose categories may suit you better. The latter enables manual categories: Herbalism, Mining, Skinning, Fishing pools, Fishing waters, Material drops, Gas clouds and Treasure. Use My observations only for your own proven locations. A new character or realm may initially have no personal observations; this does not mean the built-in database is empty.

WHY IS A MARKER MISSING?
Check mode, category, skill filtering and the personal-observations switch, then zone and zoom. Change one filter at a time. To report a successfully gathered node that was not recorded, include node name, realm, zone, coordinates, profession and skill. Before importing or deleting, identify which data source you intend to alter. Neither operation is necessary for a normal version update.

## Punk detection, ordering and class


Enable detection is the master switch. Sources are observed target/mouseover players and hostile-player combat-log events; legacy Carbonite peer reports can provide separate observation locations. This is not a radar that reveals every nearby or stealthed player. Map markers are approximate detection locations, not live enemy GPS coordinates.

Sanctuary detection is off by default. Enable Detect in sanctuary areas too / Sanctuary teszt to test in Dalaran: target or mouse over an opposite-faction player. Friendly cities are not sanctuary exclusions: Stormwind detection can work independently of your PvP flag and whether that opponent is currently attackable. Same-faction duel targets and NPCs do not become opposing-faction detections through this path.

Dungeon and raid instances, battlegrounds, arenas and organized combat-status world-PvP areas always disable detection, attacker recording and warnings, regardless of the sanctuary toggle. Active observations are cleared; saved attackers and manual notes remain. Leaving restores the configured behavior. Party or raid membership in the open world does not disable detection. The active list defaults to 20 players and is configurable up to 50. Inactivity expiry defaults to 60 seconds; new observations refresh it. Expired active detections do not erase manually saved punk notes.

The HUD places the closest available range brackets first. Ties use alphabetical name order, then first detection time, older first. Lower-bound-only ranges follow finite brackets; completely unknown ranges go last. The 3.3.5 client cannot provide an exact distance for every observed enemy, especially a combat-log name without a unit token. Revisited reads an available LibRangeCheck library and never invents a distance from the observer's map position. During combat, rebinding the secure target-button order waits until combat ends so displayed names cannot target a different player.

UnitClass supplies class information for target/mouseover units. Observed combat-log GUIDs are resolved automatically through GetPlayerInfoByGUID, without clicking or inspecting. Unavailable data receives a small bounded retry budget; unknown classes stay unknown. There is no hostile inspection or GS/GLS request path.


## Punk settings reference and examples

DETECTION AND RETENTION
Enable detection is the master switch and defaults to on. Turning it off also stops attacker recording and warnings. Show detection window controls only the separate list. Detect in sanctuary areas too defaults to off; it permits Dalaran and other sanctuary areas but cannot override dungeon, raid-instance, battleground or arena exclusion.

Maximum tracked players: 1–50, default 20. This caps active observations, not visible rows. Expire after inactivity: 10–180 seconds, default 60. Expiry is measured from the most recent observation and refreshed by new observations. When capacity is reached, older observations are removed first. Capacity trimming and the HUD's distance ordering are separate rules.

PRESENTATION
Visible rows: 1–30, with a fallback of 5 when no prior value exists. Window width: 100–400, default 160. Row height: 12–28, default 14. These are window-local dimensions; window and UI scale also affect apparent screen size. Long names can be clipped rather than wrapped. Increasing row height alone does not select a larger font.

EXAMPLE: SMALL WINDOW, MORE ACTIVE NAMES
With Maximum tracked players = 20 and Visible rows = 5, up to 20 active observations can remain while the HUD draws at most the first five. This is not lost data. With Maximum tracked players = 3 and Visible rows = 10, three active players cannot fill ten rows. The window does not promise ten placeholder rows.

EXAMPLE: A READABLE LIST
Outside combat, try width 220 and row height 18, then inspect several longer names. Adjust scale or font size afterwards. Disable Lock window, drag the title area and lock it again. During combat, wait for combat to end: secure targeting rows may retain their layout until then. Applying these size changes normally needs no reload.

## Dalaran test and verifying warnings

1. Outside combat and outside battlegrounds/arenas, open Punk detection. Enable Enable detection, Show detection window and the sanctuary option. Without the latter, an empty list in Dalaran is intentional.
2. Target or mouse over a visible opposite-faction player. The addon uses target/mouseover data; you do not need to click a HUD row to obtain class information. Allow a short time for events and list updates.
3. Check the name and class. Missing class can mean GUID resolution is not ready. Useful range ordering requires an available range library to return data for that unit token. Alphabetical ordering of two unknown-range names does not demonstrate a broken proximity sort.
4. Resize and move the window outside combat. The first name should start inside the frame below the title. Check short and long names, different row counts and your UI scale. If it differs, include a screenshot, version, width, row height, row count and scale in your report.
5. For expiry testing, clear the target and stop hovering over the player. Other observation sources can still refresh the record. TTL is not measured from the first time you saw the name.

WHAT THIS DOES NOT TEST
A peaceful Dalaran target does not automatically become a saved attacker. History requires a qualifying hostile-player event directed at your character in an enabled area. NPC attacks, other people's fights and battleground damage are unsuitable tests. A normal detection chat message is separate from the saved-attacker Raid Warning.

TESTING RW
Enable Raid Warning for saved attackers when a previously recorded attacker is observed locally again. Account for both cooldowns and the client's sound settings. No command to fabricate a saved attacker is promised. Afterwards set sanctuary detection to your preferred value.

## Saved attackers and Raid Warning


A hostile-player combat event directed at your own character can create a saved attacker record by GUID. Relevant events include melee/ranged/spell damage, periodic damage, misses, drains/leeches, interrupts and debuffs. Healing, NPC activity and two other players fighting each other do not create your personal attacker record. Pet or guardian owners are not guessed from missing information.

A saved attacker observed locally again can trigger a strong Raid Warning and sound. This is local to your screen; it does not send raid chat. The default per-attacker cooldown is 60 seconds, with a separate global minimum of five seconds between warnings. Raid Warning for saved attackers controls the warning and the cooldown can be adjusted from 30 to 300 seconds.

Saved attackers lists the history. Forget selected attacker removes one record. History defaults to 200 records and is configurable up to 500, separately from the smaller active detection list. Records are isolated by character and realm and survive restarts. Entering a battleground or arena does not delete history, but recording and warnings stop there.


## Saved data, updates and maintenance

UPDATE PROCEDURE
1. Exit WoW. 2. Copy personal WTF/SavedVariables data if you want a restore point. 3. Replace the matching Interface/AddOns folder with the actual addon folder from the ZIP. 4. Start the client, check its AddOns list and verify the version with /mcr status. Avoid accidentally nesting AddOns/ElvUI_CarboniteRevisited/ElvUI_CarboniteRevisited.

WHAT IS PRESERVED?
Account-level SavedVariables names are MCRLegacyData, MCRCombatOpts, MCRMapOpts and MCRGatherDB. Character-level names are MCRCharacterData and MCRPunkAttackers. One file can contain multiple variables; every variable name is not a separate filename. Active punk observations are short-lived; saved attackers persist. Manual punk notes are separate from attacker history. Forget selected attacker is not a general settings reset.

WHY CLOSE THE CLIENT?
The client saves its in-memory state when exiting and can overwrite manual SavedVariables edits made while it was running. Update files and restore personal data with the client closed. Make ordinary setting changes through the interface.

RESET AND RESTORE
Use Tools and maintenance reset actions only when you understand their scope. For a misplaced window, check lock, position, size and scale first. Deleting the whole WTF directory is not a normal repair. Reinstalling older code does not automatically restore older personal data; use your backup for that. Do not combine the old full Carbonite runtime with Revisited.

CHARACTER LAYOUTS AND ROLEUISYNC
In Tools and maintenance, choose a realm.character in Source character, then use Import window layout. Confirmation reloads the UI. Window/list/toolbar layouts are deep-copied; quest, taxi, node, social and attacker history are not transferred. Later movement does not change the source character layout.

For a RUIS follower, the next RUIS apply may replace a manual Carbonite import. Capture persistent templates on the configured common source character and talent. Carbonite positions and Carbonite Revisited settings in COMMON mode use the common-source template. Missing snapshots are now listed in status rather than reported as a complete restore. Punk flags, limits, TTL, warnings and HUD dimensions are supported; actual attacker history and personal data stay local.

Mortoize to Khamadore tank example: on Mortoize talent 1, unlock the Tank/DPS template in the RUIS overview. /ruis wa save all explicitly saves and publishes ALL WA geometry while retaining the old root selections. This is a master action, not automatic capture; a locked template blocks it. Then /ruis capture saves the remaining modules, including Carbonite. Reload or log out to persist. On Khamadore tank, /ruis apply, followed by reload when requested. WA triggers, scripts and load rules are unchanged. For new imports with changed UIDs, use the separate /ruis wa restore; automatic synchronization retains strict UID matching.

## Troubleshooting by symptom

MODULE MISSING / OLD VERSION LOADED
Check ElvUI and Revisited in the AddOns list, the actual client installation path, ZIP extraction depth and /mcr status version. Updating a different WoW folder does not update the client you launch.

DUPLICATE OR MIS-SIZED MINIMAP
Check integrated mode and whether another addon also takes ownership of the native minimap. Ownership changes may require reinitialization/reload. Button discovery can be delayed after login. Change one addon's minimap behavior at a time. If the map does not follow you, check follow mode separately; it is not a size setting.

NO PUNKS / LIST DISAPPEARED
Check the master switch, Show detection window, sanctuary option and battleground/arena state first. Then obtain a fresh opposite-faction target/mouseover observation. TTL and capacity intentionally reduce the active list. Saved attacker history does not mean that player is currently observable.

MISSING CLASS OR RANGE
Class: the client has not resolved the GUID; the addon does not invent it. Range: a combat-log name alone is not a unit token, and the range library cannot provide data for every player. Hostile inspection does not solve these cases. Reordering may wait during combat to preserve displayed-name/target consistency.

NO RW OR SOUND
Is the player actually in Saved attackers? Was there a fresh local observation? Is the warning enabled, have both the personal and five-second global cooldowns elapsed, and is the area enabled? Check client audio settings too. Local RW requires no raid permission and sends no raid-chat message.

MISALIGNED ROWS / SIZE DOES NOT CHANGE
Verify the version and wait until combat ends. Change one size value outside combat, then check the first row against the title area. Report a full-window screenshot plus dimensions and scale. The 0.3.7 repair does not reset saved window position.

STUTTER OR LUA ERROR
Start with the first full stack trace, time, situation and version. Say whether it occurred at login, zone transition, in combat or when opening settings. Hundreds of repetitions alone do not identify the cause. A SpecializedAbsorbs stack can originate in another addon's embedded library; preserve the file path.

## Glossary and operational limits

ACTIVE OBSERVATION: a temporary record of a recently observed player, subject to TTL and capacity.
SAVED ATTACKER: a persistent GUID-based record of a qualifying player attack against your character, not a copy of the active list.
MANUAL PUNK NOTE: a personal, manually maintained note, separate from automatic attacker history.
GUID: the client's player identifier; persistent attacker matching uses more than a matching name.
UNIT TOKEN: a queryable client unit such as target or mouseover. A name in chat or a combat log is not by itself a unit token.
TTL: lifetime since the most recent observation, refreshed by new data.
COOLDOWN: minimum interval between repeated warnings, not observation lifetime.
SANCTUARY: an area reported as sanctuary by the client, such as Dalaran; not every friendly city is one.
SECURE / COMBAT LOCKDOWN: client restrictions on protected targeting buttons during combat. Geometry and target binding changes are deferred.
RANGE BRACKET: an estimated interval, not guaranteed exact yards. Unknown does not mean zero distance.
PEER REPORT: an observation received from another Carbonite user. It does not prove your client currently sees the opponent there and does not replace local GUID-based attacker identification.

WHAT THE SYSTEM DOES NOT PROMISE
No unrestricted nearby-player scan, stealth reveal or live coordinates for every name. No hostile inspection, GS/GLS request or GearScoreLite dependency for punk features. A reference node is not a guaranteed spawn; a quest marker does not establish server completion. The help language switch translates help only. Offline tests verify code behavior and do not replace checking rendering, audio and combat behavior in your client.

## Settings and troubleshooting


All supported controls are organized into ordinary topics: map and minimap; quests and tracker; gathering; punk detection; fonts and window style; social sharing; general behavior; tools and maintenance. There is no Advanced/Legacy switch: settings are accessible in their corresponding topic. Custom views use native ElvUI skins and the profile font. Conflicting legacy font-face and skin controls are disabled. Font size and spacing can remain independently adjustable.

Forbidden battleground-punk controls, the duplicate sanctuary switch and the ignored legacy quest-history toggle have been removed from the visible interface. Saved values were not cleared wholesale. Reset tools and options requiring actual reinitialization are available under Tools and maintenance. Only settings that explicitly require it need /reload.

If the punk window is absent, check the master switch, Show detection window, sanctuary/instance status, recent observations and visible row count. New target-button layouts may be deferred in combat. Missing class or range can be a client-data limitation. For Lua errors, include the first full stack trace and addon version rather than only the count of later repetitions.

SpecializedAbsorbs errors may originate in another addon's embedded library. The supplied library hotfix updates the affected library files; it does not globally replace WoW's UnitHealthMax API. After installing Carbonite and library hotfixes, verify sound, protected-button behavior and the actual window layout in the live client.


## Text inputs: focus border and caret

ACTIVE TEXT INPUTS
An editable field with actual pointer or keyboard focus has a persistent Mortoize-blue (76b8e7) border. WoW provides the native blinking insertion caret; where the client API supports it, the requested interval is 0.5 seconds. Hover alone does not activate an editor. Only the field with real focus is highlighted. Repeated layout/style updates do not restart its caret timing.

COVERAGE
Shared handling covers Guild search, MotD/Public/Officer/Guild Info, Favourites editors and search, Filter editors, inherited Guide/quest searches and Carbonite edit popups. A scrolling multiline editor highlights its visible viewport, keeping the background away from its text. EC single-line/multiline inputs, slider numeric editors, the Carbonite color picker R/G/B/HEX/alpha fields and Carbonite launcher mover grid/X/Y fields are included. Native Social fields receive the decoration only while owned by the Carbonite view.

FOCUS AND SAVING
Blur, disable, hide and pooled reuse restore the actual resting/profile border, including alpha. Changing focus or border color does not save data. Existing selection, copying, typing and each field's Enter/Escape/OK/Cancel behavior remain intact. Guild notes still require their existing explicit save action. No input-catching overlay or continuous cursor polling is added.

VALIDATION
Switch focus between adjacent fields, type and select text, then try Escape, close and reopen. Check long Guild Info and Favourites text while scrolling. Actual caret animation and pointer behavior require a live client check; offline widget tests verify Lua paths and requested C calls.

## Map position, zone and instance floor

PLAYER POSITION AND VIEW
Your position is independent of the map being browsed. Player sampling reads the real zone and restores the selected native map and floor. Browsing an open Blizzard World Map is not overridden.

INVALID OR OLD DATA
A zero or invalid sample is not a live position. The player arrow is hidden and following/navigation wait for a valid sample. /mcr status reports the zone, sample map, floor and readiness. Check these after zoning or teleporting.

PARTY AND RAID
Player and group member positions have distinct sources. The existing Carbonite message format is retained; the receiver accepts space-padded numeric fields and encoded instance floors. Members on another floor are not placed at the same XY on the current floor. Expired peer positions are not rendered as live.

INSTANCE FOLLOWING: THE CULLING OF STRATHOLME
The physical instance floor is verified independently of the browsed floor. The two CoT map pages have different tile offsets; player and party/raid pins, map centering and saved destinations now use those same offsets. With player following enabled, the map returns to the current floor. Turning automatic scaling off preserves zoom while still centering on a floor change. Follow off and dragging preserve the selected floor. An open Blizzard world map is left alone. A stable instance is reverified after at most half a second; zone, subzone, file and selected-floor changes invalidate immediately. Invalid or unsupported floors cannot produce a verified position.

If the map and minimap disagree again, run /mcr status inside the instance. Map reports real/view/sample/floor/ready/issue. Instance reports the native map file, selected floor, artwork ID and follow/automatic-scaling settings. Followed artwork must belong to the physical instance. Offline tests do not replace checks of the actual server/client map responses.

## Minimap buttons: size, spacing and layout

TOP-RIGHT CORNER
The large Carbonite button starts separately in the top-right corner. Left click opens the map, right click the native menu, and middle click the Guide. Closing the map does not hide it.

MOVING AND POSITION
On /mcr buttons select Move buttons. Drag the Carbonite buttons anchor in ElvUI move mode, then use the native Lock button. The C launcher and tray move together; position is saved in the ElvUI profile. Reset button position only restores the top-right position; Reset button layout restores sizes/gaps/shape. Moving is disabled in combat. Near left and bottom edges, the tray grows toward the screen interior.

MINIMAP BUTTONS SETTINGS
/mcr buttons opens ElvUI Carbonite Revisited / Minimap buttons directly. You can also select that page under /mcr. Icon size controls collected buttons: 16–48 UI units, default 28. Gap between icons is the space between button edges: 0–20, default 0. Gap below Carbonite is the space beneath the main button: 0–32, default 0. Carbonite button size is 28–64, default 44. No hidden container margin is added. Compact column example: Icon size 28, both Gap controls 0, Carbonite button size 44.

LAYOUT
Launcher layout defaults to Vertical (down), following the C button downward. Horizontal (left) extends left; Grid uses Launcher grid columns, from 1 to 6, default 4. The column selector is active only for Grid. Layouts wrap into a new column to the left or a new row below at screen edges. Visible buttons retain their relative order; hidden or removed entries leave no empty slots. Map pins, POIs, nodes and quest markers are not addon launchers.

APPLY AND RESET
Changes appear immediately outside combat without reload. During combat only the saved profile value changes; frame geometry updates afterwards. Sizes and layout are saved per ElvUI profile. Reset button layout restores sizes, gaps and vertical layout while retaining icon order, expanded state and visibility preferences. Legacy dockSide/column/spacing data are retained; the controls on this page govern the new tray.

EXPAND AND VISIBILITY
The + button expands and - collapses the tray. Shift-left-click on Carbonite does the same. The tray starts expanded and remembers your choice. The main button, toggle and tray containers have no black panel backdrop. Hide launcher tray hides the tray and toggle; Show Carbonite minimap button separately controls the main launcher. Disabling management restores original parents, anchors, scale and layers. /mcr status also reports configured sizes and gaps.

AUTOMATIC LAUNCHER ORDER
The large Carbonite button stays separate. The clock remains immediately below it, with normal profile text and its own dimensions; it is outside the small icon tray and remains visible when collapsed if the native clock is enabled. Tray order is Calendar, Map, Mail indicator, Dungeon Finder indicator, own Mortoize addons, then other launchers. Hidden Mail/Dungeon Finder or other buttons consume no space and regain their priority when shown again.

Own addons are identified by actual launcher/broker names and the Mortoize family, not every ElvUI plugin. Examples include GRM, GearLens, GuildDKP, Auctions, Raid Cooldowns, Raid Fails and DeathRollMate when their launchers are visible and collectible. No extra icon is created for an addon without a launcher.

Existing saved order is retained within each group. Late-loading own icons also precede third-party launchers; rescanning and profile changes remain stable. Priorities apply in every layout and profile. Vertical grows down, while Horizontal/Grid preserve the same logical order with existing screen-edge wrapping. Size, gaps, position and transparent host styling are preserved. Combat defers arrangement; original click actions and indicator states remain unchanged.

## Guild: Rank and Zone, MotD and note editing

OPENING AND ROSTER
Use /mcr guild or /mcr social and select Guild. Name, Class, Level, Rank, Zone and Status are visible together. Click column headings to sort; search matches name, class and rank. Prev / Next changes pages; the size button cycles 10/25/50/100. Filter uses the actual columns across the full roster; Apply applies it and Clear filters removes it. Status also cycles ascending, descending and original order. Offline shows the available offline data. Its zone is marked last known rather than live.

GUILD MOTD
Guild MotD appears above the roster. Edit the field directly. OK or Enter saves; Cancel or Escape discards. The native limit is 128 characters. Editing requires CanEditMOTD; permissions are not inferred from rank names.

GUILD INFO
Guild Info opens an attached sidekick beside Social. All guild members can read it; CanEditGuildInfo permits direct editing, up to 500 characters. Enter inserts a newline; OK saves, Cancel or Escape discards. X closes this panel only; the roster remains visible and the member editor draft is retained. Closing retains a draft for this session. Refresh requests current data. Saving is disabled while data is unavailable; confirmed empty text has its own status. Member details, Guild Info, Guild Log and Filter replace one another in the sidekick slot; switching never submits a draft. Closing Social also hides the sidekick.

GUILD LOG
Guild Log requests the game server's guild events: invite, join, promote, demote, remove and quit. Newer entries appear first. Prev/Next changes pages using the shared 10/25/50/100 page size; text also scrolls. Refresh requests an update. Loading, no response and an empty log have separate states. The log is read only.

PUBLIC AND OFFICER NOTES
Select a member or click Member details to open the attached member sidekick with details, Whisper/Invite and notes. Guild Note (Public Note) and Officer Note are directly editable independent fields with no Edit button. OK or Enter saves; Cancel or Escape discards the draft. Both native limits are 31 characters. Officer Note visibility requires CanViewOfficerNote and editing requires CanEditOfficerNote; public notes use CanEditPublicNote. Private content is hidden without view permission. Original English class, spec, spell and item names are retained.

DRAFTS AND SAVING
Drafts belong to the actual guild and member. Sorting or selecting someone else never redirects a draft to a different person. Cancel or Escape discards that draft; typing alone never writes to the guild. OK/Enter rechecks permission, membership, current native index and original text. Concurrent changes are not silently overwritten. Saving waits for server confirmation. A timeout requires refresh; there is no automatic resubmission. Drafts are memory-only and do not survive reload.

EXAMPLE
Select a member, type directly into Public Note and use OK or Enter. Wait for Saved. Officer Note is a separate field; these are independent saves.

## Raid: subgroup movement and player swapping

OPENING
Use /mcr raid or the Social Raid tab. Eight groups hold at most five players each. Narrow windows use a scrollable two-column layout without shrinking names. L: raid leader, A: assistant, MT: Main Tank, MA: Main Assist. Class alone never implies healer/DPS role.

MOVE AND SWAP
Enable Edit groups. Drag a member onto an empty slot in another group to move, or onto another member to swap. The visual row within a subgroup is not a separate raid setting. Without dragging: select a player, choose Group and click Move. For a full group choose Swap with, then Swap. A subgroup never exceeds five members.

PERMISSION AND CONFIRMATION
Raid leaders and assistants can edit; members can view. Every operation rereads the roster and resolves current indices using actual member identity. It never relies on a stale raid1 index. Wait for RAID_ROSTER_UPDATE confirmation before another write. This Social editor edits outside combat; protected layout changes are also deferred.

NORMAL PARTY
A party has one five-player group. Its leader can Convert to Raid when native level/LFG requirements permit. Other members cannot convert. Ready check and Raid Info use native operations. Right click uses the selected member native raid menu.

## Inherited tools: Guide, Graph, Events and Info

COLUMN FILTERS AND SORTING
The pager Filter button opens an attached sidekick for the current view's actual columns. The list remains visible; closing it also closes the filter. Opening during combat is deferred and only completes for a still-visible list. Text: contains; numbers: minimum/maximum; dates: YYYY-MM-DD HH:MM; multi-select: All or selected values. Values within a column use OR; different columns use AND. Apply saves the query. Clear filters resets filters and sorting. F:n shows the active column-filter count. Queries are stored per view in the active ElvUI profile.

Left-click a heading for ascending (^), descending (v), then source order. Right-click opens filters; Shift-drag retains native column resizing. Numbers and dates sort by original values; unknowns stay last. Quest/objective and Favorites folder groups remain together. Level is offered only in views that actually display levels. Queries cover every page; paging does not rescan quest eligibility or all routes.

Guide category icons control map selection without automatically starting nearest navigation. Use a destination row/icon or Navigate nearest/selected to navigate. The existing clock sits separately below the large Carbonite button at normal profile font size. Icon size/order and tray collapse do not shrink, relocate or hide it.

PAGED LISTS
Browsing lists default to 25 rows per page. Prev / Next, or < / > in narrow panels, change pages; the number button cycles 10/25/50/100 rows. EC -> Carbonite Revisited -> Lists and paging -> Rows per page saves the shared size in the active ElvUI profile. Search and sorting include all results; Navigate nearest searches every filtered page.

Guide result and category/item lists format only the current page. Quest browsing no longer estimates every giver route; large nearest searches span frames and cancel on a different search. Guild roster paging retains selected member and explicit note-save identity. Quest watch and Info HUDs stay compact, and the raid-group board stays together for editing.

QUEST GIVERS - AVAILABLE TO ACCEPT ONLY
Guide -> Quest Givers shows Quest, Quest giver, Zone and Level together. Completed and accepted quests are excluded, including completed repeatables. Prerequisites, exclusive quests, race/class/level, skill/specialization, reputation, item and spell requirements apply. The list waits for server completion history.

Search quest/giver/zone names or an exact quest ID. Row/icon and Navigate nearest / selected route to the actual NPC/object giver, never an item drop source. Quest-log and character requirement events refresh the view; navigation rechecks availability. Show Completed Quest Givers (map only) affects the map layer only. Live server scripting/phases and NPC presence still depend on the server.

MAIN BUTTON AND MENU
Right-click Carbonite for the tools menu. Help opens this EC chapter; Options opens ElvUI configuration. Show Map opens the map and Show Guide opens the Guide. Minimap buttons controls size/gaps/layout; Move buttons opens the native ElvUI anchor. Normal left click opens the map, middle click the Guide.

GUIDE AND FAVORITES
Open /mcr guide or Show Guide in the Carbonite menu. Choose Barber, Auctioneer, Banker, Mailbox or a Trainer category. The right pane lists actual destinations with name, zone, coordinates and route status. Search matches name and zone. Click a destination row or icon to navigate. Navigate nearest selects the nearest reachable destination among visible results; Navigate selected uses the selected destination. Class/Trainer folders remain browsable.

Enable Show On All Continents in the Guide menu to include verified destinations elsewhere. Empty searches, missing category data and uncertain player position each have an explanation. Unknown routes or floors never create invented destinations; the previous target is preserved. Only the Guide-owned destination is replaced; personal and other-addon waypoints remain. Results come from inherited Guide/NPC data and observed vendors, independently of retired Warehouse.

Favourites offers visible Add, personal places, route editing and explicit navigation. See its dedicated help chapter; global Record mode is retired. Warehouse has been retired in favor of the separately developing GRM feature, preserving previous saves.

GATHER AND ALL DESCENDANTS
Gather Herb, Ore, Gas, Fishing pools, Fishing waters, Skinning, Material drops and Treasure, plus all eight Resource categories descendants, expose actual resources from the shared atlas. Example: Gather -> Herb -> Sungrass. Choose a zone for Navigate selected, or Navigate nearest across visible zones. At category level, nearest searches all resources of that type. Search also matches available material previews.

A zone row summarizes a source group, not a single point. Navigation considers every eligible coordinate and full extra spawn clouds; rare/rich identities stay distinct and dense Skinning/drop camps retain farm areas. Large searches span frames and cancel on a different search/category or closing the window, without erasing the previous goal. Resource categories icons still control map layers while their rows open children; individual Herb/Ore icons keep their map selection behavior.

Built-in locations, My observations only and Within my skill level source policies apply. An explicit Guide choice is independent of category map visibility. Named-only fishing areas never get fabricated coordinates. Recorded locations indicate possible sources, not confirmed live spawns or completed gathering.

COMBAT GRAPH
Show Combat Graph plots observed player/pet/guardian damage events and XP/kill markers. The panel has a title, Total/DPS/Peak/Time summary, axes and grid. No damage recorded / Waiting for damage explains an empty session. The slider changes the time scale; long fights retain a visible recent window and original tooltip timestamps. Closing the window does not stop local recording. It is a local event graph, not a complete raid damage meter. Markers never count as negative damage. Real samples require client events.

EVENTS AND INFO
Show Events opens the observed event log with time/event/count/location columns. Legacy Info Windows 1–10 and their template editor are retired: no menu, options, windows or refresh timer. Previous saved templates remain intact but are inactive. Social Guild Info and the navigation arrow are separate features and remain available.

DEMO AND AUCTION UNIT PRICE
Start Demo retains the legacy animation and routes Help to the EC reader. Show Auction Buyout Per Item displays per-item buyout values in the native AuctionFrame. This display option never bids or purchases. Other auction addons can have independent views.

APPEARANCE AND VALIDATION
The interface follows the shared GRM style: active ElvUI profile font, native white body text, gold headers, persistent blue selection, subtle alternating rows and consistent dark panels. Class/item/status colors remain semantic. The Carbonite launcher and minimap icons retain transparent containers.

Shared inherited windows, lists, search fields and menus use ElvUI skins/profile fonts. Guide, Favorites and Events panels follow window size. Old font face/size controls are read-only while profile fonts are enforced; legacy list spacing remains available. The offline audit provides a complete inventory and feature checks. Actual rendering, secure behavior, fresh server data and multiple clients require in-game validation.

## Favourites: personal places and routes

FAVOURITES: PERSONAL PLACES AND ROUTES
Open /mcr favourites, /mcr favorites or /mcr fav, Show Favorites in the Carbonite right-click menu, or ElvUI -> Carbonite Revisited -> Favourites -> Open. Store places, routes and comments. Folders organize collections and subfolders; collections hold entries. Favourites has an independent EN/HU interface option; changing help language still changes help only.

SAVE A PLACE
Select or create a collection and click Add. Choose Type: Place. Check the Save into collection selector, name the entry and choose My position, Current target, Pick on map or Selected place. You can also enter a zone name or Carbonite map ID, floor and X/Y percentages. Browsed map and physical player position are separate: My position uses a fresh verified sample. Unknown destinations or mismatched floors show a reason instead of inventing coordinates.

After Pick on map, right-click the map and choose Save to Favourites. The editor receives that location; only Save commits it. Closing the window or Cancel ends map picking. In the Guide, select a specific destination and click Save to Favourites for a prefilled editor. An aggregate Gather zone is not a specific point. Saving does not start navigation.

BUILD A ROUTE
Add -> Route, then name it and optionally add a comment. Name a stop, choose its source or coordinates and click Add stop. To reuse a saved place, select it in the main list and click Selected place in the route editor; selection keeps the draft open. Select a stop to use Up, Down, Remove or Update stop. Save commits the whole route; empty routes cannot be saved.

There is no global Record mode silently capturing Guide, quest or other-addon destinations. An inherited Target 1st and its following Target entries appear together as a route without deleting old data.

SELECTION, MAP AND NAVIGATION
Selecting an entry opens details and does not change navigation. Show on map focuses its location. Navigate or Start route explicitly starts tracking. The main window shows the active route, current stop and i/n. Previous and Next advance manually; automatic arrival detection is not promised. Stop removes only the Favourites-owned target and preserves unrelated waypoints. Active routes use a snapshot: editing a saved route does not silently change a route already running. Restart explicitly to use the edited version.

SEARCH, FILTER AND SORT
Search covers every page, names, descriptions, zones and route stops. Name, Type and Location headers cycle ascending, descending and original order. Filter opens the shared attached column editor. The shared page size is 10/25/50/100; long pages also scroll. Each route remains one entry with all its stops together. View sorting never changes stored stop order.

ORGANIZE, DRAFTS AND UNDO
Organize provides a new folder, rename, copy, move and collection/folder deletion. Destination folder is explicit; a folder cannot move into itself or a descendant. Deleting a collection/folder needs confirmation. Undo restores the most recent data modification, including a deleted entry. Closing a sidekick retains its pinned draft; Cancel explicitly discards it. Sort, filter and page changes never retarget an edit to a different entry or collection. Unrecognized inherited entries remain visible and are never automatically erased.

SAVED DATA AND VALIDATION
NXFav folders, N/T/t/comment records and encoded floors remain. New descriptions and route names use additive collection MCRFavorites metadata while the original array format stays intact. Existing Notes zone markers retain inherited map drawing. This does not restore Warehouse or retired Info Window HUDs. Opening may defer in combat; closing never queues reopening. Offline Lua/widget checks are not WoW rendering or live FPS proof.

## Social: per-tab sizes and sidekicks

SOCIAL: A SIZE FOR EACH TAB
Pals, Punks, Friends, Who, Guild, Chat and Raid have individual default sizes. The debug Com tab is supported too. Switching a bottom tab applies its default or the size you last set for that tab. Drag the corner or border to resize only the current tab. The title bar still moves the shared window. Per-tab dimensions are character-local; resizing one page does not overwrite another.

SCREEN SIZE AND RESET
Dimensions are bounded by the UI canvas. A smaller screen does not overwrite a preference saved for a larger display; it becomes available again when space returns. Combat defers native tab/geometry changes. Closing Social cancels pending opening and roster updates cannot reopen it. The ElvUI Social window / Reset window layout action also clears per-tab size preferences after confirmation. RUIS imports the active window position and dimensions while inactive per-tab preferences remain character-local.

GUILD MEMBER SIDEKICK
Click a Guild member row or Member details. An attached sidekick contains name/class/level, Rank, Zone, online/last-known state, Whisper, Invite, Guild Note and Officer Note. More space remains for the roster; only paging and counts stay below it. X closes the member panel only. Notes are directly editable; OK/Enter saves, Cancel/Escape discards. Native permissions and 31-character limits still apply.

ONE SIDEKICK SLOT, FOUR PANELS
Member details, Guild Info, Guild Log and Filter replace one another beside Social. Filter opens an attached sidekick; Apply and Clear filters affect the full corresponding list. Switching panels never submits or discards a draft. Clicking another member opens Member details; an unfinished Guild Info draft can be reopened later. Selecting a different member shows that member's notes; returning restores the original member's unsaved draft. Leaving the view or closing Social hides the sidekick, and passive roster updates cannot reopen it. Sidekicks follow window position, size, screen changes and profile fonts.

## Guide vendors - 0.4.4-RC1

MOUNT AND PET VENDORS
Guide -> Mount vendor and Pet vendor cover the full Vanilla + BC + Wrath catalog for the original 3.3.5a client. Faction and continent filtering work like other Guide services. Fully restart the client after updating so the new TOC files load.

SEARCH AND NAVIGATION
Search NPC, mount, pet, zone, currency, reputation, item ID or NPC ID across the entire paged list. Click a row or Navigate selected to navigate; Navigate nearest searches the current results. Other waypoints remain. Dalaran and The Underbelly use separate floors. Inside Alterac Valley, its internal vendors can be targeted locally; outside use Thanthaldis Snowgleam or Jekyll Flandring.

ITEMS AND REQUIREMENTS
The Requirements column shows a short condition. Clicking a row also opens Vendor details; the button can reopen it without starting navigation. Its scrollable inventory lists gold/currency prices, reputation, race/faction, level, Riding, profession and Champion/Crusader requirements per item. Racial vendors usually require the matching race OR Exalted with their city. Vendor access and item learning/use requirements are separate. These are reference requirements, not a live check that your character can purchase an item.

SPECIAL ACQUISITIONS
Notes identify events, limited stock, moving NPCs, Halaa/Wintergrasp control and quest phases. Geen sells a random egg, recipe vendors sell patterns/schematics and Landro redeems TCG rewards. Legacy Brewfest mounts and the Argent Pony Bridle companion upgrade are explicitly labeled. Gold prices are before discounts; realm availability and stock can differ. Close or hiding the Guide dismisses details, and reopening does not start navigation.
