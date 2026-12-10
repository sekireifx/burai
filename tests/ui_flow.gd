extends SceneTree

const MainScene = preload("res://scenes/main.tscn")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var app = MainScene.instantiate()
	root.add_child(app)
	await process_frame
	_check(app.current_page == "intro", "Fresh install opens the demo entry before creation")
	var entry_labels: Array[String] = []
	for child in app.content.get_children():
		if child is Button:
			entry_labels.append(child.text)
	_check(entry_labels.has("木刀戦を見る") and entry_labels.has("真剣勝負を見る"), "Entry exposes both direct battle buttons")
	var saved_before_demo: Dictionary = app.world.duplicate(true)
	app._start_demo("wooden", "standard", "木刀戦")
	_check(app.current_page == "fight" and app.sim.seed_value == 8128, "Wooden demo starts from the actual entry flow with a fixed seed")
	_check(app.arena.stage.own_world_3d and app.arena.camera.current and app.arena.world_root.get_parent() == app.arena.stage and app.arena.fighters_3d.size() == 2, "Combat arena loads a 3D world, camera, and two procedural fighters")
	_check(app.arena.find_children("*", "MeshInstance3D", true, false).size() >= 80, "Fighter and dojo models contain authored 3D mesh parts")
	var animation_library: AnimationLibrary = app.arena.fighters_3d[0].animation.get_animation_library("")
	_check(animation_library.get_animation("cut").track_get_key_count(0) >= 16, "Cut cycle has 16 or more meaningful animation keys")
	_check(animation_library.get_animation("thrust").track_get_key_count(0) >= 16, "Thrust cycle has 16 or more meaningful animation keys")
	_check(animation_library.get_animation("guard").track_get_key_count(0) >= 8 and animation_library.get_animation("fall").track_get_key_count(0) >= 8, "Guard and fall motions use dense authored keys")
	for _i in range(60 * 60):
		app.sim.advance(1.0 / 60.0)
		if app.sim.ended:
			break
	app._finish_bout()
	_check(app.current_page == "result" and app.world == saved_before_demo, "Demo completes without modifying the saved world")
	app._rematch_demo()
	_check(app.current_page == "fight", "Demo rematch enters another battle")
	app._return_to_demo_entry()
	_check(app.current_page == "intro", "Demo return control opens the entry")
	app._create_player("試作太郎", 18)
	_check(app.current_page == "hub" and app.world.location == "江戸", "New swordsman starts safely in Edo")
	var skill_before: int = int(app.world.player.skill)
	var money_before: int = int(app.world.money)
	var day_before: int = int(app.world.day)
	app._train()
	_check(int(app.world.player.skill) == skill_before + 2 and int(app.world.money) == money_before - 120 and int(app.world.day) == day_before + 1, "Dojo training consumes time and money and raises skill")
	app._start_fight("wooden", "standard")
	for _i in range(60 * 80):
		app.sim.advance(1.0 / 60.0)
		if app.sim.ended:
			break
	app._finish_bout()
	_check(not app.world.player.is_empty() and app.world.day >= day_before + 2, "Wooden training can never permanently kill the swordsman")
	app._travel_to_station()
	var station_day: int = int(app.world.day)
	var station_cash: int = int(app.world.money)
	app._work()
	_check(int(app.world.day) == station_day + 2 and int(app.world.money) == station_cash + 550, "Station work pays a fixed reward after two days")
	app._rest()
	_check(float(app.world.player.fatigue) < 50.0, "Paid lodging reduces accumulated fatigue")
	app._travel_to_edo()
	_check(app.world.location == "江戸", "Safe return to Edo is available")
	app.world.location = "宿場"
	app._start_fight("duel", "real_surrender")
	_check(app.sim.pause_reason == "opponent_surrender", "Surrender suspends the active fight")
	_check(not app.world.get("active_fight", {}).is_empty(), "Active fight is written to the save")
	app.queue_free()
	await process_frame
	app = MainScene.instantiate()
	root.add_child(app)
	await process_frame
	_check(app.current_page == "intro" and app.world.player.name == "試作太郎", "Reload returns to demo entry and preserves the saved world and fight")
	app._resume_saved_fight()
	_check(app.current_page == "surrender" and app.sim.pause_reason == "opponent_surrender", "Saved-fight entry restores the stopped surrender decision")
	app._resolve_surrender("spare")
	_check(not app.world.player.is_empty() and app.world.get("active_fight", {}).is_empty(), "Accepted surrender clears the active fight and preserves the swordsman")
	app._start_fight("duel", "standard")
	app.sim._finish(1, "試作の一撃")
	app._finish_bout()
	_check(app.world.player.is_empty() and app.world.deceased.size() == 1, "Defeat permanently removes the fallen swordsman")
	_check(str(app.world.lost_sword.item.id).begins_with("katana-"), "Lost sword is recorded as the same item")
	app.queue_free()
	await process_frame
	app = MainScene.instantiate()
	root.add_child(app)
	await process_frame
	_check(app.world.player.is_empty() and app.world.deceased.size() == 1, "Reload cannot revive a dead swordsman")
	app._create_player("後継者", 18)
	_check(app.world.location == "江戸" and app.world.deceased.size() == 1, "Successor enters the existing world")
	app.world.location = "宿場"
	app._recover_sword()
	_check(app.world.lost_sword.is_empty() and app.world.player.equipment.size() == 2, "Successor recovers the exact sword before expiry")
	app.world.lost_sword = {"item":{"id":"expired-test", "name":"期限切れの刀"}, "expires":int(app.world.day)-1}
	app._recover_sword()
	_check(not app.world.player.equipment.any(func(item): return item.id == "expired-test"), "Expired sword cannot be recovered")
	app.world.location = "江戸"
	app.world.player.titles.append("宿場の生還者")
	app._retire()
	_check(app.world.player.is_empty() and app.world.retired.size() == 1 and app.world.retired[0].titles.has("隠遁者"), "Retirement preserves the complete legacy record")
	app._create_player("次代", 18)
	app._choose_legacy_title(0)
	_check(app.world.retired[0].display_title == "宿場の生還者", "Display title can be selected among earned titles")
	app.world.player.age = 60
	app.world.player.life_span = 61
	app.world.player.days_lived = 359
	var old_day: int = app.world.day
	_check(app._advance_days(1), "Hidden lifespan eventually causes natural death")
	_check(app.world.player.is_empty() and app.world.day == old_day + 1, "Natural death is persistent at the end of life")
	if failures.is_empty():
		print("BURAI_UI_FLOW_PASS: demo entry, creation, suspend/resume, permadeath, sword recovery, retirement, title, aging")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
