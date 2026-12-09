extends RefCounted
class_name FightSim

const FIXED_STEP := 1.0 / 60.0
const REACH := 178.0
const MAX_BLEED := 100.0

var rng := RandomNumberGenerator.new()
var seed_value := 1
var elapsed := 0.0
var wooden := false
var scenario := "standard"
var ended := false
var result := ""
var pause_reason := ""
var fighters: Array[Dictionary] = []
var initial_state: Array[Dictionary] = []
var events: Array[Dictionary] = []
var event_serial := 0
var pending: Dictionary = {}
var renown_loss := 0
var surrender_fake := false
var surrender_offer := false
var surrender_sides := ""
var hit_count := 0
var replay_log: Array[Dictionary] = []
var accumulator := 0.0

func start(seed: int, is_wooden: bool, player: Dictionary, opponent: Dictionary, scenario: String = "standard") -> void:
	seed_value = seed
	rng.seed = seed
	wooden = is_wooden
	self.scenario = scenario
	elapsed = 0.0
	ended = false
	result = ""
	pause_reason = ""
	pending = {}
	renown_loss = 0
	surrender_fake = false
	surrender_offer = false
	surrender_sides = ""
	hit_count = 0
	replay_log.clear()
	events.clear()
	event_serial = 0
	var a := _make_fighter(player, 240.0, 0)
	var b := _make_fighter(opponent, 480.0, 1)
	if scenario == "elder":
		b.reflex = 62
		b.feet = 42
		b.reading = 96
		b.name = "老練な剣豪"
	elif scenario == "young":
		b.reflex = 96
		b.feet = 94
		b.reading = 70
		b.name = "足運びの若手"
	elif scenario == "arm_wound":
		a.wounds["right_arm"] = 46.0
		_add_event("右腕の古傷がうずく。両手で刀を支える", 0)
	elif scenario in ["fake_surrender", "real_surrender"]:
		surrender_offer = true
		surrender_sides = "opponent"
		surrender_fake = scenario == "fake_surrender"
		pause_reason = "opponent_surrender"
		_add_event("相手が降参した。助命か、とどめか。", 0)
	fighters = [a, b]
	if scenario == "first_blood":
		fighters[0].skill = 100
		fighters[0].power = 100
		fighters[1].skill = 22
		fighters[1].reflex = 20
		fighters[1].phase = "ready"
		fighters[1].timer = 0.0
		fighters[1].guard = true
	elif scenario == "arm_wound":
		_add_event("腕の負傷が動きに影響する", 0)
	initial_state = fighters.duplicate(true)
	_add_event("構えを取り、間合いを測る", 0)

func _make_fighter(source: Dictionary, x: float, side: int) -> Dictionary:
	return {
		"name": str(source.get("name", "無名")), "side": side, "x": x, "y": 0.0,
		"stance": str(source.get("stance", "中段")), "skill": int(source.get("skill", 55)),
		"power": int(source.get("power", 52)), "feet": int(source.get("feet", 55)),
		"reflex": int(source.get("reflex", 54)), "reading": int(source.get("reading", 54)),
		"stamina": clampf(100.0 - float(source.get("fatigue", 0.0)) * 0.55, 25.0, 100.0), "posture": 100.0, "blood": float(source.get("blood", 0.0)), "wounds": source.get("wounds", {"head": 0.0, "body": 0.0, "left_arm": 0.0, "right_arm": 0.0, "left_leg": 0.0, "right_leg": 0.0}).duplicate(true),
		"blunt_mode": false,
		"phase": "ready", "action": "待機", "timer": 0.0, "phase_total": 0.0,
		"attack_id": "", "attack_name": "", "target": -1, "hit_pending": false,
		"guard": false, "pose": "guard", "cooldown": 0.0, "injury": str(source.get("injury", "")), "dominant": "right", "last_action": "", "successful_hits": 0
	}

func advance(real_delta: float, speed: float = 1.0) -> void:
	if ended or pause_reason != "":
		return
	accumulator += minf(real_delta, 0.25) * speed
	while accumulator >= FIXED_STEP and not ended and pause_reason == "":
		_step(FIXED_STEP)
		accumulator -= FIXED_STEP

func _step(dt: float) -> void:
	elapsed += dt
	if scenario == "arm_wound" and elapsed >= 1.5 and fighters[0].injury == "":
		fighters[0].injury = "片手持ち"
		fighters[0].dominant = "left"
		_add_event("右腕の古傷が悪化。両手を離し、左手の片手持ちに移る", 0)
	if elapsed >= 300.0:
		var score_a := float(fighters[0].skill + fighters[0].posture + fighters[0].stamina) - float(fighters[0].blood) - _total_wounds(fighters[0]) * 0.35
		var score_b := float(fighters[1].skill + fighters[1].posture + fighters[1].stamina) - float(fighters[1].blood) - _total_wounds(fighters[1]) * 0.35
		if absf(score_a - score_b) < 0.01:
			ended = true
			result = "引き分け — 互いに間合いを切った"
			_add_event(result, -1)
		else:
			_finish(0 if score_a > score_b else 1, "稽古納め" if wooden else "時間切れ判定")
		return
	var a: Dictionary = fighters[0]
	var b: Dictionary = fighters[1]
	for i in 2:
		var f: Dictionary = fighters[i]
		var foe: Dictionary = fighters[1 - i]
		f.cooldown = maxf(0.0, float(f.cooldown) - dt)
		f.stamina = minf(100.0, float(f.stamina) + (1.3 if f.phase in ["ready", "recovery"] else 0.35) * dt)
		if not wooden:
			f.blood = minf(MAX_BLEED, float(f.blood) + _bleed_rate(f) * dt)
		if f.blood >= MAX_BLEED:
			_finish(1 - i, "失血死")
			return
		_advance_phase(f, foe, dt)
		if ended:
			return
		if f.phase == "ready" and f.cooldown <= 0.0:
			_ai_decide(f, foe)
		if f.phase == "recovery":
			f.timer -= dt
			if f.timer <= 0.0:
				f.phase = "ready"
				f.pose = "guard"
				f.action = "構え"
				f.guard = true
		if pause_reason != "":
			return
	if pause_reason == "" and not pending.is_empty() and _safe_boundary():
		_apply_pending()
		replay_log.append({"t": snappedf(elapsed, 0.001), "a": a.phase, "b": b.phase, "ax": snappedf(a.x, 0.1), "bx": snappedf(b.x, 0.1), "a_stamina": snappedf(a.stamina, 0.1), "b_stamina": snappedf(b.stamina, 0.1)})

func _advance_phase(f: Dictionary, foe: Dictionary, dt: float) -> void:
	if f.phase == "windup":
		f.timer -= dt
		if f.timer <= 0.0:
			f.phase = "strike"
			f.timer = 0.11
			f.pose = f.attack_id
			f.action = f.attack_name
			_add_event("%s：%s" % [f.name, f.attack_name], int(f.side))
	elif f.phase == "strike":
		f.timer -= dt
		if f.timer <= 0.0:
			_resolve_strike(f, foe)
			if ended or pause_reason != "":
				return
			f.phase = "recovery"
			var arm_penalty := 0.22 if float(f.wounds.left_arm) + float(f.wounds.right_arm) > 38.0 else 0.0
			f.timer = maxf(0.24, 0.82 - float(f.reading) * 0.003 + float(f.wounds.body) * 0.006 + arm_penalty)
			f.pose = "recover"
			f.action = "立て直し"
	elif f.phase in ["recovery", "feint"]:
		f.timer -= dt
		if f.timer <= 0.0:
			f.phase = "ready"
			f.pose = "guard"
			f.action = "構え"
			f.guard = true

func _ai_decide(f: Dictionary, foe: Dictionary) -> void:
	var distance: float = absf(float(foe.x) - float(f.x))
	var direction := signf(float(foe.x) - float(f.x))
	if distance > REACH * 0.83:
		var step := (24.0 + float(f.feet) * 0.24) * (0.52 if float(f.stamina) < 25.0 else 1.0)
		if str(f.injury) == "足を引きずる":
			step *= 0.42
		f.x = clampf(float(f.x) + direction * step * 0.12, 180.0, 540.0)
		f.phase = "ready"
		f.pose = "advance"
		f.action = "間合いを詰める"
		f.guard = true
		_add_event("%sの足音" % f.name, int(f.side))
		f.cooldown = 0.16 + rng.randf_range(0.0, 0.12)
		return
	if f.phase == "moving":
		f.phase = "ready"
	var fatigue := 1.0 - maxf(0.0, 55.0 - float(f.stamina)) * 0.006
	var start_delay := 0.18 + float(100 - f.reflex) * 0.003 + rng.randf_range(0.0, 0.16)
	if float(f.stamina) < 22.0:
		start_delay += 0.16
	f.phase = "windup"
	f.timer = start_delay
	f.phase_total = start_delay
	f.attack_id = "blunt" if bool(f.blunt_mode) else ("draw" if f.stance == "居合" else ("thrust" if rng.randf() < 0.32 else "cut"))
	f.attack_name = "峰打ち" if f.attack_id == "blunt" else ("抜き打ち" if f.attack_id == "draw" else ("突き" if f.attack_id == "thrust" else ("払い" if rng.randf() < 0.48 else "斬り")))
	f.target = int(f.side)
	f.hit_pending = true
	f.guard = false
	f.last_action = f.attack_id
	var base_cost := 10.0 if f.attack_id == "draw" else (5.0 if f.attack_id == "blunt" else 7.0)
	f.stamina = maxf(0.0, float(f.stamina) - base_cost * (1.0 + maxf(0.0, 50.0 - fatigue * 50.0) * 0.01))
	f.cooldown = 0.14
	if rng.randf() < 0.14:
		f.phase = "feint"
		f.pose = "feint"
		f.action = "誘い"
		f.timer = 0.18
		_add_event("%sが誘いを見せる" % f.name, int(f.side))

func _resolve_strike(attacker: Dictionary, defender: Dictionary) -> void:
	var distance := absf(float(defender.x) - float(attacker.x))
	var reach := REACH * (1.0 if attacker.attack_id != "draw" else 1.18)
	var visible_contact := distance <= reach
	
	if not visible_contact:
		_add_event("%sの%sは届かず、空を切る" % [attacker.name, attacker.attack_name], int(attacker.side))
		attacker.pose = "miss"
		attacker.action = "空振り"
		attacker.cooldown = 0.12
		return
	var reaction := float(defender.reflex + defender.reading) * 0.5
	var evade_chance := clampf((float(defender.feet) * 0.002 + reaction * 0.0014) * (0.5 if float(defender.stamina) < 20.0 else 1.0), 0.08, 0.38)
	var guarded: bool = defender.guard and rng.randf() < clampf(0.36 + float(defender.reading) * 0.003, 0.36, 0.66)
	var evaded: bool = rng.randf() < evade_chance and defender.phase != "recovery"
	if evaded:
		defender.pose = "retreat"
		defender.action = "退いてかわす"
		defender.x = clampf(float(defender.x) + (64.0 if defender.side == 1 else -64.0), 180.0, 540.0)
		_add_event("%sは動き出しを見て退く" % defender.name, int(defender.side))
		return
	var base_damage := (10.0 + float(attacker.power) * 0.13 + float(attacker.skill) * 0.09) * (0.62 if guarded else 1.0)
	if float(attacker.wounds.left_arm) + float(attacker.wounds.right_arm) >= 38.0:
		base_damage *= 0.68
	if bool(attacker.blunt_mode):
		base_damage *= 0.55
	base_damage *= clampf(float(attacker.stamina) / 65.0, 0.34, 1.0)
	var damage := base_damage * rng.randf_range(0.78, 1.18)
	if scenario == "first_blood" and int(attacker.side) == 0:
		damage = maxf(damage, 40.0)
	if wooden or bool(attacker.blunt_mode):
		defender.posture = maxf(0.0, float(defender.posture) - damage * (0.65 if guarded else 1.0))
		defender.stamina = maxf(0.0, float(defender.stamina) - damage * 0.28)
		defender.pose = "hit"
		_add_event(("木刀が触れる" if wooden else "峰打ちが入る") + "。%sの体勢が崩れる" % defender.name, int(attacker.side))
		attacker.successful_hits += 1
		if defender.posture <= 0.0:
			_finish(int(attacker.side), "稽古の一本" if wooden else "峰打ちで倒す")
			return
	else:
		var part := _choose_part(defender)
		defender.wounds[part] = minf(100.0, float(defender.wounds[part]) + damage)
		if part in ["head", "body"]:
			defender.blood = minf(MAX_BLEED, float(defender.blood) + damage * (0.46 if part == "head" else 0.18))
		if part.ends_with("_arm") and float(defender.wounds[part]) >= 38.0:
			defender.dominant = "right" if part == "left_arm" else "left"
			defender.injury = "片手持ち"
		elif part.ends_with("_leg") and float(defender.wounds[part]) >= 40.0:
			defender.injury = "足を引きずる"
		defender.pose = "hit"
		defender.action = "被弾"
		_add_event("%sの%sに命中%s" % [defender.name, _part_jp(part), "・ガード越し" if guarded else ""], int(attacker.side))
		attacker.successful_hits += 1
		var clean_fatal_head_cut := part == "head" and not guarded and damage >= 34.0 and int(attacker.skill) >= 90 and int(attacker.power) >= 90
		if clean_fatal_head_cut or float(defender.wounds.head) + float(defender.wounds.body) >= 78.0 or float(defender.blood) >= MAX_BLEED:
			_finish(int(attacker.side), "初太刀決着" if hit_count == 0 else "斬り倒し")
			return
		if float(defender.wounds.left_arm) + float(defender.wounds.right_arm) >= 75.0:
			defender.dominant = "left" if float(defender.wounds.left_arm) < float(defender.wounds.right_arm) else "right"
		hit_count += 1
		if scenario != "arm_wound" and int(defender.side) == 1 and (float(defender.blood) >= 55.0 or _total_wounds(defender) >= 90.0) and rng.randf() < 0.42:
			surrender_offer = true
			surrender_sides = "opponent"
			surrender_fake = rng.randf() < 0.12
			defender.pose = "surrender"
			defender.action = "降参"
			pause_reason = "opponent_surrender"
			_add_event("相手が降参した。時間が止まる", 0)
	attacker.pose = attacker.attack_id
	attacker.action = attacker.attack_name
	attacker.cooldown = 0.28
	
func _choose_part(defender: Dictionary) -> String:
	if scenario == "first_blood":
		return "head"
	var roll := rng.randf()
	if roll < 0.42:
		return "head"
	if roll < 0.64:
		return "body"
	if roll < 0.76:
		return "left_arm" if rng.randf() < 0.5 else "right_arm"
	if roll < 0.88:
		return "left_leg" if rng.randf() < 0.5 else "right_leg"
	return "right_arm" if rng.randf() < 0.5 else "left_arm"

func _bleed_rate(f: Dictionary) -> float:
	return (float(f.wounds.head) * 0.011 + float(f.wounds.body) * 0.0025) if not wooden else 0.0

func _total_wounds(f: Dictionary) -> float:
	var total := 0.0
	for amount in f.wounds.values():
		total += float(amount)
	return total

func _part_jp(part: String) -> String:
	return {"head":"頭部", "body":"胴", "left_arm":"左腕", "right_arm":"右腕", "left_leg":"左脚", "right_leg":"右脚"}.get(part, part)

func _finish(winner_side: int, reason: String) -> void:
	ended = true
	pause_reason = ""
	pending.clear()
	var loser: int = 1 - winner_side
	fighters[loser].pose = "bow" if wooden else "fall"
	fighters[loser].action = "一礼" if wooden else "倒れる"
	fighters[winner_side].pose = "guard"
	fighters[winner_side].action = "勝者"
	result = "%s 勝利 — %s" % [fighters[winner_side].name, reason]
	_add_event(result, winner_side)

func _add_event(text: String, side: int) -> void:
	event_serial += 1
	events.append({"id": event_serial, "t": elapsed, "text": text, "side": side})
	if events.size() > 14:
		events.pop_front()

func _safe_boundary() -> bool:
	for f in fighters:
		if f.phase in ["windup", "strike"]:
			return false
	return true

func queue_instruction(kind: String, value: String = "") -> String:
	if ended:
		return "戦闘は終了している"
	if kind == "stance" and value == "居合":
		return "居合は試合前に整える構え。戦闘中は変更できない"
	if kind == "stance" and float(fighters[0].wounds.left_arm) + float(fighters[0].wounds.right_arm) >= 60.0:
		return "両腕の負傷で構えを変えられない"
	pending = {"kind": kind, "value": value, "issued_at": snappedf(elapsed, 0.001)}
	replay_log.append({"command": kind, "value": value, "issued_at": snappedf(elapsed, 0.001)})
	return "予約：%s（攻防の切れ目で反映）" % {"峰打ち":"峰打ち狙い", "stance":"構え「%s" % value, "escape":"逃亡", "surrender":"降参", "fake":"偽装降参"}.get(kind, kind)

func resume_choice(choice: String) -> void:
	if pause_reason == "opponent_surrender":
		if choice == "spare":
			if surrender_fake:
				_add_event("偽装降参が露見。必ず返り討ちにした", 0)
				_finish(0, "偽装降参を見破り、返り討ち")
			else:
				ended = true
				result = "助命 — 相手は生きて去った"
				_add_event(result, 0)
		else:
			_finish(0, "とどめ")
		pause_reason = ""
		return
	if pause_reason == "manual":
		pause_reason = ""
		if choice in ["spare", "finish"]:
			return
		if choice == "resume":
			return

func pause() -> void:
	if not ended and pause_reason == "":
		pause_reason = "manual"

func snapshot() -> Dictionary:
	return {
		"seed": seed_value, "rng_state": str(rng.state), "elapsed": elapsed,
		"wooden": wooden, "scenario": scenario, "ended": ended, "result": result,
		"pause_reason": pause_reason, "fighters": fighters.duplicate(true),
		"initial_state": initial_state.duplicate(true),
		"events": events.duplicate(true), "pending": pending.duplicate(true),
		"event_serial": event_serial,
		"renown_loss": renown_loss, "surrender_fake": surrender_fake,
		"surrender_offer": surrender_offer, "surrender_sides": surrender_sides,
		"hit_count": hit_count, "replay_log": replay_log.duplicate(true),
		"accumulator": accumulator
	}

func restore(data: Dictionary) -> void:
	seed_value = int(data.get("seed", 1))
	rng.seed = seed_value
	rng.state = int(str(data.get("rng_state", "0")))
	elapsed = float(data.get("elapsed", 0.0))
	wooden = bool(data.get("wooden", false))
	scenario = str(data.get("scenario", "standard"))
	ended = bool(data.get("ended", false))
	result = str(data.get("result", ""))
	pause_reason = str(data.get("pause_reason", ""))
	fighters.clear()
	for fighter in data.get("fighters", []):
		fighters.append(fighter)
	initial_state.clear()
	for fighter in data.get("initial_state", []):
		initial_state.append(fighter)
	events.assign(data.get("events", []))
	event_serial = int(data.get("event_serial", events.size()))
	pending = data.get("pending", {}).duplicate(true)
	renown_loss = int(data.get("renown_loss", 0))
	surrender_fake = bool(data.get("surrender_fake", false))
	surrender_offer = bool(data.get("surrender_offer", false))
	surrender_sides = str(data.get("surrender_sides", ""))
	hit_count = int(data.get("hit_count", 0))
	replay_log.assign(data.get("replay_log", []))
	accumulator = float(data.get("accumulator", 0.0))

func _apply_pending() -> void:
	var command := str(pending.kind)
	var value := str(pending.value)
	pending.clear()
	match command:
		"峰打ち":
			fighters[0].blunt_mode = true
			fighters[0].pose = "guard"
			_add_event("峰打ち狙いに切り替えた。攻めの威力と勝機は下がる", 0)
		"stance":
			fighters[0].stance = value
			_add_event("構えを%sに変えた" % value, 0)
		"escape":
			if rng.randf() < clampf(0.36 + float(fighters[0].feet) * 0.004 - float(fighters[1].reading) * 0.002, 0.15, 0.78):
				renown_loss += 25
				ended = true
				result = "逃亡成功 — 生還したが名声を失った"
				_add_event(result, 0)
			else:
				_finish(1, "逃亡を斬られる")
		"surrender":
			var chance := clampf(0.4 + (55.0 - float(fighters[1].reading)) * 0.006 - (float(fighters[0].reading) - float(fighters[1].reading)) * 0.002, 0.08, 0.82)
			if rng.randf() < chance:
				ended = true
				result = "降参を受け入れられ、生還した"
			else:
				_finish(1, "降参を拒まれた")
		"fake":
			var exposed_chance := clampf(float(fighters[1].reading) * 0.006 + float(fighters[1].power - fighters[0].power) * 0.005, 0.08, 0.82)
			if rng.randf() < exposed_chance:
				renown_loss += 50
				_finish(1, "偽装降参を見破られる")
			else:
				_finish(0, "偽装からの不意打ち")

func _process(_delta: float) -> void:
	pass







