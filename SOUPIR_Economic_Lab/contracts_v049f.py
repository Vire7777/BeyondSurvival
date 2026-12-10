"""Experimental quotes: ranks are mission-specific in Godot, proxy in Lab."""
import math, json
from pathlib import Path
VALUES=json.loads((Path(__file__).resolve().parents[1]/"game/content/expedition_values.json").read_text())

def estimate(stock, count, mission, priorities=()):
    left=count*15*(.1 if mission=="scout" else 1); capacity=left; goods={}
    def take(keys,budget):
        nonlocal left
        for k in keys:
            a=min(max(0,stock[k]-goods.get(k,0)),budget,left); goods[k]=goods.get(k,0)+a; left-=a; budget-=a
    first=[k for k in stock if k in priorities]; other=[k for k in stock if k not in priorities]
    if first: take(first,capacity*.8); take(other,capacity*.2)
    take(first+other,left)
    return sum(v*VALUES[k] for k,v in goods.items())

def quote(pool, count, preferred, danger, mission, stock=None, priorities=()):
    team=sorted(pool,key=lambda i:(abs(pool[i]-preferred),-pool[i]))[:min(6,count)]
    factor={'scout':.7,'harvest':1,'dig':1.3}[mission]
    rates=[math.ceil((2+pool[i])*(1+danger*.1)*factor) for i in team]
    chance=min(.98,1-math.exp(-sum(.6+pool[i]*.25 for i in team)/max(.1,danger*factor)))
    return dict(team=team,rates=rates,cost=sum(rates),chance=chance,preferred=preferred,value=estimate(stock,len(team),mission,priorities) if stock is not None else None)

def recommend(pool,danger,mission,stock=None,priorities=()):
    options=[quote(pool,n,r,danger,mission,stock,priorities) for n in range(1,min(6,len(pool))+1) for r in range(6)]
    return min((q for q in options if q['chance']>=.75 and (mission=='scout' or stock is None or q['value']>q['cost'])),key=lambda q:q['cost'],default=None)
