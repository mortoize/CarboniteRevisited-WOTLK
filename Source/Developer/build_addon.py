"""Build the compatibility engine from the supplied, read-only addon sources."""
from pathlib import Path
import hashlib
import json
import re
import shutil
import sys
import xml.etree.ElementTree as ET
from zipfile import ZipFile, ZIP_DEFLATED
from release_config import VERSION, SLUG

ROOT = Path(__file__).resolve().parent.parent
GAME = Path(r'E:\world of warcraft 3.3.5a hd\Interface\AddOns')
ADDON = ROOT/'ElvUI_CarboniteRevisited'
LEGACY = ADDON/'Legacy'
OUT = ROOT/'outputs'/('Mortoizes_Carbonite_Revisited_'+SLUG)

def replace_once(source, before, after):
    """Refuse to silently patch an unexpected upstream revision."""
    assert source.count(before)==1,(before[:110],source.count(before))
    return source.replace(before,after,1)

def replace_function(source,name,body):
    """Replace an original top-level method without retaining its window constructor."""
    match=re.search(rb'^function '+re.escape(name.encode())+rb'\(',source,re.M)
    assert match,name
    following=re.search(rb'^function ',source[match.end():],re.M)
    assert following,name
    end=match.end()+following.start()
    return source[:match.start()]+body.encode()+b'\n'+source[end:]

def build():
    """Keep all legacy modules while substituting only explicit integration seams."""
    LEGACY.mkdir(parents=True,exist_ok=True)
    original=(GAME/'Carbonite/Carbonite.lua').read_bytes()
    original_xml=(GAME/'Carbonite/Carbonite.xml').read_bytes()
    frame_names={element.attrib['name'] for element in ET.fromstring(original_xml).iter()
                 if element.attrib.get('name') and not element.attrib['name'].startswith('$')}
    source=original.replace(b'\r\r\n',b'\n').replace(b'\r\n',b'\n')
    start=source.index(b'\nNx.Que1={[')
    end=source.index(b'\nNx.ZoC=',start)
    source=source[:start]+b'\nNx.Que1={} -- Installed exclusively by Database/Provider.lua.\n'+source[end:]
    source=b'-- Private compatibility engine; retained from the supplied Carbonite 3.34c9.\nlocal MCR=MortoizeCarboniteRevisited\nif not MCR or MCR.blocked then return end\n'+source
    source=replace_once(source,b'if arg1==NXTITLELOW then',b'if (select(1,...) or arg1)==MCR.name then')
    source=replace_once(source,b'Nx.Que1=Nx["Quests"] or Nx.Que1',b'MCR.Database:Prepare(Nx)')
    source=replace_once(source,b'local qda={[3444]="4^97^626^386",[10447]="5^96^738^357",}',b'local qda={} -- Questie corrections have already been applied offline.')
    source=replace_once(source,b'local que=self.ITQ[qId]\nlocal lbC=GetNumQuestLeaderBoards(qn)',b'MCR.Database:BindLogQuest(qId,qn)\nlocal que=self.ITQ[qId]\nlocal lbC=GetNumQuestLeaderBoards(qn)')
    source=replace_once(source,b'or lbC==0 or(cur.Got and que[2])',b'or (lbC==0 and not (que and que.MCRHasTargets)) or(cur.Got and que[2])')
    source=replace_once(source,b'Nx.Loa=true',b'Nx.Loa=true\nMCR:AfterLegacyInitialize()')
    source=replace_once(source,b'for lvl=0,80 do',b'for lvl=0,100 do')
    source=replace_once(source,b'if(x==0 or y==0) and maI',b'if(x==0 and y==0) and maI')
    source=replace_once(source,b'eve=="PLAYER_LEAVINGWORLD"',b'eve=="PLAYER_LEAVING_WORLD"')
    source=replace_once(source,b'NXTITLE="CARBONITE"',b'NXTITLE="Mortoize\'s Carbonite Revisited"')
    source=replace_function(source,'Nx.Opt:Cre','function Nx.Opt:Cre()\nMCR:OpenOptions()\nend\n')
    source=replace_function(source,'Nx.Opt:Ope','function Nx.Opt:Ope(paN)\nMCR:OpenOptions(paN)\nend\n')
    source=replace_function(source,'Nx.Opt:Upd','function Nx.Opt:Upd()\nself:UpC1()\nif MCR.ready then MCR:RefreshConfig() end\nend\n')
    source=replace_function(source,'Nx.Opt:QOT','function Nx.Opt:QOT()\nNx:GGO().OptsQuickVer=5\nend\n')
    gather_before=b'ico=map:AIP("!Ga",wx,wy,nil,"Interface\\\\Icons\\\\"..tex2)'
    source=replace_once(source,gather_before,b'if MCR.Gathering:ShouldShow(type,fid,maI,x,y) then\nlocal '+gather_before)
    source=replace_once(source,b'map:SIT(ico,nam)\nend\nend\nend\nelseif mod1==35 then',
        b'map:SIT(ico,MCR.Gathering:LegacyTooltip(type,fid,maI,x,y,nam))\nend\nend\nend\nend\nelseif mod1==35 then')
    # Match only filesystem paths, never player communication prefixes or globals.
    source=re.sub(rb'(Interface\\\\Add[Oo]ns\\\\)Carbonite(\\\\)',rb'\g<1>ElvUI_CarboniteRevisited\g<2>',source)
    for old,new in [(b'CarboniteItems',b'MCR_Items'),(b'CarboniteNodes',b'MCR_Nodes')]:
        source=source.replace(b'LoadAddOn("'+old+b'")',b'LoadAddOn("'+new+b'")')
    source=source.replace(b'GetAddOnMemoryUsage("Carbonite")',b'GetAddOnMemoryUsage(MCR.name)')
    saved_variables={b'NxData':b'MCRLegacyData',b'NxCombatOpts':b'MCRCombatOpts',
                     b'NxMapOpts':b'MCRMapOpts',b'NxCData':b'MCRCharacterData',
                     b'CarboniteTransferData':b'MCRTransferData'}
    for old,new in saved_variables.items():
        source=re.sub(rb'\b'+old+rb'\b',new,source)
    for name in sorted(frame_names,key=len,reverse=True):
        source=re.sub(rb'(?<![\w.])'+re.escape(name.encode())+rb'\b',b'MCR_'+name.encode(),source)
    (LEGACY/'Engine.lua').write_bytes(source)
    for name in ['Localization.lua','Waypoint.lua']:
        data=(GAME/'Carbonite'/name).read_bytes()
        if name=='Waypoint.lua':
            data=b'if not MortoizeCarboniteRevisited or MortoizeCarboniteRevisited.blocked then return end\n'+data
        (LEGACY/name).write_bytes(data)
    compat=ADDON/'Compat'
    compat.mkdir(exist_ok=True)
    faction_source=(GAME/'Questie-335/Compat/FactionId.lua').read_bytes()
    (compat/'FactionIds.lua').write_bytes(b'-- Localized faction identifiers from the supplied Questie-335.\nlocal MCR=MortoizeCarboniteRevisited; if not MCR or MCR.blocked then return end\nlocal QuestieCompat={}\n'+faction_source+b'\nMCR.FactionIds=QuestieCompat.FactionId\n')
    xml=original_xml.replace(b'\r\r\n',b'\n').replace(b'\r\n',b'\n')
    xml=xml.replace(b'if Nx and not Nx.NXVerOld then',b'if MortoizeCarboniteRevisited and not MortoizeCarboniteRevisited.blocked and Nx and not Nx.NXVerOld then')
    xml=xml.replace(b'Nx:NXOnEvent (event, ...)',b'if not MortoizeCarboniteRevisited.blocked then Nx:NXOnEvent (event, ...) end')
    xml=xml.replace(b'Nx:NXOnUpdate (arg1)',b'if not MortoizeCarboniteRevisited.blocked then Nx:NXOnUpdate (arg1) end')
    xml=xml.replace(b'Interface\\AddOns\\Carbonite\\',b'Interface\\AddOns\\ElvUI_CarboniteRevisited\\')
    xml=xml.replace(b'Interface\\Addons\\Carbonite\\',b'Interface\\Addons\\ElvUI_CarboniteRevisited\\')
    for name in sorted(frame_names,key=len,reverse=True):
        xml=re.sub(rb'(?<![\w.])'+re.escape(name.encode())+rb'\b',b'MCR_'+name.encode(),xml)
    # XML is always loaded by the client, even when Lua refuses a conflicting
    # original Carbonite. Unique frame/template names and guarded scripts keep
    # that refusal from replacing the original addon's live frames.
    xml=re.sub(rb'(<On[A-Za-z]+>)',rb'\g<1>\nif not MortoizeCarboniteRevisited or MortoizeCarboniteRevisited.blocked then return end\n',xml)
    xml=xml.replace(b'<Button name="MCR_NXMiniMapBut" parent="Minimap" toplevel="true" hidden="false"',
                    b'<Button name="MCR_NXMiniMapBut" parent="Minimap" toplevel="true" hidden="true"')
    (LEGACY/'Frames.xml').write_bytes(xml)
    bindings=(GAME/'Carbonite/Bindings.xml').read_bytes()
    # Retain the exact legacy binding actions. If original Carbonite is active,
    # the duplicate definitions still invoke that original engine unchanged.
    (ADDON/'Bindings.xml').write_bytes(bindings)
    for directory in ['Gfx','Snd']:
        shutil.copytree(GAME/'Carbonite'/directory,ADDON/directory,dirs_exist_ok=True)
    shutil.copyfile(GAME/'Carbonite/CarboniteReadMe.txt',LEGACY/'Original-Carbonite-ReadMe.txt')
    (ADDON/'ElvUI_CarboniteRevisited.toc').write_text('''## Interface: 30300
## Title: |cff1784d1ElvUI|r Mortoize's |cffd7b56dCarbonite|r |cff76b8e7Revisited|r
## Version: VERSION_PLACEHOLDER
## Author: Mortoize; original Carbonite by Carbon Based Creations, LLC; Questie database by Aldori and Questie Team
## Notes: Carbonite Revisited: Questie data, ElvUI-only configuration, validated gathering and realm observations.
## Dependencies: ElvUI
## OptionalDeps: MCR_Transfer
## SavedVariables: MCRLegacyData, MCRCombatOpts, MCRMapOpts, MCRGatherDB
## SavedVariablesPerCharacter: MCRCharacterData

Bootstrap.lua
Legacy\\Localization.lua
Legacy\\Engine.lua
Database\\QuestieSnapshot.lua
Database\\GatherSnapshot.lua
Compat\\FactionIds.lua
Database\\Provider.lua
CoreFixes.lua
Gathering\\Store.lua
Gathering\\Collector.lua
Gathering\\Display.lua
Integration.lua
Gathering\\Options.lua
Legacy\\Frames.xml
Legacy\\Waypoint.lua
'''.replace('VERSION_PLACEHOLDER',VERSION),encoding='utf-8')
    OUT.mkdir(parents=True,exist_ok=True)
    for old,new in [('CarboniteItems','MCR_Items'),('CarboniteNodes','MCR_Nodes'),('CarboniteTransfer','MCR_Transfer')]:
        destination=OUT/new
        shutil.copytree(GAME/old,destination,dirs_exist_ok=True)
        toc=destination/(old+'.toc')
        new_toc=destination/(new+'.toc')
        new_toc.write_bytes(toc.read_bytes().replace(('## Title: '+old.replace('Carbonite','Carbonite ')).encode(),('## Title: '+new).encode()))
        toc.unlink()  # One exact known build-output file; never operates on game files.
        if old=='CarboniteTransfer':
            for path in destination.iterdir():
                if path.suffix in ['.lua','.toc']:
                    path.write_bytes(path.read_bytes().replace(b'CarboniteTransferData',b'MCRTransferData'))
    native_functions=re.findall(rb'^function ([^\n(]+)',original.replace(b'\r\r\n',b'\n').replace(b'\r\n',b'\n'),re.M)
    preserved_functions=re.findall(rb'^function ([^\n(]+)',source,re.M)
    assert native_functions==preserved_functions,'Legacy function parity failed'
    manifest={'version':VERSION,'base':'Carbonite 3.34c9','database':'Questie-335 9.9.4-335',
        'original_carbonite_sha256':hashlib.sha256(original).hexdigest(),
        'legacy_named_functions_preserved':len(native_functions),'game_directory_modified':False,
        'live_client_tested':False,'source_quest_database_removed':True,
        'modules':{module:sum(1 for name in native_functions if name.startswith(module.encode()))
                   for module in ['Nx.Map','Nx.Que','Nx.Soc','Nx.War','Nx.Tra','Nx.Fav','Nx.HUD','Nx.Com','Nx.UEv','Nx.Win','Nx.Opt']}}
    (OUT/'Build-Manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf-8')
    report=json.loads((ROOT/'carbonite_work/database_report.json').read_text())
    (OUT/'Database-Import-Report.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print(json.dumps(manifest,indent=2))
    return OUT

if __name__=='__main__':
    build()
