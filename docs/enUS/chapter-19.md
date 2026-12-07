# Map position, zone and instance floor

PLAYER POSITION AND VIEW
Your position is independent of the map being browsed. Player sampling reads the real zone and restores the selected native map and floor. Browsing an open Blizzard World Map is not overridden.

INVALID OR OLD DATA
A zero or invalid sample is not a live position. The player arrow is hidden and following/navigation wait for a valid sample. /mcr status reports the zone, sample map, floor and readiness. Check these after zoning or teleporting.

PARTY AND RAID
Player and group member positions have distinct sources. The existing Carbonite message format is retained; the receiver accepts space-padded numeric fields and encoded instance floors. Members on another floor are not placed at the same XY on the current floor. Expired peer positions are not rendered as live.

INSTANCE FOLLOWING: THE CULLING OF STRATHOLME
The physical instance floor is verified independently of the browsed floor. The two CoT map pages have different tile offsets; player and party/raid pins, map centering and saved destinations now use those same offsets. With player following enabled, the map returns to the current floor. Turning automatic scaling off preserves zoom while still centering on a floor change. Follow off and dragging preserve the selected floor. An open Blizzard world map is left alone. A stable instance is reverified after at most half a second; zone, subzone, file and selected-floor changes invalidate immediately. Invalid or unsupported floors cannot produce a verified position.

If the map and minimap disagree again, run /mcr status inside the instance. Map reports real/view/sample/floor/ready/issue. Instance reports the native map file, selected floor, artwork ID and follow/automatic-scaling settings. Followed artwork must belong to the physical instance. Offline tests do not replace checks of the actual server/client map responses.
