extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var world = load("res://scenes/world.tscn").instantiate()
	world.set("campaign_chapter", 3)
	root.add_child(world)
	await process_frame

	assert(world.get("npcs").size() == 5, "Kingdom map should spawn five named city NPCs")
	assert(world.get("resources_nodes").size() >= 7, "Kingdom map should expose resource nodes")
	assert(world.call("_mission_text").contains("فصل چهارم"), "Kingdom chapter mission text should be active")
	assert(world.get("provinces").size() == 3, "Kingdom chapter should provide three abstract territories")
	world.set("food", 50)
	world.call("_support_province", 0)
	assert(world.get("food") == 20, "Province support should spend food")
	assert(world.get("provinces")[0]["stability"] == 82, "Province support should improve stability")

	world.set("wood", 200)
	world.set("stone", 200)
	world.set("mission_step", 2)
	world.set("build_mode", "royal_hall")
	world.call("_place_building", Vector3(0, 0, 0))
	assert(world.get("royal_halls_built") == 1, "Royal hall should be constructible")
	assert(world.get("built_structures").size() == 1, "Constructed structures should be recorded for saving")
	world.call("_load_game")
	assert(world.get("player_buildings_root").get_child_count() == 1, "Constructed buildings should be recreated after loading")
	assert(world.get("mission_step") == 3, "Building the royal hall should unlock the kingdom battle")
	assert(world.get("battle_active") == true, "Building the royal hall should start the northern passage battle")
	assert(world.get("battle_units").size() == 6, "The battle should spawn six dedicated enemy units")
	var first_battle_enemy = world.get("battle_units")[0]
	first_battle_enemy.apply_damage(10000.0)
	assert(world.get("battle_defeated") == 1, "Defeating an enemy should advance the battle objective")
	world.call("_load_game")
	assert(world.get("battle_units").size() == 5, "Loading mid-battle should restore only the remaining enemies")
	for battle_enemy in world.get("battle_units"):
		if is_instance_valid(battle_enemy):
			battle_enemy.apply_damage(10000.0)
	assert(world.get("mission_step") == 4, "Defeating all six enemies should complete the battle objective")
	assert(world.get("battle_active") == false, "The battle should end after all enemies are defeated")

	var wood_before: int = world.get("wood")
	world.set("markets_built", 1)
	world.set("granaries_built", 1)
	world.set("food", 100)
	world.set("population", 120)
	world.set("economy_clock", 11.99)
	world.call("_process", 0.02)
	assert(world.get("wood") == wood_before + 6, "Market should generate wood each economy cycle")
	assert(world.get("population") == 121, "Population should grow when food is available")

	var test_unit = load("res://scripts/unit.gd").new()
	world.add_child(test_unit)
	await process_frame
	test_unit.command_attack_move(Vector3(12, 0, 8))
	assert(test_unit.order == "attack_move", "Attack-move command should set the tactical order")
	test_unit.command_patrol(Vector3(16, 0, 8))
	assert(test_unit.order == "patrol", "Patrol command should set a two-point patrol order")
	test_unit.command_hold()
	assert(test_unit.order == "hold", "Hold command should stop and hold the current position")

	print("Kingdom chapter and army command smoke tests passed")
	quit(0)
