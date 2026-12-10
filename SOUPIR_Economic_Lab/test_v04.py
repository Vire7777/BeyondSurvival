import unittest
from lab import run
class TestOrganizations(unittest.TestCase):
 def test_shared_accounts(self):
  rows=run(120,0,50,'solidarite',full=True)
  for r in rows:
   self.assertAlmostEqual(r['religion'],sum(r['cash_faith'+str(i)] for i in range(4)))
   self.assertEqual(r['mafia'],r['cash_mafia'])
   self.assertLess(abs(r['money_error']),1e-6)
  self.assertGreater(sum(r['revenue_B23'] for r in rows),0)
 def test_ban(self):
  rows=run(120,0,50,'solidarite',full=True,regime='ban')
  for r in rows:
   self.assertEqual(r['loan_issued'],0)
   self.assertEqual(r['investment'],0)
