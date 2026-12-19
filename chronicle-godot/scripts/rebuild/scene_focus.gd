extends RefCounted
## Rank only public, executable actions. A scene is a lens, not a separate action list.

static func first(rows: Array, prefix: String) -> Dictionary:
	for row: Dictionary in rows:
		if row.get("enabled", true) and str(row.id).begins_with(prefix):
			return row
	return {}


static func pick(scene: Dictionary, row: Dictionary, title: String = "", note: String = "") -> void:
	if row.is_empty() or scene.choices.size() >= 3:
		return
	for other: Dictionary in scene.choices:
		if other.id == row.id or (row.has("wilderness_family") and row.wilderness_family == other.get("wilderness_family")):
			return
	var choice := row.duplicate(true)
	choice["caption"] = title if title != "" else str(row.get("label", ""))
	choice["note"] = note
	scene.choices.append(choice)


static func build(view: Dictionary, rows: Array, base: Dictionary, focus: String = "") -> Dictionary:
	var scene := {"title": base.title, "body": base.body, "eyebrow": base.eyebrow, "choices": [],
		"art": base.art, "speaker": "", "empty": base.empty}
	if not first(rows, "continue").is_empty() or rows.any(func(c: Dictionary) -> bool: return c.kind == "combat_encounter"):
		return base
	if not view.get("wilderness", {}).is_empty():
		return shore(view, rows, scene)
	var road := first(rows, "wilderness_route.")
	var goal: Dictionary = view.get("goal_pressure", {})
	if road.is_empty() or not goal.get("selected", {}).is_empty() or goal.get("interest", {}).get("promoted", false):
		return base
	if focus != "" and base.get("speaker") == focus and not view.has("lake_lead") and not view.get("lake_returned", false):
		return base
	var offers := rows.filter(func(c: Dictionary) -> bool: return c.has("invitation") and c.enabled)
	offers.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.subject_id < b.subject_id)
	var leads := view.get("lake_lead", {}) as Dictionary
	var report := first(rows, "lake:report:")
	var returned := bool(view.get("lake_returned", false))
	var unarmed: bool = view.get("goal_pressure", {}).get("candidates", []).any(func(goal: Dictionary) -> bool:
		return goal.id == "prepare_main_hand")
	if not leads.is_empty():
		scene.title = "再走一趟断堤"
		scene.eyebrow = "口信"
		scene.body = leads.text
		pick(scene, road, "循着口信去找")
	elif returned:
		scene.title = "回到岸上"
		scene.eyebrow = "归来"
		scene.body = view.lake_cue
		pick(scene, report)
		pick(scene, first(rows, "lake:tip:"))
		pick(scene, road, "再去一趟断堤")
	elif view.time.elapsed_hours > 2 or view.time.minute > 0 or view.has("lake_chronicle"):
		scene.eyebrow = "村里"
		scene.title = str(view.location.title).get_slice("·", 1)
		var workshop: Dictionary = {}
		for road_option: Dictionary in rows:
			if road_option.enabled and str(road_option.id).ends_with(".commons_to_reed_craft"):
				workshop = road_option
				break
		var inn := first(rows, "journey_route.")
		scene.body = "日头落下去，堤下就更难看清了。" if int(view.time.hour) in range(14, 18) else "村外有路通向旧堤。"
		if unarmed and not workshop.is_empty():
			scene.body = "手里缺件趁手的武器。去工棚看看有没有人卖，或者到水边碰碰运气。"
		pick(scene, report, "", "只问亲历，也可能问不出什么")
		if not workshop.is_empty():
			pick(scene, workshop, "去" + str(workshop.destination_name).get_slice("·", 1), "到场才能知道有没有现货")
		if int(view.player.fatigue) >= 5 or int(view.time.hour) not in range(6, 18):
			pick(scene, inn, "去客舍歇脚", "能否借宿要到场再问")
		pick(scene, road, "沿小路去断堤")
	elif not offers.is_empty():
		var offer: Dictionary = offers.front()
		var person: Dictionary = {}
		for p: Dictionary in view.situations:
			if p.subject_id == offer.subject_id:
				person = p
		if person.is_empty():
			return base
		scene.title = "断堤之约"
		scene.eyebrow = "%s叫住了你" % person.title
		scene.speaker = offer.subject_id
		var stake := "你手里也没件防身的东西。" if unarmed else "退水后，石缝里常会卡着漂来的东西。"
		scene.body = offer.invitation.text + "\n\n" + stake + "堤下的发现，谁先拿到就归谁。"
		pick(scene, offer, "和%s一起去" % person.title, "能请对方探路，也可能被抢先一步")
		pick(scene, road, "独自上堤", "省下力气，靠自己找路")
	else:
		scene.title = "断堤上的刻字"
		scene.eyebrow = "通往镜湖的岔路"
		scene.body = "「鸟鸣两声，别跟第二声走。」\n\n旧堤下的裂隙常卡着漂流物。趁退水下去，或许能捡到一件防身的家伙。"
		pick(scene, road, "去断堤看看", "寻找漂流物，听听那两声鸟鸣")
		var bypass := first(rows, "generated_route.network.")
		if not bypass.is_empty():
			pick(scene, bypass, "绕开断堤，走大路去邻村", "走陆路，不经过浅岸")
	return scene


static func shore(view: Dictionary, rows: Array, scene: Dictionary) -> Dictionary:
	var bank: Dictionary = view.wilderness
	var route := first(rows, "wilderness_route.")
	var water: Dictionary = bank.water
	var look := first(rows, "shore_survey:")
	var aid := first(rows, "lake:foothold:")
	var escape := first(rows, "lake:recover:")
	var listen := first(rows, "lake:listen:")
	var warning := first(rows, "lake:warn:")
	var take := first(rows, "shore_take:")
	var partner := str(bank.get("partner", ""))
	var recovered := str(view.get("feedback", {}).get("recovered_item_id", ""))
	var gifts := rows.filter(func(c: Dictionary) -> bool: return c.get("item_id") == recovered)
	var gift := first(gifts, "lake:give:" + partner)
	if gift.is_empty():
		gift = first(gifts, "lake:give:")
	var keep := first(rows, "equip:" + recovered + ":") if recovered != "" else {}
	var witness := str(bank.get("witness", ""))
	var people := "、".join(bank.get("companions", []))
	var goods: Array[String] = []
	var inspected := 0
	for feature: Dictionary in bank.features:
		if feature.surveyed:
			inspected += 1
			for item: String in feature.items:
				goods.append(item.get_slice("（", 0))
	scene.eyebrow = "%s  ·  %d 分钟后水势变化" % [water.name, water.changes_in_minutes]
	scene.title = "脚下的两条路"
	scene.body = "近岸的乱石间容易落脚。再往下，一道裂隙直通湖里，只有一条窄石沿。"
	if water.phase == 2:
		scene.body = "湖水漫过了石沿。站在高堤上，还能看见近岸的乱石和堤下的裂隙。"
	var rescue: Dictionary = {}
	for c: Dictionary in rows:
		if c.get("lake_rescue", false) and c.enabled:
			rescue = c
			break
	if not rescue.is_empty() or witness != "":
		scene.title = "堤下的动静"
		scene.body = witness if witness != "" else "刚才失足的人还在岸边。现在扶人上堤，就得先放下水边的东西。"
		pick(scene, rescue)
		pick(scene, escape)
		pick(scene, look)
		pick(scene, take)
		pick(scene, gift)
	elif not escape.is_empty():
		scene.title = "找不到回去的路"
		scene.body = "回声从身后追上来，刚才踩过的石头却不见了。抬头还能看见高堤。"
		pick(scene, first(rows, "lake:assist:"))
		pick(scene, listen, "闭眼听清两声鸟鸣")
		pick(scene, escape)
	elif not keep.is_empty():
		scene.title = "刚捞上来的东西"
		scene.body = "水沿着手腕滴下来。现在就换上，还是先放进行囊？"
		if not gift.is_empty():
			for p: Dictionary in view.situations:
				if p.subject_id == gift.subject_id:
					scene.title = "一件武器，两个人"
					scene.body = "你抹去上面的淤泥。%s手里还缺件防身的东西。" % p.title
					scene.speaker = p.subject_id
					break
		pick(scene, keep, "", str(keep.hint).get_slice("。", 0))
		pick(scene, gift, "", "交出实物，怎么用由对方决定")
		if not look.is_empty():
			pick(scene, look, "先收着，" + str(look.label))
		elif not route.is_empty():
			pick(scene, route, "先收着，沿高堤去" + str(route.destination_name).get_slice("·", 1))
	elif inspected == 0:
		if view.has("lake_lead") and view.lake_lead.location_id == view.location.id:
			scene.body = view.lake_lead.text
			pick(scene, first(rows, "shore_survey:" + str(view.lake_lead.feature)), "照口信去找")
		if view.get("lake_call", false) and not listen.is_empty():
			scene.title = "身后的鸟鸣"
			scene.body += "\n同一声鸟鸣，怎么从两个方向传来？"
			pick(scene, listen, "停下来辨认方向")
		pick(scene, first(rows, "shore_survey:rubble"), "看近岸的乱石", "落脚较稳")
		pick(scene, first(rows, "shore_survey:cleft"), "探看堤下的裂隙", "更深，也更险")
	elif not goods.is_empty():
		scene.title = "石缝里的发现"
		scene.body = "你看见了" + "、".join(goods) + "。"
		if not warning.is_empty():
			pick(scene, warning, "", "对方也能独自辨向，可能比你先拿到东西")
		if not listen.is_empty():
			scene.body += " 两声鸟鸣一前一后，让人分不清来路。"
			pick(scene, listen, "先辨清鸟鸣", "花些时间，学会在回声里认路")
		elif not aid.is_empty():
			scene.body += " 同伴还在，你可以请对方先试试落脚石。"
			pick(scene, aid, "", "下一次下水难度降低 2")
		if take.is_empty():
			scene.body += " 眼下还够不着。"
			pick(scene, first(rows, "shore_wait"), "等水势变化")
		else:
			var several := rows.any(func(c: Dictionary) -> bool:
				return c.has("wilderness_family") and c.wilderness_family != take.wilderness_family)
			var label := "选一件带走" if several else str(take.wilderness_family).get_slice(" · ", 0)
			var option := take.duplicate()
			option["compare_finds"] = several
			var risk := "先看用途和下水的风险" if several else str(take.choice_summary)
			pick(scene, option, label, risk)
		pick(scene, gift)
		pick(scene, look)
		if look.is_empty() and warning.is_empty():
			pick(scene, first(rows, "lake:watch:"), "在高处等鸟鸣", "留意辨向的线索，别人也可能先下水")
	else:
		scene.title = "空下来的石缝"
		scene.body = "查过的地方已经没有能带走的东西。"
		pick(scene, gift)
		pick(scene, look)
		pick(scene, listen)
		pick(scene, warning)
		if listen.is_empty():
			pick(scene, first(rows, "lake:watch:"), "留在高处等鸟鸣")
	if people != "" and witness == "" and scene.speaker == "":
		scene.body += "\n同在堤岸：" + people
	pick(scene, first(rows, "lake:walk:"))
	if not route.is_empty():
		pick(scene, route, "沿高堤去" + str(route.destination_name).get_slice("·", 1))
	return scene
