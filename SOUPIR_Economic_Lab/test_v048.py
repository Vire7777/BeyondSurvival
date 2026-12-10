import unittest
from industry_v048 import Industry
from viability_v048 import run
class Test48(unittest.TestCase):
 def test_material(self):
  i=Industry();self.assertTrue(i.build('B12'));self.assertEqual(i.stock['metal'],35);self.assertFalse(i.build('B12'))
 def test_insufficient(self):
  i=Industry();i.stock['metal']=0;before=i.stock.copy();self.assertFalse(i.build('B12'));self.assertEqual(i.stock,before)
 def test_closed(self):
  a=[];r=run(60,0,30,trade=False,active=True,audit=a);self.assertEqual(r['money'],r['initial_money']);self.assertEqual(len(a),30);self.assertIn('B12',r['buildings'])
 def test_open(self):
  a=[];r=run(60,0,30,trade=True,active=True,audit=a);self.assertAlmostEqual(r['money'],r['initial_money']+sum(x['external_in']-x['external_out'] for x in a),places=1)
