"""Export individually identified NPC/object starters from the pinned Questie data.

Unlike the older quest-location union, this keeps each giver's name attached to
its own coordinates. Items and their drop sources are not physical quest givers.
Run from the repository root; original Questie inputs are read-only.
"""
from pathlib import Path
from collections import defaultdict
import json,hashlib,re
from build_database import create_effective_database,lua_python,lua_literal,encode_object,array

HOME=Path(__file__).resolve().parents[2]
ADDON=HOME/'Source/ElvUI_CarboniteRevisited'
OUT=HOME/'Development/QuestGivers_20261127'

def collect(faction):
    vm,manifest=create_effective_database(faction)
    modules=vm.globals().modules
    db=lua_python(modules[b'QuestieDB'])
    native_line=next(line for line in (ADDON/'Legacy/Engine.lua').read_bytes().splitlines() if line.startswith(b'Nx.Zon1='))
    native=lua_python(vm.execute(b'return '+native_line.split(b'=',1)[1]))
    names={entry.split(b'!')[0]:number for number,entry in native.items()}
    aliases={b'Outland':b'Outlands',b'The Scarlet Enclave':b'Plaguelands: The Scarlet Enclave'}
    def native_id(name):
        name=aliases.get(name,name)
        if name in names:return names[name]
        return next((value for key,value in names.items() if key.endswith(b': '+name)),None)
    zones=lua_python(modules[b'ZoneDB'][b'private'])
    area_map={}
    for area,name in lua_python(modules[b'l10n'][b'zoneLookup'][0]).items():
        value=native_id(name)
        if value is not None:area_map[area]=value
    maps=lua_python(vm.globals().QuestieCompat[b'UiMapData'])
    for field in [b'areaIdToUiMapId',b'specialZoneIdToUiMapId',b'wdmInstanceFloorZoneIdToUiMapId']:
        for area,map_id in zones.get(field,{}).items():
            value=native_id(maps.get(map_id,{}).get(b'name',b''))
            if value is not None:area_map[area]=value
    for area,entry in zones.get(b'dungeons',{}).items():
        value=native_id(entry.get(1,b''))
        if value is not None:area_map[area]=value
    qk=db[b'questKeys'];result={1:{},2:{}}
    missing=set()
    for kind,table,keys in [(1,db[b'npcData'],db[b'npcKeys']),(2,db[b'objectData'],db[b'objectKeys'])]:
        ids={identifier for quest in db[b'questData'].values() for identifier in array((quest.get(qk[b'startedBy'])or{}).get(kind,{}))}
        for identifier in sorted(ids):
            entity=table.get(identifier,{})
            name=entity.get(keys[b'name'])
            if not name:continue
            grouped=defaultdict(list);phased=defaultdict(lambda:defaultdict(list))
            for area,points in (entity.get(keys[b'spawns'])or{}).items():
                zone=area_map.get(area)
                if zone is None:missing.add(area);continue
                for point in array(points):
                    x,y=point.get(1),point.get(2)
                    if not isinstance(x,(int,float)) or not isinstance(y,(int,float)) or not 0<=x<=100 or not 0<=y<=100:continue
                    if point.get(3):phased[point[3]][zone].append((x,y))
                    else:grouped[zone].append((x,y))
            locations={zone:encode_object(name,zone,points) for zone,points in grouped.items()}
            if phased:locations[b'_phases']={phase:{zone:encode_object(name,zone,points) for zone,points in byzone.items()} for phase,byzone in phased.items()}
            if locations and kind==1 and entity.get(keys[b'friendlyToFaction']):locations[b'_friendly']=entity[keys[b'friendlyToFaction']]
            if locations:result[kind][identifier]=locations
    specs=lua_python(modules[b'QuestieProfessions'][b'specializationKeys'])
    groups={}
    for profession in [b'ALCHEMY',b'BLACKSMITHING',b'ENGINEERING',b'LEATHERWORKING',b'TAILORING']:
        skill=lua_python(modules[b'QuestieProfessions'][b'professionKeys'])[profession]
        groups[skill]={i+1:value for i,value in enumerate(sorted(v for k,v in specs.items() if k.startswith(profession+b'_')))}
    return result,groups,manifest,sorted(missing)

def main():
    alliance,specs,manifest,missing=collect('Alliance')
    horde,other,hm,hm_missing=collect('Horde');assert specs==other
    body=b'-- Questie-335 9.9.4-335; original corrected starter identities and locations.\n'
    body+=b'local MCR=MortoizeCarboniteRevisited; if not MCR or MCR.blocked then return end\n'
    body+=b'MCR.QuestSpecializations='+lua_literal(specs)+b'\nMCR.QuestGiverLocations='+lua_literal(alliance)+b'\n'
    body+=b'if UnitFactionGroup("player")=="Horde" then\n'
    overrides=0
    for kind in (1,2):
        for identifier in sorted(set(alliance[kind])|set(horde[kind])):
            if alliance[kind].get(identifier)!=horde[kind].get(identifier):
                body+=b'MCR.QuestGiverLocations['+str(kind).encode()+b']['+str(identifier).encode()+b']='+lua_literal(horde[kind].get(identifier))+b'\n';overrides+=1
    body+=b'end\n'
    destination=ADDON/'Database/QuestGiverSnapshot.lua';destination.write_bytes(body)
    OUT.mkdir(exist_ok=True)
    report={'source':'Questie-335 9.9.4-335','npc_givers':len(alliance[1]),'object_givers':len(alliance[2]),'horde_overrides':overrides,'bytes':len(body),'sha256':hashlib.sha256(body).hexdigest(),'source_hashes':manifest,'horde_source_hashes':hm,'unmapped_areas':sorted(set(missing+hm_missing))}
    (OUT/'GIVER_DATABASE_BUILD.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({k:v for k,v in report.items() if 'source_hashes' not in k},indent=2))

if __name__=='__main__':main()
