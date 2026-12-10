extends RefCounted
# Abstract finite external supplier until regional trade and expeditions exist.
const PRICES = {"R15":1200,"R02":500,"R04":300,"R01":200}
const INITIAL = {"R15":100000,"R02":400000,"R04":400000,"R01":400000}
const ORDER = ["R15","R02","R04","R01"]
var state: Dictionary

func _init(shared: Dictionary) -> void:
	state = shared
	if not state.has("industrial_supply"):
		state.industrial_supply = {"external":INITIAL.duplicate(),"pending":[],"last":{},"delivered_total":{"R15":0,"R02":0,"R04":0,"R01":0},"enabled":true}

func close_day(production, ledger, economy, agents, day: int) -> void:
	var data: Dictionary = state.industrial_supply
	data.last = {}
	# Paid goods in transit remain owned by the bastion if storage is temporarily full.
	var pending: Array = []
	for shipment in data.pending:
		var key: String = shipment.resource
		if int(shipment.arrival) <= day:
			var qty: int = mini(int(shipment.quantity),ledger.room(key))
			if qty > 0 and ledger.apply({key:qty},"industrial_delivery","external"):
				shipment.quantity = int(shipment.quantity)-qty
				data.last[key] = int(data.last.get(key,0))+qty
				data.delivered_total[key] = int(data.delivered_total[key])+qty
		if int(shipment.quantity)>0: pending.append(shipment)
	data.pending = pending
	if not data.enabled: return
	var trading_post: bool = false
	for b in state.map.buildings:
		if str(b.get("definition_id", "")) == "B36": trading_post = true
	if not trading_post: return
	var target: Dictionary = {}
	for b in state.map.buildings:
		var spec: Dictionary = production.definition(b)
		target["R15"] = int(target.get("R15",0))+int(spec.get("maintenance_parts",0))
		# Only buildings with assigned workers create industrial input demand.
		var staffed: bool = false
		for p in state.residents:
			if p.alive and p.work_id == b.id: staffed = true; break
		if not staffed or int(b.get("closed_until",0))>day: continue
		for recipe in spec.get("recipes",[]):
			for key in recipe.inputs:
				if key in ORDER: target[key] = int(target.get(key,0))+ceili(float(recipe.inputs[key])*production.recipe_share(b,recipe))
	var reserve: int = economy.essential_reserve(agents)
	for key in ORDER:
		var in_transit: int = 0
		for shipment in pending:
			if shipment.resource == key: in_transit += int(shipment.quantity)
		var shortage: int = maxi(0,int(target.get(key,0))*3-ledger.amount(key)-in_transit)
		shortage = ceili(shortage/1000.0)*1000
		var budget: int = maxi(0,economy.balance("public")-reserve)
		var qty: int = mini(shortage,mini(int(data.external[key]),floori(float(budget)*1000.0/int(PRICES[key]))))
		# Whole-unit orders; no fractional monetary transfers or spending on zero quantity.
		var reserved: int = 0
		for shipment in pending: reserved += int(shipment.quantity)
		qty = mini(qty,mini(maxi(0,ledger.room(key)-in_transit),maxi(0,ledger.storage_capacity()-ledger.storage_used()-reserved)))
		qty = int(qty/1000)*1000
		if qty <= 0: continue
		var cost: int = int(qty/1000)*int(PRICES[key])
		if economy.transfer("public","external",cost,"industrial_order") == cost:
			data.external[key] = int(data.external[key])-qty
			pending.append({"resource":key,"quantity":qty,"arrival":day+2,"cost":cost})


func errors() -> Array[String]:
	var issues: Array[String] = []
	var data: Dictionary = state.industrial_supply
	for key in ORDER:
		var transit: int = 0
		for shipment in data.pending:
			if shipment.resource == key: transit += int(shipment.quantity)
		if int(data.external[key]) < 0 or int(data.delivered_total[key]) < 0 or int(data.external[key])+transit+int(data.delivered_total[key]) != int(INITIAL[key]):
			issues.append("Industrial supply conservation "+key)
	for shipment in data.pending:
		if shipment.resource not in ORDER or int(shipment.quantity)<=0 or int(shipment.cost)<=0:
			issues.append("Invalid industrial shipment")
	return issues
