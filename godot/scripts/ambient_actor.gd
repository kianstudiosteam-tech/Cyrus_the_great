extends Node3D
class_name CyrusAmbientCityActor

signal work_completed(actor_kind: String)

@export_enum("caravan", "farmer", "guard") var actor_kind := "farmer"
var route_points: Array[Vector3] = []
var move_speed := 2.0
var route_index := 0
var pause_clock := 0.0
var body_visual: MeshInstance3D

func _ready() -> void:
	if actor_kind == "caravan":
		_build_caravan()
	else:
		_build_person()

func _build_person() -> void:
	body_visual = MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.34 if actor_kind == "guard" else 0.30
	body_mesh.height = 1.35
	body_visual.mesh = body_mesh
	body_visual.position.y = 0.68
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color("#596b72") if actor_kind == "guard" else Color("#9a7548")
	body_visual.material_override = body_material
	add_child(body_visual)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.25
	head.mesh = head_mesh
	head.position.y = 1.55
	var head_material := StandardMaterial3D.new()
	head_material.albedo_color = Color("#b88762")
	head.material_override = head_material
	add_child(head)
	if actor_kind == "guard":
		var sash := MeshInstance3D.new()
		var sash_mesh := BoxMesh.new()
		sash_mesh.size = Vector3(0.58, 0.16, 0.12)
		sash.mesh = sash_mesh
		sash.position = Vector3(0, 0.94, 0.31)
		var sash_material := StandardMaterial3D.new()
		sash_material.albedo_color = Color("#b58b3f")
		sash.material_override = sash_material
		add_child(sash)

func _build_caravan() -> void:
	var cart := MeshInstance3D.new()
	var cart_mesh := BoxMesh.new()
	cart_mesh.size = Vector3(2.2, 0.75, 1.25)
	cart.mesh = cart_mesh
	cart.position.y = 0.85
	var cart_material := StandardMaterial3D.new()
	cart_material.albedo_color = Color("#8b6038")
	cart.material_override = cart_material
	add_child(cart)
	for side in [-1.0, 1.0]:
		for axle in [-0.72, 0.72]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.42
			wheel_mesh.bottom_radius = 0.42
			wheel_mesh.height = 0.16
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(axle, 0.42, side * 0.68)
			var wheel_material := StandardMaterial3D.new()
			wheel_material.albedo_color = Color("#49372a")
			wheel.material_override = wheel_material
			add_child(wheel)
	var cargo := MeshInstance3D.new()
	var cargo_mesh := BoxMesh.new()
	cargo_mesh.size = Vector3(1.0, 0.85, 0.9)
	cargo.mesh = cargo_mesh
	cargo.position = Vector3(0, 1.55, 0)
	var cargo_material := StandardMaterial3D.new()
	cargo_material.albedo_color = Color("#b18a4d")
	cargo.material_override = cargo_material
	add_child(cargo)

func _process(delta: float) -> void:
	if route_points.size() < 2:
		return
	if pause_clock > 0.0:
		pause_clock -= delta
		return
	var target := route_points[route_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() < 0.9:
		route_index = (route_index + 1) % route_points.size()
		if route_index == 0:
			work_completed.emit(actor_kind)
		pause_clock = 0.5 if actor_kind == "caravan" else 1.8
		return
	var direction := offset.normalized()
	global_position += direction * move_speed * delta
	rotation.y = atan2(direction.x, direction.z)
	if body_visual != null and is_instance_valid(body_visual):
		body_visual.position.y = 0.68 + sin(Time.get_ticks_msec() * 0.014) * 0.045
