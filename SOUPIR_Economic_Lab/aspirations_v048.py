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
    faith: int=-1
    faith_strength: float=1.0
    beliefs: list=field(default_factory=list)
    religious_employer: int=-1
    def belief(self, faith):
        if not self.beliefs:
            self.beliefs=[self.faith_strength if i==self.faith else 0. for i in range(5)]
        return self.beliefs[faith] if 0<=faith<5 else 0.
    def change_belief(self, faith, delta):
        before=self.belief(faith)
        self.beliefs[faith]=max(0.,min(1.,before+delta))
    rank: int=0
    patience: int=5
    waiting: int=0
    leader_opinion: float=50.
    basic_meals: int=0
    premium_streak: int=0
    def record_meal(self, improved):
        if improved:
            self.premium_streak+=1
            if self.premium_streak>=3:self.basic_meals=0
        else:
            self.premium_streak=0; self.basic_meals+=1
            if self.basic_meals%3==0:self.leader_opinion=max(0,self.leader_opinion-.5)
    def choose(self,rng,offers=None,exclude=None):
        local=[k for k,v in (offers or {}).items() if v[0]>0]
        pool=local if rng.random()<LOCAL[self.rank] else list(PRICES)
        pool=[k for k in pool if k not in (exclude if isinstance(exclude,set) else {exclude})]
        self.dream=rng.choices(pool,weights=[1+sum(v*4 for t,v in self.traits.items() if TRAITS[t]==k) for k in pool])[0] if pool else ''
        self.waiting=0
        self.patience=0

LOCAL=(1.,.8,.7,.6,.4,.2)
def rank_at(xp): return sum(xp>=v for v in (10,25,45,70,100))

def generate(rng):
    traits={t:rng.uniform(.5,1.5) for t in rng.sample(list(TRAITS),rng.randint(2,4))}
    return Person(traits,'')

def donation_offer(faith, day, buildings, assembly=False, attending=None):
    if faith == 4: return [1, "root"]
    if 0 <= faith < 4 and attending is not None and faith in attending and (buildings.get("B%d" % (24+faith)) or ((assembly or buildings.get("B23")) and (day-1)%4 == faith)):
        return [1, "faith%d" % faith]
    return [0, "public"]

def consume(h,people,accounts,offers,rng,earned,primary_ok,metrics,workers,home=None,supply=None,restricted=True, eligible=None, reserve_cash=0, donation_context=None, attendance_by_person=None, staged=False, phase=None, worship_slots=None, retail_slots=None):
    """All urgent household needs precede discretionary purchases. No synthetic sales."""
    def price_for(item):
        if supply is not None and item in supply.stock and supply.stock[item]<1 and supply.black[item]>=1:return 2*PRICES[item]
        return PRICES[item]
    def context(p):
        if donation_context is None or attendance_by_person is None: return donation_context
        i=next((i for i in h.members if people.get(i) is p),None)
        return (*donation_context[:3],attendance_by_person.get(i,{}))
    def person_offers(p):
        if donation_context is None: return offers
        choices=[(p.belief(f),f) for f in range(5) if p.belief(f)>0 and donation_offer(f,*context(p))[0]]
        return dict(offers, donation=donation_offer(max(choices)[1] if choices else -1,*context(p)))
    def buy(p,item):
        price=price_for(item); offer=person_offers(p).get(item)
        if h.cash-reserve_cash+1e-8<price:return False
        if item=='casino' and accounts.get('mafia',0)<price:return False
        if item=='donation' and offer and offer[1].startswith('faith') and worship_slots is not None and worship_slots.get(int(offer[1][5:]),0)<=0:return False
        if supply is not None and item in supply.stock:
            if not supply.buy(h,item,restricted,retail_slots):return False
            offers[item][0]=supply.stock[item]+supply.black[item]
        elif item=='gift':
            recipients=[x for x in home.values() if x is not h] if home else []
            if not recipients or h.cash<price:return False
            recipient=min(recipients,key=lambda x:x.cash);h.cash-=price;recipient.cash+=price
            h.spending[item]=h.spending.get(item,0)+price
        else:
            if not offer or offer[0]<=0 or h.cash<price:return False
            h.pay(price,offer[1],accounts,item);offer[0]-=1
        if item=="donation" and offer[1].startswith("faith") and donation_context is not None and len(context(p))>3:
            faith=int(offer[1][5:]); hours=context(p)[3][faith]
            if worship_slots is not None: worship_slots[faith]-=1
            p.change_belief(faith,.02*(.6,.8,1.,1.2,1.5)[sum(hours>=v for v in (80,200,360,560))])
        if item=='casino' and rng.random()<.475:
            accounts['mafia']-=2*price; h.cash+=2*price
        p.possessions[item]=p.possessions.get(item,0)+1
        if item in ('tool','clothing','furniture'):setattr(p,item,{'tool':60,'clothing':90,'furniture':180}[item])
        if item=='reserve':p.reserve+=1
        if item=='premium' and p.rank>=3:p.record_meal(True)
        return True
    members=[(i,people[i]) for i in h.members if i in people]
    if eligible is not None:
        members=[(i,p) for i,p in members if i in eligible]
    if staged:
        # Execute previously selected goals before the next bedtime evaluation.
        for _,p in members if phase != "bedtime" else []:
            for item in ('tool','clothing','furniture'):
                if getattr(p,item)<=0 and not buy(p,item): metrics['secondary_unmet']+=1
            if p.dream and buy(p,p.dream):
                p.completed+=1; metrics['dreams']+=1; p.dream=''
        for i,p in members if phase != "attempt" else []:
            p.clothing-=1; p.furniture-=1
            if i in workers: p.tool-=1
            if not primary_ok: p.leader_opinion=max(0,p.leader_opinion-.1)
            if not p.dream: p.choose(rng,person_offers(p))
        return
    urgent=[]
    for i,p in members:
        p.clothing-=1;p.furniture-=1
        if i in workers:p.tool-=1
        for item in ('tool','clothing','furniture'):
            if getattr(p,item)<=0:urgent.append((p,item))
    if not primary_ok:
        for _,p in members: p.leader_opinion=max(0,p.leader_opinion-.1)
    for p,item in urgent:
        if not buy(p,item):metrics['secondary_unmet']+=1
    for _,p in members:
        failed=set()
        while True:
            if not p.dream:p.choose(rng,person_offers(p),exclude=failed)
            if not p.dream:
                p.leader_opinion=max(0,p.leader_opinion-.5);metrics['abandoned']+=1;break
            item=p.dream
            available=person_offers(p).get(item,[0])[0]>=1
            if item=='gift':available=bool(home and any(x is not h for x in home.values()))
            if available and h.cash-reserve_cash+1e-8<price_for(item):break
            if available and buy(p,item):
                p.completed+=1;metrics['dreams']+=1;p.choose(rng,person_offers(p))
                failed.clear();continue
            failed.add(item);metrics['dreams_unmet']+=1;p.dream=''
            if len(failed)>=3:
                p.leader_opinion=max(0,p.leader_opinion-.5);metrics['abandoned']+=1;break
