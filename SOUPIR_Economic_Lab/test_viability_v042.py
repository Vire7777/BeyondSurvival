import unittest
from viability_v042 import ranks,run,EFF
class TestViability(unittest.TestCase):
 def test_ranks(self):
  self.assertEqual(ranks(100),[30,35,20,10,5]); self.assertAlmostEqual(EFF,.855)
  for n in range(1,101): self.assertEqual(sum(ranks(n)),n)
 def test_scenarios(self):
  self.assertGreater(run(40,1,365)['meal_shortage'],0)
  self.assertEqual(run(60,1,365)['meal_shortage'],0)
  self.assertGreater(run(60,1,365,growth=.1)['meal_shortage'],0)
 def test_storage(self):
  for t in (40,60,80): self.assertLessEqual(run(t,1,365)['peak_storage'],500)
 def test_reproducibility(self): self.assertEqual(run(60,1,50),run(60,1,50))
