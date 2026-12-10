import unittest
from monetary_v044 import Boundary
from households import Household
from viability_v044 import run
class MoneyTests(unittest.TestCase):
    def test_sales(self):
        for restricted in (False,True):
            for public in (False,True):
                a={'public':20,'mafia':10}; h=Household(20,[0],0,0,0); b=Boundary(a)
                self.assertTrue(b.import_wood(1)); self.assertTrue(b.sell_wood('public' if public else h,restricted))
                levy=2 if restricted and not public else 0
                self.assertEqual(a['mafia'],14-levy); self.assertEqual(a['public'],20-6*public+levy)
                self.assertEqual(sum(a.values())+h.cash,48); self.assertEqual(b.stock,0)
                self.assertFalse(b.sell_wood(h,restricted))
    def test_insufficient(self):
        a={'public':0,'mafia':1}; b=Boundary(a); self.assertFalse(b.import_wood(1)); self.assertEqual(a['mafia'],1)
    def test_runs(self):
        for mode in ('circular','mint'):
            r=run(60,0,50,mode=mode,mafia_active=True); self.assertEqual(r['mint']>0,mode=='mint')
if __name__=='__main__': unittest.main()
