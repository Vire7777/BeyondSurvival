import json
from pathlib import Path
RULES=json.loads((Path(__file__).resolve().parents[1]/'game/content/expedition_outcomes.json').read_text())
def resolve(rng,chance,danger,team):
    success=rng.random()<chance
    rows=RULES['outcomes'][:2] if success else RULES['outcomes'][2:]
    row=rng.choices(rows,weights=RULES['success_weights' if success else 'failure_weights'])[0]
    fill=rng.uniform(*row['fill']); survivors=[]; injured=[]
    for i in team:
        if rng.random()<row['death']*danger/6: continue
        survivors.append(i)
        if rng.random()<row['injury']*danger/6: injured.append(i)
    return row['id'],fill,survivors,injured
