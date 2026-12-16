# Installation and updates

Target: original World of Warcraft Wrath of the Lich King 3.3.5a, build 12340, Interface 30300. Retail and Wrath Classic are different clients.

Close WoW completely. Extract all folders below directly into `Interface/AddOns`, enable the addon and its dependencies at character selection, then start the client again. Keep your existing WTF/SavedVariables. Required dependencies: ElvUI.

Addon folders:

- `ElvUI_CarboniteRevisited`
- `MCR_Items`
- `MCR_Nodes`
- `MCR_IndoorData`
- `ElvUI_CarboniteRevisited_Documentation`

Back up SavedVariables with the client closed before an update. Primary stored variables: MCRLegacyData, MCRCombatOpts, MCRMapOpts, MCRGatherDB, MCRCharacterData, MCRPunkAttackers. Preserve module folders and old settings; do not overwrite WTF with someone else's files.

Downloads and issues: https://github.com/mortoize/CarboniteRevisited-WOTLK. If these addons help you, you can support their development on [Buy Me a Coffee](https://buymeacoffee.com/mortoize). Thank you! Donations are optional.

Additional language setting: `MortoizeLocale_ElvUI_CarboniteRevisited`. It is stored by this addon alongside its original SavedVariables; the original data format and native client locale are retained.

The difficulty indicator and tracking control stay in the header above addon launchers, including with a collapsed tray. The original tracking menu and native instance difficulty remain authoritative. `/mcr gather status` reports effective mode, filters, map, layer count and zoom threshold; `/mcr gather refresh` retries the layer without changing saved settings. Pins below the configured zoom threshold remain hidden.
