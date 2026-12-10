import unittest
from region_v049 import Cell
class TestRegion(unittest.TestCase):
    def test_discovery(self):
        c=Cell('forest'); self.assertRaises(ValueError,c.visit,'harvest',1,100); self.assertAlmostEqual(sum(c.visit('scout',1,100).values()),10)
    def test_exclusive(self):
        c=Cell('abandoned_mine'); c.visit('scout',1,0); self.assertRaises(ValueError,c.visit,'harvest',2,100)
    def test_priority(self):
        c=Cell('forest'); c.visit('scout',1,0); self.assertEqual(c.visit('harvest',2,100,['R17'])['R17'],80)
    def test_fallback(self):
        c=Cell('forest'); c.visit('scout',1,0); c.stock['R17']=0; self.assertEqual(sum(c.visit('harvest',2,100,['R17']).values()),100)
    def test_depletion(self):
        c=Cell('abandoned_mine'); c.visit('scout',1,0); c.visit('dig',2,10000); c.regenerate(100); self.assertEqual(sum(c.stock.values()),0)
    def test_stale(self):
        c=Cell('forest'); c.visit('scout',1,100); report=c.report.copy(); c.regenerate(100); self.assertEqual(c.report,report); self.assertEqual(c.knowledge(102)['reliability'],5)
if __name__=='__main__':unittest.main()
