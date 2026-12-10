"""Finite regional contracts; payment escrow is local money, not a fee."""
import random
from outcomes_v049n import resolve, RULES
from region_v049 import Cell, CAT

class Region:
    def __init__(self, seed, radius=8):
        rng=random.Random(seed); self.cells={}; self.pending=None; self.last_report=None; self.experience={}; self.health={}; self.dead=set(); self.rng=random.Random(seed+901)
        normal=[k for k,v in CAT.items() if v['kind']=='normal']; special=[k for k,v in CAT.items() if v['kind']=='special']
        for q in range(-radius,radius+1):
            for r in range(-radius,radius+1):
                if 0<self.distance((q,r))<=radius:
                    self.cells[q,r]=Cell(rng.choice(special if rng.random()<.12 else normal))
    @staticmethod
    def distance(pos):
        q,r=pos; return max(abs(q),abs(r),abs(q+r))
    def recover(self,busy=()):
        for i in self.health:
            if i not in self.dead and i not in busy:
                self.health[i]=min(100,self.health[i]+RULES.get('recovery_per_day',1))
    def launch(self, pos, mission, day, team, budget, accounts, priorities=(), quote=None):
        if self.pending or pos not in self.cells or not 1<=len(team)<=6 or len(set(team))!=len(team) or any(i in self.dead or self.health.get(i,100)<60 for i in team) or budget<0 or accounts['public']<budget:return False
        c=self.cells[pos]
        if mission not in ('scout','harvest','dig') or (mission!='scout' and (c.report is None or mission!=('dig' if c.spec['kind']=='special' else 'harvest'))):return False
        accounts['public']-=budget; accounts['escrow']+=budget
        duration=max(1,(self.distance(pos)*6+ {'scout':4,'harvest':8,'dig':12}[mission]+23)//24)
        self.pending=(day+duration,pos,mission,tuple(team),budget,tuple(priorities),quote);return True
    def advance(self,day,accounts,home):
        for c in self.cells.values():c.regenerate()
        if not self.pending or day<self.pending[0]:return None
        _,pos,mission,team,budget,priorities,quote=self.pending
        c=self.cells[pos]
        outcome,fill,survivors,injured=resolve(self.rng,quote['chance'],c.spec['danger'],team) if quote else ('success',.75,list(team),[])
        goods=c.visit(mission,day,20*len(survivors)*fill,priorities) if survivors else {}
        paid=0
        for j,i in enumerate(team):
            if i not in survivors: self.dead.add(i); continue
            pay=quote['rates'][j] if quote else budget/len(team)
            h=home[i];h.cash+=pay;h.income+=.1*pay;paid+=pay
            self.experience[i]=min(800,self.experience.get(i,0)+RULES['experience_hours'][mission])
            if i in injured:self.health[i]=max(1,self.health.get(i,100)-25)
        accounts['escrow']-=budget;accounts['public']+=budget-paid;self.pending=None
        self.last_report=dict(outcome=outcome, survivors=survivors, injured=injured, dead=[i for i in team if i not in survivors],paid=paid,goods=goods.copy())
        return goods
    def choose(self, priorities):
        known=[(p,c) for p,c in self.cells.items() if c.report is not None and any(c.report.get(k,0)>0 for k in priorities)]
        if known:
            p,c=max(known,key=lambda x:sum(x[1].report.get(k,0) for k in priorities)/(1+self.distance(x[0])))
            return p,'dig' if c.spec['kind']=='special' else 'harvest'
        unknown=[p for p,c in self.cells.items() if c.report is None]
        if unknown:return min(unknown,key=self.distance),'scout'
        return min(self.cells,key=lambda p:self.cells[p].visited),'scout'
