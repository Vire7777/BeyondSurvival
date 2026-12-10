"""Experimental integrated food/household/expedition slice; not full Godot parity."""
import csv, json, random, statistics as st
from pathlib import Path
from viability_v042 import ranks, FACTORS
from households import Household, PRICES
from careers import salary
from monetary_v044 import Boundary
from aspirations_v048 import generate, consume, rank_at
from collections import defaultdict
from supply_v047 import Supply
ROOT=Path(__file__).resolve().parents[1]
SPEC=json.loads((ROOT/'game/content/production.json').read_text())

def run(target, seed, days, contract=36, growth=0, mode="circular", trade=True, restricted=True, mafia_active=False, retail=True, active=False, audit=None):
    assert mode=="circular"
    rng=random.Random(seed); personality_rng=random.Random(seed+10000); n=50; adults=32
    people={i:generate(personality_rng) for i in range(adults)}; metrics=defaultdict(float); receipts=defaultdict(float)
    levels=[i for i,k in enumerate(ranks(adults)) for _ in range(k)]; rng.shuffle(levels)
    xp=[(0,10,25,50,90)[i] for i in levels]
    homes=[Household(40.,list(range(i,50,16)),rng.random(),0,0,zone='low') for i in range(16)]
    home={i:h for h in homes for i in h.members}
    accounts={'public':500.,'mafia':0.,'religion':0.,'escrow':0.}
    for h in homes:
        h.religion=rng.random()
        h.cash=sum(rng.randint(3,17) for _ in h.members)
    if mafia_active: accounts['public']-=30; accounts['mafia']=30
    boundary=Boundary(accounts)
    supply=Supply(boundary,retail)
    if retail:supply.seed(250)
    exports=loot=immigration=0.; sales=0
    initial=sum(accounts.values())+sum(h.cash for h in homes)
    for h in sorted(homes,key=lambda h:max([levels[i] for i in h.members if i<adults] or [0]),reverse=True):
        if sum(len(x.members) for x in homes if x.zone=='high')+len(h.members)<=12: h.zone='high'
    # Vital jobs first; random staffing is a proxy for job-specific knowledge.
    workers=list(range(adults)); rng.shuffle(workers)
    roles=['insectKeeper']*2+['cook']*3+['porter']*4+['clerk']*3
    jobs=dict(zip(workers,roles)); scouts=workers[len(roles):len(roles)+3]
    food=50.; meals=100.; water=200.; other=250.; pending=None
    shortage=water_short=unpaid=returns=failures=blocked=discarded=premium=denied=0; harvest=brood_total=0.; peak=300.; requested=0; food_aid=0.; water_aid=0.
    from industry_v048 import Industry
    industry=Industry()
    for day in range(1,days+1):
        opening=accounts.copy(); opening_house=sum(h.cash for h in homes); inflow0=sum(boundary.inflows.values()); outflow0=sum(boundary.outflows.values()); wage0=metrics["wages"]; gap0=metrics["consumption_gap"]
        spending0={k:sum(h.spending.get(k,0) for h in homes) for k in {k for h in homes for k in h.spending}}
        if active:
            industry.step(day, jobs, workers, scouts, supply, accounts, boundary, trade)
            other=industry.volume()
        if trade and growth and day%growth==0:
            h=min((h for h in homes if h.zone=='low'),key=lambda h:len(h.members)); h.members.append(n); home[n]=h; n+=1
            cash=rng.randint(3,17); h.cash+=cash; immigration+=cash; boundary.inflows["immigration"]=immigration
        before={id(h):sum(h.spending.values()) for h in homes}; cash_before={id(h):h.cash for h in homes}
        for h in homes: h.income*=.9
        if pending and pending[0]==day:
            _,qty=pending; food+=qty; harvest+=qty; returns+=1; failures+=int(qty==0)
            for i in scouts: home[i].cash+=contract/len(scouts); home[i].income+=.1*contract/len(scouts)
            accounts['escrow']-=contract; pending=None
            if trade and rng.random()<.2:
                found=rng.randint(5,25); boundary.enter('public',found,'loot'); loot+=found
        if pending is None:
            if accounts['public']>=contract+6:
                accounts['public']-=contract; accounts['escrow']+=contract; boundary.leave('public',6,'expedition_supplies') if trade else None
                if not trade:
                    accounts['public']-=6; home[scouts[0]].cash+=6
                # 10% failed trips, otherwise variable yield calibrated to target gross average.
                qty=0 if rng.random()<.1 else max(0,target-35)*3/.9*rng.uniform(.5,1.5)
                pending=(day+3,qty)
            else: blocked+=1
        for i,role in jobs.items():
            wage=salary(role,xp[i]); paid=min(wage,accounts['public']); accounts['public']-=paid
            metrics['wages']+=paid
            home[i].cash+=paid; home[i].income+=.1*paid; unpaid+=wage-paid; xp[i]+=int(paid==wage)
        def factor(i): return FACTORS[min(4,sum(xp[i]>=x for x in (10,25,50,90))) ]
        brood=SPEC['B09']['1']['capacity']*st.mean(factor(i) for i in workers[:2]); water+=SPEC['B07']['1']['capacity']*st.mean(factor(i) for i in workers[5:7]); water=min(2400,water)
        brood=min(brood,water*4); water-=brood/4; food+=brood; brood_total+=brood
        discarded+=max(0,food+other+supply.volume()-500); food=min(food,500-other-supply.volume()); peak=max(peak,food+other)
        batch=min(food*2,water*4,SPEC['B10']['1']['capacity']*st.mean(factor(i) for i in workers[2:5]),max(0,n*2+100-meals)); food-=batch/2; water-=batch/4; meals+=batch
        served=min(meals,n*2); meals-=served; shortage+=n*2-served
        drink=min(water,n*2); water-=drink; water_short+=n*2-drink
        earned={id(h):h.cash-cash_before[id(h)] for h in homes}
        slots=int(served*.15) # quality service prototype, no extra food mass
        for h in sorted(homes,key=lambda h:h.cash/len(h.members),reverse=True):
            m=len(h.members); due=served/n*m*.75; fpaid=h.pay(due,'public',accounts,'food'); food_aid+=due-fpaid; due=drink/n*m*.25; wpaid=h.pay(due,'public',accounts,'water'); water_aid+=due-wpaid
            rent=m*PRICES['rent_'+h.zone]; primary_paid=h.pay(rent, 'public',accounts,'rent'); h.primary_ok=primary_paid>=rent-1e-8
            h.pay(h.income*.15,'public',accounts,'tax')
            # donations handled after essential needs
        # Starting buildings offer no furniture, clothing, tools, bar or casino.
        # Premium meals use remaining service slots; gifts are local transfers.
        supply.restock(day,max(0,500-other-food),trade,mafia_active)
        offers={'premium':[slots,'public'],'donation':[len(homes),'religion']}
        offers.update(supply.offers())
        for h in homes:
            metrics['before']=before[id(h)]
            for i in h.members:
                if i in people: people[i].rank=rank_at(xp[i])
            primary_ok=(served>=n*2 and drink>=n*2 and h.primary_ok)
            consume(h,people,accounts,offers,personality_rng,earned[id(h)],primary_ok,metrics,jobs,home,supply,restricted)
            metrics['income']+=earned[id(h)]; metrics['spend']+=sum(h.spending.values())-before[id(h)]
        if trade and day%7==0:
            # Finite caravan demand, protect two days of food.
            qty=min(40,max(0,food-n*2)); food-=qty; boundary.enter('public',qty*2,'exports'); exports+=qty*2
        if trade and day%14==0 and other+supply.volume()+food<=495:
            if boundary.leave('public',10,'imports'): other+=5
        if trade and day%30==0:
            boundary.leave('public',20,'tribute')
        if mafia_active and day%7==0:
            boundary.import_wood(min(4,int(accounts['mafia']//2)))
            for h in homes:
                if h.cash>20 and rng.random()<.15: sales+=boundary.sell_wood(h,restricted)
            if accounts['public']>100 and rng.random()<.3: sales+=boundary.sell_wood('public',restricted)
        if day%7==0:
            for h in sorted(homes,key=lambda h:h.income/len(h.members),reverse=True):
                m=len(h.members); occupied=sum(len(x.members) for x in homes if x.zone=='high')
                if h.zone=='high' and h.income/m<2 and h.cash/m<10 and sum(len(x.members) for x in homes if x.zone=='low')+m<=50: h.zone='low'; h.moves_down+=1
                elif h.zone=='low' and any(i<adults and xp[i]>=50 for i in h.members) and h.income/m>3 and h.cash/m>25:
                    requested+=1
                    if occupied+m<=12: h.zone='high'; h.moves_up+=1
        if audit is not None:
            row=dict(day=day,seed=seed,trade=trade,active=active,public_start=opening["public"],public_end=accounts["public"],households_start=opening_house,households_end=sum(h.cash for h in homes),mafia=accounts["mafia"],religion=accounts["religion"],escrow=accounts["escrow"],wages=metrics["wages"]-wage0,external_in=sum(boundary.inflows.values())-inflow0,external_out=sum(boundary.outflows.values())-outflow0,gap=metrics["consumption_gap"]-gap0,buildings="/".join(industry.built))
            for k in {k for h in homes for k in h.spending}:row["spend_"+k]=sum(h.spending.get(k,0) for h in homes)-spending0.get(k,0)
            audit.append(row)
        assert abs(sum(accounts.values())+sum(h.cash for h in homes)-boundary.expected(initial))<1e-6
    return dict(active=active, buildings="/".join(industry.built), consumption_gap=metrics["consumption_gap"], target_met=metrics["target_met"]/max(1,metrics["target_days"]), retail=retail, retail_imports=boundary.outflows.get('retail_imports',0), smuggling_goods=boundary.outflows.get('smuggling_goods',0), retail_receipts=sum(v for k,v in supply.stats.items() if k.startswith('public_')), retail_levy=supply.stats['levy'], **{('supply_'+k):supply.stats[k] for k in ['unmet_tool','unmet_clothing','unmet_furniture','import_tool','import_clothing','import_furniture']}, abandoned=metrics['abandoned'],leader_opinion=round(st.mean(p.leader_opinion for p in people.values()),3),dreams=metrics["dreams"],dreams_unmet=metrics["dreams_unmet"],secondary_unmet=metrics["secondary_unmet"],spend_ratio=round(metrics["spend"]/max(1,metrics["income"]),3),wages=round(metrics["wages"],2),household_cash=round(sum(h.cash for h in homes),2),mode=mode,trade=trade,restricted=restricted,mafia_active=mafia_active,initial_money=round(initial,2),money=round(boundary.expected(initial),2),exports=round(exports,2),loot=loot,immigration=immigration,imports=boundary.outflows.get("imports",0),tribute=boundary.outflows.get("tribute",0),smuggling=boundary.outflows.get("smuggling",0),mint=boundary.inflows.get("mint",0),mafia_cash=round(accounts["mafia"],2),mafia_sales=sales,mafia_stock=boundary.stock,target=target,seed=seed,days=days,contract=contract,growth=growth,pop=n,brood=round(brood_total/days,2),expeditions=round(harvest/days,2),returns=returns,failures=failures,blocked=blocked,meal_shortage=round(shortage,2),water_shortage=round(water_short,2),unpaid=round(unpaid,2),treasury=round(accounts['public'],2),premium=premium,premium_denied=denied,upper=sum(len(h.members) for h in homes if h.zone=='high'),moves_up=sum(h.moves_up for h in homes),moves_down=sum(h.moves_down for h in homes),requests=requested,food_aid=round(food_aid,2),water_aid=round(water_aid,2),housing_overflow=max(0,sum(len(h.members) for h in homes if h.zone=='low')-50),discarded=round(discarded,2),peak=round(peak,2))

if __name__=='__main__':
    audit=[]
    rows=[run(60,s,d,trade=tr,active=a,audit=audit if d==30 else None) for s in range(10) for d in (30,50) for tr in (False,True) for a in (False,True)]
    for name,data in [('results_v048.csv',rows),('audit_v048.csv',audit)]:
        with Path(__file__).with_name(name).open('w',newline='') as f:
            w=csv.DictWriter(f,fieldnames=list(dict.fromkeys(k for r in data for k in r)));w.writeheader();w.writerows(data)
    print(len(rows),'runs')
