import unittest
from contracts_v049f import quote,recommend
class Contracts(unittest.TestCase):
 def test_limit(self): self.assertEqual(len(quote({i:0 for i in range(9)},9,0,3,'harvest')['team']),6)
 def test_preference(self): self.assertEqual(quote({1:0,2:4},1,4,3,'dig')['team'],[2])
 def test_recommend(self):
  q=recommend({i:3 for i in range(6)},3,'harvest'); self.assertGreaterEqual(q['chance'],.75)
 def test_empty(self): self.assertIsNone(recommend({},3,'harvest'))
 def test_cost(self): self.assertGreater(quote({1:3},1,3,5,'dig')['cost'],quote({1:3},1,3,2,'dig')['cost'])
 def test_profit_gate(self):
  from region_v049 import CAT
  for terrain,spec in CAT.items():
   mission='dig' if spec['kind']=='special' else 'harvest'
   for rank in range(6):
    for count in range(1,7):
     q=recommend(dict.fromkeys(range(count),rank),spec['danger'],mission,spec['stock'])
     if q:
      self.assertGreaterEqual(q['chance'],.75); self.assertGreater(q['value'],q['cost'])
 def test_empty_stock(self): self.assertIsNone(recommend(dict.fromkeys(range(6),5),2,'harvest',{'R01':0}))
 def test_priority_estimate(self):
  from contracts_v049f import estimate
  self.assertGreater(estimate({'R01':100,'R11':100},2,'harvest',['R11']),estimate({'R01':100,'R11':100},2,'harvest',['R01']))
