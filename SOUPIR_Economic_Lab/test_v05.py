import unittest
from itertools import combinations
from evolve import MAFIA,eligible,ceiling,drift
from lab import run
class TestEvolution(unittest.TestCase):
 def test_villa(self):
  for c in combinations(MAFIA[:4],3):self.assertTrue(eligible('B45',dict.fromkeys(c,1)))
  self.assertFalse(eligible('B45',{'B28':3,'B31':3}))
 def test_drift(self):
  self.assertLess(drift(2,20),20);self.assertGreater(drift(20,5),5);self.assertLessEqual(ceiling(dict.fromkeys(MAFIA,3)),80)
 def test_normal(self):
  rows=run(120,0,180,'solidarite',regime='cooperative');self.assertTrue(all(rows[0]['level_'+b]==0 for b in MAFIA));self.assertGreater(sum(r['investment'] for r in rows),0)
  for r in rows:self.assertLess(abs(r['money_error']),1e-6)
 def test_ban(self):
  rows=run(120,0,50,'solidarite',regime='ban');self.assertEqual(sum(r['investment'] for r in rows),0);self.assertGreater(sum(r['root_donations'] for r in rows),0)
