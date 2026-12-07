# Favourites: personal places and routes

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
