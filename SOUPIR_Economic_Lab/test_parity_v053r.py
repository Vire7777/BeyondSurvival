import unittest
from trade_v053p import commercial_need
from development_v049t import prioritized
from viability_v049b import SPEC
class TradeDevelopment(unittest.TestCase):
    def test_no_surplus(self):
        self.assertEqual(commercial_need(100,50,{},1000,{}),0)
    def test_food_surplus(self):
        self.assertEqual(commercial_need(120,50,{},1000,{}),40)
    def test_material_surplus(self):
        self.assertEqual(commercial_need(0,50,{'wood':120},1000,{'R01':12}),48)
    def test_project_cost(self):
        self.assertEqual(list(prioritized(SPEC,{}, {'B36':4})), [('B36',None,1,{'wood':25,'metal':10,'stone':15})])
    def test_vital_priority(self):
        self.assertEqual({x[0] for x in prioritized(SPEC,{}, {'B36':100,'B09':1})},{'B09'})
