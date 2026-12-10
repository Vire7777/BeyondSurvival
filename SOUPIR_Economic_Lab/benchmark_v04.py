from lab import run,write
from statistics import mean
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor

def task(t):
 p,s,r,f=t;return t,run(p,s,365,'solidarite',regime=r,full=f)
if __name__=='__main__':
 tasks=[(p,s,r,f) for p in (60,120,250) for s in range(3) for r,f in [('tolerant',False),('tolerant',True),('ban',True)]]
 with ProcessPoolExecutor(max_workers=6) as pool: results=list(pool.map(task,tasks))
 rows=[];daily=[]
 for (p,s,r,f),data in results:
  for d in data:daily.append(dict(regime=r,full=f,**d))
 for p in (60,120,250):
  for r,f in [('tolerant',False),('tolerant',True),('ban',True)]:
   for h in (50,180,365):
    ds=[[d for d in data if d['day']<=h] for (pp,ss,rr,ff),data in results if (pp,rr,ff)==(p,r,f)]
    last=[d[-1] for d in ds]; row=dict(population=p,regime=r,full=f,horizon=h,seeds=len(ds))
    for k in ('alive','mafia','religion','workers','mafia_debt','crime','opposition','cash_faith0','cash_faith1','cash_faith2','cash_faith3'):row[k]=round(mean(d[k] for d in last),3)
    for k in last[0]:
     if k.startswith(('revenue_','cost_','attendance_','casino_','bar_','brothel_')) or k in ('investment','loan_issued','loan_repaid'):row[k]=round(mean(sum(d[k] for d in x) for x in ds),3)
    row['max_money_error']=max(abs(d['money_error']) for x in ds for d in x);rows.append(row)
 out=Path('results_v041');out.mkdir(exist_ok=True);write(out/'summary.csv',rows);write(out/'daily.csv',daily)
 for r in rows:
  if r['horizon']==365:print({k:r[k] for k in ('population','regime','full','alive','mafia','religion','investment','loan_issued','loan_repaid','max_money_error')})
