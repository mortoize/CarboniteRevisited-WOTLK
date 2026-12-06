"""Assemble the validated addons, migration tool, audit sources and evidence."""
from pathlib import Path
import hashlib
import json
import re
import shutil
from zipfile import ZipFile, ZIP_DEFLATED
import xml.etree.ElementTree as ET
from release_config import VERSION, SLUG

ROOT=Path(__file__).resolve().parent.parent
ADDON=ROOT/'ElvUI_CarboniteRevisited'
WORK=ROOT/'carbonite_work'
GAME=Path(r'E:\world of warcraft 3.3.5a hd\Interface\AddOns')
OUT=ROOT/'outputs'/('Mortoizes_Carbonite_Revisited_'+SLUG)
VERIFICATION=json.loads((WORK/'verification.json').read_text())
AUDIT=json.loads((WORK/'audit_verification.json').read_text())
IMPORTER=json.loads((WORK/'importer_verification.json').read_text())
CONFIG=json.loads((WORK/'config_verification.json').read_text())
TARGETS=json.loads((WORK/'target_verification.json').read_text())
RESEARCH=json.loads((WORK/'research_verification.json').read_text())
assert VERIFICATION['passed'] and AUDIT['passed'] and IMPORTER['passed'] and CONFIG['passed'] and TARGETS['passed'] and RESEARCH['passed']
assert not VERIFICATION['live_client_tested'] and not AUDIT['live_client_tested']
shutil.copytree(ADDON,OUT/ADDON.name,dirs_exist_ok=True)
shutil.copyfile(ADDON/'README_HU.txt',OUT/'START_HERE_HU.txt')
shutil.copyfile(WORK/'AUDIT_HU.txt',OUT/'AUDIT_HU.txt')
shutil.copyfile(WORK/'QUEST_RESEARCH_HU.txt',OUT/'QUEST_RESEARCH_HU.txt')
tools=OUT/'Tools/MCR_Settings_Importer'
tools.mkdir(parents=True,exist_ok=True)
for extension in ['.exe','.dll','.deps.json','.runtimeconfig.json']:
    name='MCR_Settings_Importer'+extension
    shutil.copyfile(WORK/'SettingsImporter/bin/Release/net10.0'/name,tools/name)
developer=OUT/'Developer'
developer.mkdir(exist_ok=True)
for name in ['build_database.py','build_gather_database.py','build_addon.py',
             'test_addon.py','test_audit_fixes.py','audit_baseline.py','lua_harness.py',
             'release_config.py','test_importer.py','inspect_source.py','package_release.py',
             'test_elvui_config.py','test_target_reconciliation.py','reconcile_targets.py','audit_targets.py',
             'extend_target_research.py','reviewed_target_rules.json','test_researched_targets.py',
             'research_missing_targets.py']:
    shutil.copyfile(WORK/name,developer/name)
for name in ['Program.cs','SettingsImporter.csproj','NuGet.Config']:
    destination=developer/'SettingsImporter'/name
    destination.parent.mkdir(exist_ok=True)
    shutil.copyfile(WORK/'SettingsImporter'/name,destination)
(developer/'README.txt').write_text('''Source notes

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
''',encoding='utf-8')
for source,destination in [('verification.json','Verification.json'),
        ('audit_verification.json','Audit-Verification.json'),
        ('baseline_findings.json','Baseline-Findings.json'),
        ('gather_import_report.json','Gather-Import-Report.json'),
        ('config_verification.json','Config-Verification.json'),
        ('target_verification.json','Target-Verification.json'),
        ('research_verification.json','Research-Verification.json'),
        ('missing_target_inventory_v03.json','Quest-Research-Baseline-441.json'),
        ('importer_verification.json','Importer-Verification.json')]:
    shutil.copyfile(WORK/source,OUT/destination)
third_party=OUT/'ThirdParty'
third_party.mkdir(exist_ok=True)
engine=(ADDON/'Legacy/Engine.lua').read_bytes()
start=engine.index(b'Copyright 2007-2010 Carbon Based Creations, LLC\n\nLICENSE AGREEMENT')
end=engine.index(b']]',start)
(third_party/'Carbonite-License-as-supplied.txt').write_bytes(engine[start:end])
shutil.copyfile(GAME/'GatherMate/LICENSE.txt',third_party/'GatherMate-License-as-supplied.txt')
gm_sources=third_party/'GatherMate-Reference-Sources'
for source in [GAME/'GatherMate/Constants.lua',*(GAME/'GatherMate/Locales').glob('*.lua')]:
    target=gm_sources/source.relative_to(GAME/'GatherMate')
    target.parent.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(source,target)
(third_party/'NOTICE.txt').write_text('''Private local beta prepared from user-supplied addon sources.

Carbonite 3.34c9: Carbon Based Creations, LLC, 2007-2010.
Original copyright and license text is retained in the legacy engine,
original README and the adjacent license copy. No license grant for
those original components is changed or asserted by this package.

Questie-335 9.9.4-335: Aldori and the original Questie Team.
The quest metadata and primary resource spawns derive from the exact supplied
database and its own correction modules. Missing quest targets can use
labelled Carbonite same-quest/entity fallbacks. Source SHA-256 hashes appear
in Database-Import-Report.json and Gather-Import-Report.json. The localized
faction identifiers derive from the supplied compatibility module.

GatherMate v1.25: kagaro, xinhuan, nevcairiel, ammo, 2008; GPL v2 or later.
GatherMate_Data v2.25: supplied historical node-reference tables.
Catalogue, locale names, Artwork and merged resource snapshot derive
from the supplied addons. The license and catalogue/locale source files
are included alongside the conversion script. Original sources remain
unchanged. CarboniteNodes is also merged into Revisited's built-in resource
snapshot. These are possible locations, not a live Warmane database.

Ackis Recipe List: supplied static recipe-output relations are read during
the data build to identify crafting requirements, with source hashes in
the quest research report. No Ackis runtime or initialization code is used.
Reviewed event references and source URLs are in reviewed_target_rules.json.

This is a personal test build, not a finalized public redistribution.
''',encoding='utf-8')

# Validate the actual packaged load graph and all referenced XML assets.
for addon_name in ['ElvUI_CarboniteRevisited','MCR_Items','MCR_Nodes','MCR_Transfer']:
    folder=OUT/addon_name
    toc=folder/(addon_name+'.toc')
    assert toc.exists(),toc
    for line in toc.read_text(encoding='utf-8-sig').splitlines():
        if not line.strip() or line.startswith('#'):continue
        path=folder/line.replace('\\','/')
        assert path.is_file(),path
assert b'Nx.Que1={[15]' not in engine
assert not re.search(rb'Interface\\\\Add[Oo]ns\\\\Carbonite\\\\',engine)
assert b'eve=="PLAYER_LEAVINGWORLD"' not in engine
assert b'function Nx.Opt:Cre()\nMCR:OpenOptions()\nend' in engine
toc=(OUT/'ElvUI_CarboniteRevisited/ElvUI_CarboniteRevisited.toc').read_text()
assert '## Version: '+VERSION in toc
assert 'MCRGatherDB' in toc and '## SavedVariables: MCRLegacyData' in toc
assert 'GatherMate' not in toc
assert b'LibStub("AceConfigDialog-3.0"' not in (ADDON/'Bootstrap.lua').read_bytes()
tree=ET.parse(OUT/'ElvUI_CarboniteRevisited/Legacy/Frames.xml')
for node in tree.iter():
    name=node.attrib.get('name')
    if name and not name.startswith('$'):assert name.startswith('MCR_'),name
original=GAME/'Carbonite/Carbonite.lua'
manifest=json.loads((OUT/'Build-Manifest.json').read_text())
assert hashlib.sha256(original.read_bytes()).hexdigest()==manifest['original_carbonite_sha256']
assert manifest['version']==VERSION
manifest.update({'saved_variables_isolated':True,'xml_frames_namespaced':True,
    'settings_importer_tests_passed':True,'automated_lua_checks':VERIFICATION['checks'],
    'audit_checks':AUDIT['checks'],'gather_reference_coordinates':AUDIT['reference_coordinates_checked'],
    'legacy_options_window_removed':True,'previous_alpha_user_verified':True,
    'elvui_config_regression_cases':CONFIG['cases'],'target_regression_cases':TARGETS['cases'],
    'unresolved_objectives':TARGETS['objectives_still_without_locations'],
    'standalone_resource_database':True,
    'quest_event_anchors_added':len(RESEARCH['event_anchors_added']),
    'quest_runtime_dependencies':['ElvUI'],
    'release_stage':'private beta; new changes await in-game verification'})
(OUT/'Build-Manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
files={path.relative_to(OUT).as_posix():hashlib.sha256(path.read_bytes()).hexdigest()
       for path in sorted(OUT.rglob('*')) if path.is_file() and path.name!='File-Hashes.json'}
(OUT/'File-Hashes.json').write_text(json.dumps(files,indent=2),encoding='utf-8')
zip_path=ROOT/'outputs'/('Mortoizes_Carbonite_Revisited_'+SLUG+'.zip')
with ZipFile(zip_path,'w',ZIP_DEFLATED,compresslevel=9) as archive:
    for path in sorted(OUT.rglob('*')):
        if path.is_file():archive.write(path,path.relative_to(OUT).as_posix())
with ZipFile(zip_path) as archive:
    assert archive.testzip() is None
    assert 'ElvUI_CarboniteRevisited/ElvUI_CarboniteRevisited.toc' in archive.namelist()
print(json.dumps({'archive':str(zip_path),'bytes':zip_path.stat().st_size,
    'files':len(files)+1,'lua_checks':VERIFICATION['checks'],'audit_checks':AUDIT['checks'],
    'game_directory_modified':False},indent=2))
