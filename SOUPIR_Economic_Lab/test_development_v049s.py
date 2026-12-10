import unittest
from development_v049s import candidates, manufacture
from viability_v049b import SPEC,run
from types import SimpleNamespace
class Development(unittest.TestCase):
 def test_upgrade(self):
  self.assertIn(('B02',0,2),[x[:3] for x in candidates(SPEC,{'B02':[1]},{'B02':1})])
 def test_material_limit(self):
  stock={'wood':3}; supply=SimpleNamespace(stock={'furniture':0})
  self.assertEqual(manufacture(stock,supply,'furniture',5,{'wood':3},10),1)
  self.assertEqual(stock['wood'],0)
 def test_active(self):
  r=run(60,1,30,active=True); self.assertGreater(r['projects'],0);self.assertGreater(r['made_furniture'],0);self.assertEqual(r['mint'],0);self.assertEqual(r['religion_cash'],0)
if __name__=='__main__':unittest.main()
