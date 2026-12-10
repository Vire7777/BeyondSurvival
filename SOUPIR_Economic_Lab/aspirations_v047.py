"""Experimental individual aspirations, pooled household cash, finite offers."""
from dataclasses import dataclass, field
TRAITS={'luxueux':'furniture','alcoolique':'bar','peureux':'reserve','travailleur':'tool','joueur':'casino','econome':'furniture','depensier':'leisure','gourmand':'premium','ambitieux':'furniture','croyant':'donation','collectionneur':'relic','cultive':'culture','aventurier':'tool','prudent':'tool','coquet':'clothing','casanier':'furniture','sociable':'bar','genereux':'gift','hedoniste':'leisure','studieux':'culture'}
PRICES={'furniture':16,'bar':2,'reserve':1,'tool':10,'casino':3,'leisure':2,'premium':1.75,'donation':1,'relic':30,'culture':3,'clothing':8,'gift':2,'care':2}
@dataclass
class Person:
    traits: dict
    dream: str
    tool: int=60
    clothing: int=90
    furniture: int=180
    reserve: int=0
    completed: int=0
    possessions: dict=field(default_factory=dict)
    rank: int=0
    patience: int=5
    waiting: int=0
    leader_opinion: float=50.
    def choose(self,rng,offers=None,exclude=None):
        local=[k for k,v in (offers or {}).items() if v[0]>0]
        pool=local if rng.random()<LOCAL[self.rank] else list(PRICES)
        pool=[k for k in pool if k!=exclude]
        self.dream=rng.choices(pool,weights=[1+sum(v*4 for t,v in self.traits.items() if TRAITS[t]==k) for k in pool])[0] if pool else ''
        self.waiting=0
        self.patience=rng.randint(3,7)

LOCAL=(1.,.8,.7,.6,.4,.2)
def rank_at(xp): return sum(xp>=v for v in (10,25,45,70,100))

def generate(rng):
    traits={t:rng.uniform(.5,1.5) for t in rng.sample(list(TRAITS),rng.randint(2,4))}
    return Person(traits,'')

def consume(h,people,accounts,offers,rng,earned,primary_ok,metrics,workers,home=None,supply=None,restricted=True):
    """All urgent household needs precede discretionary purchases. No synthetic sales."""
    def buy(p,item):
        price=PRICES[item]; offer=offers.get(item)
        if supply is not None and item in supply.stock:
            if not supply.buy(h,item,restricted):return False
            offers[item][0]=supply.stock[item]+supply.black[item]
        elif item=='gift':
            recipients=[x for x in home.values() if x is not h] if home else []
            if not recipients or h.cash<price:return False
            recipient=min(recipients,key=lambda x:x.cash);h.cash-=price;recipient.cash+=price
            h.spending[item]=h.spending.get(item,0)+price
        else:
            if not offer or offer[0]<=0 or h.cash<price:return False
            h.pay(price,offer[1],accounts,item);offer[0]-=1
        p.possessions[item]=p.possessions.get(item,0)+1
        if item in ('tool','clothing','furniture'):setattr(p,item,{'tool':60,'clothing':90,'furniture':180}[item])
        if item=='reserve':p.reserve+=1
        return True
    members=[(i,people[i]) for i in h.members if i in people]
    urgent=[]
    for i,p in members:
        p.clothing-=1;p.furniture-=1
        if i in workers:p.tool-=1
        for item in ('tool','clothing','furniture'):
            if getattr(p,item)<=0:urgent.append((p,item))
    if not primary_ok:return
    blocked=False
    for p,item in urgent:
        if not buy(p,item):metrics['secondary_unmet']+=1;blocked=True
    if blocked:return
    for _,p in members:
        if not p.dream:p.choose(rng,offers)
        if not p.dream:continue
        if buy(p,p.dream):
            p.completed+=1;metrics['dreams']+=1;p.choose(rng,offers)
        elif h.cash>=PRICES[p.dream]:
            p.waiting+=1;metrics['dreams_unmet']+=1
            if p.waiting>=p.patience:
                p.leader_opinion=max(0,p.leader_opinion-.5)
                metrics['abandoned']+=1;p.choose(rng,offers,exclude=p.dream)
        else:p.waiting=0
    # Routine trait-led purchases only up to the daily target; dream purchases can use savings.
    spent=sum(h.spending.values())-metrics.get('before',0)
    for _,p in members:
        if spent>=.7*earned:break
        item=TRAITS[max(p.traits,key=p.traits.get)]
        if item=='reserve' and p.reserve>=3:continue
        if item in ('tool','clothing','furniture','relic'):continue
        if buy(p,item):spent+=PRICES[item]
