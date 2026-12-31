extends Node3D

const UnitScript = preload("res://scripts/unit.gd")
const ResourceScript = preload("res://scripts/resource_node.gd")
const NPCScript = preload("res://scripts/village_npc.gd")
const AmbientActorScript = preload("res://scripts/ambient_actor.gd")
const DelegationArrivalScript = preload("res://scripts/delegation_arrival.gd")
const MAP_SIZE := 140.0
var camera: Camera3D
var selected_units: Array[CyrusRTSUnit] = []
var units: Array[CyrusRTSUnit] = []
var enemy_units: Array[CyrusRTSUnit] = []
var resources_nodes: Array[CyrusResourceNode] = []
var npcs: Array[CyrusVillageNPC] = []
var ambient_city_actors: Array[Node3D] = []
var ambient_trade_runs := 0
var ambient_harvests := 0
var ambient_patrol_rounds := 0
var ambient_behavior_clock := 0.0
var social_interaction_clock := 0.0
var social_interaction_count := 0
var social_pair_cooldowns: Dictionary = {}
var festival_id := ""
var festival_time_remaining := 0.0
var festival_count := 0
var festival_root: Node3D
var festival_procession: Array[Dictionary] = []
var festival_banner_nodes: Array[MeshInstance3D] = []
var festival_lights: Array[OmniLight3D] = []
var festival_crowd_bodies: Array[MeshInstance3D] = []
var festival_animation_clock := 0.0
var delegation_system: Node3D
var delegation_welcomed := false
var delegation_reward_claimed := false
var eastern_caravan: Node3D
var eastern_caravan_wheels: Array[MeshInstance3D] = []
var eastern_caravan_progress := 0.0
var eastern_caravan_arrived := false
var eastern_caravan_received := false
var eastern_escort_active := false
var eastern_escort_completed := false
var eastern_escort_reward_claimed := false
var eastern_escort_health := 100
var eastern_escort_wave := 1
var eastern_escort_defeated := 0
var eastern_escort_marker: Node3D
const EASTERN_ESCORT_WAVES: Array[int] = [3, 4, 5]
const EASTERN_ESCORT_TOTAL := 12
const EASTERN_CARAVAN_SPEED := 7.5
const FESTIVAL_PROCESSION_ROUTE: Array[Vector3] = [Vector3(-6, 0, 17), Vector3(-3, 0, 10), Vector3(4, 0, 8), Vector3(13, 0, 10), Vector3(21, 0, 17), Vector3(17, 0, 26), Vector3(8, 0, 29), Vector3(-1, 0, 25)]
const FESTIVAL_NAMES: Dictionary = {"nowruz":"نوروز", "mehrgan":"مهرگان", "harvest":"جشن برداشت محصول"}
const FESTIVAL_NOTES: Dictionary = {
	"nowruz":"بازآفرینی بازی؛ پیوند آیین نوروز با دربار هخامنشی در پژوهش‌ها محل بحث است.",
	"mehrgan":"بازآفرینی بازی بر پایهٔ سنت مهرگان؛ جزئیات و شکل آن در روزگار هخامنشی قطعی نیست.",
	"harvest":"جشن فصلی داستانی برای گیم‌پلی؛ بازسازی یک مراسم تاریخی مشخص نیست."
}
var hud_label: Label
var message_label: Label
var camera_speed := 30.0
var zoom := 38.0
var drag_origin := Vector2.ZERO
var drag_active := false
var wood := 180
var stone := 120
var food := 150
var build_mode := ""
var touch_command_mode := ""
var command_mode := "move"
var formation_mode := "line"
var control_groups: Dictionary = {}
var touch_pan := Vector2.ZERO
var campaign_chapter := 0
var mission_step := 0
var wood_gathered := 0
var stone_gathered := 0
var houses_built := 0
var watchposts_built := 0
var units_trained := 0
var talked_to: Dictionary = {}
var markets_built := 0
var granaries_built := 0
var royal_halls_built := 0
var population := 120
var economy_clock := 0.0
var season_index := 0
var season_progress := 0
var weather_index := 0
var current_weather := "clear"
var seasonal_light: DirectionalLight3D
var kingdom_ground_material: StandardMaterial3D
var seasonal_crop_materials: Array[StandardMaterial3D] = []
var seasonal_tree_materials: Array[StandardMaterial3D] = []
var wet_ground_surfaces: Array[MeshInstance3D] = []
var snow_ground_surfaces: Array[MeshInstance3D] = []
var smoke_emitters: Array[GPUParticles3D] = []
var city_lantern_lights: Array[OmniLight3D] = []
var day_clock := 0.5
var day_night_elapsed := 0.0
var animated_river_material: ShaderMaterial
var weather_particles: GPUParticles3D
var weather_process_material: ParticleProcessMaterial
var rain_particle_material: StandardMaterial3D
var snow_particle_material: StandardMaterial3D
var rain_particle_mesh: QuadMesh
var snow_particle_mesh: QuadMesh
const SEASON_NAMES: Array[String] = ["بهار", "تابستان", "پاییز", "زمستان"]
const WEATHER_NAMES: Dictionary = {"clear":"آفتابی", "rain":"بارانی", "storm":"طوفانی", "snow":"برفی", "drought":"خشک"}
const WEATHER_BY_SEASON: Array = [["clear", "rain"], ["clear", "drought"], ["clear", "rain", "storm"], ["clear", "snow"]]
var provinces: Array = [
	{"name": "ماد", "stability": 72, "prosperity": 58},
	{"name": "لیدیه", "stability": 65, "prosperity": 61},
	{"name": "بابل", "stability": 78, "prosperity": 75}
]
var province_panel: PanelContainer
var province_list: VBoxContainer
var diplomacy_panel: PanelContainer
var diplomacy_list: VBoxContainer
var warfare_panel: PanelContainer
var warfare_list: VBoxContainer
var active_campaign_war: Dictionary = {}
var last_war_result := ""
var governance_panel: PanelContainer
var governance_list: VBoxContainer
var treasury := 80
var governance_cycle := 0
var active_empire_event: Dictionary = {}
var empire_event_cooldown := 0
var empire_event_panel: PanelContainer
var empire_event_title: Label
var empire_event_description: Label
var empire_event_choices: HBoxContainer
const EMPIRE_EVENTS: Array[Dictionary] = [
	{"id":"drought", "title":"خشکسالی در دشت‌ها", "description":"کاهش محصول و نگرانی کشاورزان گزارش شده است.", "choice_a":"توزیع آذوقه (۳۰ غذا)", "choice_b":"ذخیرهٔ خزانه"},
	{"id":"trade_boom", "title":"رونق کاروان‌های بازرگانی", "description":"کاروان‌های بیشتری به بازارهای شاهنشاهی رسیده‌اند.", "choice_a":"سرمایه‌گذاری (۲۰ چوب)", "choice_b":"دریافت عوارض"},
	{"id":"migration", "title":"ورود خانواده‌های مهاجر", "description":"خانواده‌هایی برای زندگی و کار به شهرهای قلمرو آمده‌اند.", "choice_a":"پذیرش و پشتیبانی (۲۵ غذا)", "choice_b":"تعویق اسکان"},
	{"id":"festival", "title":"جشن برداشت محصول", "description":"مردم پیشنهاد جشنی برای برداشت امسال داده‌اند.", "choice_a":"برگزاری جشن (۲۰ غذا)", "choice_b":"صرفه‌جویی"}
]
const GOVERNOR_CANDIDATES: Array[String] = ["آرتافرن", "فرَوَرتیش", "مَرتیا", "اَرته‌وَرد", "بَرزین"]
const GOVERNOR_SKILLS: Dictionary = {"آرتافرن": 3, "فرَوَرتیش": 2, "مَرتیا": 1, "اَرته‌وَرد": 2, "بَرزین": 0}
const PROVINCE_POLICIES: Array[String] = ["balanced", "development", "revenue", "relief"]
var diplomacy: Array = [
	{"name": "ماد", "relation": 78, "trade": false, "pact": false, "alliance": false},
	{"name": "لیدیه", "relation": 42, "trade": false, "pact": false, "alliance": false},
	{"name": "بابل", "relation": 55, "trade": false, "pact": false, "alliance": false}
]
var allied_reinforcements_spawned := false
var campaign_button: Button
var player_buildings_root: Node3D
var built_structures: Array[Dictionary] = []
var battle_units: Array[CyrusRTSUnit] = []
var battle_active := false
var battle_defeated := 0
const KINGDOM_BATTLE_WAVES: Array[int] = [4, 5, 6]
const KINGDOM_BATTLE_TOTAL := 15
var battle_wave := 1
var convoy_health := 100
var convoy_active := false
var convoy_marker: Node3D

func _ready() -> void:
	var saved := ConfigFile.new()
	if saved.load("user://cyrus_save.cfg") == OK:
		campaign_chapter = int(saved.get_value("campaign", "chapter", 0))
	_build_world()
	player_buildings_root = Node3D.new()
	player_buildings_root.name = "PlayerBuiltStructures"
	add_child(player_buildings_root)
	_build_camera()
	_build_weather_particles()
	_build_hud()
	_spawn_initial_units()
	_spawn_enemy_patrol()
	_load_game()
	_ensure_governance_data()
	_refresh_governance_panel()
	_apply_seasonal_visuals()
	_update_hud()

func _build_world() -> void:
	if campaign_chapter == 4:
		_build_eastern_frontier_map()
		return
	if campaign_chapter == 1:
		_build_adolescent_map()
		return
	if campaign_chapter == 2:
		_build_youth_map()
		return
	if campaign_chapter >= 3:
		_build_kingdom_map()
		return
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.35
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(MAP_SIZE, MAP_SIZE)
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.43, 0.43, 0.30)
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
	_add_building(Vector3(0, 0, 0), Vector3(7, 3.8, 7), Color(0.63, 0.48, 0.29), "خانهٔ خاندان")
	_add_building(Vector3(-13, 0, -8), Vector3(4, 2.4, 4), Color(0.53, 0.38, 0.25), "انبار")
	_add_building(Vector3(14, 0, 10), Vector3(4, 2.4, 4), Color(0.55, 0.42, 0.27), "کلبه")
	for i in range(75):
		var x := float((i * 37) % 127) - 63.0
		var z := float((i * 61) % 127) - 63.0
		if Vector2(x, z).length() < 15.0 or x < -34.0:
			continue
		_add_tree_decoration(Vector3(x, 0, z))
	_add_river()
	_add_bridge()
	_add_farmland(Vector3(22, 0.06, 30))
	_add_well(Vector3(11, 0, 15))
	_add_building(Vector3(-5, 0, -19), Vector3(5, 2.7, 4.5), Color(0.58, 0.43, 0.28), "بازارچه")
	_add_building(Vector3(15, 0, -19), Vector3(4.5, 3.2, 4.5), Color(0.48, 0.42, 0.31), "تالار شورا")
	_spawn_resource("wood", Vector3(-23, 0, -18), 650)
	_spawn_resource("wood", Vector3(-29, 0, -23), 650)
	_spawn_resource("wood", Vector3(-19, 0, -27), 650)
	_spawn_resource("stone", Vector3(29, 0, -24), 500)
	_spawn_resource("stone", Vector3(34, 0, -19), 500)
	_spawn_resource("food", Vector3(22, 0, 29), 420)
	_spawn_resource("food", Vector3(27, 0, 34), 420)
	_spawn_npc("آرتابان", "کشاورز", Vector3(8, 0, -5), [
		"درود بر تو، جوان. رودخانه زندگی روستای ماست.",
		"اگر مردم آب و زمین امن داشته باشند، روستا آباد می‌شود.",
		"در جنگل غربی چوب فراوان است؛ سنگ را در تپه‌های شرقی می‌یابی."
	])
	_spawn_npc("ماندانا", "بافنده", Vector3(-8, 0, 12), [
		"خانه‌ها به دست مردم ساخته می‌شوند، نه فقط به فرمان بزرگان.",
		"برای روزهای سخت، انبار غله و آذوقه لازم داریم.",
		"مردم از تو انتظار دارند پیش از هر تصمیم، حرفشان را بشنوی."
	])
	_spawn_npc("فرهاد", "نگهبان راه", Vector3(18, 0, -13), [
		"راه شمالی از کنار رود می‌گذرد و در باران گل‌آلود می‌شود.",
		"چند مسافر از آبادی‌های دورتر به اینجا آمده‌اند.",
		"اگر راه‌ها امن باشند، دادوستد روستا رونق می‌گیرد."
	])
	_spawn_npc("وهومن", "سفالگر", Vector3(-16, 0, 7), [
		"برای ساخت ظرف‌های سفالی به آب و خاک مناسب نیاز داریم.",
		"بازارچه وقتی جان می‌گیرد که راه‌ها به روستاهای اطراف وصل باشند."
	])
	_spawn_npc("آذر", "دامدار", Vector3(25, 0, 18), [
		"گله‌ها در دشت جنوبی چرا می‌کنند؛ باید از چراگاه مراقبت کنیم.",
		"آذوقهٔ کافی، آرامش خانواده‌ها را تضمین می‌کند."
	])

func _add_path() -> void:
	var path := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(4.0, 0.04, 112.0)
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
	mesh.size = Vector2(10.0, MAP_SIZE)
	water.mesh = mesh
	water.position = Vector3(-54, 0.035, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.34, 0.43)
	material.roughness = 0.22
	water.material_override = material
	add_child(water)


func _add_bridge() -> void:
	var deck := MeshInstance3D.new()
	var deck_mesh := BoxMesh.new()
	deck_mesh.size = Vector3(15.0, 0.35, 5.0)
	deck.mesh = deck_mesh
	deck.position = Vector3(-54, 0.35, 0)
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.34, 0.23, 0.14)
	deck.material_override = wood_mat
	add_child(deck)
	for i in range(8):
		var plank := MeshInstance3D.new()
		var plank_mesh := BoxMesh.new()
		plank_mesh.size = Vector3(0.16, 0.08, 5.2)
		plank.mesh = plank_mesh
		plank.position = Vector3(-60.5 + float(i) * 1.85, 0.57, 0)
		plank.material_override = wood_mat
		add_child(plank)

func _add_farmland(center: Vector3) -> void:
	var soil := MeshInstance3D.new()
	var patch := PlaneMesh.new()
	patch.size = Vector2(18.0, 14.0)
	soil.mesh = patch
	soil.position = center
	var soil_mat := StandardMaterial3D.new()
	soil_mat.albedo_color = Color(0.38, 0.29, 0.17)
	soil.material_override = soil_mat
	add_child(soil)
	for row in range(7):
		var furrow := MeshInstance3D.new()
		var line := BoxMesh.new()
		line.size = Vector3(0.16, 0.12, 12.5)
		furrow.mesh = line
		furrow.position = center + Vector3(-7.0 + float(row) * 2.3, 0.12, 0)
		var crop := StandardMaterial3D.new()
		crop.albedo_color = Color(0.46, 0.52, 0.23)
		seasonal_crop_materials.append(crop)
		furrow.material_override = crop
		add_child(furrow)


func _build_seasonal_ground_surfaces() -> void:
	var wet_material := StandardMaterial3D.new()
	wet_material.albedo_color = Color(0.19, 0.27, 0.31, 0.46)
	wet_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wet_material.roughness = 0.22
	var snow_material := StandardMaterial3D.new()
	snow_material.albedo_color = Color(0.91, 0.94, 0.98, 0.88)
	snow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	snow_material.roughness = 0.95
	var patch_points: Array[Vector3] = [
		Vector3(-116, 0.075, -88), Vector3(-92, 0.075, -42), Vector3(-76, 0.075, 8),
		Vector3(-104, 0.075, 82), Vector3(-72, 0.075, 96), Vector3(-48, 0.075, -96),
		Vector3(-24, 0.075, -82), Vector3(8, 0.075, -104), Vector3(32, 0.075, -88),
		Vector3(62, 0.075, -92), Vector3(94, 0.075, -74), Vector3(118, 0.075, -48),
		Vector3(96, 0.075, 8), Vector3(88, 0.075, 52), Vector3(116, 0.075, 88),
		Vector3(72, 0.075, 104), Vector3(18, 0.075, 98), Vector3(-18, 0.075, 112),
		Vector3(-58, 0.075, 110), Vector3(-120, 0.075, 24), Vector3(8, 0.075, 62),
		Vector3(-18, 0.075, 42), Vector3(30, 0.075, -60), Vector3(-100, 0.075, -8)
	]
	for i in range(patch_points.size()):
		var wet_patch := MeshInstance3D.new()
		var wet_mesh := PlaneMesh.new()
		wet_mesh.size = Vector2(5.0 + float(i % 4) * 1.8, 3.2 + float(i % 3) * 1.2)
		wet_patch.mesh = wet_mesh
		wet_patch.position = patch_points[i]
		wet_patch.rotation.y = float(i % 5) * 0.31
		wet_patch.material_override = wet_material
		wet_patch.visible = false
		add_child(wet_patch)
		wet_ground_surfaces.append(wet_patch)
		var snow_patch := MeshInstance3D.new()
		var snow_mesh := PlaneMesh.new()
		snow_mesh.size = Vector2(5.5 + float(i % 3) * 1.5, 3.8 + float(i % 4))
		snow_patch.mesh = snow_mesh
		snow_patch.position = patch_points[i] + Vector3(0, 0.012, 0)
		snow_patch.rotation.y = float((i + 2) % 5) * 0.27
		snow_patch.material_override = snow_material
		snow_patch.visible = false
		add_child(snow_patch)
		snow_ground_surfaces.append(snow_patch)

func _add_well(at: Vector3) -> void:
	var base := MeshInstance3D.new()
	var ring := CylinderMesh.new()
	ring.top_radius = 1.25
	ring.bottom_radius = 1.35
	ring.height = 0.8
	base.mesh = ring
	base.position = at + Vector3(0, 0.4, 0)
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.48, 0.43, 0.34)
	base.material_override = stone_mat
	add_child(base)
	var water := MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = 0.92
	disk.bottom_radius = 0.92
	disk.height = 0.08
	water.mesh = disk
	water.position = at + Vector3(0, 0.78, 0)
	var water_mat := StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.13, 0.34, 0.43)
	water.material_override = water_mat
	add_child(water)

func _add_tree_decoration(at: Vector3) -> void:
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
	seasonal_tree_materials.append(leaves)
	crown.material_override = leaves
	add_child(crown)

func _add_building(at: Vector3, size: Vector3, tint: Color, title: String = "ساختمان", target_parent: Node = null) -> void:
	var destination_parent: Node = self if target_parent == null else target_parent
	var house := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	house.mesh = mesh
	house.position = at + Vector3(0, size.y * 0.5, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.9
	house.material_override = material
	destination_parent.add_child(house)
	var roof := MeshInstance3D.new()
	var roof_mesh := PrismMesh.new()
	roof_mesh.size = Vector3(size.x * 1.18, size.y * 0.42, size.z * 1.18)
	roof.mesh = roof_mesh
	roof.position = at + Vector3(0, size.y + size.y * 0.18, 0)
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.32, 0.19, 0.13)
	roof.material_override = roof_mat
	destination_parent.add_child(roof)
	var sign := Label3D.new()
	sign.text = title
	sign.position = at + Vector3(0, size.y + 2.1, 0)
	sign.font_size = 30
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	destination_parent.add_child(sign)

func _add_player_structure(kind: String, at: Vector3, record: bool = true) -> void:
	var size := Vector3(4.8, 2.8, 4.8)
	var tint := Color(0.66, 0.51, 0.32)
	var title := "خانه"
	match kind:
		"barracks":
			size = Vector3(7.0, 3.6, 6.0)
			tint = Color(0.48, 0.35, 0.25)
			title = "سربازخانه"
		"watchpost":
			size = Vector3(5.0, 6.5, 5.0)
			tint = Color(0.58, 0.45, 0.29)
			title = "جایگاه دیده‌بانی"
		"market":
			size = Vector3(9, 5, 8)
			tint = Color("#9b744c")
			title = "بازار"
		"granary":
			size = Vector3(8, 4, 7)
			tint = Color("#8a7047")
			title = "انبار غله"
		"royal_hall":
			size = Vector3(14, 7, 12)
			tint = Color("#b39a69")
			title = "تالار دیوان شاهی"
	_add_building(at, size, tint, title, player_buildings_root)
	if record:
		built_structures.append({"kind": kind, "position": at})

func _restore_player_structures() -> void:
	if player_buildings_root == null:
		return
	for child in player_buildings_root.get_children():
		child.free()
	for structure in built_structures:
		var kind := str(structure.get("kind", "house"))
		var at: Vector3 = structure.get("position", Vector3.ZERO)
		_add_player_structure(kind, at, false)

func _spawn_resource(kind: String, at: Vector3, amount: int) -> void:
	var node := ResourceScript.new() as CyrusResourceNode
	node.resource_type = kind
	node.amount = amount
	add_child(node)
	node.position = at
	resources_nodes.append(node)

func _spawn_npc(person_name: String, job: String, at: Vector3, dialogue: Array[String]) -> void:
	var npc := NPCScript.new() as CyrusVillageNPC
	npc.character_name = person_name
	npc.role = job
	npc.lines = dialogue
	add_child(npc)
	npc.position = at
	npcs.append(npc)

func _build_adolescent_map() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.45
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(190, 160)
	ground.mesh = plane
	var earth := StandardMaterial3D.new()
	earth.albedo_color = Color("#a18a62")
	earth.roughness = 1.0
	ground.material_override = earth
	add_child(ground)
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(190, 0.2, 160)
	collider.shape = shape
	collider.position.y = -0.12
	body.add_child(collider)
	add_child(body)
	_add_building(Vector3(-48, 0, -28), Vector3(12, 5, 10), Color("#8a6948"), "کاروانسرای راه")
	_add_building(Vector3(38, 0, 28), Vector3(10, 4, 9), Color("#806044"), "آبادی شرقی")
	_add_building(Vector3(-4, 0, 2), Vector3(8, 4, 8), Color("#96734e"), "پاسگاه راه")
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color("#c1a477")
	for i in range(3):
		var road := MeshInstance3D.new()
		var road_mesh := BoxMesh.new()
		road_mesh.size = Vector3(5.5, 0.06, 68.0)
		road.mesh = road_mesh
		road.position = Vector3(-45.0 + float(i) * 44.0, 0.04, 0)
		road.rotation.y = -0.42 if i == 1 else 0.16
		road.material_override = road_mat
		add_child(road)
	for i in range(16):
		var ridge := MeshInstance3D.new()
		var rock := SphereMesh.new()
		rock.radius = 1.0
		rock.height = 2.0
		ridge.mesh = rock
		ridge.scale = Vector3(5.0 + float(i % 3), 2.2 + float(i % 2), 3.2)
		ridge.position = Vector3(-82.0 + float(i % 8) * 23.0, 1.0, -66.0 if i < 8 else 66.0)
		var rock_mat := StandardMaterial3D.new()
		rock_mat.albedo_color = Color("#75664f")
		ridge.material_override = rock_mat
		add_child(ridge)
	for i in range(34):
		var x := float((i * 29) % 165) - 82.0
		var z := float((i * 47) % 130) - 65.0
		if abs(x) < 14.0 and abs(z) < 12.0:
			continue
		_add_tree_decoration(Vector3(x, 0, z))
	var stream := MeshInstance3D.new()
	var stream_mesh := PlaneMesh.new()
	stream_mesh.size = Vector2(12, 150)
	stream.mesh = stream_mesh
	stream.position = Vector3(62, 0.035, 0)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("#477b83")
	water.roughness = 0.28
	stream.material_override = water
	add_child(stream)
	var crossing := MeshInstance3D.new()
	var crossing_mesh := BoxMesh.new()
	crossing_mesh.size = Vector3(17, 0.45, 6)
	crossing.mesh = crossing_mesh
	crossing.position = Vector3(62, 0.35, 18)
	crossing.material_override = road_mat
	add_child(crossing)
	_add_farmland(Vector3(36, 0.06, 42))
	_add_well(Vector3(42, 0, 23))
	_spawn_resource("stone", Vector3(-70, 0, -30), 700)
	_spawn_resource("stone", Vector3(-76, 0, -22), 700)
	_spawn_resource("stone", Vector3(3, 0, -48), 700)
	_spawn_resource("wood", Vector3(-28, 0, 42), 500)
	_spawn_resource("wood", Vector3(-34, 0, 48), 500)
	_spawn_resource("food", Vector3(34, 0, 48), 500)
	_spawn_resource("food", Vector3(43, 0, 50), 500)
	_spawn_npc("بَغابوخش", "راهنمای کاروان", Vector3(-42, 0, -16), [
		"این راه، آبادی‌های دوردست را به دشت پیوند می‌دهد.",
		"مسافران از ناامنی مسیر و کمبود آذوقه شکایت دارند."
	])
	_spawn_npc("اَرته‌دخت", "سرپرست آبادی", Vector3(34, 0, 20), [
		"پیش از هر تصمیم، نیاز مردم این آبادی را بشنو.",
		"اگر راه امن و آذوقه فراهم باشد، خانواده‌ها در اینجا می‌مانند."
	])
	_spawn_npc("هَخامنش", "سنگ‌تراش", Vector3(-65, 0, -12), [
		"سنگ مناسب در برآمدگی‌های غربی پیدا می‌شود.",
		"ساختن جایگاه نگهبانی به نیروی آموزش‌دیده نیاز دارد."
	])
	_spawn_npc("ویشتاسپ", "کشاورز", Vector3(42, 0, 40), [
		"باران امسال کم بوده؛ ذخیرهٔ آذوقه را جدی بگیر.",
		"راه میان آبادی و چشمه باید باز بماند."
	])

func _build_youth_map() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-44, -26, 0)
	sun.light_energy = 1.5
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(220, 190)
	ground.mesh = plane
	var earth := StandardMaterial3D.new()
	earth.albedo_color = Color("#887a59")
	ground.material_override = earth
	add_child(ground)
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(220, 0.2, 190)
	collider.shape = shape
	collider.position.y = -0.12
	body.add_child(collider)
	add_child(body)
	for i in range(22):
		var hill := MeshInstance3D.new()
		var mound := SphereMesh.new()
		mound.radius = 1.0
		mound.height = 2.0
		hill.mesh = mound
		hill.scale = Vector3(7.0 + float(i % 4) * 2.0, 2.0 + float(i % 3), 5.0 + float(i % 2) * 2.0)
		hill.position = Vector3(-94.0 + float(i % 11) * 18.0, 1.0, -82.0 if i < 11 else 82.0)
		var rock_mat := StandardMaterial3D.new()
		rock_mat.albedo_color = Color("#6f674f")
		hill.material_override = rock_mat
		add_child(hill)
	var river := MeshInstance3D.new()
	var river_mesh := PlaneMesh.new()
	river_mesh.size = Vector2(15, 174)
	river.mesh = river_mesh
	river.position = Vector3(72, 0.04, 0)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("#3d727b")
	river.material_override = water
	add_child(river)
	_add_building(Vector3(-48, 0, -22), Vector3(13, 5, 11), Color("#806044"), "دژ بلندی")
	_add_building(Vector3(22, 0, 8), Vector3(12, 4, 10), Color("#92704d"), "آبادی نو")
	_add_building(Vector3(-8, 0, 36), Vector3(8, 3.5, 8), Color("#72563e"), "انبار آذوقه")
	var bridge := MeshInstance3D.new()
	var bridge_mesh := BoxMesh.new()
	bridge_mesh.size = Vector3(19, 0.5, 7)
	bridge.mesh = bridge_mesh
	bridge.position = Vector3(72, 0.4, 28)
	var timber := StandardMaterial3D.new()
	timber.albedo_color = Color("#60452d")
	bridge.material_override = timber
	add_child(bridge)
	for i in range(48):
		var x := float((i * 31) % 194) - 97.0
		var z := float((i * 53) % 164) - 82.0
		if abs(x - 72.0) < 12.0 or (abs(x) < 18.0 and abs(z) < 18.0):
			continue
		_add_tree_decoration(Vector3(x, 0, z))
	_add_farmland(Vector3(28, 0.06, 48))
	_add_well(Vector3(31, 0, 22))
	_spawn_resource("wood", Vector3(-76, 0, 24), 650)
	_spawn_resource("wood", Vector3(-82, 0, 32), 650)
	_spawn_resource("wood", Vector3(-68, 0, 39), 650)
	_spawn_resource("stone", Vector3(-45, 0, -54), 650)
	_spawn_resource("stone", Vector3(-38, 0, -60), 650)
	_spawn_resource("food", Vector3(34, 0, 57), 500)
	_spawn_resource("food", Vector3(43, 0, 60), 500)
	_spawn_npc("آریارمنه", "دیده‌بان دژ", Vector3(-39, 0, -10), ["از فراز این بلندی، راه‌های دوردست دیده می‌شوند.", "برای آرامش آبادی‌ها باید راه و انبار آذوقه را سامان دهیم."])
	_spawn_npc("سپاکو", "بزرگ آبادی", Vector3(26, 0, 15), ["مردم از تو آبادانی می‌خواهند؛ نه فقط وعده‌های بزرگ.", "اگر چوب و نیروی کار فراهم شود، می‌توانیم جایگاه دیده‌بانی بسازیم."])
	_spawn_npc("مِهران", "کاروان‌سالار", Vector3(3, 0, -30), ["کاروان‌ها از چند آبادی می‌گذرند و خبرهای تازه می‌آورند.", "راه امن، بازار پررونق و انبار پُر، به هم وابسته‌اند."])


# Chapter five: an artistic eastern frontier route inspired by Parthia and Hyrcania.
# The exact sequence and borders of Cyrus's eastern expansion remain historically uncertain.
func _build_eastern_frontier_map() -> void:
	var map_root := Node3D.new()
	map_root.name = "ChapterFiveEasternFrontier"
	add_child(map_root)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, -31, 0)
	sun.light_energy = 1.5
	seasonal_light = sun
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(250, 210)
	ground.mesh = plane
	var earth := StandardMaterial3D.new()
	earth.albedo_color = Color("#a18b68")
	earth.roughness = 1.0
	ground.material_override = earth
	kingdom_ground_material = earth
	add_child(ground)
	var floor_body := StaticBody3D.new()
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(250, 0.2, 210)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.12
	floor_body.add_child(floor_collision)
	add_child(floor_body)

	# A broad river and a guarded crossing divide the route.
	var river := MeshInstance3D.new()
	var river_mesh := PlaneMesh.new()
	river_mesh.size = Vector2(17, 190)
	river.mesh = river_mesh
	river.position = Vector3(38, 0.035, 0)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("#3d7882")
	water.roughness = 0.24
	river.material_override = water
	add_child(river)
	var bridge := MeshInstance3D.new()
	var bridge_mesh := BoxMesh.new()
	bridge_mesh.size = Vector3(23, 0.7, 8)
	bridge.mesh = bridge_mesh
	bridge.position = Vector3(38, 0.42, -16)
	var bridge_mat := StandardMaterial3D.new()
	bridge_mat.albedo_color = Color("#62472f")
	bridge.material_override = bridge_mat
	add_child(bridge)

	# Distant rocky ridges frame the eastern caravan valley.
	for i in range(18):
		var ridge := MeshInstance3D.new()
		var mound := SphereMesh.new()
		mound.radius = 1.0
		mound.height = 2.0
		ridge.mesh = mound
		ridge.scale = Vector3(8.0 + float(i % 3) * 2.0, 2.0 + float(i % 4), 6.0)
		ridge.position = Vector3(-108.0 + float(i % 9) * 25.0, 1.0, -91.0 if i < 9 else 91.0)
		var rock := StandardMaterial3D.new()
		rock.albedo_color = Color("#756b56")
		ridge.material_override = rock
		add_child(ridge)

	# Caravan road, a small settlement, a watch post and a waystation.
	var road := MeshInstance3D.new()
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(180, 0.08, 5.5)
	road.mesh = road_mesh
	road.position = Vector3(-2, 0.06, -16)
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color("#c2a77a")
	road.material_override = road_mat
	add_child(road)
	_add_building(Vector3(-62, 0, -28), Vector3(15, 6, 13), Color("#806044"), "پایگاه راه")
	_add_building(Vector3(-18, 0, 22), Vector3(13, 4, 10), Color("#92704d"), "آبادی گذرگاه")
	_add_building(Vector3(65, 0, -30), Vector3(12, 5, 11), Color("#73583d"), "برج دیده‌بانی")
	_add_building(Vector3(83, 0, 34), Vector3(15, 4, 12), Color("#8a6a49"), "کاروان‌سرای شرقی")
	_add_well(Vector3(-12, 0, 39))
	_add_farmland(Vector3(-38, 0.06, 52))
	_add_farmland(Vector3(-58, 0.06, 48))

	for i in range(54):
		var x := float((i * 37) % 226) - 113.0
		var z := float((i * 59) % 188) - 94.0
		if abs(x - 38.0) < 13.0 or (abs(z + 16.0) < 7.0 and abs(x) < 95.0):
			continue
		if abs(x + 62.0) < 18.0 and abs(z + 28.0) < 17.0:
			continue
		_add_tree_decoration(Vector3(x, 0, z))

	_spawn_resource("wood", Vector3(-94, 0, 22), 700)
	_spawn_resource("wood", Vector3(-88, 0, 34), 700)
	_spawn_resource("wood", Vector3(-78, 0, 42), 700)
	_spawn_resource("wood", Vector3(-70, 0, 29), 700)
	_spawn_resource("stone", Vector3(93, 0, -68), 700)
	_spawn_resource("stone", Vector3(101, 0, -58), 700)
	_spawn_resource("stone", Vector3(88, 0, -78), 700)
	_spawn_resource("food", Vector3(-43, 0, 65), 600)
	_spawn_resource("food", Vector3(-32, 0, 68), 600)

	_spawn_npc("وَرزین", "راهنمای راه‌های شرقی", Vector3(-48, 0, -10), ["راه از اینجا به دشت‌های دور می‌رسد؛ آب و آذوقه باید پیش از حرکت آماده باشد.", "کاروان‌ها از گذرگاه می‌گذرند؛ نگهبانی و شناخت راه، امنیت سفر را بیشتر می‌کند."])
	_spawn_npc("آرتا", "بزرگ آبادی", Vector3(-7, 0, 15), ["مردم آبادی به چاه، انبار و راهی امن نیاز دارند.", "اگر کاروان‌سرا و دیده‌بانی آباد شوند، دادوستد رونق می‌گیرد."])
	_spawn_npc("مِهرک", "کاروان‌سالار", Vector3(76, 0, 22), ["از سرزمین‌های دور خبرهایی می‌رسد؛ اما راه و زمان سفر همیشه یکسان نیست.", "پیش از گسترش راه‌ها، باید گذرگاه و نگهبانان را آماده کنیم."])
	_spawn_npc("دادویه", "نگهبان گذرگاه", Vector3(49, 0, 36), ["این رود راه کاروان‌ها را دشوار می‌کند؛ پل باید امن و استوار بماند.", "دیده‌بانی در بلندی، رفت‌وآمد را بهتر زیر نظر می‌گیرد."])

	var marker := Label3D.new()
	marker.name = "EasternFrontierRegionLabel"
	marker.text = "راه‌های شرقی | بازآفرینی جغرافیایی"
	marker.position = Vector3(-5, 8, -76)
	marker.font_size = 48
	marker.modulate = Color("#f2dfb8")
	add_child(marker)
	_create_eastern_caravan()

func _create_eastern_caravan() -> void:
	eastern_caravan = Node3D.new()
	eastern_caravan.name = "EasternTradeCaravan"
	add_child(eastern_caravan)
	var wagon := MeshInstance3D.new()
	var wagon_mesh := BoxMesh.new()
	wagon_mesh.size = Vector3(3.2, 0.7, 2.0)
	wagon.mesh = wagon_mesh
	wagon.position = Vector3(0, 1.15, 0)
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color("#68462d")
	wood_mat.roughness = 0.9
	wagon.material_override = wood_mat
	eastern_caravan.add_child(wagon)
	for crate_index in range(3):
		var crate := MeshInstance3D.new()
		var crate_mesh := BoxMesh.new()
		crate_mesh.size = Vector3(0.8, 0.8, 0.75)
		crate.mesh = crate_mesh
		crate.position = Vector3(-0.75 + float(crate_index) * 0.8, 1.85, 0)
		var cargo_mat := StandardMaterial3D.new()
		cargo_mat.albedo_color = Color("#b18a50") if crate_index != 1 else Color("#8c6842")
		crate.material_override = cargo_mat
		eastern_caravan.add_child(crate)
	eastern_caravan_wheels.clear()
	for side in [-1.0, 1.0]:
		var wheel := MeshInstance3D.new()
		var wheel_mesh := CylinderMesh.new()
		wheel_mesh.top_radius = 0.58
		wheel_mesh.bottom_radius = 0.58
		wheel_mesh.height = 0.22
		wheel.mesh = wheel_mesh
		wheel.rotation_degrees.x = 90
		wheel.position = Vector3(0, 0.62, side * 1.05)
		var wheel_mat := StandardMaterial3D.new()
		wheel_mat.albedo_color = Color("#493626")
		wheel.material_override = wheel_mat
		eastern_caravan.add_child(wheel)
		eastern_caravan_wheels.append(wheel)
	var front_beam := MeshInstance3D.new()
	var beam_mesh := BoxMesh.new()
	beam_mesh.size = Vector3(1.7, 0.22, 0.25)
	front_beam.mesh = beam_mesh
	front_beam.position = Vector3(1.9, 0.72, 0)
	front_beam.material_override = wood_mat
	eastern_caravan.add_child(front_beam)
	eastern_caravan_progress = clampf(eastern_caravan_progress, 0.0, 1.0)
	eastern_caravan.position = Vector3(lerpf(-101.0, 99.0, eastern_caravan_progress), 0, -16)
	eastern_caravan.visible = not eastern_caravan_received

func _update_eastern_caravan(delta: float) -> void:
	if eastern_caravan == null or not is_instance_valid(eastern_caravan) or eastern_caravan_arrived or eastern_caravan_received:
		return
	if mission_step < 3:
		return
	eastern_caravan_progress = minf(1.0, eastern_caravan_progress + (EASTERN_CARAVAN_SPEED * delta / 200.0))
	eastern_caravan.position.x = lerpf(-101.0, 99.0, eastern_caravan_progress)
	for wheel in eastern_caravan_wheels:
		if is_instance_valid(wheel):
			wheel.rotate(Vector3.BACK, delta * 4.0)
	if eastern_caravan_progress >= 1.0:
		eastern_caravan_arrived = true
		message_label.text = "کاروان نخست از گذرگاه گذشت و به کاروان‌سرای شرقی رسید. برای استقبال و دریافت محموله، کلید C را بزن."
		_save_game(false)
		_update_hud()

func _receive_eastern_caravan() -> void:
	if campaign_chapter != 4:
		message_label.text = "استقبال از کاروان‌های شرقی در این فصل فعال نیست."
		return
	if not eastern_caravan_arrived:
		message_label.text = "کاروان هنوز به کاروان‌سرا نرسیده است."
		return
	if eastern_caravan_received:
		message_label.text = "محمولهٔ این کاروان پیش‌تر تحویل گرفته شده است."
		return
	eastern_caravan_received = true
	wood += 30
	food += 45
	treasury += 15
	if eastern_caravan != null and is_instance_valid(eastern_caravan):
		eastern_caravan.visible = false
	message_label.text = "کاروان پذیرفته شد؛ ۳۰ چوب، ۴۵ آذوقه و ۱۵ واحد به خزانه افزوده شد."
	_save_game(false)
	_update_hud()

# Kingdom chapter map, city economy and province council are covered by headless smoke tests.
func _build_kingdom_map() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_energy = 1.55
	seasonal_light = sun
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(270, 230)
	ground.mesh = plane
	var earth := StandardMaterial3D.new()
	earth.albedo_color = Color("#9b8968")
	kingdom_ground_material = earth
	ground.material_override = earth
	add_child(ground)
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(270, 0.2, 230)
	collider.shape = shape
	collider.position.y = -0.12
	body.add_child(collider)
	add_child(body)
	_add_building(Vector3(-12, 0, -8), Vector3(22, 8, 18), Color("#a58a5d"), "کاخ و تالار بارعام")
	_add_building(Vector3(38, 0, -28), Vector3(18, 5, 14), Color("#98734d"), "بازار بزرگ")
	_add_building(Vector3(42, 0, 24), Vector3(16, 5, 13), Color("#806044"), "انبار غله")
	_add_building(Vector3(-62, 0, 36), Vector3(14, 5, 12), Color("#8b704e"), "کارگاه سنگ‌تراشان")
	_add_building(Vector3(-66, 0, -42), Vector3(13, 5, 11), Color("#8a6748"), "دروازهٔ غربی")
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color("#c5ad80")
	for spec in [[Vector3(0, 0.04, 0), Vector3(190, 0.08, 7)], [Vector3(0, 0.04, 48), Vector3(180, 0.08, 6)], [Vector3(0, 0.04, -54), Vector3(180, 0.08, 6)], [Vector3(-82, 0.04, 0), Vector3(6, 0.08, 150)], [Vector3(74, 0.04, 0), Vector3(6, 0.08, 150)]]:
		var road := MeshInstance3D.new()
		var road_mesh := BoxMesh.new()
		road_mesh.size = spec[1]
		road.mesh = road_mesh
		road.position = spec[0]
		road.material_override = road_mat
		add_child(road)
	var river := MeshInstance3D.new()
	var river_mesh := PlaneMesh.new()
	river_mesh.size = Vector2(18, 210)
	river.mesh = river_mesh
	river.position = Vector3(112, 0.035, 0)
	var water := StandardMaterial3D.new()
	water.albedo_color = Color("#477c86")
	animated_river_material = ShaderMaterial.new()
	var river_shader := Shader.new()
	river_shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 water_tint : source_color = vec4(0.20, 0.43, 0.51, 1.0);
void fragment() {
	float wave_a = sin(UV.x * 36.0 + TIME * 1.4) * 0.035;
	float wave_b = sin(UV.y * 52.0 - TIME * 0.9) * 0.025;
	float shimmer = 0.94 + wave_a + wave_b;
	ALBEDO = water_tint.rgb * shimmer;
	ROUGHNESS = 0.2;
	METALLIC = 0.12;
}
"""
	animated_river_material.shader = river_shader
	river.material_override = animated_river_material
	add_child(river)
	var bridge := MeshInstance3D.new()
	var bridge_mesh := BoxMesh.new()
	bridge_mesh.size = Vector3(22, 0.55, 8)
	bridge.mesh = bridge_mesh
	bridge.position = Vector3(112, 0.45, 28)
	bridge.material_override = road_mat
	add_child(bridge)
	for i in range(90):
		var x := float((i * 43) % 250) - 125.0
		var z := float((i * 67) % 210) - 105.0
		if (abs(x) < 52.0 and abs(z) < 42.0) or abs(x - 112.0) < 14.0:
			continue
		_add_tree_decoration(Vector3(x, 0, z))
	_add_farmland(Vector3(48, 0.06, 72))
	_add_farmland(Vector3(-42, 0.06, 74))
	_add_building(Vector3(46, 0, 56), Vector3(9, 4.2, 7), Color("#98764f"), "سرپناه کشاورزان شرقی")
	_add_building(Vector3(-44, 0, 56), Vector3(9, 4.2, 7), Color("#98764f"), "سرپناه کشاورزان غربی")
	_build_seasonal_ground_surfaces()
	_add_well(Vector3(22, 0, 18))
	_spawn_resource("stone", Vector3(-92, 0, -72), 900)
	_spawn_resource("stone", Vector3(-100, 0, -64), 900)
	_spawn_resource("stone", Vector3(-88, 0, -58), 900)
	_spawn_resource("wood", Vector3(-112, 0, 62), 800)
	_spawn_resource("wood", Vector3(-118, 0, 70), 800)
	_spawn_resource("food", Vector3(58, 0, 84), 700)
	_spawn_resource("food", Vector3(68, 0, 88), 700)
	_spawn_npc("آرتافرن", "سرپرست بازار", Vector3(44, 0, -10), ["بازار با دادوستد زنده می‌ماند؛ راه‌های امن و انبارهای پُر به رونق آن کمک می‌کنند.", "اگر جایگاه بازار را گسترش دهی، بازرگانان بیشتری به شهر می‌آیند."])
	_spawn_npc("فرَوَرتیش", "دبیر دیوان", Vector3(-26, 0, -18), ["هر فرمان باید روشن و ثبت‌شده باشد؛ ادارهٔ سرزمین تنها با سپاه ممکن نیست.", "برای سامان قلمرو، تالار دیوان و راه‌های ارتباطی لازم است."])
	_spawn_npc("مَرتیا", "کشاورز دشت", Vector3(50, 0, 62), ["محصول دشت به آب و انبار مناسب وابسته است.", "انبار غله در سال کم‌باران به مردم کمک می‌کند."])
	_spawn_npc("اَرته‌وَرد", "سنگ‌تراش", Vector3(-76, 0, -30), ["ساختمان‌های بزرگ به سنگ و نیروی ماهر نیاز دارند.", "سنگ مرغوب را در برآمدگی‌های شمال غربی پیدا می‌کنی."])
	_spawn_npc("بَرزین", "نمایندهٔ آبادی‌ها", Vector3(-56, 0, 52), ["آبادی‌های دورتر می‌خواهند صدایشان در مرکز شنیده شود.", "راه، بازار، انبار و گفت‌وگو پایه‌های پایداری یک سرزمین‌اند."])
	_assign_kingdom_npc_routes()
	_spawn_city_ambient_life()
	_build_kingdom_ambience()
	delegation_system = DelegationArrivalScript.new()
	add_child(delegation_system)
	delegation_system.ceremony_completed.connect(_on_delegation_ceremony_completed)

func _assign_kingdom_npc_routes() -> void:
	var routes: Array[Array] = [
		[Vector3(44, 0, -10), Vector3(31, 0, -8), Vector3(24, 0, 5), Vector3(40, 0, 12)],
		[Vector3(-26, 0, -18), Vector3(-12, 0, -20), Vector3(-4, 0, -8), Vector3(-18, 0, 2)],
		[Vector3(50, 0, 62), Vector3(48, 0, 70), Vector3(58, 0, 78), Vector3(65, 0, 68)],
		[Vector3(-76, 0, -30), Vector3(-64, 0, -20), Vector3(-58, 0, -32), Vector3(-70, 0, -42)],
		[Vector3(-56, 0, 52), Vector3(-40, 0, 48), Vector3(-32, 0, 36), Vector3(-48, 0, 28)]
	]
	for i in range(mini(npcs.size(), routes.size())):
		npcs[i].set_daily_route(routes[i], 1.7 if i == 2 else 2.1)

func _spawn_city_ambient_life() -> void:
	# Two small caravans circulate along the main trade roads.
	_spawn_ambient_actor("caravan", Vector3(-94, 0, -54), [
		Vector3(-94, 0, -54), Vector3(-42, 0, -54), Vector3(18, 0, -54), Vector3(80, 0, -54), Vector3(80, 0, -46), Vector3(18, 0, -46), Vector3(-42, 0, -46), Vector3(-94, 0, -46)
	], 3.2)
	_spawn_ambient_actor("caravan", Vector3(82, 0, 48), [
		Vector3(82, 0, 48), Vector3(36, 0, 48), Vector3(-30, 0, 48), Vector3(-76, 0, 48), Vector3(-76, 0, 54), Vector3(-30, 0, 54), Vector3(36, 0, 54), Vector3(82, 0, 54)
	], 2.6)
	# Farmers walk short loops around the cultivated plots.
	_spawn_ambient_actor("farmer", Vector3(42, 0, 72), [
		Vector3(42, 0, 72), Vector3(52, 0, 76), Vector3(61, 0, 70), Vector3(52, 0, 64)
	], 1.35)
	_spawn_ambient_actor("farmer", Vector3(-48, 0, 72), [
		Vector3(-48, 0, 72), Vector3(-36, 0, 76), Vector3(-30, 0, 68), Vector3(-42, 0, 64)
	], 1.25)
	# Three city guards patrol the gates and main squares.
	_spawn_ambient_actor("guard", Vector3(-72, 0, -48), [
		Vector3(-72, 0, -48), Vector3(-72, 0, -18), Vector3(-56, 0, -18), Vector3(-56, 0, -48)
	], 2.25)
	_spawn_ambient_actor("guard", Vector3(76, 0, -24), [
		Vector3(76, 0, -24), Vector3(76, 0, 12), Vector3(58, 0, 12), Vector3(58, 0, -24)
	], 2.15)
	_spawn_ambient_actor("guard", Vector3(4, 0, 40), [
		Vector3(4, 0, 40), Vector3(4, 0, 18), Vector3(-24, 0, 18), Vector3(-24, 0, 40)
	], 2.0)

func _spawn_ambient_actor(kind: String, start: Vector3, route: Array[Vector3], speed: float) -> void:
	var actor := AmbientActorScript.new() as CyrusAmbientCityActor
	actor.actor_kind = kind
	actor.route_points = route
	actor.move_speed = speed
	actor.position = start
	actor.work_completed.connect(_on_ambient_work_completed)
	actor.behavior_changed.connect(_on_ambient_behavior_changed)
	add_child(actor)
	ambient_city_actors.append(actor)

func _build_city_festival_visuals() -> void:
	_clear_city_festival_visuals()
	if campaign_chapter < 3 or festival_id.is_empty():
		return
	festival_root = Node3D.new()
	festival_root.name = "CityFestival_%s" % festival_id
	add_child(festival_root)
	var platform := CylinderMesh.new()
	platform.top_radius = 4.8
	platform.bottom_radius = 4.8
	platform.height = 0.28
	_festival_add_mesh(platform, Vector3(8, 0.16, 18), Color("#b99a65"))
	var pole_positions: Array[Vector3] = [Vector3(-10, 0, 7), Vector3(26, 0, 7), Vector3(-10, 0, 29), Vector3(26, 0, 29)]
	var banner_colors: Array[Color] = [Color("#a94e32"), Color("#d2ad55"), Color("#356d62"), Color("#a94e32")]
	for i in range(pole_positions.size()):
		var pole := CylinderMesh.new()
		pole.top_radius = 0.07
		pole.bottom_radius = 0.1
		pole.height = 4.2
		_festival_add_mesh(pole, pole_positions[i] + Vector3(0, 2.1, 0), Color("#71502f"))
		var banner := BoxMesh.new()
		banner.size = Vector3(1.55, 1.05, 0.12)
		var banner_instance := _festival_add_mesh(banner, pole_positions[i] + Vector3(0.82, 3.25, 0), banner_colors[i])
		festival_banner_nodes.append(banner_instance)
	for stand_position in [Vector3(0, 0.7, 12), Vector3(16, 0.7, 12), Vector3(0, 0.7, 25)]:
		var stand := BoxMesh.new()
		stand.size = Vector3(3.2, 1.35, 1.8)
		_festival_add_mesh(stand, stand_position, Color("#815b3c"))
		var canopy := BoxMesh.new()
		canopy.size = Vector3(3.6, 0.22, 2.1)
		_festival_add_mesh(canopy, stand_position + Vector3(0, 0.86, 0), Color("#b88c4e"))
	for lamp_position in [Vector3(-4, 2.5, 10), Vector3(20, 2.5, 10), Vector3(-4, 2.5, 27), Vector3(20, 2.5, 27)]:
		var lamp := OmniLight3D.new()
		lamp.position = lamp_position
		lamp.light_color = Color("#ffd58a")
		lamp.light_energy = 0.75
		lamp.omni_range = 8.0
		lamp.shadow_enabled = false
		festival_root.add_child(lamp)
		festival_lights.append(lamp)
	var crowd_positions: Array[Vector3] = [Vector3(-3, 0, 5), Vector3(4, 0, 4), Vector3(12, 0, 4), Vector3(20, 0, 5), Vector3(-3, 0, 31), Vector3(5, 0, 32), Vector3(14, 0, 32), Vector3(22, 0, 30)]
	var robe_colors: Array[Color] = [Color("#6e8a75"), Color("#9b6845"), Color("#647b91"), Color("#aa8a4f")]
	for i in range(crowd_positions.size()):
		_festival_add_person(crowd_positions[i], robe_colors[i % robe_colors.size()], float(i) * 0.48)
	_build_festival_procession(robe_colors)
	var title := Label3D.new()
	title.text = str(FESTIVAL_NAMES.get(festival_id, "جشن شهر"))
	title.position = Vector3(8, 6.2, 18)
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	title.font_size = 46
	title.outline_size = 9
	title.modulate = Color("#ffe5a5")
	title.pixel_size = 0.012
	festival_root.add_child(title)

func _festival_add_mesh(mesh: Mesh, at: Vector3, tint: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	instance.material_override = material
	festival_root.add_child(instance)
	return instance

func _festival_add_person(at: Vector3, robe_color: Color, turn: float) -> void:
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.34
	body_mesh.height = 1.35
	var body := _festival_add_mesh(body_mesh, at + Vector3(0, 0.78, 0), robe_color)
	body.rotation.y = turn
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	var head := _festival_add_mesh(head_mesh, at + Vector3(0, 1.62, 0), Color("#bd8c68"))
	festival_crowd_bodies.append(body)

func _build_festival_procession(robe_colors: Array[Color]) -> void:
	festival_procession.clear()
	for i in range(6):
		var person := Node3D.new()
		person.name = "FestivalProcession_%02d" % (i + 1)
		festival_root.add_child(person)
		var body_mesh := CapsuleMesh.new()
		body_mesh.radius = 0.31
		body_mesh.height = 1.3
		var body := MeshInstance3D.new()
		body.mesh = body_mesh
		body.position.y = 0.76
		var body_material := StandardMaterial3D.new()
		body_material.albedo_color = robe_colors[(i + 1) % robe_colors.size()]
		body.material_override = body_material
		person.add_child(body)
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.23
		head_mesh.height = 0.46
		var head := MeshInstance3D.new()
		head.mesh = head_mesh
		head.position.y = 1.58
		var head_material := StandardMaterial3D.new()
		head_material.albedo_color = Color("#bd8c68")
		head.material_override = head_material
		person.add_child(head)
		if i == 1 or i == 4:
			var instrument := MeshInstance3D.new()
			var instrument_mesh := CylinderMesh.new()
			instrument_mesh.top_radius = 0.24
			instrument_mesh.bottom_radius = 0.24
			instrument_mesh.height = 0.18
			instrument.mesh = instrument_mesh
			instrument.position = Vector3(0.42, 1.0, 0.18)
			instrument.rotation_degrees.z = 90
			var instrument_material := StandardMaterial3D.new()
			instrument_material.albedo_color = Color("#b78a4b")
			instrument.material_override = instrument_material
			person.add_child(instrument)
		festival_procession.append({"root":person, "body":body, "offset":float(i) / 6.0})
	_update_festival_animations(0.0)

func _festival_route_position(progress: float) -> Vector3:
	var wrapped := fposmod(progress, 1.0)
	var scaled := wrapped * FESTIVAL_PROCESSION_ROUTE.size()
	var segment := int(floor(scaled))
	var blend := scaled - float(segment)
	var start := FESTIVAL_PROCESSION_ROUTE[segment]
	var finish := FESTIVAL_PROCESSION_ROUTE[(segment + 1) % FESTIVAL_PROCESSION_ROUTE.size()]
	return start.lerp(finish, blend)

func _update_festival_animations(delta: float) -> void:
	if festival_root == null or not is_instance_valid(festival_root):
		return
	festival_animation_clock += delta
	for i in range(festival_procession.size()):
		var entry: Dictionary = festival_procession[i]
		var person: Node3D = entry["root"]
		var progress := fposmod(festival_animation_clock * 0.018 + float(entry["offset"]), 1.0)
		var position := _festival_route_position(progress)
		var next_position := _festival_route_position(progress + 0.003)
		person.position = position
		var direction := next_position - position
		person.rotation.y = atan2(direction.x, direction.z)
		var body: MeshInstance3D = entry["body"]
		body.position.y = 0.76 + sin(festival_animation_clock * 7.0 + float(i)) * 0.055
	for i in range(festival_banner_nodes.size()):
		var banner := festival_banner_nodes[i]
		if is_instance_valid(banner):
			banner.rotation.z = sin(festival_animation_clock * 1.7 + float(i) * 0.8) * 0.045
	for i in range(festival_lights.size()):
		var lamp := festival_lights[i]
		if is_instance_valid(lamp):
			lamp.light_energy = 0.62 + (0.13 * sin(festival_animation_clock * 2.2 + float(i)))
	for i in range(festival_crowd_bodies.size()):
		var body := festival_crowd_bodies[i]
		if is_instance_valid(body):
			body.rotation.z = sin(festival_animation_clock * 1.5 + float(i) * 0.65) * 0.035

func _clear_city_festival_visuals() -> void:
	if festival_root != null and is_instance_valid(festival_root):
		festival_root.queue_free()
	festival_root = null
	festival_procession.clear()
	festival_banner_nodes.clear()
	festival_lights.clear()
	festival_crowd_bodies.clear()
	festival_animation_clock = 0.0

func _start_city_festival(kind: String, duration: float = 48.0) -> void:
	if not FESTIVAL_NAMES.has(kind) or campaign_chapter < 3:
		return
	_clear_city_festival_visuals()
	festival_id = kind
	festival_time_remaining = maxf(0.0, duration)
	festival_count += 1
	_build_city_festival_visuals()
	if message_label != null:
		message_label.text = "%s در میدان شهر برپا شد. %s" % [FESTIVAL_NAMES[kind], FESTIVAL_NOTES.get(kind, "")]
	_update_hud()

func _restore_city_festival_visuals() -> void:
	if campaign_chapter >= 3 and not festival_id.is_empty() and festival_time_remaining > 0.0:
		_build_city_festival_visuals()

func _end_city_festival() -> void:
	_clear_city_festival_visuals()
	festival_id = ""
	festival_time_remaining = 0.0
	if message_label != null:
		message_label.text = "گردهمایی میدان شهر به پایان رسید؛ زندگی روزمره ادامه دارد."
	_update_hud()
	_save_game(false)

func _city_social_lines(actor_kind: String, npc_role: String) -> Array[String]:
	var public_concern := false
	for province in provinces:
		if int(province.get("satisfaction", 60)) < 45 or int(province.get("unrest", 0)) > 55:
			public_concern = true
			break
	if food < 30:
		return ["آذوقه کم شده؛ امیدواریم انبارها و رساندن خوراک به مردم در اولویت باشد.", "مردم دربارهٔ ذخیرهٔ آذوقه و گذراندن روزهای آینده گفت‌وگو می‌کنند."]
	if public_concern:
		return ["مردم از تصمیم‌های اخیر نگرانی دارند؛ کاش دادخواست آبادی‌ها زودتر شنیده شود.", "اگر صدای مردم در دیوان شنیده شود، آرامش شهر بیشتر خواهد شد."]
	if not festival_id.is_empty():
		return ["میدان شهر آراسته شده؛ امروز مردم از جشن %s سخن می‌گویند." % FESTIVAL_NAMES.get(festival_id, "شهر"), "کاروان‌ها و خانواده‌ها برای دیدار و شادی به میدان آمده‌اند."]
	if actor_kind == "caravan":
		if npc_role == "سرپرست بازار" and treasury < 30:
			return ["خزانهٔ بازار سبک شده؛ شاید وقت سرمایه‌گذاری در راه‌های بازرگانی باشد.", "بار تازه‌ای آورده‌ایم؛ امیدواریم دادوستد به سود مردم باشد."]
		return ["راه بازرگانی امروز آرام است؛ بازار به رونق افتاده.", "بار تازه‌ای آورده‌ایم؛ امیدواریم دادوستد به سود مردم باشد."]
	if actor_kind == "farmer":
		if current_weather in ["rain", "storm", "snow"]:
			return ["امیدوارم باران به کشتزارها سود برساند و راه‌ها هموار بماند.", "برای برداشت خوب، هم به آب نیاز داریم و هم به انبار امن."]
		return ["اگر انبارها به‌موقع پر شوند، زمستان آسوده‌تری خواهیم داشت.", "محصول امسال را با همسایه‌ها تقسیم می‌کنیم؛ شهر با همکاری آباد می‌شود."]
	return ["راه‌های شهر را زیر نظر داریم تا مردم با آسودگی رفت‌وآمد کنند.", "آرامش بازار و آبادی‌ها برای همهٔ ما اهمیت دارد."]

func _try_city_social_interaction() -> void:
	if npcs.is_empty() or ambient_city_actors.is_empty():
		return
	var now := Time.get_ticks_msec()
	for actor in ambient_city_actors:
		if not is_instance_valid(actor):
			continue
		var nearest_npc: CyrusVillageNPC = null
		var nearest_distance := 9.0
		for npc in npcs:
			if not is_instance_valid(npc):
				continue
			var distance := Vector2(actor.global_position.x - npc.global_position.x, actor.global_position.z - npc.global_position.z).length()
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_npc = npc
		if nearest_npc == null:
			continue
		var pair_key := "%d:%d" % [actor.get_instance_id(), nearest_npc.get_instance_id()]
		if int(social_pair_cooldowns.get(pair_key, 0)) > now:
			continue
		var actor_kind := str(actor.get("actor_kind"))
		var lines := _city_social_lines(actor_kind, nearest_npc.role)
		var line_index := posmod(social_interaction_count, lines.size())
		var citizen_line: String = lines[line_index]
		var reply := "سپاس؛ گفت‌وگو و همکاری، شهر را استوارتر می‌کند."
		if nearest_npc.role == "سرپرست بازار":
			reply = "بازار با راه امن و دادوستد منصفانه رونق می‌گیرد."
		elif nearest_npc.role == "کشاورز دشت":
			reply = "آبادی دشت و رسیدگی به انبارها به سود همهٔ مردم است."
		elif nearest_npc.role == "دبیر دیوان":
			reply = "سخن مردم را می‌نویسم تا در تصمیم‌های دیوان شنیده شود."
		actor.call("show_social_dialogue", citizen_line)
		nearest_npc.show_social_dialogue(reply)
		social_pair_cooldowns[pair_key] = now + 18000
		social_interaction_count += 1
		if message_label != null:
			var speaker_label := "کاروانی" if actor_kind == "caravan" else ("کشاورزی" if actor_kind == "farmer" else "نگهبانی")
			message_label.text = "%s با %s گفت‌وگو کرد: %s" % [speaker_label, nearest_npc.character_name, citizen_line]
		_update_hud()
		_save_game(false)
		return

func _on_ambient_behavior_changed(kind: String, state: String) -> void:
	if kind == "guard" and state == "alert" and message_label != null:
		message_label.text = "نگهبان شهر رفت‌وآمد مشکوکی را در نزدیکی مسیر خود تشخیص داد و در وضعیت آماده‌باش قرار گرفت."

func _update_ambient_city_behaviors() -> void:
	var threats: Array[Vector3] = []
	for enemy in enemy_units:
		if is_instance_valid(enemy):
			threats.append(enemy.global_position)
	for enemy in battle_units:
		if is_instance_valid(enemy):
			threats.append(enemy.global_position)
	for actor in ambient_city_actors:
		if not is_instance_valid(actor):
			continue
		var shelter := Vector3(46, 0, 56) if actor.global_position.x >= 0.0 else Vector3(-44, 0, 56)
		actor.call("configure_environment", current_weather, Vector3(38, 0, -50), shelter, threats)

func _on_ambient_work_completed(kind: String) -> void:
	match kind:
		"caravan":
			ambient_trade_runs += 1
			wood += 4
			food += 2
			treasury += 1
			if message_label != null:
				message_label.text = "یک کاروان به بازار رسید؛ چوب، آذوقه و درآمد خزانه افزایش یافت."
		"farmer":
			ambient_harvests += 1
			food += 5
			if message_label != null:
				message_label.text = "برداشت تازهٔ کشاورزان به انبار آذوقه رسید."
		"guard":
			ambient_patrol_rounds += 1
	_update_hud()
	_save_game(false)

func _build_kingdom_ambience() -> void:
	# Small, inexpensive chimney smoke plumes around the palace and workshops.
	var smoke_mesh := SphereMesh.new()
	smoke_mesh.radius = 0.22
	smoke_mesh.height = 0.44
	var smoke_material := StandardMaterial3D.new()
	smoke_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smoke_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke_material.albedo_color = Color(0.62, 0.64, 0.65, 0.28)
	smoke_mesh.material = smoke_material
	for chimney_at in [Vector3(-20, 9.0, -8), Vector3(45, 6.2, -28), Vector3(-61, 6.0, 36)]:
		var smoke := GPUParticles3D.new()
		smoke.name = "CityChimneySmoke"
		smoke.amount = 22
		smoke.lifetime = 4.5
		smoke.preprocess = 2.0
		smoke.emitting = true
		smoke.position = chimney_at
		smoke.visibility_aabb = AABB(Vector3(-5, -2, -5), Vector3(10, 14, 10))
		var process_material := ParticleProcessMaterial.new()
		process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		process_material.emission_sphere_radius = 0.28
		process_material.direction = Vector3(0.0, 1.0, 0.0)
		process_material.spread = 18.0
		process_material.gravity = Vector3(0.0, 0.45, 0.0)
		process_material.initial_velocity_min = 0.35
		process_material.initial_velocity_max = 0.8
		process_material.scale_min = 0.55
		process_material.scale_max = 1.25
		smoke.process_material = process_material
		smoke.draw_pass_1 = smoke_mesh
		add_child(smoke)
		smoke_emitters.append(smoke)
	# Warm, low-range lamps are enabled only during the darker part of the day.
	for lamp_at in [Vector3(-12, 3.1, 4), Vector3(34, 2.8, -20), Vector3(40, 2.8, 30), Vector3(-62, 2.8, 38), Vector3(72, 2.8, 8), Vector3(-48, 2.8, -42)]:
		var lantern := MeshInstance3D.new()
		var lantern_mesh := SphereMesh.new()
		lantern_mesh.radius = 0.28
		lantern_mesh.height = 0.56
		lantern.mesh = lantern_mesh
		lantern.position = lamp_at
		var lantern_material := StandardMaterial3D.new()
		lantern_material.albedo_color = Color("#d7a45a")
		lantern_material.emission_enabled = true
		lantern_material.emission = Color("#ffb85a")
		lantern_material.emission_energy_multiplier = 1.2
		lantern.material_override = lantern_material
		add_child(lantern)
		var glow := OmniLight3D.new()
		glow.position = lamp_at
		glow.light_color = Color("#ffbd72")
		glow.light_energy = 0.0
		glow.omni_range = 10.0
		glow.shadow_enabled = false
		add_child(glow)
		city_lantern_lights.append(glow)
	_update_city_lighting()

func _daylight_factor() -> float:
	return 0.18 + 0.82 * (0.5 + 0.5 * sin(day_clock * TAU - PI * 0.5))

func _update_city_lighting() -> void:
	var daylight := _daylight_factor()
	var night_factor := clampf((0.52 - daylight) / 0.34, 0.0, 1.0)
	for lamp in city_lantern_lights:
		if is_instance_valid(lamp):
			lamp.light_energy = 0.0 if night_factor < 0.05 else 0.85 * night_factor
			lamp.visible = night_factor >= 0.05

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = zoom
	camera.position = Vector3(0, 42, 34)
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
	top.custom_minimum_size = Vector2(820, 76)
	root.add_child(top)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 18)
	top.add_child(hud_label)
	var help := Label.new()
	help.text = "انتخاب گروه: کشیدن کادر | حرکت: کلیک راست | حمله‌-حرکت: Q | گشت: P | توقف: X | دوربین: WASD | خانه: H | سربازخانه: B | دیده‌بانی: K | بازار: M | انبار: G | دیوان: N | شورای قلمروها: O | دیپلماسی: D | جنگ و قلمرو: W | کشورداری: V | رویدادها: R | پیاده: T | کماندار: Y | نگهبان: U | گفت‌وگو: E"
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	help.position.y = -42
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	root.add_child(help)
	message_label = Label.new()
	message_label.position = Vector2(20, 108)
	message_label.custom_minimum_size = Vector2(620, 86)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.69))
	root.add_child(message_label)
	campaign_button = Button.new()
	campaign_button.text = "ادامهٔ داستان: ورود به جوانی" if campaign_chapter == 1 else "ادامهٔ داستان: ورود به نوجوانی"
	campaign_button.position = Vector2(18, 116)
	campaign_button.custom_minimum_size = Vector2(310, 48)
	campaign_button.visible = campaign_chapter < 2 and mission_step >= 3
	campaign_button.pressed.connect(_advance_campaign)
	root.add_child(campaign_button)
	var action_bar := HBoxContainer.new()
	action_bar.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action_bar.position = Vector2(-390, -112)
	action_bar.add_theme_constant_override("separation", 10)
	root.add_child(action_bar)
	var move_button := Button.new()
	move_button.text = "فرمان حرکت / جمع‌آوری"
	move_button.custom_minimum_size = Vector2(185, 58)
	move_button.pressed.connect(func():
		touch_command_mode = "move"
		message_label.text = "نقطهٔ مقصد یا منبع را لمس کن."
	)
	action_bar.add_child(move_button)
	var attack_button := Button.new()
	attack_button.text = "فرمان حمله"
	attack_button.custom_minimum_size = Vector2(145, 58)
	attack_button.pressed.connect(func():
		touch_command_mode = "attack"
		message_label.text = "هدف دشمن را لمس کن."
	)
	action_bar.add_child(attack_button)
	var pan_pad := GridContainer.new()
	pan_pad.columns = 3
	pan_pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	pan_pad.position = Vector2(18, -150)
	pan_pad.add_theme_constant_override("h_separation", 5)
	pan_pad.add_theme_constant_override("v_separation", 5)
	root.add_child(pan_pad)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(52, 48)
	pan_pad.add_child(spacer)
	_add_pan_button(pan_pad, "▲", Vector2(0, -1))
	var zoom_in := Button.new()
	zoom_in.text = "+"
	zoom_in.custom_minimum_size = Vector2(52, 48)
	zoom_in.pressed.connect(func(): zoom = max(18.0, zoom - 3.0); camera.size = zoom)
	pan_pad.add_child(zoom_in)
	_add_pan_button(pan_pad, "◀", Vector2(-1, 0))
	_add_pan_button(pan_pad, "▼", Vector2(0, 1))
	_add_pan_button(pan_pad, "▶", Vector2(1, 0))
	var zoom_out := Button.new()
	zoom_out.text = "−"
	zoom_out.custom_minimum_size = Vector2(52, 48)
	zoom_out.pressed.connect(func(): zoom = min(66.0, zoom + 3.0); camera.size = zoom)
	pan_pad.add_child(zoom_out)
	province_panel = PanelContainer.new()
	province_panel.position = Vector2(430, 150)
	province_panel.custom_minimum_size = Vector2(500, 350)
	province_panel.visible = false
	root.add_child(province_panel)
	var province_box := VBoxContainer.new()
	province_panel.add_child(province_box)
	var province_title := Label.new()
	province_title.text = "شورای قلمروها | پشتیبانی و ثبات"
	province_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	province_title.add_theme_font_size_override("font_size", 22)
	province_box.add_child(province_title)
	province_list = VBoxContainer.new()
	province_box.add_child(province_list)
	var close_provinces := Button.new()
	close_provinces.text = "بستن شورا"
	close_provinces.pressed.connect(func(): province_panel.visible = false)
	province_box.add_child(close_provinces)
	_refresh_province_panel()
	diplomacy_panel = PanelContainer.new()
	diplomacy_panel.position = Vector2(390, 105)
	diplomacy_panel.custom_minimum_size = Vector2(590, 430)
	diplomacy_panel.visible = false
	root.add_child(diplomacy_panel)
	var diplomacy_box := VBoxContainer.new()
	diplomacy_panel.add_child(diplomacy_box)
	var diplomacy_title := Label.new()
	diplomacy_title.text = "دیوان روابط خارجی | پیمان‌ها و بازرگانی"
	diplomacy_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	diplomacy_title.add_theme_font_size_override("font_size", 22)
	diplomacy_box.add_child(diplomacy_title)
	var diplomacy_note := Label.new()
	diplomacy_note.text = "تصمیم‌های این بخش، سازوکار راهبردیِ بازی هستند؛ نه بازسازی قطعی پیمان‌های تاریخی."
	diplomacy_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	diplomacy_box.add_child(diplomacy_note)
	diplomacy_list = VBoxContainer.new()
	diplomacy_box.add_child(diplomacy_list)
	var close_diplomacy := Button.new()
	close_diplomacy.text = "بستن دیوان روابط"
	close_diplomacy.pressed.connect(func(): diplomacy_panel.visible = false)
	diplomacy_box.add_child(close_diplomacy)
	_refresh_diplomacy_panel()
	warfare_panel = PanelContainer.new()
	warfare_panel.position = Vector2(350, 125)
	warfare_panel.custom_minimum_size = Vector2(650, 390)
	warfare_panel.visible = false
	root.add_child(warfare_panel)
	var warfare_box := VBoxContainer.new()
	warfare_panel.add_child(warfare_box)
	var warfare_title := Label.new()
	warfare_title.text = "نقشهٔ قدرت شاهنشاهی | لشکرکشی و دفاع از قلمرو"
	warfare_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warfare_title.add_theme_font_size_override("font_size", 22)
	warfare_box.add_child(warfare_title)
	var warfare_note := Label.new()
	warfare_note.text = "ماد در آغاز این فصل زیر فرمان کوروش است؛ لیدیه و بابل مستقل‌اند. نقشهٔ زیر شماتیک است و مرز جغرافیایی دقیق را نشان نمی‌دهد. نبردها فعلاً با قدرت ارتش و تدارکات به‌صورت راهبردی محاسبه می‌شوند؛ نتیجه‌ها سناریوی بازی‌اند، نه پیش‌بینی تاریخی."
	warfare_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warfare_box.add_child(warfare_note)
	warfare_list = VBoxContainer.new()
	warfare_box.add_child(warfare_list)
	var close_warfare := Button.new()
	close_warfare.text = "بستن نقشهٔ قدرت"
	close_warfare.pressed.connect(func(): warfare_panel.visible = false)
	warfare_box.add_child(close_warfare)
	_refresh_warfare_panel()
	governance_panel = PanelContainer.new()
	governance_panel.position = Vector2(330, 75)
	governance_panel.custom_minimum_size = Vector2(700, 500)
	governance_panel.visible = false
	root.add_child(governance_panel)
	var governance_box := VBoxContainer.new()
	governance_panel.add_child(governance_box)
	var governance_title := Label.new()
	governance_title.text = "دیوان کشورداری | والیان، مالیات و دادخواهی"
	governance_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	governance_title.add_theme_font_size_override("font_size", 22)
	governance_box.add_child(governance_title)
	var governance_note := Label.new()
	governance_note.text = "تصمیم‌های اداری بر رضایت مردم، ثبات قلمرو و خزانه اثر می‌گذارند."
	governance_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	governance_box.add_child(governance_note)
	governance_list = VBoxContainer.new()
	governance_box.add_child(governance_list)
	var close_governance := Button.new()
	close_governance.text = "بستن دیوان کشورداری"
	close_governance.pressed.connect(func(): governance_panel.visible = false)
	governance_box.add_child(close_governance)
	_refresh_governance_panel()
	empire_event_panel = PanelContainer.new()
	empire_event_panel.position = Vector2(350, 125)
	empire_event_panel.custom_minimum_size = Vector2(620, 280)
	empire_event_panel.visible = false
	root.add_child(empire_event_panel)
	var event_box := VBoxContainer.new()
	empire_event_panel.add_child(event_box)
	empire_event_title = Label.new()
	empire_event_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empire_event_title.add_theme_font_size_override("font_size", 22)
	event_box.add_child(empire_event_title)
	empire_event_description = Label.new()
	empire_event_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_box.add_child(empire_event_description)
	empire_event_choices = HBoxContainer.new()
	event_box.add_child(empire_event_choices)
	var close_events := Button.new()
	close_events.text = "بستن رویدادها"
	close_events.pressed.connect(func(): empire_event_panel.visible = false)
	event_box.add_child(close_events)
	_refresh_empire_event_panel()

func _refresh_diplomacy_panel() -> void:
	if diplomacy_list == null:
		return
	for child in diplomacy_list.get_children():
		child.queue_free()
	for i in range(diplomacy.size()):
		var state: Dictionary = diplomacy[i]
		var section := VBoxContainer.new()
		var status := Label.new()
		var territory_controlled := false
		for province in provinces:
			if str(province.get("name", "")) == str(state.get("name", "")) and str(province.get("ownership", "independent")) == "cyrus":
				territory_controlled = true
				break
		var relation_text := "زیر فرمان شاهنشاهی" if territory_controlled else ("متحد" if bool(state.get("alliance", false)) else ("پیمان عدم تعرض" if bool(state.get("pact", false)) else ("رابطهٔ تجاری" if bool(state.get("trade", false)) else "بدون پیمان")))
		var effects: Array[String] = []
		if bool(state.get("trade", false)):
			effects.append("درآمد دوره‌ای: ۴ چوب و ۳ آذوقه")
		if bool(state.get("pact", false)):
			effects.append("کاهش آسیب کاروان")
		if bool(state.get("alliance", false)):
			effects.append("پشتیبانی نظامی در نبرد")
		var effect_text := " | ".join(effects) if not effects.is_empty() else "بدون امتیاز فعال"
		status.text = "%s | رابطه: %d/100 | %s\\n%s" % [state.get("name", "دربار"), int(state.get("relation", 0)), relation_text, effect_text]
		section.add_child(status)
		var actions := HBoxContainer.new()
		var trade_button := Button.new()
		trade_button.text = "پیشنهاد تجارت (۴۰ چوب)"
		trade_button.disabled = territory_controlled or bool(state.get("trade", false))
		var trade_index := i
		trade_button.pressed.connect(func(): _diplomacy_trade(trade_index))
		actions.add_child(trade_button)
		var pact_button := Button.new()
		pact_button.text = "عدم تعرض (۳۵ آذوقه)"
		pact_button.disabled = territory_controlled or bool(state.get("pact", false))
		var pact_index := i
		pact_button.pressed.connect(func(): _diplomacy_pact(pact_index))
		actions.add_child(pact_button)
		var alliance_button := Button.new()
		alliance_button.text = "پیشنهاد اتحاد (۷۰ آذوقه، ۵۰ سنگ)"
		alliance_button.disabled = territory_controlled or bool(state.get("alliance", false)) or int(state.get("relation", 0)) < 70
		var alliance_index := i
		alliance_button.pressed.connect(func(): _diplomacy_alliance(alliance_index))
		actions.add_child(alliance_button)
		section.add_child(actions)
		diplomacy_list.add_child(section)

func _apply_diplomacy_change(index: int, relation_delta: int, stability_delta: int, prosperity_delta: int) -> void:
	var state: Dictionary = diplomacy[index]
	state["relation"] = clampi(int(state.get("relation", 0)) + relation_delta, 0, 100)
	diplomacy[index] = state
	for province_index in range(provinces.size()):
		var province: Dictionary = provinces[province_index]
		if String(province.get("name", "")) == String(state.get("name", "")):
			province["stability"] = clampi(int(province.get("stability", 0)) + stability_delta, 0, 100)
			province["prosperity"] = clampi(int(province.get("prosperity", 0)) + prosperity_delta, 0, 100)
			provinces[province_index] = province
	_save_game(false)
	_refresh_diplomacy_panel()
	_refresh_province_panel()
	_update_hud()

func _diplomacy_trade(index: int) -> void:
	if campaign_chapter < 3 or index < 0 or index >= diplomacy.size():
		return
	var state: Dictionary = diplomacy[index]
	if bool(state.get("trade", false)):
		return
	if int(state.get("relation", 0)) < 40:
		message_label.text = "فرستادگان %s پیشنهاد بازرگانی را نپذیرفتند؛ رابطه باید دست‌کم ۴۰ باشد." % state.get("name", "آن دربار")
		return
	if wood < 40:
		message_label.text = "برای پیشنهاد بازرگانی به ۴۰ چوب نیاز داری."
		return
	wood -= 40
	state["trade"] = true
	diplomacy[index] = state
	_apply_diplomacy_change(index, 13, 0, 8)
	message_label.text = "فرستادگان %s پیمان بازرگانی را پذیرفتند؛ از این پس هر چرخهٔ اقتصاد درآمدی به شهر می‌رسد." % state.get("name", "آن دربار")

func _diplomacy_pact(index: int) -> void:
	if campaign_chapter < 3 or index < 0 or index >= diplomacy.size():
		return
	var state: Dictionary = diplomacy[index]
	if bool(state.get("pact", false)):
		return
	if int(state.get("relation", 0)) < 55:
		message_label.text = "دربار %s هنوز به پیمان عدم تعرض اعتماد ندارد؛ رابطه باید به ۵۵ برسد." % state.get("name", "آن دربار")
		return
	if food < 35:
		message_label.text = "برای فرستادن هیئت و پیشکش پیمان به ۳۵ آذوقه نیاز داری."
		return
	food -= 35
	state["pact"] = true
	diplomacy[index] = state
	_apply_diplomacy_change(index, 17, 10, 0)
	message_label.text = "دربار %s پیمان عدم تعرض را پذیرفت؛ کاروان در برابر حمله‌ها مقاوم‌تر خواهد بود." % state.get("name", "آن دربار")

func _diplomacy_alliance(index: int) -> void:
	if campaign_chapter < 3 or index < 0 or index >= diplomacy.size():
		return
	var state: Dictionary = diplomacy[index]
	if bool(state.get("alliance", false)):
		return
	if int(state.get("relation", 0)) < 70:
		message_label.text = "برای پیشنهاد اتحاد، رابطه باید دست‌کم به ۷۰ برسد."
		return
	if food < 70 or stone < 50:
		message_label.text = "اتحاد به ۷۰ آذوقه و ۵۰ سنگ برای هیئت و تدارکات نیاز دارد."
		return
	food -= 70
	stone -= 50
	state["alliance"] = true
	diplomacy[index] = state
	_apply_diplomacy_change(index, 10, 15, 5)
	message_label.text = "دربار %s اتحاد را پذیرفت؛ در نبرد گذرگاه، نیروهای کمکی متحد به ارتش می‌پیوندند." % state.get("name", "آن دربار")

func _refresh_province_panel() -> void:
	if province_list == null:
		return
	for child in province_list.get_children():
		child.queue_free()
	for i in range(provinces.size()):
		var province: Dictionary = provinces[i]
		var row := HBoxContainer.new()
		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var control_text := "زیر فرمان کوروش" if str(province.get("ownership", "cyrus")) == "cyrus" else "مستقل"
		info.text = "%s | %s | ثبات: %d | رونق: %d" % [province.get("name", "قلمرو"), control_text, int(province.get("stability", 0)), int(province.get("prosperity", 0))]
		row.add_child(info)
		var support := Button.new()
		support.text = "پشتیبانی (۳۰ آذوقه)"
		support.disabled = str(province.get("ownership", "cyrus")) != "cyrus"
		var province_index := i
		support.pressed.connect(func(): _support_province(province_index))
		row.add_child(support)
		province_list.add_child(row)

func _support_province(index: int) -> void:
	if campaign_chapter < 3 or index < 0 or index >= provinces.size():
		return
	if not _territory_is_controlled(index):
		message_label.text = "این سرزمین مستقل است؛ برای ادارهٔ آن ابتدا باید در کارزار پیروز شوی."
		return
	var province: Dictionary = provinces[index]
	if int(province.get("stability", 0)) >= 100:
		message_label.text = "این قلمرو در وضعیت باثباتی قرار دارد."
		return
	if food < 30:
		message_label.text = "برای پشتیبانی از این قلمرو به ۳۰ آذوقه نیاز داری."
		return
	food -= 30
	province["stability"] = mini(100, int(province.get("stability", 0)) + 10)
	province["prosperity"] = mini(100, int(province.get("prosperity", 0)) + 5)
	provinces[index] = province
	message_label.text = "با پشتیبانی از %s، ثبات و رونق آن بهتر شد." % province.get("name", "قلمرو")
	_save_game(false)
	_refresh_province_panel()
	_update_hud()



func _territory_is_controlled(index: int) -> bool:
	return index >= 0 and index < provinces.size() and str(provinces[index].get("ownership", "cyrus")) == "cyrus"

func _refresh_warfare_panel() -> void:
	if warfare_list == null:
		return
	for child in warfare_list.get_children():
		child.queue_free()
	var schematic_map := HBoxContainer.new()
	schematic_map.add_theme_constant_override("separation", 8)
	for map_province in provinces:
		var map_tile := PanelContainer.new()
		map_tile.custom_minimum_size = Vector2(170, 58)
		var tile_style := StyleBoxFlat.new()
		var tile_owned := str(map_province.get("ownership", "cyrus")) == "cyrus"
		tile_style.bg_color = Color("#315b43") if tile_owned else Color("#8a5d35")
		tile_style.set_corner_radius_all(6)
		map_tile.add_theme_stylebox_override("panel", tile_style)
		var tile_label := Label.new()
		tile_label.text = "%s\\n%s" % [map_province.get("name", "قلمرو"), "تحت فرمان" if tile_owned else "مستقل"]
		tile_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tile_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		map_tile.add_child(tile_label)
		schematic_map.add_child(map_tile)
	warfare_list.add_child(schematic_map)
	for i in range(provinces.size()):
		var p: Dictionary = provinces[i]
		var territory_name := str(p.get("name", "قلمرو"))
		var controlled := str(p.get("ownership", "cyrus")) == "cyrus"
		var status := Label.new()
		status.text = "%s | %s | قدرت دفاعی: %d | ثبات: %d" % [territory_name, "زیر فرمان شاهنشاهی" if controlled else "مستقل", int(p.get("military_strength", 90)), int(p.get("stability", 50))]
		warfare_list.add_child(status)
		var row := HBoxContainer.new()
		if not active_campaign_war.is_empty() and int(active_campaign_war.get("target_index", -1)) == i:
			var preparation := int(active_campaign_war.get("preparations", 0))
			var active_label := Label.new()
			active_label.text = "نبرد فعال | تدارکات: %d/2" % preparation
			row.add_child(active_label)
			var prepare_button := Button.new()
			prepare_button.text = "تدارکات (+۱۴ قدرت)"
			prepare_button.disabled = preparation >= 2
			prepare_button.pressed.connect(_prepare_campaign_war)
			row.add_child(prepare_button)
			var resolve_button := Button.new()
			resolve_button.text = "محاسبهٔ نتیجهٔ نبرد"
			resolve_button.pressed.connect(_resolve_campaign_war)
			row.add_child(resolve_button)
		elif active_campaign_war.is_empty():
			var action := Button.new()
			action.text = "آغاز نبرد دفاعی" if controlled else "اعلام لشکرکشی"
			var target_index := i
			action.pressed.connect(func(): _begin_campaign_war(target_index))
			row.add_child(action)
		else:
			var busy := Label.new()
			busy.text = "پس از پایان کارزار جاری در دسترس است."
			row.add_child(busy)
		warfare_list.add_child(row)
	if not last_war_result.is_empty():
		var result_label := Label.new()
		result_label.text = "آخرین نتیجه: " + last_war_result
		result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warfare_list.add_child(result_label)

func _begin_campaign_war(index: int) -> void:
	if campaign_chapter < 3 or index < 0 or index >= provinces.size() or not active_campaign_war.is_empty():
		return
	var p: Dictionary = provinces[index]
	var defensive := str(p.get("ownership", "cyrus")) == "cyrus"
	active_campaign_war = {"target_index": index, "defensive": defensive, "preparations": 0}
	var territory_name := str(p.get("name", "قلمرو"))
	message_label.text = ("نیروهای دشمن به مرز %s نزدیک شده‌اند؛ برای دفاع تدارکات فراهم کن." if defensive else "فرمان لشکرکشی به %s صادر شد؛ پیش از نبرد می‌توانی تدارکات آماده کنی.") % territory_name
	_save_game(false)
	_refresh_warfare_panel()
	_update_hud()

func _prepare_campaign_war() -> void:
	if active_campaign_war.is_empty():
		return
	var preparations := int(active_campaign_war.get("preparations", 0))
	if preparations >= 2:
		message_label.text = "تدارکات این کارزار به سقف خود رسیده است."
		return
	if food < 25 or wood < 20:
		message_label.text = "برای تدارکات به ۲۵ آذوقه و ۲۰ چوب نیاز داری."
		return
	food -= 25
	wood -= 20
	active_campaign_war["preparations"] = preparations + 1
	message_label.text = "تدارکات کارزار آماده شد؛ قدرت ارتش ۱۴ واحد افزایش یافت."
	_save_game(false)
	_refresh_warfare_panel()
	_update_hud()

func _campaign_army_power() -> int:
	var power := 52
	for unit in units:
		if not is_instance_valid(unit) or unit.is_worker:
			continue
		match unit.unit_role:
			"guard": power += 14
			"archer": power += 13
			"infantry": power += 12
			_: power += 10
		if unit.is_hero:
			power += 8
	return power + int(active_campaign_war.get("preparations", 0)) * 14

func _resolve_campaign_war(player_power_override: int = -1, enemy_power_override: int = -1) -> void:
	if active_campaign_war.is_empty():
		return
	var index := int(active_campaign_war.get("target_index", -1))
	if index < 0 or index >= provinces.size():
		active_campaign_war = {}
		return
	var p: Dictionary = provinces[index]
	var defensive := bool(active_campaign_war.get("defensive", false))
	var player_power := _campaign_army_power() if player_power_override < 0 else player_power_override
	var enemy_power := int(p.get("military_strength", 90)) + (8 if defensive else 0)
	if enemy_power_override >= 0:
		enemy_power = enemy_power_override
	var margin := player_power - enemy_power
	var territory_name := str(p.get("name", "قلمرو"))
	if margin >= 0:
		if defensive:
			p["stability"] = mini(100, int(p.get("stability", 50)) + 12)
			p["satisfaction"] = mini(100, int(p.get("satisfaction", 50)) + 8)
			p["unrest"] = maxi(0, int(p.get("unrest", 0)) - 8)
			last_war_result = "دفاع موفق از %s؛ قلمرو حفظ شد." % territory_name
			message_label.text = "نیروهای شاهنشاهی تهدید مرز %s را عقب راندند و قلمرو را حفظ کردند." % territory_name
		else:
			p["ownership"] = "cyrus"
			p["stability"] = maxi(45, int(p.get("stability", 50)))
			p["satisfaction"] = maxi(45, int(p.get("satisfaction", 50)))
			p["unrest"] = mini(45, int(p.get("unrest", 20)))
			p["prosperity"] = mini(100, int(p.get("prosperity", 50)) + 5)
			last_war_result = "%s به قلمرو شاهنشاهی پیوست." % territory_name
			message_label.text = "پیروزی! %s به قلمرو شاهنشاهی پیوست و اکنون می‌توانی آن را اداره کنی." % territory_name
			for diplomacy_state in diplomacy:
				if str(diplomacy_state.get("name", "")) == territory_name:
					diplomacy_state["relation"] = 60
					diplomacy_state["alliance"] = false
					diplomacy_state["trade"] = false
					diplomacy_state["pact"] = false
	else:
		if defensive and (margin <= -18 or int(p.get("stability", 50)) < 35):
			p["ownership"] = "independent"
			p["stability"] = maxi(15, int(p.get("stability", 50)) - 25)
			p["satisfaction"] = maxi(10, int(p.get("satisfaction", 50)) - 20)
			p["unrest"] = mini(100, int(p.get("unrest", 0)) + 30)
			last_war_result = "%s پس از شکست سنگین از کنترل شاهنشاهی خارج شد." % territory_name
			message_label.text = "شکست سنگین! %s از کنترل شاهنشاهی خارج شد و استقلال خود را بازیافت." % territory_name
			for diplomacy_state in diplomacy:
				if str(diplomacy_state.get("name", "")) == territory_name:
					diplomacy_state["relation"] = 20
					diplomacy_state["alliance"] = false
					diplomacy_state["trade"] = false
					diplomacy_state["pact"] = false
		else:
			p["stability"] = maxi(10, int(p.get("stability", 50)) - 12)
			last_war_result = "کارزار %s با شکست پایان یافت؛ قلمرو تغییر نکرد." % territory_name
			message_label.text = "نبرد شکست خورد؛ %s همچنان در وضعیت پیشین باقی ماند." % territory_name
		treasury = maxi(0, treasury - 10)
		food = maxi(0, food - 10)
	provinces[index] = p
	active_campaign_war = {}
	_save_game(false)
	_refresh_warfare_panel()
	_refresh_province_panel()
	_refresh_governance_panel()
	_refresh_diplomacy_panel()
	_update_hud()

func _ensure_governance_data() -> void:
	for i in range(provinces.size()):
		var p: Dictionary = provinces[i]
		p["governor"] = str(p.get("governor", GOVERNOR_CANDIDATES[i % GOVERNOR_CANDIDATES.size()]))
		p["satisfaction"] = clampi(int(p.get("satisfaction", p.get("stability", 65))), 0, 100)
		p["unrest"] = clampi(int(p.get("unrest", 100 - int(p["satisfaction"]))), 0, 100)
		p["tax_rate"] = clampi(int(p.get("tax_rate", 10)), 5, 25)
		p["petition_pending"] = bool(p.get("petition_pending", false))
		p["petition_kind"] = str(p.get("petition_kind", ""))
		p["petition_clock"] = int(p.get("petition_clock", 0))
		p["policy"] = str(p.get("policy", "balanced"))
		if not PROVINCE_POLICIES.has(p["policy"]): p["policy"] = "balanced"
		var territory_name := str(p.get("name", ""))
		var default_owner := "cyrus" if territory_name == "ماد" else "independent"
		p["ownership"] = str(p.get("ownership", default_owner))
		var default_strength := 90
		match territory_name:
			"ماد": default_strength = 84
			"لیدیه": default_strength = 98
			"بابل": default_strength = 112
		p["military_strength"] = maxi(40, int(p.get("military_strength", default_strength)))
		provinces[i] = p

func _refresh_governance_panel() -> void:
	if governance_list == null:
		return
	for child in governance_list.get_children():
		child.queue_free()
	for i in range(provinces.size()):
		var p: Dictionary = provinces[i]
		if str(p.get("ownership", "cyrus")) != "cyrus":
			var unavailable := Label.new()
			unavailable.text = "%s: مستقل است؛ پس از پیروزی در کارزار، ادارهٔ آن فعال می‌شود." % p.get("name", "قلمرو")
			governance_list.add_child(unavailable)
			continue
		var section := VBoxContainer.new()
		var info := Label.new()
		var governor_name := str(p.get("governor", "بدون والی"))
		var skill := int(GOVERNOR_SKILLS.get(governor_name, 0))
		info.text = "%s | والی: %s (کارآمدی %d/3) | رضایت: %d | ناآرامی: %d | مالیات: %d%%" % [p.get("name", "قلمرو"), governor_name, skill, int(p.get("satisfaction", 0)), int(p.get("unrest", 0)), int(p.get("tax_rate", 10))]
		section.add_child(info)
		var row := HBoxContainer.new()
		var appoint := Button.new()
		appoint.text = "انتصاب والی تازه"
		var idx := i
		appoint.pressed.connect(func(): _appoint_governor(idx))
		row.add_child(appoint)
		var lower := Button.new()
		lower.text = "کاهش مالیات"
		lower.pressed.connect(func(): _change_tax(idx, -5))
		row.add_child(lower)
		var raise := Button.new()
		raise.text = "افزایش مالیات"
		raise.pressed.connect(func(): _change_tax(idx, 5))
		row.add_child(raise)
		section.add_child(row)
		var policy_button := Button.new()
		policy_button.text = "سیاست: " + _province_policy_name(str(p.get("policy", "balanced"))) + " | تغییر سیاست"
		policy_button.pressed.connect(func(): _cycle_province_policy(idx))
		section.add_child(policy_button)
		var petition := Label.new()
		petition.text = ("دادخواست: " + ("کمبود آذوقه" if str(p.get("petition_kind", "")) == "food" else "مرمت راه‌ها")) if bool(p.get("petition_pending", false)) else "دادخواست تازه‌ای در انتظار نیست."
		section.add_child(petition)
		var answer := HBoxContainer.new()
		var yes := Button.new()
		yes.text = "پذیرش دادخواست"
		yes.disabled = not bool(p.get("petition_pending", false))
		yes.pressed.connect(func(): _answer_petition(idx, true))
		answer.add_child(yes)
		var no := Button.new()
		no.text = "رد دادخواست"
		no.disabled = not bool(p.get("petition_pending", false))
		no.pressed.connect(func(): _answer_petition(idx, false))
		answer.add_child(no)
		section.add_child(answer)
		governance_list.add_child(section)

func _province_policy_name(policy: String) -> String:
	match policy:
		"development": return "آبادانی"
		"revenue": return "درآمدزایی"
		"relief": return "آسایش مردم"
		_: return "متعادل"

func _cycle_province_policy(index: int) -> void:
	if index < 0 or index >= provinces.size(): return
	var p: Dictionary = provinces[index]
	var current := PROVINCE_POLICIES.find(str(p.get("policy", "balanced")))
	p["policy"] = PROVINCE_POLICIES[(current + 1) % PROVINCE_POLICIES.size()]
	provinces[index] = p
	message_label.text = "سیاست ادارهٔ %s به «%s» تغییر کرد." % [p.get("name", "قلمرو"), _province_policy_name(str(p["policy"]))]
	_save_game(false)
	_refresh_governance_panel()
	_update_hud()

func _appoint_governor(index: int) -> void:
	if index < 0 or index >= provinces.size(): return
	var p: Dictionary = provinces[index]
	var old_index := GOVERNOR_CANDIDATES.find(str(p.get("governor", "")))
	p["governor"] = GOVERNOR_CANDIDATES[(old_index + 1) % GOVERNOR_CANDIDATES.size()]
	p["satisfaction"] = mini(100, int(p.get("satisfaction", 50)) + 4)
	p["unrest"] = maxi(0, int(p.get("unrest", 50)) - 4)
	provinces[index] = p
	message_label.text = "%s والی %s شد؛ رضایت مردم اندکی بهتر شد." % [p["governor"], p.get("name", "قلمرو")]
	_save_game(false)
	_refresh_governance_panel()
	_update_hud()

func _change_tax(index: int, amount: int) -> void:
	if index < 0 or index >= provinces.size(): return
	var p: Dictionary = provinces[index]
	var rate := clampi(int(p.get("tax_rate", 10)) + amount, 5, 25)
	p["tax_rate"] = rate
	provinces[index] = p
	message_label.text = "نرخ مالیات %s اکنون %d درصد است." % [p.get("name", "قلمرو"), rate]
	_save_game(false)
	_refresh_governance_panel()
	_update_hud()

func _answer_petition(index: int, accepted: bool) -> void:
	if index < 0 or index >= provinces.size(): return
	var p: Dictionary = provinces[index]
	if not bool(p.get("petition_pending", false)): return
	if accepted:
		if str(p.get("petition_kind", "")) == "food":
			if food < 25: message_label.text = "برای این دادخواست به ۲۵ آذوقه نیاز داری."; return
			food -= 25
		else:
			if wood < 20: message_label.text = "برای مرمت راه‌ها به ۲۰ چوب نیاز داری."; return
			wood -= 20
		p["satisfaction"] = mini(100, int(p.get("satisfaction", 50)) + 12)
		p["unrest"] = maxi(0, int(p.get("unrest", 0)) - 12)
		p["stability"] = mini(100, int(p.get("stability", 50)) + 8)
		message_label.text = "دادخواست %s پذیرفته شد." % p.get("name", "قلمرو")
	else:
		p["satisfaction"] = maxi(0, int(p.get("satisfaction", 50)) - 10)
		p["unrest"] = mini(100, int(p.get("unrest", 0)) + 15)
		p["stability"] = maxi(0, int(p.get("stability", 50)) - 8)
		message_label.text = "دادخواست %s رد شد و نارضایتی افزایش یافت." % p.get("name", "قلمرو")
	p["petition_pending"] = false
	p["petition_kind"] = ""
	provinces[index] = p
	_save_game(false)
	_refresh_governance_panel()
	_update_hud()

func _governance_tick() -> void:
	for i in range(provinces.size()):
		var p: Dictionary = provinces[i]
		if str(p.get("ownership", "cyrus")) != "cyrus":
			continue
		var tax := int(p.get("tax_rate", 10))
		var skill := int(GOVERNOR_SKILLS.get(str(p.get("governor", "")), 0))
		var base_income := maxi(0, int(tax / 5) + skill - 1)
		var policy := str(p.get("policy", "balanced"))
		match policy:
			"development":
				treasury += maxi(0, base_income - 1)
				p["prosperity"] = mini(100, int(p.get("prosperity", 50)) + 2)
				p["satisfaction"] = mini(100, int(p.get("satisfaction", 50)) + 1)
			"revenue":
				treasury += base_income + 2
				p["satisfaction"] = maxi(0, int(p.get("satisfaction", 50)) - 2)
				p["unrest"] = mini(100, int(p.get("unrest", 0)) + 2)
			"relief":
				treasury += maxi(0, base_income - 2)
				p["satisfaction"] = mini(100, int(p.get("satisfaction", 50)) + 2)
				p["unrest"] = maxi(0, int(p.get("unrest", 0)) - 2)
			_:
				treasury += base_income
		if tax >= 20:
			p["satisfaction"] = maxi(0, int(p.get("satisfaction", 50)) - 2)
			p["unrest"] = mini(100, int(p.get("unrest", 0)) + 3)
		elif tax <= 10:
			p["satisfaction"] = mini(100, int(p.get("satisfaction", 50)) + 1)
			p["unrest"] = maxi(0, int(p.get("unrest", 0)) - 1)
		var clock := int(p.get("petition_clock", 0)) + 1
		p["petition_clock"] = clock
		if clock >= 3 and not bool(p.get("petition_pending", false)):
			p["petition_pending"] = true
			p["petition_kind"] = "food" if (i + governance_cycle) % 2 == 0 else "roads"
			p["petition_clock"] = 0
			message_label.text = "دادخواست تازه‌ای از مردم %s به دیوان رسیده است." % p.get("name", "قلمرو")
		if int(p.get("unrest", 0)) >= 80:
			p["unrest"] = 42
			p["satisfaction"] = maxi(0, int(p.get("satisfaction", 50)) - 18)
			p["stability"] = maxi(0, int(p.get("stability", 50)) - 20)
			treasury = maxi(0, treasury - 20)
			message_label.text = "در %s شورش اداری رخ داد؛ درآمد مختل و ثبات کاهش یافت." % p.get("name", "قلمرو")
		p["stability"] = clampi(int(p.get("satisfaction", 50)) - int(p.get("unrest", 0)) / 4, 0, 100)
		provinces[i] = p
	governance_cycle += 1
	if empire_event_cooldown > 0: empire_event_cooldown -= 1
	if active_empire_event.is_empty() and empire_event_cooldown == 0 and governance_cycle >= 2 and governance_cycle % 3 == 0:
		_generate_empire_event()
	_refresh_governance_panel()
	_save_game(false)

func _add_pan_button(parent: GridContainer, caption: String, direction: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(52, 48)
	button.button_down.connect(func(): touch_pan = direction)
	button.button_up.connect(func(): touch_pan = Vector2.ZERO)
	parent.add_child(button)

func _spawn_initial_units() -> void:
	if campaign_chapter >= 1:
		_spawn_unit(false, Vector3(-8, 0, 4), true)
		for i in range(3):
			_spawn_unit(true, Vector3(-13.0 + float(i) * 3.0, 0, 8))
		for i in range(3):
			_spawn_unit(false, Vector3(-5.0 + float(i) * 3.0, 0, 10))
		return
	_spawn_unit(false, Vector3(2.0, 0, 2.0), true)
	for i in range(4):
		_spawn_unit(true, Vector3(cos(TAU * float(i) / 4.0) * 7.0, 0, sin(TAU * float(i) / 4.0) * 7.0))
	for i in range(4):
		_spawn_unit(false, Vector3(-4.0 + float(i) * 2.6, 0, 5.5))

func _spawn_enemy_patrol() -> void:
	for i in range(8):
		var enemy := UnitScript.new() as CyrusRTSUnit
		enemy.is_player = false
		enemy.is_worker = false
		enemy.unit_role = "guard" if i % 3 == 0 else ("archer" if i % 3 == 1 else "infantry")
		add_child(enemy)
		enemy.position = Vector3(92.0 + float(i % 4) * 2.2, 0, -76.0 + float(i / 4) * 5.0) if campaign_chapter >= 3 else Vector3(42.0 + float(i % 4) * 2.2, 0, -22.0 + float(i / 4) * 5.0)
		enemy_units.append(enemy)

func get_player_units() -> Array[CyrusRTSUnit]:
	return units

func get_enemy_units() -> Array[CyrusRTSUnit]:
	return enemy_units

func _start_kingdom_battle() -> void:
	battle_active = true
	_spawn_allied_reinforcements(true)
	battle_defeated = 0
	battle_wave = 1
	convoy_health = 100
	convoy_active = true
	_create_convoy_marker()
	_spawn_kingdom_battle_units(KINGDOM_BATTLE_WAVES[0])
	_save_game(false)
	_update_hud()

func _spawn_allied_reinforcements(mark_as_spawned: bool = true, restoring: bool = false) -> void:
	if allied_reinforcements_spawned and not restoring:
		return
	var allies := 0
	for state in diplomacy:
		if bool(state.get("alliance", false)):
			allies += 1
	var existing_allies := 0
	for unit in units:
		if is_instance_valid(unit) and unit.name.begins_with("نیروی کمکی متحد"):
			existing_allies += 1
	for i in range(existing_allies, allies):
		var ally := UnitScript.new() as CyrusRTSUnit
		ally.is_player = true
		ally.unit_role = "guard"
		ally.name = "نیروی کمکی متحد %d" % (i + 1)
		add_child(ally)
		ally.position = Vector3(105.0 + float(i % 2) * 3.0, 0, 34.0 + float(i / 2) * 3.0)
		units.append(ally)
	if mark_as_spawned:
		allied_reinforcements_spawned = true

func get_convoy_damage() -> int:
	for state in diplomacy:
		if bool(state.get("pact", false)):
			return 6
	return 8

func _apply_diplomatic_economy() -> void:
	var active_routes := 0
	for state in diplomacy:
		if bool(state.get("trade", false)):
			active_routes += 1
	wood += active_routes * 4
	food += active_routes * 3

func _create_convoy_marker() -> void:
	if is_instance_valid(convoy_marker):
		convoy_marker.queue_free()
	convoy_marker = Node3D.new()
	convoy_marker.name = "NorthernPassageConvoy"
	convoy_marker.position = Vector3(112, 0, 28)
	add_child(convoy_marker)
	var cart := MeshInstance3D.new()
	var cart_mesh := BoxMesh.new()
	cart_mesh.size = Vector3(4.0, 1.5, 2.4)
	cart.mesh = cart_mesh
	cart.position.y = 1.0
	var cart_mat := StandardMaterial3D.new()
	cart_mat.albedo_color = Color("#8b6038")
	cart.material_override = cart_mat
	convoy_marker.add_child(cart)
	var cargo := MeshInstance3D.new()
	var cargo_mesh := BoxMesh.new()
	cargo_mesh.size = Vector3(2.2, 1.1, 1.7)
	cargo.mesh = cargo_mesh
	cargo.position = Vector3(0, 2.0, 0)
	var cargo_mat := StandardMaterial3D.new()
	cargo_mat.albedo_color = Color("#c0a36a")
	cargo.material_override = cargo_mat
	convoy_marker.add_child(cargo)

func damage_convoy(amount: int) -> void:
	if not convoy_active or not battle_active:
		return
	convoy_health = maxi(0, convoy_health - maxi(0, amount))
	if convoy_health <= 0:
		convoy_active = false
		battle_active = false
		mission_step = 5
		message_label.text = "کاروان از گذرگاه عبور نکرد؛ مأموریت دفاعی شکست خورد. می‌توانی از ذخیرهٔ پیشین دوباره تلاش کنی."
	_save_game(false)
	_update_hud()

func _create_eastern_escort_marker() -> void:
	if is_instance_valid(eastern_escort_marker):
		eastern_escort_marker.queue_free()
	eastern_escort_marker = Node3D.new()
	eastern_escort_marker.name = "EasternPassageSupplyWagon"
	eastern_escort_marker.position = Vector3(70, 0, -16)
	add_child(eastern_escort_marker)
	var wagon := MeshInstance3D.new()
	var wagon_mesh := BoxMesh.new()
	wagon_mesh.size = Vector3(3.8, 1.4, 2.2)
	wagon.mesh = wagon_mesh
	wagon.position.y = 1.0
	var wood_material := StandardMaterial3D.new()
	wood_material.albedo_color = Color("#805631")
	wagon.material_override = wood_material
	eastern_escort_marker.add_child(wagon)
	var load := MeshInstance3D.new()
	var load_mesh := BoxMesh.new()
	load_mesh.size = Vector3(2.1, 1.0, 1.7)
	load.mesh = load_mesh
	load.position = Vector3(0, 2.0, 0)
	var load_material := StandardMaterial3D.new()
	load_material.albedo_color = Color("#c5a66b")
	load.material_override = load_material
	eastern_escort_marker.add_child(load)

func _start_eastern_escort_challenge() -> void:
	if campaign_chapter != 4 or not eastern_caravan_received:
		message_label.text = "برای آغاز مأموریت حفاظت از گذرگاه، ابتدا از کاروان نخست استقبال کن."
		return
	if eastern_escort_completed or eastern_escort_active:
		message_label.text = "این مأموریت قبلاً پایان یافته یا اکنون در جریان است."
		return
	for previous_raider in battle_units:
		if is_instance_valid(previous_raider):
			previous_raider.queue_free()
	battle_units.clear()
	eastern_escort_active = true
	eastern_escort_health = 100
	eastern_escort_wave = 1
	eastern_escort_defeated = 0
	_create_eastern_escort_marker()
	message_label.text = "مأموریت داستانی: سه دستهٔ مزاحم را عقب بران و ارابهٔ تدارکات را سالم نگه دار!"
	_spawn_eastern_escort_wave()
	_save_game(false)
	_update_hud()

func _spawn_eastern_escort_wave() -> void:
	var count := EASTERN_ESCORT_WAVES[eastern_escort_wave - 1]
	for index in range(count):
		var enemy := UnitScript.new() as CyrusRTSUnit
		enemy.is_player = false
		enemy.is_worker = false
		enemy.unit_role = "guard" if index % 3 == 0 else ("archer" if index % 3 == 1 else "infantry")
		add_child(enemy)
		enemy.position = Vector3(94.0 + float(index % 3) * 2.5, 0, -25.0 + float(index / 3) * 5.0)
		enemy.defeated.connect(_on_kingdom_battle_unit_defeated)
		enemy.set_siege_objective(Vector3(70, 0, -16), "eastern_escort")
		battle_units.append(enemy)
		enemy_units.append(enemy)

func damage_eastern_escort(amount: int) -> void:
	if not eastern_escort_active:
		return
	eastern_escort_health = maxi(0, eastern_escort_health - maxi(0, amount))
	if eastern_escort_health <= 0:
		eastern_escort_active = false
		message_label.text = "ارابهٔ تدارکات از دست رفت؛ مأموریت حفاظت از گذرگاه شکست خورد. می‌توانی دوباره تلاش کنی."
	_save_game(false)
	_update_hud()

func _spawn_kingdom_battle_units(amount: int) -> void:
	for i in range(amount):
		var enemy := UnitScript.new() as CyrusRTSUnit
		enemy.is_player = false
		enemy.unit_role = "guard" if i % 3 == 0 else ("archer" if i % 3 == 1 else "infantry")
		add_child(enemy)
		enemy.position = Vector3(88.0 + float(i % 3) * 3.0, 0, -4.0 + float(i / 3) * 5.0)
		enemy.defeated.connect(_on_kingdom_battle_unit_defeated)
		enemy.set_siege_objective(Vector3(112, 0, 28))
		battle_units.append(enemy)
		enemy_units.append(enemy)

func _battle_wave_start_total() -> int:
	var total := 0
	for i in range(battle_wave - 1):
		total += KINGDOM_BATTLE_WAVES[i]
	return total

func _on_kingdom_battle_unit_defeated(_unit: CyrusRTSUnit) -> void:
	if eastern_escort_active:
		eastern_escort_defeated = mini(EASTERN_ESCORT_TOTAL, eastern_escort_defeated + 1)
		var cleared_before := 0
		for index in range(eastern_escort_wave - 1):
			cleared_before += EASTERN_ESCORT_WAVES[index]
		var wave_end := cleared_before + EASTERN_ESCORT_WAVES[eastern_escort_wave - 1]
		if eastern_escort_defeated >= EASTERN_ESCORT_TOTAL:
			eastern_escort_active = false
			eastern_escort_completed = true
			if not eastern_escort_reward_claimed:
				wood += 20
				food += 20
				treasury += 10
				eastern_escort_reward_claimed = true
			message_label.text = "راه کاروان امن شد؛ هر سه دستهٔ مزاحم عقب نشستند و تدارکات مسیر به سلامت رسید."
		elif eastern_escort_defeated >= wave_end:
			eastern_escort_wave += 1
			battle_units.clear()
			message_label.text = "دستهٔ تازه‌ای به گذرگاه نزدیک می‌شود؛ از ارابهٔ تدارکات محافظت کن!"
			_spawn_eastern_escort_wave()
		_save_game(false)
		_update_hud()
		return
	if not battle_active:
		return
	battle_defeated = mini(KINGDOM_BATTLE_TOTAL, battle_defeated + 1)
	var wave_end := _battle_wave_start_total() + KINGDOM_BATTLE_WAVES[battle_wave - 1]
	if battle_defeated >= KINGDOM_BATTLE_TOTAL:
		battle_active = false
		convoy_active = false
		mission_step = 4
		message_label.text = "کاروان سالم از گذرگاه گذشت؛ هر سه موج عقب رانده شدند و مأموریت دفاعی با موفقیت پایان یافت."
	elif battle_defeated >= wave_end:
		battle_wave += 1
		battle_units.clear()
		message_label.text = "موج %d از راه رسید؛ دیده‌بانان نیروهای تازه‌ای را در گذرگاه گزارش می‌کنند!" % battle_wave
		_spawn_kingdom_battle_units(KINGDOM_BATTLE_WAVES[battle_wave - 1])
	_save_game(false)
	_update_hud()

func _spawn_unit(worker: bool, at: Vector3, hero: bool = false, role: String = "infantry") -> void:
	var unit := UnitScript.new() as CyrusRTSUnit
	unit.is_player = true
	unit.is_worker = worker
	unit.is_hero = hero
	unit.unit_role = role
	add_child(unit)
	unit.position = at
	units.append(unit)

func add_resource(kind: String, amount: int) -> void:
	match kind:
		"wood":
			wood += amount
			wood_gathered += amount
			if campaign_chapter == 0 and mission_step == 1 and wood_gathered >= 50:
				mission_step = 2
				message_label.text = "مرحلهٔ دوم کامل شد؛ حالا یک خانهٔ تازه برای مردم بساز."
			if campaign_chapter == 2 and mission_step == 1 and wood_gathered >= 100:
				mission_step = 2
				message_label.text = "چوب کافی فراهم شد؛ حالا جایگاه دیده‌بانی بساز."
			if campaign_chapter == 4 and mission_step == 1 and wood_gathered >= 120:
				mission_step = 2
				message_label.text = "چوب کافی فراهم شد؛ اکنون در کنار راه کاروان‌ها یک جایگاه دیده‌بانی بساز."
		"stone":
			stone += amount
			stone_gathered += amount
			if campaign_chapter == 1 and mission_step == 1 and stone_gathered >= 80:
				mission_step = 2
				message_label.text = "سنگ کافی فراهم شد؛ اکنون یک نیروی تازه آموزش بده."
			if campaign_chapter == 3 and mission_step == 1 and stone_gathered >= 140:
				mission_step = 2
				message_label.text = "سنگ کافی فراهم شد؛ اکنون تالار دیوان شاهی را بنا کن."
		"food": food += amount
	_save_game(false)
	_update_hud()

func _mission_text() -> String:
	if campaign_chapter == 4:
		match mission_step:
			0: return "فصل پنجم: با سه نفر از راهنمایان و ساکنان گذرگاه گفت‌وگو کن (%d/3)" % talked_to.size()
			1: return "فصل پنجم: ۱۲۰ واحد چوب برای آماده‌سازی پایگاه راه گردآوری کن (%d/120)" % wood_gathered
			2: return "فصل پنجم: در کنار مسیر کاروان‌ها یک جایگاه دیده‌بانی بساز (%d/1)" % maxi(0, watchposts_built - 1)
			_: return "فصل پنجم کامل شد؛ " + ("محمولهٔ نخستین کاروان تحویل گرفته شد؛ " + ("مأموریت حفاظت از گذرگاه نیز کامل شد." if eastern_escort_completed else ("حفاظت از ارابه در جریان است؛ موج %d از ۳." % eastern_escort_wave if eastern_escort_active else "برای حفاظت از ارابهٔ تدارکات کلید J را بزن.")) if eastern_caravan_received else ("کاروان رسیده است؛ برای استقبال کلید C را بزن." if eastern_caravan_arrived else "کاروان نخست در مسیر گذرگاه است."))
	if campaign_chapter == 1:
		match mission_step:
			0: return "فصل دوم: با دو نفر از ساکنان مسیر گفت‌وگو کن (%d/2)" % talked_to.size()
			1: return "فصل دوم: ۸۰ واحد سنگ از تپه‌ها گردآوری کن (%d/80)" % stone_gathered
			2: return "فصل دوم: یک نیروی تازه آموزش بده (%d/1)" % units_trained
			_: return "فصل دوم کامل شد؛ مسیر آبادی‌ها امن‌تر شده است."
	if campaign_chapter == 3:
		match mission_step:
			0: return "فصل چهارم: با سه نمایندهٔ شهر گفت‌وگو کن (%d/3)" % talked_to.size()
			1: return "فصل چهارم: ۱۴۰ واحد سنگ برای ساخت دیوان فراهم کن (%d/140)" % stone_gathered
			2: return "فصل چهارم: تالار دیوان شاهی را بنا کن (%d/1)" % royal_halls_built
			3: return "دفاع از کاروان: موج %d از ۳ | دشمنان: %d/%d | سلامت کاروان: %d%%" % [battle_wave, battle_defeated, KINGDOM_BATTLE_TOTAL, convoy_health]
			4: return "کاروان سالم از گذرگاه عبور کرد؛ مأموریت دفاعی با موفقیت انجام شد."
			5: return "کاروان آسیب دید و مأموریت دفاعی شکست خورد."
			_: return "فصل چهارم: گذرگاه شمالی امن شد؛ شهر و قلمرو در آرامش‌اند."
	if campaign_chapter == 2:
		match mission_step:
			0: return "فصل سوم: با دو نفر از مردم دژ و آبادی گفت‌وگو کن (%d/2)" % talked_to.size()
			1: return "فصل سوم: ۱۰۰ واحد چوب برای آبادانی گردآوری کن (%d/100)" % wood_gathered
			2: return "فصل سوم: یک جایگاه دیده‌بانی بساز (%d/1)" % watchposts_built
			_: return "فصل سوم کامل شد؛ آبادی‌ها برای روزهای آینده آماده‌ترند."
	match mission_step:
		0: return "مأموریت: با سه نفر از مردم روستا گفت‌وگو کن (%d/3)" % talked_to.size()
		1: return "مأموریت: ۵۰ واحد چوب گردآوری کن (%d/50)" % wood_gathered
		2: return "مأموریت: یک خانهٔ تازه بساز (%d/1)" % houses_built
		_: return "فصل نخست: اعتماد مردم روستا را به دست آوردی؛ ادامهٔ داستان در راه است."

func _update_hud() -> void:
	if hud_label == null:
		return
	if campaign_button != null and is_instance_valid(campaign_button):
		campaign_button.visible = (campaign_chapter < 3 and mission_step >= 3) or (campaign_chapter == 3 and mission_step == 4)
		campaign_button.disabled = false
		campaign_button.text = "ادامهٔ داستان: فصل پنجم — راه‌های شرقی" if campaign_chapter == 3 else ("ادامهٔ داستان: ورود به پادشاهی" if campaign_chapter == 2 else ("ادامهٔ داستان: ورود به جوانی" if campaign_chapter == 1 else "ادامهٔ داستان: ورود به نوجوانی"))
	var workers := 0
	var living_enemies := 0
	for enemy in enemy_units:
		if is_instance_valid(enemy):
			living_enemies += 1
	for unit in units:
		if unit.is_worker:
			workers += 1
	var age_label := "کارزارهای شرقی کوروش" if campaign_chapter == 4 else ("پادشاهی کوروش" if campaign_chapter >= 3 else ("جوانی کوروش" if campaign_chapter == 2 else ("نوجوانی کوروش" if campaign_chapter == 1 else "کودکی کوروش")))
	var season_label := " | فصل: %s | هوا: %s" % [SEASON_NAMES[season_index], WEATHER_NAMES.get(current_weather, "آفتابی")] if campaign_chapter >= 3 else ""
	var festival_label := " | جشن: %s" % FESTIVAL_NAMES.get(festival_id, "") if not festival_id.is_empty() else ""
	var delegation_label := " | هیئت‌ها: پذیرفته‌شده" if delegation_welcomed else (" | هیئت‌ها: آمادهٔ پذیرش (I)" if delegation_system != null and str(delegation_system.get("arrival_stage")) == "awaiting_welcome" else " | هیئت‌ها: در راه" if delegation_system != null else "")
	var city_label := " | جمعیت: %d | بازار: %d | انبار: %d | دیوان: %d | خزانه: %d | کاروان: %d | برداشت: %d | گفت‌وگو: %d%s" % [population, markets_built, granaries_built, royal_halls_built, treasury, ambient_trade_runs, ambient_harvests, social_interaction_count, festival_label + delegation_label] if campaign_chapter == 3 else ""
	var convoy_label := " | سلامت کاروان: %d%%" % convoy_health if battle_active else (" | سلامت ارابهٔ شرقی: %d%% | موج: %d/۳" % [eastern_escort_health, eastern_escort_wave] if eastern_escort_active else "")
	hud_label.text = "کوروش بزرگ | %s%s | چوب: %d | سنگ: %d | آذوقه: %d | کارگر: %d | نیرو: %d | دشمن: %d | انتخاب: %d%s%s\\n%s" % [age_label, season_label, wood, stone, food, workers, units.size() - workers, living_enemies, selected_units.size(), city_label, convoy_label, _mission_text()]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			zoom = max(18.0, zoom - 2.0)
			camera.size = zoom
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			zoom = min(66.0, zoom + 2.0)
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
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				_clear_selection()
				build_mode = ""
			KEY_E:
				_talk_to_nearest()
			KEY_C:
				_receive_eastern_caravan()
			KEY_J:
				_start_eastern_escort_challenge()
			KEY_H:
				build_mode = "house"
				message_label.text = "محل ساخت خانه را با کلیک چپ انتخاب کن. هزینه: 60 چوب"
			KEY_B:
				build_mode = "barracks"
				message_label.text = "محل ساخت سربازخانه را با کلیک چپ انتخاب کن. هزینه: 100 چوب و 60 سنگ"
			KEY_K:
				build_mode = "watchpost"
				message_label.text = "محل ساخت جایگاه دیده‌بانی را انتخاب کن. هزینه: 100 چوب و 40 سنگ"
			KEY_M:
				build_mode = "market"
				message_label.text = "محل ساخت بازار را انتخاب کن. هزینه: 120 چوب و 80 سنگ"
			KEY_G:
				build_mode = "granary"
				message_label.text = "محل ساخت انبار غله را انتخاب کن. هزینه: 90 چوب و 50 سنگ"
			KEY_N:
				build_mode = "royal_hall"
				message_label.text = "محل ساخت تالار دیوان شاهی را انتخاب کن. هزینه: 140 چوب و 140 سنگ"
			KEY_O:
				if campaign_chapter >= 3:
					province_panel.visible = not province_panel.visible
					_refresh_province_panel()
				else:
					message_label.text = "شورای قلمروها در فصل پادشاهی فعال می‌شود."
			KEY_V:
				if campaign_chapter >= 3:
					governance_panel.visible = not governance_panel.visible
					_ensure_governance_data()
					_refresh_governance_panel()
				else:
					message_label.text = "دیوان کشورداری در فصل پادشاهی فعال می‌شود."
			KEY_R:
				if campaign_chapter >= 3:
					empire_event_panel.visible = not empire_event_panel.visible
					_refresh_empire_event_panel()
				else:
					message_label.text = "رویدادهای شاهنشاهی در فصل پادشاهی فعال می‌شوند."
			KEY_I:
				if campaign_chapter >= 3:
					_welcome_delegations()
				else:
					message_label.text = "پذیرش هیئت‌ها در فصل پادشاهی فعال می‌شود."
			KEY_D:
				if campaign_chapter >= 3:
					diplomacy_panel.visible = not diplomacy_panel.visible
					_refresh_diplomacy_panel()
				else:
					message_label.text = "دیوان روابط خارجی در فصل پادشاهی فعال می‌شود."
			KEY_W:
				if campaign_chapter >= 3:
					warfare_panel.visible = not warfare_panel.visible
					_refresh_warfare_panel()
				else:
					message_label.text = "نقشهٔ قدرت و لشکرکشی در فصل پادشاهی فعال می‌شود."
			KEY_T:
				_train_unit("infantry")
			KEY_Y:
				_train_unit("archer")
			KEY_U:
				_train_unit("guard")
			KEY_F5:
				_save_game()
			KEY_F9:
				_load_game()
			KEY_1:
				_handle_control_group(1)
			KEY_2:
				_handle_control_group(2)
			KEY_3:
				_handle_control_group(3)
			KEY_4:
				_handle_control_group(4)
			KEY_Q:
				command_mode = "attack_move"
				message_label.text = "حمله‌-حرکت فعال شد؛ مقصد را با کلیک راست تعیین کن."
			KEY_P:
				command_mode = "patrol"
				message_label.text = "گشت فعال شد؛ نقطهٔ گشت را با کلیک راست تعیین کن."
			KEY_X:
				for unit in selected_units:
					unit.command_hold()
				command_mode = "move"
				message_label.text = "نیروهای انتخاب‌شده در موقعیت فعلی موضع گرفتند."
			KEY_F1:
				formation_mode = "line"
				message_label.text = "آرایش خطی انتخاب شد."
			KEY_F2:
				formation_mode = "column"
				message_label.text = "آرایش ستونی انتخاب شد."
			KEY_F3:
				formation_mode = "wedge"
				message_label.text = "آرایش گُوِه‌ای انتخاب شد."
	_update_hud()


func _seasonal_food_multiplier() -> float:
	var season_factors: Array[float] = [1.15, 0.9, 1.2, 0.8]
	var weather_factors: Dictionary = {"clear":1.0, "rain":1.15, "storm":0.85, "snow":0.85, "drought":0.7}
	return season_factors[clampi(season_index, 0, 3)] * float(weather_factors.get(current_weather, 1.0))

func _market_weather_multiplier() -> float:
	match current_weather:
		"storm": return 0.8
		"snow": return 0.9
		_: return 1.0

func _market_wood_yield() -> int:
	return roundi(markets_built * 6.0 * _market_weather_multiplier())

func _granary_food_yield() -> int:
	return roundi(granaries_built * 8.0 * _seasonal_food_multiplier())

func _advance_season_and_weather() -> void:
	var previous_season := season_index
	season_progress += 1
	var weather_options: Array = WEATHER_BY_SEASON[season_index]
	weather_index = (weather_index + 1) % weather_options.size()
	current_weather = str(weather_options[weather_index])
	if season_progress >= 4:
		season_index = (season_index + 1) % SEASON_NAMES.size()
		season_progress = 0
		weather_index = 0
		current_weather = str(WEATHER_BY_SEASON[season_index][0])
	if season_index != previous_season:
		if season_index == 0:
			_start_city_festival("nowruz")
		elif season_index == 2:
			_start_city_festival("mehrgan")
	_apply_seasonal_visuals()
	_update_ambient_city_behaviors()
	_update_hud()

func _apply_seasonal_visuals() -> void:
	if kingdom_ground_material == null and seasonal_light == null and seasonal_crop_materials.is_empty():
		return
	var ground_tints: Array[Color] = [Color("#9b8968"), Color("#a18b60"), Color("#9a7956"), Color("#89877d")]
	var crop_tints: Array[Color] = [Color("#6b873b"), Color("#a2a044"), Color("#9b713a"), Color("#77786d")]
	var light_tints: Array[Color] = [Color("#fff0d0"), Color("#ffe4bd"), Color("#f4d8b5"), Color("#dce4ef")]
	var tree_tints: Array[Color] = [Color("#294b27"), Color("#59602a"), Color("#755536"), Color("#777d79")]
	var energy_values: Array[float] = [1.55, 1.65, 1.35, 1.05]
	var season := clampi(season_index, 0, 3)
	var weather_tint := Color.WHITE
	match current_weather:
		"rain": weather_tint = Color(0.78, 0.86, 0.92)
		"storm": weather_tint = Color(0.62, 0.69, 0.78)
		"snow": weather_tint = Color(0.88, 0.92, 1.0)
		"drought": weather_tint = Color(1.0, 0.88, 0.68)
	if kingdom_ground_material != null:
		kingdom_ground_material.albedo_color = ground_tints[season] * weather_tint
	for crop_material in seasonal_crop_materials:
		if is_instance_valid(crop_material):
			crop_material.albedo_color = crop_tints[season] * weather_tint
	for tree_material in seasonal_tree_materials:
		if is_instance_valid(tree_material):
			var foliage_tint := tree_tints[season]
			if current_weather == "drought":
				foliage_tint = Color("#80683a")
			tree_material.albedo_color = foliage_tint * weather_tint
	var show_wet_ground := current_weather == "rain" or current_weather == "storm"
	var show_snow_cover := season == 3
	for wet_patch in wet_ground_surfaces:
		if is_instance_valid(wet_patch):
			wet_patch.visible = show_wet_ground
	for snow_patch in snow_ground_surfaces:
		if is_instance_valid(snow_patch):
			snow_patch.visible = show_snow_cover
	if seasonal_light != null and is_instance_valid(seasonal_light):
		seasonal_light.light_color = light_tints[season] * weather_tint
		seasonal_light.light_energy = energy_values[season] * (0.82 if current_weather == "storm" else (0.9 if current_weather == "rain" else 1.0)) * _daylight_factor()
	_configure_precipitation()

func _build_weather_particles() -> void:
	if campaign_chapter < 3:
		return
	weather_particles = GPUParticles3D.new()
	weather_particles.name = "SeasonalPrecipitation"
	weather_particles.amount = 360
	weather_particles.lifetime = 2.2
	weather_particles.preprocess = 1.0
	weather_particles.local_coords = true
	weather_particles.emitting = false
	weather_particles.visibility_aabb = AABB(Vector3(-90, -35, -90), Vector3(180, 70, 180))
	weather_process_material = ParticleProcessMaterial.new()
	weather_process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	weather_process_material.emission_box_extents = Vector3(82, 1, 72)
	weather_process_material.direction = Vector3(0.08, -1.0, 0.02)
	weather_process_material.spread = 4.0
	weather_process_material.gravity = Vector3(0, -1.5, 0)
	weather_process_material.initial_velocity_min = 18.0
	weather_process_material.initial_velocity_max = 25.0
	weather_process_material.scale_min = 0.8
	weather_process_material.scale_max = 1.15
	weather_particles.process_material = weather_process_material

	rain_particle_mesh = QuadMesh.new()
	rain_particle_mesh.size = Vector2(0.045, 0.72)
	rain_particle_material = StandardMaterial3D.new()
	rain_particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_particle_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	rain_particle_material.albedo_color = Color(0.62, 0.78, 0.9, 0.72)
	rain_particle_mesh.material = rain_particle_material

	snow_particle_mesh = QuadMesh.new()
	snow_particle_mesh.size = Vector2(0.16, 0.16)
	snow_particle_material = StandardMaterial3D.new()
	snow_particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	snow_particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	snow_particle_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	snow_particle_material.albedo_color = Color(0.92, 0.96, 1.0, 0.9)
	snow_particle_mesh.material = snow_particle_material
	add_child(weather_particles)
	_configure_precipitation()

func _configure_precipitation() -> void:
	if weather_particles == null or not is_instance_valid(weather_particles):
		return
	if camera != null and is_instance_valid(camera):
		weather_particles.position = camera.position + Vector3(0, 20, 0)
	match current_weather:
		"rain":
			weather_particles.amount = 300
			weather_particles.lifetime = 2.2
			weather_process_material.direction = Vector3(0.08, -1.0, 0.02)
			weather_process_material.spread = 4.0
			weather_process_material.gravity = Vector3(0, -1.5, 0)
			weather_process_material.initial_velocity_min = 18.0
			weather_process_material.initial_velocity_max = 25.0
			weather_particles.draw_pass_1 = rain_particle_mesh
			weather_particles.emitting = true
		"storm":
			weather_particles.amount = 460
			weather_particles.lifetime = 1.8
			weather_process_material.direction = Vector3(0.32, -1.0, 0.04)
			weather_process_material.spread = 8.0
			weather_process_material.gravity = Vector3(0, -2.0, 0)
			weather_process_material.initial_velocity_min = 25.0
			weather_process_material.initial_velocity_max = 34.0
			weather_particles.draw_pass_1 = rain_particle_mesh
			weather_particles.emitting = true
		"snow":
			weather_particles.amount = 190
			weather_particles.lifetime = 5.5
			weather_process_material.direction = Vector3(0.12, -1.0, 0.03)
			weather_process_material.spread = 24.0
			weather_process_material.gravity = Vector3(0, -1.4, 0)
			weather_process_material.initial_velocity_min = 1.4
			weather_process_material.initial_velocity_max = 3.2
			weather_particles.draw_pass_1 = snow_particle_mesh
			weather_particles.emitting = true
		_:
			weather_particles.emitting = false

func _process(delta: float) -> void:
	if campaign_chapter == 4:
		_update_eastern_caravan(delta)
	if campaign_chapter >= 3:
		ambient_behavior_clock += delta
		if ambient_behavior_clock >= 0.5:
			ambient_behavior_clock = 0.0
			_update_ambient_city_behaviors()
		social_interaction_clock += delta
		if social_interaction_clock >= 2.5:
			social_interaction_clock = 0.0
			_try_city_social_interaction()
		if festival_time_remaining > 0.0:
			_update_festival_animations(delta)
			festival_time_remaining = maxf(0.0, festival_time_remaining - delta)
			if festival_time_remaining == 0.0 and not festival_id.is_empty():
				_end_city_festival()
		day_night_elapsed += delta
		if day_night_elapsed >= 0.35:
			day_night_elapsed = 0.0
			day_clock = fposmod(day_clock + 0.00035, 1.0)
			if seasonal_light != null and is_instance_valid(seasonal_light):
				var daylight := _daylight_factor()
				var base_energy: float = [1.55, 1.65, 1.35, 1.05][clampi(season_index, 0, 3)]
				seasonal_light.light_energy = base_energy * daylight * (0.82 if current_weather == "storm" else (0.9 if current_weather == "rain" else 1.0))
			_update_city_lighting()
		economy_clock += delta
		if economy_clock >= 12.0:
			economy_clock = 0.0
			_advance_season_and_weather()
			wood += _market_wood_yield()
			food += _granary_food_yield()
			_apply_diplomatic_economy()
			_governance_tick()
			if food >= 20 and population < 500:
				food -= 20
				population += 1
			_save_game(false)
			_update_hud()
	for i in range(units.size() - 1, -1, -1):
		if not is_instance_valid(units[i]):
			units.remove_at(i)
	for i in range(enemy_units.size() - 1, -1, -1):
		if not is_instance_valid(enemy_units[i]):
			enemy_units.remove_at(i)
	for i in range(battle_units.size() - 1, -1, -1):
		if not is_instance_valid(battle_units[i]):
			battle_units.remove_at(i)
	for i in range(selected_units.size() - 1, -1, -1):
		if not is_instance_valid(selected_units[i]):
			selected_units.remove_at(i)
	if weather_particles != null and is_instance_valid(weather_particles) and camera != null:
		weather_particles.position = camera.position + Vector3(0, 20, 0)
	var move := Vector3(touch_pan.x, 0, touch_pan.y)
	if Input.is_key_pressed(KEY_W): move.z -= 1
	if Input.is_key_pressed(KEY_S): move.z += 1
	if Input.is_key_pressed(KEY_A): move.x -= 1
	if Input.is_key_pressed(KEY_D): move.x += 1
	if move.length() > 0:
		camera.position += move.normalized() * camera_speed * delta
	var camera_limit := 124.0 if campaign_chapter >= 3 else (100.0 if campaign_chapter == 2 else (86.0 if campaign_chapter == 1 else 62.0))
	camera.position.x = clamp(camera.position.x, -camera_limit, camera_limit)
	camera.position.z = clamp(camera.position.z, -camera_limit, camera_limit)

func _ground_point(screen: Vector2) -> Vector3:
	var origin := camera.project_ray_origin(screen)
	var direction := camera.project_ray_normal(screen)
	var hit = Plane(Vector3.UP, 0.0).intersects_ray(origin, direction)
	return hit if hit != null else Vector3.ZERO

func _select_at(screen: Vector2) -> void:
	if touch_command_mode != "":
		var requested_mode := touch_command_mode
		touch_command_mode = ""
		_command_selected(screen, requested_mode)
		return
	if build_mode != "":
		_place_building(_ground_point(screen))
		return
	var best_npc: CyrusVillageNPC = null
	var npc_dist := 34.0
	for npc in npcs:
		if not is_instance_valid(npc):
			continue
		var projected_npc := camera.unproject_position(npc.global_position + Vector3.UP)
		var d := projected_npc.distance_to(screen)
		if d < npc_dist:
			npc_dist = d
			best_npc = npc
	if best_npc != null:
		_record_npc_conversation(best_npc)
		return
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


func _record_npc_conversation(npc: CyrusVillageNPC) -> void:
	message_label.text = npc.speak()
	if not talked_to.has(npc.character_name):
		talked_to[npc.character_name] = true
		var required_talks := 3 if campaign_chapter == 0 or campaign_chapter == 3 or campaign_chapter == 4 else 2
		if mission_step == 0 and talked_to.size() >= required_talks:
			mission_step = 1
			var next_task := "۱۴۰ واحد سنگ برای ساخت دیوان فراهم کن." if campaign_chapter == 3 else ("۱۲۰ واحد چوب برای آماده‌سازی پایگاه راه گردآوری کن." if campaign_chapter == 4 else ("۱۰۰ واحد چوب برای جایگاه دیده‌بانی گردآوری کن." if campaign_chapter == 2 else ("۸۰ واحد سنگ از تپه‌ها گردآوری کن." if campaign_chapter == 1 else "برای آبادانی روستا ۵۰ واحد چوب گردآوری کن.")))
			message_label.text += "\\nمأموریت تازه: " + next_task
	_save_game(false)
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

func _command_selected(screen: Vector2, requested_mode: String = "") -> void:
	if requested_mode == "":
		requested_mode = command_mode
	if selected_units.is_empty():
		return
	var enemy_target: CyrusRTSUnit = null
	var enemy_screen_distance := 38.0
	for enemy in enemy_units:
		if not is_instance_valid(enemy):
			continue
		var projected := camera.unproject_position(enemy.global_position + Vector3.UP)
		var d := projected.distance_to(screen)
		if d < enemy_screen_distance:
			enemy_screen_distance = d
			enemy_target = enemy
	if enemy_target != null:
		if requested_mode == "move":
			enemy_target = null
		else:
			for unit in selected_units:
				unit.command_attack(enemy_target)
			message_label.text = "فرمان درگیری صادر شد."
			return
	elif requested_mode == "attack":
		message_label.text = "هدف دشمنی در این نقطه پیدا نشد."
		return
	var point := _ground_point(screen)
	var closest: CyrusResourceNode = null
	var closest_distance := 5.5
	for node in resources_nodes:
		if not is_instance_valid(node):
			continue
		var d := Vector2(node.global_position.x - point.x, node.global_position.z - point.z).length()
		if d < closest_distance:
			closest_distance = d
			closest = node
	if closest != null and requested_mode == "move":
		var assigned_workers := 0
		for unit in selected_units:
			if unit.is_worker:
				unit.command_gather(closest)
				assigned_workers += 1
		if assigned_workers > 0:
			message_label.text = "%d کارگر برای گردآوری %s اعزام شدند." % [assigned_workers, _resource_name(closest.resource_type)]
			return
	for i in range(selected_units.size()):
		var offset := Vector3.ZERO
		var center := float(selected_units.size() - 1) * 0.5
		match formation_mode:
			"column":
				offset = Vector3(0, 0, float(i) * 1.6)
			"wedge":
				offset = Vector3((float(i) - center) * 1.5, 0, abs(float(i) - center) * 1.0)
			_:
				offset = Vector3((float(i) - center) * 1.7, 0, 0)
		if requested_mode == "attack_move":
			selected_units[i].command_attack_move(point + offset)
		elif requested_mode == "patrol":
			selected_units[i].command_patrol(point + offset)
		else:
			selected_units[i].command_move(point + offset)
	command_mode = "move"
	message_label.text = "فرمان حمله‌-حرکت صادر شد." if requested_mode == "attack_move" else ("مسیر گشت تعیین شد." if requested_mode == "patrol" else "فرمان حرکت صادر شد.")
	_update_hud()

func _resource_name(kind: String) -> String:
	match kind:
		"wood": return "چوب"
		"stone": return "سنگ"
		_: return "آذوقه"

func _place_building(point: Vector3) -> void:
	if build_mode == "house":
		if wood < 60:
			message_label.text = "چوب کافی برای ساخت خانه نداری."
			return
		wood -= 60
		_add_player_structure("house", point)
		houses_built += 1
		if campaign_chapter == 0 and mission_step == 2:
			mission_step = 3
	elif build_mode == "barracks":
		if wood < 100 or stone < 60:
			message_label.text = "برای سربازخانه به 100 چوب و 60 سنگ نیاز داری."
			return
		wood -= 100
		stone -= 60
		_add_player_structure("barracks", point)
	elif build_mode == "watchpost":
		if wood < 100 or stone < 40:
			message_label.text = "برای جایگاه دیده‌بانی به 100 چوب و 40 سنگ نیاز داری."
			return
		wood -= 100
		stone -= 40
		_add_player_structure("watchpost", point)
		watchposts_built += 1
		if campaign_chapter == 2 and mission_step == 2:
			mission_step = 3
			message_label.text = "مأموریت فصل سوم کامل شد؛ جایگاه دیده‌بانی برپا شد."
		if campaign_chapter == 4 and mission_step == 2:
			mission_step = 3
			message_label.text = "فصل پنجم کامل شد؛ پایگاه راه‌های شرقی آماده است."
	elif build_mode == "market":
		if wood < 120 or stone < 80:
			message_label.text = "برای بازار به 120 چوب و 80 سنگ نیاز داری."
			return
		wood -= 120
		stone -= 80
		markets_built += 1
		_add_player_structure("market", point)
	elif build_mode == "granary":
		if wood < 90 or stone < 50:
			message_label.text = "برای انبار غله به 90 چوب و 50 سنگ نیاز داری."
			return
		wood -= 90
		stone -= 50
		granaries_built += 1
		_add_player_structure("granary", point)
	elif build_mode == "royal_hall":
		if campaign_chapter < 3:
			message_label.text = "این سازه در فصل پادشاهی در دسترس است."
			return
		if royal_halls_built > 0:
			message_label.text = "تالار دیوان شاهی پیش‌تر ساخته شده است."
			return
		if wood < 140 or stone < 140:
			message_label.text = "برای تالار دیوان به 140 چوب و 140 سنگ نیاز داری."
			return
		wood -= 140
		stone -= 140
		royal_halls_built += 1
		_add_player_structure("royal_hall", point)
		if mission_step == 2:
			mission_step = 3
			message_label.text = "دیوان شاهی برپا شد؛ دیده‌بانان از نزدیک شدن نیرویی به گذرگاه شمالی خبر می‌دهند!"
			_start_kingdom_battle()
	build_mode = ""
	if campaign_chapter == 3 and mission_step == 3 and battle_active:
		message_label.text = "دیوان ساخته شد؛ نبرد گذرگاه شمالی آغاز شده است!"
	else:
		message_label.text = "ساختمان ساخته شد."
	_save_game()
	_update_hud()

func _train_unit(role: String = "infantry") -> void:
	var food_cost := 45 if role == "infantry" else (55 if role == "archer" else 65)
	var wood_cost := 0 if role == "infantry" else (20 if role == "archer" else 15)
	var stone_cost := 0 if role != "guard" else 20
	if food < food_cost or wood < wood_cost or stone < stone_cost:
		message_label.text = "منابع کافی نیست؛ هزینه: %d آذوقه، %d چوب، %d سنگ." % [food_cost, wood_cost, stone_cost]
		return
	food -= food_cost
	wood -= wood_cost
	stone -= stone_cost
	_spawn_unit(false, Vector3(camera.position.x + 3.0, 0, camera.position.z + 3.0), false, role)
	units_trained += 1
	if campaign_chapter == 1 and mission_step == 2:
		mission_step = 3
		message_label.text = "مأموریت فصل دوم کامل شد؛ نیروی تازه به گروه پیوست."
	else:
		message_label.text = "%s آموزش دید و به گروه تو پیوست." % ("کماندار" if role == "archer" else ("نگهبان زره‌پوش" if role == "guard" else "پیاده‌نظام"))
	_save_game()
	_update_hud()

func _talk_to_nearest() -> void:
	if selected_units.is_empty():
		message_label.text = "برای گفت‌وگو ابتدا یک واحد را انتخاب کن."
		return
	var speaker := selected_units[0]
	var closest: CyrusVillageNPC = null
	var distance := 6.0
	for npc in npcs:
		if not is_instance_valid(npc):
			continue
		var d := speaker.global_position.distance_to(npc.global_position)
		if d < distance:
			distance = d
			closest = npc
	if closest == null:
		message_label.text = "هیچ شخصیت نزدیکی برای گفت‌وگو نیست."
	else:
		message_label.text = closest.speak()

func _clear_selection() -> void:
	for unit in selected_units:
		unit.set_selected(false)
	selected_units.clear()
	_update_hud()

func _advance_campaign() -> void:
	if campaign_chapter >= 4:
		return
	if campaign_chapter == 3 and mission_step != 4:
		return
	if campaign_chapter < 3 and mission_step < 3:
		return
	campaign_chapter += 1
	markets_built = 0
	granaries_built = 0
	royal_halls_built = 0
	built_structures.clear()
	if campaign_chapter >= 3:
		population = 120
	mission_step = 0
	wood_gathered = 0
	stone_gathered = 0
	units_trained = 0
	houses_built = 0
	watchposts_built = 0
	talked_to.clear()
	wood = 160
	stone = 110
	food = 150
	_save_game(false)
	get_tree().change_scene_to_file("res://scenes/world.tscn")

func _generate_empire_event() -> void:
	var event_index := int(floor(float(governance_cycle) / 3.0 - 1.0)) % EMPIRE_EVENTS.size()
	var event: Dictionary = EMPIRE_EVENTS[event_index].duplicate(true)
	event["province_index"] = int(floor(float(governance_cycle) / 3.0 - 1.0)) % provinces.size()
	active_empire_event = event
	var province_name := str(provinces[int(event["province_index"])].get("name", "قلمرو"))
	message_label.text = "رویداد تازه: %s در %s. کلید R برای بررسی." % [event["title"], province_name]
	_refresh_empire_event_panel()

func _refresh_empire_event_panel() -> void:
	if empire_event_panel == null or not is_instance_valid(empire_event_panel): return
	for child in empire_event_choices.get_children():
		child.queue_free()
	if active_empire_event.is_empty():
		empire_event_title.text = "رویدادهای شاهنشاهی"
		empire_event_description.text = "رویداد فعالی وجود ندارد. رویدادهای تازه در چرخه‌های اقتصادی رخ می‌دهند."
		return
	empire_event_title.text = str(active_empire_event.get("title", "رویداد شاهنشاهی"))
	var province_index := int(active_empire_event.get("province_index", 0))
	var province_name := str(provinces[province_index].get("name", "قلمرو")) if province_index >= 0 and province_index < provinces.size() else "قلمرو"
	empire_event_description.text = "%s\nقلمرو درگیر: %s" % [active_empire_event.get("description", ""), province_name]
	var choice_a := Button.new()
	choice_a.text = str(active_empire_event.get("choice_a", "گزینهٔ نخست"))
	choice_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice_a.pressed.connect(func(): _resolve_empire_event(true))
	empire_event_choices.add_child(choice_a)
	var choice_b := Button.new()
	choice_b.text = str(active_empire_event.get("choice_b", "گزینهٔ دوم"))
	choice_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice_b.pressed.connect(func(): _resolve_empire_event(false))
	empire_event_choices.add_child(choice_b)

func _resolve_empire_event(choose_a: bool) -> void:
	if active_empire_event.is_empty(): return
	var event_id := str(active_empire_event.get("id", ""))
	var index := int(active_empire_event.get("province_index", 0))
	if index < 0 or index >= provinces.size(): index = 0
	var p: Dictionary = provinces[index]
	match event_id:
		"drought":
			if choose_a:
				if food < 30:
					message_label.text = "برای توزیع آذوقه به ۳۰ غذا نیاز داری."
					return
				food -= 30
				p["satisfaction"] = mini(100, int(p.get("satisfaction", 50)) + 12)
				p["unrest"] = maxi(0, int(p.get("unrest", 0)) - 10)
			else:
				treasury += 12
				p["prosperity"] = maxi(0, int(p.get("prosperity", 50)) - 8)
				p["satisfaction"] = maxi(0, int(p.get("satisfaction", 50)) - 8)
		"trade_boom":
			if choose_a:
				if wood < 20:
					message_label.text = "برای سرمایه‌گذاری به ۲۰ چوب نیاز داری."
					return
				wood -= 20
				p["prosperity"] = mini(100, int(p.get("prosperity", 50)) + 15)
				treasury += 10
			else:
				treasury += 35
				p["satisfaction"] = maxi(0, int(p.get("satisfaction", 50)) - 4)
		"migration":
			if choose_a:
				if food < 25:
					message_label.text = "برای پشتیبانی از خانواده‌ها به ۲۵ غذا نیاز داری."
					return
				food -= 25
				population = mini(500, population + 8)
				p["satisfaction"] = mini(100, int(p.get("satisfaction", 50)) + 8)
				p["prosperity"] = mini(100, int(p.get("prosperity", 50)) + 5)
			else:
				p["satisfaction"] = maxi(0, int(p.get("satisfaction", 50)) - 6)
				p["prosperity"] = maxi(0, int(p.get("prosperity", 50)) - 4)
		"festival":
			if choose_a:
				if food < 20:
					message_label.text = "برای برگزاری جشن به ۲۰ غذا نیاز داری."
					return
				food -= 20
				p["satisfaction"] = mini(100, int(p.get("satisfaction", 50)) + 10)
				p["unrest"] = maxi(0, int(p.get("unrest", 0)) - 8)
				_start_city_festival("harvest")
			else:
				treasury += 8
	p["stability"] = clampi(int(p.get("satisfaction", 50)) - int(p.get("unrest", 0)) / 4, 0, 100)
	provinces[index] = p
	active_empire_event.clear()
	empire_event_cooldown = 2
	_refresh_empire_event_panel()
	_refresh_governance_panel()
	_update_hud()
	_save_game(false)

func _save_game(show_message: bool = true) -> void:
	var save := ConfigFile.new()
	save.set_value("economy", "wood", wood)
	save.set_value("economy", "stone", stone)
	save.set_value("economy", "food", food)
	save.set_value("campaign", "chapter", campaign_chapter)
	save.set_value("story", "stone_gathered", stone_gathered)
	save.set_value("story", "units_trained", units_trained)
	save.set_value("story", "mission_step", mission_step)
	save.set_value("story", "wood_gathered", wood_gathered)
	save.set_value("story", "houses_built", houses_built)
	save.set_value("story", "watchposts_built", watchposts_built)
	save.set_value("story", "talked_to", talked_to)
	save.set_value("eastern_route", "caravan_progress", eastern_caravan_progress)
	save.set_value("eastern_route", "caravan_arrived", eastern_caravan_arrived)
	save.set_value("eastern_route", "caravan_received", eastern_caravan_received)
	save.set_value("eastern_escort", "active", eastern_escort_active)
	save.set_value("eastern_escort", "completed", eastern_escort_completed)
	save.set_value("eastern_escort", "reward_claimed", eastern_escort_reward_claimed)
	save.set_value("eastern_escort", "health", eastern_escort_health)
	save.set_value("eastern_escort", "wave", eastern_escort_wave)
	save.set_value("eastern_escort", "defeated", eastern_escort_defeated)
	save.set_value("city", "markets_built", markets_built)
	save.set_value("city", "granaries_built", granaries_built)
	save.set_value("city", "royal_halls_built", royal_halls_built)
	save.set_value("city", "population", population)
	save.set_value("city", "built_structures", built_structures)
	save.set_value("city", "ambient_trade_runs", ambient_trade_runs)
	save.set_value("city", "ambient_harvests", ambient_harvests)
	save.set_value("city", "ambient_patrol_rounds", ambient_patrol_rounds)
	save.set_value("city", "social_interaction_count", social_interaction_count)
	save.set_value("city", "festival_id", festival_id)
	save.set_value("city", "festival_time_remaining", festival_time_remaining)
	save.set_value("city", "festival_count", festival_count)
	save.set_value("city", "delegation_stage", str(delegation_system.get("arrival_stage")) if delegation_system != null else "travelling")
	save.set_value("city", "delegation_clock", float(delegation_system.get("route_clock")) if delegation_system != null else 0.0)
	save.set_value("city", "delegation_welcomed", delegation_welcomed)
	save.set_value("city", "delegation_reward_claimed", delegation_reward_claimed)
	save.set_value("climate", "season_index", season_index)
	save.set_value("climate", "season_progress", season_progress)
	save.set_value("climate", "weather_index", weather_index)
	save.set_value("climate", "weather", current_weather)
	save.set_value("battle", "active", battle_active)
	save.set_value("battle", "defeated", battle_defeated)
	save.set_value("battle", "wave", battle_wave)
	save.set_value("battle", "convoy_health", convoy_health)
	save.set_value("battle", "convoy_active", convoy_active)
	save.set_value("empire", "provinces", provinces)
	save.set_value("empire", "treasury", treasury)
	save.set_value("empire", "governance_cycle", governance_cycle)
	save.set_value("empire", "active_event", active_empire_event)
	save.set_value("empire", "event_cooldown", empire_event_cooldown)
	save.set_value("diplomacy", "states", diplomacy)
	save.set_value("diplomacy", "reinforcements_spawned", allied_reinforcements_spawned)
	save.set_value("warfare", "active_campaign_war", active_campaign_war)
	save.set_value("warfare", "last_war_result", last_war_result)
	var positions: Array[Vector3] = []
	for unit in units:
		if is_instance_valid(unit):
			positions.append(unit.global_position)
	save.set_value("army", "player_positions", positions)
	var error := save.save("user://cyrus_save.cfg")
	if error == OK and show_message:
		message_label.text = "بازی ذخیره شد."

func _load_game() -> void:
	var save := ConfigFile.new()
	var error := save.load("user://cyrus_save.cfg")
	if error != OK:
		return
	wood = int(save.get_value("economy", "wood", wood))
	stone = int(save.get_value("economy", "stone", stone))
	food = int(save.get_value("economy", "food", food))
	mission_step = int(save.get_value("story", "mission_step", mission_step))
	wood_gathered = int(save.get_value("story", "wood_gathered", wood_gathered))
	stone_gathered = int(save.get_value("story", "stone_gathered", stone_gathered))
	units_trained = int(save.get_value("story", "units_trained", units_trained))
	houses_built = int(save.get_value("story", "houses_built", houses_built))
	watchposts_built = int(save.get_value("story", "watchposts_built", watchposts_built))
	talked_to = save.get_value("story", "talked_to", talked_to)
	eastern_caravan_progress = clampf(float(save.get_value("eastern_route", "caravan_progress", eastern_caravan_progress)), 0.0, 1.0)
	eastern_caravan_arrived = bool(save.get_value("eastern_route", "caravan_arrived", eastern_caravan_arrived))
	eastern_caravan_received = bool(save.get_value("eastern_route", "caravan_received", eastern_caravan_received))
	eastern_escort_active = bool(save.get_value("eastern_escort", "active", false))
	eastern_escort_completed = bool(save.get_value("eastern_escort", "completed", false))
	eastern_escort_reward_claimed = bool(save.get_value("eastern_escort", "reward_claimed", false))
	eastern_escort_health = clampi(int(save.get_value("eastern_escort", "health", 100)), 0, 100)
	eastern_escort_wave = clampi(int(save.get_value("eastern_escort", "wave", 1)), 1, EASTERN_ESCORT_WAVES.size())
	eastern_escort_defeated = clampi(int(save.get_value("eastern_escort", "defeated", 0)), 0, EASTERN_ESCORT_TOTAL)
	if campaign_chapter == 4 and eastern_caravan != null and is_instance_valid(eastern_caravan):
		eastern_caravan_progress = 1.0 if eastern_caravan_arrived or eastern_caravan_received else eastern_caravan_progress
		eastern_caravan.position.x = lerpf(-101.0, 99.0, eastern_caravan_progress)
		eastern_caravan.visible = not eastern_caravan_received
	markets_built = int(save.get_value("city", "markets_built", markets_built))
	granaries_built = int(save.get_value("city", "granaries_built", granaries_built))
	royal_halls_built = int(save.get_value("city", "royal_halls_built", royal_halls_built))
	population = int(save.get_value("city", "population", population))
	built_structures = save.get_value("city", "built_structures", [])
	ambient_trade_runs = int(save.get_value("city", "ambient_trade_runs", ambient_trade_runs))
	ambient_harvests = int(save.get_value("city", "ambient_harvests", ambient_harvests))
	ambient_patrol_rounds = int(save.get_value("city", "ambient_patrol_rounds", ambient_patrol_rounds))
	social_interaction_count = int(save.get_value("city", "social_interaction_count", social_interaction_count))
	festival_id = str(save.get_value("city", "festival_id", festival_id))
	if not FESTIVAL_NAMES.has(festival_id): festival_id = ""
	festival_time_remaining = maxf(0.0, float(save.get_value("city", "festival_time_remaining", festival_time_remaining)))
	festival_count = int(save.get_value("city", "festival_count", festival_count))
	delegation_welcomed = bool(save.get_value("city", "delegation_welcomed", false))
	delegation_reward_claimed = bool(save.get_value("city", "delegation_reward_claimed", delegation_welcomed))
	if delegation_system != null:
		delegation_system.call("restore_state", str(save.get_value("city", "delegation_stage", "travelling")), float(save.get_value("city", "delegation_clock", 0.0)), delegation_welcomed)
	season_index = clampi(int(save.get_value("climate", "season_index", season_index)), 0, SEASON_NAMES.size() - 1)
	season_progress = clampi(int(save.get_value("climate", "season_progress", season_progress)), 0, 3)
	weather_index = maxi(0, int(save.get_value("climate", "weather_index", weather_index)))
	current_weather = str(save.get_value("climate", "weather", current_weather))
	_restore_player_structures()
	battle_active = bool(save.get_value("battle", "active", false))
	battle_defeated = int(save.get_value("battle", "defeated", 0))
	battle_wave = clampi(int(save.get_value("battle", "wave", 1)), 1, KINGDOM_BATTLE_WAVES.size())
	convoy_health = clampi(int(save.get_value("battle", "convoy_health", 100)), 0, 100)
	convoy_active = bool(save.get_value("battle", "convoy_active", battle_active))
	if eastern_escort_active:
		_create_eastern_escort_marker()
	if battle_active and not is_instance_valid(convoy_marker):
		_create_convoy_marker()
	elif not battle_active and is_instance_valid(convoy_marker):
		convoy_marker.queue_free()
	for battle_unit in battle_units:
		if is_instance_valid(battle_unit):
			battle_unit.queue_free()
	battle_units.clear()
	if battle_active:
		var remaining_in_wave := KINGDOM_BATTLE_WAVES[battle_wave - 1] - (battle_defeated - _battle_wave_start_total())
		_spawn_kingdom_battle_units(maxi(0, remaining_in_wave))
	elif eastern_escort_active:
		for escort_enemy in battle_units:
			if is_instance_valid(escort_enemy):
				escort_enemy.queue_free()
		battle_units.clear()
		var escort_cleared := 0
		for index in range(eastern_escort_wave - 1):
			escort_cleared += EASTERN_ESCORT_WAVES[index]
		_spawn_eastern_escort_wave()
		var expected_remaining := EASTERN_ESCORT_WAVES[eastern_escort_wave - 1] - (eastern_escort_defeated - escort_cleared)
		while battle_units.size() > maxi(0, expected_remaining):
			var extra_enemy = battle_units.pop_back()
			if is_instance_valid(extra_enemy):
				extra_enemy.queue_free()
	provinces = save.get_value("empire", "provinces", provinces)
	treasury = int(save.get_value("empire", "treasury", treasury))
	governance_cycle = int(save.get_value("empire", "governance_cycle", governance_cycle))
	active_empire_event = save.get_value("empire", "active_event", {})
	empire_event_cooldown = int(save.get_value("empire", "event_cooldown", 0))
	_ensure_governance_data()
	diplomacy = save.get_value("diplomacy", "states", diplomacy)
	allied_reinforcements_spawned = bool(save.get_value("diplomacy", "reinforcements_spawned", false))
	active_campaign_war = save.get_value("warfare", "active_campaign_war", {})
	last_war_result = str(save.get_value("warfare", "last_war_result", last_war_result))
	if battle_active and allied_reinforcements_spawned:
		_spawn_allied_reinforcements(false, true)
	_refresh_province_panel()
	_refresh_diplomacy_panel()
	_refresh_warfare_panel()
	_refresh_governance_panel()
	_refresh_empire_event_panel()
	_apply_seasonal_visuals()
	_clear_city_festival_visuals()
	_restore_city_festival_visuals()
	var positions: Array = save.get_value("army", "player_positions", [])
	for i in range(mini(positions.size(), units.size())):
		if positions[i] is Vector3:
			units[i].global_position = positions[i]
	_update_hud()


func _on_delegation_ceremony_completed(_delegation_id: String) -> void:
	delegation_welcomed = true
	if not delegation_reward_claimed:
		treasury += 24
		for i in range(diplomacy.size()):
			diplomacy[i]["relation"] = mini(100, int(diplomacy[i].get("relation", 50)) + 4)
		delegation_reward_claimed = true
	message_label.text = "مراسم پذیرش پایان یافت؛ پیشکش‌ها به خزانه رسید و رابطهٔ دربارها بهبود یافت."
	_save_game(false)
	_update_hud()

func _welcome_delegations() -> void:
	if delegation_system == null:
		return
	var result: Dictionary = delegation_system.call("welcome")
	message_label.text = str(result.get("message", ""))
	if not bool(result.get("ok", false)):
		_update_hud()

func _handle_control_group(number: int) -> void:
	if Input.is_key_pressed(KEY_CTRL):
		var saved: Array[CyrusRTSUnit] = []
		for unit in selected_units:
			if is_instance_valid(unit):
				saved.append(unit)
		control_groups[number] = saved
		message_label.text = "گروه فرماندهی %d ذخیره شد." % number
		return
	_clear_selection()
	var saved_group: Array = control_groups.get(number, [])
	for unit in saved_group:
		if is_instance_valid(unit):
			selected_units.append(unit)
			unit.set_selected(true)
	message_label.text = "گروه فرماندهی %d انتخاب شد." % number
	_update_hud()
