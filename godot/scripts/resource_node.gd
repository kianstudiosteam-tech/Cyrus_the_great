extends Node3D
class_name CyrusResourceNode

@export_enum("wood", "stone", "food") var resource_type := "wood"
@export var amount := 500
var amount_label: Label3D

func _ready() -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh: Mesh
	var mat := StandardMaterial3D.new()
	match resource_type:
		"wood":
			var trunk := CylinderMesh.new()
			trunk.top_radius = 0.45
			trunk.bottom_radius = 0.7
			trunk.height = 2.2
			mesh = trunk
			mat.albedo_color = Color(0.27, 0.18, 0.11)
		"stone":
			mesh = SphereMesh.new()
			mat.albedo_color = Color(0.42, 0.43, 0.40)
		_:
			mesh = SphereMesh.new()
			mat.albedo_color = Color(0.62, 0.52, 0.22)
	mesh_instance.mesh = mesh
	mesh_instance.material_override = mat
	mesh_instance.position.y = 1.0
	add_child(mesh_instance)
	if resource_type == "wood":
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.25
		crown_mesh.height = 2.0
		crown.mesh = crown_mesh
		var crown_mat := StandardMaterial3D.new()
		crown_mat.albedo_color = Color(0.17, 0.29, 0.16)
		crown.material_override = crown_mat
		crown.position.y = 2.7
		add_child(crown)
	amount_label = Label3D.new()
	amount_label.text = str(amount)
	amount_label.position.y = 4.2
	amount_label.font_size = 30
	amount_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(amount_label)

func harvest(requested: int) -> int:
	var taken := mini(requested, amount)
	amount -= taken
	amount_label.text = str(amount)
	if amount <= 0:
		queue_free()
	return taken
