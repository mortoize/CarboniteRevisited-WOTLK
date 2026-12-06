"""Build a reproducible data snapshot from the user's exact Questie-335 files.

The effective data is produced by executing the upstream Lua correction pipeline
under Lua 5.1. Game UI hooks are not executed. Missing data dependencies are fatal.
"""
from pathlib import Path
import hashlib
import json
import re
import sys
from collections import defaultdict

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'ui_work/test_deps'))
from lupa.lua51 import LuaRuntime

QUESTIE = Path(r'E:\world of warcraft 3.3.5a hd\Interface\AddOns\Questie-335')
CARBONITE = QUESTIE.parent / 'Carbonite'
WORK = ROOT / 'carbonite_work'

def create_effective_database(faction='Alliance'):
    """Execute Questie's own ordered corrections for one player faction."""
    lua = LuaRuntime(encoding=None, unpack_returned_tuples=True)
    lua.execute(b'''
    modules = {}
    QuestieLoader = {}
    function QuestieLoader:ImportModule(name)
        if not modules[name] then modules[name] = {} end
        return modules[name]
    end
    QuestieLoader.CreateModule = QuestieLoader.ImportModule
    QuestieCompat = {Is335=true, WOW_PROJECT_ID=11, WOW_PROJECT_WRATH_CLASSIC=11,
        C_QuestLog={},C_Map={},C_Item={},C_Spell={}}
    Questie = {IsWotlk=true, IsTBC=false, IsClassic=false,
        db={profile={isleOfQuelDanasPhase=4, darkmoonFaireZone='MULGORE'},char={}},
        Debug=function() end, Warning=function(message) error(message) end}
    function hooksecurefunc() end
    function GetLocale() return 'enUS' end
    function UnitFactionGroup() return BUILD_FACTION end
    function UnitRace() return 'Human', 'Human' end
    function UnitClass() return 'Warrior', 'WARRIOR' end
    function UnitLevel() return 80 end
    function GetBuildInfo() return '3.3.5','12340','Jun 24 2010',30300 end
    function wipe(t) for key in pairs(t) do t[key]=nil end return t end
    tinsert=table.insert; tremove=table.remove; sort=table.sort
    abs=math.abs; floor=math.floor; ceil=math.ceil; min=math.min; max=math.max
    strlower=string.lower; strupper=string.upper; strfind=string.find
    date=os.date; time=os.time
    bit={band=function(a,b)
        local result,mask=0,1
        while a>0 and b>0 do
            if a%2==1 and b%2==1 then result=result+mask end
            a=math.floor(a/2);b=math.floor(b/2);mask=mask*2
        end
        return result
    end}
    modules.l10n=setmetatable({}, {__index=function(_,key) return key end,
        __call=function(_,text) return text end})
    function modules.l10n:Translate(text) return text end
    modules.QuestiePlayer={currentFaction='Alliance', currentRace='Human',currentClass='WARRIOR',level=80}
    ''')
    lua.globals().BUILD_FACTION = faction.encode()
    lua.globals().modules[b'QuestiePlayer'][b'currentFaction'] = faction.encode()
    loaded = []

    def load(relative):
        path = QUESTIE / relative
        lua.execute(path.read_bytes(), name=str(relative))
        loaded.append(relative)

    questie_main = (QUESTIE / 'Questie.lua').read_text(encoding='utf-8-sig')
    for line in questie_main.splitlines():
        if re.match(r'^Questie\.ICON_TYPE_\w+\s*=', line):
            lua.execute(line.encode())
    load('Database/Zones/zoneTables.lua')
    load('Database/Zones/zoneDB.lua')
    load('Localization/lookups/lookupZones.lua')
    load('Compat/UiMapData.lua')
    for kind in ['Quest', 'Npc', 'Object', 'Item']:
        load(f'Database/Wotlk/wotlk{kind}DB.lua')
        name = kind.lower().encode() + b'Data'
        db = lua.globals().modules[b'QuestieDB']
        db[name] = lua.execute(db[name])
    for kind in ['quest','npc','object','item']:
        load(f'Database/{kind}DB.lua')
    load('Database/Constants.lua')
    load('Database/QuestieDB.lua')
    load('Modules/QuestieProfessions.lua')
    load('Modules/Phasing.lua')
    # Only load the registration/data merge functions from the UI compatibility
    # module; never construct frames or register game hooks in the build host.
    compat = (QUESTIE / 'Compat/Compat.lua').read_bytes()
    start = compat.index(b'local correctionsRegistry')
    end = compat.index(b'function QuestieCompat:ADDON_LOADED')
    lua.execute(b'local QuestieDB=modules.QuestieDB; local QuestieCorrections=QuestieLoader:ImportModule("QuestieCorrections");\n' + compat[start:end])
    load('Database/Corrections/QuestieCorrections.lua')
    for automatic in ['classicQuestReputationFixes','itemStartFixes']:
        load(f'Database/Corrections/Automatic/{automatic}.lua')
    for expansion in ['classic','tbc','wotlk']:
        for kind in ['Quest','NPC','Item','Object']:
            load(f'Database/Corrections/{expansion}{kind}Fixes.lua')
    for blacklist in ['QuestieQuestBlacklist','QuestieNPCBlacklist','QuestieItemBlacklist']:
        load(f'Database/Corrections/{blacklist}.lua')
    isle = next(QUESTIE.rglob('IsleOfQuelDanas.lua'))
    load(isle.relative_to(QUESTIE).as_posix())
    for relative in ['Compat/Corrections.lua','Compat/AzerothCoreQuestCorrections.lua',
                     'Compat/AzerothCoreItemCorrections.lua','Compat/AzerothCoreNPCCorrections.lua',
                     'Compat/AzerothCoreObjectCorrections.lua']:
        load(relative)
    lua.execute(b'''
        local db=modules.QuestieDB
        db.itemDataOverrides={};db.npcDataOverrides={}
        db.objectDataOverrides={};db.questDataOverrides={}
        modules.QuestieCorrections:Initialize()
        for _,kind in ipairs({'quest','npc','object','item'}) do
            for id,fields in pairs(db[kind..'DataOverrides']) do
                if not db[kind..'Data'][id] then db[kind..'Data'][id]={} end
                for key,value in pairs(fields) do db[kind..'Data'][id][key]=value end
            end
        end
    ''')
    manifest = {relative: hashlib.sha256((QUESTIE/relative).read_bytes()).hexdigest()
                for relative in loaded}
    for relative in ['Questie.lua','Compat/Compat.lua','Compat/FactionId.lua']:
        manifest[relative]=hashlib.sha256((QUESTIE/relative).read_bytes()).hexdigest()
    return lua, manifest

def lua_python(value):
    """Copy acyclic upstream data without changing missing/false distinctions."""
    if hasattr(value, 'items'):
        return {lua_python(key):lua_python(item) for key,item in value.items()}
    return value

def lua_literal(value):
    """Serialize a Lua 5.1 value, preserving UTF-8 and binary strings bytewise."""
    if value is None:
        return b'nil'
    if value is True:
        return b'true'
    if value is False:
        return b'false'
    if isinstance(value,(int,float)):
        return str(value).encode('ascii')
    if isinstance(value,str):
        value=value.encode('utf-8')
    if isinstance(value,bytes):
        return b'"'+b''.join((b'\\%03d'%byte) if byte<32 or byte in (34,92,127) else bytes([byte]) for byte in value)+b'"'
    if isinstance(value,list):
        return b'{'+b','.join(lua_literal(item) for item in value)+b'}'
    if isinstance(value,dict):
        return b'{'+b','.join(b'['+lua_literal(key)+b']='+lua_literal(value[key]) for key in sorted(value,key=lambda k:(str(type(k)),k)))+b'}'
    raise TypeError(type(value))

def array(value):
    """Enumerate a sparse numeric Lua table in deterministic key order."""
    if not isinstance(value,dict):
        return []
    return [value[key] for key in sorted(key for key in value if isinstance(key,(int,float)))]

def shortened(text):
    """Fit the native one-byte text length without splitting a UTF-8 sequence."""
    return (text or b'').decode('utf-8','replace').encode('utf-8')[:220].decode('utf-8','ignore').encode('utf-8')

def encode_object(text,zone=None,points=None):
    """Encode Carbonite's original point-list wire format at 0.01% precision."""
    text=shortened(text)
    result=bytes([len(text)+35])+text
    if zone is None or not points:
        return result
    result+=bytes([zone+35])+b' '
    for x,y in sorted(set((round(x*100),round(y*100)) for x,y in points)):
        if not 0<=x<=10000 or not 0<=y<=10000:
            raise ValueError((x,y))
        result+=bytes([x//221+35,x%221+35,y//221+35,y%221+35])
    return result

def convert_snapshot(faction='Alliance'):
    """Translate corrected quest records into native map/quest data and metadata."""
    lua, manifest=create_effective_database(faction)
    modules=lua.globals().modules
    db=lua_python(modules[b'QuestieDB'])
    # Only retain the data tables; module functions are deliberately never serialized.
    quests=db[b'questData']; npcs=db[b'npcData']; objects=db[b'objectData']; items=db[b'itemData']
    qk=db[b'questKeys']; nk=db[b'npcKeys']; ok=db[b'objectKeys']; ik=db[b'itemKeys']
    corrections=lua_python(modules[b'QuestieCorrections'])
    zones=lua_python(modules[b'ZoneDB'][b'private'])
    zone_names=lua_python(modules[b'l10n'][b'zoneLookup'][0])
    maps=lua_python(lua.globals().QuestieCompat[b'UiMapData'])
    source=(CARBONITE/'Carbonite.lua').read_bytes()
    line=next(line for line in source.split(b'\n') if line.startswith(b'Nx.Zon1='))
    native_zones=lua_python(lua.execute(b'return '+line.split(b'=',1)[1]))
    native_names={entry.split(b'!')[0]:number for number,entry in native_zones.items()}
    aliases={b'Outland':b'Outlands',b'The Storm Peaks':b'The Storm Peaks',
             b'Ahn\'kahet: The Old Kingdom':b'Ahn\'kahet: The Old Kingdom',
             b'The Scarlet Enclave':b'Plaguelands: The Scarlet Enclave'}
    def native_id(name):
        name=aliases.get(name,name)
        if name in native_names:
            return native_names[name]
        for native,number in native_names.items():
            if native.endswith(b': '+name):
                return number
        return None
    area_to_native={}
    for area,name in zone_names.items():
        value=native_id(name)
        if value is not None:
            area_to_native[area]=value
    for map_field in [b'areaIdToUiMapId',b'specialZoneIdToUiMapId',b'wdmInstanceFloorZoneIdToUiMapId']:
        for area,mapid in zones.get(map_field,{}).items():
            map_info=maps.get(mapid,{})
            value=native_id(map_info.get(b'name',b''))
            if value is not None:
                area_to_native[area]=value
    for area,entry in zones.get(b'dungeons',{}).items():
        value=native_id(entry.get(1,b''))
        if value is not None:
            area_to_native[area]=value
    missing_areas=defaultdict(int)
    unresolved=0
    extra_statistics=defaultdict(int)

    def entity_spawns(kind,identifier,visited=None):
        visited=set() if visited is None else visited
        key=(kind,identifier)
        if key in visited:
            return {}
        visited.add(key)
        table,keys=({b'monster':(npcs,nk),b'object':(objects,ok),b'item':(items,ik)})[kind]
        row=table.get(identifier,{})
        if kind!=b'item':
            return row.get(keys[b'spawns'],{}) or {}
        combined=defaultdict(list)
        for relation,refkind in [(b'npcDrops',b'monster'),(b'objectDrops',b'object'),(b'itemDrops',b'item'),(b'vendors',b'monster')]:
            for refid in array(row.get(keys.get(relation),{})):
                for area,points in entity_spawns(refkind,refid,visited).items():
                    combined[area].extend(array(points))
        # Reward-only items (including upgrade rings) are obtained from the
        # documented reward quest's finisher, not from a fabricated drop source.
        for reward_id in array(row.get(ik[b'questRewards'],{})):
            reward=quests.get(reward_id,{})
            finishers=reward.get(qk[b'finishedBy']) or {}
            for slot,refkind in [(1,b'monster'),(2,b'object')]:
                for refid in array(finishers.get(slot,{})):
                    for area,points in entity_spawns(refkind,refid,visited).items():
                        combined[area].extend(array(points))
        return {area:{i+1:point for i,point in enumerate(points)} for area,points in combined.items()}

    def locations(text,spawns):
        grouped=defaultdict(list)
        phased=defaultdict(lambda:defaultdict(list))
        for area,points in (spawns or {}).items():
            zone=area_to_native.get(area)
            if zone is None:
                missing_areas[area]+=1
                continue
            for point in array(points):
                x,y=point.get(1),point.get(2)
                if isinstance(x,(int,float)) and isinstance(y,(int,float)) and 0<=x<=100 and 0<=y<=100:
                    phase=point.get(3)
                    if phase:
                        phased[phase][zone].append((x,y))
                    else:
                        grouped[zone].append((x,y))
        result={zone:encode_object(text,zone,points) for zone,points in grouped.items() if points}
        if phased:
            result[b'_phases']={phase:{zone:encode_object(text,zone,points) for zone,points in byzone.items()}
                                for phase,byzone in phased.items()}
        return result

    def relation_locations(relation):
        merged=defaultdict(list); names=[]
        for index,kind,table,keys in [(1,b'monster',npcs,nk),(2,b'object',objects,ok),(3,b'item',items,ik)]:
            for identifier in array((relation or {}).get(index,{})):
                row=table.get(identifier,{})
                name=row.get(keys[b'name'])
                if name and name not in names:
                    names.append(name)
                for area,points in entity_spawns(kind,identifier).items():
                    merged[area].extend(array(points))
        title=b' / '.join(names) or b'Quest location unavailable'
        return title,locations(title,{a:{i+1:p for i,p in enumerate(ps)} for a,ps in merged.items()})

    rows={}
    objective_total=0
    unresolved_examples=[]
    for identifier,quest in sorted(quests.items()):
        if not quest.get(qk[b'name']):
            continue
        name=shortened(quest[qk[b'name']])
        races=quest.get(qk[b'requiredRaces']) or 0
        side=0 if races==0 or (races&1101 and races&690) else (1 if races&1101 else 2)
        level=max(0,min(220,quest.get(qk[b'questLevel']) or 0))
        minimum=max(0,min(220,quest.get(qk[b'requiredLevel']) or 0))
        nextid=quest.get(qk[b'nextQuestInChain']) or 0
        # Native chain traversal cannot represent loops; preserve the complete
        # source relationships in metadata while terminating cyclic display chains.
        visited={identifier};cursor=nextid
        while cursor in quests:
            if cursor in visited:
                nextid=0;break
            visited.add(cursor);cursor=quests[cursor].get(qk[b'nextQuestInChain']) or 0
        header=bytes([len(name)+35])+name+bytes([side+35,level+35,minimum+35,
                    nextid//48841+35,(nextid//221)%221+35,nextid%221+35])
        start_name,starts=relation_locations(quest.get(qk[b'startedBy']))
        end_name,ends=relation_locations(quest.get(qk[b'finishedBy']))
        objectives=[]
        source_objectives=quest.get(qk[b'objectives']) or {}
        for index,kind,table,keys in [(1,b'monster',npcs,nk),(2,b'object',objects,ok),(3,b'item',items,ik)]:
            for entry in array(source_objectives.get(index,{})):
                refid=entry[1];entity=table.get(refid,{})
                text=entry.get(2) or entity.get(keys[b'name']) or b'Quest objective'
                obj={b't':text,b'k':kind,b'id':refid,b'p':locations(text,entity_spawns(kind,refid))}
                if index==3 and corrections[b'itemObjectiveFirst'].get(identifier):
                    objectives.insert(0,obj)
                else:
                    objectives.append(obj)
        if source_objectives.get(4):
            objectives.append({b't':b'Reputation',b'k':b'reputation',b'id':source_objectives[4].get(1),b'p':{}})
        for entry in array(source_objectives.get(5,{})):
            text=entry.get(3) or npcs.get(entry.get(2),{}).get(nk[b'name']) or b'Quest event'
            merged=defaultdict(dict)
            for refid in array(entry.get(1,{})):
                for area,points in entity_spawns(b'monster',refid).items():
                    for point in array(points):
                        merged[area][len(merged[area])+1]=point
            obj={b't':text,b'k':b'monster',b'id':entry.get(2),b'p':locations(text,merged)}
            if corrections[b'killCreditObjectiveFirst'].get(identifier):
                objectives.insert(0,obj)
            else:
                objectives.append(obj)
        for entry in array(source_objectives.get(6,{})):
            text=entry.get(2) or b'Cast quest spell'
            objectives.append({b't':text,b'k':b'spell',b'id':entry.get(1),
                b'p':locations(text,entity_spawns(b'item',entry[3])) if entry.get(3) else {}})
        trigger=quest.get(qk[b'triggerEnd'])
        if trigger:
            objectives.append({b't':trigger.get(1) or b'Quest event',b'k':b'event',
                               b'p':locations(trigger.get(1) or b'Quest event',trigger.get(2))})
        # Explicit special objectives supply source-authoritative event positions
        # for quests whose actual completion is driven by the game quest log.
        specials=[]
        for entry in array(quest.get(qk[b'extraObjectives'],{})):
            text=entry.get(3) or b'Quest objective'
            spawns=defaultdict(dict)
            for area,points in (entry.get(1) or {}).items():
                for point in array(points):spawns[area][len(spawns[area])+1]=point
            for reference in array(entry.get(5,{})):
                kind,refid=reference.get(1),reference.get(2)
                if kind in [b'monster',b'object',b'item']:
                    for area,points in entity_spawns(kind,refid).items():
                        for point in array(points):spawns[area][len(spawns[area])+1]=point
            extra=locations(text,spawns)
            real_index=entry.get(4)
            if extra and isinstance(real_index,int) and 1<=real_index<=len(objectives):
                objectives[real_index-1][b'p'].update(extra)
                extra_statistics['indexed_extra_targets']+=1
            elif extra and len(objectives)==1 and not objectives[0][b'p']:
                objectives[0][b'p']=extra
                extra_statistics['single_objective_extra_targets']+=1
            elif extra:
                specials.append({b't':text,b'k':b'event',b'p':extra,b'source':b'questie-extra'})
                extra_statistics['additional_extra_targets']+=1
        preferred=area_to_native.get(quest.get(qk[b'zoneOrSort']))
        row={b'h':header,b's':starts,b'e':ends,b'sn':start_name,b'en':end_name,b'o':objectives,
             b'r':quest,b'z':preferred,b'hidden':corrections[b'hiddenQuests'].get(identifier) is True,b'x':specials}
        rows[identifier]=row
        objective_total+=len(objectives)
        for index,obj in enumerate(objectives,1):
            if not obj[b'p']:
                unresolved+=1
                if len(unresolved_examples)<25:
                    unresolved_examples.append({'quest':identifier,'objective':index,'type':obj[b'k'].decode()})
    before=unresolved
    from reconcile_targets import reconcile
    reconciliation=reconcile(rows,qk,CARBONITE/'Carbonite.lua',encode_object,shortened)
    from extend_target_research import extend
    target_research=extend(rows,entity_spawns,locations)
    unresolved=sum(not obj[b'p'] for row in rows.values() for obj in row[b'o'])
    missing_details=[{'quest':identifier,'target':obj[b't'].decode('utf-8','replace'),'type':obj[b'k'].decode(),
                     'status':obj.get(b'locationStatus',b'no-reviewed-location').decode(),
                     'hidden':row.get(b'hidden',False)}
                    for identifier,row in rows.items() for obj in row[b'o'] if not obj[b'p']]
    manifest['../Carbonite/Carbonite.lua']=hashlib.sha256(source).hexdigest()
    return rows, qk, manifest, {'quests':len(rows),'primary_quests':sum(not row.get(b'legacyOnly') for row in rows.values()),'objectives':sum(len(row[b'o']) for row in rows.values()),
        'objectives_without_mappable_locations_before_reconciliation':before,
        'objectives_without_mappable_locations':unresolved,'unresolved_examples':missing_details[:25],
        'unresolved_targets':missing_details,'reconciliation':reconciliation,'target_research':target_research,'special_objectives':dict(extra_statistics),
        'unmapped_areas':dict(sorted(missing_areas.items())),'mapped_areas':len(area_to_native)}

def export_database(output):
    """Emit one shared snapshot and only the differing Horde records."""
    output.mkdir(parents=True,exist_ok=True)
    alliance,keys,manifest,report=convert_snapshot('Alliance')
    horde,_,_,horde_report=convert_snapshot('Horde')
    differences={key:value for key,value in horde.items() if value!=alliance.get(key)}
    content=b'-- Questie-335 9.9.4-335; generated from the supplied source and its own correction pipeline.\n'
    content+=b'local MCR=MortoizeCarboniteRevisited; if not MCR or MCR.blocked then return end\n'
    content+=b'MCR.QuestieKeys='+lua_literal(keys)+b'\nMCR.QuestieRecords='+lua_literal(alliance)+b'\n'
    content+=b'if UnitFactionGroup("player")=="Horde" then\n'
    for key,value in differences.items():
        content+=b'MCR.QuestieRecords['+str(key).encode()+b']='+lua_literal(value)+b'\n'
    content+=b'end\n'
    (output/'QuestieSnapshot.lua').write_bytes(content)
    report.update({'source':'Questie-335','version':'9.9.4-335','horde_different_records':len(differences),
                   'horde':horde_report,'source_hashes':manifest,'generated_bytes':len(content)})
    (WORK/'database_report.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    print(json.dumps({key:value for key,value in report.items() if key not in ('horde','source_hashes','unmapped_areas','unresolved_examples','unresolved_targets','reconciliation','target_research')},indent=2))
    return report

if __name__ == '__main__':
    if len(sys.argv)>1 and sys.argv[1]=='export':
        export_database(ROOT/'ElvUI_CarboniteRevisited'/'Database')
        raise SystemExit(0)
    lua, manifest = create_effective_database(sys.argv[1] if len(sys.argv)>1 else 'Alliance')
    counts = lua.eval(b'''function()
        local counts={}
        for _,kind in ipairs({'quest','npc','object','item'}) do
            local n=0
            for _ in pairs(modules.QuestieDB[kind..'Data']) do n=n+1 end
            counts[kind]=n
        end
        return counts
    end''')()
    print({key.decode():value for key,value in counts.items()})
