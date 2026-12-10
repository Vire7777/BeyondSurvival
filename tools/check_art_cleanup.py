from pathlib import Path
import json,re
G=Path(__file__).resolve().parents[1]/'game'; A=G/'art'
def check(paths):
 for p in paths: assert p.is_file(), str(p)
check(A/'buildings'/f'b{i:02}_l{l}.png' for i in range(1,45) for l in range(1,4))
check(A/'characters'/f'person_{i}_{s}_{f}.png' for i in range(6) for s in range(4) for f in range(5))
check(A/'buildings/fallback'/f'b{i:02}.png' for i in [1,2,3,4,6,8,9,10])
check(A/'defenses/fallback'/f'wall_{s}{i}.png' for s in 'ab' for i in range(4))
check([A/'defenses/fallback/gate_post.png', A/'environment/ash_ground.jpg',A/'environment/shadow.png',A/'environment/edge_fog.png'])
check(A/'environment'/f'prop_{i}.png' for i in range(6))
for folder,manifest,wrapped in [('environment/ash','environment_manifest.json',True),('defenses/base','defense_art.json',True),('defenses/evolutions','defense_variants.json',False)]:
 d=A/folder; data=json.loads((d/manifest).read_text()); check(d/v['file'] for v in (data['sprites'] if wrapped else data).values());
 if 'ground' in data: check([d/data['ground']])
check(A/'environment/ash'/f'{prefix}{i}.png' for prefix in ['path_a','path_b','path_point'] for i in range(4))
check(A/'environment/ash'/f'char_{i}.png' for i in range(3))
check(A/'cartography/symbols'/f'b{i:02}.svg' for i in range(1,45))
world=(G/'presentation/world_map.gd').read_text(); ids=re.search(r'TERRAIN_IDS[^=]*=\s*(\[[^\n]+\])',world).group(1); check(A/'haven/terrain'/f'{i}.png' for i in json.loads(ids))
for p in G.rglob('*.gd'):
 for ref in re.findall(r'res://([\w./-]+)',p.read_text()): assert (G/ref).exists(),(p,ref)
print('PASS: dynamic asset paths for all three views; literal paths resolved')
