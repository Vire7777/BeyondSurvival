import unittest
from supply_v047 import Supply
from households import Household
from monetary_v044 import Boundary
from types import SimpleNamespace
class Retail(unittest.TestCase):
 def setUp(self):
  self.a={'public':0,'mafia':0}; self.s=Supply(SimpleNamespace(accounts=self.a)); self.h=Household(100,[0],0,0,0); self.s.stock['tool']=2
 def test_closed(self):
  self.assertFalse(self.s.buy(self.h,'tool',True,{'public':0})); self.assertEqual(self.h.cash,100)
 def test_shared_slot(self):
  slots={'public':1}; self.assertTrue(self.s.buy(self.h,'tool',True,slots)); self.assertFalse(self.s.buy(self.h,'tool',True,slots)); self.assertEqual((self.h.cash,self.a['public'],self.s.stock['tool']), (90,10,1))
 def test_black(self):
  self.s.stock['tool']=0; self.s.black['tool']=1; slots={'mafia':1}; self.assertTrue(self.s.buy(self.h,'tool',True,slots)); self.assertEqual(slots['mafia'],0); self.assertEqual(sum(self.a.values())+self.h.cash,100)
 def test_no_fallback_when_public_stock(self):
  self.s.black['tool']=1; self.assertFalse(self.s.buy(self.h,'tool',True,{'public':0,'mafia':1}))
