import unittest,random
from collections import defaultdict
from aspirations_v045 import Person,consume,generate
from households import Household
class TestNeeds(unittest.TestCase):
 def test_priority(self):
  h=Household(30,[0],0,0,0); p=Person({'luxueux':1},'furniture',tool=1); a={'public':0}; m=defaultdict(float)
  consume(h,{0:p},a,{'furniture':[1,'public']},random.Random(1),10,True,m,{0})
  self.assertEqual(h.cash,30);self.assertEqual(m['secondary_unmet'],1)
 def test_purchase(self):
  h=Household(30,[0],0,0,0);p=Person({'luxueux':1},'furniture');a={'public':0};m=defaultdict(float)
  consume(h,{0:p},a,{'furniture':[1,'public']},random.Random(1),10,True,m,{})
  self.assertEqual(h.cash,14);self.assertEqual(a['public'],16);self.assertEqual(p.completed,1)
 def test_primary(self):
  h=Household(30,[0],0,0,0);p=Person({'luxueux':1},'furniture');a={'public':0}
  consume(h,{0:p},a,{'furniture':[1,'public']},random.Random(1),10,False,defaultdict(float),{})
  self.assertEqual(h.cash,30)
 def test_traits(self):
  self.assertTrue(2<=len(generate(random.Random(1)).traits)<=4)
if __name__=='__main__':unittest.main()
