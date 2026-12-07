# Map, minimap and moving windows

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
