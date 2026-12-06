"""Fill source gaps using traceable, same-quest Carbonite objective matches."""
import math
import re
from collections import Counter
from functools import lru_cache
from lua_harness import runtime

def normalize(text):
    """Compare English target identities independently of punctuation and counters."""
    text=text.decode('utf-8','replace').lower()
    text=re.sub(r':\s*\d+\s*/\s*\d+.*$', '',text)
    text=re.sub(r'\s+(slain|killed)$','',text)
    return re.sub(r'[^a-z0-9]','',text)

@lru_cache(maxsize=1)
def legacy_records(path):
    """Decode the original database without executing its addon initialization."""
    lua=runtime()
    source=path.read_bytes().replace(b'\r\r\n',b'\n').replace(b'\r\n',b'\n')
    start=source.index(b'\nNx.Que1={[')+len(b'\nNx.Que1=')
    data=lua.execute(b'return '+source[start:source.index(b'\n',start)])
    result={}
    for encoded_id,entry in data.items():
        identifier=(encoded_id+3)//2-7
        header=entry[1]
        title=header[1:1+header[0]-35]
        slots={}
        for slot,value in entry.items():
            if not isinstance(slot,int) or slot<2 or not isinstance(value,bytes):continue
            try:
                info=lua.globals().Nx.Que.UnO(lua.globals().Nx.Que,value)
                if not isinstance(info,tuple) or len(info)<3:continue
                name,zone,offset=info
                point=lua.globals().Nx.Que.GOP(lua.globals().Nx.Que,entry,value)
                if not isinstance(point,tuple) or len(point)<4:continue
                if not all(isinstance(v,(int,float)) and math.isfinite(v) and 0<=v<=100 for v in point[2:4]):continue
                slots[slot]={'name':name,'zone':zone,'value':value,'tail':value[1+len(name):]}
            except Exception:
                continue
        result[identifier]={'title':title,'header':header,'slots':slots}
    return result

def reconcile(rows,keys,source,encode,shorten):
    """Use fallback locations only where the corrected primary source has none."""
    old=legacy_records(source)
    counts=Counter();changes=[]
    for identifier,row in rows.items():
        prior=old.get(identifier)
        if not prior or normalize(prior['title'])!=normalize(row[b'r'][keys[b'name']]):continue
        candidates=[value for slot,value in sorted(prior['slots'].items()) if slot>=4]
        for index,obj in enumerate(row[b'o'],1):
            if obj[b'p']:continue
            matches=[value for value in candidates if normalize(value['name'])==normalize(obj[b't'])]
            match_kind='same-quest-target-name'
            if not matches and len(candidates)==1 and len(row[b'o'])==1 and obj[b'k'] in [b'monster',b'object',b'event']:
                matches=candidates;match_kind='same-quest-single-target'
            for match in matches:
                title=shorten(obj[b't'])
                obj[b'p'].setdefault(match['zone'],bytes([len(title)+35])+title+match['tail'])
            if matches:
                obj[b'source']=b'carbonite-fallback'
                counts['objectives_restored']+=1
                changes.append({'quest':identifier,'objective':index,'target':obj[b't'].decode('utf-8','replace'),'match':match_kind})
        for field,slot,namefield in [(b's',2,b'sn'),(b'e',3,b'en')]:
            if row[field] or slot not in prior['slots']:continue
            match=prior['slots'][slot]
            names=row[namefield].split(b' / ')
            if normalize(match['name']) not in [normalize(name) for name in names]:continue
            row[field]={match['zone']:match['value']}
            row[field+b'source']=b'carbonite-fallback';counts['givers_restored']+=1
    # Reuse an identified entity's reconciled locations across quests. Entity ID
    # and type, rather than a common display name, establish this relationship.
    entities={}
    for row in rows.values():
        for obj in row[b'o']:
            if obj.get(b'id') and obj[b'p'] and obj.get(b'source')==b'carbonite-fallback':
                entries=entities.setdefault((obj[b'k'],obj[b'id']),{})
                for zone,value in obj[b'p'].items():entries.setdefault(zone,value)
    for identifier,row in rows.items():
        for index,obj in enumerate(row[b'o'],1):
            related=entities.get((obj[b'k'],obj.get(b'id')))
            if obj[b'p'] or not related:continue
            title=shorten(obj[b't']);locations={}
            for zone,value in related.items():
                old_length=value[0]-35
                locations[zone]=bytes([len(title)+35])+title+value[1+old_length:]
            obj[b'p']=locations;obj[b'source']=b'reconciled-entity-reference'
            counts['entity_linked_objectives_restored']+=1
            changes.append({'quest':identifier,'objective':index,'target':obj[b't'].decode('utf-8','replace'),
                            'match':'same-entity-id-and-type'})
    # Four supplied Carbonite quests have no corrected Questie record. Retain
    # these as accepted-quest-only fallbacks, never as inferred offerable quests.
    for identifier,prior in old.items():
        if identifier in rows:continue
        objectives=[]
        for slot,value in sorted(prior['slots'].items()):
            if slot>=4:
                objectives.append({b't':value['name'],b'k':b'event',b'p':{value['zone']:value['value']},b'source':b'carbonite-fallback'})
        row={b'h':prior['header'],b'r':{keys[b'name']:prior['title']},b's':{},b'e':{},
             b'sn':b'Quest location unavailable',b'en':b'Quest location unavailable',b'o':objectives,
             b'legacyOnly':True}
        for field,slot,namefield in [(b's',2,b'sn'),(b'e',3,b'en')]:
            if slot in prior['slots']:
                value=prior['slots'][slot];row[field]={value['zone']:value['value']};row[namefield]=value['name']
        rows[identifier]=row;counts['accepted_only_legacy_quests']+=1
    return {'counts':dict(counts),'restored_objectives':changes}
