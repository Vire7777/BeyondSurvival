import unittest
from aspirations_v048 import Person
from viability_v049b import faith_loss, religious_score, religious_eligible
class BeliefTests(unittest.TestCase):
    def test_independent(self):
        p=Person({},'',faith=1); p.change_belief(0,.3)
        self.assertEqual(p.belief(1),1); self.assertEqual(p.belief(0),.3)
    def test_employer(self):
        p=Person({},'',beliefs=[.3,.8,0,0,0],religious_employer=0)
        self.assertTrue(faith_loss(p,0,1,0)); self.assertEqual(p.belief(1),.8)
    def test_score(self):
        p=Person({},'',beliefs=[.8,.9,0,0,0]); self.assertAlmostEqual(religious_score(p,0,480),.7)
        self.assertTrue(religious_eligible(p,'B24'))
