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

func _ready() -> void:
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.65
	body.mesh = capsule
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

func speak() -> String:
	if lines.is_empty():
		return character_name + ": فعلاً حرفی برای گفتن ندارم."
	var result := character_name + ": " + lines[dialogue_index]
	dialogue_index = (dialogue_index + 1) % lines.size()
	return result
