# Troubleshooting by symptom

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
