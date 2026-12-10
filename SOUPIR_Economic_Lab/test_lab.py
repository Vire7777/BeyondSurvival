import unittest
from lab import run,C
from households import Household
from careers import salary
class TestLab(unittest.TestCase):
    def test_reference(self):
        self.assertEqual(len(C),135)
        self.assertEqual(C['B02',1][4],25)
        self.assertEqual(C['B03',1][4],12)
        self.assertEqual([salary('guard',i) for i in [0,10,25,50]],[5,9,14,20])
    def test_payment(self):
        h=Household(5,[0],.5,.5,.5);a={'public':0.}
        self.assertEqual(h.pay(8,'public',a,'rent'),5)
        self.assertEqual(h.cash,0);self.assertEqual(a['public'],5)
    def test_determinism(self):
        self.assertEqual(run(60,0,15,'circulaire'),run(60,0,15,'circulaire'))
    def test_invariants(self):
        for case in ('circulaire','sans_aide','commerce_bloque','progressif'):
            for r in run(120,1,100,case):
                self.assertLess(abs(r['money_error']),1e-6)
                self.assertGreaterEqual(r['treasury'],-1e-7)
                self.assertEqual(r['lower']+r['upper']+r['homeless'],r['alive'])
                self.assertLessEqual(r['lower'],120);self.assertLessEqual(r['upper'],20)
                self.assertLessEqual(r['food'],1.00001);self.assertLessEqual(r['drink'],1.00001)
                self.assertGreaterEqual(r['arrears'],0)
                self.assertGreaterEqual(r['debt'],-1e-7)
    def test_consumption(self):
        r=run(120,0,50,'circulaire')
        for k in ('exp_food','exp_water','exp_rent','exp_clothes','exp_furniture','exp_bar'):
            self.assertGreater(sum(x[k] for x in r),0)
        self.assertEqual(sum(x['exp_rent'] for x in run(120,0,50,'sans_loyer')),0)
    def test_family_log(self):
        h=[];r=run(120,0,5,'circulaire',h)
        self.assertAlmostEqual(sum(x['cash'] for x in h if x['day']==5),r[-1]['households'])
        self.assertAlmostEqual(sum(x['gross_wages'] for x in h if x['day']==5),r[-1]['wages'])
if __name__=='__main__':unittest.main()
