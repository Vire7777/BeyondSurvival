import unittest
from trade_v053p import material_orders, surplus
class Exports(unittest.TestCase):
    def test_reserve(self):
        self.assertEqual(surplus(96,1000,12),0)
        self.assertEqual(surplus(100.9,1000,12),4)
    def test_shared_limit(self):
        self.assertEqual(list(material_orders({'wood':120,'metal':100,'stone':100},1000,{'R01':12,'R02':10,'R03':10})), [('wood',24,2),('metal',16,3)])
    def test_no_surplus(self):
        self.assertEqual(list(material_orders({'wood':75},1000,{'R01':12})),[])
