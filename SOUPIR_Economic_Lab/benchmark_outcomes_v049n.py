import csv,random,statistics
from region_v049 import CAT,Cell
from contracts_v049f import recommend,quote,VALUES
from outcomes_v049n import resolve
from pathlib import Path
rows=[]
for terrain,spec in CAT.items():
 for strategy in ('prudent','economical','aggressive'):
  rng=random.Random(91); samples=[]; recommended=0
  for _ in range(500):
   pool={i:rng.choices(range(5),weights=[30,35,20,10,5])[0] for i in range(6)}
   mission='dig' if spec['kind']=='special' else 'harvest'; c=Cell(terrain);c.report=dict(c.stock)
   rec=recommend(pool,spec['danger'],mission,c.report);recommended+=bool(rec)
   q=rec if strategy=='prudent' else quote(pool,2 if strategy=='economical' else 6,0 if strategy=='economical' else 5,spec['danger'],mission,c.report)
   if q is None: continue
   outcome,fill,survivors,injured=resolve(rng,q['chance'],spec['danger'],q['team']); goods=c.visit(mission,1,20*len(survivors)*fill)
   pay=sum(rate for i,rate in zip(q['team'],q['rates']) if i in survivors); value=sum(VALUES[k]*v for k,v in goods.items());samples.append((value,pay,len(q['team'])-len(survivors),len(injured)))
  v,p,d,i=map(statistics.mean,zip(*samples)) if samples else (0,0,0,0);rows.append(dict(terrain=terrain,strategy=strategy,recommended=recommended,launched=len(samples),loot_value=round(v,2),pay=round(p,2),margin=round(v-p,2),deaths=round(d,3),injuries=round(i,3)))
with Path(__file__).with_name('results_outcomes_v049n.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
