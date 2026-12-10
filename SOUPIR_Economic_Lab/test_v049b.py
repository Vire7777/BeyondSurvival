import unittest
from expeditions_v049b import Region
from households import Household
from viability_v049b import run
class Tests(unittest.TestCase):
 def test_contract(self):
  r=Region(1); p=next(iter(r.cells)); a={'public':100,'escrow':0}; h={1:Household(0,[1],0,0,0)}
  self.assertFalse(r.launch(p,'harvest',1,[1],10,a))
  self.assertTrue(r.launch(p,'scout',1,[1],10,a)); self.assertEqual(h[1].cash,0)
  self.assertFalse(r.launch(p,'scout',1,[1],10,a))
  self.assertIsNotNone(r.advance(100,a,h)); self.assertEqual(h[1].cash,10);self.assertEqual(a['escrow'],0)
 def test_gate_and_growth(self):
  x=run(60,1,30); self.assertEqual(x['exports'],0);self.assertEqual(x['retail_imports'],0);self.assertGreater(x['pop'],50);self.assertGreater(x['immigration'],0);self.assertEqual(x['mint'],0)
 def test_determinism(self):
  self.assertEqual(run(60,2,10),run(60,2,10))
 def test_team(self):
  r=Region(1);p=next(iter(r.cells));a={'public':100,'escrow':0}
  self.assertFalse(r.launch(p,'scout',1,list(range(7)),10,a));self.assertFalse(r.launch(p,'scout',1,[1],101,a))
if __name__=='__main__':unittest.main()
