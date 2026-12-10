import unittest,random
from collections import defaultdict
from aspirations_v046 import Person,consume,LOCAL,rank_at
from households import Household
class TestDreams(unittest.TestCase):
 def test_local(self):
  p=Person({'alcoolique':1},'');r=random.Random(2)
  for _ in range(100):
   p.choose(r,{'premium':[1,'public']});self.assertEqual(p.dream,'premium')
 def test_rank(self):
  self.assertEqual([rank_at(x) for x in (0,10,25,45,70,100)],list(range(6)))
 def test_expiry(self):
  p=Person({'luxueux':1},'furniture',patience=3);h=Household(30,[0],0,0,0);m=defaultdict(float);a={'public':0};r=random.Random(1)
  for _ in range(3):consume(h,{0:p},a,{},r,0,True,m,{})
  self.assertEqual(m['abandoned'],1);self.assertEqual(p.leader_opinion,49.5);self.assertNotEqual(p.dream,'furniture');self.assertEqual(h.cash,30)
 def test_no_money(self):
  p=Person({'luxueux':1},'furniture',patience=3);h=Household(0,[0],0,0,0);m=defaultdict(float)
  for _ in range(8):consume(h,{0:p},{'public':0},{},random.Random(1),0,True,m,{})
  self.assertEqual(p.waiting,0);self.assertEqual(m['abandoned'],0)
 def test_available(self):
  p=Person({'luxueux':1},'furniture',patience=3,waiting=2);h=Household(30,[0],0,0,0);m=defaultdict(float);a={'public':0}
  consume(h,{0:p},a,{'furniture':[1,'public']},random.Random(1),0,True,m,{})
  self.assertEqual(m['dreams'],1);self.assertEqual(a['public'],16);self.assertEqual(m['abandoned'],0)
 def test_priority(self):
  p=Person({'luxueux':1},'furniture',tool=1,waiting=2,patience=3);h=Household(30,[0],0,0,0);m=defaultdict(float)
  consume(h,{0:p},{'public':0},{},random.Random(1),0,True,m,{0});self.assertEqual(m['abandoned'],0);self.assertEqual(p.waiting,2)
if __name__=='__main__':unittest.main()
