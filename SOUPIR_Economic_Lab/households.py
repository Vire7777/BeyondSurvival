"""Paramètres expérimentaux de consommation; unités en jetons et jours."""
from dataclasses import dataclass,field
@dataclass
class Household:
    cash: float
    members: list
    ambition: float
    religion: float
    leisure: float
    zone: str='none'
    furniture: float=0.
    rent_debts: dict=field(default_factory=lambda: {"public":0.,"housing":0.})
    @property
    def arrears(self):return sum(self.rent_debts.values())
    debt: float=0.
    income: float=0.
    spending: dict=field(default_factory=dict)
    moves_up: int=0
    moves_down: int=0
    def pay(self,amount,account,accounts,category):
        amount=min(self.cash,max(0.,amount))
        self.cash-=amount;accounts[account]+=amount
        self.spending[category]=self.spending.get(category,0)+amount
        return amount

PRICES={'meal':1.5,'water':.4,'wash':.03,'rent_low':.35,'rent_high':.9,'clothing':8.,'furniture':16.,'care':2.,'leisure':2.,'donation':1.,'tool':10.,'culture':3.}
# Expérimental, pas des valeurs canoniques; loyer par résident/jour.
POLICIES={
'circulaire':dict(tax=.15, rent=1., water=.25, meal=1.5, aid=True, trade=True),
'sans_loyer':dict(tax=.15, rent=0., water=.25, meal=1.5, aid=True, trade=True),
'loyer_eleve':dict(tax=.15, rent=1.8, water=.25, meal=1.5, aid=True, trade=True),
'sans_impot':dict(tax=0.,rent=1.,water=.25,meal=1.5,aid=True,trade=True),
'prix_bastion':dict(tax=.15,rent=1.,water=.25,meal=1.,aid=True,trade=True),
'commerce_bloque':dict(tax=.15,rent=1.,water=.25,meal=1.5,aid=True,trade=False),
'sans_aide':dict(tax=.15,rent=1.,water=.25,meal=1.5,aid=False,trade=True),
'secheresse':dict(tax=.15,rent=1.,water=.25,meal=1.5,aid=True,trade=True),
}
# Variantes d'équilibrage, sans modification des grilles salariales.
POLICIES['progressif']=dict(tax=.15,progressive=True,rent=1.5,water=.4,meal=2.,aid=True,trade=True)
POLICIES['progressif_modere']=dict(tax=.15,progressive=True,rent=1.,water=.3,meal=1.5,aid=True,trade=True)
POLICIES['solidarite']=dict(tax=.15,progressive=True,rent=1.,water=.3,meal=1.5,aid=True,trade=True,solidarity=True)
