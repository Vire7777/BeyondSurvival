extends RefCounted
# Second series of events (decision 2026-12-12), drawn from The Bastion: thefts,
# sabotage, the Burners and the rules of society, plus the events of each identity
# the bastion takes on (content/society.json). Each choice settles the incident and
# pushes the hidden axes of the society (Society.push_choice, called by events.gd).
# events.gd delegates weight, prepare, options and apply for these ids.
# Texts live in content/events.json like the others.

const Agents = preload("res://simulation/agents.gd")
const Society = preload("res://simulation/society.gd")
const Burners = preload("res://simulation/burners.gd")
const FOOD := "R05.portion"
const RAW := "R05.raw"
const WATER := "R06.potable"
const MEDICINE := "R10"

const INCIDENTS := ["phantom_rations","weighted_scale","missing_medicine","tribute_reserve","cut_pipes","drugged_water","sweet_sleep","guard_first","upper_bowls","workshop_debt","gate_register","pink_meat","women_guard","widow_home","school","old_books","feast","fast_preacher","common_kitchen","private_workshop","matrices","names_reading","tightening_hum","sacred_fuel","hum_silence","hum_fast","hum_slow","radio_signal"]
const REGIME_EVENTS := {"purge":"dictatorship","election":"republic","military_coup":"military","defence_neglect":"civil","inquisition":"theocracy","faith_protest":"secular","lower_revolt":"segregated","rich_leave":"egalitarian","women_council":"patriarchal","men_complaint":"matriarchal","monopoly":"free_market","black_market":"controlled","library":"cultured","book_burning":"obscurantist","excess":"hedonist","zealots":"ascetic","free_riders":"communal","strike":"capitalist"}
const COOLDOWN := 30
const REGIME_COOLDOWN := 25

static func ids() -> Array:
	return INCIDENTS+REGIME_EVENTS.keys()

static func cooldown(id: String) -> int:
	return REGIME_COOLDOWN if REGIME_EVENTS.has(id) else COOLDOWN

static func weight(sim, id: String, day: int) -> float:
	var s: Dictionary = sim.state
	if REGIME_EVENTS.has(id):
		if not Society.has(s,str(REGIME_EVENTS[id])): return 0.0
		match id:
			"excess": return 1.2 if not pleasure_places(sim).is_empty() else 0.0
			"zealots": return 1.2 if not pleasure_places(sim).is_empty() and faithful(sim,CIRCLE).size() >= 3 else 0.0
			"inquisition": return 1.2 if faithful(sim,FLAME).size() >= 3 else 0.0
			"lower_revolt","rich_leave": return 1.2 if not tenants_of(sim,"B03").is_empty() else 0.0
			"military_coup": return 1.2 if guards(sim).size() >= 2 else 0.0
		return 1.2
	match id:
		"phantom_rations": return 0.6 if day >= 10 else 0.0
		"weighted_scale": return 0.5 if day >= 8 else 0.0
		"missing_medicine": return 0.5 if day >= 15 and not sim.agents.building_for("B17").is_empty() else 0.0
		"tribute_reserve": return 0.5 if day >= 25 and int(Burners.ensure(s).visits) >= 1 else 0.0
		"cut_pipes": return 0.5 if day >= 15 else 0.0
		"drugged_water": return 0.5 if day >= 20 and str(s.get("laws",{}).get("drugs","none")) != "forbidden" else 0.0
		"sweet_sleep": return 0.5 if day >= 20 and not sim.agents.building_for("B23").is_empty() and not present_faiths(sim).is_empty() else 0.0
		"guard_first": return 0.6 if day >= 10 and guards(sim).size() >= 1 else 0.0
		"upper_bowls": return 0.6 if day >= 12 and not tenants_of(sim,"B03").is_empty() else 0.0
		"workshop_debt": return 0.5 if day >= 15 else 0.0
		"gate_register": return 0.5 if day >= 12 else 0.0
		"pink_meat": return 0.4 if day >= 15 else 0.0
		"women_guard": return 0.5 if day >= 15 and not ev_done(sim,"women_guard") else 0.0
		"widow_home": return 0.5 if day >= 20 else 0.0
		"school": return 0.5 if day >= 12 and children(sim).size() >= 3 and not ev_done(sim,"school") else 0.0
		"old_books": return 0.4 if day >= 18 else 0.0
		"feast": return 0.5 if day >= 14 and sim.ledger.amount(RAW) >= 20000 else 0.0
		"fast_preacher": return 0.4 if day >= 16 and faithful(sim,CIRCLE).size() >= 3 else 0.0
		# One event for each public faith, once it has a following in the bastion.
		"matrices": return 0.4 if day >= 20 and faithful(sim,CIRCLE).size() >= 3 else 0.0
		"names_reading": return 0.4 if day >= 20 and faithful(sim,WITNESSES).size() >= 3 else 0.0
		"tightening_hum": return 0.4 if day >= 15 and faithful(sim,LISTENERS).size() >= 3 and not housing_blocks(sim).is_empty() else 0.0
		"hum_silence","hum_slow": return 0.25 if day >= 10 else 0.0
		"hum_fast": return 0.25 if day >= 15 else 0.0
		"radio_signal": return 0.3 if day >= 25 and faithful(sim,LISTENERS).size() >= 2 and sim.economy.balance("public") >= 2000 and not ev_done(sim,"radio_signal") else 0.0
		"sacred_fuel": return 0.4 if day >= 15 and faithful(sim,FLAME).size() >= 3 and sim.ledger.amount("R04") >= 10000 else 0.0
		"common_kitchen": return 0.5 if day >= 12 else 0.0
		"private_workshop": return 0.5 if day >= 20 and not owned_workshops(sim).is_empty() and not richest(sim).is_empty() and sim.economy.balance(richest(sim)[0].id) >= 2000 else 0.0
	return 0.0

static func prepare(sim, id: String, rng: RandomNumberGenerator) -> Dictionary:
	match id:
		"phantom_rations":
			var lost: int = mini(sim.ledger.amount(FOOD),rng.randi_range(10,25))
			if lost > 0: sim.ledger.apply({FOOD:-lost},"phantom_rations","public")
			return {"lost":lost}
		"cut_pipes":
			# The leak has already happened.
			var lost: int = int(sim.ledger.amount(WATER)/5)
			if lost > 0: sim.ledger.apply({WATER:-lost},"cut_pipes","public")
			return {"liters":int(lost/1000)}
		"drugged_water","sweet_sleep":
			var faith_id: int = -1
			if id == "sweet_sleep":
				var present: Array = present_faiths(sim)
				if present.is_empty(): return {"cancel":true}
				faith_id = int(present[rng.randi_range(0,present.size()-1)])
			var pool: Array = adults(sim)
			var sick: int = 0
			for i in range(mini(pool.size(),rng.randi_range(3,6))):
				var p: Dictionary = pool.pop_at(rng.randi_range(0,pool.size()-1))
				p.health = maxi(1,int(p.health)-15)
				sick += 1
			if faith_id >= 0: return {"sick":sick,"faith":faith_id}
			return {"sick":sick}
		"workshop_debt":
			var staff: Array = adults(sim).filter(func(p): return p.work_id != "")
			if staff.is_empty(): return {"cancel":true}
			var w: Dictionary = staff[rng.randi_range(0,staff.size()-1)]
			return {"worker":w.id,"worker_name":w.name}
		"widow_home":
			var women: Array = adults(sim).filter(func(p): return Agents.gender_of(p) == "female" and int(p.age) >= 30)
			if women.is_empty(): return {"cancel":true}
			var w: Dictionary = women[rng.randi_range(0,women.size()-1)]
			return {"widow":w.id,"widow_name":w.name}
		"private_workshop":
			if owned_workshops(sim).is_empty() or richest(sim).is_empty(): return {"cancel":true}
			return {"buyer_name":richest(sim)[0].name,"workshop":str(owned_workshops(sim)[0].definition_id)}
		"purge":
			var hostile: Array = adults(sim)
			hostile.sort_custom(func(a,b): return int(a.support) < int(b.support) or (int(a.support) == int(b.support) and str(a.id) < str(b.id)))
			return {"count":mini(3,hostile.size())}
		# The outcome of a gamble is drawn when the event opens.
		"matrices": return {"roll":rng.randf(),"seed":rng.randi()}
		"hum_fast": return {"roll":rng.randf(),"seed":rng.randi()}
		"radio_signal":
			var ask: int = maxi(1000,int(sim.economy.balance("public")*3/1000)*100)
			return {"ask":int(ask/100),"ask_cents":ask,"roll":rng.randf(),"delay":rng.randi_range(30,60)}
		"tightening_hum":
			var blocks: Array = housing_blocks(sim)
			if blocks.is_empty(): return {"cancel":true}
			return {"roll":rng.randf(),"home":str(blocks[rng.randi_range(0,blocks.size()-1)].id)}
		"rich_leave":
			return {"count":mini(4,tenants_of(sim,"B03").size())}
	return {}

static func options(sim, id: String, d: Dictionary) -> Array:
	match id:
		"phantom_rations": return [opt("punish",{"order":3,"freedom":-1}),opt("register",{"order":1,"money":-1,"freedom":1}),opt("guards",{"order":2,"safety":1,"freedom":-2})]
		"weighted_scale": return [opt("fine",{"order":2,"money":1}),opt("stamp",{"order":2,"money":-1}),opt("market",{"money":2,"freedom":2,"order":-1})]
		"missing_medicine": return [opt("porter",{"order":2,"freedom":-1}),opt("investigate",{"safety":1,"money":-1,"morale":1}),opt("lock",{"order":2,"safety":2,"freedom":-1})]
		"tribute_reserve": return [opt("expose",{"order":2,"safety":-1}),opt("replace",{"order":1}),opt("hide",{"food":2,"safety":-2})]
		"cut_pipes": return [opt("curfew",{"order":3,"freedom":-3}),opt("patrols",{"freedom":2,"safety":1,"order":-1}),opt("reward",{"money":-1,"order":1})]
		"drugged_water":
			var list: Array = [opt("ban",{"order":2,"safety":2,"freedom":-2,"mafia":-2})]
			if not sim.agents.building_for("B17").is_empty(): list.append(opt("dispensary",{"safety":2,"order":1}))
			list.append(opt("seller",{"order":2,"money":-1}))
			return list
		"sweet_sleep": return [opt("close",{"order":2,"faith":-3}),opt("faiths",{"faith":3,"order":-1}),opt("council",{"safety":1,"money":-1,"order":1})]
		"guard_first": return [opt("privilege",{"order":2,"safety":1,"freedom":-2}),opt("punish",{"freedom":2,"morale":1,"order":-1}),opt("canteen",{"order":1,"money":-1})]
		"upper_bowls": return [opt("same",{"morale":2,"children":1,"money":-1}),opt("keep",{"order":1,"money":1}),opt("pay",{"money":3,"freedom":1,"morale":-1})]
		"workshop_debt": return [opt("compensate",{"morale":2,"children":1,"money":-2}),opt("foreman",{"order":2}),opt("private",{"money":2,"freedom":1,"morale":-1})]
		"gate_register": return [opt("open",{"freedom":3,"order":-1}),opt("trust",{"order":2,"safety":1,"freedom":-1}),opt("quiet",{"order":2,"freedom":-2})]
		"pink_meat":
			var list: Array = [opt("eat",{"food":3,"safety":-2}),opt("burn",{"safety":2,"food":-1})]
			if has_mafia(sim): list.append(opt("sell",{"money":2,"mafia":2}))
			return list
		"women_guard": return [opt("allow",{"safety":2,"freedom":2,"order":-1}),opt("refuse",{"order":2,"freedom":-2}),opt("own",{"safety":2,"freedom":1})]
		"school": return [opt("open",{"children":3,"money":-1,"morale":1}),opt("workshops",{"money":1,"food":1,"children":1}),opt("refuse",{"money":1,"order":1,"children":-1})]
		"old_books":
			var list: Array = [opt("archive",{"order":1,"morale":1}),opt("faiths",{"faith":3})]
			list.append(opt("sell",{"money":2,"mafia":1} if has_mafia(sim) else {"money":2}))
			return list
		"common_kitchen": return [opt("pool",{"food":1,"morale":1,"children":1,"freedom":-1}),opt("families",{"freedom":2}),opt("paid",{"money":2,"morale":-1})]
		"private_workshop": return [opt("sell",{"money":3,"freedom":1,"morale":-1}),opt("lease",{"money":2,"order":1}),opt("refuse",{"morale":1,"order":1,"money":-1})]
		"free_riders": return [opt("duty",{"order":3,"freedom":-2}),opt("accept",{"morale":2,"food":-1}),opt("by_work",{"food":2,"money":1,"morale":-1})]
		"strike": return [opt("bonus",{"morale":2,"money":-2}),opt("break",{"order":3,"freedom":-2,"morale":-2}),opt("wait",{"money":1,"food":-2})]
		"feast": return [opt("feast",{"morale":3,"food":-2}),opt("modest",{"morale":1,"food":-1}),opt("fast",{"faith":2,"food":1,"morale":-1})]
		"fast_preacher": return [opt("decree",{"faith":2,"food":2,"morale":-2}),opt("preach",{"freedom":1,"faith":1}),opt("expel",{"order":1,"morale":1,"faith":-2})]
		"matrices": return [opt("allow",{"faith":3,"food":2,"safety":-3}),opt("refuse",{"safety":2,"faith":-2}),opt("outside",{"faith":1,"food":1,"safety":1})]
		"names_reading": return [opt("allow",{"freedom":3,"morale":-1,"faith":2}),opt("forbid",{"order":3,"freedom":-2,"faith":-2}),opt("partial",{"order":1,"faith":1})]
		"tightening_hum": return [opt("heed",{"safety":3,"morale":-1}),opt("ignore",{"order":1,"safety":-3}),opt("measure",{"safety":2,"money":-1,"faith":1})]
		"hum_silence":
			var list: Array = [opt("good",{"faith":2,"morale":2}),opt("bad",{"order":2,"morale":-2})]
			if faithful(sim,LISTENERS).size() >= 1: list.append(opt("measure",{"safety":1,"money":-1,"faith":1}))
			return list
		"hum_slow":
			var list: Array = [opt("omen",{"faith":2,"morale":2}),opt("cut",{"food":3,"safety":-1}),opt("quiet",{"order":1})]
			if faithful(sim,LISTENERS).size() >= 1: list.append(opt("measure",{"safety":1,"money":-1,"faith":1}))
			return list
		"hum_fast":
			var list: Array = [opt("walls",{"safety":3,"money":-2}),opt("calm",{"order":1,"safety":-2})]
			if faithful(sim,LISTENERS).size() >= 1: list.append(opt("chant",{"safety":2,"faith":2}))
			return list
		"radio_signal": return [opt("send",{"money":-3,"freedom":1}),opt("half",{"money":-1}),opt("refuse",{"money":1,"order":1})]
		"sacred_fuel": return [opt("give",{"faith":3,"safety":-1}),opt("refuse",{"safety":1,"faith":-2}),opt("dispensary",{"safety":2,"faith":1,"morale":1})]
		"excess": return [opt("curfew",{"order":2,"mafia":-1,"morale":-1}),opt("let",{"morale":2,"mafia":2,"safety":-1}),opt("tax",{"money":2,"mafia":-1})]
		"zealots": return [opt("punish",{"order":2,"faith":-2}),opt("close",{"faith":3,"mafia":-3,"morale":-1}),opt("ignore",{"faith":1,"order":-2})]
		"library": return [opt("fund",{"morale":2,"children":1,"money":-2}),opt("refuse",{"money":1,"order":1})]
		"book_burning": return [opt("allow",{"faith":4,"order":1,"freedom":-3}),opt("refuse",{"freedom":2,"faith":-3}),opt("hide",{"order":2,"faith":-1})]
		"widow_home": return [opt("brother",{"order":2,"freedom":-2}),opt("widow",{"children":2,"freedom":2,"order":-1}),opt("share",{"morale":1,"order":1})]
		"purge": return [opt("exile",{"order":4,"freedom":-4,"morale":-2}),opt("warn",{"order":2,"freedom":-1}),opt("listen",{"freedom":2,"morale":2,"order":-2})]
		"election": return [opt("hold",{"freedom":3,"morale":2,"order":-1}),opt("postpone",{"order":2,"freedom":-3})]
		"military_coup": return [opt("grant",{"safety":3,"order":2,"freedom":-3}),opt("refuse",{"freedom":2,"safety":-2}),opt("pay",{"safety":1,"money":-2})]
		"defence_neglect": return [opt("fund",{"safety":3,"money":-2}),opt("volunteers",{"safety":1,"freedom":1,"morale":1}),opt("ignore",{"money":1,"safety":-2})]
		"inquisition": return [opt("allow",{"faith":4,"order":2,"freedom":-4}),opt("refuse",{"freedom":2,"faith":-3}),opt("root",{"faith":1,"order":2,"safety":1})]
		"faith_protest": return [opt("holiday",{"faith":3,"morale":1,"money":-1}),opt("refuse",{"order":2,"faith":-3})]
		"lower_revolt": return [opt("repress",{"order":4,"freedom":-3,"morale":-3}),opt("concede",{"morale":3,"children":1,"order":-2}),opt("share",{"food":-2,"morale":2})]
		"rich_leave": return [opt("privileges",{"money":2,"order":1,"morale":-1}),opt("let_go",{"morale":1,"money":-2}),opt("tax",{"money":2,"order":1,"freedom":-1})]
		"women_council": return [opt("grant",{"freedom":3,"morale":1,"order":-1}),opt("refuse",{"order":2,"freedom":-2}),opt("partial",{"order":1,"freedom":1})]
		"men_complaint": return [opt("grant",{"freedom":2,"morale":1,"order":-1}),opt("refuse",{"order":2,"freedom":-1}),opt("partial",{"order":1,"freedom":1})]
		"monopoly": return [opt("requisition",{"order":2,"money":-1,"freedom":-2}),opt("let",{"money":2,"freedom":2,"morale":-2}),opt("tax",{"money":2,"order":1})]
		"black_market": return [opt("crack",{"order":3,"mafia":-4,"safety":-1}),opt("legalize",{"freedom":3,"money":1,"mafia":1}),opt("ignore",{"mafia":3,"order":-2})]
	return []

# Effects. Returns {"replace_advisor":id, "leaning":...} when an advisor must change.
static func apply(sim, id: String, option: String, d: Dictionary, day: int) -> Dictionary:
	var s: Dictionary = sim.state
	sim.economy.ensure_organizations()
	var rel: Dictionary = s.economy.relations
	match id:
		"phantom_rations":
			if option == "punish": shift(workers_at(sim,"B10"),-5)
			elif option == "register": pay(sim,300,"ration_register")
			else:
				shift(guards(sim),2)
				shift(adults(sim).filter(func(p): return p.occupation_id != "guard"),-1)
		"weighted_scale":
			if option == "stamp": pay(sim,200,"scale_stamps")
			elif option == "market": shift(poor(sim),-2)
			else: shift(adults(sim),1)
		"missing_medicine":
			if option == "porter": shift(poor(sim),-2)
			elif option == "investigate":
				pay(sim,500,"investigation")
				shift(adults(sim),1)
				note(sim,"healer",{})
			else: shift(guards(sim),1)
		"tribute_reserve":
			var b: Dictionary = Burners.ensure(s)
			if option == "expose":
				shift(adults(sim),2)
				return {"replace_advisor":lowest_trust(sim)}
			elif option == "hide":
				var qty: int = mini(sim.ledger.room(RAW),20000)
				if qty > 0: sim.ledger.apply({RAW:qty},"hidden_reserve","public")
				b.relation = maxi(0,int(b.relation)-5)
				note(sim,"hidden",{})
		"cut_pipes":
			if option == "curfew":
				shift(adults(sim),-2)
			elif option == "patrols": shift(adults(sim),1)
			else: pay(sim,300,"reward")
		"drugged_water":
			var l: Dictionary = s.get("laws",{})
			if option == "ban":
				if not l.is_empty(): l.drugs = "forbidden"
				rel["mafia"] = maxf(0.0,float(rel["mafia"])-5.0)
			elif option == "dispensary":
				if not l.is_empty(): l.drugs = "public"
			else: note(sim,"seller",{})
		"sweet_sleep":
			if option == "close":
				var hall: Dictionary = sim.agents.building_for("B23")
				if not hall.is_empty(): hall.closed_until = maxi(int(hall.get("closed_until",0)),day+7)
				for org in ["faith0","faith1","faith2","faith3"]: rel[org] = maxf(0.0,float(rel[org])-10.0)
			elif option == "faiths":
				var org: String = "faith%d" % int(d.get("faith",0))
				rel[org] = minf(100.0,float(rel[org])+8.0)
				note(sim,"faiths",{})
			else:
				pay(sim,500,"investigation")
				note(sim,"council",{})
		"guard_first":
			if option == "privilege":
				shift(guards(sim),4)
				shift(workers_at(sim,"B10"),-3)
			elif option == "punish":
				shift(guards(sim),-4)
				shift(workers_at(sim,"B10"),2)
			else: pay(sim,500,"guard_canteen")
		"upper_bowls":
			var rich: Array = tenants_of(sim,"B03")
			var rich_ids: Dictionary = {}
			for p in rich: rich_ids[p.id] = true
			var others: Array = adults(sim).filter(func(p): return not rich_ids.has(p.id))
			if option == "same":
				shift(rich,-3)
				shift(others,2)
			elif option == "keep":
				shift(rich,1)
				shift(others,-1)
			else:
				shift(rich,2)
				shift(poor(sim),-3)
		"workshop_debt":
			var w: Dictionary = person(sim,str(d.worker))
			if option == "compensate":
				if not w.is_empty(): sim.economy.transfer("public",w.id,500,"compensation")
				shift(adults(sim).filter(func(p): return p.work_id != ""),1)
			elif option == "foreman": shift(adults(sim),1)
			else:
				if not w.is_empty(): shift([w],-6)
		"gate_register":
			if option == "open":
				shift(adults(sim),1)
				shift(guards(sim),-2)
			elif option == "trust": shift(guards(sim),2)
			else: shift(adults(sim),-1)
		"pink_meat":
			if option == "eat":
				var rng := RandomNumberGenerator.new()
				rng.seed = int((str(s.seed)+"pink%d" % day).hash())
				var qty: int = mini(sim.ledger.room(RAW),rng.randi_range(15,30)*1000)
				if qty > 0: sim.ledger.apply({RAW:qty},"pink_meat","public")
				if rng.randf() < 0.3:
					var pool: Array = adults(sim)
					for i in range(mini(pool.size(),rng.randi_range(2,5))):
						var sick: Dictionary = pool.pop_at(rng.randi_range(0,pool.size()-1))
						sick.health = maxi(1,int(sick.health)-20)
					note(sim,"sick",{})
				else: note(sim,"fine",{})
			elif option == "sell":
				sim.economy.transfer("mafia","public",800,"pink_meat")
		"women_guard":
			var women: Array = adults(sim).filter(func(p): return Agents.gender_of(p) == "female")
			var men: Array = adults(sim).filter(func(p): return Agents.gender_of(p) == "male")
			if option == "allow":
				shift(women,2)
				shift(guards(sim),-1)
			elif option == "refuse":
				shift(women,-3)
				shift(guards(sim),1)
			else:
				shift(women,3)
				shift(men,-1)
		"widow_home":
			var women: Array = adults(sim).filter(func(p): return Agents.gender_of(p) == "female")
			var men: Array = adults(sim).filter(func(p): return Agents.gender_of(p) == "male")
			var widow: Dictionary = person(sim,str(d.widow))
			if option == "brother":
				shift(women,-2)
				shift(men,1)
				if not widow.is_empty(): shift([widow],-10)
			elif option == "widow":
				shift(women,2)
				shift(men,-1)
			else: shift(adults(sim),1)
		"school":
			var parents: Array = parents_of(sim)
			if option == "open":
				pay(sim,500,"school")
				shift(parents,2)
			elif option == "workshops": shift(parents,1)
			else: shift(parents,-1)
		"old_books":
			if option == "archive": shift(adults(sim).filter(func(p): return int(p.age) < 30),1)
			elif option == "faiths":
				rel["faith%d" % WITNESSES] = minf(100.0,float(rel["faith%d" % WITNESSES])+8.0)
			else: sim.economy.transfer("mafia" if has_mafia(sim) and sim.economy.balance("mafia") >= 500 else "external","public",500,"old_books")
		"common_kitchen":
			if option == "pool": shift(poor(sim),2)
			elif option == "families": shift(adults(sim),1)
			else:
				shift(poor(sim),-2)
				for p in adults(sim).filter(func(x): return sim.economy.balance(x.id) >= 200): sim.economy.transfer(p.id,"public",100,"kitchen_fee")
		"private_workshop":
			var buyer: Dictionary = richest(sim)[0] if not richest(sim).is_empty() else {}
			var shop: Dictionary = owned_workshops(sim)[0]
			if option == "sell" and not buyer.is_empty():
				var price: int = mini(2000,sim.economy.balance(buyer.id))
				sim.economy.transfer(buyer.id,"public",price,"workshop_sale")
				shop.private_owner = buyer.id
				shift([buyer],10)
				shift(workers_at(sim,str(shop.definition_id)),-2)
				note(sim,"sold",{"name":buyer.name})
			elif option == "lease" and not buyer.is_empty():
				sim.economy.transfer(buyer.id,"public",mini(800,sim.economy.balance(buyer.id)),"workshop_lease")
			else: shift(poor(sim),1)
		"free_riders":
			if option == "duty": shift(adults(sim).filter(func(p): return p.work_id == ""),-4)
			elif option == "accept": shift(adults(sim).filter(func(p): return p.work_id != ""),-2)
			else:
				shift(adults(sim).filter(func(p): return p.work_id == ""),-3)
				shift(adults(sim).filter(func(p): return p.work_id != ""),2)
		"strike":
			var staff: Array = adults(sim).filter(func(p): return p.work_id != "" and p.occupation_id != "guard")
			if option == "bonus":
				for p in staff.slice(0,20): sim.economy.transfer("public",p.id,mini(100,sim.economy.balance("public")),"strike_bonus")
				shift(staff,2)
			elif option == "break":
				shift(staff,-5)
				shift(guards(sim),1)
			else:
				for b in sim.state.map.buildings:
					if str(b.definition_id) in ["B09","B12","B13","B14"] and not b.has("site"): b.closed_until = maxi(int(b.get("closed_until",0)),day+2)
				note(sim,"stopped",{})
		"feast":
			var qty: int = mini(sim.ledger.amount(RAW),(20000 if option == "feast" else 8000) if option != "fast" else 0)
			if qty > 0: sim.ledger.apply({RAW:-qty},"feast","public")
			if option == "feast": shift(adults(sim),3)
			elif option == "modest": shift(adults(sim),1)
			else: shift(adults(sim).filter(func(p): return int(p.get("faith",-1)) in [0,1,2,3]),2)
		"fast_preacher":
			var circle: Array = faithful(sim,CIRCLE)
			var org: String = "faith%d" % CIRCLE
			if option == "decree":
				shift(circle,3)
				shift(adults(sim).filter(func(p): return int(p.get("faith",-1)) != CIRCLE),-1)
				rel[org] = minf(100.0,float(rel[org])+8.0)
				var bowl: int = mini(sim.ledger.amount(RAW),adults(sim).size()*250)
				if bowl > 0: sim.ledger.apply({RAW:bowl},"common_bowl","public")
			elif option == "expel":
				shift(circle,-3)
				rel[org] = maxf(0.0,float(rel[org])-8.0)
		"excess":
			if option == "curfew":
				for b in pleasure_places(sim): b.closed_until = maxi(int(b.get("closed_until",0)),day+3)
				rel["mafia"] = maxf(0.0,float(rel["mafia"])-5.0)
			elif option == "let":
				for p in adults(sim).filter(func(x): return float(x.get("economic_traits",{}).get("alcohol",0.0)) >= 0.7): p.health = maxi(1,int(p.health)-5)
			else:
				sim.economy.transfer("mafia","public",mini(1000,sim.economy.balance("mafia")),"pleasure_tax")
		"zealots":
			var places: Array = pleasure_places(sim)
			if option == "punish":
				shift(faithful(sim,CIRCLE),-3)
				rel["faith%d" % CIRCLE] = maxf(0.0,float(rel["faith%d" % CIRCLE])-6.0)
			elif option == "close":
				for b in places: b.closed_until = maxi(int(b.get("closed_until",0)),day+7)
				rel["mafia"] = maxf(0.0,float(rel["mafia"])-10.0)
				rel["faith%d" % CIRCLE] = minf(100.0,float(rel["faith%d" % CIRCLE])+5.0)
			elif not places.is_empty():
				places[0].condition = maxf(0.0,float(places[0].get("condition",100.0))-20.0)
				note(sim,"smashed",{})
		"library":
			if option == "fund":
				pay(sim,1000,"reading_room")
				shift(adults(sim),2)
			else: shift(adults(sim).filter(func(p): return int(p.age) < 30),-2)
		"book_burning":
			var believers: Array = adults(sim).filter(func(p): return int(p.get("faith",-1)) in [0,1,2,3])
			var others: Array = adults(sim).filter(func(p): return not int(p.get("faith",-1)) in [0,1,2,3])
			var witnesses: String = "faith%d" % WITNESSES
			if option == "allow":
				shift(believers.filter(func(p): return int(p.faith) != WITNESSES),3)
				shift(others,-3)
				shift(faithful(sim,WITNESSES),-6)
				rel[witnesses] = maxf(0.0,float(rel[witnesses])-15.0)
				note(sim,"burned",{})
			elif option == "refuse": shift(believers.filter(func(p): return int(p.faith) != WITNESSES),-3)
			else:
				shift(others,1)
				rel[witnesses] = minf(100.0,float(rel[witnesses])+8.0)
		"purge":
			if option == "exile":
				var hostile: Array = adults(sim)
				hostile.sort_custom(func(a,b): return int(a.support) < int(b.support) or (int(a.support) == int(b.support) and str(a.id) < str(b.id)))
				var gone: Array = []
				for p in hostile.slice(0,int(d.count)):
					gone.append(p.name)
					sim.agents.emigrate(p,sim.economy)
				shift(adults(sim),-3)
				note(sim,"exiled",{"names":", ".join(gone)})
			elif option == "warn": shift(adults(sim),-1)
			else: shift(adults(sim),2)
		"election":
			if option == "hold":
				shift(adults(sim),3)
				return {"replace_advisor":lowest_trust(sim)}
			shift(adults(sim),-3)
		"military_coup":
			if option == "grant":
				shift(guards(sim),5)
				shift(adults(sim).filter(func(p): return p.occupation_id != "guard"),-2)
				return {"replace_advisor":lowest_trust(sim),"leaning":"military"}
			elif option == "refuse":
				shift(guards(sim),-8)
			else:
				pay(sim,1000,"guard_pay")
				shift(guards(sim),3)
		"defence_neglect":
			if option == "fund":
				pay(sim,1000,"defence")
				for b in sim.state.map.buildings:
					if str(b.definition_id) in ["B04","B05","B21","B22"]: b.condition = minf(100.0,float(b.get("condition",100.0))+20.0)
			elif option == "volunteers": shift(adults(sim),1)
			else:
				for b in sim.state.map.buildings:
					if str(b.definition_id) in ["B04","B05","B21","B22"]: b.condition = maxf(0.0,float(b.get("condition",100.0))-10.0)
		"inquisition":
			# The Last Flame hunts whoever seems to side with the fungus: the Patient
			# Root, but also the Circle, which speaks of communion with the Humus.
			var flame: String = "faith%d" % FLAME
			var circle: String = "faith%d" % CIRCLE
			if option == "allow":
				var suspects: Array = faithful(sim,CIRCLE)
				suspects.sort_custom(func(a,b): return str(a.id) < str(b.id))
				shift(suspects,-5)
				shift(faithful(sim,FLAME),3)
				var gone: int = 0
				for p in suspects.slice(0,2):
					sim.agents.emigrate(p,sim.economy)
					gone += 1
				rel[flame] = minf(100.0,float(rel[flame])+10.0)
				rel[circle] = maxf(0.0,float(rel[circle])-20.0)
				note(sim,"fled",{"count":gone})
			elif option == "refuse":
				shift(faithful(sim,FLAME),-4)
				rel[flame] = maxf(0.0,float(rel[flame])-12.0)
			else:
				shift(adults(sim),1)
				rel[flame] = minf(100.0,float(rel[flame])+3.0)
		"matrices":
			var circle_org: String = "faith%d" % CIRCLE
			if option == "allow":
				rel[circle_org] = minf(100.0,float(rel[circle_org])+10.0)
				shift(faithful(sim,CIRCLE),3)
				if float(d.get("roll",0.0)) < 0.6:
					sim.ledger.apply({"R17":mini(3000,sim.ledger.room("R17"))},"matrice","public")
					note(sim,"fed",{})
				else:
					var blocks: Array = housing_blocks(sim)
					if not blocks.is_empty(): blocks[0].condition = maxf(0.0,float(blocks[0].get("condition",100.0))-30.0)
					shift(adults(sim).filter(func(p): return int(p.get("faith",-1)) != CIRCLE),-3)
					# The burst calls the Crocheuses to the walls.
					var raid: Dictionary = crocheuse_raid(sim,day,int(d.get("seed",0)),0)
					note(sim,"burst_"+str(raid.outcome),{"dead":raid.dead})
			elif option == "refuse":
				rel[circle_org] = maxf(0.0,float(rel[circle_org])-8.0)
				shift(faithful(sim,CIRCLE),-3)
			else:
				rel[circle_org] = minf(100.0,float(rel[circle_org])+3.0)
				sim.ledger.apply({"R17":mini(1000,sim.ledger.room("R17"))},"matrice","public")
		"names_reading":
			var witness_org: String = "faith%d" % WITNESSES
			if option == "allow":
				rel[witness_org] = minf(100.0,float(rel[witness_org])+10.0)
				shift(faithful(sim,WITNESSES),3)
				shift(adults(sim),-1)
			elif option == "forbid":
				rel[witness_org] = maxf(0.0,float(rel[witness_org])-12.0)
				shift(faithful(sim,WITNESSES),-4)
			else:
				rel[witness_org] = minf(100.0,float(rel[witness_org])+2.0)
		"tightening_hum":
			var listen_org: String = "faith%d" % LISTENERS
			var home: Dictionary = {}
			for b in sim.state.map.buildings:
				if str(b.id) == str(d.get("home","")): home = b
			var inmates: Array = adults(sim).filter(func(p): return str(p.home_id) == str(d.get("home","")))
			var burst: bool = float(d.get("roll",1.0)) < 0.5
			if option == "heed" or option == "measure":
				if option == "measure":
					pay(sim,500,"hum_measures")
					rel[listen_org] = minf(100.0,float(rel[listen_org])+6.0)
				shift(inmates,-1)
				if burst and not home.is_empty():
					home.condition = maxf(0.0,float(home.get("condition",100.0))-40.0)
					rel[listen_org] = minf(100.0,float(rel[listen_org])+6.0)
					note(sim,"burst_empty",{})
				else:
					if option == "heed": rel[listen_org] = maxf(0.0,float(rel[listen_org])-3.0)
					note(sim,"false_alarm",{})
			else:
				rel[listen_org] = maxf(0.0,float(rel[listen_org])-6.0)
				if burst and not home.is_empty():
					home.condition = maxf(0.0,float(home.get("condition",100.0))-40.0)
					inmates.sort_custom(func(a,b): return str(a.id) < str(b.id))
					var dead: int = 0
					for p in inmates.slice(0,2):
						sim.agents.die(p,"ronde",sim.economy)
						dead += 1
					shift(adults(sim),-3)
					note(sim,"burst_dead",{"dead":dead})
		"hum_silence":
			if option == "good":
				shift(adults(sim),1)
				shift(faithful(sim,LISTENERS),-1)
			elif option == "bad":
				shift(adults(sim),-2)
			else:
				pay(sim,500,"hum_measures")
				rel["faith%d" % LISTENERS] = minf(100.0,float(rel["faith%d" % LISTENERS])+6.0)
				note(sim,"measured",{})
		"hum_slow":
			set_hum(sim,"slow",day+10)
			if option == "omen": shift(adults(sim),2)
			elif option == "cut": shift(faithful(sim,LISTENERS),-2)
			elif option == "measure":
				pay(sim,500,"hum_measures")
				rel["faith%d" % LISTENERS] = minf(100.0,float(rel["faith%d" % LISTENERS])+6.0)
		"hum_fast":
			set_hum(sim,"fast",day+10)
			shift(adults(sim),-1)
			var bonus: int = 0
			if option == "walls":
				pay(sim,1000,"walls")
				bonus = 20
			elif option == "chant":
				bonus = 10
				rel["faith%d" % LISTENERS] = minf(100.0,float(rel["faith%d" % LISTENERS])+8.0)
				shift(faithful(sim,LISTENERS),3)
			if float(d.get("roll",1.0)) < 0.4:
				var raid: Dictionary = crocheuse_raid(sim,day,int(d.get("seed",0)),bonus)
				note(sim,"raid_"+str(raid.outcome),{"dead":raid.dead})
			else: note(sim,"passed",{})
		"radio_signal":
			if option == "refuse":
				shift(faithful(sim,LISTENERS),-2)
			else:
				var sent: int = int(d.ask_cents) if option == "send" else int(int(d.ask_cents)/200)*100
				sim.economy.transfer("public","external",mini(sent,sim.economy.balance("public")),"radio_bastion")
				sim.state.events.followups.append({"kind":"radio","day":day+int(d.delay),"paid":sent,"answer":float(d.roll) < 0.5})
		"sacred_fuel":
			var flame_org: String = "faith%d" % FLAME
			if option == "give":
				sim.ledger.apply({"R04":-mini(10000,sim.ledger.amount("R04"))},"sacred_fuel","public")
				rel[flame_org] = minf(100.0,float(rel[flame_org])+10.0)
				shift(faithful(sim,FLAME),3)
			elif option == "refuse":
				rel[flame_org] = maxf(0.0,float(rel[flame_org])-8.0)
				shift(faithful(sim,FLAME),-3)
			else:
				rel[flame_org] = minf(100.0,float(rel[flame_org])+4.0)
				shift(adults(sim).filter(func(p): return int(p.health) < 60),2)
		"faith_protest":
			var believers: Array = adults(sim).filter(func(p): return int(p.get("faith",-1)) in [0,1,2,3])
			if option == "holiday":
				shift(believers,4)
				for b in sim.state.map.buildings:
					if str(b.definition_id) in ["B09","B12","B13","B14"]: b.closed_until = maxi(int(b.get("closed_until",0)),day+1)
			else: shift(believers,-4)
		"lower_revolt":
			var rich: Array = tenants_of(sim,"B03")
			var rich_ids: Dictionary = {}
			for p in rich: rich_ids[p.id] = true
			var lower: Array = adults(sim).filter(func(p): return not rich_ids.has(p.id))
			if option == "repress":
				var rng := RandomNumberGenerator.new()
				rng.seed = int((str(s.seed)+"revolt%d" % day).hash())
				var dead: int = 0
				for i in range(rng.randi_range(0,2)):
					if lower.is_empty(): break
					sim.agents.die(lower.pop_at(rng.randi_range(0,lower.size()-1)),"repression",sim.economy)
					dead += 1
				shift(lower,-5)
				note(sim,"repressed",{"dead":dead})
			elif option == "concede":
				shift(lower,4)
				shift(rich,-3)
			else:
				var qty: int = mini(sim.ledger.amount(RAW),lower.size()*500)
				if qty > 0: sim.ledger.apply({RAW:-qty},"revolt_share","public")
				shift(lower,2)
		"rich_leave":
			var rich: Array = tenants_of(sim,"B03")
			if option == "privileges": shift(rich,4)
			elif option == "let_go":
				rich.sort_custom(func(a,b): return str(a.id) < str(b.id))
				for p in rich.slice(0,int(d.count)): sim.agents.emigrate(p,sim.economy)
				shift(poor(sim),2)
			else:
				for p in rich: sim.economy.transfer(p.id,"public",mini(500,sim.economy.balance(p.id)),"wealth_tax")
				shift(rich,-4)
		"women_council","men_complaint":
			var asking: String = "female" if id == "women_council" else "male"
			var them: Array = adults(sim).filter(func(p): return Agents.gender_of(p) == asking)
			var others: Array = adults(sim).filter(func(p): return Agents.gender_of(p) != asking)
			if option == "grant":
				shift(them,4)
				shift(others,-1)
				return {"replace_advisor":lowest_trust(sim),"gender":asking}
			elif option == "refuse": shift(them,-4)
			else: shift(them,1)
		"monopoly":
			if option == "requisition":
				shift(adults(sim),1)
				rel["mafia"] = maxf(0.0,float(rel["mafia"])-5.0)
			elif option == "let": shift(poor(sim),-3)
			else:
				var richest: Array = adults(sim)
				richest.sort_custom(func(a,b): return sim.economy.balance(a.id) > sim.economy.balance(b.id) or (sim.economy.balance(a.id) == sim.economy.balance(b.id) and str(a.id) < str(b.id)))
				if not richest.is_empty(): sim.economy.transfer(richest[0].id,"public",mini(1000,sim.economy.balance(richest[0].id)),"monopoly_tax")
		"black_market":
			if option == "crack":
				rel["mafia"] = maxf(0.0,float(rel["mafia"])-15.0)
				shift(adults(sim).filter(func(p): return bool(p.get("mafia_support",false))),-4)
			elif option == "legalize":
				var l: Dictionary = s.get("laws",{})
				if not l.is_empty() and str(l.get("drugs","none")) == "forbidden": l.drugs = "tolerated"
				shift(adults(sim),1)
			else: rel["mafia"] = minf(100.0,float(rel["mafia"])+10.0)
	return {}

# --- Helpers ---------------------------------------------------------------------------

static func opt(id: String, tags: Dictionary) -> Dictionary:
	return {"id":id,"tags":tags}

static func note(sim, key: String, values: Dictionary) -> void:
	var ev: Dictionary = sim.state.events
	ev.outcome = {"event":str(ev.pending.get("id","")),"key":key,"values":values}
	sim.log_fact("event_outcome",{"event":ev.outcome.event,"outcome":key})

static func pay(sim, cents: int, reason: String) -> void:
	sim.economy.transfer("public","external",mini(cents,sim.economy.balance("public")),reason)

static func ev_done(sim, id: String) -> bool:
	return sim.state.get("events",{}).get("history",{}).has(id)

static func adults(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 18)

static func guards(sim) -> Array:
	return adults(sim).filter(func(p): return p.occupation_id == "guard")

static func poor(sim) -> Array:
	return adults(sim).filter(func(p): return sim.economy.balance(p.id) < 200)

static func person(sim, id: String) -> Dictionary:
	for p in sim.state.residents:
		if str(p.id) == id: return p
	return {}

static func shift(people: Array, amount: int) -> void:
	for p in people:
		if p.alive: p.support = clampi(int(p.support)+amount,0,100)

static func workers_at(sim, definition_id: String) -> Array:
	var ids: Dictionary = {}
	for b in sim.state.map.buildings:
		if str(b.definition_id) == definition_id: ids[b.id] = true
	return adults(sim).filter(func(p): return ids.has(p.work_id))

static func tenants_of(sim, definition_id: String) -> Array:
	var ids: Dictionary = {}
	for b in sim.state.map.buildings:
		if str(b.definition_id) == definition_id and not b.has("site"): ids[b.id] = true
	return adults(sim).filter(func(p): return ids.has(p.home_id))

static func has_mafia(sim) -> bool:
	for bid in ["B31","B30","B43","B28","B45"]:
		if not sim.agents.building_for(bid).is_empty(): return true
	return false

static func owned_workshops(sim) -> Array:
	return sim.state.map.buildings.filter(func(b): return str(b.definition_id) in ["B11","B12","B13"] and not b.has("site") and str(b.get("owner","public")) == "public" and str(b.get("private_owner","")) == "")

static func richest(sim) -> Array:
	var list: Array = adults(sim)
	list.sort_custom(func(a,b): return sim.economy.balance(a.id) > sim.economy.balance(b.id) or (sim.economy.balance(a.id) == sim.economy.balance(b.id) and str(a.id) < str(b.id)))
	return list

static func set_hum(sim, mode: String, until: int) -> void:
	Society.set_hum(sim.state,mode,until)

# Crocheuses at the walls: the same reckoning as a Burner assault (defence against
# attack), but an overrun decimates the bastion instead of ending the run.
static func crocheuse_raid(sim, day: int, seed_value: int, bonus: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var attack: int = 20+int(day/5)+rng.randi_range(0,30)
	var guard: int = Burners.defence(sim)+bonus
	var ratio: float = float(guard)/maxf(1.0,float(attack))
	var outcome: String = "repelled" if ratio >= 1.2 else ("held" if ratio >= 0.8 else "overrun")
	var living: Array = sim.state.residents.filter(func(p): return p.alive and p.presence == "resident")
	living.sort_custom(func(a,b): return str(a.id) < str(b.id))
	var pool: Array = living.filter(func(p): return p.occupation_id == "guard") if outcome == "repelled" else living
	var losses: int = rng.randi_range(0,2) if outcome == "repelled" else (rng.randi_range(2,6) if outcome == "held" else int(living.size()*rng.randi_range(20,35)/100))
	var dead: int = 0
	for i in range(mini(losses,pool.size())):
		var victim: Dictionary = pool.pop_at(rng.randi_range(0,pool.size()-1))
		sim.agents.die(victim,"crocheuses",sim.economy)
		dead += 1
	if dead > 0: sim.agents.reconcile()
	sim.log_fact("crocheuse_raid",{"attack":attack,"defence":guard,"outcome":outcome,"dead":dead})
	return {"outcome":outcome,"dead":dead}

# The four public faiths, as numbered everywhere in the game.
const CIRCLE := 0
const WITNESSES := 1
const LISTENERS := 2
const FLAME := 3

static func faithful(sim, faith_id: int) -> Array:
	return adults(sim).filter(func(p): return int(p.get("faith",-1)) == faith_id)

static func present_faiths(sim) -> Array:
	var list: Array = []
	for i in range(4):
		if faithful(sim,i).size() >= 2: list.append(i)
	return list

static func housing_blocks(sim) -> Array:
	return sim.state.map.buildings.filter(func(b): return str(b.definition_id) in ["B02","B03"] and not b.has("site"))

static func pleasure_places(sim) -> Array:
	return sim.state.map.buildings.filter(func(b): return str(b.definition_id) in ["B30","B31","B43"] and not b.has("site"))

static func children(sim) -> Array:
	return sim.state.residents.filter(func(p): return p.alive and p.presence == "resident" and int(p.age) >= 6 and int(p.age) <= 14)

static func parents_of(sim) -> Array:
	var homes: Dictionary = {}
	for c in children(sim): homes[c.household_id] = true
	return adults(sim).filter(func(p): return homes.has(p.household_id))

static func lowest_trust(sim) -> String:
	var best: Dictionary = {}
	for a in sim.state.get("council",{}).get("advisors",[]):
		if best.is_empty() or int(a.trust) < int(best.trust): best = a
	return str(best.get("id",""))
