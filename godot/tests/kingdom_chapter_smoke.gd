extends SceneTree

var failed := false

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("SMOKE TEST FAILED: " + message)

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _test_historical_timeline() -> void:
	var file := FileAccess.open("res://data/historical_timeline.fa.json", FileAccess.READ)
	_expect(file != null, "Historical campaign timeline data should exist")
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	_expect(parsed is Dictionary, "Historical timeline should parse as a JSON object")
	if not parsed is Dictionary:
		return
	var data: Dictionary = parsed
	var modes: Dictionary = data.get("campaign_modes", {})
	_expect(modes.has("historical") and modes.has("alternate_history"), "Campaign should define historical and alternate-history modes")
	_expect(bool(modes.get("historical", {}).get("preserve_documented_outcomes", false)), "Historical mode should preserve documented outcomes")
	_expect(bool(modes.get("alternate_history", {}).get("allow_alternate_conquests", false)), "Alternate-history mode should allow divergent conquests")
	var milestones: Array = data.get("milestones", [])
	_expect(milestones.size() == 10, "Historical timeline should define ten ordered milestones")
	for index in range(milestones.size()):
		var milestone: Dictionary = milestones[index]
		_expect(int(milestone.get("order", -1)) == index + 1, "Historical milestones should have consecutive order values")
		_expect(not str(milestone.get("date_label", "")).is_empty(), "Every milestone should show an appropriately qualified date")
		_expect(not str(milestone.get("historical_note", "")).is_empty(), "Every milestone should explain its historical evidence or uncertainty")
	var ionian: Dictionary = {}
	var babylon: Dictionary = {}
	var death: Dictionary = {}
	for milestone in milestones:
		var milestone_id := str(milestone.get("id", ""))
		if milestone_id == "ionian_cities":
			ionian = milestone
		elif milestone_id == "babylon":
			babylon = milestone
		elif milestone_id == "cyrus_death":
			death = milestone
	_expect(str(ionian.get("historical_note", "")).contains("سرزمین اصلی یونان"), "Ionian milestone should distinguish coastal Greek cities from mainland Greece")
	_expect(str(babylon.get("date_label", "")).contains("۵۳۹"), "Babylon milestone should retain the documented 539 BCE date")
	_expect(str(death.get("date_label", "")).contains("۵۳۰"), "Cyrus death milestone should use the approximate 530 BCE date")
	_expect(str(death.get("gameplay", "")).contains("بازسازی داستانی"), "Final dialogue should be labelled as fictionalized reconstruction")
	var sources: Array = data.get("sources", [])
	_expect(sources.size() >= 5, "Historical timeline should retain a bibliography of research references")
	var exclusions: Array = data.get("scope_exclusions", [])
	var excluded_ids: Array[String] = []
	for item in exclusions:
		excluded_ids.append(str(item.get("id", "")))
	_expect(excluded_ids.has("mainland_greece_conquest"), "Cyrus campaign should not claim a mainland Greece conquest")
	_expect(excluded_ids.has("egypt_conquest"), "Cyrus campaign should exclude Cambyses' conquest of Egypt")
	_expect(excluded_ids.has("ionian_revolt"), "Cyrus campaign should exclude the later Ionian Revolt")
	_expect(excluded_ids.has("greco_persian_wars"), "Cyrus campaign should exclude later Greco-Persian Wars")


func _test_ending_sequence() -> void:
	var file := FileAccess.open("res://data/ending_sequence.fa.json", FileAccess.READ)
	_expect(file != null, "Cyrus finale sequence data should exist")
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	_expect(parsed is Dictionary, "Cyrus finale sequence should parse as JSON")
	if not parsed is Dictionary:
		return
	var ending: Dictionary = parsed
	_expect(str(ending.get("historical_status", "")).contains("نقل‌قول تاریخی نیست"), "Finale dialogue must be labelled as fictional reconstruction")
	_expect(str(ending.get("historical_boundary", "")).contains("متفاوت"), "Finale must preserve uncertainty about Cyrus's death")
	var scenes: Array = ending.get("scenes", [])
	_expect(scenes.size() == 5, "Finale should contain five paced cinematic scenes")
	var dialogue_count := 0
	var cyrus_lines := 0
	for scene in scenes:
		var dialogue: Array = scene.get("dialogue", [])
		for line in dialogue:
			dialogue_count += 1
			if str(line.get("speaker", "")) == "کوروش":
				cyrus_lines += 1
				_expect(str(line.get("type", "")) == "fictional_dialogue", "Cyrus's final words must be marked as fictional dialogue")
	_expect(dialogue_count >= 8 and cyrus_lines >= 4, "Finale should provide a substantial farewell dialogue arc")
	_expect(str(ending.get("presentation", {}).get("death_representation", "")).contains("خارج از قاب"), "Death should be implied off-screen without graphic depiction")
	_expect(str(ending.get("closing_card", {}).get("creator_credit", "")).contains("محمد کیان ابروی"), "Finale should retain the requested creator credit")


func _test_chapter_five(world: Node) -> void:
	print("CHAPTER FIVE: metadata and map")
	var chapter_file := FileAccess.open("res://data/chapter_five.fa.json", FileAccess.READ)
	_expect(chapter_file != null, "Chapter five historical brief should exist")
	if chapter_file != null:
		var chapter_data: Variant = JSON.parse_string(chapter_file.get_as_text())
		_expect(chapter_data is Dictionary, "Chapter five historical brief should parse as JSON")
		if chapter_data is Dictionary:
			_expect(int(chapter_data.get("chapter", 0)) == 5, "Eastern frontier brief should identify chapter five")
			_expect(str(chapter_data.get("historical_evidence", "")) == "probable", "Eastern expansion should retain its qualified historical confidence")
			_expect(str(chapter_data.get("map_note", "")).contains("نقشهٔ جغرافیایی دقیق"), "Chapter five map should be labelled as an artistic reconstruction")
			var escort_challenge: Dictionary = chapter_data.get("post_chapter_challenge", {})
			_expect(str(escort_challenge.get("historical_status", "")) == "fictionalized_gameplay", "Eastern escort challenge must be labelled as fictionalized gameplay")
			_expect(escort_challenge.get("waves", []) == [3, 4, 5], "Eastern escort challenge should define three increasing waves")
			_expect(int(escort_challenge.get("total_opponents", 0)) == 12, "Eastern escort challenge should document twelve opponents")
	var previous_npc_count: int = world.get("npcs").size()
	var previous_resource_count: int = world.get("resources_nodes").size()
	world.set("campaign_chapter", 4)
	world.call("_build_eastern_frontier_map")
	_expect(world.get_node_or_null("ChapterFiveEasternFrontier") != null, "Chapter five should build its own eastern frontier map")
	_expect(world.get("npcs").size() >= previous_npc_count + 4, "Chapter five should introduce four local story characters")
	_expect(world.get("resources_nodes").size() >= previous_resource_count + 8, "Chapter five should provide wood, stone and food resource nodes")
	world.set("talked_to", {})
	world.set("mission_step", 0)
	var chapter_five_npcs: Array = world.get("npcs")
	for index in range(previous_npc_count, mini(previous_npc_count + 3, chapter_five_npcs.size())):
		world.call("_record_npc_conversation", chapter_five_npcs[index])
	_expect(world.get("mission_step") == 1, "Speaking with three eastern-route characters should unlock the supply objective")
	world.set("wood_gathered", 0)
	world.call("add_resource", "wood", 120)
	_expect(world.get("mission_step") == 2, "Gathering 120 wood should unlock the watchpost construction objective")
	world.set("wood", 300)
	world.set("stone", 100)
	world.set("watchposts_built", 0)
	world.set("build_mode", "watchpost")
	world.call("_place_building", Vector3(53, 0, 49))
	_expect(world.get("mission_step") == 3, "Building the eastern watchpost should complete chapter five")
	_expect(world.call("_mission_text").contains("فصل پنجم کامل شد"), "Chapter five completion should be reflected in the mission HUD")
	_expect(world.get("eastern_caravan") != null, "Chapter five should create a visible trade caravan")
	print("CHAPTER FIVE: caravan arrival and save/load")
	world.call("_update_eastern_caravan", 60.0)
	_expect(world.get("eastern_caravan_arrived") == true, "The trade caravan should reach the eastern waystation after the route is secured")
	var caravan_wood_before := int(world.get("wood"))
	var caravan_food_before := int(world.get("food"))
	var caravan_treasury_before := int(world.get("treasury"))
	world.call("_receive_eastern_caravan")
	_expect(world.get("eastern_caravan_received") == true, "The player should be able to welcome the arriving caravan")
	_expect(int(world.get("wood")) == caravan_wood_before + 30, "Welcoming the caravan should grant 30 wood")
	_expect(int(world.get("food")) == caravan_food_before + 45, "Welcoming the caravan should grant 45 food")
	_expect(int(world.get("treasury")) == caravan_treasury_before + 15, "Welcoming the caravan should grant 15 treasury")
	world.call("_save_game", false)
	world.set("eastern_caravan_received", false)
	world.call("_load_game")

	_expect(world.get("eastern_caravan_received") == true, "Caravan arrival and reward state should persist after loading")
	print("CHAPTER FIVE: escort start and failure/retry")
	world.call("_start_eastern_escort_challenge")
	_expect(world.get("eastern_escort_active") == true, "Welcoming the trade caravan should unlock the eastern passage escort challenge")
	_expect(world.get("battle_units").size() == 3, "The eastern escort challenge should begin with three raiders")
	_expect(world.get_node_or_null("EasternPassageSupplyWagon") != null, "The escort challenge should create a distinct supply wagon objective")
	world.call("damage_eastern_escort", 100)
	_expect(world.get("eastern_escort_active") == false and world.get("eastern_escort_health") == 0, "Losing the supply wagon should fail the challenge without completing it")
	world.call("_start_eastern_escort_challenge")
	world.call("damage_eastern_escort", 8)
	world.call("_save_game", false)
	world.set("eastern_escort_health", 100)
	world.call("_load_game")
	_expect(world.get("eastern_escort_active") == true and world.get("eastern_escort_health") == 92, "An active escort challenge should restore its wagon health")
	_expect(world.get("battle_units").size() == 3, "Loading the first escort wave should restore its remaining raiders")
	print("CHAPTER FIVE: clear wave one")
	var first_escort_wave = world.get("battle_units").duplicate()
	for raider in first_escort_wave:
		if is_instance_valid(raider):
			raider.apply_damage(10000.0)
	_expect(world.get("eastern_escort_wave") == 2 and world.get("battle_units").size() == 4, "Clearing the first escort wave should launch four raiders")
	print("CHAPTER FIVE: clear wave two")
	var second_escort_wave = world.get("battle_units").duplicate()
	for raider in second_escort_wave:
		if is_instance_valid(raider):
			raider.apply_damage(10000.0)
	_expect(world.get("eastern_escort_wave") == 3 and world.get("battle_units").size() == 5, "Clearing the second escort wave should launch the final five raiders")
	print("CHAPTER FIVE: clear final wave and verify rewards")
	var final_escort_wave = world.get("battle_units").duplicate()
	for raider in final_escort_wave:
		if is_instance_valid(raider):
			raider.apply_damage(10000.0)
	_expect(world.get("eastern_escort_active") == false and world.get("eastern_escort_completed") == true, "Defeating all twelve raiders should complete the eastern escort challenge")
	_expect(world.get("eastern_escort_reward_claimed") == true, "Challenge victory should grant its one-time reward")
	var escort_reward_wood := int(world.get("wood"))
	var escort_reward_food := int(world.get("food"))
	var escort_reward_treasury := int(world.get("treasury"))
	world.call("_on_kingdom_battle_unit_defeated", null)
	_expect(int(world.get("wood")) == escort_reward_wood and int(world.get("food")) == escort_reward_food and int(world.get("treasury")) == escort_reward_treasury, "The escort reward must not be granted twice")
	world.call("_save_game", false)
	world.set("eastern_escort_completed", false)
	world.set("eastern_escort_reward_claimed", false)
	world.call("_load_game")
	_expect(world.get("eastern_escort_completed") == true and world.get("eastern_escort_reward_claimed") == true, "Escort victory and reward status should persist after loading")

func _run_smoke_test() -> void:
	print("SMOKE: historical timeline")
	_test_historical_timeline()
	print("SMOKE: ending data")
	_test_ending_sequence()
	var world = load("res://scenes/world.tscn").instantiate()
	world.set("campaign_chapter", 3)
	root.add_child(world)
	await process_frame

	_expect(world.get("npcs").size() == 5, "Kingdom map should spawn five named city NPCs")
	_expect(world.get("resources_nodes").size() >= 7, "Kingdom map should expose resource nodes")
	_expect(world.call("_mission_text").contains("فصل چهارم"), "Kingdom chapter mission text should be active")
	_expect(world.get("provinces").size() == 3, "Kingdom chapter should provide three abstract territories")
	_expect(world.get("diplomacy").size() == 3, "Diplomacy should provide three neighboring courts")
	world.set("wood", 100)
	world.call("_diplomacy_trade", 1)
	_expect(world.get("wood") == 60, "Trade proposal should spend forty wood")
	_expect(world.get("diplomacy")[1]["trade"] == true, "Trade agreement should be recorded")
	_expect(world.get("diplomacy")[1]["relation"] == 55, "Trade agreement should improve relations")
	world.set("food", 100)
	world.call("_diplomacy_pact", 1)
	_expect(world.get("food") == 65, "Non-aggression pact should spend thirty-five food")
	_expect(world.get("diplomacy")[1]["pact"] == true, "Non-aggression pact should be recorded")
	_expect(world.get("provinces")[1]["stability"] == 75, "Diplomatic pact should improve matching territory stability")
	world.set("food", 100)
	world.set("stone", 100)
	world.call("_diplomacy_alliance", 1)
	_expect(world.get("diplomacy")[1]["alliance"] == true, "Alliance should be available after relations reach seventy")
	_expect(world.get("diplomacy")[1]["relation"] == 82, "Alliance should further improve relations")
	world.call("_apply_diplomatic_economy")
	_expect(world.get("wood") == 64, "An active trade route should provide four wood per economy cycle")
	_expect(world.get("food") == 33, "An active trade route should provide three food per economy cycle")
	_expect(world.call("get_convoy_damage") == 6, "A non-aggression pact should reduce convoy damage")
	var units_before_allied_support: int = world.get("units").size()
	world.call("_spawn_allied_reinforcements")
	_expect(world.get("units").size() == units_before_allied_support + 1, "An alliance should send one allied guard as reinforcement")
	world.call("_spawn_allied_reinforcements")
	_expect(world.get("units").size() == units_before_allied_support + 1, "Allied reinforcements should not duplicate")
	world.call("_save_game", false)
	world.set("diplomacy", [])
	world.call("_load_game")
	_expect(world.get("diplomacy").size() == 3, "Diplomatic agreements should persist after loading")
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
	_expect(world.get("wood") == wood_before + 10, "Market should generate wood each economy cycle")
	_expect(world.get("population") == 121, "Population should grow when food is available")

	world.call("_ensure_governance_data")
	_expect(world.get("governance_panel") != null, "Governance panel should be created")
	_expect(world.get("provinces")[0].get("policy", "") == "balanced", "New provinces should start with balanced administration")
	world.call("_cycle_province_policy", 0)
	_expect(world.get("provinces")[0]["policy"] == "development", "Policy cycling should select development after balanced")
	var policy_province: Dictionary = world.get("provinces")[0]
	policy_province["policy"] = "development"
	policy_province["prosperity"] = 50
	world.get("provinces")[0] = policy_province
	world.call("_governance_tick")
	_expect(world.get("provinces")[0]["prosperity"] > 50, "Development policy should improve provincial prosperity")
	policy_province = world.get("provinces")[0]
	policy_province["policy"] = "revenue"
	policy_province["governor"] = "آرتافرن"
	policy_province["tax_rate"] = 15
	policy_province["satisfaction"] = 60
	policy_province["unrest"] = 10
	world.get("provinces")[0] = policy_province
	var revenue_treasury_before: int = world.get("treasury")
	world.call("_governance_tick")
	_expect(world.get("treasury") > revenue_treasury_before, "Revenue policy and skilled governor should generate treasury income")
	_expect(world.get("provinces")[0]["satisfaction"] < 60, "Revenue policy should trade public satisfaction for higher income")
	policy_province = world.get("provinces")[0]
	policy_province["policy"] = "relief"
	policy_province["satisfaction"] = 50
	policy_province["unrest"] = 20
	world.get("provinces")[0] = policy_province
	world.call("_governance_tick")
	_expect(world.get("provinces")[0]["satisfaction"] > 50, "Relief policy should improve satisfaction")
	_expect(world.get("provinces")[0]["unrest"] < 20, "Relief policy should reduce unrest")
	var governance_before: Dictionary = world.get("provinces")[0].duplicate(true)
	world.call("_appoint_governor", 0)
	_expect(world.get("provinces")[0]["governor"] != governance_before["governor"], "Governor appointment should rotate the official")
	world.call("_change_tax", 0, 5)
	_expect(world.get("provinces")[0]["tax_rate"] == 15, "Tax policy should change in five-point steps")
	world.set("treasury", 0)
	world.set("governance_cycle", 0)
	world.call("_governance_tick")
	_expect(world.get("treasury") >= 7, "Territorial taxes should add income to the treasury")
	var petition_province: Dictionary = world.get("provinces")[0]
	petition_province["petition_pending"] = true
	petition_province["petition_kind"] = "food"
	world.get("provinces")[0] = petition_province
	world.set("food", 100)
	var satisfaction_before: int = int(world.get("provinces")[0]["satisfaction"])
	world.call("_answer_petition", 0, true)
	_expect(world.get("food") == 75, "Accepting a food petition should spend twenty-five provisions")
	_expect(world.get("provinces")[0]["satisfaction"] > satisfaction_before, "Accepting a petition should improve satisfaction")
	petition_province = world.get("provinces")[0]
	petition_province["petition_pending"] = true
	petition_province["petition_kind"] = "roads"
	world.get("provinces")[0] = petition_province
	var unrest_before: int = int(world.get("provinces")[0]["unrest"])
	world.call("_answer_petition", 0, false)
	_expect(world.get("provinces")[0]["unrest"] > unrest_before, "Rejecting a petition should increase unrest")
	world.call("_save_game", false)
	var treasury_saved: int = world.get("treasury")
	world.set("treasury", 0)
	world.call("_load_game")
	_expect(world.get("treasury") == treasury_saved, "Treasury should persist after loading")
	_expect(world.get("provinces")[0].has("governor"), "Governor assignments should persist after loading")
	_expect(world.get("provinces")[0].has("policy"), "Provincial administration policy should persist after loading")
	world.set("governance_cycle", 3)
	world.call("_generate_empire_event")
	_expect(world.get("active_empire_event").get("id", "") == "drought", "First scheduled empire event should be a drought")
	var food_before_event: int = world.get("food")
	var satisfaction_before_event: int = int(world.get("provinces")[0]["satisfaction"])
	world.call("_resolve_empire_event", true)
	_expect(world.get("food") == food_before_event - 30, "Drought relief decision should spend thirty food")
	_expect(world.get("provinces")[0]["satisfaction"] > satisfaction_before_event, "Drought relief should improve satisfaction")
	_expect(world.get("active_empire_event").is_empty(), "Resolved empire event should be cleared")
	world.set("governance_cycle", 6)
	world.call("_generate_empire_event")
	_expect(world.get("active_empire_event").get("id", "") == "trade_boom", "Second scheduled empire event should be a trade boom")
	world.call("_save_game", false)
	world.set("active_empire_event", {})
	world.call("_load_game")
	_expect(world.get("active_empire_event").get("id", "") == "trade_boom", "Unresolved empire events should persist after loading")
	world.call("_resolve_empire_event", false)
	_expect(world.get("active_empire_event").is_empty(), "Trade boom decision should resolve the event")
	_expect(world.get("treasury") >= 35, "Collecting caravan tolls should increase treasury")
	world.set("active_empire_event", {"id":"migration", "province_index":1})
	world.set("food", 80)
	var population_before_migration: int = world.get("population")
	world.call("_resolve_empire_event", true)
	_expect(world.get("population") == population_before_migration + 8, "Accepting migration should increase population")
	world.set("active_empire_event", {"id":"festival", "province_index":2})
	var festival_food_before: int = world.get("food")
	world.call("_resolve_empire_event", true)
	_expect(world.get("food") == festival_food_before - 20, "Holding a harvest festival should spend twenty food")
	_expect(world.get("festival_id") == "harvest", "Funding the harvest celebration should activate the city festival")
	_expect(world.get("festival_root") != null, "A city festival should build visible decorations and gathering props")
	world.set("active_empire_event", {"id":"drought", "province_index":0})
	world.set("food", 0)
	world.call("_resolve_empire_event", true)
	_expect(world.get("active_empire_event").get("id", "") == "drought", "An event should remain unresolved when its choice cannot be afforded")
	var test_unit = load("res://scripts/unit.gd").new()
	world.add_child(test_unit)
	await process_frame
	test_unit.command_attack_move(Vector3(12, 0, 8))
	_expect(test_unit.order == "attack_move", "Attack-move command should set the tactical order")
	test_unit.command_patrol(Vector3(16, 0, 8))
	_expect(test_unit.order == "patrol", "Patrol command should set a two-point patrol order")
	test_unit.command_hold()
	_expect(test_unit.order == "hold", "Hold command should stop and hold the current position")

	# Seasonal cycle and weather effects.
	world.set("season_index", 0)
	world.set("season_progress", 0)
	world.set("weather_index", 0)
	world.set("current_weather", "clear")
	world.set("granaries_built", 1)
	world.set("markets_built", 1)
	_expect(world.call("_granary_food_yield") == 9, "Spring sunshine should provide the expected granary yield")
	world.call("_advance_season_and_weather")
	_expect(world.get("current_weather") == "rain", "Spring weather should transition from clear to rain")
	_expect(world.call("_granary_food_yield") == 11, "Spring rain should improve food production")
	world.call("_advance_season_and_weather")
	world.call("_advance_season_and_weather")
	world.call("_advance_season_and_weather")
	_expect(world.get("season_index") == 1, "Four economy cycles should advance spring into summer")
	_expect(world.get("season_progress") == 0, "A new season should reset its progress counter")
	world.call("_advance_season_and_weather")
	_expect(world.get("current_weather") == "drought", "Summer should allow a dry-weather phase")
	_expect(world.call("_granary_food_yield") == 5, "Summer drought should reduce food production")
	world.set("season_index", 2)
	world.set("season_progress", 2)
	world.set("weather_index", 1)
	world.set("current_weather", "rain")
	_expect(world.call("_market_weather_multiplier") == 1.0, "Rain should not reduce market trade output")
	world.set("current_weather", "storm")
	_expect(world.call("_market_wood_yield") == 5, "Storms should reduce market wood income")
	world.set("current_weather", "rain")
	world.call("_save_game", false)
	world.set("season_index", 0)
	world.set("season_progress", 0)
	world.set("weather_index", 0)
	world.set("current_weather", "clear")
	world.call("_load_game")
	_expect(world.get("season_index") == 2, "Season should persist after loading")
	_expect(world.get("season_progress") == 2, "Season progress should persist after loading")
	_expect(world.get("weather_index") == 1, "Weather cycle position should persist after loading")
	_expect(world.get("current_weather") == "rain", "Current weather should persist after loading")


	# Diplomatic delegations arrive at the capital with attendants and symbolic gifts.
	var delegations = world.get("delegation_system")
	_expect(delegations != null, "Kingdom capital should create the delegation arrival scene")
	_expect(delegations.get("delegates").size() == 3, "Three neighboring delegations should arrive")
	_expect(delegations.get("arrival_stage") == "travelling", "Delegations should begin on the road")
	delegations.call("_process", 60.0)
	_expect(delegations.get("arrival_stage") == "awaiting_welcome", "Delegations should reach the audience hall and await reception")
	var treasury_before_reception: int = world.get("treasury")
	var relation_before_reception: int = world.get("diplomacy")[0]["relation"]
	world.call("_welcome_delegations")
	_expect(world.get("delegation_welcomed"), "Reception key should complete the welcome ceremony")
	_expect(world.get("treasury") == treasury_before_reception + 24, "Symbolic gifts should provide the one-time treasury reward")
	_expect(world.get("diplomacy")[0]["relation"] == mini(100, relation_before_reception + 4), "Reception should modestly improve court relations")
	world.call("_welcome_delegations")
	_expect(world.get("treasury") == treasury_before_reception + 24, "Repeated reception input must not duplicate the gift reward")
	world.call("_save_game", false)
	world.set("delegation_welcomed", false)
	world.call("_load_game")
	_expect(world.get("delegation_welcomed"), "Delegation reception status should persist after loading")
	_expect(delegations.get("arrival_stage") == "completed", "Loading should restore the completed ceremony state")

	# Historically inspired seasonal celebrations and persistent festival visuals.
	world.call("_start_city_festival", "nowruz")
	_expect(world.get("festival_id") == "nowruz", "The spring celebration should be identified as Nowruz")
	_expect(world.get("message_label").text.contains("محل بحث"), "Nowruz announcement should disclose historical uncertainty")
	_expect(world.get("festival_root").get_child_count() >= 25, "Festival plaza should contain banners, stalls, lights and townspeople")
	_expect(world.get("festival_procession").size() == 6, "A six-person ceremonial procession should appear during the festival")
	var procession_first: Node3D = world.get("festival_procession")[0]["root"]
	var procession_start: Vector3 = procession_first.position
	world.call("_update_festival_animations", 1.0)
	_expect(procession_first.position.distance_to(procession_start) > 0.01, "The ceremonial procession should visibly move along the plaza route")
	_expect(world.get("festival_banner_nodes").size() == 4, "Festival banners should be available for gentle wind animation")
	_expect(world.get("festival_lights").size() == 4, "Festival lanterns should have animated light sources")
	var festival_count_before_save: int = world.get("festival_count")
	world.call("_save_game", false)
	world.set("festival_id", "")
	world.set("festival_time_remaining", 0.0)
	world.call("_clear_city_festival_visuals")
	world.call("_load_game")
	_expect(world.get("festival_id") == "nowruz", "Active seasonal festival should persist after loading")
	_expect(world.get("festival_time_remaining") > 0.0, "Remaining festival time should persist after loading")
	_expect(world.get("festival_root") != null, "Loading should rebuild the festival decorations")
	_expect(world.get("festival_count") == festival_count_before_save, "Restoring a festival should not count it as a new celebration")
	world.call("_start_city_festival", "mehrgan")
	_expect(world.get("festival_id") == "mehrgan", "The autumn celebration should support a Mehrgan-inspired festival")
	_expect(world.call("_city_social_lines", "caravan", "سرپرست بازار")[0].contains("مهرگان"), "Citizen dialogue should react to the active festival")
	world.set("season_index", 3)
	world.set("season_progress", 3)
	world.set("weather_index", 0)
	world.call("_advance_season_and_weather")
	_expect(world.get("season_index") == 0 and world.get("festival_id") == "nowruz", "Entering spring should trigger the Nowruz-inspired city celebration")

	# Visible precipitation profiles for rain, storm and snow.
	var precipitation = world.get("weather_particles")
	_expect(precipitation != null, "Kingdom chapter should create a precipitation particle system")
	world.set("current_weather", "rain")
	world.call("_configure_precipitation")
	_expect(precipitation.emitting, "Rain weather should enable visible precipitation")
	_expect(precipitation.amount == 300, "Rain should use its moderate particle profile")
	world.set("current_weather", "storm")
	world.call("_configure_precipitation")
	_expect(precipitation.emitting and precipitation.amount == 460, "Storm should use a denser, faster rain profile")
	world.set("current_weather", "snow")
	world.call("_configure_precipitation")
	_expect(precipitation.emitting and precipitation.amount == 190, "Snow should enable a lighter, slower particle profile")
	world.set("current_weather", "clear")
	world.call("_configure_precipitation")
	_expect(not precipitation.emitting, "Clear weather should stop precipitation particles")

	# Seasonal terrain response: wet patches, winter cover and tree foliage.
	var wet_surfaces: Array = world.get("wet_ground_surfaces")
	var snow_surfaces: Array = world.get("snow_ground_surfaces")
	var tree_materials: Array = world.get("seasonal_tree_materials")
	_expect(wet_surfaces.size() >= 20, "Kingdom map should create a distributed set of wet-ground overlays")
	_expect(snow_surfaces.size() == wet_surfaces.size(), "Snow cover patches should match wet-ground patch coverage")
	_expect(tree_materials.size() > 0, "Kingdom map trees should expose seasonal foliage materials")
	world.set("season_index", 0)
	world.set("current_weather", "rain")
	world.call("_apply_seasonal_visuals")
	_expect(wet_surfaces[0].visible, "Rain should reveal wet ground and puddle patches")
	_expect(not snow_surfaces[0].visible, "Rain outside winter should not reveal snow cover")
	world.set("current_weather", "clear")
	world.set("season_index", 3)
	world.call("_apply_seasonal_visuals")
	_expect(not wet_surfaces[0].visible, "Clear winter weather should hide rain puddles")
	_expect(snow_surfaces[0].visible, "Winter should reveal snow cover even during clear weather")
	var winter_foliage: Color = tree_materials[0].albedo_color
	world.set("season_index", 1)
	world.call("_apply_seasonal_visuals")
	_expect(tree_materials[0].albedo_color != winter_foliage, "Tree foliage should change tint between winter and summer")

	# Living city ambience: river shader, chimney smoke and day/night lamps.
	_expect(world.get("animated_river_material") is ShaderMaterial, "Kingdom river should use an animated water shader")
	var smoke_emitters: Array = world.get("smoke_emitters")
	var lantern_lights: Array = world.get("city_lantern_lights")
	_expect(smoke_emitters.size() == 3, "Kingdom city should create three low-cost chimney smoke emitters")
	_expect(lantern_lights.size() == 6, "Kingdom city should create six warm lantern lights")
	world.set("day_clock", 0.5)
	world.call("_update_city_lighting")
	_expect(world.call("_daylight_factor") > 0.95, "Midday should produce strong daylight")
	for lamp in lantern_lights:
		_expect(not lamp.visible, "Lanterns should be hidden during bright daylight")
	world.set("day_clock", 0.0)
	world.call("_update_city_lighting")
	_expect(world.call("_daylight_factor") < 0.25, "Night should produce low daylight")
	var any_lamp_on := false
	for lamp in lantern_lights:
		if lamp.visible and lamp.light_energy > 0.0:
			any_lamp_on = true
	_expect(any_lamp_on, "Lanterns should illuminate the city at night")

	# Citizens and ambient workers follow role-specific routes.
	var city_actors: Array = world.get("ambient_city_actors")
	var city_npcs: Array = world.get("npcs")
	_expect(city_actors.size() == 7, "Kingdom should spawn two caravans, two farmers and three patrol guards")
	_expect(city_npcs.size() >= 5, "Kingdom should retain its five named dialogue NPCs")
	var actor_kinds: Array[String] = []
	for actor in city_actors:
		actor_kinds.append(actor.actor_kind)
	_expect(actor_kinds.count("caravan") == 2, "Two trade caravans should circulate through the city")
	_expect(actor_kinds.count("farmer") == 2, "Two farmers should tend the cultivated plots")
	_expect(actor_kinds.count("guard") == 3, "Three guards should patrol city routes")
	_expect(city_npcs[0].daily_route.size() >= 3, "Named city residents should receive daily walking routes")

	# Completed work routes now feed the city economy instead of being visual-only.
	var food_before_harvest: int = world.get("food")
	var farmer_actor: Node3D = null
	for actor in city_actors:
		if actor.actor_kind == "farmer":
			farmer_actor = actor
			break
	_expect(farmer_actor != null, "A farmer should be available for a route-completion test")
	if farmer_actor != null:
		farmer_actor.route_index = farmer_actor.route_points.size() - 1
		farmer_actor.global_position = farmer_actor.route_points[farmer_actor.route_index]
		farmer_actor.call("_process", 0.01)
	_expect(world.get("food") == food_before_harvest + 5, "A completed farmer route should deliver five food")
	_expect(world.get("ambient_harvests") == 1, "Completed farmer routes should increment harvest deliveries")
	var wood_before_trade: int = world.get("wood")
	var caravan_actor: Node3D = null
	for actor in city_actors:
		if actor.actor_kind == "caravan":
			caravan_actor = actor
			break
	_expect(caravan_actor != null, "A caravan should be available for a route-completion test")
	if caravan_actor != null:
		caravan_actor.route_index = caravan_actor.route_points.size() - 1
		caravan_actor.global_position = caravan_actor.route_points[caravan_actor.route_index]
		caravan_actor.call("_process", 0.01)
	_expect(world.get("wood") == wood_before_trade + 4, "A completed caravan route should deliver four wood")
	_expect(world.get("ambient_trade_runs") == 1, "Completed caravan routes should increment trade deliveries")
	world.call("_save_game", false)
	world.set("ambient_trade_runs", 0)
	world.set("ambient_harvests", 0)
	world.call("_load_game")
	_expect(world.get("ambient_trade_runs") == 1, "Caravan delivery count should persist in the local save")
	_expect(world.get("ambient_harvests") == 1, "Harvest count should persist in the local save")

	# Citizens now exchange short, role-aware conversations when their routes meet.
	var social_actor = world.get("ambient_city_actors")[0]
	var social_npc = world.get("npcs")[0]
	social_actor.global_position = social_npc.global_position
	var social_before: int = world.get("social_interaction_count")
	world.call("_try_city_social_interaction")
	_expect(world.get("social_interaction_count") == social_before + 1, "A nearby citizen and named NPC should trigger a social interaction")
	_expect(not str(social_actor.get("social_dialogue_text")).is_empty(), "The ambient citizen should receive a dialogue bubble")
	_expect(not str(social_npc.get("social_dialogue_text")).is_empty(), "The named NPC should receive a reply bubble")
	var food_before_social := int(world.get("food"))
	world.set("food", 10)
	_expect(world.call("_city_social_lines", "farmer", "کشاورز دشت")[0].contains("آذوقه"), "Citizen dialogue should reflect low food reserves")
	world.set("food", food_before_social)
	var province_before_social: Dictionary = world.get("provinces")[0].duplicate(true)
	var concerned_province: Dictionary = world.get("provinces")[0]
	concerned_province["satisfaction"] = 30
	concerned_province["unrest"] = 70
	world.get("provinces")[0] = concerned_province
	_expect(world.call("_city_social_lines", "guard", "نمایندهٔ آبادی‌ها")[0].contains("نگرانی"), "Citizen dialogue should reflect low satisfaction and unrest")
	world.get("provinces")[0] = province_before_social
	world.call("_save_game", false)
	world.set("social_interaction_count", 0)
	world.call("_load_game")
	_expect(world.get("social_interaction_count") == social_before + 1, "Social interaction count should persist after loading")

	# Weather, market and nearby threats now change ambient citizen behavior.
	if farmer_actor != null:
		farmer_actor.call("configure_environment", "rain", Vector3(38, 0, -50), Vector3(46, 0, 56), [])
		farmer_actor.call("_process", 0.1)
		_expect(farmer_actor.get("behavior_state") == "seeking_shelter" or farmer_actor.get("behavior_state") == "sheltered", "Farmers should seek shelter during rain")
		farmer_actor.call("configure_environment", "clear", Vector3(38, 0, -50), Vector3(46, 0, 56), [])
		farmer_actor.call("_process", 0.1)
		_expect(farmer_actor.get("behavior_state") == "working", "Farmers should return to their route when the weather clears")
	if caravan_actor != null:
		caravan_actor.global_position = Vector3(38, 0, -50)
		caravan_actor.call("configure_environment", "clear", Vector3(38, 0, -50), Vector3.ZERO, [])
		caravan_actor.call("_process", 0.1)
		_expect(caravan_actor.get("behavior_state") == "at_market", "Caravans should pause when they reach the market")
	var guard_actor: Node3D = null
	for actor in city_actors:
		if actor.actor_kind == "guard":
			guard_actor = actor
			break
	_expect(guard_actor != null, "A city guard should be available for alert behavior tests")
	if guard_actor != null:
		var nearby_threats: Array[Vector3] = [guard_actor.global_position + Vector3(4, 0, 0)]
		guard_actor.call("configure_environment", "clear", Vector3(38, 0, -50), Vector3.ZERO, nearby_threats)
		guard_actor.call("_process", 0.1)
		_expect(guard_actor.get("behavior_state") == "alert", "Guards should enter an abstract alert state near a threat")
		guard_actor.call("configure_environment", "clear", Vector3(38, 0, -50), Vector3.ZERO, [])
		guard_actor.call("_process", 0.1)
		_expect(guard_actor.get("behavior_state") == "working", "Guards should resume patrol after the nearby threat leaves")

	# Dynamic empire control: conquest, defensive secession and persistence.
	world.set("active_campaign_war", {})
	world.call("_ensure_governance_data")
	var territory_snapshot: Array = world.get("provinces").duplicate(true)
	var diplomacy_snapshot: Array = world.get("diplomacy").duplicate(true)
	_expect(world.get("provinces")[0].get("ownership") == "cyrus", "Media should begin under Cyrus's control in the kingship chapter")
	_expect(world.get("provinces")[1].get("ownership") == "independent", "Lydia should begin as an independent neighboring power")
	_expect(world.get("provinces")[2].get("ownership") == "independent", "Babylon should begin as an independent neighboring power")
	world.call("_begin_campaign_war", 1)
	_expect(world.get("active_campaign_war").get("target_index", -1) == 1, "A campaign should be able to begin against independent Lydia")
	world.set("food", 100)
	world.set("wood", 100)
	world.call("_prepare_campaign_war")
	_expect(world.get("active_campaign_war").get("preparations", 0) == 1, "A campaign should accept a first supply preparation")
	_expect(world.get("food") == 75 and world.get("wood") == 80, "Campaign preparation should spend the required food and wood")
	world.call("_save_game", false)
	world.set("active_campaign_war", {})
	world.call("_load_game")
	_expect(world.get("active_campaign_war").get("target_index", -1) == 1, "An active campaign should persist after loading")
	world.call("_resolve_campaign_war", 130, 98)
	_expect(world.get("provinces")[1].get("ownership") == "cyrus", "Winning a campaign should bring Lydia under Cyrus's control")
	var conquered_state: String = str(world.get("provinces")[1].get("ownership"))
	world.call("_begin_campaign_war", 2)
	world.call("_resolve_campaign_war", 20, 112)
	_expect(world.get("provinces")[2].get("ownership") == "independent", "Losing an offensive campaign should not annex Babylon")
	world.call("_begin_campaign_war", 0)
	world.call("_resolve_campaign_war", 130, 92)
	_expect(world.get("provinces")[0].get("ownership") == "cyrus", "Winning a defensive battle should preserve Media")
	world.call("_resolve_campaign_war", 130, 98)
	_expect(world.get("provinces")[1].get("ownership") == conquered_state, "Resolving without an active campaign must not duplicate a conquest")
	world.call("_begin_campaign_war", 0)
	_expect(bool(world.get("active_campaign_war").get("defensive", false)), "A controlled territory should create a defensive campaign")
	world.call("_resolve_campaign_war", 10, 130)
	_expect(world.get("provinces")[0].get("ownership") == "independent", "A severe defensive defeat should cause a territory to secede")
	_expect(world.get("diplomacy")[0].get("alliance", false) == false and world.get("diplomacy")[0].get("trade", false) == false, "A seceded territory should no longer retain imperial alliance or trade flags")
	world.call("_save_game", false)
	world.get("provinces")[0]["ownership"] = "cyrus"
	world.call("_load_game")
	_expect(world.get("provinces")[0].get("ownership") == "independent", "Territory ownership changes should persist after loading")
	world.set("provinces", territory_snapshot)
	world.set("diplomacy", diplomacy_snapshot)
	world.set("active_campaign_war", {})
	world.set("last_war_result", "")
	world.call("_save_game", false)
	world.call("_refresh_warfare_panel")
	_expect(world.get("warfare_list").get_child_count() >= 4, "The warfare panel should render a schematic three-territory map")
	world.call("_refresh_province_panel")
	world.call("_refresh_governance_panel")
	print("SMOKE: chapter five")
	_test_chapter_five(world)

	if failed:
		quit(1)
	else:
		print("Campaign chapters, chapter-five progression, persistence, army command and story battle smoke tests passed")
		quit(0)
