"""Focused food/water stress lab, not a full economy or survival simulator."""
import json, random, csv, statistics
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
WEIGHTS=(30,35,20,10,5); FACTORS=(.6,.8,1,1.2,1.5)
def ranks(n):
 q=[n*w//100 for w in WEIGHTS]
 for i in sorted(range(5),key=lambda i:(-(n*WEIGHTS[i]%100),i))[:n-sum(q)]: q[i]+=1
 return q
EFF=sum(w*f for w,f in zip(WEIGHTS,FACTORS))/100

def run(target,seed,days,pop=50,growth=0):
 rng=random.Random(seed); food=50.; meals=100.; water=200.; shortage=0.; water_short=0.; discarded=0.; incoming=0.; produced=0.; cooked=0.; pending=0.; peak=0.
 specs=json.loads((ROOT/'game/content/production.json').read_text())
 brood=specs['B09']['1']['capacity']*EFF
 # Calibrate gross food targets using a fixed nominal effective brood and irregular three-day returns.
 for day in range(1,days+1):
  n=pop+int((day-1)*growth); need=n*2
  water+=specs['B07']['1']['capacity']*EFF
  water_need=n*2+10*EFF+30*EFF
  water_short+=max(0,water_need-water); water=max(0,water-water_need); water=min(2400,water)
  food+=brood; produced+=brood
  pending+=max(0,target-brood)*rng.uniform(.5,1.5)
  if day%3==0: food+=pending; incoming+=pending; pending=0
  # Other dry stocks held at 250 units; shared 500 limit.
  discarded+=max(0,food-250); food=min(250,food); peak=max(peak,food+250)
  batch=min(food*2,specs['B10']['1']['capacity']*EFF,max(0,need+100-meals)); food-=batch/2; meals+=batch; cooked+=batch
  served=min(meals,need); meals-=served; shortage+=need-served
 return dict(target=target,seed=seed,days=days,pop=pop,growth=growth,final_pop=n,brood=round(produced/days,2),expeditions=round(incoming/days,2),food=round(food,2),meal_shortage=round(shortage,2),water_shortage=round(water_short,2),discarded=round(discarded,2),peak_storage=round(peak,2))
if __name__=='__main__':
 rows=[run(t,s,d,p,g) for t in (40,60,80) for s in range(10) for d in (50,180,365) for p,g in ((50,0),(50,.1),(75,0),(100,0))]
 path=Path(__file__).with_name('results_v042.csv')
 with path.open('w') as f:
  w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
 for t in (40,60,80):
  for g in (0,.1):
   a=[r for r in rows if r['target']==t and r['days']==365 and r['pop']==50 and r['growth']==g]
   print(t,g,'shortage',round(statistics.mean(r['meal_shortage'] for r in a),1),'discarded',round(statistics.mean(r['discarded'] for r in a),1))
 print(len(rows),'runs')
