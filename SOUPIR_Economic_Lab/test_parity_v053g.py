import unittest
from viability_v049b import worship_gain
class WorshipTests(unittest.TestCase):
    def test_gain(self):
        for hours,expected in [(0,.012),(80,.016),(200,.02),(360,.024),(560,.03)]:
            self.assertAlmostEqual(worship_gain(hours),expected)
