import unittest, random
from collections import defaultdict
from aspirations_v048 import Person, consume
from households import Household
class Test(unittest.TestCase):
 def test_zero_wallet_keeps_available_dream(self):
  h=Household(0,[0],0,0,0); p=Person({},'tool'); m=defaultdict(float)
  consume(h,{0:p},{'public':0},{'tool':[1,'public']},random.Random(1),0,True,m,{})
  self.assertEqual(p.dream,'tool'); self.assertEqual(m['dreams'],0)
 def test_reserve(self):
  h=Household(12,[0],0,0,0); p=Person({},'tool'); m=defaultdict(float)
  consume(h,{0:p},{'public':0},{'tool':[1,'public']},random.Random(1),0,True,m,{},reserve_cash=3)
  self.assertEqual(h.cash,12); self.assertEqual(p.dream,'tool')
 def test_no_quota(self):
  h=Household(20,[0],0,0,0); p=Person({},'relic'); m=defaultdict(float)
  consume(h,{0:p},{'public':0},{'relic':[1,'public'],'tool':[1,'public']},random.Random(1),20,True,m,{})
  self.assertEqual(h.cash,20)
if __name__=='__main__':unittest.main()
