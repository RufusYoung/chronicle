extends "res://tests/rebuild/goal_pressure_render_test.gd"

const ROAD := "wilderness_route.generated_location.echo_landing.commons.wilderness_location.north_shore_breach"
const PERSON := "generated_resident.echo_landing.008"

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
	check(face != null and face.tooltip_text == "叶川" and face.texture != null, "present resident portrait")
	await choose(viewer, "lake:report:" + PERSON)
	check(not viewer._paragraph.text.contains("不知道") and viewer._paragraph.text.contains("车坪"), "scene remembers the spoken destination")
	await frame(viewer, "question")
	await choose(viewer, "lake:walk:" + PERSON + ":" + ROAD)
	await frame(viewer, "shore")
	check(viewer._story.find_child("PresentSpeaker", true, false) == null, "no portrait attached to scenery")
	await choose(viewer, "shore_survey:rubble")
	await choose(viewer, "shore_survey:cleft")
	await act_id(viewer, "lake:watch:")
	if viewer._audio.level > 0:
		check(viewer._audio.last_cue == "warning", "onset plays danger warning")
	await frame(viewer, "calls")
	await choose(viewer, "lake:listen:")
	if viewer._audio.level > 0:
		check(viewer._audio.last_cue == "growth", "recognition plays growth cue")
	check(viewer.response.observation.get("lake_moment", {}).get("id") == "share", "teaching competes with reaching for a find")
	await frame(viewer, "share")
	await choose(viewer, "lake:warn:" + PERSON)
	await frame(viewer, "taught")
	for size: Vector2i in [Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(1280, 720)]:
		root.size = size
		root.content_scale_size = size
		viewer._navigate("scene")
		await frame(viewer, "companions_" + str(size.y))
	await act_id(viewer, "lake:walk:" + PERSON + ":wilderness_route.wilderness_location.north_shore_breach.generated_location.echo_landing.commons")
	await frame(viewer, "home")
	check(viewer._paragraph.text.contains("空手归来"), "personal chronicle in scene")
	viewer._navigate("journal")
	await process_frame
	await process_frame
	await capture("chronicle")
	viewer.queue_free()
	await process_frame
	print("MIRROR_RENDER " + ("PASS" if failures.is_empty() else str(failures)))
	quit(0 if failures.is_empty() else 1)


func frame(viewer: Variant, tag: String) -> void:
	await process_frame
	await process_frame
	print("FRAME ", tag, " ", viewer._paragraph.get_line_count(), " ", viewer._choices.get_children().filter(func(b: Node) -> bool: return b is Button).map(func(b: Node) -> String: return b.text))
	check(viewer._root.get_global_rect().end.y <= root.size.y, tag + ": no overflow")
	check(viewer._paragraph.get_line_count() <= viewer._paragraph.max_lines_visible, tag + ": text fits")
	await capture(tag)


func choose(viewer: Variant, id: String) -> void:
	var offered: Array = viewer.response.choices.filter(func(c: Dictionary) -> bool: return c.id == id and c.enabled)
	for b: Node in viewer._choices.get_children():
		if not offered.is_empty() and b is Button and b.get_meta("choice_id", "") == offered[0].choice_id:
			b.pressed.emit()
			await process_frame
			if viewer._dialog.visible:
				viewer._dialog.hide()
				viewer._dialog.confirmed.emit()
			await settled(viewer)
			check(viewer.response.ok, "scene button " + id)
			return
	check(false, "missing front-page button " + id)
	await act_id(viewer, id)
