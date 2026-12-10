extends "res://tests/test_base.gd"
const Catalog = preload("res://simulation/catalog.gd")
const Ledger = preload("res://simulation/ledger.gd")
const Production = preload("res://simulation/production.gd")
func run_test() -> void:
	var c = Catalog.new()
	var state: Dictionary = {"tick":16,"map":{"buildings":[{"id":"store","definition_id":"B08","level":1},{"id":"water","definition_id":"B06","level":1},{"id":"filter","definition_id":"B07","level":1},{"id":"insects","definition_id":"B09","level":1}]}}
	var ledger = Ledger.new(state,c.data.resources)
	ledger.initialize()
	var production = Production.new(state)
	check(production.definitions.size()==45, "production_smoke:11")
	for key in production.definitions:
		check(production.definitions[key].size()==3, "production_smoke:13")
	check(ledger.apply({"R06.potable":-ledger.amount("R06.potable")},"fixture"), "production_smoke:14")
	# Full nominal shifts (staff x 8 h, catalogue v0.0.50): 5, 5 and 8 workers.
	state.production.hours = {"water":40.0,"filter":40.0,"insects":64.0}
	production.close_day(ledger,1)
	check(ledger.amount("R06.raw")==450-223-10, "production_smoke:17")
	check(ledger.amount("R06.potable")==200, "production_smoke:18")
	check(state.production.last.insects.outputs["R05.raw"]==40000, "production_smoke:19")
	check(ledger.errors().is_empty(), "production_smoke:20")
	var before: int = ledger.amount("R05.raw")
	production.close_day(ledger,2)
	check(ledger.amount("R05.raw")==before, "production_smoke:23")
	check(ledger.errors().is_empty(), "production_smoke:24")
	print("Production smoke complete")
	finish()
