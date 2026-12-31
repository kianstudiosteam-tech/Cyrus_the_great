extends Node3D
class_name CyrusDelegationArrival

signal ceremony_completed(delegation_id: String)

const DELEGATIONS: Array[Dictionary] = [
	{"id":"media","name":"نمایندگان ماد","gift":"پارچه‌های نفیس و ظروف","color":Color("#668477"),"line":"از سوی بزرگان ماد، برای گفت‌وگو و دوستی به دربار آمده‌ایم."},
	{"id":"lydia","name":"فرستادگان لیدیه","gift":"صندوقچه‌های زرین","color":Color("#a77b45"),"line":"پیشکش ما نشانهٔ آمادگی برای دادوستد و گفت‌وگوست."},
	{"id":"babylon","name":"هیئت بابل","gift":"لوح‌ها و کالاهای بازرگانی","color":Color("#687b9a"),"line":"از راه دور آمده‌ایم تا پیام و پیشکش خود را به تالار برسانیم."}
]
const ROUTE: Array[Vector3] = [Vector3(-116,0,-42), Vector3(-90,0,-42), Vector3(-58,0,-42), Vector3(-38,0,-28), Vector3(-24,0,-18), Vector3(-12,0,-2)]
var delegates: Array[Dictionary] = []
var route_clock := 0.0
var arrival_stage := "travelling"
var welcomed := false
var display_label: Label3D

func _ready() -> void:
	name = "RoyalDelegationArrival"
	_build_scene()

func _build_scene() -> void:
	for i in range(DELEGATIONS.size()):
		var group := Node3D.new()
		group.name = "Delegation_%s" % DELEGATIONS[i]["id"]
		add_child(group)
		var body := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.38
		capsule.height = 1.45
		body.mesh = capsule
		body.position.y = 0.82
		var cloth := StandardMaterial3D.new()
		cloth.albedo_color = DELEGATIONS[i]["color"]
		body.material_override = cloth
		group.add_child(body)
		var head := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.24
		sphere.height = 0.48
		head.mesh = sphere
		head.position.y = 1.72
		group.add_child(head)
		var attendant := Node3D.new()
		attendant.position = Vector3(-1.25, 0, 1.0)
		group.add_child(attendant)
		var attendant_body := MeshInstance3D.new()
		attendant_body.mesh = capsule
		attendant_body.scale = Vector3(0.78, 0.9, 0.78)
		attendant_body.position.y = 0.75
		var attendant_mat := StandardMaterial3D.new()
		attendant_mat.albedo_color = DELEGATIONS[(i + 1) % DELEGATIONS.size()]["color"]
		attendant_body.material_override = attendant_mat
		attendant.add_child(attendant_body)
		var cart := MeshInstance3D.new()
		var cart_mesh := BoxMesh.new()
		cart_mesh.size = Vector3(1.8, 0.75, 1.15)
		cart.mesh = cart_mesh
		cart.position = Vector3(1.65, 0.72, 0)
		var cart_mat := StandardMaterial3D.new()
		cart_mat.albedo_color = Color("#765334")
		cart.material_override = cart_mat
		group.add_child(cart)
		for wheel_side in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.42
			wheel_mesh.bottom_radius = 0.42
			wheel_mesh.height = 0.18
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(1.65, 0.35, wheel_side * 0.66)
			wheel.material_override = cart_mat
			group.add_child(wheel)
		var gift := MeshInstance3D.new()
		var gift_mesh := BoxMesh.new()
		gift_mesh.size = Vector3(0.75, 0.58, 0.72)
		gift.mesh = gift_mesh
		gift.position = Vector3(1.65, 1.38, 0)
		var gift_mat := StandardMaterial3D.new()
		gift_mat.albedo_color = Color("#c7a45e")
		gift.material_override = gift_mat
		group.add_child(gift)
		var name_tag := Label3D.new()
		name_tag.text = str(DELEGATIONS[i]["name"])
		name_tag.position = Vector3(0, 2.5, 0)
		name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		name_tag.font_size = 28
		group.add_child(name_tag)
		delegates.append({"root":group,"offset":float(i)*0.12,"data":DELEGATIONS[i]})
	display_label = Label3D.new()
	display_label.text = "ورود هیئت‌های سرزمین‌های همسایه"
	display_label.position = Vector3(-12, 7.0, -2)
	display_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	display_label.font_size = 40
	display_label.modulate = Color("#ffe4a0")
	add_child(display_label)
	_update_arrival(0.0)

func _route_position(progress: float) -> Vector3:
	var scaled := clampf(progress, 0.0, 1.0) * float(ROUTE.size() - 1)
	var segment := mini(int(floor(scaled)), ROUTE.size() - 2)
	return ROUTE[segment].lerp(ROUTE[segment + 1], scaled - float(segment))

func _process(delta: float) -> void:
	if arrival_stage != "travelling":
		return
	route_clock = minf(1.0, route_clock + delta * 0.018)
	_update_arrival(delta)
	if route_clock >= 1.0:
		arrival_stage = "awaiting_welcome"
		display_label.text = "هیئت‌ها در انتظار پذیرش در تالار بارعام هستند"

func _update_arrival(_delta: float) -> void:
	for entry in delegates:
		var root_node: Node3D = entry["root"]
		var progress := clampf(route_clock + float(entry["offset"]), 0.0, 1.0)
		root_node.position = _route_position(progress)
		var next_point := _route_position(minf(1.0, progress + 0.01))
		var direction := next_point - root_node.position
		if direction.length() > 0.01:
			root_node.rotation.y = atan2(direction.x, direction.z)

func welcome() -> Dictionary:
	if welcomed:
		return {"ok":false,"message":"این هیئت‌ها پیش‌تر پذیرفته شده‌اند."}
	if arrival_stage != "awaiting_welcome":
		return {"ok":false,"message":"هیئت‌ها هنوز به تالار نرسیده‌اند."}
	welcomed = true
	arrival_stage = "completed"
	display_label.text = "آیین پذیرش هیئت‌ها انجام شد"
	emit_signal("ceremony_completed", "allied_courts")
	return {"ok":true,"message":"پیشکش‌ها به خزانه سپرده شد و گفت‌وگوهای دربار آغاز شد."}

func restore_state(saved_stage: String, saved_clock: float, saved_welcomed: bool) -> void:
	arrival_stage = saved_stage
	route_clock = clampf(saved_clock, 0.0, 1.0)
	welcomed = saved_welcomed
	if welcomed:
		arrival_stage = "completed"
		display_label.text = "آیین پذیرش هیئت‌ها انجام شد"
	elif arrival_stage == "awaiting_welcome":
		route_clock = 1.0
		display_label.text = "هیئت‌ها در انتظار پذیرش در تالار بارعام هستند"
	_update_arrival(0.0)
