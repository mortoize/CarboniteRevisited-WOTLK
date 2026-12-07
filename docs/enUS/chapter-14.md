# Saved data, updates and maintenance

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
