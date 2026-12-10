import unittest
from expeditions_v049b import Region
from region_v049 import Cell
from contracts_v049f import recommend
from viability_v049b import run
class Followup(unittest.TestCase):
 def test_recovery(self):
  r=Region(1);r.health={1:35,2:35,3:35};r.dead={3}
  for _ in range(25):r.recover({2})
  self.assertEqual(r.health,{1:60,2:35,3:35})
 def test_burned_depletion(self):
  for terrain in ('burned_plains','burned_forest'):
   c=Cell(terrain);c.visit('scout',0,20)
   for day in range(1,5):c.visit('harvest',day,120)
   self.assertEqual(sum(c.stock.values()),0)
   self.assertIsNone(recommend(dict.fromkeys(range(6),5),c.spec['danger'],'harvest',c.report))
 def test_population(self):
  for seed in range(10):
   x=run(60,seed,50)
   self.assertEqual(x['mint'],0)
   self.assertEqual(x['exports'],0)
   self.assertEqual(x['retail_imports'],0)
 def test_death_population(self):
  from unittest.mock import patch
  def fatal(rng,chance,danger,team):return ('catastrophe',0,[],[])
  with patch('expeditions_v049b.resolve',fatal):
   x=run(60,1,10)
  self.assertGreater(x['expedition_deaths'],0)
  self.assertLess(x['pop'],50+30-x['expedition_deaths']+1)
