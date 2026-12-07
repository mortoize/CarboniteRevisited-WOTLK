# Dalaran test and verifying warnings

1. Outside combat and outside battlegrounds/arenas, open Punk detection. Enable Enable detection, Show detection window and the sanctuary option. Without the latter, an empty list in Dalaran is intentional.
2. Target or mouse over a visible opposite-faction player. The addon uses target/mouseover data; you do not need to click a HUD row to obtain class information. Allow a short time for events and list updates.
3. Check the name and class. Missing class can mean GUID resolution is not ready. Useful range ordering requires an available range library to return data for that unit token. Alphabetical ordering of two unknown-range names does not demonstrate a broken proximity sort.
4. Resize and move the window outside combat. The first name should start inside the frame below the title. Check short and long names, different row counts and your UI scale. If it differs, include a screenshot, version, width, row height, row count and scale in your report.
5. For expiry testing, clear the target and stop hovering over the player. Other observation sources can still refresh the record. TTL is not measured from the first time you saw the name.

WHAT THIS DOES NOT TEST
A peaceful Dalaran target does not automatically become a saved attacker. History requires a qualifying hostile-player event directed at your character in an enabled area. NPC attacks, other people's fights and battleground damage are unsuitable tests. A normal detection chat message is separate from the saved-attacker Raid Warning.

TESTING RW
Enable Raid Warning for saved attackers when a previously recorded attacker is observed locally again. Account for both cooldowns and the client's sound settings. No command to fabricate a saved attacker is promised. Afterwards set sanctuary detection to your preferred value.
