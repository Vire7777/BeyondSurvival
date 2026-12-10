"""Experimental integrated food/household/expedition slice; not full Godot parity."""
import csv, json, random, statistics as st
from pathlib import Path
from viability_v042 import ranks, FACTORS
from households import Household, PRICES
from careers import salary
ROOT=Path(__file__).resolve().parents[1]
SPEC=json.loads((ROOT/'game/content/production.json').read_text())

def run(target, seed, days, contract=36, growth=0):
    rng=random.Random(seed); n=50; adults=32
    levels=[i for i,k in enumerate(ranks(adults)) for _ in range(k)]; rng.shuffle(levels)
    xp=[(0,10,25,50,90)[i] for i in levels]
    homes=[Household(40.,list(range(i,50,16)),rng.random(),0,0,zone='low') for i in range(16)]
    home={i:h for h in homes for i in h.members}
    accounts={'public':750.,'housing':0.,'external':0.,'market':0.,'escrow':0.}
    initial=sum(accounts.values())+sum(h.cash for h in homes)
    for h in sorted(homes,key=lambda h:max([levels[i] for i in h.members if i<adults] or [0]),reverse=True):
        if sum(len(x.members) for x in homes if x.zone=='high')+len(h.members)<=12: h.zone='high'
    # Vital jobs first; random staffing is a proxy for job-specific knowledge.
    workers=list(range(adults)); rng.shuffle(workers)
    roles=['insectKeeper']*2+['cook']*3+['porter']*4+['clerk']*3
    jobs=dict(zip(workers,roles)); scouts=workers[len(roles):len(roles)+3]
    food=50.; meals=100.; water=200.; other=250.; pending=None
    shortage=water_short=unpaid=returns=failures=blocked=discarded=premium=denied=0; harvest=brood_total=0.; peak=300.; requested=0; food_aid=0.; water_aid=0.
    for day in range(1,days+1):
        if growth and day%growth==0:
            h=min((h for h in homes if h.zone=='low'),key=lambda h:len(h.members)); h.members.append(n); home[n]=h; n+=1
        for h in homes: h.income*=.9
        if pending and pending[0]==day:
            _,qty=pending; food+=qty; harvest+=qty; returns+=1; failures+=int(qty==0)
            for i in scouts: home[i].cash+=contract/len(scouts); home[i].income+=.1*contract/len(scouts)
            accounts['escrow']-=contract; pending=None
        if pending is None:
            if accounts['public']>=contract+6:
                accounts['public']-=contract+6; accounts['escrow']+=contract; accounts['external']+=6
                # 10% failed trips, otherwise variable yield calibrated to target gross average.
                qty=0 if rng.random()<.1 else max(0,target-35)*3/.9*rng.uniform(.5,1.5)
                pending=(day+3,qty)
            else: blocked+=1
        for i,role in jobs.items():
            wage=salary(role,xp[i]); paid=min(wage,accounts['public']); accounts['public']-=paid; home[i].cash+=paid; home[i].income+=.1*paid; unpaid+=wage-paid; xp[i]+=int(paid==wage)
        def factor(i): return FACTORS[min(4,sum(xp[i]>=x for x in (10,25,50,90))) ]
        brood=SPEC['B09']['1']['capacity']*st.mean(factor(i) for i in workers[:2]); water+=SPEC['B07']['1']['capacity']*st.mean(factor(i) for i in workers[5:7]); water=min(2400,water)
        brood=min(brood,water*4); water-=brood/4; food+=brood; brood_total+=brood
        discarded+=max(0,food+other-500); food=min(food,500-other); peak=max(peak,food+other)
        batch=min(food*2,water*4,SPEC['B10']['1']['capacity']*st.mean(factor(i) for i in workers[2:5]),max(0,n*2+100-meals)); food-=batch/2; water-=batch/4; meals+=batch
        served=min(meals,n*2); meals-=served; shortage+=n*2-served
        drink=min(water,n*2); water-=drink; water_short+=n*2-drink
        slots=int(served*.15) # quality service prototype, no extra food mass
        for h in sorted(homes,key=lambda h:h.cash/len(h.members),reverse=True):
            m=len(h.members); due=served/n*m*.75; food_aid+=due-h.pay(due,'public',accounts,'food'); due=drink/n*m*.25; water_aid+=due-h.pay(due,'public',accounts,'water')
            h.pay(m*PRICES['rent_'+h.zone], 'housing' if h.zone=='high' else 'public',accounts,'rent')
            if h.income/m>3 and h.cash/m>10 and h.ambition>.4:
                q=min(m,slots,int(h.cash)); h.pay(q,'market',accounts,'premium_meal'); slots-=q; premium+=q; denied+=m-q
        if day%7==0:
            for h in sorted(homes,key=lambda h:h.income/len(h.members),reverse=True):
                m=len(h.members); occupied=sum(len(x.members) for x in homes if x.zone=='high')
                if h.zone=='high' and h.income/m<2 and h.cash/m<10 and sum(len(x.members) for x in homes if x.zone=='low')+m<=50: h.zone='low'; h.moves_down+=1
                elif h.zone=='low' and h.income/m>3 and h.cash/m>25 and h.ambition>.5:
                    requested+=1
                    if occupied+m<=12: h.zone='high'; h.moves_up+=1
        assert abs(sum(accounts.values())+sum(h.cash for h in homes)-initial)<1e-6
    return dict(target=target,seed=seed,days=days,contract=contract,growth=growth,pop=n,brood=round(brood_total/days,2),expeditions=round(harvest/days,2),returns=returns,failures=failures,blocked=blocked,meal_shortage=round(shortage,2),water_shortage=round(water_short,2),unpaid=round(unpaid,2),treasury=round(accounts['public'],2),premium=premium,premium_denied=denied,upper=sum(len(h.members) for h in homes if h.zone=='high'),moves_up=sum(h.moves_up for h in homes),moves_down=sum(h.moves_down for h in homes),requests=requested,food_aid=round(food_aid,2),water_aid=round(water_aid,2),housing_overflow=max(0,sum(len(h.members) for h in homes if h.zone=='low')-50),discarded=round(discarded,2),peak=round(peak,2))

if __name__=='__main__':
    rows=[run(t,s,d,c,g) for t in (40,60,80) for s in range(10) for d in (50,180,365) for c in (24,36,48) for g in (0,10)]
    with Path(__file__).with_name('results_v043.csv').open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
    for t in (40,60,80):
        a=[r for r in rows if r['target']==t and r['days']==50 and r['contract']==36 and not r['growth']]
        print(t,{k:round(st.mean(r[k] for r in a),1) for k in ('brood','expeditions','meal_shortage','unpaid','blocked','treasury','premium','moves_up')})
    print(len(rows),'runs')
