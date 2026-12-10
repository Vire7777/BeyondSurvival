from lab import run,write
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from statistics import mean

def task(t):
 p,s,r,l=t;return t,run(p,s,365,'solidarite',regime=r,levy_rate=l)
if __name__=='__main__':
 tasks=[(p,s,r,l) for p in (60,120,250) for s in range(1) for r in ('ban','hard','neutral','tolerant','cooperative') for l in (0,.5)]
 out=Path('results_v07');out.mkdir(exist_ok=True)
 with ProcessPoolExecutor(max_workers=4) as pool: results=list(pool.map(task,tasks))
 rows=[];daily=[]
 for (p,s,r,l),data in results:
  daily.extend(dict(regime=r,levy_rate=l,**d) for d in data)
  for h in (50,180,365):
   ds=[d for d in data if d['day']<=h];last=ds[-1];row=dict(population=p,seed=s,regime=r,levy_rate=l,horizon=h,days_run=last['day'])
   for k in ('alive','mafia','religion','treasury','external','relation','mafia_influence','mafia_ceiling','mean_hunger','mean_thirst','food','drink','unfunded_public'):row[k]=last[k]
   for k in ('budget_crisis','deferred_jobs','official_imports','deaths','mafia_levy','faith_levy','faith_aid','mafia_distributions','corruption','investment','public_delta','external_delta','smuggle_clandestine','smuggle_formal','smuggle_council','smuggle_food','smuggle_water','smuggle_clothes','smuggle_tools','smuggle_care','revenue_B28','cost_B28'):row[k]=sum(d[k] for d in ds)
   row['max_money_error']=max(abs(d['money_error']) for d in ds);rows.append(row)
 write(out/'summary.csv',rows);write(out/'daily.csv',daily)
