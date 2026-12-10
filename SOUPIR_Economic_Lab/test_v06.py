import unittest
from lab import run
class TestV06(unittest.TestCase):
 def test_clandestine(self):
  x=run(120,0,50,'solidarite',regime='ban');self.assertGreater(sum(d['smuggle_clandestine'] for d in x),0);self.assertEqual(sum(d['smuggle_council'] for d in x),0)
 def test_rates(self):
  x=run(120,0,50,'solidarite',regime='neutral',levy_rate=0,faith_rates=[0,.5,0,0]);self.assertEqual(sum(d['mafia_levy'] for d in x),0);self.assertGreater(sum(d['faith_levy'] for d in x),0)
