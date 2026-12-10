import unittest
from aspirations_v048 import donation_offer
class DonationTests(unittest.TestCase):
    def test_closed(self):
        self.assertEqual(donation_offer(0,1,{'B24':1},True,{})[0],0)
    def test_attending(self):
        self.assertEqual(donation_offer(0,1,{},True,{0:0}),[1,'faith0'])
    def test_rotation(self):
        self.assertEqual(donation_offer(0,2,{},True,{0:200})[0],0)
    def test_root(self):
        self.assertEqual(donation_offer(4,1,{},False,{}),[1,'root'])
