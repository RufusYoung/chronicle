extends RefCounted

const Brief = preload("res://scripts/sim/player/brief_actions.gd")

const Builder = preload("res://scripts/sim/core/sim_snapshot_builder.gd")
const Result = preload("res://scripts/sim/transaction/transaction_result.gd")
const Needs = preload("res://scripts/sim/npc/npc_need_system.gd")
const Subsistence = preload("res://scripts/sim/npc/resident_subsistence.gd")
const Livelihood = preload("res://scripts/sim/npc/npc_livelihood_system.gd")
const Daily = preload("res://scripts/sim/npc/resident_daily_life_system.gd")
const Food = preload("res://scripts/sim/economy/resident_food_access.gd")
const Storage = preload("res://scripts/sim/economy/worksite_food_storage.gd")
const Market = preload("res://scripts/sim/economy/market_service.gd")
const Treasury = preload("res://scripts/sim/economy/treasury_transfer_planner.gd")
const Recipe = preload("res://scripts/sim/economy/work_recipe_service.gd")
const Work = preload("res://scripts/sim/economy/resident_work_opportunities.gd")
const Danger = preload("res://scripts/sim/combat/world_danger_system.gd")
const Local = preload("res://scripts/sim/player/player_local_life.gd")
const Incidents = preload("res://scripts/sim/player/local_incident_options.gd")
const Meal = preload("res://scripts/sim/economy/meal_satiation.gd")
const Access = preload("res://scripts/sim/resource/resource_access.gd")
const Body = preload("res://scripts/sim/npc/body_condition.gd")
const Equipment = preload("res://scripts/sim/player/player_equipment.gd")
const WorkTrade = preload("res://scripts/sim/player/player_work_trade.gd")
const Journey = preload("res://scripts/sim/player/journey_events.gd")
const Situations = preload("res://scripts/sim/situation/situation_actions.gd")
const Services = preload("res://scripts/sim/player/local_services.gd")
const Utility = preload("res://scripts/sim/player/journey_utility.gd")
const Wilderness = preload("res://scripts/sim/player/wilderness_exploration.gd")
const Lake = preload("res://scripts/sim/player/mirror_journey.gd")
const PROFILE := {"version": 1, "help_wage": 3, "employer_food_limit": 8}
const PROFILE_V2 := {"version": 2, "help_wage": 3, "employer_food_limit": 8}


static func enabled(fixture: Dictionary) -> bool:
	var version: Variant = fixture.get("player_life", {}).get("version", 0)
	return version == 1 or version == 2


static func configure(fixture: Dictionary) -> String:
	var config: Variant = fixture.get("player_life", {})
	if not config is Dictionary:
		return "player_life_not_dictionary"
	if config.is_empty():
		return "player_life_missing_bootstrap" if fixture.has("player_life_generated") or fixture.get("resident_daily_life", {}).has("player_life") else ""
	var expected: Dictionary = PROFILE_V2 if config.get("version") == 2 else PROFILE
	if config.size() != expected.size() or not expected.keys().all(func(key: String) -> bool: return config.get(key) == expected[key]):
		return "unsupported_player_life_profile"
	if not fixture.has("work_rules_generated"):
		return "player_life_requires_work_framework"
	if not fixture.has("world_danger_generated"):
		return "player_life_requires_body_recovery"
	if not Subsistence.enabled(fixture.get("resident_daily_life", {}).get("food_access", {}).get("subsistence", {})):
		return "player_life_requires_subsistence"
	if fixture.has("player_life_generated"):
		var generated: Variant = fixture.player_life_generated
		if not generated is Dictionary or generated.get("version") != config.version or str(generated.get("settlement_id", "")) == "":
			return "player_life_compiled_invalid"
		return "" if fixture.resident_daily_life.get("player_life", {}) == config else "player_life_compiled_mismatch"
	var location := str(fixture.location_id)
	var settlement := str(fixture.locations[location].get("generation_source", {}).get("settlement_id", ""))
	if settlement == "":
		return "player_life_requires_settlement"
	var tags: Array = fixture.player.get("tags", []).duplicate()
	for tag: String in ["player_controlled", "living_needs"]:
		if tag not in tags:
			tags.append(tag)
	fixture.player["tags"] = tags
	fixture.player.merge({"location_id": location, "settlement_id": settlement, "home_location_id": location,
		"age_years": 24, "alive": true, "life_status": "alive", "hunger": "low", "hunger_elapsed_hours": 0,
		"hunger_interval_hours": 6, "fatigue": 0, "daily_activity": "home", "daily_route_id": "",
		"daily_destination_id": "", "daily_travel_remaining": 0, "occupation_id": "traveler"}, true)
	fixture.resident_daily_life["player_life"] = config.duplicate(true)
	# The controlled body consumes food through needs, not an additional route toll.
	for route: Dictionary in fixture.get("travel_routes", []):
		route["food_cost"] = 0
	fixture["player_life_generated"] = {"version": config.version, "settlement_id": settlement}
	return ""


# This owned read projection opts the controlled actor into shared resolvers,
# without handing it to NPC autonomy or creating another body/inventory store.
static func snapshot(context: Variant, stores: Dictionary, tick: Dictionary) -> Variant:
	var view: Variant = Builder.new().build_snapshot(context, stores, true, tick)
	var actor: Dictionary = stores.entity_store.get_entity(str(context.actor_id))
	actor["states"] = stores.state_store.list_states(str(context.actor_id))
	actor["location_id"] = str(actor.states.get("location_id", ""))
	view.entities.append(actor)
	return view


static func validate_save(fixture: Dictionary, stores: Dictionary, locations: Dictionary, player: String, here: String) -> String:
	if not enabled(fixture):
		return ""
	var state: Dictionary = stores.state_store.list_states(player)
	if int(fixture.get("journey_rules", {}).get("version", 0)) in [2, 3] and Brief.validate(state) != "":
		return Brief.validate(state)
	if "player_controlled" not in stores.entity_store.get_entity(player).get("tags", []) \
			or state.get("location_id") != here or not locations.has(here) \
			or state.get("settlement_id") != fixture.player_life_generated.settlement_id:
		return "save_player_life_identity_invalid"
	var route := str(state.get("daily_route_id", ""))
	var remaining: Variant = state.get("daily_travel_remaining", 0)
	if not (remaining is int or remaining is float) or float(remaining) != floor(float(remaining)) or remaining < 0:
		return "save_player_journey_invalid"
	if route != "":
		var matches: Array = fixture.get("travel_routes", []).filter(func(row: Dictionary) -> bool:
			return row.get("route_id") == route and row.get("from_location_id") == here \
				and row.get("to_location_id") == state.get("daily_destination_id") and remaining > 0 and remaining <= row.get("hours", 0))
		if matches.is_empty() or state.get("daily_activity") != "traveling":
			return "save_player_journey_invalid"
	elif remaining != 0 or state.get("daily_destination_id", "") != "":
		return "save_player_journey_invalid"
	return ""


static func tick(context: Variant, stores: Dictionary, time: Dictionary, profiles: Array, writer: Variant, observed: Array = []) -> String:
	var view: Variant = snapshot(context, stores, time)
	var actor: Dictionary = view.get_entity(str(context.actor_id))
	var data: Dictionary = Needs.new().resolve_tick(view, profiles, time, [actor])
	for result: Variant in data.results:
		if not writer.apply_result(result, stores):
			return "player_need_rejected"
		if result.facts_added.any(func(f: Dictionary) -> bool: return f.get("fact_type") == "actor_hunger_strain"):
			observed.append(result)
	var state: Dictionary = actor.states
	if state.get("daily_route_id", "") != "":
		var remaining := maxi(int(state.daily_travel_remaining) - 1, 0)
		var result := Result.new()
		set_state(result, str(actor.id), "daily_travel_remaining", remaining)
		if remaining == 0:
			var destination := str(state.daily_destination_id)
			set_state(result, str(actor.id), "location_id", destination)
			set_state(result, str(actor.id), "daily_route_id", "")
			set_state(result, str(actor.id), "daily_destination_id", "")
			set_state(result, str(actor.id), "daily_activity", "home")
			set_state(result, str(actor.id), "fatigue", mini(int(state.get("fatigue", 0)) + 1, 10))
			var arrival_id := "fact.player_arrived.%s" % time.tick_event_id
			set_state(result, str(actor.id), "daily_presence_fact_id", arrival_id)
			result.add_fact({"fact_id": arrival_id, "fact_type": "actor_arrived",
				"actor_id": actor.id, "location_id": destination, "route_id": state.daily_route_id,
				"day": time.day, "hour": time.hour, "source_fact_ids": [state.get("daily_departure_fact_id", "")],
				"summary": "你沿道路抵达目的地，途中时间已经过去。"})
		result.mark_resolved("player_journey_progress")
		if not writer.apply_result(result, stores):
			return "player_journey_rejected"
		if remaining == 0 and not context.set_current_location(str(state.daily_destination_id)):
			return "player_arrival_location_invalid"
	return ""


static func options(session: Variant, include_incidents: bool = true) -> Array:
	if not enabled(session.fixture_source_data):
		return []
	var view: Variant = snapshot(session.context, session.stores, session.get_time_summary())
	var actor: Dictionary = view.get_entity(str(session.context.actor_id))
	var provisions: bool = session.fixture_source_data.get("content_extension", {}).get("version") == 2
	if actor.states.get("daily_route_id", "") != "":
		var traveling := [row("continue", "继续赶路", "尚需 %d 小时；途中不能交易或作业。" % actor.states.daily_travel_remaining + ("饱腹余效用尽后会继续变饿。" if provisions else "饥饿仍会增长。"))]
		traveling.append_array(Local.options(session, view, actor))
		return traveling
	if not session.get_combat_encounter_options().is_empty():
		return []
	var rows: Array = Journey.options(session)
	if session.Situations.enabled(session):
		rows.append_array(Situations.options(session))
	rows.append_array(Services.options(session))
	rows.append_array(Utility.options(session))
	var shore_actions := Wilderness.options(session)
	rows.append_array(shore_actions)
	rows.append_array(Lake.options(session, view, actor, shore_actions))
	var food: Dictionary = Danger.recovery_food(view, str(actor.id))
	if not food.is_empty() and actor.states.get("hunger", "none") != "none":
		if session.fixture_source_data.get("content_extension", {}).get("version") == 2:
			var seen := {}
			for item: Dictionary in view.get_items_for_holder(str(actor.id)):
				if not Food.is_food(item) or int(item.get("quantity", 0)) < 1 or seen.has(item.item_def_id):
					continue
				seen[item.item_def_id] = true
				var meal := row("eat" if item.item_instance_id == food.item_instance_id else "eat:" + str(item.item_instance_id),
					"吃一份%s" % item.display_name, "消耗1份和1小时，饥饿降低两级。" + Meal.describe(meal_rules(session), item))
				meal["meal_item_id"] = item.item_instance_id
				meal["satiation_hours"] = Meal.hours(meal_rules(session), item)
				rows.append(meal)
		else:
			rows.append(row("eat", "吃一份随身食物", "消耗1份食物和1小时，饥饿降低两级，也能支持伤后恢复。"))
	rows.append(row("rest", "休息一小时", "恢复疲劳，世界照常推进；饱腹余效也会消耗，伤势恢复需要真实食物。" if provisions else "恢复疲劳，世界和饥饿不会暂停；伤势恢复还需要真实食物。"))
	rows.append_array(Local.options(session, view, actor))
	var reports: Array = [] if Situations.Continuity.enabled(session) else available_reports(session, view)
	for report: Dictionary in reports:
		var option := row("inquire:" + str(report.speaker_id), "问%s：后来怎么样？" % report.speaker_name,
			"对方会谈自己亲历的新情况；已经问过且没有变化时，不会反复出现。")
		option["report"] = report
		rows.append(option)
	var config: Dictionary = session.fixture_source_data.resident_daily_life
	for profile: Dictionary in gather_profiles(session, view, actor):
		if profile.workplace_id != actor.states.location_id:
			continue
		var id := "gather:" + str(profile.occupation_id)
		var reason := work_denial(session, actor, true)
		if reason == "":
			reason = content_resource_denial(session, view, actor, profile)
		var rights := resource_hint(session, view, actor, profile)
		rows.append(work_option(actor, id, "采集自己的口粮", "采得至多%d份归自己携带；公用资源枯竭或危险会使作业中断。" % profile.products[0].quantity + rights, reason, int(profile.work_interval_hours)))
		for employer: Dictionary in employers(view, actor, session.fixture_source_data.player_life):
			rows.append(work_option(actor, "help:" + str(employer.id) + ":" + str(profile.occupation_id), "帮%s采收" % employer.display_name,
				"产物交给对方，完成时领取%d铜币。对方离开、缺钱或资源不足会停工。" % PROFILE.help_wage + rights, reason, int(profile.work_interval_hours)))
	for entry: Dictionary in work_profiles(session, view, actor):
		var profile: Dictionary = entry.profile
		var plan := Recipe.new(view, session.registry).plan_inputs(profile, str(actor.id), "preview", Danger.hour(view.world_time))
		var reason := work_denial(session, actor, true)
		if reason == "" and not plan.ok:
			reason = str(plan.missing.get("details", {}).get("message", Livelihood.new()._work_denial_label(str(plan.missing.denial))))
		if reason == "":
			reason = content_resource_denial(session, view, actor, profile)
		var effect := Recipe.input_summary(profile, session.registry) + "成品由你携带。"
		if entry.kind == "maintenance":
			effect = "投入本地材料修补耐久耗尽的工具；修补次数和可恢复耐久均有限。"
		else:
			var outputs: Array[String] = []
			for product: Dictionary in profile.products:
				outputs.append("%s×%d" % [session.registry.get_definition("item", str(product.item_def_id)).display_name, product.quantity])
				effect += Meal.describe(meal_rules(session), product)
			effect = "产物：%s。" % "、".join(outputs) + effect
			effect += resource_hint(session, view, actor, profile)
		rows.append(work_option(actor, entry.id, str(profile.label), effect, reason, int(profile.work_interval_hours)))
		rows.back()["output_item_def_ids"] = profile.get("products", []).map(func(product: Dictionary) -> String: return str(product.item_def_id))
		if Equipment.enabled(session):
			if reason != "":
				rows.back().known_effect = reason
				rows.back().tradeoff = ""
			elif not profile.products.is_empty():
				var definition: Dictionary = session.registry.get_definition("item", str(profile.products[0].item_def_id))
				if "equip" in definition.get("capabilities", []):
					rows.back().known_effect = Equipment.describe(definition) + "。\n" + Recipe.input_summary(profile, session.registry)
	for offer: Dictionary in offers(view, actor, config.food_access, session.stores, session.npc_livelihood_profiles):
		var offered_item: Dictionary = session.stores.item_store.get_item(str(offer.item_instance_id))
		var condition: Dictionary = offer.get("item", {}).get("condition", {})
		var detail := "耐久%d/%d，耗尽后可尝试在作坊修补。" % [condition.durability, condition.maximum_durability] if condition.has("durability") else ""
		if Equipment.enabled(session) and "equip" in offered_item.get("capabilities", []):
			detail = Equipment.purchase_description(session, offered_item)
		var uses: Array[String] = []
		var uses_profiles: Array = []
		for primary: Dictionary in session.npc_livelihood_profiles:
			uses_profiles.append_array(Recipe.variants(primary))
		for profile: Dictionary in uses_profiles:
			for spec: Dictionary in profile.get("work_recipe", {}).get("tools", []):
				if Recipe.matches(offered_item, spec.query):
					var use := "可用于%s，每次磨损%d。" % [profile.label, spec.wear]
					if use not in uses:
						uses.append(use)
					break
		detail += "".join(uses) + Meal.describe(meal_rules(session), offered_item)
		rows.append(row("buy:" + str(offer.item_instance_id), "向%s买1件%s · %d铜币" % [offer.seller_name, offer.display_name, offer.unit_price],
			detail + "真实现货归你携带；对方保留基本口粮和自用作业工具。",
			"铜币不足" if Food.balance(view.get_items_for_holder(str(actor.id)), str(actor.id)) < int(offer.unit_price) else ""))
		rows.back().merge({"item_instance_id": offer.item_instance_id, "item_def_id": offered_item.item_def_id,
			"price": int(offer.unit_price)})
	rows.append_array(Equipment.options(session))
	rows.append_array(WorkTrade.options(session, view, actor))
	Brief.decorate(session, rows)
	return Incidents.decorate(session, rows) if include_incidents and not Journey.enabled(session) else rows


static func row(id: String, label: String, hint: String, reason: String = "", hours: int = 1) -> Dictionary:
	return {"action_id": id, "event_type": "player_life", "label": label, "hint": hint,
		"hours": hours, "cost": "至多%d小时" % hours if hours > 1 else "1小时",
		"known_effect": hint, "tradeoff": reason,
		"can_execute": reason == "", "blocked_reason": reason, "action_type": "life"}


static func gather_profiles(session: Variant, view: Variant, actor: Dictionary) -> Array:
	return Subsistence.candidates(local_work_actor(session, actor), session.npc_livelihood_profiles,
		session.fixture_source_data.resident_daily_life.food_access.subsistence, view)


static func local_work_actor(session: Variant, actor: Dictionary) -> Dictionary:
	# Candidate locality is not membership. Permission checks still read the real actor from Stores.
	if int(session.fixture_source_data.get("content_extension", {}).get("version", 0)) in [1, 2] and actor.states.get("daily_route_id", "") == "":
		for profile: Dictionary in session.npc_livelihood_profiles:
			if profile.get("workplace_id") == actor.states.get("location_id"):
				var local := actor.duplicate(true)
				local.states.settlement_id = profile.settlement_id
				return local
	return actor


static func content_resource_denial(session: Variant, view: Variant, actor: Dictionary, profile: Dictionary) -> String:
	if int(session.fixture_source_data.get("content_extension", {}).get("version", 0)) not in [1, 2]:
		return ""
	var work := Livelihood.new()
	var plan := work._resource_plan(profile, work._available_resource_amounts(view), view, str(actor.id))
	if plan.ok:
		return ""
	return work._work_denial_label(str(plan.missing.denial)) if plan.missing.denial != "" else "%s不足" % plan.missing.label


static func work_option(actor: Dictionary, id: String, label: String, hint: String, reason: String, hours: int) -> Dictionary:
	if Body.enabled(actor.states):
		hint += "完成一轮增加%d疲劳%s。" % [Body.work_fatigue(actor.states), "（极饿额外增加2）" if Body.strained(actor.states) else "；若届时极饿则额外增加2"]
	var progress := 0
	if actor.states.get("daily_intent_id", "") == id and actor.states.get("subsistence_workplace_id", "") == actor.states.get("location_id"):
		progress = clampi(int(actor.states.get("subsistence_elapsed_hours", 0)), 0, hours - 1)
	if progress > 0:
		label = "继续" + label
		hint = "已完成%d/%d小时，尚需%d小时；休息后可继续，换作业会丢失这次准备。" % [progress, hours, hours - progress] + hint
	var option := row(id, label, hint, reason, hours - progress)
	option["work_progress"] = {"completed_hours": progress, "total_hours": hours, "remaining_hours": hours - progress}
	return option


static func meal_rules(session: Variant) -> Dictionary:
	return session.fixture_source_data.get("content_extension", {}).get("meal_rules", {})


static func resource_hint(session: Variant, view: Variant, actor: Dictionary, profile: Dictionary) -> String:
	var hints: Array[String] = []
	for input: Dictionary in profile.get("resource_inputs", []):
		var stock: Dictionary = view.get_resource_stock(str(input.stock_id))
		if stock.get("access", {}).get("version") != 2 or stock.access.manager_id == actor.states.get("settlement_id"):
			continue
		hints.append("访客公地额度：今日剩%s/%s，本次用%s；用尽后可加工随身材料、交易或另谋去处。" % [
			Access.visitor_remaining(stock, str(actor.id), int(session.current_day)), stock.access.visitors.daily_limit, input.get("amount_per_cycle", input.get("amount", 0))])
	return "".join(hints)


static func employers(view: Variant, actor: Dictionary, config: Dictionary) -> Array:
	var rows: Array = []
	for person: Dictionary in view.get_entities_by_type("person"):
		if person.id == actor.id or "generated_resident" not in person.get("tags", []) \
				or person.states.get("location_id") != actor.states.location_id or person.states.get("daily_route_id", "") != "" \
				or not person.states.get("alive", true) or person.states.get("danger_opponent_id", "") != "":
			continue
		var held: Array = view.get_items_for_holder(str(person.id))
		var depot := Storage.stock_holder(view, str(person.id))
		if Food.food_quantity(held, str(person.id)) + Food.food_quantity(view.get_items_for_holder(depot), depot) >= int(config.employer_food_limit):
			continue
		if Food.balance(held, str(person.id)) >= int(config.help_wage):
			rows.append(person)
	return rows


static func offers(view: Variant, actor: Dictionary, config: Dictionary, stores: Dictionary, profiles: Array = []) -> Array:
	var rows: Array = []
	for seller: Dictionary in view.get_entities_by_type("person"):
		if seller.id == actor.id or seller.states.get("location_id") != actor.states.location_id \
				or seller.states.get("daily_route_id", "") != "" or not seller.states.get("alive", true):
			continue
		var holders: Array = [str(seller.id)]
		var depot := Storage.stock_holder(view, str(seller.id))
		if depot != "":
			holders.append(depot)
		for holder: String in holders:
			rows.append_array(Food.new()._seller_offers(view, seller, str(actor.id), holder,
				str(actor.states.location_id), config, stores, {}, false, view.world_time))
		for offer: Dictionary in Work.stock_offers(view, seller, str(actor.id), profiles, stores):
			if not Food.is_food(offer.item) and offer.item.item_def_id != Food.CURRENCY:
				rows.append(offer)
	return rows


static func work_profiles(session: Variant, view: Variant, actor: Dictionary) -> Array:
	var rows: Array = []
	var local := local_work_actor(session, actor)
	var profiles: Array = []
	for base: Dictionary in session.npc_livelihood_profiles:
		profiles.append_array(Recipe.variants(base))
	for profile: Dictionary in profiles:
		if not Recipe.enabled(profile) or profile.get("settlement_id") != local.states.get("settlement_id") \
				or profile.get("workplace_id") != actor.states.get("location_id") or int(profile.get("wage_amount", 0)) > 0:
			continue
		var own := profile.duplicate(true)
		own["actor_tags_all"] = ["player_controlled"]
		rows.append({"id": "work:" + str(own.work_recipe.recipe_id), "profile": own, "kind": "production"})
	for profile: Dictionary in Work.repair_profiles(view, local, session.fixture_source_data.resident_daily_life):
		if profile.workplace_id != actor.states.location_id:
			continue
		var own := profile.duplicate(true)
		own["actor_tags_all"] = ["player_controlled"]
		rows.append({"id": "repair:" + str(own.work_recipe.recipe_id), "profile": own, "kind": "maintenance"})
	return rows


static func work_denial(session: Variant, actor: Dictionary, next_hour: bool = false) -> String:
	var config: Dictionary = session.fixture_source_data.resident_daily_life
	if not Daily.work_time("subsistence", posmod(session.current_hour + (1 if next_hour else 0), 24), config):
		return "天黑了，白天再作业"
	if int(actor.states.get("health", 100)) < 40:
		return "身体太虚弱，先休养"
	if int(actor.states.get("fatigue", 0)) >= int(config.rest_fatigue):
		return "太疲劳，先休息"
	return ""


static func execute(session: Variant, id: String) -> Dictionary:
	if id.begins_with("incident:"):
		return Incidents.execute(session, id)
	var selected: Array = options(session, false).filter(func(option: Dictionary) -> bool: return option.action_id == id and option.can_execute)
	if selected.is_empty():
		return {"success": false, "error": "player_life_option_unavailable"}
	var actor := str(session.context.actor_id)
	if id.begins_with("lake:"):
		return Lake.execute(session, selected[0])
	if id.begins_with("adventure:"):
		return Journey.execute(session, id)
	if id.begins_with("situation:"):
		return Situations.execute(session, selected[0])
	if id.begins_with("service:"):
		return Services.execute(session, id)
	if id.begins_with("rush:"):
		return session.travel(str(selected[0].route_id), {"pace": "rush"})
	if id == "shore_wait" or id.begins_with("shore_survey:") or id.begins_with("shore_take:"):
		return Wilderness.execute(session, id)
	if id.begins_with("equip:") or id.begins_with("unequip:"):
		return Equipment.execute(session, selected[0])
	if id.begins_with("sell_work:"):
		return WorkTrade.execute(session, selected[0])
	if Local.handles(id):
		return Local.execute(session, selected[0])
	if id == "continue":
		var advanced: Dictionary = session.advance_time(1, "player_journey")
		var remaining: int = session.stores.state_store.get_state(actor, "daily_travel_remaining", 0)
		return feedback(advanced, "沿路前行了一小时，尚需%d小时。" % remaining if remaining > 0 else "已经抵达%s。" % session.context.location.get("display_name", "目的地"))
	if id == "rest":
		var before: Variant = session.get_snapshot()
		var recovered: Dictionary = session.recover_from_danger()
		var after: Variant = session.get_snapshot()
		return feedback(recovered, "休息一小时，疲劳%d→%d，健康%d→%d；消耗%d份食物，还剩%d份。伤势恢复需要食物与持续休养。" % [
			before.player.fatigue, after.player.fatigue, before.player.health, after.player.health,
			int(before.player.food_count) - int(after.player.food_count), after.player.food_count])
	var view: Variant = snapshot(session.context, session.stores, session.get_time_summary())
	if id.begins_with("inquire:"):
		var report: Dictionary = selected[0].report
		var result := Result.new()
		result.add_fact({"fact_id": "fact.player_heard_update." + Brief.stamp(session),
			"fact_type": "player_heard_livelihood_update", "actor_id": actor, "speaker_id": report.speaker_id,
			"location_id": session.context.location_id, "day": session.current_day, "hour": session.current_hour,
			"source_fact_ids": [report.update_id, report.contribution_id], "related_update_id": report.update_id,
			"contribution_id": report.contribution_id, "report_fact_type": report.fact_type,
			"summary": report.text})
		if Local.enabled(session):
			result.facts_added.back()["brief"] = report.get("brief", report.text)
		result.mark_resolved("player_heard_livelihood_update")
		Brief.append(result, session)
		if not session.writer.apply_result(result, session.stores):
			return {"success": false, "error": result.error_reason}
		return feedback(Brief.advance(session, "player_local_conversation"), report.text)
	if id == "eat" or id.begins_with("eat:"):
		var food: Dictionary = session.stores.item_store.get_item(str(selected[0].meal_item_id)) if selected[0].has("meal_item_id") else Danger.recovery_food(view, actor)
		var result := Result.new()
		var fact_id := "fact.player_meal." + Brief.stamp(session)
		result.add_fact({"fact_id": fact_id, "fact_type": "actor_ate", "actor_id": actor, "source_id": actor,
			"location_id": session.context.location_id, "day": session.current_day, "hour": session.current_hour,
			"item_instance_id": food.item_instance_id, "summary": "你吃掉一份%s，饥饿减轻了。" % food.display_name})
		result.add_item_change({"operation": "consume", "item_instance_id": food.item_instance_id, "quantity": 1,
			"beneficiary_id": actor, "provider_id": actor, "source_fact_ids": [fact_id]})
		result.add_state_change({"entity_id": actor, "key": "hunger", "degrade": 2})
		set_state(result, actor, "hunger_elapsed_hours", 0)
		set_state(result, actor, "danger_rest_nourished_until", Danger.hour(session.get_time_summary()) + 6)
		Meal.append(result, actor, food, meal_rules(session), session.get_time_summary())
		result.facts_added.back().summary += Meal.describe(meal_rules(session), food)
		result.mark_resolved("player_meal")
		Brief.append(result, session)
		if not session.writer.apply_result(result, session.stores):
			return {"success": false, "error": result.error_reason}
		return feedback(Brief.advance(session, "player_meal"), result.facts_added[0].summary)
	if id.begins_with("buy:"):
		for offer: Dictionary in offers(view, view.get_entity(actor), session.fixture_source_data.resident_daily_life.food_access, session.stores, session.npc_livelihood_profiles):
			if id != "buy:" + str(offer.item_instance_id) or int(offer.surplus) < 1:
				continue
			var summary := "你向%s支付%d枚铜币，买下1件%s，已放入行囊。" % [offer.seller_name, offer.unit_price, offer.display_name]
			var trade: Dictionary = Market.new().plan_trade(offer.policy, {"buyer_entity_id": actor,
				"item_instance_id": offer.item_instance_id, "quantity": 1, "quoted_unit_price": offer.unit_price,
				"exchange_id": "exchange.player_food." + Brief.stamp(session), "summary": summary}, session.stores, session.get_time_summary())
			if not trade.get("success", false):
				return trade
			Brief.append(trade.transaction, session)
			if not session.writer.apply_result(trade.transaction, session.stores):
				return {"success": false, "error": trade.transaction.error_reason}
			return feedback(Brief.advance(session, "player_purchase"), summary)
		return {"success": false, "error": "local_stock_changed"}
	return work(session, id)


static func work(session: Variant, id: String, service: Dictionary = {}) -> Dictionary:
	var actor_id := str(session.context.actor_id)
	var view: Variant = snapshot(session.context, session.stores, session.get_time_summary())
	var actor: Dictionary = view.get_entity(actor_id)
	var parts := id.split(":")
	var employer := str(parts[1]) if parts[0] == "help" else ""
	var profile: Dictionary = {}
	var work_kind := "production"
	for candidate: Dictionary in gather_profiles(session, view, actor):
		if candidate.occupation_id == parts[-1] and candidate.workplace_id == actor.states.location_id:
			profile = candidate
			if Equipment.enabled(session):
				work_kind = str(profile.get("work_kind", "production"))
	if id.begins_with("work:") or id.begins_with("repair:"):
		for entry: Dictionary in work_profiles(session, view, actor):
			if entry.id == id:
				profile = entry.profile
				work_kind = entry.kind
	if not service.is_empty():
		profile = service.profile
		work_kind = "maintenance"
	if profile.is_empty():
		return {"success": false, "error": "work_site_unavailable"}
	var prepare := Result.new()
	if actor.states.get("daily_intent_id", "") != id:
		set_state(prepare, actor_id, "subsistence_elapsed_hours", 0)
	set_state(prepare, actor_id, "daily_intent_id", id)
	set_state(prepare, actor_id, "daily_activity", "foraging")
	var start_id := "fact.player_work_started.%d" % session.elapsed_hours_since_start
	prepare.add_fact({"fact_id": start_id, "fact_type": "player_work_started", "actor_id": actor_id,
		"location_id": session.context.location_id, "employer_id": employer, "day": session.current_day, "hour": session.current_hour,
		"summary": "你在现场开始%s。" % profile.label if employer == "" else "你接受在场者的采收短工，完成后当面交货收取报酬。"})
	set_state(prepare, actor_id, "daily_presence_fact_id", start_id)
	prepare.mark_resolved("player_work_started")
	if not session.writer.apply_result(prepare, session.stores):
		return {"success": false, "error": prepare.error_reason}
	var summary := "作业暂时中断，已经用掉的时间不会退回。"
	var hours := 0
	var completed := false
	for index: int in range(int(profile.work_interval_hours)):
		var denial := work_denial(session, actor, true)
		if denial != "":
			summary = denial + "，作业中断。"
			break
		var tick: Dictionary = session.advance_time(1, "player_work")
		if not tick.get("success", false):
			return tick
		hours += 1
		view = snapshot(session.context, session.stores, session.get_time_summary())
		actor = view.get_entity(actor_id)
		if not session.get_combat_encounter_options().is_empty():
			summary = "眼前的危险打断了作业，需先处理遭遇。"
			break
		denial = work_denial(session, actor)
		if denial != "":
			summary = denial + "，作业中断。"
			break
		denial = employer_work_denial(view, actor, employer)
		if not service.is_empty() and not Situations.repair_still_present(view, actor_id, service):
			denial = "对方或待修物品已离开现场"
		if denial != "":
			summary = denial + "，短工中断。"
			break
		var time: Dictionary = session.get_time_summary()
		time.merge({"elapsed_hours": 1, "tick_event_id": "player_work.%d" % session.elapsed_hours_since_start}, true)
		var resolved: Dictionary = Livelihood.new().resolve_work_tick(view, session.npc_livelihood_profiles,
			time, session.fixture_source_data.resident_daily_life, session.registry,
			{"actor": actor, "profile": profile, "kind": work_kind, "output_holder": employer if employer != "" else actor_id,
			"repair_item_id": service.get("item_id", "")})
		if resolved.has("error"):
			return {"success": false, "error": resolved.error}
		for result: Variant in resolved.results:
			for fact: Dictionary in result.facts_added:
				if fact.get("fact_type") in ["npc_livelihood_produced", "npc_work_maintained"]:
					completed = true
					if not service.is_empty():
						fact["target_id"] = service.subject_id
						fact.summary = "你为%s完成实物修补，材料已经消耗；装备仍归对方所有。" % view.get_entity(service.subject_id).display_name
						Situations.Intents.append_trace(result, fact, fact.summary)
						result.add_relationship_change({"source_id": service.subject_id, "target_id": actor_id, "axis": "trust", "delta": 2})
						result.add_memory({"memory_id": "memory." + str(fact.fact_id), "owner_id": service.subject_id,
							"memory_type": "equipment_help", "source_fact_id": fact.fact_id, "summary": fact.summary})
					if employer != "":
						if not Treasury.new(view).append_payment(result, employer, actor_id, PROFILE.help_wage, str(fact.fact_id), Danger.hour(time)):
							return {"success": false, "error": "employer_payment_unavailable"}
						fact["employer_id"] = employer
						fact["wage_amount"] = PROFILE.help_wage
						fact["summary"] = "你帮%s完成采收，%d份产物交给对方，领取%d枚实际铜币。" % [view.get_entity(employer).display_name, profile.products[0].quantity, PROFILE.help_wage]
					summary = str(fact.summary)
				elif fact.get("fact_type") == "npc_livelihood_blocked_resource":
					summary = str(fact.summary)
			if not session.writer.apply_result(result, session.stores):
				return {"success": false, "error": result.error_reason}
		if completed or not resolved.events.is_empty():
			break
	var finish := Result.new()
	set_state(finish, actor_id, "daily_activity", "home")
	finish.mark_resolved("player_work_paused")
	if not session.writer.apply_result(finish, session.stores):
		return {"success": false, "error": finish.error_reason}
	var response := feedback({"success": true, "hours": hours, "work_completed": completed}, summary)
	if not completed:
		var progress := int(session.stores.state_store.get_state(actor_id, "subsistence_elapsed_hours", 0))
		response["work_progress_hours"] = progress
		response.player_life_feedback.merge({"status": "interrupted", "title": "作业中断",
			"body": "%s\n本次用时%d小时，作业进度%d/%d小时；%s" % [summary, hours, progress, profile.work_interval_hours,
				"未交货、未领工资。" if employer != "" else "尚未完成这一轮作业。"],
			"details": ["同一作业保留进度，换作业会重计工时。" + ("续这份短工还需同一雇主在场且能付款；也可改为自己采食。" if employer != "" else "等条件允许后可继续。")],
			"summary_details": ["同一作业保留进度；换作业重计。"]}, true)
	return response


static func employer_work_denial(view: Variant, actor: Dictionary, employer: String) -> String:
	if employer == "":
		return ""
	var person: Dictionary = view.get_entity(employer)
	var name := str(person.get("display_name", "雇主"))
	if person.is_empty() or person.states.get("location_id") != actor.states.location_id or person.states.get("daily_route_id", "") != "":
		return name + "已离开现场"
	if not person.states.get("alive", true):
		return name + "已无法继续雇用你"
	if person.states.get("danger_opponent_id", "") != "":
		return name + "正在应付眼前的危险"
	if Treasury.new(view).balance(employer) < int(PROFILE.help_wage):
		return "%s拿不出约定的%d铜币" % [name, PROFILE.help_wage]
	return ""


static func feedback(result: Dictionary, body: String) -> Dictionary:
	result["player_life_feedback"] = {"status": "success" if result.get("success", false) else "blocked",
		"title": "行动之后", "body": body, "details": []}
	return result


static func observed_followups(session: Variant) -> Array:
	var rows: Array = []
	var facts: Array = session.stores.fact_store.list_facts()
	for index: int in range(facts.size() - 1, -1, -1):
		var fact: Dictionary = facts[index]
		if fact.get("fact_type") == "player_heard_livelihood_update" and fact.get("actor_id") == str(session.context.actor_id):
			rows.append({"fact_id": fact.fact_id, "source_fact_id": fact.related_update_id, "text": fact.summary,
				"brief": fact.get("brief", fact.summary)})
			if rows.size() >= 3:
				break
			continue
		if Local.enabled(session) and fact.has("danger_clearance_source_id") and fact.get("observed_by_player", false):
			var source := _contribution(session, fact.get("source_fact_ids", []))
			if source != "":
				var person: Dictionary = session.stores.entity_store.get_entity(str(fact.actor_id))
				rows.append({"fact_id": fact.fact_id, "source_fact_id": source,
					"text": Local.aftermath_text(session, person, fact, source, false), "brief": Local.aftermath_brief(person, fact)})
				if rows.size() >= 3:
					break
			continue
		if fact.get("fact_type") not in ["npc_self_meal", "npc_household_shared_food", "npc_cross_household_shared_food"] \
				or not fact.get("observed_by_player", false):
			continue
		var source := _contribution(session, fact.get("source_fact_ids", []))
		if source == "":
			continue
		var name: String = session.stores.entity_store.get_entity(str(fact.target_id)).get("display_name", "眼前的人")
		rows.append({"fact_id": fact.fact_id, "source_fact_id": source,
			"text": "第%d天 %02d:00，你看见%s吃下了食物。这批库存与你先前的行动有关；混合存放后不逐份区分来源。" % [fact.day, fact.hour, name]})
		if rows.size() >= 3:
			break
	return rows


static func local_tick_summary(session: Variant, result: Dictionary) -> String:
	var summaries: Array[String] = []
	var witnessed := {}
	# Personal harm must not be crowded out by two unrelated local activities.
	for transaction: Dictionary in result.get("observed_need_results", []):
		for fact: Dictionary in transaction.get("facts_added", []):
			if fact.get("fact_type") == "actor_hunger_strain" and fact.get("actor_id") == str(session.context.actor_id):
				witnessed[fact.fact_id] = true
				summaries.append(str(fact.summary))
	if session.stores.state_store.get_state(str(session.context.actor_id), "daily_route_id", "") != "":
		summaries.append("路程仍在继续，尚看不到目的地的情况。")
		return "\n".join(summaries)
	for collection: String in ["results", "livelihood_results", "observed_need_results", "observed_autonomous_results", "danger_results"]:
		for transaction: Dictionary in result.get(collection, []):
			for fact: Dictionary in transaction.get("facts_added", []):
				if fact.get("location_id", fact.get("actual_location_id", "")) != session.context.location_id or witnessed.has(fact.get("fact_id")):
					continue
				if fact.get("fact_type") not in ["npc_livelihood_produced", "npc_work_maintained", "actor_arrived", "npc_daily_arrived"] \
						and not fact.get("observed_by_player", false):
					continue
				var summary := str(fact.get("summary", ""))
				if summary != "":
					witnessed[fact.fact_id] = true
					summaries.append(summary)
					if summaries.size() >= 2:
						return "\n".join(summaries)
	return "\n".join(summaries)


static func available_reports(session: Variant, view: Variant) -> Array:
	var reports: Array = []
	var heard := {}
	var heard_outcomes := {}
	for fact: Dictionary in session.stores.fact_store.list_facts():
		if fact.get("fact_type") == "player_heard_livelihood_update" and fact.get("actor_id") == str(session.context.actor_id):
			heard[str(fact.related_update_id)] = true
			heard_outcomes["%s|%s|%s" % [fact.get("speaker_id", ""), fact.get("contribution_id", ""), fact.get("report_fact_type", "")]] = true
	for person: Dictionary in view.get_entities_by_type("person"):
		if person.id == session.context.actor_id or person.states.get("location_id") != session.context.location_id \
				or person.states.get("daily_route_id", "") != "" or not person.states.get("alive", true):
			continue
		var facts: Array = view.get_facts_by_actor(str(person.id))
		for index: int in range(facts.size() - 1, -1, -1):
			var fact: Dictionary = facts[index]
			if fact.get("actor_id") != person.id or heard.has(str(fact.fact_id)) \
					or (fact.get("fact_type") not in ["household_pantry_stored", "household_food_delivered", "npc_self_meal", "npc_household_shared_food"]
						and not (Local.enabled(session) and fact.has("danger_clearance_source_id"))
						and not (Journey.enabled(session) and fact.get("fact_type") == "npc_livelihood_produced")):
				continue
			var source := _contribution(session, fact.get("source_fact_ids", []))
			if source == "" or heard_outcomes.has("%s|%s|%s" % [person.id, source, fact.fact_type]):
				continue
			reports.append({"speaker_id": person.id, "speaker_name": person.display_name, "update_id": fact.fact_id,
				"contribution_id": source, "fact_type": fact.fact_type,
				"brief": Local.aftermath_brief(person, fact),
				"text": Local.aftermath_text(session, person, fact, source) if Local.enabled(session) else "%s谈起你上次采收后的相关情况：第%d天，%s" % [person.display_name, fact.day, fact.summary]})
			break
	return reports


static func _contribution(session: Variant, sources: Array) -> String:
	var pending: Array = sources.duplicate()
	var visited := {}
	for index: int in range(64):
		if pending.is_empty():
			break
		var id := str(pending.pop_front())
		if visited.has(id):
			continue
		visited[id] = true
		var fact: Dictionary = session.stores.fact_store.get_fact(id)
		if fact.get("actor_id") == str(session.context.actor_id) and fact.get("fact_type") == "npc_livelihood_produced":
			return id
		if Local.enabled(session) and (fact.get("contributor_id") == str(session.context.actor_id) \
				or (fact.get("actor_id") == str(session.context.actor_id) and fact.get("fact_type") == "world_danger_round" \
					and int(fact.get("enemy_health_after", 0)) < int(fact.get("enemy_health_before", 0)))):
			return id
		pending.append_array(fact.get("source_fact_ids", []))
	return ""


static func set_state(result: Variant, actor: String, key: String, value: Variant) -> void:
	result.add_state_change({"entity_id": actor, "key": key, "to": value})
