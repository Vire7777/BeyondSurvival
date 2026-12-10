"""SOUPIR Economic Lab v0.2 : banc d'essai indépendant de Godot."""
import argparse, csv, json, random, statistics, math
from collections import defaultdict
from pathlib import Path
from careers import salary,grade,benefit,role_at,employer
ROOT=Path(__file__).resolve().parent
D=json.loads((ROOT/'catalogue.json').read_text(encoding='utf-8'))
C={(r[0],r[1]):r for r in D['Configurations']}
R={r[0]:r[3] for r in D['Ressources'] if r[0]!='R16'}
F=defaultdict(lambda:defaultdict(list))
for b,l,m,res,d,q,*_ in D['Flux']: F[b,l][m].append((res,d,q))
needs={r[0]:r[1] for r in D['Besoins']}
def clamp(x): return max(0,min(100,x))
def run(pop,seed,days,case):
    rng=random.Random(seed)
    # Patrimoines séparés. Les ménages regroupent adultes et dépendants.
    adults=int(pop*.65); hhs=max(1,adults//2)
    people=[dict(adult=i<adults,home=i%hhs,health=100.,hygiene=85.,hunger=0.,thirst=0.,alive=True,skill=rng.uniform(.8,1),satisfaction=70.) for i in range(pop)]
    wallets=[float(30+pop/hhs*12) for _ in range(hhs)]
    money={'public':15.*pop,'external':100.*pop,'private':0.,'religion':0.,'mafia':0.}
    if case in ('mixed','reform_mixed'):
        for owner,per in [('private',4),('religion',2),('mafia',3)]:
            money[owner]=per*pop
            wallets=[w-per*pop/hhs for w in wallets]
    xp=defaultdict(int); assignments={}; career_events=0
    start_money=sum(money.values())+sum(wallets)
    stocks={r:0. for r in R}
    stocks.update(R05=pop*4.,R06=pop*6.,R20=pop*6.,R04=pop*.85,R01=pop*1.8,R02=pop*.75,R03=pop*2,R15=pop*.3,R10=pop*.375,R11=pop*.25,R18=pop*.1,R08=pop*.2,R19=pop*.1,R09=pop*.25)
    buildings=[{'key':(b,l),'cond':100.,'workers':[]} for p,b,l,n,*_ in D['Scénarios'] if p==pop for _ in range(n)]
    if case in ('mixed','reform_mixed'):
        buildings.extend({'key':(b,1),'cond':100.,'workers':[]} for b in ('B19','B24','B30','B31'))
    # Nominal plans assume existing buildings, not construction paid at J1.
    order=['B06','B07','B09','B10','B29','B17','B15','B20','B01','B08','B11','B13','B14','B18','B39','B21','B22','B12']
    buildings.sort(key=lambda b: order.index(b['key'][0]) if b['key'][0] in order else 99)
    pending=[]; external_stock={r:pop*20 for r in R}; metrics=[]
    flow_errors=0
    def stock_move(r,q):
        nonlocal flow_errors
        stocks[r]+=q
        if stocks[r]<-1e-7: flow_errors+=1; raise AssertionError((r,stocks[r]))
        stocks[r]=max(0,stocks[r])
    def transfer(src,dst,q):
        q=max(0,min(q,money[src])); money[src]-=q;money[dst]+=q;return q
    def recipe(b,mode,scale):
        recipe=F[b['key']].get(mode,[])
        x=max(0,scale)
        for r,d,q in recipe:
            if d=='entrée' and q: x=min(x,stocks[r]/q)
        for r,d,q in recipe:
            if d=='entrée': stock_move(r,-q*x)
        for r,d,q in recipe:
            if d=='sortie': stock_move(r,q*x)
        return x
    for day in range(1,days+1):
        alive=[i for i,p in enumerate(people) if p['alive']]; n=len(alive)
        if not n: break
        # Arrivées avec risque, financement prélevé au départ.
        for eta, r, qty,cost in pending[:]:
            if eta<=day:
                if rng.random()>=.1: stock_move(r,qty)
                pending.remove((eta,r,qty,cost))
        # Main d'œuvre : priorité aux services vitaux, absence sanitaire, salaires réels.
        workers=[i for i in alive if people[i]['adult'] and people[i]['health']>35 and rng.random()<.97]
        rng.shuffle(workers); wages=0.; paid_workers=0
        available=set(workers); new_assignments={}; entitlements={}; promotions=0
        wage_by={k:0. for k in money}; worker_by={k:0 for k in money}
        paid_grades=[]; income_tax=0.
        for bi,b in enumerate(buildings):
            c=C[b['key']]; slots=c[6]; employed=[]
            owner=employer(c[0],c[17]); b['owner']=owner
            for slot in range(slots):
                role=role_at(c,slot); key=(bi,slot)
                old=assignments.get(key)
                eligible=[i for i in workers if i in available]
                if not eligible: break
                i=old if old in available else max(eligible,key=lambda j:xp[j,role])
                g=grade(role,xp[i,role]); wage=salary(role,xp[i,role])
                if money[owner]+1e-9<wage: continue
                available.remove(i);new_assignments[key]=i
                tax=wage*.15 if case in ('reform','reform_mixed') else 0
                money[owner]-=wage;wallets[people[i]['home']]+=wage-tax;money['public']+=tax;wages+=wage
                income_tax+=tax
                wage_by[owner]+=wage;worker_by[owner]+=1;employed.append(i)
                entitlements[i]=(owner,*benefit(role,g))
                xp[i,role]+=1; promotions+=grade(role,xp[i,role])>g
                paid_grades.append(g+1)
            paid_workers+=len(employed)
            b['scale']=(sum(people[i]['skill']*people[i]['health']/100 for i in employed)/slots if slots else 1)*b['cond']/100
        assignments.update(new_assignments)
        career_events+=promotions
        def select(bid):return [b for b in buildings if b['key'][0]==bid]
        def cap(bid):return sum(C[b['key']][4]*b['scale'] for b in select(bid))
        # Eau brute : événement sécheresse/collecte perturbée.
        for b in select('B06'):
            factor=rng.uniform(.85,1.05)*(.25 if case=='hygiene' and 10<=day<=20 else .05 if case=='hygiene_severe' and 10<=day<=30 else 1)
            recipe(b,'collecte',b['scale']*min(1,factor))
        raw_cap=sum(C[b['key']][4]*2 for b in select('B06'))
        stocks['R20']=min(stocks['R20'],raw_cap)
        # Filtrer en priorité pour la boisson et la production utile plutôt que tout le stock.
        target=n*needs['Boisson']*2+n*needs['Cuisine']+sum(C[b['key']][4]*.25 for b in select('B09'))+sum(C[b['key']][4]*.5 for b in select('B39'))
        for b in select('B07'):
            recipe(b,'filtration',min(b['scale'],max(0,target-stocks['R06'])/C[b['key']][4]))
        drink_by={}; water_benefits=0.; water_revenue=0.
        water_price=.4 if case in ('paid_water','reform','reform_mixed') else 0.
        water_order=alive[:];rng.shuffle(water_order)
        water_fraction=min(1.,stocks['R06']/(n*needs['Boisson']))
        for i in water_order:
            owner,_,right=entitlements.get(i,('public',0,0))
            h=people[i]['home']; need=needs['Boisson']; allot=min(right,need*water_fraction,stocks['R06'])
            if owner!='public':
                allot=min(allot,money[owner]/water_price) if water_price else allot
                transfer(owner,'public',allot*water_price)
            water_benefits+=allot;stock_move('R06',-allot)
            buy=min(need*water_fraction-allot,stocks['R06'])
            if water_price: buy=min(buy,wallets[h]/water_price)
            wallets[h]-=buy*water_price; money['public']+=buy*water_price;water_revenue+=buy*water_price
            stock_move('R06',-buy);drink_by[i]=(allot+buy)/need
        drink=sum(drink_by.values())/n
        wash=min(1,stocks['R20']/(n*needs['Hygiène']));stock_move('R20',-wash*n*needs['Hygiène'])
        # Alimentation / industrie : production limitée par stocks et présence.
        for bid,mode in [('B09','élevage'),('B11','chasse'),('B11','cuir supplémentaire'),('B13','bois'),('B14','collecte locale'),('B14','Rondes'),('B15','pièces'),('B18','remèdes'),('B39','jardin'),('B12','outils'),('B12','armes'),('B12','armures')]:
            for b in select(bid):
                scale=b['scale']*({'outils':.6,'armes':.25,'armures':.15}.get(mode,1))
                if bid in ('B09','B11','B39') and mode!='cuir supplémentaire':
                    scale=min(scale,max(0,n*5-stocks['R05'])/max(1,C[b['key']][4]))
                recipe(b,mode,scale)
        # Repas servis : achats ménages, subvention d'urgence pour insolvables.
        served=0.; food_price={'low_price':.65,'bastion_price':1.,'reform':2.,'reform_mixed':2.}.get(case,1.5)
        demand=n
        for b in select('B10')+select('B29'):
            max_meals=C[b['key']][4]
            actual=recipe(b,'repas',min(b['scale'],max(0,demand-served)/max_meals))
            served+=actual*max_meals
        fed=min(1,served/n)
        order_people=alive[:];rng.shuffle(order_people)
        order_people.sort(key=lambda i:i not in entitlements)
        paid=0.; free=0.; remaining=served; food_benefits=0.
        for i in order_people:
            p=people[i]; portion=min(1,remaining);h=p['home']
            owner,right,_=entitlements.get(i,('public',0,0))
            covered=min(portion,right)
            if owner!='public':
                covered=min(covered,money[owner]/food_price)
                transfer(owner,'public',covered*food_price)
            cost=food_price*(portion-covered)
            if case=='no_aid' and wallets[h]<cost:
                portion=covered+min(portion-covered,wallets[h]/food_price)
                cost=food_price*(portion-covered)
            remaining-=portion;food_benefits+=covered
            if wallets[h]>=cost-1e-9:
                wallets[h]-=cost;money['public']+=cost;paid+=cost
            else:free+=portion-covered
            drink_i=drink_by[i]
            p['hunger']=clamp(p['hunger']+12*(1-portion)-8*portion)
            p['thirst']=clamp(p['thirst']+16*(1-drink_i)-10*drink_i)
            p['hygiene']=clamp(p['hygiene']+7*wash-10*(1-wash))
            disease=(p['hygiene']<45 and rng.random()<.12)
            p['health']=clamp(p['health']+(.6 if portion>=.99 and drink_i>=.99 else 0)-.12*p['hunger']-.18*p['thirst']-(3 if disease else 0))
            p['satisfaction']=clamp(p['satisfaction']+.3-2*(1-portion)-2*(1-drink_i)-.7*(1-wash))
        served-=remaining;fed=served/n
        # Transactions facultatives, finances de chaque organisation distinctes.
        service_revenue={k:0. for k in money}
        if case in ('mixed','reform_mixed'):
            for bid,price,owner in [('B19',2,'private'),('B24',1,'religion'),('B30',2,'mafia'),('B31',2,'mafia')]:
                # B19 vend des rations existantes; B24 dons; B30/B31 visite de loisir agrégée, sans pari.
                limit=int(cap(bid)); candidates=wallets[:]
                for h in range(hhs):
                    if limit<=0:break
                    if wallets[h]>=price+3*food_price and rng.random()<.25:
                        if bid=='B19':
                            if stocks['R05']<1:break
                            # Achat du stock public puis revente privée.
                            if money[owner]<1:continue
                            transfer(owner,'public',1);stock_move('R05',-1)
                        wallets[h]-=price;money[owner]+=price;service_revenue[owner]+=price;limit-=1
        ill=sorted((i for i in alive if people[i]['health']<85),key=lambda i:people[i]['health'])
        treated=0; care_revenue=0.
        for b in select('B17'):
            q=C[b['key']][4]; actual=recipe(b,'soins',min(b['scale'],len(ill)/q))
            for _ in range(min(len(ill),int(actual*q))):
                i=ill.pop(0)
                if case=='paid_care' and wallets[people[i]['home']]>=2:
                    wallets[people[i]['home']]-=2;money['public']+=2;care_revenue+=2
                people[i]['health']=clamp(people[i]['health']+8);treated+=1
        for i in alive:
            if people[i]['health']<=0:people[i]['alive']=False
        # Maintenance réelle (priorité déjà ordonnée) ; pas de création de pièces.
        maintenance=0.
        for b in buildings:
            need=C[b['key']][14]; actual=min(need,stocks['R15'])
            if b['owner']!='public':
                actual=min(actual,money[b['owner']]/R['R15'])
                transfer(b['owner'],'public',actual*R['R15'])
            stock_move('R15',-actual);maintenance+=actual
            b['cond']=clamp(b['cond']+(1 if actual>=need-1e-9 else -1))
        # Expéditions abstraites : budget et stock extérieur finis, paiement au retour.
        # Ce prototype utilise plutôt des achats externes ; B20 n'est pas encore simulé.
        # Export limité par une demande extérieure et des fonds réels.
        for r,keep,limit in [('R05',n*3,n*.35),('R01',n,10),('R09',n*.2,3),('R08',n*.1,5)]:
            qty=min(max(0,stocks[r]-keep),limit,money['external']/max(.01,R[r]*.8))
            stock_move(r,-qty);transfer('external','public',qty*R[r]*.8)
        # Import via une route simplifiée de commerce, pas une capacité B36 implémentée.
        for r,target in [('R04',n*1.2),('R15',sum(C[b['key']][14] for b in buildings)*5),('R02',n*.4),('R10',n*.12)]:
            transit=sum(q for _,rr,q,_ in pending if rr==r)
            qty=min(max(0,target-stocks[r]-transit),external_stock[r],money['public']/R[r])
            if case=='commerce' and 10<=day<=25: qty=0
            if qty>0.5 and money['public']-qty*R[r]>=n*.5:
                cost=qty*R[r];transfer('public','external',cost);external_stock[r]-=qty;pending.append((day+rng.randint(2,5),r,qty,cost))
        total=sum(money.values())+sum(wallets)
        assert abs(total-start_money)<1e-6,(total,start_money)
        assert min(stocks.values())>=0 and min(money.values())>=-1e-7 and min(wallets)>=-1e-7
        metrics.append(dict(case=case,population=pop,seed=seed,day=day,served=served,alive_start=n,alive=sum(p['alive'] for p in people),food_coverage=fed,drink_coverage=drink,hygiene_coverage=wash,mean_health=statistics.mean(p['health'] for p in people),mean_hygiene=statistics.mean(p['hygiene'] for p in people),treasury=money['public'],households=sum(wallets),external=money['external'],money_error=total-start_money,workers=paid_workers,wages=wages,public_wages=wage_by['public'],private_wages=wage_by['private'],religion_wages=wage_by['religion'],mafia_wages=wage_by['mafia'],private_cash=money['private'],religion_cash=money['religion'],mafia_cash=money['mafia'],private_workers=worker_by['private'],religion_workers=worker_by['religion'],mafia_workers=worker_by['mafia'],promotions=promotions,total_promotions=career_events,mean_grade=statistics.mean(paid_grades) if paid_grades else 0,food_benefits=food_benefits,water_benefits_l=water_benefits,water_revenue=water_revenue,income_tax=income_tax,care_revenue=care_revenue,private_revenue=service_revenue['private'],religion_revenue=service_revenue['religion'],mafia_revenue=service_revenue['mafia'],meal_revenue=paid,free_meals=free,treated=treated,condition=statistics.mean(b['cond'] for b in buildings),maintenance=maintenance,food_stock=stocks['R05'],raw_water=stocks['R20'],potable=stocks['R06'],parts=stocks['R15'],fuel=stocks['R04'],metal=stocks['R02']))
    return metrics
def main():
    parser=argparse.ArgumentParser();parser.add_argument('--days',type=int,default=50);parser.add_argument('--seeds',type=int,default=10);parser.add_argument('--output',type=Path,default=ROOT/'results');a=parser.parse_args()
    assert a.days>0 and a.seeds>0
    a.output.mkdir(parents=True,exist_ok=True)
    daily=[]; summaries=[]
    for case,pop in [('standard',60),('standard',120),('standard',250),('hygiene',120),('commerce',120),('no_aid',120),('low_price',120),('hygiene_severe',120),('bastion_price',120),('paid_water',120),('paid_care',120),('mixed',120),('reform',120),('reform_mixed',120)]:
        runs=[run(pop,seed,a.days,case) for seed in range(a.seeds)]
        for rows in runs: daily.extend(rows)
        last=[rows[-1] for rows in runs]
        summaries.append(dict(case=case,population=pop,runs=len(runs),survivors=round(statistics.mean(r['alive'] for r in last),2),food=round(statistics.mean(r['food_coverage'] for rows in runs for r in rows)*100,1),drink=round(statistics.mean(r['drink_coverage'] for rows in runs for r in rows)*100,1),hygiene=round(statistics.mean(r['hygiene_coverage'] for rows in runs for r in rows)*100,1),treasury=round(statistics.mean(r['treasury'] for r in last),1),condition=round(statistics.mean(r['condition'] for r in last),1),health=round(statistics.mean(r['mean_health'] for r in last),1),free_meal_share=round(sum(r['free_meals'] for rows in runs for r in rows)/max(1,sum(r['served'] for rows in runs for r in rows))*100,1),households=round(statistics.mean(r['households'] for r in last),1),min_hygiene=round(min(r['mean_hygiene'] for rows in runs for r in rows),1),promotions=round(statistics.mean(r['total_promotions'] for r in last),1),mean_grade=round(statistics.mean(r['mean_grade'] for r in last),2),private_cash=round(statistics.mean(r['private_cash'] for r in last),1),religion_cash=round(statistics.mean(r['religion_cash'] for r in last),1),mafia_cash=round(statistics.mean(r['mafia_cash'] for r in last),1),food_benefits=round(statistics.mean(r['food_benefits'] for rows in runs for r in rows),1),max_money_error=max(abs(r['money_error']) for rows in runs for r in rows)))
    for fn,rows in [('daily.csv',daily),('summary.csv',summaries)]:
        with (a.output/fn).open('w',newline='',encoding='utf-8') as f:
            writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
    print(json.dumps(summaries,indent=2))
if __name__=='__main__':main()
