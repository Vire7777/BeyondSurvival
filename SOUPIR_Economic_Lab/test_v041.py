import unittest
from lab import run
class TestIndividualConsumption(unittest.TestCase):
 def test_rounds_and_accounts(self):
  rows=run(120,0,50,'solidarite',full=True)
  self.assertGreater(sum(r['casino_rounds'] for r in rows),sum(r['casino_visits'] for r in rows))
  self.assertGreater(sum(r['bar_visits'] for r in rows),0)
  for r in rows:
   self.assertAlmostEqual(r['revenue_B30'],sum(r['casino_'+z] for z in ('low','high','none')))
   self.assertLess(abs(r['money_error']),1e-6)
 def test_banned(self):
  rows=run(120,0,30,'solidarite',full=True,regime='ban')
  self.assertEqual(sum(r['casino_rounds']+r['bar_visits']+r['brothel_visits'] for r in rows),0)
