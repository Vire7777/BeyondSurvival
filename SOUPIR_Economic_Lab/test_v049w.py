import unittest
from viability_v049b import run
class IndividualTests(unittest.TestCase):
 def test_audit(self):
  r=run(60,1,30,active=True)
  self.assertAlmostEqual(r['meal_shortage'],r['meal_stockout']+r['meal_insolvent'])
  self.assertAlmostEqual(r['water_shortage'],r['water_stockout']+r['water_insolvent'])
  self.assertEqual(r['privation_deaths'],sum(r['death_'+k] for k in ('mixed','hunger','thirst')))
  self.assertEqual(r['mint'],0)
if __name__=='__main__':unittest.main()
