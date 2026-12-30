extends SceneTree

var failed := false

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("SMOKE TEST FAILED: " + message)

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var world = load("res://scenes/world.tscn").instantiate()
	world.set("campaign_chapter", 3)
	root.add_child(world)
	await process_frame

	_expect(world.get("npcs").size() == 5, "Kingdom map should spawn five named city NPCs")
	_expect(world.get("resources_nodes").size() >= 7, "Kingdom map should expose resource nodes")
	_expect(world.call("_mission_text").contains("فصل چهارم"), "Kingdom chapter mission text should be active")
	_expect(world.get("provinces").size() == 3, "Kingdom chapter should provide three abstract territories")
	world.set("food", 50)
	world.call("_support_province", 0)
	_expect(world.get("food") == 20, "Province support should spend food")
	_expect(world.get("provinces")[0]["stability"] == 82, "Province support should improve stability")

	world.set("wood", 200)
	world.set("stone", 200)
	world.set("mission_step", 2)
	world.set("build_mode", "royal_hall")
	world.call("_place_building", Vector3(0, 0, 0))
	_expect(world.get("royal_halls_built") == 1, "Royal hall should be constructible")
	_expect(world.get("built_structures").size() == 1, "Constructed structures should be recorded for saving")
	world.call("_load_game")
	_expect(world.get("player_buildings_root").get_child_count() == 3, "One constructed building should recreate its body, roof and sign")
	world.call("_load_game")
	_expect(world.get("player_buildings_root").get_child_count() == 3, "Repeated loading should not duplicate constructed buildings")
	_expect(world.get("mission_step") == 3, "Building the royal hall should unlock the kingdom battle")
	_expect(world.get("battle_active") == true, "Building the royal hall should start the northern passage battle")
	_expect(world.get("battle_units").size() == 4, "The first battle wave should spawn four enemies")
	var first_battle_enemy = world.get("battle_units")[0]
	first_battle_enemy.apply_damage(10000.0)
	_expect(world.get("battle_defeated") == 1, "Defeating an enemy should advance the battle objective")
	world.call("_load_game")
	_expect(world.get("battle_units").size() == 3, "Loading mid-wave should restore only the remaining enemies")
	var wave_one_units = world.get("battle_units").duplicate()
	for battle_enemy in wave_one_units:
		if is_instance_valid(battle_enemy):
			battle_enemy.apply_damage(10000.0)
	_expect(world.get("battle_wave") == 2, "Clearing wave one should launch wave two")
	_expect(world.get("battle_units").size() == 5, "The second wave should contain five enemies")
	for battle_enemy in world.get("battle_units").slice(0, 2):
		if is_instance_valid(battle_enemy):
			battle_enemy.apply_damage(10000.0)
	world.call("_load_game")
	_expect(world.get("battle_units").size() == 3, "Loading wave two should preserve its remaining enemy count")
	var remaining_wave_two_units = world.get("battle_units").duplicate()
	for battle_enemy in remaining_wave_two_units:
		if is_instance_valid(battle_enemy):
			battle_enemy.apply_damage(10000.0)
	_expect(world.get("battle_wave") == 3, "Clearing wave two should launch the final wave")
	_expect(world.get("battle_units").size() == 6, "The final wave should contain six enemies")
	var final_wave_units = world.get("battle_units").duplicate()
	for battle_enemy in final_wave_units:
		if is_instance_valid(battle_enemy):
			battle_enemy.apply_damage(10000.0)
	_expect(world.get("battle_defeated") == 15, "All three waves should account for fifteen enemies")
	_expect(world.get("mission_step") == 4, "Defeating all waves should complete the battle objective")
	_expect(world.get("battle_active") == false, "The battle should end after all waves are defeated")
	_expect(world.get("mission_step") == 4, "A surviving convoy should complete the defensive objective")
	world.set("battle_active", true)
	world.set("convoy_active", true)
	world.set("convoy_health", 8)
	world.call("damage_convoy", 8)
	_expect(world.get("mission_step") == 5, "A destroyed convoy should fail the defensive objective")
	_expect(world.get("battle_active") == false, "Convoy loss should stop the battle")

	var wood_before: int = world.get("wood")
	world.set("markets_built", 1)
	world.set("granaries_built", 1)
	world.set("food", 100)
	world.set("population", 120)
	world.set("economy_clock", 11.99)
	world.call("_process", 0.02)
	_expect(world.get("wood") == wood_before + 6, "Market should generate wood each economy cycle")
	_expect(world.get("population") == 121, "Population should grow when food is available")

	var test_unit = load("res://scripts/unit.gd").new()
	world.add_child(test_unit)
	await process_frame
	test_unit.command_attack_move(Vector3(12, 0, 8))
	_expect(test_unit.order == "attack_move", "Attack-move command should set the tactical order")
	test_unit.command_patrol(Vector3(16, 0, 8))
	_expect(test_unit.order == "patrol", "Patrol command should set a two-point patrol order")
	test_unit.command_hold()
	_expect(test_unit.order == "hold", "Hold command should stop and hold the current position")

	if failed:
		quit(1)
	else:
		print("Kingdom chapter, persistence, army command and story battle smoke tests passed")
		quit(0)
