MAFIA=('B28','B30','B31','B43','B45')
POLICY={'ban':(0,0),'hard':(.25,.30),'tolerant':(.65,.10),'cooperative':(.95,.15),'complicit':(1,.05)}
def eligible(bid,levels):
 return bid!='B45' or levels.get(bid,0)>0 or sum(levels.get(x,0)>0 for x in MAFIA[:4])>=3
def ceiling(levels):
 return min(80,5+sum((3,7,12)[l-1] if b!='B45' else (5,10,15)[l-1] for b,l in levels.items() if b in MAFIA and l))
def drift(value,target):return max(0,value+max(-.35,min(.35,(target-value)*.035)))
