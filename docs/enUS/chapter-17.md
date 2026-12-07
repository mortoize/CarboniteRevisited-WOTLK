# Settings and troubleshooting

All supported controls are organized into ordinary topics: map and minimap; quests and tracker; gathering; punk detection; fonts and window style; social sharing; general behavior; tools and maintenance. There is no Advanced/Legacy switch: settings are accessible in their corresponding topic. Custom views use native ElvUI skins and the profile font. Conflicting legacy font-face and skin controls are disabled. Font size and spacing can remain independently adjustable.

Forbidden battleground-punk controls, the duplicate sanctuary switch and the ignored legacy quest-history toggle have been removed from the visible interface. Saved values were not cleared wholesale. Reset tools and options requiring actual reinitialization are available under Tools and maintenance. Only settings that explicitly require it need /reload.

If the punk window is absent, check the master switch, Show detection window, sanctuary/instance status, recent observations and visible row count. New target-button layouts may be deferred in combat. Missing class or range can be a client-data limitation. For Lua errors, include the first full stack trace and addon version rather than only the count of later repetitions.

SpecializedAbsorbs errors may originate in another addon's embedded library. The supplied library hotfix updates the affected library files; it does not globally replace WoW's UnitHealthMax API. After installing Carbonite and library hotfixes, verify sound, protected-button behavior and the actual window layout in the live client.
