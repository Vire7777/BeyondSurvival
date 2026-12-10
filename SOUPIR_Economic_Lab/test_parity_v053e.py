import unittest
from viability_v049b import hourly_yield, run
class HourlyTests(unittest.TestCase):
    def test_nominal(self):
        self.assertAlmostEqual(hourly_yield(40,8,200)*8*8,40)
    def test_mastery_and_condition(self):
        self.assertAlmostEqual(hourly_yield(40,8,560,75),.9375)
        self.assertAlmostEqual(hourly_yield(40,8,200,37.5),.3125)
        self.assertEqual(hourly_yield(40,8,200,0),0)
    def test_fraction(self):
        self.assertAlmostEqual(sum(hourly_yield(40,8,200) for _ in range(6)),3.75)
    def test_run(self):
        self.assertEqual(run(60,2,10),run(60,2,10))
