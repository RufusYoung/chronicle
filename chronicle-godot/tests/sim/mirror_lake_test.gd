extends "res://tests/sim/interest_pursuit_test.gd"

const Coast = preload("res://scripts/sim/situation/shore_rules.gd")


func _run() -> void:
	var total := 0
	var taken := 0
	for world_seed: int in [81001, 83149, 83147]:
		var game := NewAgent.new()
		var response := _call(game, "start", {"mode": "world", "scenario": "echo_realm", "seed": world_seed, "economy_variant": "world_situation_v5"})
		_check(response.ok, "starts passive %d %s" % [world_seed, response.get("error", "")])
		if not response.ok:
			continue
		var sim: Variant = game.model.session
		var before := {}
		for item: Dictionary in sim.PlayerLife.snapshot(sim.context, sim.stores, sim.get_time_summary()).get_items():
			before[item.item_instance_id] = int(item.quantity)
		response = _call(game, "advance", {"hours": 16})
		_check(response.ok, "passive day " + str(response.get("receipt", {}).get("error", response.get("error",""))))
		var scouts: Array = sim.stores.fact_store.find_facts_by_type("lake_scout")
		var attempts: Array = sim.stores.fact_store.find_facts_by_type("wilderness_attempt")
		print("PROBE ", world_seed, " ", scouts.map(func(f: Dictionary) -> String: return str(f.hour) + str(f.summary)), " ", attempts.map(func(f: Dictionary) -> String: return str(f.hour) + str(f.summary)))
		total += attempts.size()
		for f: Dictionary in attempts:
			_check(f.actor_id != sim.context.actor_id and not f.source_fact_ids.is_empty(), "resident acts from own observations")
			if f.passed:
				taken += 1
				var stock: Array = sim.stores.item_store.list_items_for_owner(f.target_id)
				var owned: Array = sim.stores.item_store.list_items_for_owner(f.actor_id)
				var left := 0
				for i: Dictionary in stock:
					if i.item_instance_id == f.item_instance_id:
						left += int(i.quantity)
				var removed := attempts.filter(func(a: Dictionary) -> bool: return a.passed and a.item_instance_id == f.item_instance_id).size()
				_check(before[f.item_instance_id] == left + removed, "exact stack conservation")
				_check(owned.any(func(i: Dictionary) -> bool: return i.display_name == f.item_name), "actual resident inventory")
			else:
				_check(f.injury > 0, "failure has a real injury")
		_check(not scouts.is_empty(), "residents went without waiting for a player")
		if world_seed == 83147:
			_check(attempts.is_empty(), "no phantom finds on empty shore")
	_check(total > 0 and taken > 0, "autonomous exploration leads to actual transfer")
	_finish()
