from lab import run,write
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from statistics import mean

def task(t):
 p,s,r,f=t;return t,run(p,s,365,'solidarite',regime=r,full=f)
if __name__=='__main__':
 tasks=[(p,s,r,f) for p in (60,120,250) for s in range(3) for r,f in [('ban',False),('hard',False),('tolerant',False),('cooperative',False),('complicit',False),('cooperative',True)]]
 with ProcessPoolExecutor(max_workers=6) as pool: results=list(pool.map(task,tasks))
 out=Path('results_v05');out.mkdir(exist_ok=True);rows=[];daily=[]
 for (p,s,r,f),data in results:
  daily.extend(dict(regime=r,full=f,**d) for d in data)
 for p in (60,120,250):
  for r,f in [('ban',False),('hard',False),('tolerant',False),('cooperative',False),('complicit',False),('cooperative',True)]:
   for h in (50,180,365):
    ds=[[d for d in data if d['day']<=h] for (pp,ss,rr,ff),data in results if (pp,rr,ff)==(p,r,f)];last=[d[-1] for d in ds];row=dict(population=p,regime=r,full=f,horizon=h)
    for k in ('alive','mafia','religion','treasury','mafia_influence','mafia_ceiling','root_influence','cash_root','relation','mafia_members',*[k for k in last[0] if k.startswith('level_')]):row[k]=round(mean(d[k] for d in last),3)
    for k in ('requests','approved','refusals','ultimatums','investment','demolition','downgrade','root_incident','root_donations','mafia_levy','mafia_distributions','corruption','loan_issued','loan_repaid',*[k for k in last[0] if k.startswith(('revenue_','cost_'))]):row[k]=round(mean(sum(d[k] for d in x) for x in ds),3)
    row['max_money_error']=max(abs(d['money_error']) for x in ds for d in x);rows.append(row)
 write(out/'summary.csv',rows);write(out/'daily.csv',daily)
