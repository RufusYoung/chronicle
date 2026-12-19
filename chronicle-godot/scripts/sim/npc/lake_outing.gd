extends RefCounted
## Residents choose from personal evidence. Only a resident at the deposit can inspect stock.

const Shore = preload("res://scripts/sim/situation/shore_rules.gd")
const Gear = preload("res://scripts/sim/equipment/resident_equipment.gd")
const Result = preload("res://scripts/sim/transaction/transaction_result.gd")
const Cart = preload("res://scripts/sim/economy/resident_food_carting.gd")
const Haul = preload("res://scripts/sim/economy/household_food_hauling.gd")
const Recipe = preload("res://scripts/sim/economy/work_recipe_service.gd")


static func hour(tick: Dictionary) -> int:
	return int(tick.day) * 24 + int(tick.hour)


static func eligible(state: Dictionary) -> bool:
	return int(state.get("age_years", 0)) >= 18 and int(state.get("health", 100)) >= 50 \
		and int(state.get("fatigue", 0)) < 7 and state.get("hunger") not in ["high", "extreme"] \
		and state.get("danger_opponent_id", "") == "" and state.get("alive", true)


static func proposal(snapshot: Variant, actor: Dictionary, tick: Dictionary, site: Dictionary, food: Dictionary, profiles: Array) -> Dictionary:
	var state: Dictionary = actor.states
	if not eligible(state):
		return {}
	var place := str(site.binding.location_id)
	var here: bool = state.location_id == place
	var now := hour(tick)
	var facts: Array = snapshot.get_facts_by_actor(actor.id)
	var pact := Shore.latest(facts, "lake_pact", place)
	var news := Shore.latest(facts, "lake_tip", place)
	var invited := int(pact.get("until", 0)) > now
	var tipped := int(news.get("until", 0)) > now
	var survey := Shore.latest(facts, "lake_scout", place)
	var last := int(survey.get("at", -100))
	var attempt := Shore.latest(facts, "wilderness_attempt", place)
	var done := not attempt.is_empty() and hour(attempt) >= last
	var newest := maxi(int(pact.get("at", -101)), int(news.get("at", -101)))
	var returned := Shore.latest(facts, "lake_return")
	if not returned.is_empty() and int(returned.at) >= newest and now - int(returned.at) < 24:
		return {}
	if last >= newest and last >= 0 and now - last < 24 and (done or not here or now - last > 2 or not survey.found):
		return {}
	if not here and not invited and not tipped:
		if int(tick.hour) < 10 or int(tick.hour) > 15:
			return {}
		if state.location_id not in [site.parent, site.other_exit] and state.get("daily_intent_id") != "lake":
			return {}
	var sources := Gear.danger_sources(snapshot, actor)
	var owned := Gear.owned(snapshot, actor)
	var carrier := Cart.is_carter(actor, food.get("carting", {})) or Haul.is_carrier(actor, food.get("hauling", {}))
	var needs_gear: bool = (carrier or not sources.is_empty()) and not owned.any(func(i: Dictionary) -> bool: return Gear.rating(i, "main_hand") > 0)
	var needs_tool := false
	for profile: Dictionary in profiles:
		if profile.get("occupation_id") != state.get("occupation_id") or profile.get("workplace_id") != state.get("workplace_id"):
			continue
		for spec: Dictionary in profile.get("work_recipe", {}).get("tools", []):
			if "rope" in spec.query.get("tags_all", []) and not owned.any(func(i: Dictionary) -> bool: return Recipe.matches(i, spec.query) and i.get("condition", {}).get("durability", 0) > spec.wear):
				needs_tool = true
	var seeks_work: bool = state.get("livelihood_status") == "unemployed"
	if here and not needs_tool and not needs_gear and not seeks_work and not invited and not tipped and owned.any(func(i: Dictionary) -> bool: return Gear.rating(i, "main_hand") > 0):
		return {}
	if not invited and not tipped and not needs_gear and not needs_tool and not seeks_work and not here:
		return {}
	var reason := "去堤岸找能防身的东西" if needs_gear else "去退水处找能用的工具"
	if needs_tool:
		reason = "手头缺耐用的绳子，去水边找找"
	var score := int(site.rules.outing_score) + (9 if needs_gear else 0)
	if invited or tipped:
		sources.append(str(pact.fact_id if invited else news.fact_id))
		score += 19
		reason = "赴约去浅岸相互照看" if invited else "沿着旅人指的路去找遗物"
	if here:
		reason = "在堤岸察看水线" if last < newest or last < 0 else "试着取回有用的东西"
		score += 15
	if state.get("temperament") == "cautious" and not invited:
		score -= 12
	return {"place": place, "sources": sources, "reason": reason, "score": score - int(state.get("fatigue", 0)) * 2,
		"seeking": "rope" if needs_tool else ("weapon" if needs_gear else "tools")}


static func resolve(snapshot: Variant, stores: Dictionary, tick: Dictionary, site: Dictionary, writer: Variant, results: Array) -> bool:
	var place := str(site.binding.location_id)
	var visitors: Array = snapshot.get_entities_by_type("person").filter(func(p: Dictionary) -> bool:
		return "generated_resident" in p.get("tags", []) and p.states.get("daily_activity") == "exploring" \
			and p.states.get("location_id") == place and p.states.get("daily_route_id", "") == "" and eligible(p.states))
	visitors.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a.id) < str(b.id))
	for actor: Dictionary in visitors:
		var result: Variant = _at_shore(snapshot, stores, tick, site, actor)
		if result == null:
			continue
		var action: Dictionary = result.facts_added.back()
		var observer: Dictionary = snapshot.player
		if action.fact_type == "wilderness_attempt" and observer.get("alive", false) \
				and observer.get("location_id") == place and observer.get("daily_route_id", "") == "":
			result.add_fact({"fact_id": action.fact_id + ".seen." + str(observer.id), "fact_type": "lake_seen",
				"actor_id": observer.id, "subject_id": actor.id, "location_id": place, "day": tick.day, "hour": tick.hour,
				"source_fact_ids": [action.fact_id], "summary": "你看到" + str(action.summary)})
		result.mark_resolved("resident_lake_outing")
		if not writer.apply_result(result, stores):
			return false
		results.append(result)
	return true


static func _at_shore(snapshot: Variant, stores: Dictionary, tick: Dictionary, site: Dictionary, actor: Dictionary) -> Variant:
	var place := str(site.binding.location_id)
	var now := hour(tick)
	var facts: Array = snapshot.get_facts_by_actor(actor.id)
	var previous := Shore.latest(facts, "lake_scout", place)
	var tip := Shore.latest(facts, "lake_tip", place)
	var pact := Shore.latest(facts, "lake_pact", place)
	var first: bool = previous.is_empty() or now - int(previous.at) >= 24 or int(previous.at) < maxi(int(tip.get("at", -1)), int(pact.get("at", -1)))
	var result := Result.new()
	var fid := "fact.lake.%s.%d" % [actor.id, now]
	var minute := (now - int(site.origin)) * 60
	var water := Shore.water(site, site.binding.phase_offset, minute, int(tick.hour))
	var carried := Shore.rope(snapshot.get_items_for_holder(actor.id))
	var penalty := Shore.penalty(site, facts, now) if Shore.calls(site, now) else 0
	var options := []
	var seen: Array = []
	var sightings := []
	var owns_weapon: bool = snapshot.get_items_for_holder(actor.id).any(func(i: Dictionary) -> bool: return Gear.rating(i, "main_hand") > 0)
	for feature: Dictionary in site.features:
		var owner := str(site.binding.features[feature.id])
		if stores.state_store.get_state(owner, "location_id", "") != place:
			continue
		# Read after the previous visitor's transaction, not from the round snapshot.
		for item: Dictionary in stores.item_store.list_items_for_owner(owner):
			var useful := (not owns_weapon and Gear.rating(item, "main_hand") > 0) or Gear.rating(item, "utility") > 0
			if not useful and not (carried.is_empty() and not Shore.rope([item]).is_empty()):
				continue
			seen.append(str(item.display_name))
			sightings.append({"feature": feature.id, "place": feature.name, "item": item.display_name})
			if first:
				continue
			var method := "hand" if carried.is_empty() else "rope"
			var later := Shore.water(site, site.binding.phase_offset, minute + (20 if method == "hand" else 30), int(tick.hour))
			var plan := Shore.plan(actor.id, actor.states, carried, facts, owner, feature, item, method, water, later, true, penalty)
			if plan.denial == "" and int(plan.chance) >= (3 if actor.states.get("temperament") == "cautious" else 1):
				options.append({"item": item, "plan": plan, "owner": owner, "method": method, "score": int(plan.chance) + (2 if useful else 0)})
	var causes: Array = []
	for fact: Dictionary in [pact, tip]:
		if int(fact.get("until", 0)) > now:
			causes.append(fact.fact_id)
	for fact: Dictionary in [Shore.protection(site, facts, now) if Shore.calls(site, now) else {}, previous]:
		if not fact.is_empty():
			causes.append(fact.fact_id)
	if first or seen.is_empty():
		var message := "%s在堤下看见了%s。" % [actor.display_name, "、".join(seen)] if not seen.is_empty() else "%s没找到合用的东西，准备另作打算。" % actor.display_name
		if first and Shore.calls(site, now) and penalty > 0 and (seen.is_empty() or actor.states.get("temperament") == "cautious"):
			message += "听了好一阵，才分清第二声是回声。"
			result.add_fact({"fact_id": fid + ".call", "fact_type": "lake_listen", "actor_id": actor.id,
				"location_id": place, "at": now, "day": tick.day, "hour": tick.hour, "source_fact_ids": [fid],
				"summary": "%s在勘察时辨清了鸟鸣。" % actor.display_name})
		result.add_fact({"fact_id": fid, "fact_type": "lake_scout", "actor_id": actor.id, "location_id": place, "at": now,
			"day": tick.day, "hour": tick.hour, "source_fact_ids": causes, "found": not seen.is_empty(), "seen": seen, "sightings": sightings, "summary": message})
		return result
	if options.is_empty():
		return null
	options.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.score > b.score if a.score != b.score else str(a.item.item_instance_id) < str(b.item.item_instance_id))
	var best: Dictionary = options[0]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([int(site.seed), str(actor.id), place, now])
	Shore.settle(result, actor.id, actor.states, best.item, carried, best.owner, best.method, best.plan,
		rng.randi_range(1, 6), fid, place, int(tick.day), int(tick.hour), now - int(site.origin), actor.display_name, causes)
	return result
