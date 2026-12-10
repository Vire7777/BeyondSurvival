import unittest,random
from collections import defaultdict
from aspirations_v048 import Person,consume
from households import Household
from viability_v049b import run
class Tests(unittest.TestCase):
 def test_unemployed(self):
  h=Household(35,[0],0,0,0); p=Person({},'premium'); a={'public':0}; m=defaultdict(float)
  consume(h,{0:p},a,{'premium':[10,'public']},random.Random(1),0,True,m,{},eligible=set())
  self.assertEqual(h.cash,35)
 def test_multiple(self):
  h=Household(35,[0],0,0,0); p=Person({},'furniture',patience=3,waiting=2); a={'public':0}; m=defaultdict(float)
  consume(h,{0:p},a,{'premium':[10,'public'],'tool':[1,'public']},random.Random(1),0,True,m,{0:'cook'},eligible={0})
  self.assertGreaterEqual(m['dreams'],2);self.assertEqual(m['abandoned'],1);self.assertAlmostEqual(h.cash+a['public'],35)
 def test_open(self):
  a=[];r=run(60,0,30,active=True,audit=a);self.assertEqual(r['mint'],0);self.assertAlmostEqual(r['money'],r['initial_money']+sum(x['external_in']-x['external_out'] for x in a),places=1)
if __name__=='__main__':unittest.main()
