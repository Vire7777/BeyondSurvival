extends "res://tests/test_base.gd"
const Catalog = preload("res://simulation/catalog.gd")
const Ledger = preload("res://simulation/ledger.gd")
func run_test() -> void:
	var c = Catalog.new()
	var state: Dictionary = {"tick":6,"map":{"buildings":[]}}
	var ledger = Ledger.new(state,c.data.resources)
	ledger.initialize()
	var initial: int = ledger.storage_used()
	check(initial > 0 and ledger.storage_capacity() == 1000000, "storage_smoke:10")
	check(ledger.room("R02") == mini(1000000-initial,int(1000000*ledger.storage_policy().get("R02",0)/100.0)-ledger.amount("R02")), "storage_smoke:11")
	check(ledger.apply({"R02":ledger.room("R02")},"fill base"), "storage_smoke:12")
	check(not ledger.apply({"R02":1},"test"), "storage_smoke:13")
	check(ledger.apply({"R02":-1},"test"), "storage_smoke:14")
	check(ledger.apply({"R06.raw":1},"test"), "storage_smoke:15")
	state.map.buildings.append({"definition_id":"B08","level":1})
	state.map.buildings.append({"definition_id":"B38","level":1})
	check(ledger.storage_capacity()==2050000, "storage_smoke:18")
	# Since v0.0.49q each resource also has a quota: give wood and metal half each,
	# then fill the shared store completely before testing the atomic exchange.
	var policy: Dictionary = {}
	for key in ledger.storage_policy(): policy[key] = 0
	policy["R01"] = 50
	policy["R02"] = 50
	check(ledger.set_storage_policy(policy), "storage_smoke: quota policy accepted")
	check(not ledger.set_storage_policy({"R01":100}), "storage_smoke: incomplete policy rejected")
	check(ledger.apply({"R02":ledger.room("R02")},"test"), "storage_smoke:20")
	check(ledger.apply({"R01":ledger.room("R01")},"test"), "storage_smoke: fill wood")
	check(ledger.storage_used() == ledger.storage_capacity(), "storage_smoke: shared store full")
	check(not ledger.apply({"R01":1},"test"), "storage_smoke:21")
	check(ledger.apply({"R02":-1000,"R01":1000},"test"), "storage_smoke:22")
	check(ledger.errors().is_empty(), "storage_smoke:23")
	print("PASS storage capacity, overflow, separate water, atomic exchange")
	finish()
