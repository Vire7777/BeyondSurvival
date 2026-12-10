import unittest
from aspirations_v048 import Person
from viability_v049b import shift_start
class ShiftTests(unittest.TestCase):
    def test_rotation(self):
        people={i:Person({},'',religious_employer=0) for i in range(3)}
        self.assertEqual([shift_start(i,{j:'clerk' for j in people},{j:'B23' for j in people},people) for i in people],[0,8,16])
    def test_regular(self):
        self.assertEqual(shift_start(0,{0:'cook'},{0:'B10'},{0:Person({},'')}),9)
