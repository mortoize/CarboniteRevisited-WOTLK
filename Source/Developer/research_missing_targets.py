"""Inventory unresolved targets and preserve their corrected source records for research."""
from pathlib import Path
import json
from build_database import create_effective_database,lua_python,array,ROOT

def safe(value):
    """Produce readable JSON without dropping binary/string identifiers."""
    if isinstance(value,bytes):return value.decode('utf-8','replace')
    if isinstance(value,dict):return {str(safe(k)):safe(v) for k,v in value.items()}
    if isinstance(value,list):return [safe(v) for v in value]
    return value

rows=json.loads((ROOT/'carbonite_work/missing_target_inventory_v03.json').read_text())
lua,_=create_effective_database()
db=lua_python(lua.globals().modules[b'QuestieDB'])
for row in rows:
    kind=row['kind']
    if kind=='reputation':continue
    table,keys={'monster':(b'npcData',b'npcKeys'),'object':(b'objectData',b'objectKeys'),'item':(b'itemData',b'itemKeys')}.get(kind,(None,None))
    if table is None:continue
    source=db[table].get(row['entity_id'],{})
    row['source']={key.decode():source[value] for key,value in db[keys].items() if value in source}
    quest=db[b'questData'].get(row['quest'],{})
    row['quest_source']={key.decode():quest[value] for key,value in db[b'questKeys'].items() if value in quest}
    if kind=='item':
        row['drop_spawns']={ref:db[b'npcData'].get(ref,{}).get(db[b'npcKeys'][b'spawns']) for ref in array(row['source'].get('npcDrops'))}
    if not row['hidden']:
        shown={key:row[key] for key in ['quest','quest_name','kind','entity_id','target','source']}
        if 'drop_spawns' in row:shown['drop_spawns']=row['drop_spawns']
        print(json.dumps(safe(shown),ensure_ascii=True))
(ROOT/'carbonite_work/missing_target_source_research.json').write_text(json.dumps(safe(rows),indent=2),encoding='utf-8')
