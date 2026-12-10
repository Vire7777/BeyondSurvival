import unittest, random
from collections import defaultdict
from aspirations_v048 import Person, consume
from households import Household
from viability_v049b import free_hour
class HourlyAspirationTests(unittest.TestCase):
    def test_schedule(self):
        self.assertFalse(free_hour(10,9,22,True))
        self.assertFalse(free_hour(2,9,22,True))
        self.assertTrue(free_hour(18,9,22,True))
    def test_separate_phases(self):
        p=Person({},''); h=Household(40,[0],0,0,0); m=defaultdict(float)
        args=(h,{0:p},{'public':0},{'furniture':[2,'public']},random.Random(2),0,True,m,{})
        consume(*args,staged=True,phase='attempt'); self.assertEqual(p.dream,''); self.assertEqual(p.clothing,90)
        consume(*args,staged=True,phase='bedtime'); self.assertEqual(p.dream,'furniture'); self.assertEqual(h.cash,40)
        consume(*args,staged=True,phase='attempt'); self.assertEqual(h.cash,24); self.assertEqual(p.clothing,89)
