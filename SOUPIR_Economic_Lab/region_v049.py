"""Regional mechanics prototype, shared terrain catalog; quantities in whole units."""
import json, random, math
from pathlib import Path
CAT=json.loads((Path(__file__).resolve().parents[1]/'game/content/regional_resources.json').read_text())
REGEN={'R01':.0005,'R17':.002,'R05.raw':.002,'R18':.001,'R06.raw':.01}
class Cell:
    def __init__(self, terrain):
        self.terrain=terrain; self.spec=CAT[terrain]; self.stock=dict(self.spec['stock']); self.report=None; self.visited=None
    def regenerate(self, days=1):
        for k,v in self.spec['stock'].items():
            if self.spec['kind']=='normal' or self.terrain=='lake': self.stock[k]=min(v,self.stock[k]+v*REGEN.get(k,0)*self.spec.get("regen_multiplier",1)*days)
    def visit(self, mission, day, capacity, priorities=()):
        if mission not in ('scout','harvest','dig') or capacity<0: raise ValueError('invalid mission')
        if mission!='scout' and (self.report is None or mission!=('dig' if self.spec['kind']=='special' else 'harvest')): raise ValueError('invalid destination')
        capacity=capacity*.1 if mission=='scout' else capacity
        result={}; left=capacity
        def take(keys,budget):
            nonlocal left
            for k in keys:
                amount=min(self.stock[k],budget,left); self.stock[k]-=amount; left-=amount; budget-=amount
                if amount: result[k]=result.get(k,0)+amount
        keys=list(self.stock); preferred=[k for k in keys if k in priorities]; others=[k for k in keys if k not in priorities]
        if preferred: take(preferred,capacity*.8); take(others,capacity*.2)
        take(preferred+others,left)
        self.report=dict(self.stock); self.visited=day
        return result
    def knowledge(self,day):
        if self.report is None:return None
        age=max(0,day-self.visited); reliability=next((i for i,t in enumerate((7,15,30,60,90)) if age<=t),5)
        def label(k,v):
            ratio=v/(self.spec['stock'][k]*(5 if self.terrain in ('burned_plains','burned_forest') else 1)); return 0 if v<=0 else min(5,max(1,math.ceil(ratio*5)))
        return {'age':age,'reliability':reliability,'resources':{k:label(k,v) for k,v in self.report.items()},'danger':self.spec['danger'] if reliability<4 else None}
