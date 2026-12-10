import unittest
from region_v049 import Cell, CAT, REGEN
from contracts_v049f import recommend
class Burned(unittest.TestCase):
 def test_poverty(self):
  self.assertLess(sum(CAT['burned_plains']['stock'].values()),sum(CAT['plains']['stock'].values())*.25)
  self.assertLess(sum(CAT['burned_forest']['stock'].values()),sum(CAT['forest']['stock'].values())*.25)
 def test_regeneration(self):
  for terrain in ('burned_plains','burned_forest'):
   c=Cell(terrain); c.stock=dict.fromkeys(c.stock,0); c.regenerate(10)
   for k,v in c.stock.items(): self.assertAlmostEqual(v,CAT[terrain]['stock'][k]*REGEN.get(k,0))
 def test_exhausted(self):
  c=Cell('burned_forest'); c.visit('scout',1,0); self.assertEqual(sum(c.visit('harvest',2,1000).values()),70); self.assertIsNone(recommend(dict.fromkeys(range(6),5),3,'harvest',c.stock))
if __name__=='__main__': unittest.main()
