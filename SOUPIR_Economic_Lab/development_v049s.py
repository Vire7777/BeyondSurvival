"""Material-only development policy. Experimental costs and furniture recipe."""
COST={'B36':(25,10,15), 'B02':(25,0,15),'B03':(35,10,20),'B06':(15,5,10),'B07':(15,15,15),'B09':(20,10,10),'B10':(20,10,15),'B11':(25,10,10),'B12':(25,30,35),'B13':(20,10,10),'B14':(20,10,10),'B15':(25,25,20),'B17':(20,10,15),'B18':(20,15,15),'B32':(20,5,10),'B34':(20,5,10),'B08':(30,10,15)}
ROLES={'B36':'vendor','B06':'porter','B07':'porter','B09':'insectKeeper','B10':'cook','B11':'caretaker','B12':'blacksmith','B13':'rondeCutter','B14':'myceliumWorker','B15':'mechanic','B17':'medic','B18':'pharmacist','B32':'artist','B34':'teacher','B08':'storekeeper'}
def cost(bid,level=1):return {k:v*level for k,v in zip(('wood','metal','stone'),COST[bid])}
def candidates(spec,levels,needs):
 for bid,score in sorted(needs.items(),key=lambda x:-x[1]):
  if score<=0:continue
  options=[(None,1)]+[(i,l+1) for i,l in enumerate(levels.get(bid,[])) if l<3]
  def efficiency(opt):
   i,l=opt; old=spec[bid][str(l-1)]['capacity'] if i is not None else 0
   return (spec[bid][str(l)]['capacity']-old)/max(1,sum(cost(bid,l).values()))
  for i,l in sorted(options,key=efficiency,reverse=True):yield bid,i,l,cost(bid,l)
def manufacture(stock,supply,product,amount,inputs,space):
 qty=min(amount,space,*(stock.get(k,0)/v for k,v in inputs.items())) if inputs else min(amount,space)
 qty=max(0,qty)
 for k,v in inputs.items():stock[k]-=qty*v
 supply.stock[product]+=qty
 return qty
