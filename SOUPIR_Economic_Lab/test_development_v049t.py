import unittest
from development_v049t import prioritized
from viability_v049b import SPEC,run
class Priority(unittest.TestCase):
 def test_primary(self):
  self.assertEqual({x[0] for x in prioritized(SPEC,{}, {'B02':1,'B12':999,'B32':999})},{'B02'})
 def test_secondary(self):
  self.assertEqual({x[0] for x in prioritized(SPEC,{}, {'B02':0,'B12':1,'B32':999})},{'B12'})
 def test_other(self):
  self.assertEqual({x[0] for x in prioritized(SPEC,{}, {'B02':0,'B32':1})},{'B32'})
 def test_run(self):
  r=run(60,1,30,active=True);self.assertGreater(r['projects'],0);self.assertEqual(r['mint'],0)
if __name__=='__main__':unittest.main()
