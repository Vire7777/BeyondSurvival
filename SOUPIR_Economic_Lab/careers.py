"""Grilles quotidiennes, tirées du candidat Bastion ou extrapolées."""
import csv
from pathlib import Path
# rôle: (salaires par grade, source/comparateur, rations, eau L)
J={
'clerk':([4,6,8,11,15],'Bastion — registres entrepôt',1,0),
'guard':([5,9,14,20],'Dernière grille garde validée',1,0),
'porter':([4,6,8,11,15],'Extrapolation — manutention entrepôt',1,0),
'storekeeper':([4,6,8,11,15],'Bastion — entrepôt',1,0),
'insectKeeper':([5,7,9,12],'Bastion — insectes',1,0),
'cook':([5,7,9,12,16],'Bastion — cuisine',1,1),
'server':([5,7,9,12,16],'Extrapolation — cuisine',1,1),
'blacksmith':([5,7,10,14,18],'Bastion — forge',1,0),
'rondeCutter':([6,8,11,15,19],'Bastion — coupe des rondes (comparateur atelier bois)',1,1),
'myceliumWorker':([5,7,10,13,17],'Bastion — presse (comparateur jardin mycélien)',1,0),
'repairer':([6,8,11,15,19],'Bastion — réparation',1,0),
'mechanic':([6,8,11,15,19],'Extrapolation — réparation',1,0),
'medic':([4,6,8,11,15],'Bastion candidat — soins (benchmark non final)',1,0),
'pharmacist':([5,7,9,12,16],'Bastion — pharmacie',1,0),
'vendor':([4,6,8,11,15],'Bastion — marché',1,0),
'scout':([6,9,13,18],'Extrapolation — garde/coursier',1,1),
'caretaker':([4,6,8,11,15],'Extrapolation — manutention',1,0),
'priest':([6,9,12,16,20],'Extrapolation — administration qualifiée',1,0),
'smuggler':([6,9,13,18],'Extrapolation — coursier/garde',1,0),
'artist':([5,7,10,14,18],'Extrapolation — artisan',1,0),
'teacher':([6,8,11,15,19],'Extrapolation — technicien',1,0),
'chemist':([6,9,13,18,23],'Extrapolation — pharmacie spécialisée',1,0),
'official':([7,10,14,19,24],'Extrapolation — administration qualifiée',1,0),
'courier':([6,8,11],'Bastion — coursier',1,0),
'servant':([4,6,8,11,15],'Extrapolation — service',1,0),
'administration mafieuse':([6,9,13,18,23],'Extrapolation — administration qualifiée',1,0),
}
J={r:([pay[0]+i*(i+1)//2 for i in range(len(pay))],src,food,water) for r,(pay,src,food,water) in J.items()}
THRESHOLDS=[0,10,25,50,90]
def grade(role,xp): return min(len(J[role][0])-1,sum(xp>=v for v in THRESHOLDS)-1)
def salary(role,xp): return J[role][0][grade(role,xp)]
def benefit(role,g):
    _,_,food,water=J[role]
    # Les droits supplémentaires sont plafonnés à la ration quotidienne dans ce Lab.
    return (2 if (role in ('cook','server') and g>=3) or (role=='guard' and g>=2) else food), (water if role!='vendor' else (2 if g==0 else 0))
def employer(bid,ownership):
    if 'Pègre' in ownership:return 'mafia'
    if 'religieuse' in ownership:return 'religion'
    if 'Privé' in ownership:return 'private'
    return 'public'
def roles(c): return [r.strip() for r in c[7].split(',')] if c[6] else []
def role_at(c,i): return roles(c)[i%len(roles(c))]
def write_tables(root):
    with (root/'grilles_salaires.csv').open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.writer(f,delimiter=';');w.writerow(['Métier','Grade','XP jours','Salaire/j','Ration droit/j','Eau L/j','Provenance'])
        for r,(pay,src,_,_) in J.items():
            for g,p in enumerate(pay):w.writerow([r,g+1,THRESHOLDS[g],p,*benefit(r,g),src])
