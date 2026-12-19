extends "res://tests/sim/mirror_journey_test.gd"

const SLOT := "rf6_mirror_four_way"
const SUBJECT := "generated_resident.echo_landing.008"

func _run() -> void:
	var game := NewAgent.new()
	var response := _call(game, "start", {"mode":"play", "scenario":"echo_realm", "seed":81001, "economy_variant":"world_situation_v5"})
	_check(_call(game, "save", {"slot":SLOT, "overwrite":true}).ok, "native common origin")
	var outcomes := {}
	for strategy: String in ["wait","first","give","teach"]:
		response = _call(game, "load", {"slot":SLOT})
		var session: Variant = game.model.session
		_check(response.ok and session.current_hour == 10, "same origin")
		if strategy != "wait":
			response = pick(game, response, "lake:report:" + SUBJECT)
			response = pick(game, response, ROAD)
			response = pick(game, response, "shore_survey:rubble")
			if strategy != "teach":
				response = pick(game, response, "shore_take:rubble:")
			if response.ok:
				_check(not response.choices.any(func(c: Dictionary) -> bool: return str(c.id).begins_with("lake:warn:")), "no remote intervention")
				response = until(game, response, 12)
			if strategy == "give":
				response = pick(game, response, "lake:give:" + SUBJECT)
			elif strategy == "teach":
				response = pick(game, response, "lake:listen:")
				response = pick(game, response, "lake:warn:" + SUBJECT)
		response = until(game, response, 15)
		if not response.ok:
			continue
		var now: Variant = game.model.session
		var witness: bool = response.observation.knowledge.any(func(line: Variant) -> bool: return str(line).contains("你看到叶川"))
		_check(witness == (strategy in ["first", "teach"]), "only a present witness learns of an actual accident")
		var st: Dictionary = now.stores.state_store.list_states(SUBJECT)
		var snap: Variant = now.PlayerLife.snapshot(now.context, now.stores, now.get_time_summary())
		var loadout: Dictionary = snap.get_equipment_loadout(SUBJECT).get("slots", {})
		_check(now.current_day == 1 and now.current_hour == 15 and int(now.stores.state_store.get_state(now.context.actor_id, "player_action_minutes", 0)) == 0, "matched wall clock")
		outcomes[strategy] = [st.health,st.location_id,st.daily_activity,loadout.get("slot.main_hand","")]
		if strategy == "give":
			_check(not now.stores.fact_store.find_facts_by_type("wilderness_attempt").any(func(f: Dictionary) -> bool: return f.actor_id == SUBJECT), "already armed recipient did not risk the ledge")
			_check(not now.stores.item_store.list_items_for_owner(now.context.actor_id).any(func(i: Dictionary) -> bool: return i.item_instance_id == outcomes.give[3]), "no copy left for traveller")
		print("DIFF ",strategy, " ", outcomes[strategy], " ", now.stores.fact_store.find_facts_by_type("wilderness_attempt").map(func(f: Dictionary) -> String: return str(f.hour) + " " + str(f.actor_id) + " " + str(f.passed) + " " + str(f.penalty)))
	_check(outcomes.size() == 4 and outcomes.wait != outcomes.first and outcomes.give != outcomes.first and outcomes.give[3] != "", "other person's injury, choices or gear actually changed")
	news(game)
	rescue(game)
	_finish()


func rescue(game: Variant) -> void:
	var r := _call(game, "load", {"slot": SLOT})
	for id: String in [ROAD, "shore_survey:rubble", "shore_take:rubble:"]:
		r = pick(game, r, id)
	r = until(game, r, 14)
	if not r.ok:
		return
	var rescue_row: Array = r.choices.filter(func(c: Dictionary) -> bool: return c.get("lake_rescue", false) and c.subject_id == SUBJECT)
	_check(rescue_row.size() == 2, "witness can escort without asking about a known injury first")
	if rescue_row.is_empty():
		return
	var sim: Variant = game.model.session
	var snap: Variant = sim.PlayerLife.snapshot(sim.context, sim.stores, sim.get_time_summary())
	var before: int = snap.get_relation(SUBJECT, sim.context.actor_id, "trust", 0)
	r = pick(game, r, rescue_row[0].id)
	if not r.ok:
		return
	snap = sim.PlayerLife.snapshot(sim.context, sim.stores, sim.get_time_summary())
	_check(snap.get_relation(SUBJECT, sim.context.actor_id, "trust", 0) == before + 2, "guided return changes trust")
	_check(r.observation.lake_chronicle.contains("扶叶川上堤折返"), "cost and rescue recalled")
	r = pick(game, r, "lake:report:" + SUBJECT)
	if r.ok:
		_check(not str(r.observation.feedback.body).contains("失足") and str(r.observation.feedback.body).contains("看见了"), "new testimony rather than repeating the witnessed injury")
		var route := Presentation.build(r, "map")
		_check(route.body.contains("叶川说") and route.choices[0].id == ROAD, "dated testimony exposes the relevant road")
		r = pick(game, r, ROAD)
		_check(Presentation.build(r).choices.any(func(c: Dictionary) -> bool: return c.label.begins_with("循口信")), "return can follow the report without assuming stock")
		r = pick(game, r, "shore_survey:cleft")
		_check(not r.observation.has("lake_lead"), "direct observation supersedes testimony")


func news(game: Variant) -> void:
	var results := []
	for tell: bool in [false, true]:
		var r := _call(game, "load", {"slot": SLOT})
		for prefix: String in [ROAD, "shore_survey:rubble", "wilderness_route.wilderness_location.north_shore_breach.generated_location.echo_terrace", "situation:ask:generated_resident.echo_terrace.006:"]:
			r = pick(game, r, prefix)
		r = pick(game, r, "lake:tip:" if tell else "situation:wait:10:")
		r = pick(game, r, "wilderness_route.")
		if not r.ok:
			return
		r = until(game, r, 16)
		if not r.ok:
			return
		_check(int(r.observation.time.hour) == 16, "same elapsed time after message")
		print("DIFF news ", tell, " ", r.observation.wilderness.body)
		results.append(str(r.observation.wilderness.body).contains("高砚"))
	_check(results == [false, true], "first-hand report brought another resident to the shore")


func until(game: Variant, response: Dictionary, target: int) -> Dictionary:
	for step: int in range(36):
		if not response.ok:
			return response
		var sim: Variant = game.model.session
		var minutes := (target - int(sim.current_hour)) * 60 - int(sim.stores.state_store.get_state(sim.context.actor_id,"player_action_minutes",0))
		if minutes == 0:
			return response
		if minutes < 0:
			break
		response = pick(game, response, "situation:wait:60:" if minutes >= 60 else "situation:wait:10:")
	_check(false,"time advanced beyond comparison")
	return {"ok":false}
