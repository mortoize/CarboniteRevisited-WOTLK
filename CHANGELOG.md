## 0.4.16-RC1 - 2027-01-02

- Skip unknown client zones during map initialization and retain native zone indices, overlays and quest bounds for known maps.

## 0.4.15 — 2027-01-02

- Stable release based on 0.4.15-RC1. Includes the tested addon behavior with updated version metadata and installation links.

## 0.4.15-RC1 - 2027-01-01

- Use current chat event fields for addon and channel messages. Ignore incomplete events without borrowing stale values. Preserve legacy calls and peer updates.

## 0.4.13-RC1 - 2026-12-17

## 0.4.14-RC1 — 2026-12-26

- Repair audited Hungarian authoring text; preserve original English game names, technical tokens and user/native data.
- Verify actual locale routes in Lua 5.1 and LuaJIT; reject stale reviewed translations and invalid extraction bindings where a catalog is used.
- Native rendering and live raid/server acceptance remain separate.

- Adapt EC navigation and topic pages to ElvUI 7; retain setting owners and operational controls.
- Reviewed core: 2026.12.17-Mortoize-RC4; capability-based fallback. Native acceptance pending.

## 0.4.12-RC1

ElvUI7 cohort adapters and compatibility documentation. Ingame acceptance pending.

## 2026-12-16: RC publication closure

Native difficulty/tracking controls above the launcher tray and recoverable gather layers. Current installer links and RC publication metadata now identify 0.4.11-RC1. Tested Lua/XML/TOC bytes are unchanged.

## 0.4.11-RC1

Native difficulty and tracking controls now occupy a service header above the launcher tray; collapse does not hide them. Recover tracking/clock visibility after ElvUI hides them, preserve child events and native callbacks, defer combat geometry and restore native owner requests on release. Gather cache commits only after a successful build and detects reset/replaced layers, data owners and zoom-threshold changes. `/mcr gather status` reports layer/filter/zoom counts; `/mcr gather refresh` rebuilds without changing settings. Both client engines are supported; native user acceptance is pending. No legacy Engine/database/SavedVariables/schema/wire changes.

## 0.4.9-RC1 - 2026-12-14

Loads the unchanged Quest database through compiler-bounded functions on Lua 5.1 and LuaJIT 2.1, publishes it only when complete, blocks native startup on missing data, and preserves legacy string values with portable escapes. The user tested and accepted the compatibility fix on both WowClient64 and the original WoW 3.3.5a client on 2026-12-14. This is a compatibility smoke test; no new quantitative performance or full raid/combat acceptance is claimed.

## 0.4.8-RC1 - 2026-12-11

Reduces owned gathering scans and static geometry rebuilding, builds sparse route graphs with an indexed shortest-path heap, and improves Quest published-input/cache/Guide freshness and rebuild progress. Native Quest indexes, original GOP calls, current-generation publication, history/accepted/phase/floor state and waypoint ownership remain intact. Dense host sequences finish more current work, with higher host CPU/peak and transient allocation costs in the final freshness guard; quantitative native CPU/frame/heap and raid/combat/taint acceptance remain pending. RC release of the previously installed performance candidate PerformanceS53_20261211_1. The user reports that all installed changes look good in game after the S53 deployment. Quantitative native performance and full raid/combat/server acceptance are separate; no blanket FPS or CPU improvement is claimed.

## 0.4.7 - 2026-12-09

Stable release of the latest maintained 0.4.6-RC9 candidate, with audited documentation and installer metadata. Original-WotLK APIs, storage ownership, protocols and optional capability contracts are preserved; addon release labels may differ. Required interoperability and product regressions are rerun for this release. Native server/raid/render acceptance is documented separately.

## 0.4.6-RC9 (local candidate)

Unified product display colors in configuration, runtime headings and addon labels; preserve original names, locales and profile fonts. Minimap right click opens settings; existing tools remain as EC controls with their native callbacks. Context menus use opaque native styling, foreground layers and bounded captions.

Validation: portable Lua 5.1 and product CI; native-client rendering remains separate.

## 0.4.6-RC8 — 2026-12-09 (local RC)

Hungarian terminology and help corrections; preserve English WoW terms and multilingual aliases. Bound addon-owned button captions without changing the profile font. Existing gameplay/data/protocol contracts remain unchanged. Offline checks and native-client acceptance are separate.

## 0.4.6-RC7 - 2026-12-08 (local, unpublished)

- Coalesce repeated guild/friend peer-list work at actual reads, preserving all four consumers and both peer protocols.
- Keep complete previous maps on native errors; bound read-driven retries, retain pending friend recipients and allow independent broadcasts.
- Add portable original-RC6 equivalence, freshness, retry, reentry and opt-in diagnostic regressions to public CI. Native raid/FPS/disconnect acceptance remains separate.

## 0.4.6-RC6 - 2026-12-07 (local, unpublished)

Generation-bound sliced location/giver rebuild; one native context per refresh, dirty domains, fixed bag window. Atomic publication with legacy current-quest rebinding. Byte-identical IndoorPaths is a first-use LoD package.

Cold startup retains help chapter metadata; complete help bodies load on first read from an optional addon. All ten languages, saved choices, search and EC help remain supported. Message tables instantiate only on first access per locale. Keep all installer folders together.

## 0.4.6-RC3 — local locale display fix

## 0.4.6-RC5 — 2026-12-07

README and visual identity RC for original WoW 3.3.5a.

- Product-specific gold/blue logo and wordmark, with light/dark artwork and local PNG/SVG assets.
- Centered README header with live CI, prerelease version, client, language, issue and support badges.
- Short features and quick start, direct installer links, ten-language manual navigation and collapsible folder/developer details.
- Existing original screenshots, accepted emblems and upstream credits are retained. The complete logo assets accompany the installable documentation.

This is an RC prerelease. This revision changes documentation, artwork and release-version metadata; gameplay behavior, saved-data schemas and integration ownership are unchanged. Existing localization and searchable EC help are retained. No additional native-client acceptance or live installation is claimed.


## 0.4.6-RC4 — 2026-12-07

Documentation and localization RC for original WoW 3.3.5a.

- Ten selectable UI/help languages: enUS, deDE, frFR, esES, esMX, ruRU, koKR, zhCN, zhTW and huHU; enGB uses enUS. New installations follow the client language and manual choices persist.
- Complete Markdown manuals and chapter-based help inside the native ElvUI /ec tree, with a language selector and cross-chapter search.
- Language names follow the selected UI language and include stable locale codes. This avoids foreign-script-only labels in the selector.
- Addon identities remain unchanged in every language. Hungarian retains English WoW names and established game terminology.
- Buy Me a Coffee support link in the documentation and generated in-game guide: https://buymeacoffee.com/mortoize.
- Existing character/guild data, native client locale, user font settings and integration ownership are preserved. No new automatic financial action is introduced.

This remains an RC prerelease. Additional language catalogs contain machine translation and welcome native-speaker review. Asian-language content requires appropriate font coverage; readable language labels alone do not provide CJK/Hangul glyphs. Native renderer/combat/server acceptance is separate from offline CI. Close WoW, back up your own SavedVariables, install every addon folder from the ZIP, and restart the entire client. Do not copy someone else's WTF files.


Language names follow the selected UI language and include ASCII locale IDs. Addon names and colored version headers retain their original English identity in every locale. No font/profile, GetLocale, protocol or SavedVariables change.

## 0.4.6-RC2 — local documentation packaging

Bundle all public root Markdown referenced by the manual. Repository source/license links remain usable from the installer. Previous unpublished candidate archives are retained. Runtime behavior is unchanged.

# Changelog

## 0.4.6-RC1 — local, unpublished

- Added all original WotLK client locales plus Hungarian, automatic client matching and manual selection.
- Added complete multilingual Markdown guides and EC chapter/search readers.
- Kept native data, player text, original dependencies and English WoW terminology in Hungarian.
- Offline verification and local packages only; no GitHub publication or live deployment.

## 0.4.5-RC2 — 2026-12-06

Publication packaging release: documented source, explicit installer manifest, component notices, portable regression checks and automatic prereleases. Existing gameplay behavior and saved-data ownership are preserved.

## 0.4.4-RC1 - 2026-12-04

A Guide külön Mount vendor és Pet vendor kategóriája a teljes Vanilla + BC + WotLK kutatott kínálatát mutatja, a meglévő kattintásos / legközelebbi navigációval. 90 NPC a katalógusban, a speciális beszerzésekkel együtt; 61 mount- és 45 petkategóriás NPC, átfedéssel. Frakció- és kontinensszűrés, NPC/item/currency/reputáció keresés, lapozás és Requirements oszlop. Görgethető Vendor details: itemenkénti ár, reputáció, race/class, level/Riding/szakma, Champion/Crusader; event, készlet, phase és kontroll megjegyzések. A recept, RNG-tojás, TCG, legacy Brewfest és companion upgrade jelölt. Dalaran-emelet megőrzött; belső AV vendor csak az aktív BG-n belül navigálható.

Teljes kliensrestart szükséges az új TOC-fájlokhoz. Egyetlen addon-only ZIP: Mortoizes_Carbonite_Revisited_v0.4.4_RC1.zip. Offline ellenőrzés; nincs automatikus telepítés vagy WTF-írás, élő render-/realmellenőrzés még szükséges. Bizonyíték: Development/GuideVendors_20261204/Implementation/.

## 0.4.1-RC2 — 2026-12-03

## 0.4.2-RC2 — 2026-12-03

RC2 release coordination; runtime behavior remains the validated predecessor behavior. Package: `Mortoizes_Carbonite_Revisited_v0.4.2_RC2.zip`. Validation and release proof: `_Knowledge/RC2Repairs_20261203/REPORT_HU.md` in the canonical collection. This RC2 package is not automatically deployed. Earlier dated reports below retain their original scope.

Pause Punk detection inside dungeon and raid instances through the common gate. Local/remote observations, map pins, attacker recording and warnings are suppressed; transient detections are cleared. Saved settings, attacker history and manual notes remain. Leaving restores the configured behavior; party/raid membership in the open world remains supported. HU/EN EC Help and detection description updated. RC1 failure reproduced, current instance transitions and combat-safe HUD suppression tested offline. No live deployment.

## 0.4.0-beta30 — 2026-11-30

## 0.4.1-RC1 — 2026-11-30

RC1 promotion after the user reported successful client testing of 0.4.0-beta31. New patch version and package; runtime behavior unchanged. Version identifiers and current release documentation updated. No live deployment; previous versioned archives preserved.

Remove the stock Spellbook fallback and controls as explicitly requested. Prebuilt player/Pet replacement windows, secure binding/microbutton/tab/close routes and restricted PreClick actions keep the replacement available in combat. Fixed page during combat; search/filter/paging/resize resume outside. Block direct stock Show; no automatic reopening. Coalesced data-change preparation, no idle driver. Native dispatcher/restricted API fixture and immutable beta29 regression; live verification pending. See Development/SpellbookReplacement_20261130/AUDIT_HU.md.

Fix the reported beta29 `AutoCastShine_OnLoad` name=nil initialization error: each autocast frame now has a unique player/Pet action name. Execute the original 3.3.5 OnLoad/start/stop routines and XML texture-name contract in regression tests; reproduce the old failure from the immutable beta29 ZIP.

## 0.4.0-beta29 — 2026-11-30

Searchable Spellbook module with native spell/rank identity, 12 reusable secure action slots, filters/details sidekick, exact ID search, pet autocast, native modifiers, ElvUI movers/focus/gold sections and three HU/EN EC Help chapters. The original book remains the combat path; a native secure state driver closes the new window and it never reopens automatically. Existing native globals and data/communication contracts remain intact. One addon-only ZIP; client verification pending. See Development/Spellbook_20261130/AUDIT_HU.md.

## 0.4.0-beta28 — 2026-11-30

Stop developer ZIP generation and remove the archive-writer bypass; preserve the three playable addon roots. Runtime behavior, dependency/SavedVariables contracts and user data are unchanged.

## 0.4.0-beta27 — 2026-11-30

Keep the playable MCR_Items and MCR_Nodes LoD addons. Build runtime from TOC/XML closure, implicit Bindings.xml, dynamic assets, current user docs and exact notices/licenses. Reject audit JSON, historical hotfix docs and unloaded reference Lua before archive creation. Preserve complete sources/reports/reference bytes in the developer companion. Execute actual engine item loader and both node imports with the shipped data; no MCR module runtime correction was necessary.

# Changelog

## 2026-11-30 — 0.4.0-beta25

A quest-provider és gather-display driver csak pending munkánál fut; a napló-/világ-/skill-események és minden saját gather-invalidálás felébresztik. Megmarad az earliest-due összevonás és a cache frissítése. Runtime-csomag három addonmappával; MCR_Transfer OptionalDeps és aktív transferbelépők megszüntetve, történeti forrás/mentés megőrzött. Fejlesztői anyag külön kísérő-ZIP-ben, eredeti licencek és referenciaforrások a runtime-ban is megmaradnak.

## 0.4.0-beta24 - 2026-11-29

- Put the native Map minimap launcher directly below Calendar, before Mail and Dungeon Finder; retain beta23 priority groups, saved subgroup order and original clicks.
- Update EC and HU/EN order descriptions and extend existing launcher regressions with the Map slot/click and immutable beta23 omission.

## 0.4.0-beta23 - 2026-11-29

- Automatically order visible tray launchers: Calendar, Mail, Dungeon Finder, own Mortoize addons, then third parties. The full-size clock remains separately below Carbonite.
- Preserve saved order within each priority group, late icon registration, hidden-state compaction, layouts, profile switches, combat deferral and original callbacks. No new dependency, icon, background or geometry control.
- Document exact priority behavior in EC and HU/EN Help; retain all beta22 focus and beta21 instance fixes.

## 0.4.0-beta22 - 2026-11-29

- Apply persistent actual-focus blue borders and native caret blink across runtime text fields, multiline viewports, inherited searches/popups and Carbonite-owned native Social editors.
- Add Carbonite-only native AceGUI input, multiline, slider and color picker types; cover color component and launcher mover fields without changing shared constructors or native callbacks. Restore resting RGBA on blur, disable, hide and pooled reuse; no polling/input overlay.
- Add full input factory audit, native widget/pool/skin checks and HU/EN help. Saved data, explicit writes, Engine and beta21 instance behavior are retained. Live cursor/render verification remains pending.

## 0.4.0-beta21 - 2026-11-29

- Fix The Culling of Stratholme and other native instance projections: player, party/raid pins, centering and saved destinations use the same actual tile offsets, including reversed floor layouts.
- Verify physical instance floors independently from browsed floors; keep party APIs on the followed floor, recover stale artwork, preserve manual/native browsing, and center on floor changes even with auto zoom off. Stable verification is bounded to twice a second.
- Extend /mcr status and HU/EN Help. Preserve Engine bytes, saved data and wire format. New offline baseline reproductions and native map paths; actual client responses/rendering still require live testing.

## 0.4.0-beta20 — 2026-11-28

Social bottom tabs use page-specific defaults and remembered character-local dimensions, preserving the shared window anchor, screen-limited preferences and active RUIS imports. Guild member details, Whisper/Invite and direct note editors move into a pooled attached sidekick; the roster gains the freed footer area. Member/Info/Log/Filter share one sidekick slot and preserve pinned drafts. Native Social query filters close other sidekicks and follow the host. Added immutable beta19 fixed-size/inline-footer characterization, actual tab mouse dispatch, screen changes, combat close cancellation, permission/draft and RUIS preference checks. Native C rendering and live clicks remain unverified.

## 0.4.0-beta19 — 2026-11-28

Explicit Favourites collection/place/comment/route workflows replace the hidden global Record path. Added visible CRUD/organize, destination collection, isolated navigation with manual route stops, Undo, whole-collection query/paging and map/Guide save entry points. Existing encoded arrays, flags and floors remain; new route names/descriptions are additive metadata. Pinned drafts and stale source/metadata checks protect edits; active routes use snapshots. Shared natural text reflow and viewport backdrops address Guild Log single-line and Guild Info hidden-text failure conditions. Independent EN/HU Favourites labels and detailed Help. Native 3.3.5/ElvUI source-body and Lua/widget checks; exact live renderer trace is not captured and no game client is controlled or deployed.

## 0.4.0-beta18 — 2026-11-28

Retired legacy Info Windows 1–10 and their editor: inert compatibility entry points, no Info timer/unit/action-slot polling, hidden menu/options, saved template identity preserved through initialization. Unified shared UI primitives with the GRM reference: native Highlight body-text fallback, profile fonts, gold/raised headings, persistent blue selection, alternating rows, opaque tool panels, native stripped text controls/close glyphs and own-popup styling. Added legacy quest search/details styling and removed their superseded color controls; kept native quest layout dispatch. Native Social labels preserve semantic colors. Launcher containers remain transparent, map imagery and class/item/status colors remain intact. Tests compare actual GRM style methods and installed original ElvUI skin functions, reproduce beta17 yellow-body/menu conditions and verify retirement without resetting data. No GRM dependency, Engine change or live deployment.

## 0.4.0-beta17 — 2026-11-28

Only user-input text changes create/edit Guild drafts; programmatic initialization/layout cannot create an empty Info draft over server content. Guild Info requests fresh roster data, positions multiline text at the start and distinguishes unavailable/timeout/empty states. Added read-only Guild Log sidekick with native query/event formatting, newest-first paging, scrolling and explicit Refresh. Filter attaches to the actual list host, follows layering and closes on owner/schema/profile changes; combat opening is deferred and stale requests are dropped. Guild Info/Log/Filter replace one another without submitting or discarding drafts. Added immutable beta16 false-input failure reproduction, asynchronous Info/Log, actual original FrameXML log formatting and generic/Social Filter lifecycle tests. Native API values, C widget events and renderer remain offline boundaries. Engine bytes, saved data and dependencies are preserved.

## 0.4.0-beta16 — 2026-11-28

Closed Social retains ownership of passive native Guild refreshes and cancels delayed reopen requests/timers. Explicit native handoff and manual opening remain available. Pager controls follow parent levels/strata, including Filter editor controls; Status now uses the typed status key and shows sort direction. MotD is inline with explicit OK/Enter and Cancel/Escape. Guild Info opens a screen-clamped sidekick beside Social, preserving the roster; native 500-character multiline editing requires CanEditGuildInfo, Enter adds a newline, OK saves with conflict/identity/server-ack checks. Existing saved data, dependencies and Engine bytes are unchanged. Added immutable beta15 reopening and mouse-stacking reproductions, 540-member paging/filter tests, combat close/open ordering, permissions and sidekick save/cancel checks. Live rendering and secure behavior remain unverified.

## 0.4.0-beta15 — 2026-11-27

- Fix Resources:Install using undefined global MCR instead of its module-local M owner. This interrupted initial Guide/map creation and caused subsequent missing Win1/map/GOp/ITQ and UpO errors.
- Add an alias-free regression that reproduces beta14 and all five downstream failures through the native ADDON_LOADED/Map.Ope ordering with explicit constructor/collaborator boundaries; verify successful completion with the corrected module owner.
- Preserve beta14 query/performance/clock features, legacy engine bytes and all saved data.

## 0.4.0-beta14 — 2026-11-27

- Add profile-backed, context-specific column filters and three-state ascending/descending/source-order sorting to all paged browsing families. Preserve typed levels, item levels, zone ranges, timestamps, counts, position keys, quest/objective grouping and row identity.
- Avoid native window adjustment and ElvUI skin/font work on unchanged hover; invalidate on actual geometry, scale, mode, columns and profile changes. Cache unchanged Guide page rendering and recursive map selections.
- Remove automatic nearest navigation from category icon clicks; retain explicit destination/nearest actions across all filtered results. Unchanged spellbook events no longer rebuild the quest giver catalog; hoist invariant race/class masks.
- Fix Favorites sorted/filtered selection, checkbox and delete mapping to original stored entries. Retain Guild note identity through query changes.
- Place the existing clock directly below the large Carbonite launcher at full profile font size, independent of icon scaling, ordering and tray collapse; preserve native clock behavior and release geometry.

## 0.4.0-beta13 — 2026-11-27

- Add shared Prev/Next browsing-list pages, default 25 rows with 10/25/50/100 in the active ElvUI profile and footer size control. Preserve native sorted row identities, page-local scrolling, short final pages and programmatic selection.
- Format only one page of Guide destination and category/item rows; cache complete filtered/sorted result references. Search and sorting cover every page, and nearest searches the complete filtered set.
- Remove bulk route estimation from Quest Givers browsing and split large explicit NPC/giver nearest searches across frames with cancellation and previous-target preservation.
- Add Guild roster pages and filtering/sorting cache, preserving selected member and explicit note-save identity through page changes. Retain compact quest watch/Info HUD and fixed raid-group board behavior.
- Reproduce beta12's 1515 formatted fixture rows and 1187 route estimates on every unchanged refresh; verify 25 current rows with no browsing-time quest route estimates, real page-two navigation, 3203-resource folders, native list sorting/selection and a 300-member guild.

## 0.4.0-beta12 — 2026-11-27

- Populate Guide -> Quest Givers with available-to-accept quests and exact individual NPC/object starters; never treat an item drop source as a quest giver.
- Exclude completed and accepted quests, including completed repeatables as requested; require server completion history, prerequisites, exclusive choices, race/class/level, skill, specialization, reputation, item and spell requirements.
- Add quest/giver/zone/ID search, nearest/selected and native row/icon navigation, event-driven refresh, truthful empty/history states and cached catalog construction.
- Preserve native accepted-quest map behavior and keep completed-map-giver visibility separate from the available-only Guide list.
- Reproduce beta11's empty Quest Givers and verify original shipped data through real list/target/route/HUD dispatch for Alliance and Horde. Live server/rendering remains separate.

## 0.4.0-beta11 — 2026-11-27

- Wire all eight Guide Gather categories and Resource categories descendants to the existing resource/farm atlas; preserve individual Herb/Ore map choices and category layer controls.
- Add shared resource streaming and owned Navigation:Resource with full point/spawn sets, rare identities, dense farm areas and source/skill/realm policies.
- Navigate nearest at category/resource level or selected-zone level; split large searches across frames, with safe cancellation and previous/personal target preservation.
- Reproduce beta10's disabled Gather leaf actions; verify Sungrass across 418 real points plus mining/fishing/skinning/drop/gas/treasure and all source metadata references.

## 0.4.0-beta10 — 2026-11-27

- Populate service categories with real Guide/NPC destinations, including Barber, Auctioneer, Banker, Mailbox and trainers.
- Navigate through row/icon clicks or nearest/selected actions, using owned navigation and real route planning while retaining unrelated waypoints.
- Add name/zone search and explicit empty/position/route feedback; retain faction/continent filtering and class folders.
- Reproduce beta9's empty service pane and test native list mouse dispatch through actual destinations, travel tracks and HUD draw dispatch without a fake closest-NPC result.

## 0.4.0-beta9 — 2026-11-27

- Retire Warehouse UI, options, binding, inventory/bank/mail/profession collectors and tooltip additions; preserve previous saves. GRM owns its replacement.
- Keep travel Riding and Info durability in independent live player context.
- Restore an immediate Guide entry below Show Map and `/mcr guide`; preserve map/key routes and native navigation target handoff.
- Give Combat Graph an explicit empty state, permanent title, summary, axes/grid and safe plot layers. Correct 3.3.5 critical payload extraction and keep recent bars visible in long fights/after zoom.
- Cover the original native graph open/event path, retired collectors/data preservation and Guide entry points; offline/client limits remain explicit.

## 0.4.0-beta8 — 2026-11-27

Added the native ElvUI Carbonite buttons mover, dedicated move/reset-position actions, profile save/restore, owner enable/disable and screen-interior tray growth. Shared legacy windows/lists/headers/editboxes/menus now use ElvUI styling; Warehouse, Guide, Favorites and Events have responsive layouts, and Combat Graph uses a styled graph/slider. Info HUD line geometry and stored data remain intact. Help routes to the native configuration reader; the main menu gains Guide/settings/move entries. Fixed event payload handling for graph XP/honor, negative markers affecting damage totals, disabled checkbox callbacks and the per-item auction FontString color/global bid/empty-stack paths. Read-only legacy font size controls now reflect enforced profile styling. Added a complete 19-category/244-row/252-record native option audit, function/window inventories and feature coverage with explicit client boundaries. Offline checks are separate from live validation.

## 0.4.0-beta7 — 2026-11-27

Added a dedicated native ElvUI Minimap buttons page, directly opened by /mcr buttons. Icon size, edge-to-edge icon gap, gap below Carbonite and main button size are adjustable alongside layout/grid columns. Compact defaults use size 28 with zero gaps, removing the old six-unit icon gap and eleven-unit first-icon margin. Layout uses configured dimensions for screen-edge wrapping and centers the first icon below Carbonite. Sliders apply immediately outside combat; profile changes refresh geometry/expanded state. Reset restores layout dimensions while retaining visibility/order. /mcr status includes configured sizes/gaps. Added a beta6 spacing baseline and actual AceConfig slider activation tests with scaled anchors and the reported 18/23 setup. Live retest pending.

## 0.4.0-beta6 — 2026-11-27

Controls now use a stable profile-relative font reference instead of inheriting unset/tiny widget heights. Buttons, headings, note/search inputs and raid dropdowns match body text; native font updates retain the title/counter hierarchy. Added Launcher layout: Vertical (down, default), Horizontal (left), and Grid with separate Launcher grid columns. The first launcher stays centered below Carbonite; layouts grow left/down, wrap at screen edges and refresh after display/UI scale changes outside combat. Existing grid column preferences remain saved. Added beta5 small-font-condition reproduction with actual ElvUI FontTemplate/UpdateFontTemplates, plus real option-callback layout checks. Transparent containers and beta5 Social fixes remain. Offline validation only; live retest pending.

## 0.4.0-beta5 — 2026-11-27

Replaced inherited Guild/Raid tab OnClick handlers and coalesced native GuildStatus_Update while owned views are active, preventing native show/update recursion. Preserved valid indices and icon objects for late ElvUI Guild skin hooks, including pooled rows. Public and Officer Notes are directly editable; OK/Enter explicitly saves, Cancel/Escape discards. MotD keeps Edit/Save. Removed container backdrops from the main Carbonite launcher, tray and toggle. The tray starts open and remembers its state. Added a beta4 recursion reproduction using original FriendsFrame_Update/OnShow/InGuildCheck/ShowUIPanel bodies plus the actual late ElvUI posthook, and an inline note workflow regression. Live retest remains pending.

## 0.4.0-beta4 — 2026-11-27

Guild/Raid render into an owned child of the Carbonite window and bypass the native FriendsFrame show/hide feedback path. Inner frame and backdrop levels are explicit. The large Carbonite launcher is fixed top-right and kept separate from a collapsible four-column tray; hidden/removed launchers leave no gaps. Left/right/middle clicks retain native map/menu/Guide behavior; Shift-left-click and +/- toggle the tray. Legacy layout settings are retained, with Launcher tray columns controlling the new layout. Regression now executes actual Carbonite mouse/tab callbacks plus inherited FrameXML OnClick/OnShow bodies. Live retest remains pending.

## 0.4.0-beta3 — 2026-11-27

Custom Social content now follows FriendsFrame as a child and stays above its current native strata/level, including later panel-manager changes. Restored the minimap scan completion actions that show native launchers and restore saved map visibility. The dock remains accessible while the map is closed and is clamped to screen. /mcr status includes effective Social/dock visibility. Added regressions for hidden ancestors, native backdrop stacking and hidden-by-default launchers; live retest is pending.

## 0.4.0-beta2 — 2026-11-27

Fixed the first-open Guild/Raid crash: original WotLK UIDropDownMenu_Initialize calls its builder immediately, before the first raid roster read. SocialData now starts with eight valid empty subgroups. Corrected the shared widget fixture and added cold-open regressions using the actual native initializer/helper/CreateInfo; beta1 reproduces both the nil groups error and the stuck partial Social window. Offline checks pass; live client retest is pending.

## 0.4.0-beta1 — 2026-11-27

Redesigned Social Guild and Raid views with simultaneous rank/zone columns, explicit MotD/Public/Officer Note editing, and permission-checked subgroup moves/swaps. Stabilized the minimap launcher dock against foreign anchor updates. Separated player map sampling from the browsed map/floor and corrected space-padded native status packets. Custom views use native ElvUI styling and profile fonts; the bilingual Help has 19 searchable tree chapters with a readable parent page. SavedVariables names and wire format are unchanged. Offline validation only; live rendering, combat taint and two-client synchronization remain to test.

## 0.3.20-beta3 — 2026-11-25

Added joint shoreline and school ranking, a schools-only mode, named-area results, and an owner-scoped NPC and farm navigation API. Fixed the UTF-8 waypoint separator. Dalaran routes now use verified east and west sewer stairs and preserve the original destination when the player changes floors.

## 2026-11-24 — Development source migration

- Established the GitHub-ready source repository from the current `0.3.20-beta2` working tree.
- Added repository documentation, Git ignore/attribute rules and editor defaults.
- Preserved runtime source bytes, assets, original release notes and existing attribution.
- No addon release or runtime change was made by this migration.

Earlier release history remains in the original documentation under `Source/`.

## 2026-11-24 — Tests included

Moved existing development tests and helpers beside Source, retained compatibility paths, documented prerequisites and excluded large local-only research inputs from Git.

## 0.4.0-beta31 — 2026-11-30

Collection audit repairs and install-only runtime packaging. Data ownership and prior archives preserved; see the collection repair report for exact behavior and verification.

## 0.4.10-RC1 development candidate

Optional LuaJIT table preallocation for private Dijkstra workspace; unchanged graph, tie order, routes and Lua-table result API.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.


## 0.4.10-RC2

Accepted first-pass Lua 5.1/LuaJIT behavior is unchanged. Refresh installer download links and accepted-state release metadata; previous immutable RC package is retained.
