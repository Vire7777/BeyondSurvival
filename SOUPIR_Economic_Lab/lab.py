"""SOUPIR Economic Lab v0.4 — simulation autonome des ménages."""
import argparse,csv,json,random,statistics as st
from collections import defaultdict,Counter
from pathlib import Path
from careers import salary,grade,benefit,role_at,employer
from households import Household,PRICES,POLICIES
from legacy_v02 import C,R,F,D,needs,clamp
from evolve import MAFIA,POLICY,eligible as project_eligible,ceiling,drift
ROOT=Path(__file__).resolve().parent
def run(pop,seed,days,case,household_log=None, regime="tolerant", full=False, levy_rate=0., faith_controls=None, faith_rates=None, budget_guard=True):
    controls={'ban':.25,'hard':.60,'neutral':1.,'tolerant':1.15,'cooperative':1.30,'complicit':1.30}
    permissions={'ban':0.,'hard':.25,'neutral':.5,'tolerant':.65,'cooperative':.95,'complicit':1.}
    assert 0<=levy_rate<=.5
    faith_controls=faith_controls or [regime]*4;faith_rates=faith_rates or [levy_rate]*4
    assert len(faith_controls)==len(faith_rates)==4 and all(0<=x<=.5 for x in faith_rates)
    def control(o):return regime if o=='mafia' else faith_controls[int(o[-1])]
    def control_factor(o):return controls[control(o)]
    rng=random.Random(seed); pol=POLICIES[case]; adults=int(pop*.65); nh=max(1,adults//2)
    people=[dict(adult=i<adults,home=i%nh,health=100.,hygiene=85.,hunger=0.,thirst=0.,alive=True,skill=rng.uniform(.85,1),satisfaction=70.,cloth=rng.uniform(45,95),tool=rng.uniform(50,90)) for i in range(pop)]
    households=[Household(30+pop/nh*12-9*pop/nh,[i for i in range(pop) if people[i]['home']==h],rng.random(),rng.random(),rng.random(),furniture=rng.uniform(.35,.8)) for h in range(nh)]
    money={'public':15.*pop,'external':100.*pop,**{k:4.*pop/3 for k in ('market','housing','culture')},**{f'faith{i}':.5*pop for i in range(4)},'mafia':3.*pop,'root':.1*pop}
    faith_rng=random.Random(seed+100000)
    for person in people:
        person['faith']=faith_rng.choice([-1,0,1,2,3, -1, 0,1,2,3,4]);person['fervor']=faith_rng.random()
        for trait in ('alcohol','gambling','risk','brothel','culture','thrift'):
            person[trait]=faith_rng.random()
    start_money=sum(money.values())+sum(h.cash for h in households)
    stocks={r:0. for r in R};stocks.update(R05=pop*4.,R06=pop*6.,R20=pop*6.,R04=pop*.85,R01=pop*1.8,R02=pop*.75,R03=pop*2,R15=pop*.3,R10=pop*.375,R11=pop*.25,R18=pop*.1,R08=pop*.2,R19=pop*.1,R09=pop*.25)
    buildings=[{'key':(b,l),'cond':100.} for p,b,l,n,*_ in D['Scénarios'] if p==pop for _ in range(n)]
    # Experimental existing mixed town, not a free construction mechanic.
    for bid in ('B13','B14','B17','B18','B19','B23','B24','B30','B31','B32','B37'):
        if not any(b['key'][0]==bid for b in buildings):buildings.append({'key':(bid,1),'cond':100.})
    if full:
        for bid in ('B25','B26','B27','B28','B43','B45'):
            if not any(b['key'][0]==bid for b in buildings):buildings.append({'key':(bid,1),'cond':100.})
    if not full: buildings[:]=[b for b in buildings if b['key'][0] not in MAFIA+('B24','B25','B26','B27')]
    influence={k:1. for k in ('mafia','root',*(f'faith{i}' for i in range(4)))}
    relation=50.; faith_relation=[50.]*4; faith_profit=Counter(); project=None; history=defaultdict(list); serial=len(buildings); root_cooldown=0
    for bi,b in enumerate(buildings):b['uid']=bi
    def owner_of(b):
        bid=b['key'][0];o=employer(bid,C[b['key']][17])
        if bid in ('B24','B25','B26','B27'):return 'faith'+str(int(bid[1:])-24)
        if o=='private':return {'B03':'housing','B19':'market','B32':'culture'}.get(bid,'market')
        return o
    loan=0.; loan_due=0; loan_principal=0.; crime=0.; opposition=0.
    order=['B06','B07','B09','B10','B29','B17','B15','B14','B13','B11','B18','B19','B32','B24','B31','B30','B37','B01','B08','B20','B21','B22','B12','B39']
    buildings.sort(key=lambda b:order.index(b['key'][0]) if b['key'][0] in order else 99)
    def select(bid):return [b for b in buildings if b['key'][0]==bid]
    def cap(bid):return sum(C[b['key']][4]*b.get('scale',1.) for b in select(bid))
    def move(r,q):
        stocks[r]+=q
        assert stocks[r]>=-1e-7,(r,stocks[r])
        stocks[r]=max(0.,stocks[r])
    def transfer(src,dst,q):
        q=max(0.,min(q,money[src]));money[src]-=q;money[dst]+=q;return q
    def recipe(b,mode,scale):
        inputs=F[b['key']].get(mode,[]);x=max(0.,scale)
        for r,d,q in inputs:
            if d=='entrée' and q:x=min(x,stocks[r]/q)
        for r,d,q in inputs:
            if d=='entrée':move(r,-q*x)
        for r,d,q in inputs:
            if d=='sortie':move(r,q*x)
        return x
    xp=defaultdict(int); assignments={}; pending=[]; external_stock={r:pop*20. for r in R}; furniture_stock=0.; metrics=[]
    capacities={z:sum(C[b['key']][4] for b in select(bid)) for z,bid in [('low','B02'),('high','B03')]}
    # Whole families occupy resident capacity; preserve the B02/B03 catalogue.
    def size(h):return sum(people[i]['alive'] for i in h.members)
    def relocate(initial=False):
        occupied=Counter()
        for h in households:
            if h.zone!='none':occupied[h.zone]+=size(h)
        for h in sorted(households,key=lambda h:(h.cash/max(1,size(h)),h.ambition),reverse=True):
            m=size(h)
            if not m:continue
            old=h.zone
            if initial: target='high' if h.ambition>.7 else 'low'
            elif h.zone=='high' and (h.arrears>m*4 or h.income<m*2):target='low'
            elif h.zone!='high' and h.cash>m*25 and h.income>m*3 and h.ambition>.5:target='high'
            elif h.zone=='none':target='low'
            else:continue
            if old==target:continue
            if occupied[target]+m>capacities[target]:
                if old=='none' and occupied['low']+m<=capacities['low']:target='low'
                elif old=='none' and occupied['high']+m<=capacities['high']:target='high'
                else:continue
            if old!='none':occupied[old]-=m
            occupied[target]+=m;h.zone=target
            if not initial:
                h.moves_up+=int(target=='high');h.moves_down+=int(old=='high' and target=='low')
        assert all(occupied[z]<=capacities[z] for z in capacities)
    relocate(True)
    essential={"B06","B07","B09","B10","B11","B29","B14","B15","B17","B39"}
    mafia_week=0.
    for day in range(1,days+1):
        alive=[i for i,p in enumerate(people) if p['alive']]; n=len(alive)
        if not n:break
        for eta,r,qty in pending[:]:
            if eta<=day:
                if rng.random()>=.1:move(r,qty)
                pending.remove((eta,r,qty))
        for h in households:h.spending={};h.income*=.9
        solidarity_levy=solidarity_aid=0.
        if pol.get('solidarity') and day%7==0:
            # 2% weekly on liquid assets above 30 tokens / resident; redistributed only from amounts actually collected.
            fund=0.
            for h in households:
                m=size(h)
                if m:fund+=h.pay(max(0,h.cash-m*30)*.02,'public',money,'wealth_levy')
            solidarity_levy=fund
            for h in sorted(households,key=lambda h:h.cash/max(1,size(h))):
                m=size(h)
                if not m:continue
                q=min(fund,max(0,m*5-h.cash),money['public'])
                money['public']-=q;h.cash+=q;fund-=q;solidarity_aid+=q
        revenue=Counter(); costs=Counter(); events=Counter(); public_start=money['public']; external_start=money['external']; faith_open={f:money[f'faith{f}'] for f in range(4)}; faith_receipts=Counter(); faith_expenses=Counter()
        workers=[i for i in alive if people[i]['adult'] and people[i]['health']>35 and rng.random()<.97]
        rng.shuffle(workers);available=set(workers);entitlements={};wages=Counter();jobs=Counter();tax=0.;promotions=0;new_assignments={};unfunded=Counter();personal_pay={}
        opening_public=money['public']; opening_external=money['external']
        essential_pay=sum(sum(salary(role_at(C[b['key']],j),xp[assignments.get((b['uid'],j),-1),role_at(C[b['key']],j)]) for j in range(C[b['key']][6])) for b in buildings if owner_of(b)=='public' and b['key'][0] in essential)
        crisis=budget_guard and money['public']<essential_pay*7
        events['budget_crisis']=int(crisis)
        if crisis:buildings.sort(key=lambda b:0 if b['key'][0] in essential else 1)
        for bi,b in enumerate(buildings):
            c=C[b['key']];owner=owner_of(b);b['owner']=owner;slots=c[6];productive=0.
            # Start with one shift; expand only when recent demand warrants it.
            if owner=='mafia' and slots:
                slots=min(slots,max(1,int(b.get('demand',0)/max(1,c[4])*slots+0.5)))
            if b.get('closed_until',0)>day or ((owner=='mafia' or owner.startswith('faith')) and control(owner)=='ban'):b['scale']=0.;continue
            for slot in range(slots):
                role=role_at(c,slot);key=(b['uid'],slot);old=assignments.get(key)
                eligible=[i for i in workers if i in available]
                if not eligible:break
                # Stable employment; other hiring favours skill and household without current income.
                i=old if old in available else max(eligible,key=lambda j:(xp[j,role],-households[people[j]['home']].income))
                g=grade(role,xp[i,role]);pay=salary(role,xp[i,role])
                if crisis and owner=='public' and c[0] not in essential and money[owner]-pay<essential_pay*3:
                    events['deferred_jobs']+=1;continue
                if money[owner]+1e-9<pay:
                    unfunded[owner]+=1;continue
                available.remove(i);new_assignments[key]=i;money[owner]-=pay;costs[c[0]]+=pay
                if owner.startswith('faith'):faith_expenses[int(owner[-1])]+=pay
                levy=pay*(min(.50,pol['tax']+.085*g) if pol.get('progressive') else pol['tax']);money['public']+=levy;tax+=levy
                h=households[people[i]['home']];h.cash+=pay-levy;h.income+=(pay-levy)*.1
                personal_pay[i]=(role,g+1,pay,owner);wages[owner]+=pay;jobs[owner]+=1;entitlements[i]=(owner,*benefit(role,g))
                xp[i,role]+=1;promotions+=grade(role,xp[i,role])>g
                productive+=min(1.,people[i]['skill']*(1+.04*g))*people[i]['health']/100*(.92 if people[i]['tool']<20 and role in ('blacksmith','repairer','mechanic','rondeCutter','myceliumWorker') else 1.)
            b['scale']=(productive/c[6] if c[6] else 1.)*b['cond']/100
        assignments.update(new_assignments)
        # Production réelle, alimentation et hygiène réservées.
        for b in select('B06'):
            factor=rng.uniform(.85,1.)*(.08 if case=='secheresse' and 10<=day<=30 else 1.)
            recipe(b,'collecte',b['scale']*factor)
        stocks['R20']=min(stocks['R20'],sum(C[b['key']][4]*2 for b in select('B06')))
        target=n*needs['Boisson']*2+n*needs['Cuisine']+sum(C[b['key']][4]*.25 for b in select('B09'))+sum(C[b['key']][4]*.5 for b in select('B39'))
        for b in select('B07'):recipe(b,'filtration',min(b['scale'],max(0,target-stocks['R06'])/C[b['key']][4]))
        for bid,mode in [('B09','élevage'),('B11','chasse'),('B11','cuir supplémentaire'),('B13','bois'),('B14','collecte locale'),('B14','Rondes'),('B15','pièces'),('B18','remèdes'),('B39','jardin'),('B12','outils'),('B12','armes'),('B12','armures')]:
            for b in select(bid):
                scale=b['scale']*({'outils':.6,'armes':.25,'armures':.15,'bois':.75}.get(mode,1))
                if bid in ('B09','B11','B39') and mode!='cuir supplémentaire':scale=min(scale,max(0,n*4-stocks['R05'])/max(1,C[b['key']][4]))
                recipe(b,mode,scale)
        # Furniture is experimental separate inventory; uses 25% of existing B13 work.
        for b in select('B13'):
            q=min(b['scale']*.25*2,stocks['R01']/3,stocks['R02']/.25,max(0,nh-furniture_stock))
            move('R01',-3*q);move('R02',-.25*q);furniture_stock+=q
        food=0.
        for b in select('B10')+select('B29'):
            q=C[b['key']][4];food+=recipe(b,'repas',min(b['scale'],max(0,n-food)/q))*q
        meal_ratio=min(1.,food/n);drink_ratio=min(1.,stocks['R06']/(n*needs['Boisson']))
        wash_ratio=min(1.,stocks['R20']/(n*needs['Hygiène']))
        actual_food=actual_drink=actual_wash=aid_food=aid_water=benefit_food=benefit_water=0.
        clandestine=max(1,int(n*.12*control_factor('mafia'))); legal_smuggle=int(cap('B28'))
        def black_buy(h,r,q,category):
            nonlocal clandestine,legal_smuggle
            if rng.random()>min(1.,control_factor('mafia')):return 0.
            q=min(q,clandestine+legal_smuggle,external_stock[r],money['mafia']/R[r],h.cash/(2*R[r]))
            if category in ('clothes','tools','care'):q=int(q)
            if q<=1e-8:return 0.
            legal=min(q,legal_smuggle);legal_smuggle-=legal;clandestine-=q-legal
            costs['B28']+=transfer('mafia','external',q*R[r]);external_stock[r]-=q
            paid=h.pay(q*2*R[r],'mafia',money,'smuggling');revenue['B28']+=paid
            events['smuggle_clandestine']+=paid*(q-legal)/q;events['smuggle_formal']+=paid*legal/q;events['smuggle_'+category]+=paid
            return q
        premium_slots=int(cap('B19'))
        # Pool professional benefits within families; unpaid essential supplies may be subsidised from existing stock.
        for h in households:
            members=[i for i in h.members if people[i]['alive']];m=len(members)
            if not m:continue
            meal_qty=m*meal_ratio;water_qty=m*needs['Boisson']*drink_ratio;wash_qty=m*needs['Hygiène']*wash_ratio
            fcover=wcover=0.
            for i in members:
                if i not in entitlements:continue
                o,f,w=entitlements[i]; f=min(f,meal_qty-fcover);w=min(w,water_qty-wcover)
                if o!='public':
                    f=min(f,money[o]/pol['meal']);transfer(o,'public',f*pol['meal'])
                    w=min(w,money[o]/pol['water']) if pol['water'] else w;transfer(o,'public',w*pol['water'])
                fcover+=f;wcover+=w
            benefit_food+=fcover;benefit_water+=wcover
            fcost=(meal_qty-fcover)*pol['meal'];paid=h.pay(fcost,'public',money,'food');paid_food=paid
            missing=(fcost-paid)/pol['meal'];aid_food+=missing if pol['aid'] else 0
            fq=meal_qty if pol['aid'] else meal_qty-missing
            wcost=(water_qty-wcover)*pol['water'];paid=h.pay(wcost,'public',money,'water')
            missing=(wcost-paid)/pol['water'] if pol['water'] else 0.;aid_water+=missing if pol['aid'] else 0
            wq=water_qty if pol['aid'] else water_qty-missing
            wcost=wash_qty*PRICES['wash'];paid=h.pay(wcost,'public',money,'hygiene')
            hq=wash_qty if pol['aid'] else paid/PRICES['wash']
            move('R06',-wq);move('R20',-hq)
            actual_food+=fq;actual_drink+=wq;actual_wash+=hq
            extra=black_buy(h,'R05',max(0,m-fq),'food') if fq<m else 0.
            fq+=extra;actual_food+=extra
            extra=black_buy(h,'R06',max(0,m*needs['Boisson']-wq),'water') if wq<m*needs['Boisson'] else 0.
            wq+=extra;actual_drink+=extra
            portion=fq/m;drink=wq/(m*needs['Boisson']);wash=hq/(m*needs['Hygiène'])
            # Market offers a better prepared version of one already accounted-for meal,
            # only if the basic meal was purchased (no double resource or duplicate meal).
            if premium_slots and fcost-paid_food<1e-8 and fcost>0 and portion>.99 and h.cash>=m*5+1 and rng.random()<h.ambition*.12:
                h.pay(1,'market',money,'premium_meal');premium_slots-=1
                for i in members:people[i]['satisfaction']=clamp(people[i]['satisfaction']+1)
            # Housing and rent; missed payments accrue as arrears, not minted money.
            if h.zone!='none':
                owner='public' if h.zone=='low' else 'housing'
                due=PRICES['rent_'+h.zone]*pol['rent']*m
                paid=h.pay(due,owner,money,'rent')
                h.rent_debts[owner]+=due-paid
            for creditor in h.rent_debts:
                repay=min(h.rent_debts[creditor],max(0,h.cash-m*5)*.1)
                h.rent_debts[creditor]-=h.pay(repay,creditor,money,'rent_arrears')
            h.furniture=max(0.,h.furniture-.003)
            for i in members:
                p=people[i];p['cloth']=max(0.,p['cloth']-(1.1 if i in entitlements else .65));p['tool']=max(0.,p['tool']-(.8 if i in entitlements else .1))
                p['hunger']=clamp(p['hunger']+12*(1-portion)-8*portion);p['thirst']=clamp(p['thirst']+16*(1-drink)-10*drink)
                p['hygiene']=clamp(p['hygiene']+7*wash-10*(1-wash))
                disease=(p['hygiene']<45 and rng.random()<.12)
                exposure=(.15 if p['cloth']<15 else 0)+(.2 if h.zone=='none' else 0)
                p['health']=clamp(p['health']+(.6+(.15*h.furniture) if portion>=.99 and drink>=.99 else 0)-.12*p['hunger']-.18*p['thirst']-(3 if disease else 0)-exposure)
                p['satisfaction']=clamp(p['satisfaction']+.15+.15*h.furniture-.8*(h.zone=='none')-.35*(p['cloth']<25)-2*(1-portion)-2*(1-drink)-.7*(1-wash)-.2*(h.arrears>m*4))
        # Care, with free emergency care for insolvent households.
        ill=sorted((i for i in alive if people[i]['health']<85),key=lambda i:people[i]['health']);treated=0
        for b in select('B17'):
            q=C[b['key']][4];actual=recipe(b,'soins',min(b['scale'],len(ill)/q))
            for _ in range(min(len(ill),int(actual*q))):
                i=ill.pop(0);h=households[people[i]['home']];h.pay(PRICES['care'],'public',money,'care');people[i]['health']=clamp(people[i]['health']+8);treated+=1
        # A staffed market distributes goods: wholesale from public stock and retail to households.
        visits=premium_slots;culture=int(cap('B32'));bar=int(cap('B31'));casino=int(cap('B30'));brothel=int(cap('B43'));smuggle=int(cap('B28'));credit=int(cap('B37')>0)*nh
        def purchase(h,kind,resource,price,wholesale):
            nonlocal visits,furniture_stock
            if visits<=0 or h.cash<price or money['market']<wholesale:return False
            if resource=='furniture':
                if furniture_stock<1:return False
                furniture_stock-=1
            else:
                if stocks[resource]<1:return False
                move(resource,-1)
            transfer('market','public',wholesale);h.pay(price,'market',money,kind);visits-=1
            return True
        shuffled=households[:];rng.shuffle(shuffled)
        for h in shuffled:
            m=size(h)
            if not m:continue
            reserve=m*4
            if h.debt:
                due=min(h.debt,max(0,h.cash-reserve)*.2);h.debt-=h.pay(due,'public',money,'loan_repayment')
            # Very limited real public loan after rent arrears, no overdraft, B37 required.
            if credit and h.cash<m and h.arrears>m and h.debt<.01 and money['public']>pop*8:
                household_loan=min(m*5,money["public"]-pop*8);money["public"]-=household_loan;h.cash+=household_loan;h.debt+=household_loan*1.05;credit-=1
            for i in sorted(h.members,key=lambda i:people[i]['cloth']):
                p=people[i]
                if not p['alive']:continue
                if p['cloth']<35 and h.cash>=reserve+PRICES['clothing'] and purchase(h,'clothes','R09',PRICES['clothing'],5.):p['cloth']=100.
                if i in entitlements and p['tool']<20 and h.cash>=reserve+PRICES['tool'] and purchase(h,'tools','R11',PRICES['tool'],7.):p['tool']=100.
            if h.furniture<.65 and h.cash>=reserve+PRICES['furniture'] and purchase(h,'furniture','furniture',PRICES['furniture'],10.):h.furniture=1.
        # Individual choices, shared wallet. Risky gamblers may spend the entire balance.
        adults_today=[i for i in alive if people[i]['adult']];rng.shuffle(adults_today)
        for i in adults_today:
            p=people[i];h=households[p['home']];m=size(h);zone=h.zone
            reserve=m*4*p['thrift']*(1-p['risk'])
            budget=max(0,h.cash-reserve)
            if bar and budget>=2 and rng.random()<p['alcohol']*.65*control_factor('mafia'):
                price=min(budget,2+int(h.cash/max(1,m)/15),7)
                revenue['B31']+=h.pay(price,'mafia',money,'bar');bar-=1;events['bar_visits']+=1;events['bar_'+zone]+=price
                p['satisfaction']=clamp(p['satisfaction']+2)
            if casino and h.cash>=1 and rng.random()<p['gambling']*.55*control_factor('mafia'):
                compulsive=p['gambling']>.8 and p['risk']>.6
                limit=0 if compulsive else reserve
                rounds=1+int(5*p['gambling']*p['risk']);played=0
                for _ in range(rounds):
                    stake=min(max(0,h.cash-limit),max(1,h.cash*(.04+.25*p['risk'])),money['mafia'])
                    if stake<1:break
                    revenue['B30']+=h.pay(stake,'mafia',money,'casino');events['casino_'+zone]+=stake;events['casino_rounds']+=1;played+=1
                    if rng.random()<.475:
                        payout=2*stake;money['mafia']-=payout;h.cash+=payout;costs['B30']+=payout;events['casino_payout']+=payout
                    if compulsive and h.cash<1:events['casino_ruin']+=1
                if played:casino-=1;events['casino_visits']+=1
            budget=max(0,h.cash-reserve)
            if brothel and budget>=5 and rng.random()<p['brothel']*.22*control_factor('mafia'):
                price=min(budget,5+int(h.cash/max(1,m)/12),15)
                revenue['B43']+=h.pay(price,'mafia',money,'brothel');brothel-=1;events['brothel_visits']+=1;events['brothel_'+zone]+=price
                p['satisfaction']=clamp(p['satisfaction']+2)
            if p['cloth']<35 and rng.random()<.25 and h.cash>=2*R['R09'] and black_buy(h,'R09',1,'clothes')>=.999:p['cloth']=100.
            if p['tool']<20 and i in entitlements and h.cash>=2*R['R11'] and black_buy(h,'R11',1,'tools')>=.999:p['tool']=100.
            if p['health']<75 and h.cash>=2*R['R08'] and black_buy(h,'R08',1,'care')>=.999:p['health']=clamp(p['health']+5)
            if culture and budget>=3 and rng.random()<p['culture']*.25:
                h.pay(3,'culture',money,'culture');culture-=1;p['satisfaction']=clamp(p['satisfaction']+2)
        for bid,event in [('B30','casino_visits'),('B31','bar_visits'),('B43','brothel_visits')]:
            for b in select(bid):b['demand']=.8*b.get('demand',0)+.2*events[event]
        # Shared assembly: one faith per day; shrines offer separate daily capacity.
        for f in range(4):
            account=f'faith{f}';bid=f'B{24+f}'
            slots=int(cap(bid)) if bid!='B26' else int(15*sum(b['scale'] for b in select(bid)))
            assembly=int(cap('B23')) if (day-1)%4==f else 0
            if control(account)=='ban':slots=0;assembly=int(assembly*.25)
            candidates=[i for i in alive if people[i]['faith']==f and rng.random()<people[i]['fervor']*control_factor(account)]
            rng.shuffle(candidates)
            for j,i in enumerate(candidates[:slots+assembly]):
                h=households[people[i]['home']];site=bid if j<slots else 'B23'
                events['attendance_'+account]+=1
                q=min(max(0,h.cash-size(h)*people[i]['thrift']),people[i]['fervor']*1.5)
                paid=h.pay(q,account,money,'donation');revenue[site]+=paid;faith_receipts[f]+=paid
        # Black market imports for the Council, limited by actual foreign inventory.
        smuggle=legal_smuggle
        if smuggle and pol['trade'] and regime!='ban':
            for r in ('R04','R15','R02'):
                q=min(smuggle,max(0,n*.2-stocks[r]),external_stock[r],money['mafia']/R[r],max(0,money['public']-(essential_pay*3 if budget_guard else 0))/(2*R[r]))
                if q>=1:
                    costs['B28']+=transfer('mafia','external',q*R[r]);external_stock[r]-=q
                    paid=transfer('public','mafia',q*2*R[r]);revenue['B28']+=paid;events['smuggle_council']+=paid;move(r,q);smuggle-=q
        if loan and day>=loan_due:
            paid=transfer('public','mafia',loan);loan-=paid;events['loan_repaid']+=paid;revenue['B45']+=max(0,paid-loan_principal);loan_principal=max(0,loan_principal-paid)
            if loan>1e-8:events['loan_overdue']=loan
        if regime!='ban' and not loan and cap('B45')>0 and money['public']<pop*5:
            q=min(cap('B45'),max(0,money['mafia']-pop),pop*10-money['public'])
            if q>1:
                transfer('mafia','public',q);loan=q*1.35;loan_principal=q;loan_due=day+20;events['loan_issued']=q
        # Real transfers from clandestine supporters and organization spending.
        for i in alive:
            p=people[i];h=households[p['home']]
            if p['faith']==4:
                events['root_donations']+=h.pay(min(.15*p['fervor'],h.cash),'root',money,'root_donation')
            if p['adult'] and p.get('mafia_member',False) and day%7==0:
                events['mafia_dues']+=h.pay(min(.5,h.cash),'mafia',money,'mafia_dues')
            if p['adult'] and rng.random()<.002+influence['mafia']*.0002:
                p['mafia_member']=True
            if p['adult'] and p.get('mafia_member') and rng.random()<.003:p['mafia_member']=False
            if rng.random()<.002:
                f=rng.randrange(4)
                if rng.random()<influence[f'faith{f}']/100:p['faith']=f
        levels={b['key'][0]:b['key'][1] for b in buildings}
        mcap=ceiling(levels)
        members=[i for i in alive if people[i].get('mafia_member')]
        if day%7==0:
            excess=max(0,money['mafia']-pop*2)
            for i in members[:max(1,len(members)//3)]:
                q=min(money['mafia'],excess*.30/max(1,len(members[:max(1,len(members)//3)])));money['mafia']-=q;households[people[i]['home']].cash+=q;events['mafia_distributions']+=q
            officials=[i for i,v in personal_pay.items() if v[0] in ('guard','official','clerk')]
            if officials and excess>10:
                i=rng.choice(officials);q=min(money['mafia'],excess*.025);money['mafia']-=q;households[people[i]['home']].cash+=q;events['corruption']=q;people[i]['mafia_member']=True
        relation=clamp(relation+.08*(control_factor('mafia')-1)*3-.08*levy_rate)
        for f in range(4):
            faith_relation[f]=clamp(faith_relation[f]+.24*(control_factor(f'faith{f}')-1)-.08*faith_rates[f])
        target=min(mcap,2+len(members)*.5+sum(revenue[b] for b in MAFIA)*.15)
        influence['mafia']=drift(influence['mafia'],target*min(1.,control_factor('mafia')))
        for f in range(4):
            k=f'faith{f}';limit=10+levels.get(f'B{24+f}',0)*20
            influence[k]=drift(influence[k],min(limit,100*sum(people[i]['faith']==f for i in alive)/n) *min(1.,control_factor(k)))
        influence['root']=drift(influence['root'],100*sum(people[i]['faith']==4 for i in alive)/n)
        if day>=root_cooldown and money['root']>=30 and influence['root']>=5 and rng.random()<.02:
            events['root_incident']=1;root_cooldown=day+30
            transfer('root','external',30)
            targets=[b for b in buildings if b['key'][0]!='B01']
            if targets:
                b=rng.choice(targets);b['cond']=max(0,b['cond']-25);b['closed_until']=day+5;events['root_damage']=25
        crime=clamp(crime+.02*(revenue['B28']+revenue['B30']+revenue['B43'])-.1)
        opposition=clamp(opposition+(.1 if regime=='ban' else -.05))
        for i in alive:
            if people[i]['health']<=0:people[i]['alive']=False
        # Estate transfer to the public only if the entire household is extinct;
        # claims are written off, not treated as money.
        for h in households:
            if not size(h):
                money['public']+=h.cash;h.cash=0.;h.debt=0.
                h.rent_debts={'public':0.,'housing':0.};h.zone='none'
        if day%7==0:relocate()
        maintenance=0.
        for b in buildings:
            if (b['owner']=='mafia' or b['owner'].startswith('faith')) and control(b['owner'])=='ban':continue
            q=C[b['key']][14];actual=min(q,stocks['R15'])
            if b['owner']!='public':
                actual=min(actual,money[b['owner']]/R['R15']);costs[b['key'][0]]+=transfer(b['owner'],'public',actual*R['R15'])
            if b['owner'].startswith('faith'):faith_expenses[int(b['owner'][-1])]+=actual*R['R15']
            move('R15',-actual);maintenance+=actual;b['cond']=clamp(b['cond']+(1 if actual>=q-1e-9 else -1))
        if pol['trade']:
            for r,keep,limit in [('R05',n*2,n*.35),('R01',n*.5,10),('R09',n*.15,3),('R08',n*.1,5),('R19',n*.05,3)]:
                q=min(max(0,stocks[r]-keep),limit,money['external']/max(.01,R[r]*.8));move(r,-q);transfer('external','public',q*R[r]*.8)
            # Finite stocks abroad; imported goods require actual funds; preserve one day's nominal payroll.
            wage_reserve=sum(C[b['key']][16] for b in buildings if b['owner']=='public')
            for r,target in [('R04',n*1.2),('R15',sum(C[b['key']][14] for b in buildings)*5),('R02',n*.4),('R10',n*.12),('R09',n*.12),('R11',n*.06)]:
                transit=sum(q for _,rr,q in pending if rr==r)
                q=min(max(0,target-stocks[r]-transit),external_stock[r],max(0,money['public']-wage_reserve)/R[r])
                if q>.5:
                    if budget_guard:q=min(q,max(0,money['public']-essential_pay*3)/R[r])
                    if q>.5:
                        events['official_imports']+=transfer('public','external',q*R[r]);external_stock[r]-=q;pending.append((day+rng.randint(2,5),r,q))
        mafia_week+=sum(revenue[b]-costs[b] for b in MAFIA)+events['mafia_dues']
        if day%7==0:
            events['mafia_levy']=transfer('mafia','public',max(0,mafia_week)*levy_rate);mafia_week=0.
        # Autonomous projects, explicit permission, delayed completion and restructuring.
        if project and day>=project[0]:
            _,bid,level,o=project;existing=select(bid)
            if existing:existing[0]['key']=(bid,level)
            else:
                serial+=1;buildings.append({'key':(bid,level),'cond':100.,'owner':o,'scale':0.,'uid':serial})
            events['investment']+=1;project=None
        if day%7==0 and not project:
            for bid in ('B28','B31','B30','B43','B45','B24','B25','B26','B27'):
                existing=select(bid);level=existing[0]['key'][1]+1 if existing else 1
                if level>3 or not project_eligible(bid,levels):continue
                if bid not in MAFIA and sum(people[i]['faith']==int(bid[1:])-24 for i in alive)<n*.15:continue
                c=C[bid,level];o=owner_of({'key':(bid,level)})
                materials=dict(zip(('R01','R02','R03'),c[8:11]));price=sum(R[r]*q for r,q in materials.items())
                if money[o]<price+pop*.5 or any(stocks[r]<q for r,q in materials.items()):continue
                events['requests']+=1
                if influence[o]>40:events['ultimatums']+=1
                if rng.random()>permissions[control(o)]:
                    events['refusals']+=1;relation=max(0,relation-2);continue
                relation=min(100,relation+1);transfer(o,'public',price);costs[bid]+=price
                for r,q in materials.items():move(r,-q)
                project=(day+14,bid,level,o);events['approved']+=1;break
        for f in range(4):
            o=f'faith{f}';faith_profit[f]+=faith_receipts[f]-faith_expenses[f]
            if day%7==0:
                events['faith_levy']+=transfer(o,'public',max(0,faith_profit[f])*faith_rates[f]);faith_profit[f]=0.
                followers=[i for i in alive if people[i]['faith']==f and people[i]['adult']]
                if followers:
                    q=min(max(0,money[o]-pop*.5)*.10,money[o]);i=min(followers,key=lambda i:households[people[i]['home']].cash);money[o]-=q;households[people[i]['home']].cash+=q;events['faith_aid']+=q
        for bid in MAFIA+('B24','B25','B26','B27'):
            history[bid].append(revenue[bid]-costs[bid])
            existing=select(bid)
            if day%30==0 and day>=60 and existing and not (project and project[1]==bid):
                b=existing[0];o=owner_of(b)
                if sum(history[bid][-30:])<0 and money[o]<pop*.5:
                    if b['key'][1]>1:b['key']=(bid,b['key'][1]-1);events['downgrade']+=1
                    else:
                        for r,q in zip(('R01','R02','R03'),C[b['key']][8:11]):move(r,q*.2)
                        buildings.remove(b);events['demolition']+=1
        total=sum(money.values())+sum(h.cash for h in households);assert abs(total-start_money)<1e-6
        assert min(stocks.values())>=0 and min(money.values())>=-1e-7 and min(h.cash for h in households)>=-1e-7 and furniture_stock>=-1e-7
        living=[p for p in people if p['alive']]; hactive=[h for h in households if size(h)]
        spend=Counter()
        for h in households:spend.update(h.spending)
        if household_log is not None:
            for j,h in enumerate(households):
                household_log.append(dict(case=case,population=pop,seed=seed,day=day,household=j,residents=size(h),cash=h.cash,zone=h.zone,arrears=h.arrears,debt=h.debt,income_ema=h.income,furniture=h.furniture,paid_workers=sum(i in personal_pay for i in h.members),gross_wages=sum(personal_pay[i][2] for i in h.members if i in personal_pay),jobs=' | '.join(f'{i}:{personal_pay[i][0]} G{personal_pay[i][1]} {personal_pay[i][2]}' for i in h.members if i in personal_pay),**{f'exp_{k}':h.spending.get(k,0) for k in ('food','premium_meal','water','hygiene','rent','rent_arrears','clothes','furniture','tools','care','bar','casino','brothel','smuggling','culture','donation','loan_repayment','wealth_levy')}))
        metrics.append(dict(budget_crisis=events['budget_crisis'],deferred_jobs=events['deferred_jobs'],official_imports=events['official_imports'],essential_pay=essential_pay,public_delta=money['public']-public_start,external_delta=money['external']-external_start,deaths=n-len(living),mean_hunger=st.mean(people[i]['hunger'] for i in alive),mean_thirst=st.mean(people[i]['thirst'] for i in alive),**{k:events[k] for k in ('smuggle_clandestine','smuggle_formal','smuggle_council','smuggle_food','smuggle_water','smuggle_clothes','smuggle_tools','smuggle_care','faith_levy','faith_aid')},**{f'faith_relation{i}':v for i,v in enumerate(faith_relation)},mafia_influence=influence['mafia'],mafia_ceiling=mcap,mafia_members=len(members),relation=relation,root_influence=influence['root'],**{f'influence_faith{i}':influence[f'faith{i}'] for i in range(4)},**{f'level_{b}':max([x['key'][1] for x in select(b)] or [0]) for b in MAFIA+('B24','B25','B26','B27')},**{k:events[k] for k in ('requests','approved','refusals','ultimatums','demolition','downgrade','root_incident','root_damage','root_donations','mafia_dues','mafia_levy','mafia_distributions','corruption')},case=case,population=pop,seed=seed,day=day,alive=len(living),food=actual_food/n,drink=actual_drink/(n*needs['Boisson']),hygiene=actual_wash/(n*needs['Hygiène']),health=st.mean(p['health'] for p in living) if living else 0,satisfaction=st.mean(p['satisfaction'] for p in living) if living else 0,treasury=money['public'],households=sum(h.cash for h in households),private=sum(money[k] for k in ('market','housing','culture')),religion=sum(money[f'faith{i}'] for i in range(4)),mafia=money['mafia'],external=money['external'],workers=sum(jobs.values()),wages=sum(wages.values()),unfunded_public=unfunded['public'],unfunded_private=sum(unfunded[k] for k in ('market','housing','culture')),unfunded_religion=sum(unfunded[f'faith{i}'] for i in range(4)),unfunded_mafia=unfunded['mafia'],public_wages=wages['public'],private_wages=sum(wages[k] for k in ('market','housing','culture')),religion_wages=sum(wages[f'faith{i}'] for i in range(4)),mafia_wages=wages['mafia'],food_stock=stocks['R05'],fuel_stock=stocks['R04'],metal_stock=stocks['R02'],parts_stock=stocks['R15'],clothing_stock=stocks['R09'],furniture_stock=furniture_stock,tax=tax,solidarity_levy=solidarity_levy,solidarity_aid=solidarity_aid,promotions=promotions,food_benefits=benefit_food,water_benefits=benefit_water,aid_food=aid_food,aid_water=aid_water,lower=sum(size(h) for h in hactive if h.zone=='low'),upper=sum(size(h) for h in hactive if h.zone=='high'),homeless=sum(size(h) for h in hactive if h.zone=='none'),arrears=sum(h.arrears for h in households),debt=sum(h.debt for h in households),moves_up=sum(h.moves_up for h in households),moves_down=sum(h.moves_down for h in households),clothing=st.mean(p['cloth'] for p in living) if living else 0,furniture=st.mean(h.furniture for h in hactive) if hactive else 0,condition=st.mean(b['cond'] for b in buildings),poor_households=sum(h.cash<size(h)*2 for h in hactive),money_error=total-start_money,mafia_debt=loan,crime=crime,opposition=opposition,**{f'cash_{k}':v for k,v in money.items()},**{f'revenue_{k}':revenue[k] for k in ('B23','B24','B25','B26','B27','B28','B30','B31','B43','B45')},**{f'cost_{k}':costs[k] for k in ('B23','B24','B25','B26','B27','B28','B30','B31','B43','B45')},**{k:events[k] for k in ('investment','loan_issued','loan_repaid','loan_overdue','attendance_faith0','attendance_faith1','attendance_faith2','attendance_faith3','bar_visits','casino_visits','casino_rounds','casino_payout','casino_ruin','brothel_visits','bar_low','bar_high','bar_none','casino_low','casino_high','casino_none','brothel_low','brothel_high','brothel_none')},**{f'exp_{k}':spend[k] for k in ('food','premium_meal','water','hygiene','rent','rent_arrears','clothes','furniture','tools','care','bar','casino','brothel','smuggling','culture','donation','loan_repayment','wealth_levy')}))
    return metrics

def write(path,rows):
    with path.open('w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
def main():
    p=argparse.ArgumentParser();p.add_argument('--days',type=int,default=365);p.add_argument('--seeds',type=int,default=10);p.add_argument('--output',type=Path,default=ROOT/'results');a=p.parse_args()
    a.output.mkdir(parents=True,exist_ok=True); daily=[];summary=[];hh=[]
    for case,pop in [('circulaire',60),('circulaire',120),('circulaire',250),('progressif',60),('progressif',250),('progressif_modere',60),('progressif_modere',250)]+[(c,120) for c in POLICIES if c!='circulaire']:
        runs=[run(pop,s,a.days,case,hh if s==0 and pop==120 else None) for s in range(a.seeds)]
        for rows in runs:daily.extend(rows)
        for horizon in sorted({min(x,a.days) for x in (50,180,365)}):
            clipped=[[r for r in rows if r['day']<=horizon] for rows in runs];last=[r[-1] for r in clipped]
            summary.append(dict(case=case,population=pop,horizon=horizon,runs=len(runs),survivors=round(st.mean(r['alive'] for r in last),2),treasury=round(st.mean(r['treasury'] for r in last),2),food=round(100*st.mean(sum(r['food'] for r in rows)/horizon for rows in clipped),1),drink=round(100*st.mean(sum(r['drink'] for r in rows)/horizon for rows in clipped),1),hygiene=round(100*st.mean(sum(r['hygiene'] for r in rows)/horizon for rows in clipped),1),health=round(st.mean(r['health'] for r in last),1),jobs=round(st.mean(r['workers'] for r in last),1),private=round(st.mean(r['private'] for r in last),2),arrears=round(st.mean(r['arrears'] for r in last),2),debt=round(st.mean(r['debt'] for r in last),2),max_money_error=max(abs(r['money_error']) for rows in clipped for r in rows),**{k:round(st.mean(sum(r[k] for r in rows) for rows in clipped),2) for k in last[0] if k.startswith('exp_')}))
    write(a.output/'daily.csv',daily);write(a.output/'summary.csv',summary);write(a.output/'households_seed0.csv',hh);print(json.dumps(summary,indent=2))
if __name__=='__main__':main()
