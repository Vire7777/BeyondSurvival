"""Strict need tiers; no lower tier spending while a higher tier is unmet."""
from development_v049s import candidates
PRIMARY=frozenset(('B02','B03','B06','B07','B09','B10','B17','B18'))
SECONDARY=frozenset(('B11','B12','B13','B14','B15','B08'))
def tier(bid): return 0 if bid in PRIMARY else 1 if bid in SECONDARY else 2

def prioritized(spec,levels,needs):
    positive={b:s for b,s in needs.items() if s>0}
    if not positive:return
    first=min(map(tier,positive))
    yield from candidates(spec,levels,{b:s for b,s in positive.items() if tier(b)==first})
