"""Verify settings migration using artificial account data, never the real WTF tree."""
from pathlib import Path
import json
import subprocess

ROOT=Path(__file__).resolve().parent
game=ROOT/'importer_test_game'
account=game/'WTF/Account/TEST/SavedVariables'
character=game/'WTF/Account/TEST/Icecrown/Tester/SavedVariables'
account.mkdir(parents=True,exist_ok=True)
character.mkdir(parents=True,exist_ok=True)
original=b'NxData = { ["text"] = "\xc3\xa1\xff" }\r\nNxMapOpts = {}\r\nNxCombatOpts = {}\r\n'
(account/'Carbonite.lua').write_bytes(original)
(character/'Carbonite.lua').write_bytes(b'NxCData = {}\r\n')
targets=[account/'ElvUI_CarboniteRevisited.lua',character/'ElvUI_CarboniteRevisited.lua']
for target in targets:
    if target.exists():
        assert game.resolve() in target.resolve().parents
        target.unlink()
application=ROOT/'SettingsImporter/bin/Release/net10.0/MCR_Settings_Importer.exe'

def run(apply=False):
    result=subprocess.run([str(application),str(game)]+(['--apply'] if apply else []),capture_output=True,text=True)
    assert result.returncode==0,result.stderr
    return result

run()
assert not targets[0].exists()
run(True)
expected=original.replace(b'NxData =',b'MCRLegacyData =').replace(b'NxMapOpts =',b'MCRMapOpts =').replace(b'NxCombatOpts =',b'MCRCombatOpts =')
assert targets[0].read_bytes()==expected
assert targets[1].read_bytes()==b'MCRCharacterData = {}\r\n'
assert (account/'Carbonite.lua').read_bytes()==original
targets[0].write_bytes(b'EXISTING')
run(True)
assert targets[0].read_bytes()==b'EXISTING'
(ROOT/'importer_verification.json').write_text(json.dumps({'passed':True,'cases':5,
    'originals_unchanged':True,'existing_destination_preserved':True},indent=2))
print('PASS: importer dry run, binary-safe account and character copies, original preservation, existing-target protection.')
