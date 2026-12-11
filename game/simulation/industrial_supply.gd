extends RefCounted
# Industrial orders (parts, metal, fuel, wood) go to the partner bastions
# (external_market.gd); shipments ordered before v0.0.64 are still delivered here.
const ExternalMarket = preload("res://simulation/external_market.gd")
const ORDER = ["R15","R02","R04","R01"]
var state: Dictionary

func _init(shared: Dictionary) -> void:
	state = shared
	if not state.has("industrial_supply"):
		state.industrial_supply = {"pending":[],"last":{},"delivered_total":{"R15":0,"R02":0,"R04":0,"R01":0},"enabled":true}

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
	for key in ORDER:
		var in_transit: int = ExternalMarket.in_transit(state,key)
		for shipment in pending:
			if shipment.resource == key: in_transit += int(shipment.quantity)
		var shortage: int = maxi(0,int(target.get(key,0))*3-ledger.amount(key)-in_transit)
		shortage = mini(ceili(shortage/1000.0)*1000,maxi(0,ledger.room(key)-in_transit))
		if shortage < 1000: continue
		# Maintenance parts are vital and keep only the survival reserve.
		var reserve: int = economy.essential_reserve(agents,economy.SURVIVAL_RESERVE_DAYS if key == "R15" else economy.SUPPLY_RESERVE_DAYS)
		ExternalMarket.order(state,economy,key,shortage,maxi(0,economy.balance("public")-reserve),"industrial_order")


func errors() -> Array[String]:
	var issues: Array[String] = []
	for shipment in state.industrial_supply.pending:
		if shipment.resource not in ORDER or int(shipment.quantity)<=0 or int(shipment.cost)<=0:
			issues.append("Invalid industrial shipment")
	issues.append_array(ExternalMarket.errors(state))
	return issues
