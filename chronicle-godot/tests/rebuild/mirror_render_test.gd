extends "res://tests/rebuild/goal_pressure_render_test.gd"

const ROAD := "wilderness_route.generated_location.echo_landing.commons.wilderness_location.north_shore_breach"

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	output = "user://tests/mirror_render"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	var viewer = Scene.instantiate()
	viewer.initial_seed = 81001
	viewer.auto_load = false
	viewer.slot = "mirror_render_isolated"
	root.add_child(viewer)
	await settled(viewer)
	check(viewer.response.observation.get("wilderness_version") == 2, "new world has shared exploration")
	await frame(viewer, "arrival")
	var face := viewer._story.find_child("PresentSpeaker", true, false) as TextureRect
	var speaker := str(viewer._choices.get_child(0).get_meta("caption", ""))
	var selection: Dictionary = viewer.response.choices.filter(func(c: Dictionary) -> bool: return c.has("invitation") and c.choice_id == viewer._choices.get_child(0).get_meta("choice_id", ""))[0]
	var person := str(selection.subject_id)
	check(face != null and speaker.contains(face.tooltip_text) and face.texture != null, "present resident portrait")
	check(viewer._choices.get_child_count() == 2 and viewer._paragraph.text.contains("石头"), "opening offers cooperation and independent travel")
	var before: Dictionary = viewer.response.observation.time.duplicate()
	await link(viewer, "另作打算")
	await capture("index")
	for target: String in ["地图与去向", "找人交谈", "人物与成长", "行囊", "手记", "全部行动", "吃饭与休整", "买卖与赠送", "谋生与制作", "眼前的其他选择"]:
		await link(viewer, target)
		check(viewer.page != "index" and viewer._root.get_global_rect().end.y <= root.size.y, target + " fits")
		await link(viewer, "另作打算")
	await link(viewer, "回到现场")
	check(before == viewer.response.observation.time, "browsing does not spend time")
	await choose(viewer, "lake:walk:" + person + ":" + ROAD)
	await frame(viewer, "shore")
	check(viewer._story.find_child("PresentSpeaker", true, false) == null, "no portrait attached to scenery")
	await choose(viewer, "shore_survey:rubble")
	viewer._begin("save", {"slot": viewer.slot, "overwrite": true})
	await settled(viewer)
	await choose(viewer, "lake:foothold:" + person)
	await frame(viewer, "helped")
	await link(viewer, "取回长节苇杖")
	var take: Dictionary = viewer.response.choices.filter(func(c: Dictionary) -> bool: return c.enabled and c.id.begins_with("shore_take:rubble:"))[0]
	check(take.choice_summary.contains("5/6"), "help made taking this item easier")
	await choose(viewer, take.id)
	await frame(viewer, "claim")
	var give := "lake:give:" + person + ":" + str(take.item_instance_id)
	check(viewer._choices.get_child_count() == 3 and viewer._heading.text.contains("两个人"), "use it, give it, or keep looking")
	viewer._begin("save", {"slot": viewer.slot + "_claim", "overwrite": true})
	await settled(viewer)
	await choose(viewer, "shore_survey:cleft")
	check(not viewer._heading.text.contains("两个人"), "leaving the item in the bag closes the dilemma")
	viewer._begin("load", {"slot": viewer.slot + "_claim"})
	await settled(viewer)
	await choose(viewer, give)
	check(not viewer.response.observation.equipment_journal.items.any(func(i: Dictionary) -> bool: return i.id == take.item_instance_id), "giving the find actually removed it")
	await frame(viewer, "given")
	viewer._begin("load", {"slot": viewer.slot})
	await settled(viewer)
	await choose(viewer, "shore_survey:cleft")
	await frame(viewer, "surveyed")
	before = viewer.response.observation.time.duplicate()
	await link(viewer, "选一件带走")
	check(viewer.page == "finds" and viewer._choices.get_child_count() >= 2, "player chooses a find, not the first stock id")
	await capture("finds")
	await click(viewer._choices.get_child(0))
	await settled(viewer)
	check(viewer.family != "" and viewer._paragraph.text != "", "compare approaches for chosen find")
	await capture("methods")
	await link(viewer, "回到现场")
	check(before == viewer.response.observation.time and viewer.family == "", "checking a find did not take it")
	await choose(viewer, "lake:watch:")
	if viewer._audio.level > 0:
		check(viewer._audio.last_cue == "warning", "onset plays danger warning")
	await frame(viewer, "calls")
	await choose(viewer, "lake:listen:")
	if viewer._audio.level > 0:
		check(viewer._audio.last_cue == "growth", "recognition plays growth cue")
	check(viewer.response.observation.get("lake_moment", {}).get("id") == "share", "teaching competes with reaching for a find")
	await frame(viewer, "share")
	await choose(viewer, "lake:warn:" + person)
	await frame(viewer, "taught")
	for size: Vector2i in [Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = size
		root.content_scale_size = size
		viewer._navigate("scene")
		await frame(viewer, "companions_" + str(size.y))
	await choose(viewer, "lake:walk:" + person + ":wilderness_route.wilderness_location.north_shore_breach.generated_location.echo_landing.commons")
	await frame(viewer, "home")
	check(viewer._paragraph.text.contains("空手归来"), "personal chronicle in scene")
	viewer._navigate("journal")
	await process_frame
	await process_frame
	await capture("chronicle")
	viewer._begin("start", {"mode":"play", "scenario":"echo_realm", "seed":944702, "economy_variant":"world_situation_v6"})
	await settled(viewer)
	await frame(viewer, "solo")
	check(viewer._story.find_child("PresentSpeaker", true, false) == null and viewer._choices.get_child_count() == 2, "without an invitation only roads are offered")
	viewer._begin("save", {"slot": viewer.slot + "_fork", "overwrite": true})
	await settled(viewer)
	await choose(viewer, "generated_route.network.echo_shore_road.a_to_b")
	await frame(viewer, "village")
	var arrival_text := viewer._story.find_child("InlineOutcome", true, false) as Label
	check(arrival_text != null and not arrival_text.text.contains("100→100"), "do not foreground unchanged health")
	check(not viewer.response.observation.feedback.body.contains("100→100"), "unchanged health also omitted at source")
	check(not viewer._heading.text.contains("断堤") and viewer.response.observation.location.id == "generated_location.echo_terrace.commons", "bypassing the lake does not repeat the opening")
	viewer._begin("load", {"slot": viewer.slot + "_fork"})
	await settled(viewer)
	await choose(viewer, ROAD)
	await frame(viewer, "solo_bank")
	check(viewer.response.observation.player.fatigue == 1, "solo crossing saves effort")
	viewer.queue_free()
	await process_frame
	print("MIRROR_RENDER " + ("PASS" if failures.is_empty() else str(failures)))
	quit(0 if failures.is_empty() else 1)


func frame(viewer: Variant, tag: String) -> void:
	await process_frame
	await process_frame
	print("FRAME ", tag, " ", viewer._paragraph.get_line_count(), " ", viewer._choices.get_children().filter(func(b: Node) -> bool: return b is Button).map(func(b: Node) -> String: return b.get_meta("caption", b.text)))
	check(viewer._root.get_global_rect().end.y <= root.size.y, tag + ": no overflow")
	check(viewer._story.size.y <= viewer._story.get_parent().size.y + 1, tag + ": scene fits")
	await capture(tag)


func choose(viewer: Variant, id: String) -> void:
	var offered: Array = viewer.response.choices.filter(func(c: Dictionary) -> bool: return c.id == id and c.enabled)
	for b: Node in viewer._choices.get_children():
		if not offered.is_empty() and b is Button and b.get_meta("choice_id", "") == offered[0].choice_id:
			await click(b)
			if viewer._dialog.visible:
				viewer._dialog.hide()
				viewer._dialog.confirmed.emit()
			await settled(viewer)
			check(viewer.response.ok, "scene button " + id)
			return
	check(false, "missing front-page button " + id)


func link(viewer: Variant, title: String) -> void:
	for b: Button in viewer._root.find_children("*", "Button", true, false):
		if str(b.get_meta("caption", b.text)) == title:
			await click(b)
			await settled(viewer)
			return
	check(false, "missing button " + title)


func click(b: Button) -> void:
	var pos: Vector2 = b.get_global_rect().get_center()
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = pos
		event.global_position = pos
		event.pressed = down
		root.push_input(event, true)
	await process_frame
