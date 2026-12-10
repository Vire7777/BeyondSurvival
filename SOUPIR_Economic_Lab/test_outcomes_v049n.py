import unittest,random
from outcomes_v049n import resolve
from expeditions_v049b import Region
from households import Household
class Tests(unittest.TestCase):
 def test_calibration(self):
  rng=random.Random(12); results=[resolve(rng,.75,4,range(4)) for _ in range(10000)]
  self.assertLess(abs(sum(x[0] in ('success','exceptional') for x in results)/10000-.75),.02)
  self.assertTrue(any(x[0]=='partial' and x[1]>0 for x in results))
  self.assertTrue(any(x[0]=='failure' and len(x[2])==4 for x in results))
 def test_escrow(self):
  r=Region(1); p=next(iter(r.cells)); a={'public':100,'escrow':0}; h={1:Household(0,[1],0,0,0)}
  q={'chance':0,'rates':[10]}; self.assertTrue(r.launch(p,'scout',1,[1],10,a,quote=q));r.advance(100,a,h)
  self.assertEqual(a['escrow'],0);self.assertAlmostEqual(a['public']+h[1].cash,100)
  self.assertEqual(r.experience.get(1,0),0 if 1 in r.dead else 4)
