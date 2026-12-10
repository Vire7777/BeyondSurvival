from careers import J, THRESHOLDS
from scipy.optimize import linear_sum_assignment
from viability_v042 import ranks
HOURS=(0,80,200,360,560,800)
DOMAINS=sorted(J)
def history(rng, rank):
    skills={r:rng.randrange(1,80) for r in rng.sample(DOMAINS,3)}
    if rank: skills[rng.choice(list(skills))]=rng.randrange(HOURS[rank],HOURS[rank+1])
    return skills
def initial(rng,n):
    levels=[i for i,k in enumerate(ranks(n)) for _ in range(k)]; rng.shuffle(levels)
    return {i:history(rng,k) for i,k in enumerate(levels)},levels
def match(ids,slots,skills):
    if not ids or not slots:return []
    a,b=linear_sum_assignment([[skills[i].get(role,0) for _,role in slots] for i in ids],maximize=True)
    return [(ids[i],slots[j]) for i,j in zip(a,b)]
def xp(skills,i,role):return skills.get(i,{}).get(role,0)/8


def recruit_unemployed(ids, slots, skills, jobs, scouts, busy=()):
    excluded=set(jobs)|set(scouts)|set(busy)
    return match([i for i in ids if i not in excluded], slots, skills)
