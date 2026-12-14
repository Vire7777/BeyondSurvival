extends "res://tests/test_base.gd"
# On screen, residents walk at one steady pace (decision 2026-12-14); long trips spill
# into the next hour, and a resident far behind hurries to catch up.
const TownView = preload("res://presentation/town_view.gd")

func route(n: int, y: int = 0) -> Array:
	var out: Array = []
	for x in range(n+1): out.append([x,y])
	return out

func run_test() -> void:
	var view = TownView.new()
	var p: Dictionary = {"id":"resident_001","alive":true,"presence":"resident","inside_id":"b1","pos":[20,0],"age":30}
	view.people = [p]
	view.add_walks({"tick":1},{"resident_001":route(20)})
	check(view.walking("resident_001") and view.resident_visible(p),"a resident with a trip is seen walking even if already inside for the simulation")
	view.walk(1.0)
	var cell: Vector2 = view.moving_cell(p)
	check(cell.x > 5.0 and cell.x < 20.0,"a long trip is not finished within the hour (%.1f cells walked)" % cell.x)
	var short_view = TownView.new()
	short_view.add_walks({"tick":1},{"resident_001":route(3)})
	short_view.walk(0.25)
	check(is_equal_approx(short_view.moving_cell(p).x,TownView.WALK_SPEED*0.25),"short and long trips share the same pace")
	# The next hour's trip is added after the current one, not replacing it.
	view.add_walks({"tick":2},{"resident_001":[[20,0],[20,1],[20,2]]})
	view.add_walks({"tick":2},{"resident_001":[[20,0],[20,1],[20,2]]})
	view.walk(10.0)
	check(not view.walking("resident_001") and view.walks.is_empty(),"the walk ends at the last cell")
	# Far behind (a backlog of trips), the resident hurries.
	var lag = TownView.new()
	lag.add_walks({"tick":1},{"resident_001":route(60)})
	lag.walk(1.0)
	check(lag.moving_cell(p).x > TownView.WALK_SPEED*1.5,"a resident far behind walks faster to catch up")
	check(not view.resident_visible(p),"once arrived inside, the resident is no longer drawn")
	view.free()
	short_view.free()
	lag.free()
	finish()
