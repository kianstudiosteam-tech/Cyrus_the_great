extends Node3D
class_name CyrusVillageNPC

@export var character_name := "آرتابان"
@export var role := "کشاورز روستا"
@export_multiline var lines: Array[String] = [
	"درود بر تو، جوان. این رودخانه زندگی روستای ماست.",
	"در جنگل چوب هست و در تپه‌های شمالی سنگ پیدا می‌شود.",
	"مردم روستا به امنیت راه‌ها و آبادی زمین‌ها نیاز دارند."
]
var dialogue_index := 0
var daily_route: Array[Vector3] = []
var route_index := 0
var route_wait := 0.0
var walk_speed := 2.0
var walking := false
var body_visual: MeshInstance3D
var social_label: Label3D
var social_message_time := 0.0
var social_dialogue_text := ""

func _ready() -> void:
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.65
	body.mesh = capsule
	body_visual = body
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.27, 0.48, 0.55)
	body.material_override = mat
	body.position.y = 0.82
	add_child(body)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.34
	head.mesh = sphere
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.72, 0.53, 0.38)
	head.material_override = head_mat
	head.position.y = 1.85
	add_child(head)
	var tag := Label3D.new()
	tag.text = character_name + "، " + role
	tag.position.y = 2.5
	tag.font_size = 34
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(tag)

func set_daily_route(points: Array, speed: float = 2.0) -> void:
	daily_route.clear()
	for point in points:
		if point is Vector3:
			daily_route.append(point)
	walk_speed = speed
	route_index = 0
	if not daily_route.is_empty():
		global_position = daily_route[0]

func _process(delta: float) -> void:
	if social_message_time > 0.0:
		social_message_time = maxf(0.0, social_message_time - delta)
		if social_message_time == 0.0 and social_label != null:
			social_label.visible = false
	if daily_route.size() < 2:
		return
	if route_wait > 0.0:
		route_wait -= delta
		walking = false
	else:
		var target := daily_route[route_index]
		var offset := target - global_position
		offset.y = 0.0
		if offset.length() < 0.8:
			route_index = (route_index + 1) % daily_route.size()
			route_wait = 1.5 + float((route_index * 3) % 4)
			walking = false
		else:
			walking = true
			var direction := offset.normalized()
			global_position += direction * walk_speed * delta
			rotation.y = atan2(direction.x, direction.z)
	if body_visual != null and is_instance_valid(body_visual):
		body_visual.position.y = 0.82 + (sin(Time.get_ticks_msec() * 0.012) * 0.06 if walking else 0.0)

func show_social_dialogue(text: String) -> void:
	social_dialogue_text = text
	social_message_time = 4.5
	if social_label == null:
		social_label = Label3D.new()
		social_label.name = "SocialDialogueBubble"
		social_label.position = Vector3(0, 3.0, 0)
		social_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		social_label.font_size = 30
		social_label.outline_size = 8
		social_label.modulate = Color("#d8f0dc")
		social_label.pixel_size = 0.012
		add_child(social_label)
	social_label.text = text
	social_label.visible = true

func speak() -> String:
	if lines.is_empty():
		return character_name + ": فعلاً حرفی برای گفتن ندارم."
	var result := character_name + ": " + lines[dialogue_index]
	dialogue_index = (dialogue_index + 1) % lines.size()
	return result
