extends CharacterBody3D
class_name CyrusRTSUnit

@export var move_speed: float = 4.2
@export var is_player: bool = true
@export var is_worker: bool = false
@export var is_hero: bool = false
var destination: Vector3
var selected := false
var selection_ring: MeshInstance3D
var gather_target: Node3D
var gather_clock := 0.0
var order := "idle"
@export var max_health := 100.0
var health := 100.0
var attack_target: CyrusRTSUnit
var attack_clock := 0.0
var ai_clock := 0.0

func _ready() -> void:
	health = max_health
	destination = global_position
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.65
	collision.shape = shape
	add_child(collision)
	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.30 if is_hero else (0.38 if is_worker else 0.43)
	capsule.height = 1.15 if is_hero else (1.55 if is_worker else 1.72)
	body_mesh.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.86, 0.72, 0.30) if is_hero else (Color(0.75, 0.58, 0.30) if is_worker else (Color(0.67, 0.43, 0.22) if is_player else Color(0.42, 0.48, 0.55)))
	material.roughness = 0.88
	body_mesh.material_override = material
	body_mesh.position.y = 0.62 if is_hero else 0.85
	add_child(body_mesh)
	if is_hero:
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 0.24
		crown.mesh = crown_mesh
		var crown_mat := StandardMaterial3D.new()
		crown_mat.albedo_color = Color(0.95, 0.78, 0.25)
		crown.material_override = crown_mat
		crown.position.y = 1.42
		add_child(crown)
		var hero_tag := Label3D.new()
		hero_tag.text = "کوروش"
		hero_tag.position.y = 1.9
		hero_tag.font_size = 34
		hero_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(hero_tag)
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
	attack_target = null
	order = "move"
	gather_target = null
	destination = point
	destination.y = 0.0

func command_attack(target: CyrusRTSUnit) -> void:
	if target == null or target.is_player == is_player:
		return
	attack_target = target
	gather_target = null
	order = "attack"

func command_gather(target: Node3D) -> void:
	if not is_worker or target == null:
		return
	gather_target = target
	destination = target.global_position + Vector3(1.3, 0, 0)
	order = "gather"
	gather_clock = 0.0

func _physics_process(delta: float) -> void:
	if not is_player and is_instance_valid(attack_target) == false:
		ai_clock += delta
		if ai_clock >= 1.0:
			ai_clock = 0.0
			var nearest: CyrusRTSUnit = null
			var nearest_distance := 1000.0
			if get_parent().has_method("get_player_units"):
				for candidate in get_parent().get_player_units():
					if is_instance_valid(candidate):
						var d := global_position.distance_to(candidate.global_position)
						if d < nearest_distance:
							nearest_distance = d
							nearest = candidate
			if nearest != null:
				attack_target = nearest
				order = "attack"
	if is_instance_valid(attack_target):
		var combat_distance := global_position.distance_to(attack_target.global_position)
		if combat_distance > 2.8:
			destination = attack_target.global_position
			_move_toward_destination(delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
			attack_clock += delta
			if attack_clock >= 1.15:
				attack_clock = 0.0
				attack_target.health -= 8.0
				if attack_target.health <= 0.0:
					attack_target.queue_free()
					attack_target = null
					order = "idle"
		velocity.y = 0.0
		move_and_slide()
		return
	if order == "gather" and is_instance_valid(gather_target):
		var distance_to_node := global_position.distance_to(gather_target.global_position)
		if distance_to_node < 2.2:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
			gather_clock += delta
			if gather_clock >= 2.5:
				gather_clock = 0.0
				if gather_target.has_method("harvest"):
					var amount: int = gather_target.harvest(10)
					if amount > 0 and get_parent().has_method("add_resource"):
						get_parent().add_resource(gather_target.resource_type, amount)
					else:
						order = "idle"
						gather_target = null
		else:
			_move_toward_destination(delta)
	elif order == "move":
		_move_toward_destination(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
	velocity.y = 0.0
	move_and_slide()

func _move_toward_destination(delta: float) -> void:
	var offset := destination - global_position
	offset.y = 0.0
	if offset.length() > 0.18:
		var direction := offset.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		rotation.y = atan2(direction.x, direction.z)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
		if order == "move":
			order = "idle"
