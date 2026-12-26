# Testing

Python 3.13 and the Lupa Lua 5.1 backend are used for portable checks.

```text
python -m pip install -r requirements-ci.txt
python Development/publication.py dependencies
python Development/publication.py ci
```

CI checks explicit publication inputs, installer roots, original-client TOCs, XML closure, Lua 5.1 syntax, deterministic/immutable archives and the behavioral commands declared in release-manifest.json. Cross-addon inputs are pinned by commit. Dependencies are checked out beside this repository under their canonical addon names.

Historical/native suites may additionally need the original WotLK ElvUI/FrameXML, old archives or private external data; these inputs are not bundled. Native UI cursor/render, protected combat behavior, cold login and raid/FPS acceptance remain separate checks. The publication workflow does not claim these from mocks.

Local performance RC: `python -B -m unittest discover -s Development -p test_lazy_documentation.py` proves cold metadata-only help, ten-language content and package failure/combat states. Additional behavior suites are listed in release-manifest.json. No native render/FPS/taint/server acceptance is inferred.

Peer-view regressions: `python -B Development/test_peer_cache.py -v`. The committed RC6 function fixture is an independent original-code oracle, using synthetic guild/friend rows. Set `PEER_CACHE_TEST_ARCHIVE` to validate actual installer bytes. The suite does not execute user aura code or access SavedVariables.

## Required interoperability regressions and independent releases

`python Development/regression.py` runs affected installer-to-installer contracts first, then this product's declared regressions. `publication.py ci` uses the same runner before packaging. `--integration-only` runs only the affected integration baseline. Missing/failed/skipped/empty checks block; successful evidence is bound to the exact candidate addon/ZIP, selected peers and architecture. The publisher validates it before release-service access.

Compatibility depends on API/capability/data contracts, never equality of addon release labels. `integration-lock.json` hashes are reproducible test inputs, not runtime version requirements. Each release tests its own affected routes against the reviewed peer installers; unrelated addons are not fetched or required to pass their separate product regressions. Producers and consumers can be developed/released independently while incompatible protocol/schema changes still fail. The candidate's own root/dependency/SavedVariables scopes must match `integration-architecture.json`; historical peer TOCs need not equal a newer architecture snapshot.

`python Development/release_integration.py --all-contracts` audits the complete16-product reference cohort. `--cohort map.json` audits16 explicit local candidate ZIPs. Complete audits do not certify a single-addon release. External Cell changes are tested with the actual scoped source in their repair report; unrelated own releases do not depend on Cell release labels.

All16 own products and their internal modules/storage/communication/absence decisions are documented in the maintained `D:/WotLK/Addons/_Knowledge/ADDON_ARCHITECTURE.md` and the checked-in machine architecture. Changed contracts require updates to the affected product's contract snapshot, the canonical architecture and actual producer/consumer, partner absence and recovery tests. Explicit RUIS presentation adapters and MRC private paladin hand-back remain the only documented task takeovers; no implicit foreign SavedVariables writes.

Shared InspectData snapshots/metrics reach GRM without a second inspect or foreign native talent read. Fresh GUID/class/snapshot identity, complete/reliable active talents, inactive tuple preservation, stable gear, combat/native permissions/opt-in/note ACK still apply. Ready Check's response window is mandatory even with legacy settings. RaidFails packs use payload ABI1 plus full catalog validation, not matching RC numbers. Native raid/UI/font/caret/combat/taint/server ACK/FPS/Swatter acceptance remains separate from offline PASS.

Resource filtering: `python -B Development/test_resource_filtering.py -v` executes the actual storage reader, Guide workers, navigation and area builder against a frozen reader, including shipped catalog/atlas/shoreline/database bytes. Native APIs and map startup availability are modelled; this is not full FrameXML/native acceptance. Set `MCR_RESOURCE_TEST_ARCHIVE` for installer bytes, or `MCR_RESOURCE_TEST_SOURCE` for a physical source root. Only owned Guide jobs and synchronous zone summaries declare fixed filters; custom callbacks keep the original reader path. Native StabilityMonitor CPU/heap/latency/raid/combat remain required.

Static farm geometry: `python -B Development/test_static_geometry.py -v` executes actual DrawFarmMap/Render/Refresh and Areas.Build, including shipped static data. Same source/ZIP selectors as resource filtering. Private single-map admission limits:32entries,4096input points per entry,32768numeric units and262144encoded input bytes in total. Each draw receives its own mutable region/point graph. Display revision, selection and visibility keep native render behavior; geometry tokens use exact encoded inputs. Unknown builders/finite owners/dynamic source objects keep original calls. Cold build, warm copies, allocation and native acceptance are distinct.

Route graph: `python -B Development/test_route_graph.py -v` executes actual Bootstrap/Legacy/MapRuntime/Travel and native map/transport initialization using committed owned API models. No historical Source/Developer or installed game is needed. A frozen whole Travel oracle checks complete nodes/edges/weights/order and public route/cost/waypoint behavior, including learned taxis and character gates. `MCR_TRAVEL_TEST_ARCHIVE` validates installer bytes; `MCR_TRAVEL_TEST_SOURCE` selects a physical source root. The frozen Auctions CarboniteBridge is an exact owned consumer snapshot, not an installed peer certification. Native map/UI/raid/combat/taint/CPU/heap acceptance remains separate.

Shortest tree: `python -B Development/test_route_heap.py -v` compares actual forward/reverse costs and steps against the exact S47 minimum-scan oracle. It checks node-ID ties, decrease-key, epsilon boundaries, empty/zero/unreachable/Inf inputs, seeded directed synthetic graphs, native pcall behavior, deterministic VM-work reduction and weak lifetime of temporary heap arrays. Same source/ZIP selectors as route graph. Private graph generation/cost APIs remain synchronous; no native hard frame/CPU/heap acceptance is inferred.


S49 Quest availability: `python -B Development/test_quest_availability.py -v`. Optional `MCR_QUEST_TEST_SOURCE` selects the actual addon root; `MCR_QUEST_TEST_ARCHIVE` selects the exact installer ZIP. Actual shipped provider/bridge and frozen own GRM QuestBook module run with deterministic native API inputs and two synthetic item/spell quests. Four old/new producer/consumer combinations, raw noise progress, manual invalidation, semantic epochs, atomic publication/callbacks, ready/history/owner/root handover and weak input collection are tested. The GRM snapshot is a consumer regression, not certification of a complete peer installer or native UI. Existing database budget/native-wire oracle tests remain required. No native StabilityMonitor/frame/heap/raid/combat/taint claim.

S50 eligibility lifetime: `python -B Development/test_rebuild_lifetime.py -v`, with the same MCR_QUEST source/ZIP selectors. Actual shipped Provider, Areas Build/Quest, exact native SBQDZ writer and CharacterBridge log binding run with modelled APIs. Full independent input fields, private worker reuse, manual/unknown/protected/oversize fallback, callback/error/yield boundaries, current native indexes, shared512resume/soft1ms budget and weak lifetime are checked. Only eligibility work is retained; the current main native/giver thread always rebuilds. Very dense input cadence may still delay native commit. No native timing/heap/frame claim.

S51 completion proof: `python -B Development/test_completion_proof.py -v`, same MCR_QUEST source/ZIP selectors. Actual full9092history first callback instruction work and warm allocation, exact missing/false/true/key-swap/removal/cardinality, private graph release, full native source/public snapshot and scalar/opaque/oversize budget fallback are checked. Published completed-copy ownership is unchanged. The private flat proof is built or compared during the existing history copy, without recursive per-ID proof calls. Timing/native acceptance remains separate.

S52 giver published-input chain: `python -B Development/test_giver_chain.py -v`, same MCR_QUEST source/ZIP selectors. Actual CoreFixes UnO/GOP prefix loads in native order before Prepare and QuestGivers; actual full Guide render/update/hide hooks, columns/tooltips/selection/status and actual NPC navigation run with explicit UI/map capabilities. Native GUI/frame/font pixels are modelled. Direct accepted-mask refresh, stable native reads, missing/future/opaque/decoder error recovery, exact current books, weak input/job release, operator/DB/history/root changes, last-candidate reentry and newer-job/error ownership are checked. Optional queryInputVersion1 is an internal read-only published-view token, not a release-version constraint. Genuine DB publication remains atomic.

S53 current giver budget: `python -B Development/test_giver_budget.py -v`, same MCR_QUEST source/ZIP selectors. Actual shipped original GOP calls/args/pairs order remain; only up to32 skipped plain rows share one resume. Current-job numeric member/string-or-nil header proofs admit at most16384entries each; unknown/opaque/oversize input returns to original per-entry traversal when encountered. No decoded-result/native-index cache or CoreFixes/Legacy changes. Bounded synchronous final source/member/header/decoder/root/mapped-index validation precedes atomic publication; it is not a hard1ms limit. Actual native SBQDZ late insertion and all three index aliases, replacements/removal/header, current decoder/root recovery, dense12-callback progress and newer-job/error ownership are checked. Host whole callbacks/heap are separate from native StabilityMonitor/frame/raid/combat/taint acceptance.

Required compiler compatibility: the exact installer payload and inline XML scripts are checked by both pinned Lupa Lua 5.1 and LuaJIT 2.1 backends. Missing backends fail validation. Every LuaJIT function has a separate GC/numeric constant budget of 32768. Run `python -B -m unittest discover -s Development -p test_lua_compat.py` for the focused publisher regression. Native acceptance on both game clients remains separate.

## 0.4.10-RC1 development candidate

Optional LuaJIT table preallocation for private Dijkstra workspace; unchanged graph, tie order, routes and Lua-table result API.

`python -X utf8 -B Development/test_luajit_runtime.py` checks actual runtime code against frozen previous behavior in real Lua5.1/LuaJIT, including optional module absence. `LUAJIT_KERNEL_ARCHIVE` selects actual installer bytes. Full publication CI remains required; no native WoW/FPS acceptance claimed.

## Native minimap services and gather recovery

`python -B -m unittest discover -s Development -p test_minimap_services.py` exercises native Frame/child Button structure, the installed ElvUI Kill semantics, early/late hiding, difficulty events, tracking callbacks, collapse, combat, profile changes, late clock and reversible native geometry. Both real Lua5.1/LuaJIT backends run. `MCR_SERVICES_TEST_ARCHIVE` selects actual installer bytes.

`python -B -m unittest discover -s Development -p test_gather_recovery.py` uses shipped data and native icon-layer storage to verify draw-error retries, in-place wipes, replacement, source readiness, filters, threshold changes, invalid maps and diagnostics. `MCR_RESOURCE_TEST_ARCHIVE` selects actual installer bytes. Host frame/clipping/calibration models do not certify live pixels, combat taint or FPS.

## Hungarian localization review — 2026-12-26

Run `python -X utf8 -B -m unittest discover -s Development -p test_hungarian_review.py`. Both Lua 5.1 and LuaJIT backends are mandatory. The tests execute actual locale selection and presentation functions; native rendering/raid acceptance remains separate. Set `HU_LOCALIZATION_ARCHIVE` to the actual installer ZIP to verify its locale code against the reviewed source oracle. The compiler validates `docs/hungarian-review.json` before generating output; stale cache values and excluded data/native-alias bindings fail closed. Update reviewed values only after source, meaning and call-site review, never by copying a failing catalog into the oracle.
