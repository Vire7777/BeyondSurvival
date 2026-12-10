import unittest,random
from collections import defaultdict
from aspirations_v048 import generate,consume
from households import Household
from viability_v049b import run
class Corrections(unittest.TestCase):
 def test_unavailable_primary_and_secondary(self):
  rng=random.Random(1); p=generate(rng); p.tool=0;p.dream='premium'; h=Household(20,[1],0,0,0); a={'public':0}; m=defaultdict(float)
  consume(h,{1:p},a,{'premium':[10,'public']},rng,10,False,m,{1:'worker'})
  self.assertGreaterEqual(a['public'],7);self.assertEqual(m['secondary_unmet'],1)
 def test_open(self):
  x=run(60,1,50);self.assertEqual(x['unmodelled_recovery'],0);self.assertEqual(x['mint'],0);self.assertEqual(x['retail_imports'],0)
