import unittest
from viability_v049b import settle_payroll, payroll_owner, SPEC
class OwnershipTests(unittest.TestCase):
    def test_public(self):
        for b in ('B03','B19','B32'): self.assertEqual(payroll_owner(b),'public')
    def test_assembly(self):
        a={'public':100,'faith0':10,'faith1':10,'faith2':0,'faith3':10,'root':10}
        self.assertEqual(list(settle_payroll(a,[(1,'B23',8)],{1})),[(1,'assembly',8,6)])
        self.assertEqual(a,{'public':100,'faith0':8,'faith1':8,'faith2':0,'faith3':8,'root':10})
    def test_staff(self):
        self.assertEqual([SPEC['B23'][str(i)]['staff'] for i in (1,2,3)],[4,8,12])
