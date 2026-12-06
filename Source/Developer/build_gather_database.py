"""Build Revisited's self-contained resource database from all supplied sources."""
from pathlib import Path
import hashlib
import json
import re
import shutil
from lua_harness import runtime, ROOT, ADDON
from build_database import lua_python,lua_literal,create_effective_database,array

GAME=Path(r'E:\world of warcraft 3.3.5a hd\Interface\AddOns')
GM=GAME/'GatherMate'
DATA=GAME/'GatherMate_Data'

def build():
    """Preserve each resource identity and map by the actual 3.3.5 texture name."""
    lua=runtime()
    lua.execute(b'''
        gm={modules={}}; gmLocales={}
        function gm:GetModule(name) self.modules[name]=self.modules[name] or {};return self.modules[name] end
        function gm:CreateReversedTable(values)
            local result={};for name,id in pairs(values) do result[id]=name end;return result
        end
        local locales={}
        function locales:GetLocale() return setmetatable({}, {__index=function(_,key) return key end}) end
        function locales:NewLocale(addon,locale)
            gmLocales[locale]=gmLocales[locale] or {};gmLocales[locale][addon]={}
            return gmLocales[locale][addon]
        end
        function LibStub(name)
            if name=='AceAddon-3.0' then return {GetAddon=function() return gm end} end
            if name=='AceLocale-3.0' then return locales end
            error('Unexpected library '..name)
        end
        function GetMapContinents() end
        function SetMapToCurrentZone() end
        gm.modules.Display={SetSkillTracking=function() end,SetSkillProfession=function() end}
    ''')
    for locale in sorted((GM/'Locales').glob('*.lua')):
        lua.execute(locale.read_bytes().removeprefix(b'\xef\xbb\xbf'),name=locale.name)
    constants=(GM/'Constants.lua').read_bytes().removeprefix(b'\xef\xbb\xbf')
    start=constants.index(b'local zone_data =')
    end=constants.index(b'local emptyZoneTbl',start)
    zone_data=lua_python(lua.execute(constants[start:end]+b'\nreturn zone_data'))
    lua.execute(constants,name='GatherMate/Constants.lua')
    gm=lua.globals().gm
    nodes=lua_python(gm[b'nodeIDs']);skills=lua_python(gm[b'nodeMinHarvest']);textures=lua_python(gm[b'nodeTextures'])
    locales=lua_python(lua.globals().gmLocales)
    maps=lua.globals().Nx.Map.MWI
    map_by_texture={info[b'Ove1'].lower():identifier for identifier,info in maps.items() if info[b'Ove1'] and identifier>0}
    for name,identifier in [(b'northrend',4000),(b'kalimdor',1000),(b'easternkingdoms',2000)]:
        if maps[identifier] is not None:map_by_texture[name]=identifier
    zone_map={row[3]:map_by_texture[name.lower()] for name,row in zone_data.items() if name.lower() in map_by_texture}
    native=lua.globals().Nx.GaI1
    legacy_by_name={kind:{entry[3]:identifier for identifier,entry in native[kind].items()} for kind in [b'H',b'M']}
    result={};by_legacy={};seed={};counts={};unmapped={}
    groups={b'Herb Gathering':(b'H','HerbalismData.lua','GatherMateDataHerbDB'),
            b'Mining':(b'M','MiningData.lua','GatherMateDataMineDB'),
            b'Fishing':(b'F','FishData.lua','GatherMateDataFishDB'),
            b'Extract Gas':(b'G','GasData.lua','GatherMateDataGasDB'),
            b'Treasure':(b'T','TreasureData.lua','GatherMateDataTreasureDB')}
    for group,(kind,file,global_name) in groups.items():
        result[kind]={};by_legacy[kind]={};seed[kind]={};counts[kind.decode()]=0
        for english,identifier in sorted(nodes[group].items(),key=lambda pair:pair[1]):
            legacy=legacy_by_name.get(kind,{}).get(english)
            if kind in legacy_by_name and legacy is None:
                legacy=max(legacy_by_name[kind].values(),default=0)+1
                legacy_by_name[kind][english]=legacy
            names={locale:(value if isinstance(value,bytes) else english) for locale,tables in locales.items()
                   for value in [tables.get(b'GatherMateNodes',{}).get(english)]}
            texture=textures[group].get(identifier,b'Interface\\Icons\\INV_Misc_QuestionMark')
            texture=texture.replace(b'Interface\\AddOns\\GatherMate\\',b'Interface\\AddOns\\ElvUI_CarboniteRevisited\\Gfx\\GatherMate\\')
            native_entry=native[kind][legacy] if kind in [b'H',b'M'] else None
            required=native_entry[1] if native_entry is not None else skills.get(group,{}).get(identifier,0)
            entry={b'id':identifier,b'legacy':legacy,b'name':english,b'names':names,b'texture':texture,b'skill':required,b'kind':kind}
            result[kind][identifier]=entry
            if legacy is not None:by_legacy[kind][legacy]=identifier
        lua.execute((DATA/file).read_bytes().removeprefix(b'\xef\xbb\xbf'),name=file)
        for gm_zone,points in lua.globals()[global_name.encode()].items():
            mapid=zone_map.get(gm_zone)
            if not mapid:
                unmapped[str(gm_zone)]=len(list(points.keys()));continue
            bynode={}
            for coord,nodeid in points.items():
                x,y=(coord//10000)/100,(coord%10000)/100
                if nodeid in result[kind] and 0<=x<=100 and 0<=y<100 and (x!=0 or y!=0):
                    bynode.setdefault(nodeid,[]).append(coord);counts[kind.decode()]+=1
            seed[kind][mapid]={nodeid:sorted(values) for nodeid,values in bynode.items()}
    # The newer supplied Questie-335 contains corrected AzerothCore object/NPC
    # spawns. Resource-name matches provide an additional up-to-date reference,
    # while GatherMate supplies the 3.3.5 catalogue and its own separate snapshot.
    current,questie_manifest=create_effective_database()
    qdb=current.globals().modules[b'QuestieDB']
    area=current.globals().modules[b'ZoneDB'][b'private']
    ui_maps=lua_python(current.globals().QuestieCompat[b'UiMapData'])
    native_names={info[b'Nam']:identifier for identifier,info in maps.items() if info[b'Nam']}
    area_map={}
    for field in [b'areaIdToUiMapId',b'specialZoneIdToUiMapId',b'wdmInstanceFloorZoneIdToUiMapId']:
        for zone,ui in area[field].items():
            name=ui_maps.get(ui,{}).get(b'name')
            if name in native_names:area_map[zone]=native_names[name]
    names_by_kind={kind:{entry[b'name']:identifier for identifier,entry in entries.items()} for kind,entries in result.items()}
    fresh={kind:{} for kind in result};fresh_counts={kind.decode():0 for kind in result}
    for table_name,key_name,kinds in [(b'objectData',b'objectKeys',[b'H',b'M',b'F',b'T']),
                                    (b'npcData',b'npcKeys',[b'G'])]:
        dbkeys=qdb[key_name]
        for _,object_row in qdb[table_name].items():
            name=object_row[dbkeys[b'name']]
            spawns=object_row[dbkeys[b'spawns']]
            if not spawns:continue
            for kind in kinds:
                identifier=names_by_kind[kind].get(name)
                if not identifier:continue
                for zone,points in spawns.items():
                    mapid=area_map.get(zone)
                    if not mapid:continue
                    for _,point in points.items():
                        x,y=point[1],point[2]
                        if isinstance(x,(int,float)) and isinstance(y,(int,float)) and 0<=x<=100 and 0<=y<100 and (x!=0 or y!=0):
                            coord=int(x*100+.5)*10000+int(y*100+.5)
                            fresh[kind].setdefault(mapid,{}).setdefault(identifier,set()).add(coord)
    for kind,maps_by_kind in fresh.items():
        for mapid,entries in maps_by_kind.items():
            for identifier,points in entries.items():
                entries[identifier]=sorted(points);fresh_counts[kind.decode()]+=len(points)
    # Incorporate the supplied Carbonite node snapshot without loading its addon
    # in game. Resolve identities before merging; rare/rich alternatives stay apart.
    lua.execute((GAME/'CarboniteNodes/CarboniteNodes.lua').read_bytes())
    carbon=lua_python(lua.globals().CarboniteNodes)
    historical={b'H':{},b'M':{}}
    for category,kind in [(b'NXHerb',b'H'),(b'NXMine',b'M')]:
        for mapid,entries in carbon.get(category,{}).items():
            if maps[mapid] is None:continue
            for legacy,encoded in entries.items():
                identifier=by_legacy[kind].get(legacy)
                if not identifier:continue
                values=[]
                for offset in range(0,len(encoded)-5,6):
                    x=int(encoded[offset:offset+3],16)/40.9
                    y=int(encoded[offset+3:offset+6],16)/40.9
                    if 0<=x<=100 and 0<=y<100 and (x!=0 or y!=0):
                        values.append(int(x*100+.5)*10000+int(y*100+.5))
                historical[kind].setdefault(mapid,{})[identifier]=values
    merged={};grids={};input_count=0;duplicates=0
    for source,mask in [(fresh,1),(seed,2),(historical,4)]:
        for kind,by_map in source.items():
            for mapid,entries in by_map.items():
                units=maps[mapid][1]*4.575
                for identifier,coords in entries.items():
                    output_points=merged.setdefault(kind,{}).setdefault(mapid,{}).setdefault(identifier,[])
                    grid=grids.setdefault((kind,mapid,identifier),{})
                    for coord in coords:
                        input_count+=1
                        x,y=(coord//10000)/100,(coord%10000)/100
                        cx,cy=int(x*units//8),int((y*units/1.5)//8)
                        match=None
                        for dx in [-1,0,1]:
                            for dy in [-1,0,1]:
                                for index,px,py in grid.get((cx+dx,cy+dy),[]):
                                    if ((px-x)*units)**2+((py-y)*units/1.5)**2<=64:
                                        match=index;break
                                if match is not None:break
                            if match is not None:break
                        if match is not None:
                            packed=output_points[match]
                            output_points[match]=packed-packed%8+(packed%8|mask)
                            duplicates+=1
                        else:
                            grid.setdefault((cx,cy),[]).append((len(output_points),x,y))
                            output_points.append(coord*8+mask)
    database={b'version':1,b'nodes':merged,b'count':sum(len(points) for by_map in merged.values() for entries in by_map.values() for points in entries.values())}
    output=ADDON/'Database'
    (output/'GatherSnapshot.lua').write_bytes(b'-- Revisited resource database: corrected Questie, GatherMate data and Carbonite nodes.\n'
        b'local MCR=MortoizeCarboniteRevisited; if not MCR or MCR.blocked then return end\n'
        +b'MCR.GatherCatalog='+lua_literal(result)+b'\nMCR.GatherLegacyIDs='+lua_literal(by_legacy)
        +b'\nMCR.GatherDatabase='+lua_literal(database)+b'\n')
    if (GM/'Artwork').exists():
        shutil.copytree(GM/'Artwork',ADDON/'Gfx/GatherMate/Artwork',dirs_exist_ok=True)
    report={'source':'User-supplied GatherMate v1.25 / GatherMate_Data v2.25','reference_only':True,
        'node_counts':counts,'unmapped_zone_counts':unmapped,'zone_mappings':len(zone_map),
        'catalogue_entries':{kind.decode():len(rows) for kind,rows in result.items()},
        'newer_reference_source':'Supplied Questie-335 9.9.4-335 corrected AzerothCore object/NPC spawns',
        'newer_reference_node_counts':fresh_counts,'newer_reference_source_sha256':questie_manifest,
        'own_database_nodes':database[b'count'],'input_nodes':input_count,'merged_duplicates':duplicates,
        'runtime_external_addon_required':False,
        'source_sha256':{str(path.relative_to(GAME)):hashlib.sha256(path.read_bytes()).hexdigest()
            for path in [GM/'Constants.lua',DATA/'HerbalismData.lua',DATA/'MiningData.lua',DATA/'FishData.lua',DATA/'GasData.lua',DATA/'TreasureData.lua',GAME/'CarboniteNodes/CarboniteNodes.lua']}}
    (ROOT/'carbonite_work/gather_import_report.json').write_text(json.dumps(report,indent=2))
    print(json.dumps({key:value for key,value in report.items() if 'sha256' not in key},indent=2))
    return report

if __name__=='__main__':build()
