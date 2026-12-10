import unittest
from viability_v049b import eligible_workers, run
class Recruitment(unittest.TestCase):
 def test_all_unemployed(self):
  self.assertEqual(eligible_workers([1,2,3,4],{1:"cook",2:"scout"},[2]),[2,3,4])
 def test_busy(self):
  self.assertEqual(eligible_workers([1,2,3],{},[1],busy=[1,3]),[2])
 def test_open(self):
  x=run(60,1,30); self.assertEqual(x["mint"],0); self.assertEqual(x["exports"],0); self.assertGreater(x["returns"],0)
