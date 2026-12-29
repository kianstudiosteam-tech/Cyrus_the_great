extends CharacterBody3D
class_name CyrusRTSUnit

@export var move_speed: float = 4.2
@export var is_player: bool = true
var destination: Vector3
var selected := false
var selection_ring: MeshInstance3D

func _ready() -> void:
	destination = global_position
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.65
	collision.shape = shape
	add_child(collision)
	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.55
	body_mesh.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.67, 0.43, 0.22) if is_player else Color(0.42, 0.48, 0.55)
	material.roughness = 0.88
	body_mesh.material_override = material
	body_mesh.position.y = 0.85
	add_child(body_mesh)
	selection_ring = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.48
	ring.outer_radius = 0.57
	selection_ring.mesh = ring
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(0.92, 0.76, 0.36)
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	selection_ring.material_override = ring_mat
	selection_ring.position.y = 0.08
	selection_ring.visible = false
	add_child(selection_ring)

func set_selected(value: bool) -> void:
	selected = value
	selection_ring.visible = value

func command_move(point: Vector3) -> void:
	destination = point
	destination.y = 0.0

func _physics_process(delta: float) -> void:
	var offset := destination - global_position
	offset.y = 0.0
	if offset.length() > 0.12:
		var direction := offset.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		rotation.y = atan2(direction.x, direction.z)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
	velocity.y = 0.0
	move_and_slide()
