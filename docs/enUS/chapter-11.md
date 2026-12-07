# Punk settings reference and examples

DETECTION AND RETENTION
Enable detection is the master switch and defaults to on. Turning it off also stops attacker recording and warnings. Show detection window controls only the separate list. Detect in sanctuary areas too defaults to off; it permits Dalaran and other sanctuary areas but cannot override dungeon, raid-instance, battleground or arena exclusion.

Maximum tracked players: 1–50, default 20. This caps active observations, not visible rows. Expire after inactivity: 10–180 seconds, default 60. Expiry is measured from the most recent observation and refreshed by new observations. When capacity is reached, older observations are removed first. Capacity trimming and the HUD's distance ordering are separate rules.

PRESENTATION
Visible rows: 1–30, with a fallback of 5 when no prior value exists. Window width: 100–400, default 160. Row height: 12–28, default 14. These are window-local dimensions; window and UI scale also affect apparent screen size. Long names can be clipped rather than wrapped. Increasing row height alone does not select a larger font.

EXAMPLE: SMALL WINDOW, MORE ACTIVE NAMES
With Maximum tracked players = 20 and Visible rows = 5, up to 20 active observations can remain while the HUD draws at most the first five. This is not lost data. With Maximum tracked players = 3 and Visible rows = 10, three active players cannot fill ten rows. The window does not promise ten placeholder rows.

EXAMPLE: A READABLE LIST
Outside combat, try width 220 and row height 18, then inspect several longer names. Adjust scale or font size afterwards. Disable Lock window, drag the title area and lock it again. During combat, wait for combat to end: secure targeting rows may retain their layout until then. Applying these size changes normally needs no reload.
