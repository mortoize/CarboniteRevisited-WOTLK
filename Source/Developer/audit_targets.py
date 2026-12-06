"""Inventory unmapped targets against the corrected source and original Carbonite."""
from collections import Counter
import json
from build_database import convert_snapshot,create_effective_database,lua_python,array,CARBONITE,ROOT
from lua_harness import runtime

rows,keys,_,report=convert_snapshot()
host,_=create_effective_database()
db=lua_python(host.globals().modules[b'QuestieDB'])
legacy_host=runtime()
source=(CARBONITE/'Carbonite.lua').read_bytes().replace(b'\r\r\n',b'\n').replace(b'\r\n',b'\n')
start=source.index(b'\nNx.Que1={[')+len(b'\nNx.Que1=')
end=source.index(b'\n',start)
legacy=legacy_host.execute(b'return '+source[start:end])
counts=Counter();examples=[];details=[]
for identifier,row in rows.items():
 native=legacy[(identifier+7)*2-3]
 for index,obj in enumerate(row[b'o'],1):
  if obj[b'p']:continue
  counts[obj[b'k'].decode()]+=1
  quest=row[b'r'];k=obj[b'k'];ref=obj.get(b'id')
  table,keytable={b'monster':(b'npcData',b'npcKeys'),b'object':(b'objectData',b'objectKeys'),b'item':(b'itemData',b'itemKeys')}.get(k,(None,None))
  entity=db[table].get(ref,{}) if table else {}
  raw={key.decode():entity.get(value) for key,value in db[keytable].items() if entity.get(value) is not None} if table else {}
  old=[]
  if native:
   for slot in range(4,len(native)+1):
    value=native[slot]
    if isinstance(value,bytes):
     decoded=legacy_host.globals().Nx.Que.UnO(legacy_host.globals().Nx.Que,value)
     if isinstance(decoded,tuple) and len(decoded)>=3:old.append({'slot':slot-3,'name':decoded[0].decode('utf-8','replace'),'zone':decoded[1]})
  entry={'quest':identifier,'name':quest[keys[b'name']].decode('utf-8','replace'),'objective':index,'type':k.decode(),'ref':ref,
    'target':obj[b't'].decode('utf-8','replace'),'legacy':old,'source':raw,
    'extras':quest.get(keys[b'extraObjectives']),'texts':quest.get(keys[b'objectivesText'])}
  details.append(entry)
  if len(examples)<15 and identifier>10000:examples.append(entry)
def safe(value):
 if isinstance(value,bytes):return value.decode('utf-8','replace')
 if isinstance(value,dict):return {str(safe(k)):safe(v) for k,v in value.items()}
 if isinstance(value,list):return [safe(v) for v in value]
 return value
result={'counts':dict(counts),'legacy_available':sum(bool(r['legacy']) for r in details),'details':safe(details)}
(ROOT/'carbonite_work/target_audit_before.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
print(json.dumps({'counts':dict(counts),'legacy_available':result['legacy_available'],'examples':safe(examples)},indent=2,ensure_ascii=True))
