import unittest
from storage_v049q import room,DEFAULT,choose
from expeditions_v049b import Region
from viability_v049b import run
class Storage(unittest.TestCase):
 def test_quota(self):
  self.assertEqual(sum(DEFAULT.values()),100);self.assertEqual(room('R01',{'R01':120}),30);self.assertEqual(room('R01',{'R01':160}),0)
 def test_full(self): self.assertEqual(room('R01',{'R02':1000}),0)
 def test_scout(self):
  r=Region(1);p,m,k=choose(r,1,{},50);self.assertEqual(m,'scout');self.assertIn('R05.raw',k)
 def test_food(self):
  r=Region(1);p=next(p for p,c in r.cells.items() if c.terrain=='plains');r.cells[p].visit('scout',1,0);r.missions_done=1
  self.assertEqual(choose(r,2,{},50)[1:],('harvest',('R05.raw',)))
 def test_run(self):
  x=run(60,1,30);self.assertGreater(x['discovered'],0);self.assertEqual(x['mint'],0);self.assertEqual(x['retail_imports'],0)
