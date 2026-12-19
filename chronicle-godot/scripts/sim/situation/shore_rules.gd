extends RefCounted

const Market = preload("res://scripts/sim/economy/market_service.gd")
const Sources = preload("res://scripts/sim/item/item_causal_sources.gd")
const Recipe = preload("res://scripts/sim/economy/work_recipe_service.gd")


static func rope(items: Array) -> Dictionary:
	for item: Dictionary in items:
		if Recipe.matches(item, {"tags_all": ["rope"]}) and int(item.quantity) > 0 and int(item.get("condition", {}).get("durability", 0)) > 0:
			return item
	return {}


static func water(site: Dictionary, offset_hours: int, minutes: int, hour: int) -> Dictionary:
	var period := int(site.period_hours) * 60
	var offset := offset_hours * 60
	var phase := ((minutes + offset) % period) * 3 / period
	var boundary := ((minutes + offset) * 3 / period + 1) * period / 3 - (minutes + offset)
	return {"phase": phase, "name": ["退水，石面露出", "回水，低处渐湿", "涌水，窄石沿被淹"][phase],
		"changes_in_minutes": boundary, "epoch": (minutes + offset) * 3 / period,
		"night": hour < 6 or hour >= 18}


static func calls(site: Dictionary, hour: int) -> bool:
	return posmod(hour + int(site.seed) + int(site.binding.phase_offset), int(site.rules.bird_period)) < int(site.rules.call_hours)


static func protection(site: Dictionary, facts: Array, hour: int) -> Dictionary:
	for kind: String in ["lake_listen", "lake_warned", "lake_marker", "lake_steady"]:
		var f := latest(facts, kind, site.binding.location_id)
		if not f.is_empty() and (kind in ["lake_listen", "lake_warned"] or int(f.until) > hour):
			return f
	return {}


static func penalty(site: Dictionary, facts: Array, hour: int) -> int:
	return int(site.rules.penalty) if protection(site, facts, hour).is_empty() else 0


static func disoriented(facts: Array, place: String, hour: int) -> Dictionary:
	var slip := latest(facts, "wilderness_attempt", place)
	if slip.is_empty() or slip.get("passed", true) or int(slip.get("penalty", 0)) == 0:
		return {}
	var at := int(slip.day) * 24 + int(slip.hour)
	if not latest(facts, "lake_listen", place).is_empty():
		return {}
	if hour >= at + 2 or latest(facts, "lake_recovered", place).get("slip") == slip.fact_id:
		return {}
	return slip


static func latest(facts: Array, kind: String, location: String = "") -> Dictionary:
	for index: int in range(facts.size() - 1, -1, -1):
		var f: Dictionary = facts[index]
		if f.get("fact_type") == kind and (location == "" or f.get("location_id") == location):
			return f
	return {}


static func plan(actor: String, state: Dictionary, carried: Dictionary, facts: Array, target: String,
		feature: Dictionary, item: Dictionary, method: String, water_now: Dictionary, later: Dictionary,
		shared: bool, penalty: int = 0, foothold: bool = false) -> Dictionary:
	var water := water_now
	var minutes := 30 if method == "rope" else 20
	var level := maxi(int(water.phase), int(later.phase))
	var exposure := int(feature.exposure) + level
	var fatigue := 1 if method == "rope" else 2
	var attribute := int(state.get("dexterity", 10))
	var difficulty := 12 + exposure + int(state.get("fatigue", 0)) / 3 + (2 if water.night or later.night else 0) - (3 if method == "rope" else 0) + penalty
	if foothold:
		difficulty -= 2
	var denial := ""
	if level == 2 and int(feature.exposure) == 2:
		denial = "水已淹没窄石沿；可等水退、查看近岸，或从高处离开"
	elif int(state.get("health", 100)) < 20:
		denial = "伤势过重，先休养；高处退路仍可走"
	elif int(state.get("fatigue", 0)) + fatigue > 9:
		denial = "体力不足以完成并安全退回；先休整或离开"
	elif method == "rope" and carried.is_empty():
		denial = "需要本人携带至少1耐久的绳具；可以先勘察、徒手尝试或回去找绳"
	elif method == "hand" and facts.any(func(f: Dictionary) -> bool:
		return f.get("fact_type") == "wilderness_attempt" and f.get("actor_id") == actor \
			and f.get("target_id") == target and not f.get("passed", true) and f.get("water_epoch") == water.epoch):
		denial = "刚才失足的落脚点已不稳；这轮水况下须改用绳具，或等水势改变"
	elif shared and difficulty > attribute + 6:
		denial = "此刻够不到。等退水、休息，或换用绳具；鸟鸣时先在岸上辨向。"
	return {"minutes": minutes, "fatigue": fatigue, "attribute": attribute, "difficulty": difficulty,
		"penalty": penalty, "chance": clampi(7 - (difficulty - attribute), 0, 6), "damage": maxi(1, 2 + exposure * 2 - (3 if method == "rope" else 0)),
		"denial": denial, "water_epoch": water.epoch, "crosses_phase": water.phase != later.phase, "item_id": item.item_instance_id}


# Both callers re-read the holder before committing. The transaction writer rejects a lost race.
static func settle(result: Variant, actor: String, state: Dictionary, item: Dictionary, carried: Dictionary,
		owner: String, method: String, plan: Dictionary, roll: int, fact_id: String, place: String,
		day: int, hour: int, tick: int, who: String, causes: Array = []) -> Dictionary:
	var item_id := str(item.item_instance_id)
	var body := ""
	var title := ""
	var compact := ""
	var passed: bool = roll + int(plan.attribute) >= int(plan.difficulty)
	var sources := causes.duplicate()
	Sources.append_to(sources, item)
	if passed:
		Market.new()._add_stack_transfer(result, item, 1, actor, "wilderness", fact_id, fact_id, tick)
		result.item_changes.back()["expected_holder"] = item.holder
		Sources.append_to(result.item_changes.back().source_fact_ids, item)
		body = "你带回了1件%s，它已进入行囊。原处实物减少1件；可使用、穿戴，或留给真正需要它的买方。" % item.display_name
		title = "取回" + str(item.display_name)
		compact = "取得%s×1。" % item.display_name
	else:
		var before := int(state.get("health", 100))
		var after := maxi(1, before - int(plan.damage))
		result.add_state_change({"entity_id": actor, "key": "health", "to": after})
		body = "你脚下打滑，退回高处。健康%d→%d；%s仍在原处，没有收入行囊。这轮水况下不能再徒手踏同一落点。" % [before, after, item.display_name]
		title = "失足后撤回"
		compact = "失足撤回，健康%d→%d；没有取得物品。" % [before, after]
		if plan.penalty > 0:
			body += "\n回声让你分不清低处的路。可以沿高堤撤走，或先找回方向。"
			compact += "低处已迷向，高处仍可撤。"
	var fatigue := int(state.get("fatigue", 0))
	result.add_state_change({"entity_id": actor, "key": "fatigue", "to": fatigue + int(plan.fatigue)})
	body += "\n疲劳%d→%d。d6掷出%d + 敏捷%d / 难度%d。" % [fatigue, fatigue + int(plan.fatigue), roll, plan.attribute, plan.difficulty]
	compact += "疲劳+%d%s。" % [plan.fatigue, "，绳耐久-1" if method == "rope" else ""]
	if method == "rope":
		body += "\n" + wear_rope(tick, result, carried, fact_id, sources)
	result.add_fact({"fact_id": fact_id, "fact_type": "wilderness_attempt", "actor_id": actor, "target_id": owner,
		"item_instance_id": item_id, "method": method, "passed": passed, "roll": roll, "difficulty": plan.difficulty,
		"water_epoch": plan.water_epoch, "location_id": place, "day": day, "penalty": plan.penalty,
		"item_name": item.display_name, "injury": 0 if passed else mini(int(state.get("health", 100)) - 1, int(plan.damage)),
		"hour": hour, "source_fact_ids": sources, "summary": body if who == "你" else ("%s取回了%s。" if passed else "%s没能取到%s，失足受伤。") % [who, item.display_name]})
	return {"body": body, "title": title, "compact": compact, "passed": passed}


static func wear_rope(tick: int, result: Variant, item: Dictionary, fact_id: String, sources: Array) -> String:
	var id := str(item.item_instance_id)
	if int(item.quantity) > 1:
		id = fact_id + ".rope"
		result.add_item_change({"operation": "split_stack", "item_instance_id": item.item_instance_id, "quantity": 1,
			"new_item_instance_id": id, "expected_holder": item.holder, "source_fact_ids": [fact_id], "updated_tick": tick})
	var remaining := int(item.condition.durability) - 1
	result.add_item_change({"operation": "adjust_durability", "item_instance_id": id, "to": remaining,
		"expected_holder": item.holder, "source_fact_ids": [fact_id], "updated_tick": tick})
	Sources.append_to(sources, item)
	return "%s实际磨损1，余%d耐久；不论取物成败都已使用。" % [item.display_name, remaining]
