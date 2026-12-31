extends CharacterBody3D
class_name CyrusRTSUnit

signal defeated(unit: CyrusRTSUnit)

@export var move_speed: float = 4.2
@export var is_player: bool = true
@export var is_worker: bool = false
@export var is_hero: bool = false
@export_enum("infantry", "archer", "guard") var unit_role := "infantry"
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
var attack_damage := 12.0
var attack_range := 2.8
var attack_interval := 1.15
var armor := 0.0
var patrol_origin := Vector3.ZERO
var patrol_destination := Vector3.ZERO
var patrol_to_destination := true
var siege_objective_enabled := false
var siege_objective_position := Vector3.ZERO
var siege_objective_kind := "convoy"
var siege_clock := 0.0
var health_bar: MeshInstance3D
var health_bar_fill: MeshInstance3D

func _ready() -> void:
	_apply_role_profile()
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
	_create_health_bar()

func _apply_role_profile() -> void:
	if is_worker:
		max_health = 65.0
		move_speed = 4.7
		attack_damage = 4.0
		attack_range = 1.8
		attack_interval = 1.6
		armor = 0.0
	elif is_hero:
		max_health = 190.0
		move_speed = 4.5
		attack_damage = 19.0
		attack_range = 3.0
		attack_interval = 0.95
		armor = 3.0
	else:
		match unit_role:
			"archer":
				max_health = 78.0
				move_speed = 3.9
				attack_damage = 14.0
				attack_range = 8.5
				attack_interval = 1.75
				armor = 0.5
			"guard":
				max_health = 155.0
				move_speed = 3.2
				attack_damage = 10.0
				attack_range = 2.8
				attack_interval = 1.35
				armor = 4.0
			_:
				max_health = 105.0
				move_speed = 4.2
				attack_damage = 12.0
				attack_range = 2.8
				attack_interval = 1.15
				armor = 1.0

func _create_health_bar() -> void:
	var back := MeshInstance3D.new()
	var back_mesh := BoxMesh.new()
	back_mesh.size = Vector3(1.0, 0.10, 0.06)
	back.mesh = back_mesh
	back.position = Vector3(0, 2.15, 0)
	var back_mat := StandardMaterial3D.new()
	back_mat.albedo_color = Color("#342b25")
	back_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	back.material_override = back_mat
	add_child(back)
	health_bar_fill = MeshInstance3D.new()
	var fill_mesh := BoxMesh.new()
	fill_mesh.size = Vector3(0.94, 0.065, 0.07)
	health_bar_fill.mesh = fill_mesh
	health_bar_fill.position = Vector3(0, 2.15, 0.045)
	var fill_mat := StandardMaterial3D.new()
	fill_mat.albedo_color = Color("#75a85b")
	fill_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	health_bar_fill.material_override = fill_mat
	add_child(health_bar_fill)
	health_bar = back
	_update_health_bar()

func _update_health_bar() -> void:
	if health_bar_fill == null:
		return
	var ratio := clampf(health / max_health, 0.0, 1.0)
	health_bar_fill.scale.x = maxf(ratio, 0.001)
	health_bar_fill.position.x = -0.47 * (1.0 - ratio)
	var material := health_bar_fill.material_override as StandardMaterial3D
	if material:
		material.albedo_color = Color("#75a85b") if ratio > 0.55 else (Color("#d5a448") if ratio > 0.25 else Color("#b94d42"))

func apply_damage(raw_damage: float) -> void:
	if health <= 0.0:
		return
	health = maxf(0.0, health - maxf(1.0, raw_damage - armor))
	_update_health_bar()
	if health <= 0.0:
		defeated.emit(self)
		queue_free()

func set_selected(value: bool) -> void:
	selected = value
	selection_ring.visible = value

func set_siege_objective(point: Vector3, kind: String = "convoy") -> void:
	siege_objective_enabled = true
	siege_objective_position = point
	siege_objective_kind = kind

func command_move(point: Vector3) -> void:
	attack_target = null
	order = "move"
	gather_target = null
	destination = point
	destination.y = 0.0

func command_attack_move(point: Vector3) -> void:
	attack_target = null
	gather_target = null
	order = "attack_move"
	destination = point
	destination.y = 0.0

func command_patrol(point: Vector3) -> void:
	attack_target = null
	gather_target = null
	order = "patrol"
	patrol_origin = global_position
	patrol_destination = point
	patrol_to_destination = true
	destination = patrol_destination
	destination.y = 0.0

func command_hold() -> void:
	attack_target = null
	gather_target = null
	order = "hold"
	destination = global_position
	velocity = Vector3.ZERO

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
	if not is_player and siege_objective_enabled and not is_instance_valid(attack_target):
		var defender: CyrusRTSUnit = null
		var defender_distance := 14.0
		if get_parent().has_method("get_player_units"):
			for candidate in get_parent().get_player_units():
				if is_instance_valid(candidate):
					var candidate_distance := global_position.distance_to(candidate.global_position)
					if candidate_distance < defender_distance:
						defender_distance = candidate_distance
						defender = candidate
		if defender != null:
			attack_target = defender
			order = "attack"
		else:
			var convoy_distance := global_position.distance_to(siege_objective_position)
			if convoy_distance > 2.8:
				destination = siege_objective_position
				_move_toward_destination(delta)
			else:
				velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
				velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
				siege_clock += delta
				if siege_clock >= 2.5:
					siege_clock = 0.0
					if siege_objective_kind == "eastern_escort" and get_parent().has_method("damage_eastern_escort"):
						get_parent().damage_eastern_escort(8)
					elif get_parent().has_method("damage_convoy"):
						var convoy_damage := 8
						if get_parent().has_method("get_convoy_damage"):
							convoy_damage = get_parent().get_convoy_damage()
						get_parent().damage_convoy(convoy_damage)
			velocity.y = 0.0
			move_and_slide()
			return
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
	if order in ["attack_move", "patrol", "hold"] and not is_instance_valid(attack_target):
		var nearby_enemy: CyrusRTSUnit = null
		var nearby_distance := attack_range + 1.5 if order == "hold" else 11.0
		if get_parent().has_method("get_enemy_units"):
			for candidate in get_parent().get_enemy_units():
				if is_instance_valid(candidate):
					var candidate_distance := global_position.distance_to(candidate.global_position)
					if candidate_distance < nearby_distance:
						nearby_distance = candidate_distance
						nearby_enemy = candidate
		if nearby_enemy != null:
			attack_target = nearby_enemy
	if is_instance_valid(attack_target):
		var combat_distance := global_position.distance_to(attack_target.global_position)
		if combat_distance > attack_range:
			destination = attack_target.global_position
			_move_toward_destination(delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
			attack_clock += delta
			if attack_clock >= attack_interval:
				attack_clock = 0.0
				attack_target.apply_damage(attack_damage)
				if not is_instance_valid(attack_target):
					attack_target = null
					if order not in ["attack_move", "patrol", "hold"]:
						order = "idle"
		velocity.y = 0.0
		move_and_slide()
		return
	if order == "patrol":
		if global_position.distance_to(destination) < 0.8:
			patrol_to_destination = not patrol_to_destination
			destination = patrol_destination if patrol_to_destination else patrol_origin
		_move_toward_destination(delta)
	elif order == "attack_move":
		_move_toward_destination(delta)
	elif order == "gather" and is_instance_valid(gather_target):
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
	elif order == "hold":
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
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
