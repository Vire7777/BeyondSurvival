"""Finite retail inventory, paid imports and stock-backed household purchases."""
from collections import defaultdict
from aspirations_v046 import PRICES
GOODS={'tool':(5,3,10),'clothing':(4,2,8),'furniture':(8,5,16),'relic':(15,10,30)}
class Supply:
 def __init__(self,boundary,enabled=True):
  self.b=boundary; self.stock={k:0 for k in GOODS}; self.black={k:0 for k in GOODS}; self.enabled=enabled; self.stats=defaultdict(float)
 def volume(self): return sum(self.stock.values())+sum(self.black.values())
 def seed(self,capacity):
  for k,n in [('tool',12),('clothing',16),('furniture',6)]:
   self.stock[k]=min(n,max(0,int(capacity-self.volume())))
 def restock(self,day,capacity,trade,mafia):
  if not self.enabled or day%7:return
  for k,(cost,blackcost,price) in GOODS.items():
   for account,stock,c,limit in [('public',self.stock,cost,8),('mafia',self.black,blackcost,3)]:
    if (account=='mafia' and not mafia) or (account=='public' and not trade):continue
    n=max(0,min(limit-stock[k],int(capacity-self.volume()),int(max(0,self.b.accounts[account]-30)//c)))
    if n and self.b.leave(account,n*c,'retail_imports' if account=='public' else 'smuggling_goods'):
     stock[k]+=n;self.stats['import_'+k]+=n
 def offers(self):
  return {k:[self.stock[k]+self.black[k],'public'] for k in GOODS}
 def buy(self,h,k,restricted,slots=None):
  cost,bc,price=GOODS[k]; a=self.b.accounts
  if self.stock[k]>=1 and h.cash>=price and (slots is None or slots.get('public',0)>0):
   h.pay(price,'public',a,k);self.stock[k]-=1;self.stats['public_'+k]+=price
   if slots is not None: slots['public']-=1
   return True
  if self.black[k]>=1 and h.cash>=2*price and (slots is None or (self.stock[k]<1 and slots.get('mafia',0)>0)):
   levy=(2*price-bc)/2 if restricted else 0
   h.pay(2*price,'mafia',a,k);a['mafia']-=levy;a['public']+=levy;self.black[k]-=1;self.stats['levy']+=levy;self.stats['black_'+k]+=2*price
   if slots is not None: slots['mafia']-=1
   return True
  self.stats['unmet_'+k]+=1;return False
