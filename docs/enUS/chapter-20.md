# Minimap buttons: size, spacing and layout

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
