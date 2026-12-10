import unittest,json
from viability_v049b import run,SPEC,ROOT
class Population(unittest.TestCase):
 def test_initial(self):
  for seed in range(3):
   a=[];run(60,seed,10,active=True,audit=a)
   self.assertEqual(tuple(a[0][k] for k in ('population','employed','unemployed','children','public_end')),(50,34,6,10,1000))
 def test_capacity(self):
  c=json.loads((ROOT/'game/content/catalog.json').read_text())['buildings']
  for b,v in c.items():
   for level in range(3):
    self.assertEqual(sum(s['levels'][level] for s in v['job_slots'])+(b=='B01'),SPEC[b][str(level+1)]['staff'],b)
 def test_open_limits(self):
  a=[];run(60,0,2,active=True,audit=a,opening_limits={'B09':4})
  self.assertEqual(a[0]['employed'],30)
if __name__=='__main__':unittest.main()
