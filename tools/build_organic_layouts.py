"""Build small validated, semi-procedural city templates for the visual lab.
No runtime dependency. The game selects a template with its existing seeded RNG.
"""
from pathlib import Path
import random, json, heapq, collections
ROOT=Path(__file__).resolve().parents[1]
DIRS=((1,0),(-1,0),(0,1),(0,-1))
GATE=(10,20)
BASE=[(11,5),(5,8),(5,11),(14,6),(11,16),(13,10),(14,13),(9,12),(9,7)]
KINDS=['B01','B02','B02','B03','B04','B06','B08','B09','B10']
# Outer enclosure is deliberately stepped, not an exposed square tile board.
BOUNDS=[None,(6,14),(4,16),(3,17),(2,17),(2,18),(1,19),(1,19),(1,19),(1,19),(1,19),(1,19),(1,19),(1,19),(1,19),(2,18),(2,18),(3,18),(4,16),(6,14),(8,12)]
def footprint(p):
    return {(p[0]+x,p[1]+y) for x in range(2) for y in range(2)}
def entry(p):return (p[0]-1,p[1])
def neighbors(p):return ((p[0]+dx,p[1]+dy) for dx,dy in DIRS)
def make(seed):
    rng=random.Random(seed)
    bounds=[]
    for y,b in enumerate(BOUNDS):
        if b is None:bounds.append(None);continue
        # Small contour variations leave ample room for plots.
        l,r=b
        if 4<=y<=17:
            l=max(0,l+rng.choice([0,0,0,1]));r=min(20,r-rng.choice([0,0,0,1]))
        bounds.append((l,r))
    area={(x,y) for y,b in enumerate(bounds) if b for x in range(b[0],b[1]+1)}
    walls={p for p in area if any(q not in area for q in neighbors(p))}
    inside=area-walls
    if GATE not in walls or (10,19) not in inside: return None
    walls.remove(GATE)
    places=[]; used=set(); entries=set()
    def valid(p):
        f=footprint(p); e=entry(p)
        return f<=inside and e in inside and not f&used and not f&entries and e not in used and e not in entries and not f&{(10,19)}
    def place(p):
        places.append(p);used.update(footprint(p));entries.add(entry(p))
    for i,b in enumerate(BASE):
        # Preserve civic, industrial, residential and gate neighborhoods, but vary placements.
        options=[(b[0]+dx,b[1]+dy) for dx in [-1,0,1] for dy in [-1,0,1]]
        rng.shuffle(options)
        if i==4: options=[(11,16),(11,15),(12,16)]+options
        p=next((p for p in options if valid(p)),None)
        if p is None:return None
        place(p)
    # Seven unbuilt parcels, with no false buildings or obstructed access.
    candidates=[(x,y) for x,y in inside if 2<=x<=17 and 2<=y<=17]
    rng.shuffle(candidates)
    # Peripheral parcels leave public space near the central spine.
    candidates.sort(key=lambda p: -((p[0]-10)**2+(p[1]-10)**2)+rng.uniform(-12,12))
    for p in candidates:
        if valid(p):place(p)
        if len(places)==16:break
    if len(places)!=16:return None
    passable=(inside-used)|{GATE}
    roads={GATE,(10,19)}
    # Connect via shortest weighted grid paths; existing roads are cheaper.
    def connect(start):
        if start in roads:return True
        queue=[(0.0,start)];dist={start:0.0};prev={}
        target=None
        while queue:
            cost,p=heapq.heappop(queue)
            if cost>dist[p]+1e-8:continue
            if p in roads:target=p;break
            for q in neighbors(p):
                if q not in passable:continue
                # Deterministic gentle variation avoids a perfect street grid.
                step=1.0+((q[0]*23+q[1]*31+seed*7)%11)*.035
                nc=cost+step
                if nc<dist.get(q,1e9):dist[q]=nc;prev[q]=p;heapq.heappush(queue,(nc,q))
        if target is None:return False
        p=target;roads.add(p)
        while p!=start:p=prev[p];roads.add(p)
        return True
    # Build central thoroughfare and cross links where there is room.
    centers=[(10,10),(8,9),(12,12)]
    for p in centers:
        if p in passable:connect(p)
    order=list(entries); order.sort(key=lambda p:abs(p[0]-10)+abs(p[1]-10))
    for e in order:
        if not connect(e):return None
    # Add a few useful adjacent road cells near the central public area.
    for p in sorted(passable):
        if 7<=p[0]<=12 and 8<=p[1]<=12 and sum(q in roads for q in neighbors(p))>=2:
            if rng.random()<.58: roads.add(p)
    # Ensure useful alternative routes and avoid excessive detours: shortest paths between
    # every occupied entry can be at most 28 grid steps in this compact test town.
    def distances(start,allowed):
        d={start:0};q=collections.deque([start])
        while q:
            p=q.popleft()
            for k in neighbors(p):
                if k in allowed and k not in d:d[k]=d[p]+1;q.append(k)
        return d
    # Add short connectors, if necessary, through passable cells, with no footprint change.
    occ_entries=[entry(p) for p in places[:9]]
    for i,a in enumerate(occ_entries):
        for b in occ_entries[i+1:]:
            d=distances(a,roads)
            if d.get(b,999)>22:
                q=collections.deque([a]); prev={a:None}
                while q and b not in prev:
                    p=q.popleft()
                    for k in neighbors(p):
                        if k in passable and k not in prev:prev[k]=p;q.append(k)
                if b not in prev:return None
                p=b
                while p is not None:roads.add(p);p=prev[p]
    d=distances(GATE,roads)
    if not entries<=d.keys():return None
    if max(d[p] for p in entries)>35:return None
    if max(distances(a,roads).get(b,999) for a in occ_entries for b in occ_entries)>28:return None
    tiles=[['outside']*21 for _ in range(21)]
    for x,y in inside:tiles[y][x]='ground'
    for x,y in walls:tiles[y][x]='wall'
    for x,y in roads:tiles[y][x]='road'
    tiles[20][10]='gate'
    # Occupied footprint is written by GDScript generator, vacant parcels remain ground.
    return {'tiles':tiles,'occupied':[list(p) for p in places[:9]],'vacant':[list(p) for p in places[9:]],'gate':list(GATE)}
layouts=[]
for seed in range(1000):
    v=make(seed)
    if v and v not in layouts:layouts.append(v)
    if len(layouts)==12:break
assert len(layouts)==12,len(layouts)
out=ROOT/'game/content/organic_layouts.json'
out.write_text(json.dumps({'version':1,'kinds':KINDS,'layouts':layouts},separators=(',',':')),encoding='utf-8')
print('Built',len(layouts),'connected templates',out.stat().st_size,'bytes')
for y,row in enumerate(layouts[0]['tiles']):
    r=row[:]
    for i,p in enumerate(layouts[0]['occupied']+layouts[0]['vacant']):
        for x,yy in footprint(tuple(p)):
            if yy==y:r[x]=str(i%10) if i<9 else 'v'
    print(''.join({'outside':' ','wall':'#','road':'.','gate':'G','ground':' '}.get(s,s) for s in r))
