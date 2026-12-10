import unittest
from aspirations_v048 import Person
from viability_v049b import faith_loss, religious_eligible, settle_payroll
class FaithTests(unittest.TestCase):
    def test_loss(self):
        p=Person({},'',faith=2)
        for _ in range(3): self.assertFalse(faith_loss(p,2,1,0))
        self.assertTrue(faith_loss(p,2,1,0))
        self.assertFalse(religious_eligible(p,'B26'))
    def test_partial(self):
        p=Person({},'',faith=2)
        self.assertFalse(faith_loss(p,2,2,1)); self.assertAlmostEqual(p.faith_strength,.9)
        self.assertFalse(faith_loss(p,1,2,0)); self.assertAlmostEqual(p.faith_strength,.9)
    def test_shortfall(self):
        a={'faith0':2,'faith1':2,'faith2':0,'faith3':2}; s=[]
        self.assertEqual(list(settle_payroll(a,[(1,'B23',8)],{1},s)),[(1,'assembly',8,6)])
        self.assertEqual(s,[(1,2,2,0)])
    def test_recruit(self):
        p=Person({},'',faith=4)
        self.assertFalse(religious_eligible(p,'B23')); self.assertFalse(religious_eligible(p,'B24')); self.assertTrue(religious_eligible(p,'B32'))
