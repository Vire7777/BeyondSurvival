"""Experimental material-only construction and local production; no construction fee."""
class Industry:
    COST={'B12':{'wood':25,'metal':30,'stone':35},'B11':{'wood':25,'metal':10,'stone':10}}
    def __init__(self):
        self.stock={'wood':75.,'metal':65.,'stone':60.,'fuel':50.};self.built=[]
    def volume(self):return sum(self.stock.values())
    def build(self,bid):
        if bid in self.built or any(self.stock[k]<v for k,v in self.COST[bid].items()):return False
        for k,v in self.COST[bid].items():self.stock[k]-=v
        self.built.append(bid);return True
    def step(self,day,jobs,workers,scouts,supply,accounts,boundary,trade):
        for bid,role,when in [('B12','blacksmith',1),('B11','caretaker',8)]:
            free=[i for i in workers if i not in jobs and i not in scouts]
            if day>=when and len(free)>=2 and self.build(bid):
                for i in free[:2]:jobs[i]=role
        if 'B12' in self.built:
            qty=min(4,max(0,8-supply.stock['tool']),int(self.stock['metal']//2),int(self.stock['fuel']//.5))
            self.stock['metal']-=qty*2;self.stock['fuel']-=qty*.5;supply.stock['tool']+=qty
        if 'B11' in self.built and day%2==0 and supply.stock['clothing']<8:supply.stock['clothing']+=1
