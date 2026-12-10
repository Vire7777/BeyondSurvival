import unittest
from viability_v049b import assembly_vacancies
class AssemblyTests(unittest.TestCase):
    def test_empty(self):
        self.assertEqual(assembly_vacancies(8,[]),[0,0,1,1,2,2,3,3])
    def test_reserved(self):
        self.assertEqual(assembly_vacancies(4,[0,0,2]),[1])
    def test_full(self):
        self.assertEqual(assembly_vacancies(4,[0,1,2,3]),[])
