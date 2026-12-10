import unittest, random
from collections import defaultdict
from aspirations_v048 import Person, consume, donation_offer
from households import Household

class RevenueTests(unittest.TestCase):
    def test_office(self):
        for faith in range(4):
            self.assertEqual(donation_offer(faith,faith+1,{},True),[1,f'faith{faith}'])
            self.assertEqual(donation_offer(faith,faith+2,{},True)[0],0)
            self.assertEqual(donation_offer(faith,faith+2,{f'B{24+faith}':[1]})[1],f'faith{faith}')
        self.assertEqual(donation_offer(-1,1,{},True)[0],0)
        self.assertEqual(donation_offer(4,1,{}),[1,'root'])
    def test_receipts(self):
        for item,faith,dst,price in [('culture',-1,'public',3),('donation',2,'faith2',1),('donation',4,'root',1)]:
            p=Person({},item,faith=faith); h=Household(price,[0],0,0,0)
            accounts=defaultdict(float); offers={'culture':[1,'public']}
            consume(h,{0:p},accounts,offers,random.Random(1),0,True,defaultdict(float),{0},donation_context=(3,{},True))
            self.assertEqual(accounts[dst],price); self.assertEqual(h.cash,0)
            self.assertEqual(sum(accounts.values()),price)
            if item=='culture': self.assertEqual(offers[item][0],0)
