extends RefCounted
## A road agreement is for one crossing only. Knowledge belongs to its witness.

const Setup = preload("res://scripts/sim/generation/wilderness_setup.gd")
const Shore = preload("res://scripts/sim/situation/shore_rules.gd")
const Outing = preload("res://scripts/sim/npc/lake_outing.gd")
const Brief = preload("res://scripts/sim/player/brief_actions.gd")
const Result = preload("res://scripts/sim/transaction/transaction_result.gd")
const Intents = preload("res://scripts/sim/situation/equipment_intents.gd")
const Haul = preload("res://scripts/sim/economy/household_food_hauling.gd")


static func now(session: Variant) -> int:
	return int(session.current_day) * 24 + int(session.current_hour)


static func own(session: Variant) -> Array:
	return session.stores.fact_store.snapshot_fact_actors().get(str(session.context.actor_id), [])


static func local_site(session: Variant) -> Dictionary:
	if not Setup.shared(session.fixture_source_data):
		return {}
	for site: Dictionary in Setup.sites(session.fixture_source_data):
		if session.context.location_id in [site.parent, site.other_exit, site.binding.location_id]:
			return site
	return {}


static func last_with(facts: Array, kind: String, person: String) -> Dictionary:
	for i: int in range(facts.size() - 1, -1, -1):
		var f: Dictionary = facts[i]
		if f.get("fact_type") == kind and f.get("subject_id") == person:
			return f
	return {}


static func row(verb: String, text: String, hint: String, minutes: int, who: String = "") -> Dictionary:
	return {"action_id": "lake:" + verb + ":" + who, "event_type": "player_life", "action_type": "life",
		"life_group": "exploration", "foreground": true, "label": text, "hint": hint, "known_effect": hint,
		"minutes": minutes, "hours": 0, "cost": "%d分钟" % minutes, "can_execute": true,
		"blocked_reason": "", "subject_id": who, "verb": verb}


static func willing(snapshot: Variant, p: Dictionary, leaving: bool) -> bool:
	var s: Dictionary = p.states
	if not Haul.active_order(snapshot, p.id).is_empty() or s.get("daily_activity") in ["resting", "working"] or s.get("hunger") == "extreme":
		return false
	if leaving:
		return int(s.get("health", 100)) > 0
	return Outing.eligible(s) and int(s.get("fatigue", 0)) < 5 and (s.get("temperament") != "cautious" or int(s.get("health", 100)) >= 85)


static func recent_injury(mine: Array, person: String, hour: int, place: String, history: Array) -> Dictionary:
	var seen := last_with(mine, "lake_seen", person)
	var accident := Shore.latest(history, "wilderness_attempt", place)
	if seen.is_empty() or accident.is_empty() or accident.passed or accident.fact_id not in seen.source_fact_ids:
		return {}
	return accident if hour - Outing.hour(accident) < 2 else {}


static func invitation(session: Variant, snapshot: Variant, p: Dictionary, site: Dictionary, mine: Array) -> Dictionary:
	if site.rules.get("invitation_version") != 1 or int(session.current_hour) not in range(10, 16) \
			or not willing(snapshot, p, false) or not last_with(mine, "lake_crossing", p.id).is_empty():
		return {}
	var plan := Outing.proposal(snapshot, p, session.get_time_summary(), site,
		session.world_tick_adapter.daily_life_config.get("food_access", {}), session.npc_livelihood_profiles)
	if plan.is_empty():
		return {}
	var need := str({"weapon": "我缺件防身的家伙", "rope": "我缺根能用的绳子", "tools": "我想捡件趁手的工具"}[plan.seeking])
	return {"text": "「%s，想去断堤下碰碰运气。你捎我一程？到了水边，我替你试哪块石头踩得稳。」" % need,
		"sources": plan.sources}


static func options(session: Variant, snapshot: Variant, actor: Dictionary, shore_actions: Array) -> Array:
	var site := local_site(session)
	if site.is_empty() or actor.states.get("daily_route_id", "") != "" or not session.get_combat_encounter_options().is_empty():
		return []
	var place := str(site.binding.location_id)
	var here := str(session.context.location_id)
	var shore := place == here
	var hour := now(session)
	var mine: Array = snapshot.get_facts_by_actor(actor.id)
	var lesson := Shore.latest(mine, "lake_listen")
	var found := {}
	if not shore:
		for note: Dictionary in session.PlayerLife.Wilderness.notes(session):
			if note.location_id != place:
				continue
			for item: Dictionary in note.items:
				if item.quantity > 0:
					found = {"fact_id": note.source_fact_id, "day": note.day, "hour": note.hour, "item": item.name}
					break
	var lost := Shore.disoriented(mine, place, hour)
	var prospects := shore_actions.any(func(r: Dictionary) -> bool: return str(r.action_id).begins_with("shore_take:"))
	var people: Array = snapshot.get_entities_by_type("person").filter(func(p: Dictionary) -> bool:
		return p.id != actor.id and "generated_resident" in p.get("tags", []) and Intents.present(p, here) and p.states.get("visible", false))
	var rows := []
	if shore:
		if not lost.is_empty():
			rows.append(row("recover", "绕上高堤认路", "花一小时找回低岸的路；也可以直接沿高处离开。", 60))
		if lesson.is_empty():
			if Shore.calls(site, hour):
				rows.append(row("listen", "背向湖面，辨听两声鸟鸣", "留在高处比对水纹，学会抵抗迷向。水位和别人不会等你。", 30))
			else:
				rows.append(row("watch", "留在高处等鸟群开口", "等到下次鸣叫；有人经过或身体不适时停下。", (int(site.rules.bird_period) - posmod(hour + int(site.seed) + int(site.binding.phase_offset), int(site.rules.bird_period))) * 60 - int(actor.states.get("player_action_minutes", 0))))
		if Shore.penalty(site, mine, hour) > 0 and not Shore.rope(snapshot.get_items_for_holder(actor.id)).is_empty():
			rows.append(row("mark", "系绳辨路 · 磨损1耐久", "此后两小时沿绳辨向；不会留下永久技艺。", 10))
		var rendezvous := Shore.latest(mine, "lake_crossing", place)
		if not rendezvous.is_empty() and int(rendezvous.at) + 6 > hour:
			var mate := str(rendezvous.subject_id)
			if not people.any(func(p: Dictionary) -> bool: return p.id == mate) and hour <= int(rendezvous.at) + int(rendezvous.hours):
				rows.append(row("wait", "在路口等同行人", "最多一小时。受伤者可能走得慢，也可能改道。", 60))
	var routes: Array = session.get_travel_options().filter(func(r: Dictionary) -> bool:
		return r.can_travel and (r.to_location_id == place or (shore and r.to_location_id in [site.parent, site.other_exit])))
	for p: Dictionary in people:
		var name := str(p.display_name)
		var history: Array = snapshot.get_facts_by_actor(p.id)
		var inquiry := last_with(mine, "situation_inquiry", p.id)
		var report := last_with(mine, "lake_report", p.id)
		var pact := last_with(mine, "lake_crossing", p.id)
		var seen := last_with(mine, "lake_seen", p.id)
		var introduced := not inquiry.is_empty() or not report.is_empty() or not pact.is_empty() or not seen.is_empty()
		var hurt := int(p.states.get("health", 100)) < 85
		var witness := Shore.latest(history, "wilderness_attempt", place)
		var scout := Shore.latest(history, "lake_scout", place)
		var witnessed: bool = witness.get("fact_id", "") in seen.get("source_fact_ids", [])
		if witness.is_empty() or witnessed or int(scout.get("at", -1)) > Outing.hour(witness):
			witness = scout
		var new_report: bool = not witness.is_empty() and not mine.any(func(f: Dictionary) -> bool:
			return f.get("fact_type") == "lake_report" and f.get("heard") == witness.fact_id)
		if (hurt and report.is_empty() and not witnessed) or (new_report and (introduced or shore)):
			var text := "问%s的伤是怎么来的" % name if hurt and report.is_empty() and witness.is_empty() else "问%s在岸边看到了什么" % name
			var ask := row("report", text, "只听对方亲历的事，未必知道伤因。", 10, p.id)
			ask["account"] = witness
			rows.append(ask)
		if int(p.states.get("age_years", 0)) < 18:
			continue
		if shore and not Outing.Gear.owned(snapshot, p).any(func(i: Dictionary) -> bool: return Outing.Gear.rating(i, "main_hand") > 0):
			var slots: Dictionary = snapshot.get_equipment_loadout(actor.id).get("slots", {})
			for item: Dictionary in snapshot.get_items_for_holder(actor.id):
				if Outing.Gear.rating(item, "main_hand") <= 0 or item.item_instance_id in slots.values():
					continue
				var find := Shore.latest(mine.filter(func(f: Dictionary) -> bool:
					return f.get("passed", false) and f.get("item_instance_id") == item.item_instance_id), "wilderness_attempt", place)
				if find.is_empty():
					continue
				var gift := row("give", "把%s递给%s防身" % [item.display_name, name], "送出实物，自己不能再穿戴；对方自行决定怎样用。", 10, p.id)
				gift["action_id"] += ":" + str(item.item_instance_id)
				gift.merge({"item_id": item.item_instance_id, "intent": "give", "sources": [find.fact_id], "requires_confirmation": true})
				rows.append(gift)
		var offer := invitation(session, snapshot, p, site, mine) if not shore else {}
		if not introduced and offer.is_empty():
			continue
		if not shore and not found.is_empty() and found.item not in scout.get("seen", []) and last_with(mine, "lake_told", p.id).get("survey") != found.fact_id:
			var tip := row("tip", "告诉%s上次见过%s" % [name, found.item], "只说上次看到的东西。对方可以先去，物品不会为你保留。", 10, p.id)
			tip["survey"] = found
			rows.append(tip)
		if shore:
			var local_lesson := Shore.latest(history, "lake_listen", place)
			var taught := Shore.latest(history, "lake_warned", place)
			var promised: bool = pact.get("promised_help", false) and pact.location_id == place and int(pact.at) + int(pact.hours) + 4 > hour
			if (taught.get("target_id") == actor.id or promised) and willing(snapshot, p, true) and int(p.states.get("fatigue", 0)) < 7 \
					and last_with(mine, "lake_foothold", p.id).is_empty() and prospects and lost.is_empty() \
					and int(Shore.latest(mine, "lake_foothold", place).get("until", 0)) <= hour:
				var help := row("foothold", "请%s帮看落脚石" % name, "对方用学过的辨鸣法找一条路。两小时内下一次下水难度-2，对方疲劳+1。", 10, p.id)
				help["requires_confirmation"] = true
				help["proof"] = pact.fact_id if promised else taught.fact_id
				if promised:
					help.hint = "兑现同行的约定。对方替你试石，疲劳+1；两小时内下次取物难度-2。"
					help.known_effect = help.hint
				rows.append(help)
			if not lost.is_empty() and not local_lesson.is_empty() and willing(snapshot, p, true) and int(p.states.get("fatigue", 0)) < 8:
				rows.append(row("assist", "请%s带你走出回声" % name, "对方辨得清来路。对方额外疲劳1，省下50分钟。", 10, p.id))
			if not lesson.is_empty() and local_lesson.is_empty() and Shore.latest(history, "lake_warned", place).is_empty():
				rows.append(row("warn", "教%s听出回声" % name, "对方今后也能在这里辨向，可能比你先取走东西。", 10, p.id))
			if Shore.penalty(site, history, hour) > 0 and not Shore.rope(snapshot.get_items_for_holder(actor.id)).is_empty():
				rows.append(row("guide", "替%s布绳 · 磨损1耐久" % name, "只保护对方两小时。最后一段好绳用掉就不能搭绳取物了。", 10, p.id))
		if not willing(snapshot, p, shore):
			var decline := row("decline", name + "眼下不愿同行", "", 0, p.id)
			decline.can_execute = false
			decline.cost = ""
			decline.blocked_reason = "手头的事还没完，暂不动身。" if p.states.get("daily_activity") == "working" or not Haul.active_order(snapshot, p.id).is_empty() else "体力、伤势或饥饿让对方不想赶路。"
			rows.append(decline)
			continue
		if int(actor.states.get("fatigue", 0)) >= 9:
			continue
		if not shore and (not pact.is_empty() and int(pact.at) + 12 > hour):
			continue
		if not shore and (int(session.current_hour) >= 17 or int(session.current_hour) < 6):
			continue
		for route: Dictionary in routes:
			var label := "邀%s同去浅岸" % name
			if shore:
				label = "陪%s退回%s" % [name, str(route.destination_name).get_slice("·", 1)]
			var reason := "沿高堤先撤，没拿到的东西可能被别人取走。"
			if not shore:
				var plan := Outing.proposal(snapshot, p, session.get_time_summary(), site, session.world_tick_adapter.daily_life_config.get("food_access", {}), session.npc_livelihood_profiles)
				reason = "「%s。」" % str(plan.get("reason", "我也想看看退水后能捡到什么"))
			elif not recent_injury(mine, p.id, hour, place, history).is_empty():
				label = "扶%s上高堤回%s" % [name, str(route.destination_name).get_slice("·", 1)]
				reason = "对方刚刚失足受伤，护送就要放下眼前的机会。"
			var together := row("walk", label, reason + "同路出发，受伤可能掉队。照应额外消耗1疲劳。", int(route.hours) * 60, p.id)
			together["action_id"] += ":" + str(route.route_id)
			together["route_id"] = route.route_id
			together["lake_rescue"] = shore and not recent_injury(mine, p.id, hour, place, history).is_empty()
			together["cost"] = "%d小时 · 额外疲劳1" % route.hours
			together["requires_confirmation"] = true
			if not offer.is_empty():
				together["invitation"] = {"text": offer.text}
				together["label"] = "和%s去断堤" % name
				together["hint"] = "结伴出发，额外疲劳+1。勘察后趁对方还在，可请对方试一次落脚石。"
				together["known_effect"] = together.hint
				together["requires_confirmation"] = false
			rows.append(together)
	return rows


static func depart(session: Variant, result: Variant, route: Dictionary, partner: String, departure_id: String) -> String:
	var site := local_site(session)
	if site.is_empty() or (route.from_location_id != site.binding.location_id and route.to_location_id != site.binding.location_id):
		return "not_a_lake_crossing"
	var snapshot: Variant = session.PlayerLife.snapshot(session.context, session.stores, session.get_time_summary())
	var player := str(session.context.actor_id)
	var p: Dictionary = snapshot.get_entity(partner)
	var state: Dictionary = snapshot.get_entity(player).states
	var leaving: bool = route.from_location_id == site.binding.location_id
	if p.is_empty() or partner == player or not Intents.present(p, str(route.from_location_id)) or not willing(snapshot, p, leaving) or int(state.get("fatigue", 0)) >= 9:
		return "partner_unavailable"
	var facts: Array = snapshot.get_facts_by_actor(player)
	if int(p.states.get("age_years", 0)) < 18 or not p.states.get("visible", false) or "generated_resident" not in p.get("tags", []):
		return "partner_unavailable"
	var source := last_with(facts, "situation_inquiry", partner)
	if source.is_empty():
		source = last_with(facts, "lake_report", partner)
	if source.is_empty():
		source = last_with(facts, "lake_seen", partner)
	if source.is_empty() and site.rules.get("invitation_version") == 1:
		source = last_with(facts, "lake_crossing", partner)
	var offer := invitation(session, snapshot, p, site, facts) if not leaving else {}
	if source.is_empty() and offer.is_empty():
		return "not_acquainted"
	var fid := departure_id + ".pair"
	var target := str(route.to_location_id)
	var message := "你和%s一同动身。路上各有快慢，约好在路口碰头。" % p.display_name
	var slip := recent_injury(facts, partner, now(session), str(route.from_location_id), snapshot.get_facts_by_actor(partner))
	var proof := [departure_id]
	if not source.is_empty():
		proof.append(source.fact_id)
	if not offer.is_empty():
		proof.append_array(offer.sources)
		message = "%s和你约好，到了断堤，替你试一次落脚石。" % p.display_name
	if leaving and not slip.is_empty():
		proof.append(slip.fact_id)
		message = "%s刚刚失足。你放下手头的事，扶着伤者走上高堤。" % p.display_name
		result.add_relationship_change({"source_id": partner, "target_id": player, "axis": "trust", "delta": 2})
	var travel := {"daily_route_id": route.route_id, "daily_destination_id": target, "daily_travel_remaining": int(route.hours),
		"daily_departure_fact_id": fid, "daily_goal_id": target, "daily_activity": "traveling", "visible": false,
		"daily_intent_id": "lake_return" if leaving else "lake", "daily_activity_reason": "与旅人结伴，约好在路口碰头"}
	for key: String in travel:
		session.PlayerLife.set_state(result, partner, key, travel[key])
	session.PlayerLife.set_state(result, player, "fatigue", int(state.get("fatigue", 0)) + 1)
	var fact := {"fact_id": fid, "actor_id": partner, "fact_type": "lake_pact" if not leaving else "lake_return",
		"target_id": player, "location_id": target, "from_location_id": route.from_location_id, "route_id": route.route_id,
		"at": now(session), "until": now(session) + int(route.hours) + 4, "day": session.current_day, "hour": session.current_hour,
		"source_fact_ids": proof, "summary": message, "promised_help": not offer.is_empty()}
	result.add_fact(fact)
	result.add_fact({"fact_id": fid + ".mine", "actor_id": player, "subject_id": partner, "fact_type": "lake_crossing",
		"location_id": target, "day": session.current_day, "hour": session.current_hour, "at": now(session), "hours": route.hours,
		"summary": message, "promised_help": not offer.is_empty(), "rescued": leaving and not slip.is_empty(), "source_fact_ids": [fid]})
	return ""


static func execute(session: Variant, selected: Dictionary) -> Dictionary:
	var verb := str(selected.verb)
	if verb == "give":
		return session.PlayerLife.Situations.execute(session, selected)
	if verb in ["watch", "wait"]:
		return session.PlayerLife.Situations.wait_here(session, int(selected.minutes))
	if verb == "walk":
		return session.travel(selected.route_id, {"lake_partner": selected.subject_id})
	var result := Result.new()
	var site := local_site(session)
	var here := str(session.context.location_id)
	var place := str(site.binding.location_id)
	var actor := str(session.context.actor_id)
	var subject := str(selected.subject_id)
	var person: Dictionary = session.stores.entity_store.get_entity(subject) if subject != "" else {}
	var name := str(person.get("display_name", ""))
	var fid := "fact.lake.player." + Brief.stamp(session)
	var causes: Array = []
	var text := ""
	var kind := "lake_" + verb
	var record := {"fact_id": fid, "actor_id": actor, "location_id": here, "at": now(session),
		"day": session.current_day, "hour": session.current_hour, "subject_id": subject}
	var recipient := ""
	match verb:
		"foothold":
			causes.append(selected.proof)
			record["until"] = now(session) + 2
			session.PlayerLife.set_state(result, subject, "fatigue", int(session.stores.state_store.get_state(subject, "fatigue", 0)) + 1)
			text = "%s用脚压了压水下的平石，朝你点头。两小时内下次取物难度-2；对方疲劳+1。" % name
		"recover", "assist":
			var slip := Shore.disoriented(own(session), place, now(session))
			if slip.is_empty():
				return {"success": false, "error": "no_recent_slip"}
			kind = "lake_recovered"
			record["slip"] = slip.fact_id
			causes.append(slip.fact_id)
			text = "顺着高堤兜了一圈，你重新认出了下水的缺口。"
			if verb == "assist":
				var helper: Array = session.stores.fact_store.snapshot_fact_actors().get(subject, [])
				causes.append(Shore.latest(helper, "lake_listen", place).fact_id)
				session.PlayerLife.set_state(result, subject, "fatigue", int(session.stores.state_store.get_state(subject, "fatigue", 0)) + 1)
				text = "%s听准第一声，领你绕回缺口。对方疲劳+1。" % name
		"listen":
			text = "第一声贴着水面，第二声却从背后传来。你盯住水纹，只认第一声。\n学会辨鸣：今后穿越鸟群不再迷向，还能教别人。"
		"report":
			if selected.account.is_empty():
				text = "%s把袖口往下拉了拉，没有细说伤因。" % name
				var state: Dictionary = session.stores.state_store.list_states(subject)
				if state.get("daily_goal_id") != here and session.context.locations.has(state.get("daily_goal_id", "")):
					record["stated_destination_id"] = state.daily_goal_id
					record["statement"] = "「我还得去%s。」" % session.context.locations[state.daily_goal_id].display_name
					record["absolute_hour"] = now(session)
					text += record.statement
			else:
				var account: Dictionary = selected.account
				causes.append(account.fact_id)
				record["heard"] = account.fact_id
				text = "%s说起第%d天%02d时的岸边：「我%s」" % [name, account.day, account.hour, str(account.summary).trim_prefix(name)]
				record["sightings"] = account.get("sightings", []).duplicate(true)
		"tip":
			var survey: Dictionary = selected.survey
			kind = "lake_told"
			record["survey"] = survey.fact_id
			causes.append(survey.fact_id)
			recipient = "lake_tip"
			text = "你告诉%s，第%d天%02d时看见过%s。此刻还在不在，谁也说不准。" % [name, survey.day, survey.hour, survey.item]
		"warn":
			result.add_relationship_change({"source_id": subject, "target_id": actor, "axis": "trust", "delta": 1})
			causes.append(Shore.latest(own(session), "lake_listen").fact_id)
			recipient = "lake_warned"
			text = "%s闭起眼听完两声，指对了来路。下次在这里，不用再跟着你的脚步了。" % name
		"guide", "mark":
			var cord := Shore.rope(session.stores.item_store.list_items_for_owner(actor))
			if cord.is_empty():
				return {"success": false, "error": "missing_guide_rope"}
			text = "你在乱石间系下一段引绳，替%s标出退路。两小时后绳结会松。" % (name if verb == "guide" else "自己")
			text += "\n" + Shore.wear_rope(int(session.elapsed_hours_since_start), result, cord, fid, causes).get_slice("；", 0) + "。"
			if verb == "guide":
				recipient = "lake_steady"
			else:
				kind = "lake_marker"
				record["until"] = now(session) + 2
		_:
			return {"success": false, "error": "unknown_lake_choice"}
	if not recipient.is_empty():
		result.add_fact({"fact_id": fid + ".heard", "fact_type": recipient, "actor_id": subject,
			"location_id": place, "heard_at": here, "target_id": actor, "contributor_id": actor, "at": now(session),
			"until": now(session) + (2 if verb == "guide" else 8), "day": session.current_day, "hour": session.current_hour,
			"source_fact_ids": [fid], "summary": text})
	record.merge({"summary": text, "fact_type": kind, "source_fact_ids": causes})
	result.add_fact(record)
	Brief.append(result, session, selected.minutes)
	result.mark_resolved("lake_journey")
	if not session.writer.apply_result(result, session.stores):
		return {"success": false, "error": "lake_action_rejected:" + str(result.error_reason)}
	return session.PlayerLife.feedback(Brief.advance(session, "lake_journey", selected.minutes), text)


static func moment(definitions: Array, actions: Array) -> Dictionary:
	for definition: Dictionary in definitions:
		var picks := []
		for prefix: String in definition.actions:
			for action: Dictionary in actions:
				if action.get("can_execute", false) and str(action.action_id).begins_with(prefix):
					picks.append(action.action_id)
					break
		if picks.size() == 2:
			return {"id": definition.id, "text": definition.text, "choices": picks}
	return {}


static func describe(session: Variant, view: Dictionary, actions: Array) -> void:
	var site := local_site(session)
	var facts := own(session)
	var player := str(session.context.actor_id)
	var hour := now(session)
	var lesson := Shore.latest(facts, "lake_listen")
	view["invitation_version"] = session.fixture_source_data.wilderness_rules.mirror.get("invitation_version", 0)
	view["knows_call"] = not lesson.is_empty()
	for known_site: Dictionary in Setup.sites(session.fixture_source_data):
		recollect(session, view, facts, known_site.binding.location_id)
	for f: Dictionary in facts:
		if str(f.get("fact_type", "")).begins_with("lake_"):
			view.knowledge.append("第%d天%02d时：%s" % [f.day, f.hour, f.summary])
		if f.get("fact_type") == "lake_report" and not f.get("sightings", []).is_empty():
			var source: Dictionary = session.stores.fact_store.get_fact(f.heard)
			for sighting: Dictionary in f.sightings:
				if view.exploration_notes.any(func(note: Dictionary) -> bool: return note.location_id == source.location_id and str(note.feature_id).ends_with("." + str(sighting.feature))):
					continue
				view["lake_lead"] = {"feature": sighting.feature, "location_id": source.location_id,
					"text": "%s说第%d天%02d时在%s见过%s，未必还在。" % [
						session.stores.entity_store.get_entity(f.subject_id).display_name, source.day, source.hour, sighting.place, sighting.item]}
		elif f.get("fact_type") == "wilderness_survey" and view.has("lake_lead") and f.location_id == view.lake_lead.location_id and str(f.target_id).ends_with("." + str(view.lake_lead.feature)):
			view.erase("lake_lead")
	if site.is_empty() or session.stores.state_store.get_state(player, "daily_route_id", "") != "":
		return
	var here := str(session.context.location_id)
	var place := str(site.binding.location_id)
	if here == place:
		var active := Shore.calls(site, hour)
		var sign := "芦丛里有银亮的羽影，眼下听不见鸟鸣。"
		if active:
			sign = "鸟鸣一前一后，来路像是倒转了。" if lesson.is_empty() else "镜水鸟又叫了。你认得第一声，没走偏。"
			if lesson.is_empty():
				sign += " 难度+%d" % Shore.penalty(site, facts, hour) if Shore.penalty(site, facts, hour) else " 绳标还在。"
		if not Shore.disoriented(facts, place, hour).is_empty():
			sign = "刚才失足，认不出低岸的路。可绕堤辨路或直接离开。"
		view["lake_call"] = active
		var journey := Shore.latest(facts, "lake_crossing", place)
		var arrived := Shore.latest(facts, "actor_arrived", place)
		if not journey.is_empty() and not arrived.is_empty() and int(journey.at) + int(journey.hours) == Outing.hour(arrived):
			view.wilderness["partner"] = journey.subject_id
		var incident := moment(site.rules.moments, actions)
		if not incident.is_empty():
			view["lake_moment"] = incident
		var water: Dictionary = view.wilderness.water
		var lines: Array[String] = [sign, "%s · %d分钟后变化 · 高处可撤" % [water.name, water.changes_in_minutes]]
		var banks: Array[String] = []
		for feature: Dictionary in view.wilderness.features:
			var names: Array[String] = []
			for item: String in feature.items:
				names.append(item.get_slice("（", 0))
			banks.append(feature.name + "：" + (("、".join(names) if not names.is_empty() else "已空") if feature.surveyed else "未查"))
		lines.append("　".join(banks))
		var names: Array[String] = []
		for p: Dictionary in view.situations:
			var gear: Array[String] = []
			for item: Dictionary in p.related_items:
				gear.append(item.name)
			names.append(p.title + ("（" + gear[0] + "）" if not gear.is_empty() else ""))
		var seen := Shore.latest(facts, "lake_seen", place)
		if not seen.is_empty() and Outing.hour(seen) == hour:
			lines.append(seen.summary)
			view.wilderness["witness"] = seen.summary
		elif not names.is_empty():
			lines.append("同在堤岸：" + "、".join(names))
			view.wilderness["companions"] = names
		view.wilderness.body = "\n".join(lines)
		return
	if view.has("lake_chronicle"):
		var arrival := Shore.latest(facts, "actor_arrived", here)
		if not arrival.is_empty() and hour - Outing.hour(arrival) < 2 and arrival.fact_id == view.lake_arrival:
			var cue := str(view.lake_chronicle)
			var companion := str(view.lake_companion)
			if companion != "":
				var seen: bool = view.situations.any(func(p: Dictionary) -> bool: return p.subject_id == companion)
				cue += " 同行人也在这里。" if seen else " 眼下没见到同行人。"
			view["lake_cue"] = cue
			view["lake_returned"] = true
	if not view.has("lake_cue"):
		view["lake_cue"] = "去邻村的堤路旁刻着一句话：「鸟鸣两声，别跟第二声走。」" if lesson.is_empty() else "你懂得辨向了。再遇见走浅岸的人，可以教他们认路。"


# Reconstruct only completed crossings. Never infer the other traveller's fate from a later sighting.
static func recollect(session: Variant, view: Dictionary, facts: Array, place: String) -> void:
	var on_shore := false
	var events: Array[String] = []
	var companion := ""
	var taken := false
	for f: Dictionary in facts:
		match f.get("fact_type", ""):
			"actor_arrived":
				if f.location_id == place:
					on_shore = true
					events.clear()
					companion = ""
					taken = false
				elif on_shore:
					on_shore = false
					if not taken:
						events.append("空手归来")
					var entry := "第%d天%02d时回到%s：%s。" % [f.day, f.hour, str(session.context.locations[f.location_id].display_name).get_slice("·", 1), "，".join(events)]
					view["lake_chronicle"] = entry
					view["lake_arrival"] = f.fact_id
					view["lake_companion"] = companion
					view.knowledge.append(entry)
			"lake_crossing":
				if on_shore:
					companion = str(f.subject_id)
					events.append(("扶%s上堤折返" if f.get("rescued", false) else "与%s结伴折返") % session.stores.entity_store.get_entity(companion).display_name)
			"wilderness_attempt":
				if on_shore:
					if f.passed:
						taken = true
						events.append("取到" + str(f.item_name))
					else:
						events.append("失足受伤，健康-%d" % f.injury)
			"equipment_given":
				if on_shore:
					events.append("把装备送给" + str(session.stores.entity_store.get_entity(f.target_id).display_name))
			"lake_seen":
				if on_shore:
					events.append(str(f.summary).trim_suffix("。"))
			"lake_listen":
				if on_shore:
					events.append("学会辨鸣")
			"lake_warn", "lake_guide":
				if on_shore:
					events.append(("教%s辨鸣" if f.fact_type == "lake_warn" else "为%s布绳") % session.stores.entity_store.get_entity(f.subject_id).display_name)
