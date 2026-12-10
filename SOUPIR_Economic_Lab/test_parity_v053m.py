import unittest, random
from collections import defaultdict
from aspirations_v048 import Person, consume
from households import Household
from viability_v049b import ordinary_mafia_visit, run

class Fixed(random.Random):
    def random(self): return 0.
    def choice(self, seq): return seq[0]
    def randint(self,a,b): return a

class Visits(unittest.TestCase):
    def test_shared_bar_slot(self):
        p=Person({'alcoolique':1.5},'bar'); h=Household(20,[0],0,0,0); a={'mafia':10}; o={'bar':[1,'mafia']}; m=defaultdict(float)
        self.assertTrue(ordinary_mafia_visit(p,h,a,o,Fixed(),m))
        consume(h,{0:p},a,o,Fixed(),0,True,m,{},staged=True,phase='attempt')
        self.assertEqual((h.cash,a['mafia'],o['bar'][0],p.dream),(18,12,0,'bar'))
    def test_insolvent_casino(self):
        p=Person({'joueur':1.5},''); h=Household(20,[0],0,0,0); a={'mafia':0}; o={'casino':[1,'mafia']}
        self.assertFalse(ordinary_mafia_visit(p,h,a,o,Fixed(),defaultdict(float)))
        self.assertEqual((h.cash,o['casino'][0]),(20,1))
    def test_casino_conservation(self):
        p=Person({'joueur':1.5},''); h=Household(20,[0],0,0,0); a={'mafia':20}; o={'casino':[1,'mafia']}
        self.assertTrue(ordinary_mafia_visit(p,h,a,o,Fixed(),defaultdict(float)))
        self.assertAlmostEqual(h.cash+a['mafia'],40)
    def test_closed(self):
        self.assertFalse(ordinary_mafia_visit(Person({'alcoolique':1.5},''),Household(20,[0],0,0,0),{'mafia':0},{'bar':[0,'mafia']},Fixed(),defaultdict(float)))
