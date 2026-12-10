import unittest,random
from collections import defaultdict
from aspirations_v048 import Person,consume
from households import Household
from viability_v049b import run
class Tests(unittest.TestCase):
 def test_meals(self):
  p=Person({},''); seq=[1,1,0,1,0,1,0,1,0,0,1,1,1,0]
  for x in seq:p.record_meal(x)
  self.assertEqual(p.basic_meals,1);self.assertEqual(p.leader_opinion,49.5)
 def test_multiple(self):
  h=Household(35,[0],0,0,0);p=Person({},'furniture');m=defaultdict(float);a={'public':0}
  consume(h,{0:p},a,{'premium':[10,'public'],'tool':[1,'public']},random.Random(1),0,True,m,{0:'cook'},eligible={0})
  self.assertGreater(m['dreams'],1);self.assertAlmostEqual(h.cash+a['public'],35)
 def test_open(self):
  a=[];r=run(60,0,30,active=True,audit=a);self.assertEqual(r['mint'],0);self.assertAlmostEqual(r['money'],r['initial_money']+sum(x['external_in']-x['external_out'] for x in a),places=1)
if __name__=='__main__':unittest.main()
