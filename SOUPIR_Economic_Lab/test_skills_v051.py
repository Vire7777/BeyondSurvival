import unittest,random
from collections import Counter
from skills_v051 import initial,match,HOURS,recruit_unemployed
from careers import J
from viability_v049b import run
class Tests(unittest.TestCase):
 def test_history(self):
  s,l=initial(random.Random(0),40)
  self.assertEqual(Counter(l),{0:12,1:14,2:8,3:4,4:2})
  for i,v in s.items():
   self.assertEqual(len(v),3); self.assertEqual(sum(x>=80 for x in v.values()),int(l[i]>0));self.assertTrue(HOURS[l[i]]<=max(v.values())<HOURS[l[i]+1])
 def test_match(self):
  self.assertEqual(dict(match([0,1],[('a','cook'),('b','scout')],{0:{'cook':100,'scout':99},1:{'cook':98}})),{0:('b','scout'),1:('a','cook')})
 def test_wages(self):
  for pay,*_ in J.values():self.assertEqual(pay,[pay[0]+i*(i+1)//2 for i in range(len(pay))])
 def test_recruit_only_unemployed(self):
  skills={0:{"cook":700},1:{"cook":600},2:{"cook":500},3:{"cook":100},4:{"cook":200}}
  jobs={0:"clerk"}; scouts=[1]; busy={2}
  self.assertEqual(recruit_unemployed(list(skills),[("B10","cook")],skills,jobs,scouts,busy),[(4,("B10","cook"))])
  self.assertEqual(jobs,{0:"clerk"}); self.assertEqual(scouts,[1])
 def test_run(self):
  for seed in range(3):
   d=[];a=[];run(60,seed,1,active=True,audit=a,initial_details=d)
   self.assertEqual(len(d),40);self.assertEqual(a[0]['employed'],34);self.assertEqual(a[0]['public_end'],1000)
if __name__=='__main__':unittest.main()
