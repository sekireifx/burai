extends SceneTree

const Sim = preload("res://scripts/fight_sim.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_wooden_is_nonlethal()
	_test_pause_freezes_bleeding()
	_test_fake_surrender()
	_test_real_surrender()
	_test_replay_seed()
	_test_snapshot_restore()
	_test_safe_instruction_boundary()
	_test_injury_scenario()
	_test_lethal_scenario()
	if failures.is_empty():
		print("BURAI_TESTS_PASS: wooden, pause, fake surrender, replay, lethal scenario")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _player() -> Dictionary:
	return {"name":"新太", "skill":55, "power":54, "feet":56, "reflex":58, "reading":51, "stance":"中段"}

func _opponent() -> Dictionary:
	return {"name":"浪人", "skill":53, "power":52, "feet":51, "reflex":49, "reading":50, "stance":"中段"}

func _test_wooden_is_nonlethal() -> void:
	var sim = Sim.new()
	sim.start(8128, true, _player(), _opponent(), "standard")
	for _i in range(60 * 400):
		sim.advance(1.0 / 60.0)
		if sim.ended:
			break
	_check(sim.ended, "Wooden bout must finish within its development scenario")
	_check(float(sim.fighters[0].blood) == 0.0 and float(sim.fighters[1].blood) == 0.0, "Wooden bout must never bleed")
	_check(not sim.result.contains("死"), "Wooden bout must never kill")

func _test_pause_freezes_bleeding() -> void:
	var sim = Sim.new()
	sim.start(9202, false, _player(), _opponent(), "standard")
	sim.fighters[0].wounds["head"] = 80.0
	sim.fighters[0].blood = 30.0
	sim.pause()
	var before := float(sim.fighters[0].blood)
	var t_before: float = sim.elapsed
	sim.advance(2.0)
	_check(sim.elapsed == t_before and sim.fighters[0].blood == before, "Manual pause freezes elapsed time and bleeding")

func _test_fake_surrender() -> void:
	var sim = Sim.new()
	sim.start(333, false, _player(), _opponent(), "fake_surrender")
	_check(sim.pause_reason == "opponent_surrender", "Opponent surrender stops the fight automatically")
	sim.resume_choice("spare")
	_check(sim.ended and sim.result.contains("返り討ち"), "Sparing a fake surrenderer guarantees the player's safety and victory")
	_check(sim.fighters[0].injury == "" and float(sim.fighters[0].blood) == 0.0, "Fake surrender counter cannot injure the player")

func _test_real_surrender() -> void:
	var sim = Sim.new()
	sim.start(334, false, _player(), _opponent(), "real_surrender")
	var elapsed_before: float = sim.elapsed
	var blood_before: float = float(sim.fighters[0].blood)
	sim.advance(4.0)
	_check(sim.elapsed == elapsed_before and float(sim.fighters[0].blood) == blood_before, "Surrender choice freezes simulation and bleeding")
	sim.resume_choice("spare")
	_check(sim.ended and sim.result.begins_with("助命"), "Real surrender accepted means the opponent survives")

func _test_replay_seed() -> void:
	var a = Sim.new()
	var b = Sim.new()
	a.start(14444, false, _player(), _opponent(), "standard")
	b.start(14444, false, _player(), _opponent(), "standard")
	for _i in range(60 * 20):
		a.advance(1.0 / 60.0)
		b.advance(1.0 / 60.0)
	_check(a.replay_log == b.replay_log and a.events == b.events, "Equal seed and equal fixed steps must replay identically")

func _test_snapshot_restore() -> void:
	var original = Sim.new()
	original.start(7741, false, _player(), _opponent(), "standard")
	for _i in range(60 * 3):
		original.advance(1.0 / 60.0)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(original.snapshot()))
	var restored = Sim.new()
	restored.restore(saved)
	for _i in range(60 * 4):
		original.advance(1.0 / 60.0)
		restored.advance(1.0 / 60.0)
	var same_state: bool = original.rng.state == restored.rng.state and is_equal_approx(original.elapsed, restored.elapsed)
	same_state = same_state and original.fighters[0].phase == restored.fighters[0].phase and is_equal_approx(float(original.fighters[0].x), float(restored.fighters[0].x))
	same_state = same_state and original.fighters[0].successful_hits == restored.fighters[0].successful_hits
	same_state = same_state and original.events.size() == restored.events.size() and str(original.events[-1].text) == str(restored.events[-1].text)
	_check(same_state, "Serialized save restores the same battle state and RNG")

func _test_safe_instruction_boundary() -> void:
	var sim = Sim.new()
	sim.start(6103, false, _player(), _opponent(), "standard")
	sim.pause()
	sim.fighters[0].phase = "windup"
	sim.fighters[0].timer = 0.42
	sim.fighters[0].attack_id = "cut"
	sim.fighters[0].attack_name = "斬り"
	var message: String = sim.queue_instruction("stance", "上段")
	sim.resume_choice("resume")
	_check(message.contains("予約") and sim.fighters[0].stance == "中段", "Tactical instruction remains pending through the live exchange")
	for _i in range(60 * 3):
		sim.advance(1.0 / 60.0)
		if sim.fighters[0].stance == "上段":
			break
	_check(sim.fighters[0].stance == "上段", "Tactical instruction applies at the first safe boundary")
	_check(sim.queue_instruction("stance", "居合").contains("試合前"), "Iaido cannot be selected during a bout")

func _test_injury_scenario() -> void:
	var sim = Sim.new()
	sim.start(9217, false, _player(), _opponent(), "arm_wound")
	_check(float(sim.fighters[0].wounds.right_arm) == 46.0 and sim.fighters[0].injury == "", "Arm injury scenario opens in a two-handed stance")
	for _i in range(60 * 2):
		sim.advance(1.0 / 60.0)
	_check(sim.fighters[0].injury == "片手持ち" and sim.fighters[0].dominant == "left", "Arm injury scenario transitions into one-handed stance")
	for _i in range(60 * 60):
		sim.advance(1.0 / 60.0)
		if sim.ended:
			break
	_check(sim.ended and sim.pause_reason == "", "Arm injury verification bout continues automatically to a finish")

func _test_lethal_scenario() -> void:
	var sim = Sim.new()
	sim.start(20261209, false, _player(), _opponent(), "first_blood")
	for _i in range(60 * 400):
		sim.advance(1.0 / 60.0)
		if sim.ended:
			break
	_check(sim.ended, "Lethal scenario must produce a decision within five minutes of simulation time")
	_check(sim.result.contains("初太刀決着"), "First clean strike in the prepared lethal scenario settles the bout")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)




