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
	assert(world.get("mission_step") == 3, "Building the royal hall should complete the chapter objective")

	var wood_before: int = world.get("wood")
	world.set("markets_built", 1)
	world.set("granaries_built", 1)
	world.set("food", 100)
	world.set("population", 120)
	world.set("economy_clock", 11.99)
	world.call("_process", 0.02)
	assert(world.get("wood") == wood_before + 6, "Market should generate wood each economy cycle")
	assert(world.get("population") == 121, "Population should grow when food is available")

	print("Kingdom chapter smoke test passed")
	quit(0)
