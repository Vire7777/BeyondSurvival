import unittest
from viability_v049b import run
class Population(unittest.TestCase):
 def test_initial(self):
  for seed in range(3):
   a=[]; run(60,seed,1,active=True,audit=a)
   self.assertEqual(tuple(a[0][k] for k in ('population','employed','unemployed','children','public_end')),(25,15,5,5,500))
if __name__=='__main__': unittest.main()
