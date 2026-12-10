import unittest
from viability_v043 import run
class TestV043(unittest.TestCase):
 def test_reproducible(self): self.assertEqual(run(60,2,50),run(60,2,50))
 def test_bounds(self):
  for t in (40,60,80):
   r=run(t,3,180,growth=10)
   self.assertLessEqual(r['peak'],500); self.assertLessEqual(r['upper'],12); self.assertGreaterEqual(r['treasury'],0); self.assertEqual(r['pop'],68)
 def test_cost(self): self.assertGreaterEqual(run(60,3,50,48)['unpaid'],0)
 def test_returns(self):
  r=run(60,3,50); self.assertLessEqual(r['returns'],16); self.assertLessEqual(r['failures'],r['returns'])
