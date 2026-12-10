import unittest
from viability_v049b import settle_payroll, payroll_owner

class PayrollTests(unittest.TestCase):
    def test_priority_and_reserve(self):
        a={'public':20}
        self.assertEqual(list(settle_payroll(a,[(1,'B01',4),(2,'B06',5)],{1,2})),[(2,'public',5,5),(1,'public',4,0)])
        self.assertEqual(a['public'],15)
    def test_partial_and_absent(self):
        a={'public':3}
        self.assertEqual(list(settle_payroll(a,[(1,'B06',5),(2,'B07',5)],{1})),[(1,'public',5,3)])
        self.assertEqual(a['public'],0)
    def test_independent_employer(self):
        a={'public':100,'culture':2,'faith0':0}
        self.assertEqual(list(settle_payroll(a,[(1,'B32',5),(2,'B24',6)],{1,2})),[(1,'public',5,5),(2,'faith0',6,0)])
        self.assertEqual(a['public'],95)
    def test_owner(self):
        self.assertEqual([payroll_owner('B'+str(i)) for i in range(24,28)],['faith0','faith1','faith2','faith3'])
    def test_tax_available_for_next_worker(self):
        a={'public':5}
        g=settle_payroll(a,[(1,'B06',5),(2,'B07',5)],{1,2})
        self.assertEqual(next(g)[-1],5)
        a['public']+=.75
        self.assertEqual(next(g)[-1],.75)
