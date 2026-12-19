extends RefCounted
## Native controls and callbacks are retained; this layer owns only the reading layout.

const Focus = preload("res://scripts/rebuild/scene_focus.gd")
const INK := Color("111e22")
const PAPER := Color("f3e8d0")
const FADED := Color("b3c9c5")
const BRASS := Color("ecc384")


static func space(parent: Node, weight: float = 1.0) -> void:
	var gap := Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.size_flags_stretch_ratio = weight
	parent.add_child(gap)


static func rule(parent: Node, shade: String = "3b5050") -> void:
	var line := ColorRect.new()
	line.color = Color(shade)
	line.custom_minimum_size.y = 1
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)


static func line_button(button: Button, rich: bool = false) -> void:
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var box := StyleBoxFlat.new()
		var active := state in ["hover", "pressed", "focus"]
		box.bg_color = Color("29423f") if active else (Color("1a3033") if rich else Color("00000000"))
		if state == "focus":
			box.bg_color = Color("00000000")
		box.border_color = BRASS if active else Color("3c5856")
		if rich:
			box.border_width_left = 3
			box.border_width_bottom = 1
		box.content_margin_left = 16 if rich else 6
		box.content_margin_right = box.content_margin_left
		box.content_margin_top = 8 if rich else 4
		box.content_margin_bottom = box.content_margin_top
		button.add_theme_stylebox_override(state, box)
	button.add_theme_color_override("font_color", PAPER if rich else FADED)
	button.add_theme_color_override("font_hover_color", BRASS)
	button.add_theme_font_size_override("font_size", 19 if rich else 17)


static func link(v: Variant, parent: Control, title: String, callback: Callable) -> Button:
	var b: Button = v._button(parent, title, callback)
	line_button(b)
	return b


static func start(v: Variant) -> void:
	var view: Dictionary = v.response.observation
	var scene: bool = v.page == "scene"
	var base: Dictionary = v.Presentation.build(v.response, "scene" if v.page in ["index", "options", "finds"] else v.page, v.focus_subject)
	var entry := Focus.build(view, v.response.choices, base, v.focus_subject) if scene else base
	var width := float(v.get_viewport_rect().size.x)
	var height := float(v.get_viewport_rect().size.y)
	var compact := height < 800
	var scale := clampf(height / 820.0, 0.92, 1.26)
	var gap := int(clampf(width * 0.04, 32, 88))
	v._body = HBoxContainer.new()
	v._body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v._body.add_theme_constant_override("separation", 0)
	v._root.add_child(v._body)
	var art := VBoxContainer.new()
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art.size_flags_stretch_ratio = 0.90 if scene else 0.57
	art.add_theme_constant_override("separation", 0)
	v._body.add_child(art)
	v._picture = TextureRect.new()
	v._picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v._picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	v._picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v._picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v._picture.texture = load(entry.art)
	art.add_child(v._picture)
	rule(art, "9a805a")
	var foot := MarginContainer.new()
	art.add_child(foot)
	for side: String in ["left","right","top","bottom"]:
		foot.add_theme_constant_override("margin_" + side, int(gap * 0.65) if side in ["left", "right"] else int(20 * scale))
	var caption := VBoxContainer.new()
	caption.add_theme_constant_override("separation", 3)
	foot.add_child(caption)
	var where := str(view.location.title)
	var time: Dictionary = view.time
	var place: Label = v._label(caption, where, int(24 * scale))
	place.add_theme_color_override("font_color", PAPER)
	var clock := "第 %d 天    /    %02d:%02d" % [time.day, time.hour, time.get("minute", 0)]
	v._status = v._label(caption, clock, int(17 * scale))
	v._status.add_theme_color_override("font_color", BRASS)
	v._status.tooltip_text = v._status_text()
	var page_box := MarginContainer.new()
	page_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_box.size_flags_stretch_ratio = 1.0
	v._body.add_child(page_box)
	for side: String in ["left", "right", "top", "bottom"]:
		page_box.add_theme_constant_override("margin_" + side, gap if side in ["left", "right"] else int(scale * 24))
	var paper := VBoxContainer.new()
	paper.add_theme_constant_override("separation", 12 if compact else 17)
	page_box.add_child(paper)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	paper.add_child(head)
	var mark: Label = v._label(head, "C H R O N I C L E", 16)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mark.add_theme_color_override("font_color", BRASS)
	if not scene and v.page != "index":
		link(v, head, "回到现场", func() -> void: v._navigate("scene"))
	link(v, head, "菜单", func() -> void: v._menu.popup_centered())
	rule(paper)
	var status := ""
	if view.player.get("hunger") in ["high", "extreme"]:
		status = "快饿坏了，先找些吃的。"
	elif int(view.player.get("health", 100)) < 30 or int(view.player.get("fatigue", 0)) >= 8:
		status = "身体快撑不住了，找个地方歇歇。"
	v._toast = v._label(paper, "稍候…" if v.busy else status, 16)
	v._toast.add_theme_color_override("font_color", BRASS)
	v._toast.visible = v.busy or status != ""
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	paper.add_child(scroll)
	v._story = VBoxContainer.new()
	v._story.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v._story.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v._story.add_theme_constant_override("separation", 12 if compact else 17)
	scroll.add_child(v._story)
	if scene:
		space(v._story, 0.78)
	if v.page == "index":
		index(v)
	elif v.page in ["character", "inventory", "journal"]:
		if v.page == "character":
			v._label(v._story, v._status_text(), 17).add_theme_color_override("font_color", FADED)
		v._render_collection()
	elif v.pending_result and scene:
		v._render_result()
	else:
		content(v, view, entry, scale)
	if scene:
		space(v._story)
	rule(paper)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 18)
	paper.add_child(nav)
	var more := link(v, nav, "另作打算" if v.page != "index" else "回到现场", func() -> void: v._navigate("index" if v.page != "index" else "scene"))
	more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	more.alignment = HORIZONTAL_ALIGNMENT_LEFT
	more.tooltip_text = "地图、行囊、交谈、休整与全部行动"
	link(v, nav, "行囊", func() -> void: v._navigate("inventory"))
	link(v, nav, "手记", func() -> void: v._navigate("journal"))


static func index(v: Variant) -> void:
	v._heading = v._label(v._story, "另作打算", 31)
	v._label(v._story, v._status_text(), 17).add_theme_color_override("font_color", FADED)
	for pair: Array in [[["map", "地图与去向"], ["talk", "找人交谈"]], [["rest", "吃饭与休整"], ["trade", "买卖与赠送"]],
			[["work", "谋生与制作"], ["character", "人物与成长"]], [["options", "眼前的其他选择"], ["all", "全部行动"]]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		v._story.add_child(row)
		for item: Array in pair:
			var key: String = item[0]
			var b: Button = v._button(row, item[1], func() -> void: v._navigate(key))
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.y = 50
			line_button(b, true)
	v._render_goal_controls(v._story)


static func content(v: Variant, view: Dictionary, entry: Dictionary, scale: float) -> void:
	var scene: bool = v.page == "scene"
	var family: String = v.family
	if v.page == "finds":
		entry = {"title": "先拿哪一件", "eyebrow": "水边的发现", "body": "看清用途和风险再决定。只查看不耗时。",
			"choices": v.response.choices.filter(func(c: Dictionary) -> bool: return c.has("wilderness_family")), "empty": ""}
	if family != "" and (scene or v.page == "finds"):
		var methods: Array = v.response.choices.filter(func(c: Dictionary) -> bool: return c.get("wilderness_family","") == family)
		if not methods.is_empty():
			entry = {"title": family.get_slice(" · ", 0), "eyebrow": "下水前", "body": methods[0].item_description, "choices": methods, "empty": ""}
	if v.page == "options":
		entry.eyebrow = "现场"
		entry.title = "眼前的其他选择"
		entry.body = "按自己的打算行动。"
	if v.page == "talk":
		entry.choices.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return v.Presentation.scene_rank(a) < v.Presentation.scene_rank(b))
	var tag := HBoxContainer.new()
	tag.add_theme_constant_override("separation", 12)
	v._story.add_child(tag)
	if scene and entry.get("speaker", "") != "":
		for p: Dictionary in view.situations:
			if p.subject_id != entry.speaker:
				continue
			var texture: Texture2D = v.Portraits.portrait(p.subject_id, int(p.get("portrait_band", -1)))
			if texture != null:
				var face := TextureRect.new()
				face.name = "PresentSpeaker"
				face.texture = texture
				face.tooltip_text = p.title
				face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				face.custom_minimum_size = Vector2(54,54)
				tag.add_child(face)
			break
	var eyebrow: Label = v._label(tag, entry.eyebrow, maxi(17, int(18 * scale)))
	eyebrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	eyebrow.add_theme_color_override("font_color", BRASS)
	v._heading = v._label(v._story, entry.title, int((40 if scene else 31) * scale))
	v._heading.add_theme_color_override("font_color", PAPER)
	v._heading.add_theme_font_override("font", v.heading_font)
	v._paragraph = v._label(v._story, entry.body, maxi(19, int(22 * scale)))
	v._paragraph.add_theme_color_override("font_color", Color("d3ddda"))
	v._paragraph.add_theme_constant_override("line_spacing", 3)
	if scene and family == "":
		var feedback := view.get("feedback", {}) as Dictionary
		var result := str(feedback.get("compact_body", feedback.get("body", "")))
		var prior_place := str(v.before_view.get("location", {}).get("id", ""))
		if prior_place != "" and view.location.id != prior_place and view.get("wilderness", {}).is_empty() and not view.has("lake_returned") and not first_combat(entry.choices) and feedback.get("pursuit", {}).is_empty():
			result = v.delta_text.replace("　", "   ")
		if feedback.get("status") != "idle" and result != "" and not entry.body.contains(result):
			var outcome: Label = v._label(v._story, result, maxi(16, int(17 * scale)))
			outcome.add_theme_color_override("font_color", BRASS)
			outcome.name = "InlineOutcome"
			outcome.max_lines_visible = 3
			outcome.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			outcome.tooltip_text = feedback.get("body", result)
	v._choices = VBoxContainer.new()
	v._choices.add_theme_constant_override("separation", 10)
	v._story.add_child(v._choices)
	if scene and family == "" and not first_combat(entry.choices) and entry.choices.any(func(c: Dictionary) -> bool: return c.has("caption")):
		for c: Dictionary in entry.choices.slice(0, 3):
			if not c.has("caption"):
				v._action_button(v._choices, c)
				continue
			var b: Button
			if c.get("compare_finds", false):
				b = v._button(v._choices, "", func() -> void: v._navigate("finds"))
			elif c.has("wilderness_family"):
				var chosen_family := str(c.wilderness_family)
				b = v._button(v._choices, "", func() -> void:
					v.family = chosen_family
					v.offset = 0
					v._render())
			else:
				b = v._action_button(v._choices, c)
			style_choice(v, b, c, scale)
	else:
		v._render_choices(entry.choices, entry.empty)


static func first_combat(rows: Array) -> bool:
	return rows.any(func(c: Dictionary) -> bool: return c.kind == "combat_encounter")


static func style_choice(v: Variant, b: Button, c: Dictionary, scale: float) -> void:
	line_button(b, true)
	b.text = ""
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = int((76 if c.note != "" else 54) * scale)
	var lines := VBoxContainer.new()
	b.add_child(lines)
	lines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lines.offset_left = 19
	lines.offset_right = -16
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", 1)
	space(lines)
	var bar := HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(bar)
	var title: Label = v._label(bar, c.caption, maxi(18, int(21 * scale)))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_color_override("font_color", PAPER)
	title.add_theme_font_override("font", v.heading_font)
	var detail := "选物品" if c.get("compare_finds", false) else "看方法"
	var cost: Label = v._label(bar, detail if c.has("wilderness_family") else str(c.get("cost", "")), maxi(16, int(17 * scale)))
	cost.autowrap_mode = TextServer.AUTOWRAP_OFF
	cost.size_flags_horizontal = Control.SIZE_SHRINK_END
	cost.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost.add_theme_color_override("font_color", BRASS)
	if c.note != "":
		var note: Label = v._label(lines, c.note, maxi(16, int(17 * scale)))
		note.add_theme_color_override("font_color", FADED)
		note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space(lines)
	b.set_meta("caption", c.caption)
