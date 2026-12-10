import csv
from pathlib import Path
from viability_v049b import run

def write(name,rows):
 with Path(name).open('w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=list(dict.fromkeys(k for r in rows for k in r)));w.writeheader();w.writerows(rows)
if __name__=='__main__':
 audit=[]; results=[]
 for adults,children in [(40,10),(20,5)]:
  for seed in range(3):
   a=[]; r=run(60,seed,180,active=True,audit=a,initial_adults=adults,initial_children=children)
   for row in a: row['configuration']=f'{adults+children}/34'
   r['configuration']=f'{adults+children}/34'; audit.extend(a);results.append(r)
 write('audit_v050.csv',audit);write('results_v050.csv',results)
