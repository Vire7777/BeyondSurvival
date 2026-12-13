extends RefCounted

const DEFAULT_POPULATION := 50
const DEFAULT_DIFFICULTY := "normal"
const WORKER_HOUSING := {50:[1],75:[1,1,1],100:[2,1,1]}
const DIFFICULTIES := {"easy":1.20,"normal":1.0,"hard":0.75}
const BASE_POPULATION := 60
const UPPER_RESIDENTS := 12
# Fixed vital infrastructure, sized by nominal production (provisional).
# Levels of B06 water point, B07 filtration, B09 insect works, B10 restaurant, sized so
# that real output (about 55-75 % of nominal: commuting, meals, mastery) covers
# 8 quarter-portions and 2 L of water per resident and day (decision 2026-12-10).
const VITAL_LEVELS := {50:[1,1,2,2],75:[2,2,3,2],100:[2,3,3,3]}
const VITAL_IDS := ["B06","B07","B09","B10"]

static func starting_scale(population: int, difficulty: String) -> float:
	return float(population)/BASE_POPULATION * float(DIFFICULTIES[difficulty])

static func opening_buildings(population: int, _rng: RandomNumberGenerator) -> Array:
	var opening := [{"id":"B01","level":1}]
	for level in WORKER_HOUSING[population]:
		opening.append({"id":"B02","level":level})
	opening.append({"id":"B03","level":1})
	opening.append({"id":"B20","level":1})
	# The gate and its guards (decision 2026-12-13): the bastion is not defenceless.
	opening.append({"id":"B04","level":1})
	for i in range(VITAL_IDS.size()):
		opening.append({"id":VITAL_IDS[i],"level":VITAL_LEVELS[population][i]})
	return opening
