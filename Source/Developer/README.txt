Source notes

Runtime: WoW 3.3.5a / Lua 5.1 and the supplied ElvUI 6.09.
Data build: Python 3 with Lupa's lua51 backend. Input paths are explicit
in the build scripts and point to the supplied Carbonite, Questie-335,
GatherMate and GatherMate_Data directories. Game sources are read only.
Restore the original carbonite_work / ElvUI_CarboniteRevisited layout or
adjust paths before running these development scripts from this archive.
The original engine is retained in Legacy/Engine.lua, with explicit build
patches and new runtime overrides in CoreFixes.lua and Gathering/*.lua.
QuestieSnapshot.lua and GatherSnapshot.lua are generated outputs.
The quest snapshot retains corrected Questie metadata, source-backed item
reward relations, explicit extra targets and labelled Carbonite gap fills.
The gathering snapshot is one merged resource database; no external
gathering addon is needed at runtime. Configuration regression tests load
the supplied ElvUI fork and standard AceConfig side by side.
SettingsImporter builds with .NET 10 without external package dependencies.

Checks use real Lua 5.1 with simulated WoW state. They do not execute the
WoW frame renderer or the full legacy startup. See AUDIT_HU.txt and the
machine-readable verification reports for coverage and remaining limits.
The settings importer was tested against an artificial account directory.
