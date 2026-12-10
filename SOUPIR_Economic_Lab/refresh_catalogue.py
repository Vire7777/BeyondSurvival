"""Synchroniser un classeur modifié avec le Lab (nécessite openpyxl)."""
import argparse,json
from careers import salary,role_at
from pathlib import Path
import openpyxl
p=argparse.ArgumentParser();p.add_argument('xlsx',type=Path);a=p.parse_args()
w=openpyxl.load_workbook(a.xlsx,data_only=True)
d={name:[list(r) for r in list(w[name].values)[1:]] for name in ['Configurations','Flux','Scénarios','Ressources','Besoins']}
assert len(d['Configurations'])==135
for c in d['Configurations']:
    c[16]=sum(salary(role_at(c,i),0) for i in range(c[6]))
    c[15]=round(c[16]/max(1,c[6]),3)
for s in d['Scénarios']:
    c=next(c for c in d['Configurations'] if c[:2]==s[1:3])
    s[5]=s[3]*c[16]
assert len(d['Ressources'])==19
assert all(isinstance(r[4],(int,float)) for r in d['Configurations'])
(Path(__file__).parent/'catalogue.json').write_text(json.dumps(d,ensure_ascii=False,indent=2),encoding='utf-8')
