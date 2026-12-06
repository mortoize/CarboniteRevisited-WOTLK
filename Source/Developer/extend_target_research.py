"""Apply reviewed event references and source-backed non-spawn objective guidance."""
from collections import Counter
from functools import lru_cache
import hashlib
import json
import re
from pathlib import Path

ROOT=Path(__file__).resolve().parent.parent
RULES=ROOT/'carbonite_work/reviewed_target_rules.json'
RECIPES=Path(r'E:\world of warcraft 3.3.5a hd\Interface\AddOns\AckisRecipeList\Database')

@lru_cache(maxsize=1)
def recipe_index():
    """Read static output-item relations without executing or depending on the addon."""
    result={};hashes={}
    if not RECIPES.is_dir():raise FileNotFoundError(RECIPES)
    names={'FirstAid':'First Aid','Smelting':'Mining / Smelting','Blacksmithing':'Blacksmithing',
           'Alchemy':'Alchemy','Cooking':'Cooking','Jewelcrafting':'Jewelcrafting'}
    for path in sorted(RECIPES.glob('*.lua')):
        content=path.read_bytes()
        matches=re.findall(rb'(?m)^\s*AddRecipe\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,',content)
        if matches:
            hashes['AckisRecipeList/Database/'+path.name]=hashlib.sha256(content).hexdigest()
        for spell,skill,item in matches:
            result.setdefault(int(item),[]).append({'profession':names.get(path.stem,path.stem),
                'spell':int(spell),'skill':int(skill)})
    return result,hashes

def extend(rows,entity_spawns,locations):
    """Preserve primary points and label event anchors as interaction locations."""
    rules=json.loads(RULES.read_text(encoding='utf-8'))
    recipes,hashes=recipe_index()
    counts=Counter();changes=[]
    for rule in rules['event_anchors']:
        for identifier in rule['quests']:
            row=rows.get(identifier)
            if not row:continue
            for index,objective in enumerate(row[b'o'],1):
                if objective.get(b'id') not in rule['target_ids'] or objective[b'p']:continue
                points=locations(rule['label'].encode(),entity_spawns(rule['reference_kind'].encode(),rule['reference_id']))
                if not points:continue
                objective.update({b'p':points,b'source':b'reviewed-event-reference',b'locationStatus':b'event-anchor',
                                  b'hint':rule['hint'].encode(),b'anchorKind':rule['reference_kind'].encode(),b'anchorId':rule['reference_id']})
                counts['event_anchors_added']+=1
                changes.append({'quest':identifier,'objective':index,'target':objective[b't'].decode(),
                                'reference_kind':rule['reference_kind'],'reference_id':rule['reference_id'],'sources':rule['sources']})
    for rule in rules['quest_notes']:
        for identifier in rule['quests']:
            row=rows.get(identifier)
            if not row:continue
            for objective in row[b'o']:
                if objective.get(b'id') in rule['target_ids'] and not objective[b'p']:
                    objective[b'locationStatus']=rule['status'].encode();objective[b'hint']=rule['hint'].encode()
                    counts['reviewed_guidance_added']+=1
    for row in rows.values():
        for objective in row[b'o']:
            if objective[b'p']:continue
            if objective[b'k']==b'reputation':
                objective[b'locationStatus']=b'reputation-requirement'
                objective[b'hint']=b'Reach the required faction standing. Reputation is a requirement, not a single world spawn.'
                counts['reputation_requirements_identified']+=1
            elif objective[b'k']==b'item' and objective.get(b'id') in recipes:
                options=recipes[objective[b'id']]
                objective[b'craft']=options
                objective[b'locationStatus']=b'crafting'
                objective[b'hint']=('Crafting: '+' / '.join(f"{item['profession']} (skill {item['skill']})" for item in options)+'.').encode()
                counts['crafting_requirements_identified']+=1
    statuses=Counter();visible=Counter()
    for row in rows.values():
        for objective in row[b'o']:
            if objective[b'p']:continue
            status=objective.get(b'locationStatus',b'no-reviewed-location').decode()
            statuses['hidden-reference' if row.get(b'hidden') else status]+=1
            if not row.get(b'hidden'):visible[status]+=1
    hashes['carbonite_work/reviewed_target_rules.json']=hashlib.sha256(RULES.read_bytes()).hexdigest()
    return {'counts':dict(counts),'reviewed_anchors':changes,'remaining_by_status':dict(statuses),
            'visible_remaining_by_status':dict(visible),'source_hashes':hashes,
            'note_sources':rules['note_sources'],'new_runtime_dependencies':False}
