"""Experimental integrated food/household/expedition slice; not full Godot parity."""
import csv, json, random, statistics as st
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path
from viability_v042 import ranks, FACTORS
from households import Household, PRICES
from careers import salary, grade
from skills_v051 import initial as initial_skills, history, match, recruit_unemployed, xp as skill_xp
from monetary_v044 import Boundary
from aspirations_v048 import generate, consume, rank_at
from collections import defaultdict
from supply_v047 import Supply
from expeditions_v049b import Region
from contracts_v049f import quote, recommend
from storage_v049q import BASE, DEFAULT, ALIASES, room, choose
from development_v049s import COST, ROLES, candidates, manufacture
from development_v049t import prioritized
from trade_v053p import material_orders, commercial_need
ROOT=Path(__file__).resolve().parents[1]
SPEC=json.loads((ROOT/'game/content/production.json').read_text())

INITIAL_ADULTS=40
INITIAL_CHILDREN=10
INITIAL_POPULATION=INITIAL_ADULTS+INITIAL_CHILDREN

def shift_start(i, jobs, building_staff, people):
    faith=people[i].religious_employer
    if jobs[i]!='clerk' or faith not in range(4): return 9
    peers=sorted(j for j in jobs if building_staff[j]==building_staff[i] and people[j].religious_employer==faith)
    return ((faith+peers.index(i))%3)*8

def free_hour(hour, start, bedtime, employed):
    return not (employed and start<=hour<start+8) and (hour-bedtime)%24>=7

def worship_gain(hours):
    return .02*FACTORS[sum(hours>=threshold for threshold in (80,200,360,560))]

def hourly_yield(nominal, staff, hours, condition=100):
    rank=sum(hours>=threshold for threshold in (80,200,360,560))
    return nominal/max(1,staff)/8*FACTORS[rank]*max(0,min(1,condition/75))

def ordinary_mafia_visit(person, household, accounts, offers, rng, metrics):
    """One ordinary visit, sharing the same hourly slots as aspirations."""
    candidates=[]
    for item,trait,rate,price in (('casino','joueur',.25,1),('bar','alcoolique',.4,2),('brothel','hedoniste',.12,8)):
        propensity=min(1.,person.traits.get(trait,0)/1.5)
        if offers.get(item,[0])[0]>0 and household.cash>=price and rng.random()<propensity*rate:
            candidates.append(item)
    if not candidates:return False
    item=rng.choice(candidates)
    if item=='casino':
        risk=min(1.,person.traits.get('aventurier',.5)/1.5)
        played=0
        for _ in range(rng.randint(1,4)):
            stake=min(household.cash,max(1.,int(household.cash*risk*25)/100))
            if stake<1 or accounts['mafia']<stake:break
            household.pay(stake,'mafia',accounts,'casino')
            if rng.random()<.475:
                accounts['mafia']-=2*stake; household.cash+=2*stake
            played+=1
        if not played:return False
        metrics['casino_rounds']+=played
    else:
        household.pay(2 if item=='bar' else 8,'mafia',accounts,item)
    offers[item][0]-=1
    metrics[item+'_visits']+=1
    return True

def payroll_tax(paid):
    """15% of actual regular wages, rounded to the cent as in Godot."""
    return float((Decimal(str(paid))*Decimal('0.15')).quantize(Decimal('0.01'), rounding=ROUND_HALF_UP))

ESSENTIAL_BUILDINGS = frozenset(('B06','B07','B09','B10','B11','B14','B15','B17','B29','B39'))

def payroll_owner(bid):
    if bid in ('B28','B30','B31','B43','B45'): return 'mafia'
    if bid in ('B24','B25','B26','B27'): return 'faith'+str(int(bid[1:])-24)
    return 'assembly' if bid == 'B23' else 'public'

def religious_eligible(person, bid):
    owner=payroll_owner(bid)
    return (any(person.belief(f)>=.2 for f in range(4)) if owner=='assembly' else person.belief(int(owner[5:]))>=.2 if owner.startswith('faith') else True)

def religious_score(person, faith, hours):
    return .5*person.belief(faith)+.5*min(800,hours)/800

def assembly_vacancies(capacity, affiliations):
    """Equal reserved positions; no substitution between public faiths."""
    return [faith for faith in range(4) for _ in range(max(0, capacity//4-affiliations.count(faith)))][:max(0,capacity-len(affiliations))]

def faith_loss(person, faith, due, paid):
    if due <= 0 or paid >= due: return False
    person.change_belief(faith,-.2*(1-paid/due))
    return person.religious_employer==faith and person.belief(faith)<.2-1e-9

def settle_payroll(accounts, assigned, eligible, shortfalls=None):
    # assigned: (citizen, building, wage); reserve includes absent assigned staff.
    reserve = 3*sum(due for _,bid,due in assigned if bid in ESSENTIAL_BUILDINGS)
    for i,bid,due in sorted(assigned,key=lambda x:x[1] not in ESSENTIAL_BUILDINGS):
        if i not in eligible: continue
        owner=payroll_owner(bid)
        paid=0
        if owner=='assembly':
            cents=round(due*100)
            for faith in range(4):
                account=f'faith{faith}'
                share=(cents//4+int(faith<cents%4))/100
                part=min(share,accounts[account]); accounts[account]-=part; paid+=part
                if shortfalls is not None and part<share: shortfalls.append((i,faith,share,part))
        elif owner!='public' or bid in ESSENTIAL_BUILDINGS or accounts[owner]>=due+reserve:
            paid=min(due,accounts[owner]); accounts[owner]-=paid
        if shortfalls is not None and owner.startswith("faith") and paid<due: shortfalls.append((i,int(owner[5:]),due,paid))
        yield i,owner,due,paid

def eligible_workers(workers, jobs, scouts, busy=()):
    return [i for i in workers if i not in busy and (i in scouts or i not in jobs)]

def run(target, seed, days, contract=36, growth=0, mode="circular", trade=True, restricted=True, mafia_active=False, retail=True, active=False, audit=None, trading_post=False, assembly=False, bank=False, initial_adults=INITIAL_ADULTS, initial_children=INITIAL_CHILDREN, opening_limits=None, initial_details=None):
    assert mode=="circular" and trade
    initial_population=initial_adults+initial_children
    region=Region(seed)
    rng=random.Random(seed); personality_rng=random.Random(seed+10000); n=initial_population; next_id=n; adults=initial_adults
    people={i:generate(personality_rng) for i in range(initial_population)}; metrics=defaultdict(float); receipts=defaultdict(float)
    faith_rng=random.Random(seed+53000)
    for i in range(adults): people[i].faith=faith_rng.randint(-1,4)
    skills,levels=initial_skills(random.Random(seed+51000),adults)
    skill_rng=random.Random(seed+52000)
    homes=[Household(40.,[i],rng.random(),0,0,zone='low') for i in range(initial_population)]
    family={i:(i//2 if i<adults else i-adults) for i in range(initial_population)}
    home={i:h for h in homes for i in h.members}
    accounts={'public':1000.,'mafia':0.,'religion':0.,'escrow':0.,'root':0.,'bank':0.,**{'faith'+str(i):0. for i in range(4)}}
    for h in homes:
        h.religion=rng.random()
        h.cash=sum(rng.randint(3,17) for _ in h.members)
    if mafia_active: accounts['public']-=30; accounts['mafia']=30
    if bank: accounts['public']-=100; accounts['bank']=100
    debts={}; deprivation={}; hunger={}; thirst={}; levels_b={k:[1] for k in ('B06','B07','B09','B10')}; housing=SPEC['B02']['1']['capacity']; upper_capacity=12; levels_b.update({'B02':[1],'B03':[1]}); building_staff={}
    boundary=Boundary(accounts)
    supply=Supply(boundary,retail)
    if retail:supply.seed(250)
    exports=loot=immigration=0.; sales=0
    initial=sum(accounts.values())+sum(h.cash for h in homes)
    for h in sorted(homes,key=lambda h:max([levels[i] for i in h.members if i<adults] or [0]),reverse=True):
        if sum(len(x.members) for x in homes if x.zone=='high')+len(h.members)<=12: h.zone='high'
    # Vital jobs first; random staffing is a proxy for job-specific knowledge.
    workers=list(range(adults)); rng.shuffle(workers)
    opening={'B09':8,'B10':6,'B06':5,'B07':5,'B01':5,'B20':5}
    if opening_limits: opening.update(opening_limits)
    open_posts=opening.copy()
    levels_b.update({'B01':[1],'B20':[1]})
    role_by_building={**ROLES,'B01':'clerk','B23':'clerk','B36':'vendor','B28':'smuggler'}
    for enabled,bid in ((trading_post,'B36'),(mafia_active,'B28')):
        if enabled:
            levels_b[bid]=[1]; opening[bid]=SPEC[bid]['1']['staff']; open_posts[bid]=opening[bid]
    if assembly:
        levels_b['B23']=[1]
        opening['B23']=SPEC['B23']['1']['staff']
        open_posts['B23']=opening['B23']
    assignments=[(b,role_by_building[b]) for b,count in opening.items() if b not in ('B20','B23') for _ in range(count)]
    if ('B01','clerk') in assignments: assignments[assignments.index(('B01','clerk'))]=('B01','official')
    assignments += [('B20','scout')]*opening['B20']
    roles=[r for b,r in assignments]
    matched=match(workers,assignments,skills)
    jobs={i:r for i,(b,r) in matched if b!='B20'}
    building_staff.update({i:b for i,(b,r) in matched if b!='B20'})
    scouts=[i for i,(b,r) in matched if b=='B20']
    region.experience={i:skills[i].get('scout',0) for i in workers}
    def current_xp(i):return skill_xp(skills,i,jobs.get(i,'scout' if i in scouts else ''))
    if initial_details is not None:
        initial_details.extend(dict(seed=seed,id=i,skills=skills[i].copy(),role=jobs.get(i,'scout' if i in scouts else 'unemployed'),building=building_staff.get(i,'B20' if i in scouts else ''),wage=salary(jobs[i],current_xp(i)) if i in jobs else 0) for i in workers)
    food=50.; meals=100.; water=200.; raw_water=0.; other=250.; pending=None
    shortage=water_short=unpaid=returns=failures=blocked=discarded=premium=denied=0; harvest=brood_total=0.; peak=300.; requested=0; food_aid=0.; water_aid=0.
    from industry_v048 import Industry
    industry=Industry()
    def stocks():
        result=defaultdict(float,{'R05.raw':food})
        for k,v in industry.stock.items(): result[ALIASES.get(k,k)]+=v
        for k,v in supply.stock.items(): result[ALIASES.get(k,k)]+=v
        for k,v in supply.black.items(): result[ALIASES.get(k,k)]+=v
        return result
    region.missions_done=0
    scouts_sent=0
    created_jobs=0; created_buildings=0
    if audit is not None:
        audit.append(dict(external_in=0,external_out=0,day=0,seed=seed,trade=trade,active=active,population=n,employed=len(jobs)+len(scouts),unemployed=adults-len(jobs)-len(scouts),children=initial_children,public_end=accounts['public'],food_stock=food,potable_water_stock=water,meal_stock=meals,created_jobs=0,created_buildings=0,vacant_posts=34-len(jobs)-len(scouts),death_hunger=0,death_thirst=0,death_mixed=0,expedition_deaths=0))
    for day in range(1,days+1):
        opening=accounts.copy(); opening_house=sum(h.cash for h in homes); inflow0=sum(boundary.inflows.values()); outflow0=sum(boundary.outflows.values()); wage0=metrics["wages"]; gap0=0
        spending0={k:sum(h.spending.get(k,0) for h in homes) for k in {k for h in homes for k in h.spending}}
        busy=set(region.pending[3]) if region.pending else set()
        region.recover(busy)

        for _ in range(rng.randint(0,3)):
            i=next_id; next_id+=1; n+=1
            rank=rng.choices(range(5),weights=(30,35,20,10,5))[0]
            cash=rng.randint(3,17)+rank-1; immigration+=cash; boundary.inflows['immigration']=immigration
            low=sum(len(h.members) for h in homes if h.zone=='low')
            h=Household(cash,[i],rng.random(),rng.random(),0,zone='low' if low<housing else 'none')
            homes.append(h); home[i]=h; family[i]=i; people[i]=generate(personality_rng); people[i].faith=faith_rng.randint(-1,4)
            skills[i]=history(skill_rng,rank); region.experience[i]=skills[i].get("scout",0); workers.append(i)
        before={id(h):sum(h.spending.values()) for h in homes}; cash_before={id(h):h.cash for h in homes}
        for h in homes: h.income*=.9
        returned=list(region.pending[3]) if region.pending else []
        goods=region.advance(day,accounts,home)
        if goods is None:returned=[]
        else:returned=region.last_report["survivors"]
        expedition_income={id(h):max(0,h.cash-cash_before[id(h)]) for h in homes}
        if goods is not None:
            for i in returned: skills[i]["scout"]=region.experience.get(i,0)
            returns+=1; region.missions_done+=1
            report=region.last_report
            failures+=int(report["outcome"] not in ("success","exceptional"))
            for i in report["dead"]:
                if i in workers: workers.remove(i)
                if i in scouts: scouts.remove(i)
                jobs.pop(i,None)
                h=home.pop(i); loss=h.cash/len(h.members); h.cash-=loss
                boundary.outflows['death']=boundary.outflows.get('death',0)+loss
                h.members.remove(i); people.pop(i,None); n-=1
                if not h.members:homes.remove(h)
            found=goods.pop('R16',0); boundary.enter('public',found,'loot'); loot+=found
            qty=goods.pop('R05.raw',0); food+=qty; harvest+=qty
            for key,amount in goods.items():
                material={'R01':'wood','R02':'metal','R03':'stone','R04':'fuel'}.get(key)
                retail_key={'R09':'clothing','R11':'tool'}.get(key)
                available=room(key,stocks(),BASE+sum(SPEC["B08"][str(l)]["capacity"] for l in levels_b.get("B08",[])))
                if key=="R06.raw":
                    accepted=min(amount,max(0,2400-raw_water)); raw_water+=accepted; metrics["recovery_overflow"]+=amount-accepted; continue
                accepted=min(available,amount)
                if material: industry.stock[material]+=accepted
                elif retail_key: supply.stock[retail_key]+=accepted
                else: industry.stock[key]=industry.stock.get(key,0)+accepted
                metrics["recovery_overflow"]+=amount-accepted
        # Refill open positions by building, not shared occupation; never hire absent workers.
        busy=set(region.pending[3]) if region.pending else set()
        for bid in dict.fromkeys(('B06','B07','B09','B10','B01','B20','B23','B36','B28',*ROLES)):
            maximum=sum(SPEC[bid][str(l)]['staff'] for l in levels_b.get(bid,[]))
            maximum=min(maximum,open_posts.get(bid,maximum))
            occupied=len(scouts) if bid=='B20' else sum(i in jobs and b==bid for i,b in building_staff.items())
            free=[i for i in workers if i not in jobs and i not in scouts and i not in busy and region.health.get(i,100)>=60]
            free=[i for i in free if religious_eligible(people[i],bid)]
            if bid=='B23':
                affiliations=[people[i].religious_employer for i,b in building_staff.items() if b==bid and i in jobs]
                for faith in assembly_vacancies(maximum,affiliations):
                    candidates=[i for i in free if people[i].belief(faith)>=.2 and i not in jobs]
                    if candidates:
                        i=max(candidates,key=lambda i:religious_score(people[i],faith,skills[i].get("clerk",0)))
                        jobs[i]="clerk"; building_staff[i]=bid; people[i].religious_employer=faith
                continue
            role = "scout" if bid=="B20" else ("official" if bid=="B01" and "official" not in jobs.values() else role_by_building[bid])
            if payroll_owner(bid).startswith("faith"):
                faith=int(payroll_owner(bid)[5:])
                for i in sorted(free,key=lambda i:religious_score(people[i],faith,skills[i].get("clerk",0)),reverse=True)[:max(0,maximum-occupied)]:
                    jobs[i]=role; building_staff[i]=bid; people[i].religious_employer=faith
                continue
            for i,_ in recruit_unemployed(free,[(bid,role)]*max(0,maximum-occupied),skills,jobs,scouts,busy):
                if bid=='B20': scouts.append(i)
                else: jobs[i]='official' if bid=='B01' and 'official' not in jobs.values() else role_by_building[bid]; building_staff[i]=bid
        project_missing={}
        project_reserve={}
        if active:
            def cap(bid):return sum(SPEC[bid][str(l)]['capacity'] for l in levels_b.get(bid,[]))
            demand={k:sum(p.dream==k or (k in ('tool','clothing','furniture') and getattr(p,k)<=0) for p in people.values()) for k in ('tool','clothing','furniture','culture','care')}
            needs={'B02':max(0,n-housing-upper_capacity)*3,'B03':max(0,sum(len(h.members) for h in homes if h.zone!='high' and h.income/len(h.members)>3 and h.cash/len(h.members)>25 and any(i in people and current_xp(i)>=50 for i in h.members))-max(0,upper_capacity-sum(len(h.members) for h in homes if h.zone=='high'))),'B06':max(0,n*2.9/.9-cap('B06')),'B07':max(0,n*2.9-cap('B07')),'B09':max(0,n*1.1-cap('B09'))*2,'B10':max(0,n*2.2-cap('B10'))*2,'B11':max(0,demand['clothing']-supply.stock['clothing']-cap('B11'))*2,'B12':max(0,demand['tool']-supply.stock['tool']-cap('B12'))*2,'B13':max(0,demand['furniture']-supply.stock['furniture']-cap('B13')/3)*2+(8 if industry.stock['wood']<25 and not cap('B13') else 0),'B14':8 if not cap('B14') and industry.stock.get('R17',0)>10 else 0,'B32':max(0,demand['culture']-cap('B32')),'B17':max(0,sum(region.health.get(i,100)<100 for i in workers)-cap('B17')),'B18':5 if cap('B17') and not cap('B18') else 0,'B08':10 if sum(stocks().values())>BASE*.85 and not cap('B08') else 0}
            if not trading_post:
                potential= commercial_need(food,n,industry.stock,BASE+cap('B08'),DEFAULT)
                if potential>=40: needs['B36']=potential/10
            project_options=list(prioritized(SPEC,levels_b,needs))
            project_missing={}
            for bid,idx,l,cost in project_options:
                free=[i for i in workers if i not in jobs and i not in scouts and i not in busy and region.health.get(i,100)>=60]
                free=[i for i in free if religious_eligible(people[i],bid)]
                staff=SPEC[bid][str(l)]['staff']-(SPEC[bid][str(l-1)]['staff'] if idx is not None else 0)
                if staff and not free:continue
                missing={k:max(0,v-industry.stock.get(k,0)) for k,v in cost.items()}
                if any(missing.values()):
                    if not project_missing:
                        project_missing=missing
                        project_reserve=cost.copy()
                    continue
                if staff and accounts['public']<min(staff,len(free))*10:continue
                if bid=='B36' and accounts['public']<50:continue
                for k,v in cost.items():industry.stock[k]-=v
                if idx is None:
                    levels_b.setdefault(bid,[]).append(l); created_buildings+=1
                else:levels_b[bid][idx]=l
                industry.built.append(bid+':'+str(l)); metrics['projects']+=1
                if bid=='B36': trading_post=True
                created_jobs+=staff
                open_posts[bid]=open_posts.get(bid,0)+staff
                if payroll_owner(bid) not in ("assembly","faith0","faith1","faith2","faith3"):
                    for i,_ in recruit_unemployed(free,[(bid,ROLES[bid])]*staff if staff else [],skills,jobs,scouts,busy):jobs[i]=ROLES[bid]; roles.append(ROLES[bid]); building_staff[i]=bid
                housing=cap('B02'); upper_capacity=cap('B03'); project_missing={}; project_reserve={}; break
            for h in homes:
                if h.zone=='none' and sum(len(x.members) for x in homes if x.zone=='low')+len(h.members)<=housing:h.zone='low'
        capacity=BASE+sum(SPEC["B08"][str(l)]["capacity"] for l in levels_b.get("B08",[]))
        other=industry.volume()
        if region.pending is None:
            pos,mission,priorities=choose(region,day,stocks(),n,capacity,project_missing=project_missing)
            pool={i:sum(region.experience.get(i,0)>=x for x in (80,200,360,560,800)) for i in eligible_workers(workers, jobs, scouts) if region.health.get(i,100)>=60}
            cell=region.cells[pos]; danger=cell.spec['danger'] if cell.report is not None else 3
            q=recommend(pool,danger,mission,cell.report,priorities) or quote(pool,min(6,len(pool)),5,danger,mission,cell.report,priorities)
            if not region.launch(pos,mission,day,q['team'],q['cost'],accounts,priorities,quote=q):blocked+=1
            elif mission=='scout': scouts_sent+=1
        busy=set(region.pending[3]) if region.pending else set()
        # Daily model: explicit attendance for each nominal shift hour.
        attendance={i:0 for i in jobs}
        worship_staff={}
        service_output={}
        daily_output=defaultdict(float)
        hourly_output=defaultdict(float)
        def output(bid): return hourly_output[bid]
        for work_hour in range(24):
            hourly_output.clear()
            for i,role in jobs.items():
                start=shift_start(i,jobs,building_staff,people)
                if not start<=work_hour<start+8: continue
                if i in busy or region.health.get(i,100)<60: continue
                bid=building_staff[i]
                levels=levels_b.get(bid,[])
                required=sum(SPEC[bid][str(l)]['staff'] for l in levels)
                nominal=sum(SPEC[bid][str(l)]['capacity'] for l in levels)
                hourly_output[bid]+=hourly_yield(nominal,required,skills[i].get(role,0))
                attendance[i]+=1
                if role=="clerk" and people[i].religious_employer in range(4):
                    key=(work_hour,bid,people[i].religious_employer)
                    worship_staff[key]=max(worship_staff.get(key,0),skills[i].get(role,0))
                skills[i][role]=min(800,skills[i].get(role,0)+1)
            for bid,qty in hourly_output.items():
                daily_output[bid]+=qty
                service_output[work_hour,bid]=qty
            raw_water=min(2400,raw_water+output('B06')); filtration=min(output('B07'),raw_water*.9); raw_water-=filtration/.9; water=min(2400,water+filtration)
            metrics['water_filtered']+=filtration
            brood=min(output('B09'),raw_water*4); raw_water-=brood/4; metrics['water_brood_raw']+=brood/4; food+=brood; brood_total+=brood
            batch=min(food*2,max(0,water-n*2)*4,output('B10'),max(0,n*2+100-meals)); food-=batch/2; water-=batch/4; meals+=batch; metrics['water_kitchen']+=batch/4; metrics['meals_produced']+=batch
            industry.stock['wood']+=min(output('B13'),room('R01',stocks(),capacity))
            rounds=min(industry.stock.get('R17',0),output('B14')); industry.stock['R17']=industry.stock.get('R17',0)-rounds; food+=rounds*.5
            industry.stock['fuel']+=min(rounds*.2,room('R04',stocks(),capacity)); industry.stock['R18']=industry.stock.get('R18',0)+min(rounds*.25,room('R18',stocks(),capacity))
            metrics['made_tool']+=manufacture(industry.stock,supply,'tool',output('B12'),{'metal':2,'fuel':.5},room('R11',stocks(),capacity))
            metrics['made_clothing']+=manufacture(industry.stock,supply,'clothing',output('B11')/12,{},room('R09',stocks(),capacity))
            metrics['made_furniture']+=manufacture(industry.stock,supply,'furniture',output('B13')/6,{'wood':3},max(0,min(capacity-sum(stocks().values()),20-supply.stock['furniture'])))
        other=industry.volume()
        limit=min(capacity*DEFAULT["R05.raw"]/100,max(0,capacity-other-supply.volume())); discarded+=max(0,food-limit); food=min(food,limit); peak=max(peak,food+other+supply.volume())
        earned={id(h):0. for h in homes}
        # Expedition receipts are measured before primary purchases.
        earned={id(h):expedition_income[id(h)] for h in homes}
        slots=0
        purchase_order=list(homes); rng.shuffle(purchase_order)
        for h in purchase_order:
            m=len(h.members); key=h.members[0]
            if key in busy:
                h.primary_ok=True
                h.pay(len(h.members)*PRICES.get('rent_'+h.zone,0),'public',accounts,'rent')
                continue
            # Credit is a transfer of existing funds, not money creation.
            if key in debts and h.cash>m*2:
                lender,due=debts[key]; paid=h.pay(min(due,h.cash-m*2),lender,accounts,'debt'); debts[key]=(lender,due-paid)
                if due-paid<1e-8: debts.pop(key)
            need=max(0,min(meals,m*2)*.75+min(water,m*2)*.25-h.cash)
            if need>0 and key not in debts:
                for lender in ('bank','mafia'):
                    if (lender=='bank' and not bank) or (lender=='mafia' and not mafia_active):continue
                    amount=min(need,accounts[lender],10.)
                    if amount>0:
                        accounts[lender]-=amount; h.cash+=amount; debts[key]=(lender,amount*1.1); metrics['loans']+=amount; break
            # Parents pay only for actual primary purchases; separate wallets remain.
            if key<initial_population and key>=adults:
                need=max(0,2.0+PRICES.get('rent_'+h.zone,0)-h.cash)
                for parent in [i for i in workers if family.get(i)==family.get(key) and i in home]:
                    donor=home[parent]; amount=min(need,max(0,donor.cash-2.0-PRICES.get('rent_'+donor.zone,0)))
                    donor.cash-=amount; h.cash+=amount; need-=amount; metrics['family_support']+=amount
                    if need<=1e-8:break
            hm=hw=0
            for i in h.members:
                p=people.get(i)
                if p:p.rank=min(4,sum(current_xp(i)>=v for v in (10,25,45,70)))
                for _ in range(2):
                    if meals<1:metrics["meal_stockout"]+=1;continue
                    preferred=p is not None and p.rank>=3
                    improved=preferred and h.cash>=1.75
                    price=1.75 if improved else .75
                    if h.cash<price:
                        metrics["meal_insolvent"]+=1; metrics["meal_poor_"+("child" if i<initial_population and i>=adults else "employed" if i in jobs or i in scouts else "unemployed")]+=1;continue
                    h.pay(price,'public',accounts,'premium' if improved else 'food'); meals-=1;hm+=1
                    if improved:premium+=1
                    if preferred:p.record_meal(improved)
                for _ in range(2):
                    if water<1:metrics["water_stockout"]+=1;continue
                    if h.cash<.25:
                        metrics["water_insolvent"]+=1; metrics["water_poor_"+("child" if i<initial_population and i>=adults else "employed" if i in jobs or i in scouts else "unemployed")]+=1;continue
                    h.pay(.25,'public',accounts,'water');water-=1;hw+=1
            shortage+=m*2-hm; water_short+=m*2-hw
            rent=m*PRICES.get('rent_'+h.zone,0); primary_paid=h.pay(rent,'public',accounts,'rent'); h.primary_ok=primary_paid>=rent-1e-8 and hm>=m*2 and hw>=m*2
            for i in h.members:
                hunger[i]=max(0,hunger.get(i,0)+(2-hm)*2-(2 if hm==2 else 0))
                thirst[i]=max(0,thirst.get(i,0)+(2-hw)*5-(2 if hw==2 else 0))
                deprivation[i]=hunger[i]+thirst[i]
        assigned=[(i,building_staff[i],salary(role,current_xp(i))) for i,role in jobs.items()]
        eligible={i for i in jobs if attendance[i]>0}
        shortfalls=[]
        for i,employer,wage,paid in settle_payroll(accounts,assigned,eligible,shortfalls):
            role=jobs[i]
            metrics['wages_due_'+employer]+=wage
            metrics['wages_paid_'+employer]+=paid
            metrics['wages']+=paid
            earned[id(home[i])]+=paid; home[i].cash+=paid; home[i].income+=.1*paid; unpaid+=wage-paid
            home[i].pay(payroll_tax(paid),'public',accounts,'tax')
        for i,faith,due,paid in shortfalls:
            if faith_loss(people[i],faith,due,paid):
                jobs.pop(i,None); building_staff.pop(i,None); people[i].religious_employer=-1; metrics["religious_resignations"]+=1
        slots=int(meals)
        # Starting buildings offer no furniture, clothing, tools, bar or casino.
        # Premium meals use remaining service slots; gifts are local transfers.
        supply.restock(day,max(0,capacity-other-food),trading_post,mafia_active)
        offers={'premium':[slots,'public']}
        offers.update(supply.offers()); offers['culture']=[int(daily_output['B32']),'public']; offers['care']=[int(daily_output['B17']),'public']
        # Hourly discretionary replay after aggregate primary purchases/payroll.
        schedules={i:(shift_start(i,jobs,building_staff,people) if i in jobs else 9) for i in workers if i in people and i in home and i not in busy}
        bedtimes={i:((start+16)%24 if jobs.get(i)=='clerk' else 21+i%3) for i,start in schedules.items()}
        carry=defaultdict(float)
        visited=set()
        for hour in range(24):
            for item,bid in (('culture','B32'),('care','B17'),('bar','B31'),('casino','B30'),('brothel','B43')):
                qty=service_output.get((hour,bid),0)
                carry[item]+=qty
                count=int(carry[item]) if qty>0 else 0; carry[item]-=count
                offers[item]=[count,'mafia' if item in ('bar','casino','brothel') else 'public']
            retail_slots={}
            for owner,bid in (('public','B36'),('mafia','B28')):
                qty=service_output.get((hour,bid),0)
                carry[bid]+=qty
                retail_slots[owner]=int(carry[bid]) if qty>0 else 0
                carry[bid]-=retail_slots[owner]
            worship_slots={}
            for (hh,bid,faith),experience in worship_staff.items():
                if hh!=hour or (bid=='B23' and (day-1)%4!=faith): continue
                if bid not in ('B23','B%d'%(24+faith)): continue
                worship_slots[faith]=worship_slots.get(faith,0)+1
            order=list(schedules); personality_rng.shuffle(order)
            for i in order:
                h=home[i]; primary_ok=h.primary_ok
                people[i].rank=min(4,sum(current_xp(i)>=v for v in (10,25,45,70)))
                phase='bedtime' if hour==bedtimes[i] else 'attempt' if free_hour(hour,schedules[i],bedtimes[i],i in jobs) else None
                if phase is None: continue
                hourly_worship={i:{f:max(v for (hh,bid,ff),v in worship_staff.items() if hh==hour and ff==f and bid in ('B23','B%d'%(24+f)) and (bid!='B23' or (day-1)%4==f)) for f in range(4) if any(hh==hour and ff==f and bid in ('B23','B%d'%(24+f)) and (bid!='B23' or (day-1)%4==f) for hh,bid,ff in worship_staff)}}
                hourly_worship[i]={f:v for f,v in hourly_worship[i].items() if worship_slots.get(f,0)>0}
                if phase=='attempt' and i not in visited:
                    choices=[f for f in hourly_worship[i] if people[i].belief(f)>0]
                    if choices and faith_rng.random()<min(1.,people[i].traits.get('croyant',0)/8):
                        faith=faith_rng.choices(choices,weights=[people[i].belief(f) for f in choices])[0]
                        people[i].change_belief(faith,worship_gain(hourly_worship[i][faith]))
                        worship_slots[faith]-=1; visited.add(i)
                        metrics['faith_visits_'+str(faith)]+=1
                        if h.primary_ok and h.cash>=3+PRICES.get('rent_'+h.zone,0) and faith_rng.random()<people[i].belief(faith):
                            h.pay(1,'faith%d'%faith,accounts,'faith_donations')
                        if not worship_slots[faith]: hourly_worship[i].pop(faith,None)
                        continue
                if phase=='attempt' and 17<=hour<21 and i not in visited:
                    if ordinary_mafia_visit(people[i],h,accounts,offers,personality_rng,metrics):
                        visited.add(i)
                        continue
                consume(h,people,accounts,offers,personality_rng,earned.get(id(h),0),primary_ok,metrics,jobs,home,supply,restricted,donation_context=(day,levels_b,assembly),attendance_by_person=hourly_worship,worship_slots=worship_slots,retail_slots=retail_slots,staged=True,phase=phase,eligible={i}, reserve_cash=2.0+PRICES.get('rent_'+h.zone,0)+sum((2.0+PRICES.get('rent_'+home[j].zone,0))/max(1,sum(family.get(k)==family.get(j) for k in workers)) for j in home if initial_adults<=j<initial_population and family.get(j)==family.get(h.members[0]) and h.members[0] in workers))
        for h in homes:
            metrics['income']+=earned[id(h)]; metrics['spend']+=sum(h.spending.values())-before[id(h)]
        daily_spending={k:sum(h.spending.get(k,0) for h in homes)-spending0.get(k,0) for k in {k for h in homes for k in h.spending}}
        meals-=slots-offers['premium'][0]
        for i in list(home):
            if region.pending and i in region.pending[3]:continue
            stress=deprivation.get(i,0)
            if stress<100 and not (jobs.get(i)!='official' and stress>=45 and rng.random()<.03):continue
            h=home.pop(i); loss=h.cash/len(h.members); h.cash-=loss
            reason="death" if stress>=100 else "emigration"
            boundary.outflows[reason]=boundary.outflows.get(reason,0)+loss
            h.members.remove(i); n-=1; people.pop(i,None); jobs.pop(i,None)
            if i in workers:workers.remove(i)
            if i in scouts:scouts.remove(i)
            if stress>=100:
                metrics['privation_deaths']+=1
                metrics['death_'+('mixed' if hunger.get(i,0)>0 and thirst.get(i,0)>0 else 'hunger' if hunger.get(i,0)>0 else 'thirst')]+=1
            else:metrics['emigration']+=1
            if not h.members:
                homes.remove(h)
        if not homes:break
        if trading_post and day%7==0 and any(service_output.get((h,"B36"),0)>0 for h in range(24)):
            # Finite caravan demand, protect two days of food.
            qty=min(40,max(0,int(food)-n*2)); food-=qty; boundary.enter('public',qty*2,'exports'); exports+=qty*2
            for key, qty, price in material_orders(industry.stock, capacity, DEFAULT, protected=project_reserve):
                industry.stock[key]-=qty
                boundary.enter('public',qty*price,'exports'); exports+=qty*price
            other=industry.volume()
        if trading_post and day%14==0 and other+supply.volume()+food<=BASE-5:
            if boundary.leave('public',10,'imports'): other+=5
        if day%30==0:
            boundary.leave('public',20,'tribute')
        if mafia_active and day%7==0:
            boundary.import_wood(min(4,int(accounts['mafia']//2)))
            for h in homes:
                if h.cash>20 and rng.random()<.15: sales+=boundary.sell_wood(h,restricted)
            if accounts['public']>100 and rng.random()<.3: sales+=boundary.sell_wood('public',restricted)
        if day%7==0:
            for h in sorted(homes,key=lambda h:h.income/len(h.members),reverse=True):
                m=len(h.members); occupied=sum(len(x.members) for x in homes if x.zone=='high')
                if h.zone=='high' and h.income/m<2 and h.cash/m<10 and sum(len(x.members) for x in homes if x.zone=='low')+m<=housing: h.zone='low'; h.moves_down+=1
                elif h.zone=='low' and any(i in people and current_xp(i)>=50 for i in h.members) and h.income/m>3 and h.cash/m>25:
                    requested+=1
                    if occupied+m<=upper_capacity: h.zone='high'; h.moves_up+=1
        if audit is not None:
            row=dict(day=day,seed=seed,trade=trade,active=active,public_start=opening["public"],public_end=accounts["public"],households_start=opening_house,households_end=sum(h.cash for h in homes),mafia=accounts["mafia"],religion=accounts["religion"]+sum(accounts["faith%d"%i] for i in range(4)),escrow=accounts["escrow"],wages=metrics["wages"]-wage0,external_in=sum(boundary.inflows.values())-inflow0,external_out=sum(boundary.outflows.values())-outflow0,buildings="/".join(industry.built))
            for k,v in daily_spending.items():row["spend_"+k]=v
            row["household_outflow"]=sum(v for k,v in daily_spending.items() if k!="gift")
            row.update(meals_produced=metrics['meals_produced'], water_filtered=metrics['water_filtered'], wages_due=metrics['wages']+unpaid, wages_paid=metrics['wages'], vacant_posts=sum(SPEC[b][str(l)]['staff'] for b,ls in levels_b.items() for l in ls)-len(jobs)-len(scouts), expedition_deaths=len(region.dead),food_stock=food, potable_water_stock=water, meal_stock=meals, population=n, unemployed=sum(i not in jobs and i not in scouts for i in workers), employed=len(jobs)+len(scouts), children=n-len(workers), death_hunger=metrics['death_hunger'], death_thirst=metrics['death_thirst'], death_mixed=metrics['death_mixed'], created_buildings=created_buildings, created_jobs=created_jobs, projects=metrics['projects'], family_support=metrics['family_support'], unpaid=unpaid, **{k:metrics[k] for k in ('meal_poor_child','meal_poor_employed','meal_poor_unemployed','water_poor_child','water_poor_employed','water_poor_unemployed','meal_stockout','water_stockout')})
            for employer in accounts:
                row["balance_"+employer]=accounts[employer]
                row["wages_due_"+employer]=metrics["wages_due_"+employer]
                row["wages_paid_"+employer]=metrics["wages_paid_"+employer]
            audit.append(row)
        assert n==sum(len(h.members) for h in homes)==len(home)
        assert not region.dead.intersection(home)
        assert not set(jobs).intersection(scouts)
        assert set(jobs).union(scouts).issubset(workers)
        assert abs(sum(accounts.values())+sum(h.cash for h in homes)-boundary.expected(initial))<1e-6
    return dict(**{k:metrics[k] for k in ("bar_visits","casino_visits","casino_rounds","brothel_visits","meal_stockout","meal_insolvent","water_stockout","water_insolvent","death_mixed","death_hunger","death_thirst","water_filtered","water_brood_raw","water_kitchen","meals_produced")},death_money=boundary.outflows.get('death',0),emigration_money=boundary.outflows.get('emigration',0),projects=metrics['projects'],made_tool=metrics['made_tool'],made_clothing=metrics['made_clothing'],made_furniture=metrics['made_furniture'],privation_deaths=metrics['privation_deaths'],emigration=metrics['emigration'],loans=metrics['loans'],religion_cash=accounts['religion']+sum(accounts['faith%d'%i] for i in range(4)),bank_cash=accounts['bank'],root_cash=accounts['root'],scouts_sent=scouts_sent, discovered=sum(c.report is not None for c in region.cells.values()), expedition_deaths=len(region.dead), expedition_injured=sum(v<100 for v in region.health.values()), trading_post=trading_post, recovery_overflow=metrics["recovery_overflow"], raw_water_stock=raw_water, retained_materials=json.dumps(industry.stock), unmodelled_recovery=metrics["unmodelled_recovery"], active=active, buildings="/".join(industry.built),  retail=retail, retail_imports=boundary.outflows.get('retail_imports',0), smuggling_goods=boundary.outflows.get('smuggling_goods',0), retail_receipts=sum(v for k,v in supply.stats.items() if k.startswith('public_')), retail_levy=supply.stats['levy'], **{('supply_'+k):supply.stats[k] for k in ['unmet_tool','unmet_clothing','unmet_furniture','import_tool','import_clothing','import_furniture']}, abandoned=metrics['abandoned'],leader_opinion=round(st.mean(p.leader_opinion for p in people.values()),3) if people else 0,dreams=metrics["dreams"],dreams_unmet=metrics["dreams_unmet"],secondary_unmet=metrics["secondary_unmet"],spend_ratio=round(metrics["spend"]/max(1,metrics["income"]),3),wages=round(metrics["wages"],2),household_cash=round(sum(h.cash for h in homes),2),mode=mode,trade=trade,restricted=restricted,mafia_active=mafia_active,initial_money=round(initial,2),money=round(boundary.expected(initial),2),exports=round(exports,2),loot=loot,immigration=immigration,imports=boundary.outflows.get("imports",0),tribute=boundary.outflows.get("tribute",0),smuggling=boundary.outflows.get("smuggling",0),mint=boundary.inflows.get("mint",0),mafia_cash=round(accounts["mafia"],2),mafia_sales=sales,mafia_stock=boundary.stock,target=target,seed=seed,days=days,contract=contract,growth=growth,pop=n,brood=round(brood_total/days,2),expeditions=round(harvest/days,2),returns=returns,failures=failures,blocked=blocked,meal_shortage=round(shortage,2),water_shortage=round(water_short,2),unpaid=round(unpaid,2),treasury=round(accounts['public'],2),premium=premium,premium_denied=denied,upper=sum(len(h.members) for h in homes if h.zone=='high'),moves_up=sum(h.moves_up for h in homes),moves_down=sum(h.moves_down for h in homes),requests=requested,food_aid=round(food_aid,2),water_aid=round(water_aid,2),housing_overflow=sum(len(h.members) for h in homes if h.zone=='none'),discarded=round(discarded,2),peak=round(peak,2))

if __name__=='__main__':
    audit=[]
    rows=[run(60,s,d,trade=tr,active=a,audit=audit if d==30 else None) for s in range(10) for d in (30,50) for tr in (True,) for a in (False,True)]
    for name,data in [('results_v049b.csv',rows),('audit_v049b.csv',audit)]:
        with Path(__file__).with_name(name).open('w',newline='') as f:
            w=csv.DictWriter(f,fieldnames=list(dict.fromkeys(k for r in data for k in r)));w.writeheader();w.writerows(data)
    print(len(rows),'runs')
