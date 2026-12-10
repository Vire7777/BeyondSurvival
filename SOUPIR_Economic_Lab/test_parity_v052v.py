import unittest
from viability_v049b import payroll_tax

class PayrollTaxTests(unittest.TestCase):
    def test_paid_not_due(self):
        self.assertEqual(payroll_tax(0), 0)
        self.assertEqual(payroll_tax(4), .60)
        self.assertEqual(payroll_tax(.10), .02)
        self.assertEqual(payroll_tax(1.23), .18)
