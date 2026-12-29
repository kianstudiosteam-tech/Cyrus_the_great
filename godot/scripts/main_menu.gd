extends Control

const GAME_SCENE := "res://scenes/world.tscn"
var root_box: VBoxContainer
var settings_panel: PanelContainer
var master_slider: HSlider
var music_slider: HSlider
var status_label: Label

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#171d19")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var glow := ColorRect.new()
	glow.color = Color("#25372b")
	glow.anchor_left = 0.48
	glow.anchor_right = 1.0
	glow.anchor_top = 0.0
	glow.anchor_bottom = 1.0
	glow.modulate.a = 0.65
	add_child(glow)
	var pattern := Label.new()
	pattern.text = "𐎠     ✦       𐎭       ✧       𐎱       ✦       𐎹\n\n       ✧       𐎧       ✦       𐎠       ✧\n\n𐎹       ✦       𐎱       ✧       𐎭       ✦"
	pattern.add_theme_font_size_override("font_size", 48)
	pattern.add_theme_color_override("font_color", Color("#b99551"))
	pattern.modulate.a = 0.16
	pattern.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pattern.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pattern.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(pattern)
	var layout := HBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 0)
	add_child(layout)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(spacer)
	var menu_panel := PanelContainer.new()
	menu_panel.custom_minimum_size = Vector2(510, 0)
	menu_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#202b24")
	panel_style.border_color = Color("#a9894e")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 38
	panel_style.content_margin_right = 38
	panel_style.content_margin_top = 34
	panel_style.content_margin_bottom = 34
	menu_panel.add_theme_stylebox_override("panel", panel_style)
	layout.add_child(menu_panel)
	root_box = VBoxContainer.new()
	root_box.alignment = BoxContainer.ALIGNMENT_CENTER
	root_box.add_theme_constant_override("separation", 15)
	menu_panel.add_child(root_box)
	var emblem := Label.new()
	emblem.text = "𐎧"
	emblem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	emblem.add_theme_font_size_override("font_size", 72)
	emblem.add_theme_color_override("font_color", Color("#d6b66e"))
	root_box.add_child(emblem)
	var title := Label.new()
	title.text = "کوروش بزرگ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color("#f1dfb8"))
	root_box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "روایت شکل‌گیری یک شاهنشاهی"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#c4a66a"))
	root_box.add_child(subtitle)
	var divider := HSeparator.new()
	root_box.add_child(divider)
	_add_menu_button("شروع بازی", _start_new_game, true)
	_add_menu_button("ادامهٔ داستان", _continue_game)
	_add_menu_button("تنظیمات", _open_settings)
	_add_menu_button("خروج", _quit_game)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", Color("#d6b66e"))
	root_box.add_child(status_label)
	var credit := Label.new()
	credit.text = "ساخته‌شده توسط محمد کیان ابروی  |  Kian Studios"
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	credit.add_theme_font_size_override("font_size", 12)
	credit.add_theme_color_override("font_color", Color("#9b927e"))
	root_box.add_child(credit)
	var right_space := Control.new()
	right_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(right_space)

func _add_menu_button(caption: String, action: Callable, primary := false) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 58)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 21)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#a78343") if primary else Color("#303e34")
	style.border_color = Color("#e0c17a") if primary else Color("#66745d")
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = Color("#c19b54") if primary else Color("#405344")
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_color_override("font_color", Color("#171d19") if primary else Color("#f1dfb8"))
	button.pressed.connect(action)
	root_box.add_child(button)

func _start_new_game() -> void:
	var dir := DirAccess.open("user://")
	if dir != null and dir.file_exists("cyrus_save.cfg"):
		DirAccess.remove_absolute("user://cyrus_save.cfg")
	get_tree().change_scene_to_file(GAME_SCENE)

func _continue_game() -> void:
	if not FileAccess.file_exists("user://cyrus_save.cfg"):
		status_label.text = "هنوز ذخیره‌ای وجود ندارد؛ شروع بازی را انتخاب کن."
		return
	get_tree().change_scene_to_file(GAME_SCENE)

func _open_settings() -> void:
	if settings_panel != null and is_instance_valid(settings_panel):
		settings_panel.queue_free()
		settings_panel = null
		return
	settings_panel = PanelContainer.new()
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.position = Vector2(-210, -160)
	settings_panel.custom_minimum_size = Vector2(420, 320)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#26352b")
	style.border_color = Color("#c09b55")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	settings_panel.add_theme_stylebox_override("panel", style)
	add_child(settings_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	settings_panel.add_child(box)
	var heading := Label.new()
	heading.text = "تنظیمات صدا"
	heading.add_theme_font_size_override("font_size", 24)
	box.add_child(heading)
	_add_slider(box, "صدای اصلی", 0)
	_add_slider(box, "موسیقی", 1)
	var close := Button.new()
	close.text = "بازگشت"
	close.pressed.connect(func(): settings_panel.queue_free(); settings_panel = null)
	box.add_child(close)

func _add_slider(parent: VBoxContainer, caption: String, bus_index: int) -> void:
	var label := Label.new()
	label.text = caption
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.value = 80
	slider.value_changed.connect(func(value: float):
		if bus_index < AudioServer.bus_count:
			AudioServer.set_bus_volume_linear(bus_index, value / 100.0)
	)
	parent.add_child(slider)

func _quit_game() -> void:
	get_tree().quit()
