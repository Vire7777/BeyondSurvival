import unittest
from supply_v047 import Supply
from monetary_v044 import Boundary
from households import Household
class TestSupply(unittest.TestCase):
 def test_stock(self):
  a={'public':100,'mafia':0}; b=Boundary(a); s=Supply(b);s.seed(2);h=Household(20,[0],0,0,0)
  self.assertEqual(s.volume(),2);self.assertTrue(s.buy(h,'tool',True));self.assertEqual(a['public'],110);self.assertEqual(h.cash,10)
 def test_import(self):
  a={'public':100,'mafia':0};b=Boundary(a);s=Supply(b);s.restock(7,3,True,False);self.assertEqual(s.volume(),3);self.assertEqual(a['public'],85);self.assertEqual(b.expected(100),85)
 def test_closed(self):
  a={'public':100,'mafia':100};s=Supply(Boundary(a));s.restock(7,100,False,True);self.assertEqual(sum(s.stock.values()),0);self.assertGreater(s.volume(),0);self.assertEqual(a['public'],100);self.assertGreaterEqual(a['mafia'],30)
 def test_black(self):
  a={'public':0,'mafia':10};b=Boundary(a);s=Supply(b);s.black['tool']=1;h=Household(20,[0],0,0,0);self.assertTrue(s.buy(h,'tool',True));self.assertEqual(a['public'],8.5);self.assertEqual(sum(a.values())+h.cash,30)
 def test_unavailable(self):
  a={'public':0,'mafia':0};s=Supply(Boundary(a));h=Household(20,[0],0,0,0);self.assertFalse(s.buy(h,'tool',True));self.assertEqual(h.cash,20)
