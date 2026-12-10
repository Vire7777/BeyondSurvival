extends SceneTree
const Catalog = preload("res://simulation/catalog.gd")
const Ledger = preload("res://simulation/ledger.gd")
const Production = preload("res://simulation/production.gd")
func _initialize() -> void:
	var c = Catalog.new()
	var state: Dictionary = {"tick":16,"map":{"buildings":[{"id":"store","definition_id":"B08","level":1},{"id":"water","definition_id":"B06","level":1},{"id":"filter","definition_id":"B07","level":1},{"id":"insects","definition_id":"B09","level":1}]}}
	var ledger = Ledger.new(state,c.data.resources)
	ledger.initialize()
	var production = Production.new(state)
	assert(production.definitions.size()==45)
	for key in production.definitions:
		assert(production.definitions[key].size()==3)
	assert(ledger.apply({"R06.potable":-ledger.amount("R06.potable")},"fixture"))
	state.production.hours = {"water":16.0,"filter":16.0,"insects":16.0}
	production.close_day(ledger,1)
	assert(ledger.amount("R06.raw")==283)
	assert(ledger.amount("R06.potable")==140)
	assert(state.production.last.insects.outputs["R05.raw"]==40000)
	assert(ledger.errors().is_empty())
	var before: int = ledger.amount("R05.raw")
	production.close_day(ledger,2)
	assert(ledger.amount("R05.raw")==before)
	assert(ledger.errors().is_empty())
	print("Production smoke complete")
	quit()
