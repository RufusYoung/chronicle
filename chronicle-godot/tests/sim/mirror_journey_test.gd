extends "res://tests/sim/interest_pursuit_test.gd"

const ROAD := "wilderness_route.generated_location.echo_landing.commons.wilderness_location.north_shore_breach"


func pick(game: Variant, response: Dictionary, prefix: String) -> Dictionary:
	if not response.ok:
		return response
	for option: Dictionary in response.choices:
		if str(option.id).begins_with(prefix) and option.enabled:
			var next := _act_offered(game, response, str(option.id))
			if not next.ok:
				print("FAIL ", next.get("receipt", next.get("error")))
			else:
				print("PLAY ", next.observation.time.hour, " ", next.observation.feedback.body)
			return next
	_check(false, "Missing " + prefix + " among " + str(response.choices.map(func(c: Dictionary) -> String: return c.id)))
	return {"ok": false}


func _run() -> void:
	var game := NewAgent.new()
	var response := _call(game, "start", {"mode":"play", "scenario":"echo_realm", "seed":81001, "economy_variant":"world_situation_v5"})
	_check(response.ok and response.observation.get("wilderness_version") == 2, "new public session")
	if not response.ok:
		print(response.get("error"))
		_finish()
		return
	print("SCENE ", Presentation.build(response).body)
	response = pick(game, response, "lake:report:")
	response = pick(game, response, "lake:walk:")
	if not response.ok:
		_finish()
		return
	var sim: Variant = game.model.session
	var moment := {"id":"test_reach", "text":"看清水线再走。", "actions":["shore_survey:", "shore_wait"]}
	var rules: Variant = sim.PlayerLife.Lake.Setup
	_check(rules.validate_moments([moment]) == "", "data-only pairing of two existing actions")
	_check(not sim.PlayerLife.Lake.moment([moment], sim.PlayerLife.Wilderness.options(sim)).is_empty(), "new pairing selects real offers")
	moment.actions[1] = "fake:reward:"
	_check(rules.validate_moments([moment]) == "unsupported_shore_action", "no unsupported reward")
	_check(sim.PlayerLife.Lake.moment([moment], sim.PlayerLife.Wilderness.options(sim)).is_empty(), "no invented choice")
	var crossing: Dictionary = sim.PlayerLife.Lake.Shore.latest(sim.PlayerLife.Lake.own(sim), "lake_crossing")
	var person := str(crossing.subject_id)
	_check(response.observation.location.id == crossing.location_id and sim.stores.state_store.get_state(person, "location_id", "") == crossing.location_id, "partner reached by actual road")
	print("SCENE ", Presentation.build(response).body)
	response = pick(game, response, "shore_survey:rubble")
	response = pick(game, response, "shore_survey:cleft")
	if response.ok:
		_check(response.choices.all(func(c: Dictionary) -> bool: return not (c.enabled and str(c.get("hint","")).contains("成功0/6"))), "impossible attempts are blocked")
	if response.ok and not response.observation.lake_call:
		response = pick(game, response, "lake:watch:")
	response = pick(game, response, "lake:listen:")
	response = pick(game, response, "lake:warn:" + person)
	if response.ok:
		_check(response.observation.knows_call, "learned cue")
		_check(_call(game, "save", {"slot":"rf6_mirror_journey_branch", "overwrite":true}).ok, "saved on shore")
		var resumed := _call(game, "load", {"slot":"rf6_mirror_journey_branch"})
		print("RESUME ", resumed.get("error", "ok"))
		_check(resumed.ok and resumed.observation == response.observation and resumed.choices == response.choices, "exact public persistence")
		if resumed.ok:
			var before := int(sim.stores.state_store.get_state(person, "fatigue", 0))
			var help := pick(game, resumed, "lake:foothold:" + person)
			if help.ok:
				_check(int(game.model.session.stores.state_store.get_state(person, "fatigue", 0)) == before + 1, "helper pays for finding a foothold")
				_check(help.choices.any(func(c: Dictionary) -> bool: return c.enabled and str(c.get("hint", "")).contains("指出了落脚石")), "aid changes next reach")
				help = pick(game, help, "shore_take:rubble:")
				if help.ok:
					_check(not help.choices.any(func(c: Dictionary) -> bool: return str(c.get("hint", "")).contains("指出了落脚石")), "assistance spent exactly once")
			response = _call(game, "load", {"slot":"rf6_mirror_journey_branch"})
	response = pick(game, response, "lake:walk:" + person)
	if response.ok:
		print("HOME ", Presentation.build(response).body)
		_check(response.observation.get("lake_chronicle", "").contains("教叶川辨鸣") and response.observation.lake_chronicle.contains("空手归来"), "return keeps the name and cost")
	_finish()
