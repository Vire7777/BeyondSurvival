import json
from pathlib import Path
BASE=1000
DEFAULT=json.loads((Path(__file__).resolve().parents[1]/'game/content/storage_policy.json').read_text())
ALIASES={'wood':'R01','metal':'R02','stone':'R03','fuel':'R04','tool':'R11','clothing':'R09'}
def room(key,stocks,capacity=BASE,allocation=DEFAULT):
    return max(0,min(capacity-sum(stocks.values()),capacity*allocation.get(key,0)/100-stocks.get(key,0)))
def choose(region,day,stocks,pop,capacity=BASE,project_missing=None):
    # Only reported categories and age, never hidden reserves or terrain.
    food_target=min(capacity*DEFAULT['R05.raw']/100,pop*3)
    priorities=sorted(DEFAULT,key=lambda k:(k!='R05.raw',-room(k,stocks,capacity)/max(1,capacity*DEFAULT[k]/100)))
    priorities=[k for k in priorities if room(k,stocks,capacity)>=1]
    if stocks.get('R05.raw',0)>=food_target: priorities=[k for k in priorities if k!='R05.raw']
    project_keys=[ALIASES.get(k,k) for k,v in (project_missing or {}).items() if v>0]
    priorities.sort(key=lambda k: (0 if k=="R05.raw" else 1 if k in project_keys else 2))
    unknown=[p for p,c in region.cells.items() if c.report is None]
    known=[(p,c.knowledge(day)) for p,c in region.cells.items() if c.report is not None]
    # Preventive scouting at least every fourth completed mission when possible.
    if unknown and (getattr(region,'missions_done',0)%4==0 or not priorities): return min(unknown,key=region.distance),'scout',tuple(priorities[:2])
    for key in priorities:
        options=[(p,k) for p,k in known if k['resources'].get(key,0)>=2 and k['age']<=60]
        if options:
            p,k=max(options,key=lambda x:x[1]['resources'][key]/(1+region.distance(x[0])))
            return p,'dig' if region.cells[p].spec['kind']=='special' else 'harvest',(key,)
        if unknown: return min(unknown,key=region.distance),'scout',(key,)
    if known: return max(known,key=lambda x:x[1]['age'])[0],'scout',tuple(priorities[:2])
    return min(unknown,key=region.distance),'scout',tuple(priorities[:2])
