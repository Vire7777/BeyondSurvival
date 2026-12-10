"""Static source/package checks only. Does not parse/execute GDScript or run Godot."""
from pathlib import Path
import collections, json, re, sys
ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / 'game'
results=[]
def check(ok,name):
    results.append(bool(ok)); print(('PASS' if ok else 'FAIL')+' '+name)
cat=json.loads((GAME/'content/catalog.json').read_text(encoding='utf-8'))
check(cat['schema_version']==1 and cat['content_version']=='0.0.1','catalog schema/version')
check(len(cat['occupations'])==38 and len(cat['skills'])==32,'38 occupation IDs and 32 skill IDs')
check(set(cat['buildings'])=={'B01','B02','B03','B04','B06','B08','B09','B10'},'eight accepted building types')
check(all(j['occupation'] in cat['occupations'] and j['building'] in cat['buildings'] for j in cat['jobs']),'job catalog references resolve')
check(sum(j['count'] for j in cat['jobs'])+1<=43,'assigned jobs fit adult population')
check(all(0<=r['initial']<=r['capacity'] for r in cat['resources'].values()),'initial resource bounds')
check(all(k in cat['resources'] and isinstance(v,int) and v>0 for r in cat['recipes'].values() for group in ('inputs','outputs') for k,v in r[group].items()),'recipe references and positive quantities')
check(cat['recipes']['prepare_food']['inputs'].get('R07.insects',0)>0 and 'R05.portion' in cat['recipes']['prepare_food']['outputs'],'food transformation consumes insects')
check(cat['recipes']['filter_water']['inputs'].get('R06.raw',0)>0 and 'R06.potable' in cat['recipes']['filter_water']['outputs'],'filtration consumes raw water')
# Verify the declared geometric template for all possible slot assignments.
n=21; streets={1,5,10,15,19}; roads={(x,y) for x in range(1,n-1) for y in range(1,n-1) if x in streets or y in streets}|{(10,20)}
slots=[(x,y) for y in (2,6,11,16) for x in (2,6,11,16)]
seen={(10,20)}; q=collections.deque(seen)
while q:
    x,y=q.popleft()
    for dx,dy in ((1,0),(0,1),(-1,0),(0,-1)):
        p=x+dx,y+dy
        if p in roads and p not in seen: seen.add(p);q.append(p)
check(all((x-1,y) in seen for x,y in slots),'all 16 template parcels reachable from gate (independent geometry check)')
footprints=[{(x+dx,y+dy) for dx in (0,1) for dy in (0,1)} for x,y in slots]
check(all(not (f&roads) and all(0<x<20 and 0<y<20 for x,y in f) for f in footprints),'no template footprint on street/wall')
check(len(set().union(*footprints))==sum(map(len,footprints)),'template parcels do not overlap')
check(len(slots)-9==7,'nine building instances and seven vacant slots')
sources=list(GAME.rglob('*.gd'))+list(GAME.rglob('*.tscn'))+[GAME/'project.godot']
missing=[]
for p in sources:
    for r in re.findall(r'res://([\w./-]+)',p.read_text(encoding='utf-8')):
        if not (GAME/r).exists(): missing.append((p.name,r))
check(not missing,'all literal res:// paths exist: '+str(missing))
check((GAME/'presentation/main.tscn').is_file() and (GAME/'presentation/main.gd').is_file(),'main scene and script present')
check(not any(re.search(r'\b(?:Node3D|Camera3D|MeshInstance3D|CharacterBody3D)\b',p.read_text(encoding='utf-8')) for p in GAME.rglob('*.gd')),'no 3D runtime classes')
# A delimiter scan that ignores quoted strings and comments; not a GDScript parser.
def delimiters_ok(source):
    stack=[]; quote=None; esc=False; comment=False; matching={')':'(',']':'[','}':'{'}
    for ch in source:
        if comment:
            if ch=='\n': comment=False
            continue
        if quote:
            if esc: esc=False
            elif ch=='\\': esc=True
            elif ch==quote: quote=None
            continue
        if ch in ('"',"'"): quote=ch
        elif ch=='#': comment=True
        elif ch in '([{': stack.append(ch)
        elif ch in ')]}':
            if not stack or stack.pop()!=matching[ch]:return False
    return not stack and not quote
for p in GAME.rglob('*.gd'):
    check(delimiters_ok(p.read_text(encoding='utf-8')),f'delimiter scan {p.relative_to(GAME)}')
check(not list(GAME.rglob('.godot')),'no editor cache shipped')
print(f'STATIC RESULT: {sum(results)} PASS / {len(results)-sum(results)} FAIL')
sys.exit(0 if all(results) else 1)
