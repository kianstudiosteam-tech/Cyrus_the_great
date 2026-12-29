extends Node3D

const UnitScript = preload("res://scripts/unit.gd")
const MAP_SIZE := 100.0
var camera: Camera3D
var selected_units: Array[CyrusRTSUnit] = []
var units: Array[CyrusRTSUnit] = []
var hud_label: Label
var camera_speed := 26.0
var zoom := 34.0
var drag_origin := Vector2.ZERO
var drag_active := false

func _ready() -> void:
	_build_world()
	_build_camera()
	_build_hud()
	_spawn_initial_units()
	_update_hud()

func _build_world() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.25
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(MAP_SIZE, MAP_SIZE)
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.48, 0.43, 0.29)
	ground_mat.roughness = 1.0
	ground.material_override = ground_mat
	add_child(ground)
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(MAP_SIZE, 0.2, MAP_SIZE)
	collider.shape = box
	collider.position.y = -0.12
	body.add_child(collider)
	add_child(body)
	_add_path()
	_add_building(Vector3(0, 0, 0), Vector3(5, 2.8, 5), Color(0.63, 0.48, 0.29))
	_add_building(Vector3(-13, 0, -8), Vector3(3.2, 1.8, 3.2), Color(0.53, 0.38, 0.25))
	_add_building(Vector3(14, 0, 10), Vector3(3.5, 2.0, 3.5), Color(0.55, 0.42, 0.27))
	for i in range(34):
		var x := float((i * 17) % 87) - 43.0
		var z := float((i * 29) % 87) - 43.0
		if Vector2(x, z).length() < 12.0:
			continue
		_add_tree(Vector3(x, 0, z))
	_add_river()

func _add_path() -> void:
	var path := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(3.4, 0.035, 72.0)
	path.mesh = mesh
	path.position = Vector3(2.5, 0.025, -4)
	path.rotation.y = -0.25
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.62, 0.53, 0.37)
	path.material_override = material
	add_child(path)

func _add_river() -> void:
	var water := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(8.0, 100.0)
	water.mesh = mesh
	water.position = Vector3(-39, 0.035, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.39, 0.48, 0.9)
	material.roughness = 0.25
	water.material_override = material
	add_child(water)

func _add_tree(at: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.28
	trunk_mesh.height = 1.6
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0, 0.8, 0)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.28, 0.19, 0.12)
	trunk.material_override = bark
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.0
	crown_mesh.height = 1.8
	crown.mesh = crown_mesh
	crown.position = at + Vector3(0, 2.1, 0)
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.19, 0.31, 0.18)
	crown.material_override = leaves
	add_child(crown)

func _add_building(at: Vector3, size: Vector3, tint: Color) -> void:
	var house := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	house.mesh = mesh
	house.position = at + Vector3(0, size.y * 0.5, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.9
	house.material_override = material
	add_child(house)
	var roof := MeshInstance3D.new()
	var roof_mesh := PrismMesh.new()
	roof_mesh.size = Vector3(size.x * 1.18, size.y * 0.42, size.z * 1.18)
	roof.mesh = roof_mesh
	roof.position = at + Vector3(0, size.y + size.y * 0.18, 0)
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.32, 0.19, 0.13)
	roof.material_override = roof_mat
	add_child(roof)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = zoom
	camera.position = Vector3(0, 35, 28)
	camera.rotation_degrees = Vector3(-52, 0, 0)
	add_child(camera)
	camera.current = true

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var top := PanelContainer.new()
	top.position = Vector2(18, 18)
	top.custom_minimum_size = Vector2(560, 56)
	root.add_child(top)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 19)
	top.add_child(hud_label)
	var help := Label.new()
	help.text = "انتخاب: کلیک یا کشیدن کادر  |  فرمان حرکت: کلیک راست  |  دوربین: WASD  |  زوم: چرخ ماوس"
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	help.position.y = -42
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	root.add_child(help)

func _spawn_initial_units() -> void:
	for i in range(8):
		var unit := UnitScript.new() as CyrusRTSUnit
		unit.is_player = true
		add_child(unit)
		var angle := TAU * float(i) / 8.0
		unit.position = Vector3(cos(angle) * 5.5, 0, sin(angle) * 5.5)
		units.append(unit)

func _update_hud() -> void:
	hud_label.text = "کوروش بزرگ  |  دوران آغازین  |  نیروهای همراه: %d  |  گروه انتخاب‌شده: %d" % [units.size(), selected_units.size()]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoom = max(18.0, zoom - 2.0)
			camera.size = zoom
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoom = min(58.0, zoom + 2.0)
			camera.size = zoom
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				drag_origin = event.position
				drag_active = true
			else:
				if drag_active:
					var box := Rect2(drag_origin, event.position - drag_origin).abs()
					if box.size.length() > 12.0:
						_select_box(box)
					else:
						_select_at(event.position)
				drag_active = false
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_command_selected(event.position)
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_clear_selection()

func _process(delta: float) -> void:
	var move := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): move.z -= 1
	if Input.is_key_pressed(KEY_S): move.z += 1
	if Input.is_key_pressed(KEY_A): move.x -= 1
	if Input.is_key_pressed(KEY_D): move.x += 1
	if move.length() > 0:
		camera.position += move.normalized() * camera_speed * delta
	camera.position.x = clamp(camera.position.x, -42.0, 42.0)
	camera.position.z = clamp(camera.position.z, -42.0, 42.0)

func _ground_point(screen: Vector2) -> Vector3:
	var origin := camera.project_ray_origin(screen)
	var direction := camera.project_ray_normal(screen)
	var hit = Plane(Vector3.UP, 0.0).intersects_ray(origin, direction)
	return hit if hit != null else Vector3.ZERO

func _select_at(screen: Vector2) -> void:
	var best: CyrusRTSUnit = null
	var best_distance := 42.0
	for unit in units:
		var projected := camera.unproject_position(unit.global_position + Vector3.UP)
		var distance := projected.distance_to(screen)
		if distance < best_distance:
			best_distance = distance
			best = unit
	if not Input.is_key_pressed(KEY_SHIFT):
		_clear_selection()
	if best != null and not selected_units.has(best):
		selected_units.append(best)
		best.set_selected(true)
	_update_hud()

func _select_box(box: Rect2) -> void:
	if not Input.is_key_pressed(KEY_SHIFT):
		_clear_selection()
	for unit in units:
		var projected := camera.unproject_position(unit.global_position + Vector3.UP)
		if box.has_point(projected) and not selected_units.has(unit):
			selected_units.append(unit)
			unit.set_selected(true)
	_update_hud()

func _command_selected(screen: Vector2) -> void:
	var point := _ground_point(screen)
	if selected_units.is_empty():
		return
	for i in range(selected_units.size()):
		var offset := Vector3(float(i % 3) * 1.3, 0, float(i / 3) * 1.3)
		selected_units[i].command_move(point + offset)

func _clear_selection() -> void:
	for unit in selected_units:
		unit.set_selected(false)
	selected_units.clear()
	_update_hud()
