extends Control

const ARENA_SCENE := preload("res://scripts/arena_view.gd")
const SIM_SCENE := preload("res://scripts/fight_sim.gd")
const SFX_SCENE := preload("res://scripts/sfx_synth.gd")
const SAVE_PATH := "user://burai_save.json"

var world: Dictionary = {}
var root_box: VBoxContainer
var content: VBoxContainer
var status_line: Label
var player_name_input: LineEdit
var arena: ArenaView
var sim: FightSim
var fight_kind := "duel"
var fight_scenario := "standard"
var fight_speed := 1.0
var current_page := ""
var handling_result := false
var prompt_shown := false
var save_clock := 0.0
var sound_enabled := true
var sound_players: Dictionary = {}
var last_event_serial := 0
var demo_mode := false
var demo_label := ""
var demo_scenario := "standard"
var browser_publish_clock := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_load_world()
	_build_shell()
	_setup_audio()
	_show_intro()

func _process(delta: float) -> void:
	if OS.has_feature("web"):
		browser_publish_clock += delta
		if browser_publish_clock >= 0.08:
			browser_publish_clock = 0.0
			_publish_browser_state()
	if sim == null or current_page not in ["fight", "pause", "surrender"]:
		return
	if current_page == "fight":
		sim.advance(delta, fight_speed)
		_play_new_events()
		if arena != null:
			arena.queue_redraw()
			_refresh_fight_status()
			if sim.pause_reason == "opponent_surrender" and not prompt_shown:
				prompt_shown = true
				_show_surrender()
			elif sim.ended and not handling_result:
				handling_result = true
				_finish_bout()
		save_clock += delta
		if save_clock >= 5.0:
			save_clock = 0.0
			world.active_fight = sim.snapshot()
			_save_world()

func _build_shell() -> void:
	for child in get_children():
		child.queue_free()
	root_box = VBoxContainer.new()
	root_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.add_theme_constant_override("separation", 10)
	root_box.offset_left = 20
	root_box.offset_top = 16
	root_box.offset_right = -20
	root_box.offset_bottom = -18
	add_child(root_box)
	var header := HBoxContainer.new()
	root_box.add_child(header)
	var title := Label.new()
	title.text = "無頼  /  BURAI"
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color("e5c98a"))
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	status_line = Label.new()
	status_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_line.add_theme_color_override("font_color", Color("d2c4a5"))
	header.add_child(status_line)
	var audio_toggle := Button.new()
	audio_toggle.text = "音 ♪"
	audio_toggle.custom_minimum_size = Vector2(64, 42)
	audio_toggle.pressed.connect(_toggle_audio)
	header.add_child(audio_toggle)
	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 2
	rule.color = Color("806644")
	root_box.add_child(rule)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_box.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)
	_update_header()

func _setup_audio() -> void:
	for kind in ["foot", "cloth", "wood", "steel"]:
		var player := AudioStreamPlayer.new()
		player.name = "SFX_" + kind
		player.stream = SFX_SCENE.build(kind)
		player.volume_db = -9.0 if kind in ["steel", "wood"] else -15.0
		add_child(player)
		sound_players[kind] = player

func _toggle_audio() -> void:
	sound_enabled = not sound_enabled
	for player in sound_players.values():
		player.volume_db = -9.0 if sound_enabled else -80.0

func _play_new_events() -> void:
	for event in sim.events:
		var serial := int(event.get("id", 0))
		if serial <= last_event_serial:
			continue
		last_event_serial = maxi(last_event_serial, serial)
		var text := str(event.get("text", ""))
		if text.contains("足音"):
			_play_sfx("foot")
		elif text.contains("木刀が触れる") or text.contains("峰打ちが入る"):
			_play_sfx("wood")
		elif text.contains("命中") or text.contains("斬り倒し") or text.contains("初太刀決着"):
			_play_sfx("steel")
		elif text.contains("構えを取り") or text.contains("誘い"):
			_play_sfx("cloth")
		elif text.contains("："):
			_play_sfx("wood" if fight_kind == "wooden" else "steel")

func _play_sfx(kind: String) -> void:
	if sound_enabled and sound_players.has(kind):
		(sound_players[kind] as AudioStreamPlayer).play()

func _update_header() -> void:
	if status_line == null:
		return
	if world.get("player", {}).is_empty():
		status_line.text = "" 
	else:
		status_line.text = "第%d日  •  %s  •  ¥%d" % [int(world.day), str(world.location), int(world.money)]

func _clear_content() -> void:
	for child in content.get_children():
		child.queue_free()
	arena = null
	_update_header()
	_publish_browser_state()

func _publish_browser_state() -> void:
	if not OS.has_feature("web") or not Engine.has_singleton("JavaScriptBridge"):
		return
	var state := {"page":current_page, "demo":demo_mode, "scenario":demo_scenario}
	if arena != null:
		state["arena_3d"] = arena.stage != null and arena.stage.own_world_3d and arena.camera != null and arena.camera.current
	if sim != null:
		state["elapsed"] = sim.elapsed
		state["ended"] = sim.ended
		state["result"] = sim.result
		state["events"] = sim.events.duplicate(true)
		state["injury"] = str(sim.fighters[0].injury) if sim.fighters.size() > 0 else ""
		state["fighters"] = sim.fighters.map(func(f): return {"phase":f.phase, "pose":f.pose, "x":f.x})
	state["buttons"] = []
	for node in find_children("*", "Button", true, false):
		var button := node as Button
		var rect := button.get_global_rect()
		var viewport_size := get_viewport_rect().size
		state["buttons"].append({
			"text": button.text,
			"x": (rect.position.x + rect.size.x * 0.5) / viewport_size.x,
			"y": (rect.position.y + rect.size.y * 0.5) / viewport_size.y,
			"visible": button.is_visible_in_tree() and rect.end.y > 0.0 and rect.position.y < viewport_size.y
		})
	JavaScriptBridge.eval("window.__BURAI_STATE = " + JSON.stringify(state))

func _section(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", Color("e5c98a"))
	content.add_child(label)
	return label

func _text(text: String, size: int = 16) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("ded3bc"))
	content.add_child(label)
	return label

func _button(text: String, callback: Callable, enabled: bool = true) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 56)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.disabled = not enabled
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color("f0e5cf"))
	button.add_theme_color_override("font_disabled_color", Color("8d8576"))
	button.add_theme_stylebox_override("normal", _button_style(Color("51402f")))
	button.add_theme_stylebox_override("hover", _button_style(Color("695037")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("8a633b")))
	button.add_theme_stylebox_override("disabled", _button_style(Color("35312b")))
	button.pressed.connect(callback)
	content.add_child(button)
	return button

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color("b18c55")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style

func _show_intro() -> void:
	current_page = "intro"
	_clear_content()
	_section("自動剣戟デモ")
	_text("二人の剣士が間合いを測り、攻防の末に決着する様子を観戦できます。")
	_button("木刀戦を見る", func(): _start_demo("wooden", "standard", "木刀戦"))
	_button("真剣勝負を見る", func(): _start_demo("duel", "first_blood", "真剣勝負"))
	_button("腕負傷の確認戦を見る", func(): _start_demo("duel", "arm_wound", "腕負傷の確認戦"))
	if not world.get("active_fight", {}).is_empty():
		_button("保存済みの試合へ戻る", _resume_saved_fight)
	elif not world.get("player", {}).is_empty():
		_button("保存済みの世界へ", _show_hub)
	if not world.get("player", {}).is_empty() or not world.get("active_fight", {}).is_empty():
		return
	_section("剣豪の生涯（従来の試作）")
	_section("一振り目の前に")
	_text("架空の江戸。名を持つ前の若い剣士として、道場から旅へ出る。稽古は木刀で、決闘は真剣で。命を落とした剣豪は戻らない。")
	player_name_input = LineEdit.new()
	player_name_input.placeholder_text = "剣士の名"
	player_name_input.text = "新太"
	player_name_input.custom_minimum_size.y = 52
	content.add_child(player_name_input)
	var age := SpinBox.new()
	age.min_value = 16
	age.max_value = 35
	age.value = 18
	age.prefix = "開始年齢："
	age.suffix = "歳"
	age.custom_minimum_size.y = 48
	content.add_child(age)
	_button("剣士として生きる", func(): _create_player(player_name_input.text.strip_edges(), int(age.value)))
	_section("この試作について")
	_text("時間は連続して進み、プレイヤーは戦闘中に攻撃入力をしない。間合い、動き出し、受け、負傷から勝敗が決まる。")

func _resume_saved_fight() -> void:
	sim = SIM_SCENE.new()
	sim.restore(world.active_fight)
	fight_kind = "wooden" if sim.wooden else "duel"
	fight_scenario = sim.scenario
	demo_mode = false
	if sim.pause_reason == "opponent_surrender":
		_show_surrender()
	elif sim.pause_reason == "manual":
		_show_pause()
	else:
		_show_fight()

func _create_player(name: String, age: int) -> void:
	if name.is_empty():
		name = "新太"
	var starter_equipment: Array = world.get("kept_equipment", []).duplicate(true)
	if starter_equipment.is_empty():
		starter_equipment = [{"id":"katana-%d" % Time.get_ticks_msec(), "name":"無銘の打刀", "kind":"刀"}]
	world.erase("kept_equipment")
	var lifespan_rng := RandomNumberGenerator.new()
	lifespan_rng.seed = int(Time.get_ticks_usec())
	world = {"version": 1, "day": int(world.get("day", 1)), "money": int(world.get("money", 1200)), "location": "江戸", "player": {
		"name": name, "age": age, "days_lived": 0, "life_span": lifespan_rng.randi_range(64, 88), "skill": 52, "power": 48, "feet": 54, "reflex": 50, "reading": 48, "stamina": 100.0, "fatigue": 12.0, "wounds": {"head":0.0,"body":0.0,"left_arm":0.0,"right_arm":0.0,"left_leg":0.0,"right_leg":0.0}, "blood":0.0, "injury":"", "stance": "中段", "techniques": ["斬り", "突き"], "equipment": starter_equipment, "titles": [], "renown": 0, "alive": true}, "retired": world.get("retired", []), "lost_sword": world.get("lost_sword", {}), "deceased": world.get("deceased", []), "kept_equipment": []}
	_save_world()
	_show_hub()

func _show_hub() -> void:
	current_page = "hub"
	_clear_content()
	if world.get("player", {}).is_empty():
		_show_intro()
		return
	var p: Dictionary = world.player
	_section("%s  •  %d歳" % [p.name, int(p.age)])
	_text("打剣 %d　膂力 %d　足運び %d　反応 %d　見切り %d\n疲労 %d%%　名声 %d\n構え：%s　所持：%s" % [p.skill, p.power, p.feet, p.reflex, p.reading, int(p.fatigue), p.renown, p.stance, _equipment_name(p)], 15)
	var place := "江戸・自宅と道場" if world.location == "江戸" else "宿場・宿と仕事受付"
	_section(place)
	if world.location == "江戸":
		_button("道場で木刀稽古（1日・¥120）", _train, int(world.money) >= 120)
		_button("宿場へ旅立つ（1日・¥250）", _travel_to_station, int(world.money) >= 250)
		_button("自宅で隠遁する", _retire)
	else:
		_button("仕事を請ける（2日・¥550）", _work)
		_button("宿で一泊（1日・¥80）", _rest, int(world.money) >= 80)
		_button("真剣勝負を受ける", func(): _start_fight("duel", "standard"))
		_button("江戸へ安全に帰る（1日・¥250）", _travel_to_edo, int(world.money) >= 250)
		var lost: Dictionary = world.get("lost_sword", {})
		if not lost.is_empty():
			var can_recover := int(world.day) <= int(lost.expires)
			_button("落とした刀を買い戻す（¥400）・期限%d日" % int(lost.expires), _recover_sword, can_recover and int(world.money) >= 400)
	if world.retired.size() > 0:
		_section("隠遁者の記録")
		for i in range(world.retired.size()):
			var legacy: Dictionary = world.retired[i]
			var shown := str(legacy.get("display_title", "隠遁者"))
			_text("%s　%d歳　%s" % [legacy.name, legacy.age, shown], 14)
			_button("表示称号を選ぶ：%s" % shown, _choose_legacy_title.bind(i))
	if world.get("deceased", []).size() > 0:
		_section("落命した剣豪")
		for old in world.deceased:
			_text("%s　%d歳　%s" % [old.name, old.age, old.cause], 14)
		_section("短時間の検証")
		_button("再現シナリオを開く", _show_scenarios)
		_text("シナリオは試作検証用。通常の旅と育成は上の選択肢から遊べる。", 13)

func _equipment_name(p: Dictionary) -> String:
	var items: Array = p.get("equipment", [])
	return str(items[0].get("name", "なし")) if not items.is_empty() else "なし"

func _train() -> void:
	var p: Dictionary = world.player
	world.money = int(world.money) - 120
	if _advance_days(1):
		return
	p.skill = mini(100, int(p.skill) + 2)
	p.feet = mini(100, int(p.feet) + 1)
	p.fatigue = minf(100.0, float(p.fatigue) + 14.0)
	p.stamina = maxf(35.0, float(p.stamina) - 10.0)
	_save_world()
	_show_hub()

func _travel_to_station() -> void:
	world.money = int(world.money) - 250
	if _advance_days(1):
		world.location = "宿場"
		_save_world()
		_show_next_life("旅の途中で年齢が尽き、往生した。")
		return
	world.location = "宿場"
	world.player.fatigue = minf(100.0, float(world.player.fatigue) + 7.0)
	_save_world()
	_show_hub()

func _travel_to_edo() -> void:
	world.money = int(world.money) - 250
	if _advance_days(1):
		world.location = "江戸"
		_save_world()
		_show_next_life("江戸へ戻る道中で往生した。")
		return
	world.location = "江戸"
	world.player.fatigue = minf(100.0, float(world.player.fatigue) + 7.0)
	_save_world()
	_show_hub()

func _work() -> void:
	if _advance_days(2):
		return
	world.money = int(world.money) + 550
	world.player.fatigue = minf(100.0, float(world.player.fatigue) + 8.0)
	_save_world()
	_show_hub()

func _rest() -> void:
	world.money = int(world.money) - 80
	if _advance_days(1):
		return
	world.player.fatigue = maxf(0.0, float(world.player.fatigue) - 34.0)
	world.player.stamina = minf(100.0, float(world.player.stamina) + 40.0)
	for part in world.player.wounds.keys():
		world.player.wounds[part] = maxf(0.0, float(world.player.wounds[part]) - 5.0)
	world.player.blood = maxf(0.0, float(world.player.blood) - 18.0)
	_save_world()
	_show_hub()

func _advance_days(days: int) -> bool:
	var p: Dictionary = world.player
	world.day = int(world.day) + days
	p.days_lived = int(p.get("days_lived", 0)) + days
	var new_age := int(p.age) + int(p.days_lived / 360.0) - int((int(p.days_lived) - days) / 360.0)
	while int(p.age) < new_age:
		p.age = int(p.age) + 1
		if int(p.age) >= int(p.get("life_span", 75)) - 7:
			p.skill = maxi(0, int(p.skill) - 1)
			p.power = maxi(0, int(p.power) - 2)
			p.feet = maxi(0, int(p.feet) - 2)
			p.reflex = maxi(0, int(p.reflex) - 1)
			p.reading = mini(100, int(p.reading) + 1)
			p.fatigue = minf(100.0, float(p.fatigue) + 4.0)
	if int(p.age) >= int(p.get("life_span", 75)):
		if world.location == "江戸":
			world.kept_equipment = p.get("equipment", []).duplicate(true)
		world.deceased.append({"name":p.name, "age":p.age, "cause":"往生", "day":world.day})
		world.player = {}
		_save_world()
		_show_next_life("%sは%d歳で往生した。" % [p.name, p.age])
		return true
	return false

func _retire() -> void:
	var p: Dictionary = world.player.duplicate(true)
	if not p.titles.has("隠遁者"):
		p.titles.append("隠遁者")
	var record := {"name":p.name, "age":p.age, "skill":p.skill, "power":p.power, "feet":p.feet, "reflex":p.reflex, "reading":p.reading, "techniques":p.techniques.duplicate(), "stance":p.stance, "equipment":p.equipment.duplicate(true), "titles":p.titles.duplicate(), "display_title":"隠遁者", "day":world.day}
	world.retired.append(record)
	world.player = {}
	_save_world()
	_show_next_life("%sは%d歳で隠遁した。名と技、装備、称号を記録に残す。" % [record.name, record.age])

func _choose_legacy_title(index: int) -> void:
	if index < 0 or index >= world.retired.size():
		return
	var legacy: Dictionary = world.retired[index]
	var titles: Array = legacy.get("titles", [])
	if titles.is_empty():
		return
	var current := titles.find(legacy.get("display_title", "隠遁者"))
	legacy.display_title = str(titles[(current + 1) % titles.size()])
	world.retired[index] = legacy
	_save_world()
	_show_hub()

func _show_next_life(message: String) -> void:
	current_page = "legacy"
	_clear_content()
	_section("一つの生涯が終わる")
	_text(message)
	if not world.player.is_empty():
		_button("世界へ戻る", _show_hub)
	else:
		_button("次の剣豪を作る", _show_intro)

func _recover_sword() -> void:
	var lost: Dictionary = world.get("lost_sword", {})
	if lost.is_empty() or int(world.day) > int(lost.expires) or int(world.money) < 400:
		return
	var p: Dictionary = world.player
	p.equipment.append(lost.item.duplicate(true))
	world.money = int(world.money) - 400
	world.lost_sword = {}
	_save_world()
	_show_hub()

func _show_scenarios() -> void:
	current_page = "scenarios"
	_clear_content()
	_section("検証用・再現シナリオ")
	_text("各シナリオはseed固定。通常プレイには影響しない。")
	_button("木刀稽古（非致死）", func(): _start_fight("wooden", "standard"))
	_button("真剣・初太刀決着の検証", func(): _start_fight("duel", "first_blood"))
	_button("腕の負傷・片手持ちの検証", func(): _start_fight("duel", "arm_wound"))
	_button("若手との対戦", func(): _start_fight("duel", "young"))
	_button("老練な剣豪との対戦", func(): _start_fight("duel", "elder"))
	_button("相手の本当の降参", func(): _start_fight("duel", "real_surrender"))
	_button("相手の偽装降参", func(): _start_fight("duel", "fake_surrender"))
	_button("宿場へ戻る", _show_hub)

func _start_fight(kind: String, scenario: String) -> void:
	demo_mode = false
	fight_kind = kind
	fight_scenario = scenario
	fight_speed = 1.0
	prompt_shown = false
	handling_result = false
	save_clock = 0.0
	var p: Dictionary = world.player.duplicate(true)
	var opponent := {"name":"宿場の浪人", "skill":51, "power":58, "feet":50, "reflex":48, "reading":49, "stance":"中段"}
	if scenario == "elder":
		opponent = {"name":"見切りの老剣豪", "skill":74, "power":54, "feet":42, "reflex":62, "reading":96, "stance":"下段"}
	elif scenario == "young":
		opponent = {"name":"足運びの若手", "skill":67, "power":52, "feet":94, "reflex":96, "reading":70, "stance":"中段"}
	elif scenario == "first_blood":
		opponent = {"name":"不慣れな挑戦者", "skill":28, "power":30, "feet":32, "reflex":30, "reading":25, "stance":"上段"}
	elif scenario in ["real_surrender", "fake_surrender"]:
		opponent = {"name":"降参した浪人", "skill":45, "power":48, "feet":48, "reflex":45, "reading":35, "stance":"中段"}
	sim = SIM_SCENE.new()
	var seed_value := 20261209 if scenario != "standard" else int(Time.get_ticks_msec())
	sim.start(seed_value, kind == "wooden", p, opponent, scenario)
	world.active_fight = sim.snapshot()
	_save_world()
	_show_fight()

func _start_demo(kind: String, scenario: String, label: String) -> void:
	demo_mode = true
	demo_label = label
	demo_scenario = scenario
	fight_kind = kind
	fight_scenario = scenario
	fight_speed = 1.0
	prompt_shown = false
	handling_result = false
	save_clock = 0.0
	var player := {"name":"若き剣士", "skill":100 if scenario in ["first_blood", "arm_wound"] else 72, "power":100 if scenario in ["first_blood", "arm_wound"] else 70, "feet":70, "reflex":68, "reading":65, "stance":"中段"}
	var opponent := {"name":"道場の相手", "skill":65, "power":66, "feet":62, "reflex":58, "reading":55, "stance":"中段"}
	if scenario == "first_blood":
		opponent = {"name":"挑戦者", "skill":22, "power":30, "feet":48, "reflex":30, "reading":25, "stance":"上段"}
	elif scenario == "arm_wound":
		opponent = {"name":"道場の相手", "skill":38, "power":40, "feet":45, "reflex":40, "reading":40, "stance":"中段"}
	sim = SIM_SCENE.new()
	var fixed_seed: int = 8128 if kind == "wooden" else int({"first_blood":20261209, "arm_wound":9217}.get(scenario, 1))
	sim.start(fixed_seed, kind == "wooden", player, opponent, scenario)
	_show_fight()

func _show_fight() -> void:
	current_page = "fight"
	_clear_content()
	last_event_serial = sim.event_serial
	_section("%s　•　%s 対 %s" % [demo_label if demo_mode else ("木刀稽古" if fight_kind == "wooden" else "真剣勝負"), sim.fighters[0].name, sim.fighters[1].name])
	arena = ARENA_SCENE.new()
	arena.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arena.custom_minimum_size = Vector2(0, 560)
	arena.set_bout(sim, fight_kind == "wooden", str(world.get("location", "江戸")))
	content.add_child(arena)
	var stats := Label.new()
	stats.name = "FightStatus"
	stats.custom_minimum_size.y = 54
	stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats.add_theme_color_override("font_color", Color("dfd2b7"))
	content.add_child(stats)
	_refresh_fight_status()
	var row := HBoxContainer.new()
	content.add_child(row)
	for pair in [["1×",1.0],["2×",2.0],["4×",4.0]]:
		var speed_button := Button.new()
		speed_button.text = pair[0]
		speed_button.custom_minimum_size = Vector2(82,48)
		speed_button.pressed.connect(func(): fight_speed = pair[1])
		row.add_child(speed_button)
	var pause_button := Button.new()
	pause_button.text = "Ⅱ　停止・指示"
	pause_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pause_button.custom_minimum_size.y = 54
	pause_button.pressed.connect(_pause_fight)
	row.add_child(pause_button)
	_text("技の入力はない。構えと足運びが交差し、同時進行の攻防から決着する。", 13)

func _refresh_fight_status() -> void:
	if content == null:
		return
	var stats := content.find_child("FightStatus", true, false) as Label
	if stats == null:
		return
	var a: Dictionary = sim.fighters[0]
	var b: Dictionary = sim.fighters[1]
	stats.text = "%s　体勢 %d　息 %d%%　%s\n%s　体勢 %d　息 %d%%　%s" % [a.name, int(a.posture), int(a.stamina), _injury_summary(a), b.name, int(b.posture), int(b.stamina), _injury_summary(b)]

func _injury_summary(f: Dictionary) -> String:
	if str(f.injury) != "":
		return str(f.injury)
	if float(f.blood) > 0.0:
		return "出血 %d%%" % int(f.blood)
	return str(f.action)

func _pause_fight() -> void:
	sim.pause()
	world.active_fight = sim.snapshot()
	_save_world()
	_show_pause()

func _show_pause() -> void:
	current_page = "pause"
	_clear_content()
	_section("時が止まる")
	arena = ARENA_SCENE.new()
	arena.custom_minimum_size = Vector2(0, 430)
	arena.set_bout(sim, fight_kind == "wooden", str(world.location))
	content.add_child(arena)
	_text("戦闘時間・出血・疲労の進行は停止中。選択した指示は予約され、攻防の切れ目で反映される。", 14)
	_button("峰打ち狙いへ切替", _queue_blunt)
	_section("構えを変える")
	for stance in ["中段", "上段", "下段", "八相", "脇構え", "居合"]:
		var unavailable: bool = stance == "居合" or (float(sim.fighters[0].wounds.left_arm) + float(sim.fighters[0].wounds.right_arm) >= 60.0)
		var why := "（試合中は不可）" if stance == "居合" else "（腕の負傷で不可）" if unavailable else ""
		_button(stance + why, _queue_stance.bind(stance), not unavailable)
	_button("逃亡を試みる（失敗すれば命を失う）", _queue_command.bind("escape"))
	_button("降参する（相手が拒めば命を失う）", _queue_command.bind("surrender"))
	_button("偽装降参（露見時は名声を失う）", _queue_command.bind("fake"))
	_button("予約なしで戦闘再開", _resume_fight)

func _queue_blunt() -> void:
	_queue_and_resume("峰打ち")
func _queue_stance(value: String) -> void:
	_queue_and_resume("stance", value)
func _queue_command(kind: String) -> void:
	_queue_and_resume(kind)
func _queue_and_resume(kind: String, value: String = "") -> void:
	var message := sim.queue_instruction(kind, value)
	sim.resume_choice("resume")
	world.active_fight = sim.snapshot()
	_save_world()
	_show_fight()
	_text(message, 13)
func _resume_fight() -> void:
	sim.resume_choice("resume")
	world.active_fight = sim.snapshot()
	_save_world()
	_show_fight()

func _show_surrender() -> void:
	current_page = "surrender"
	_clear_content()
	_section("相手が降参した")
	arena = ARENA_SCENE.new()
	arena.custom_minimum_size = Vector2(0, 450)
	arena.set_bout(sim, false, str(world.location))
	content.add_child(arena)
	_text("ここで止まった時間は、選ぶまで動かない。助命した場合、相手が偽装なら必ず見破り返り討ちにする。", 15)
	_button("助命する", func(): _resolve_surrender("spare"))
	_button("とどめを刺す", func(): _resolve_surrender("finish"))

func _resolve_surrender(choice: String) -> void:
	sim.resume_choice(choice)
	if sim.ended:
		handling_result = true
		_finish_bout()
	else:
		world.active_fight = sim.snapshot()
		_save_world()
		_show_fight()

func _finish_bout() -> void:
	if demo_mode:
		_show_result(demo_label, sim.result.begins_with(str(sim.fighters[0].name)))
		return
	world.erase("active_fight")
	var player_won := sim.result.begins_with(str(sim.fighters[0].name)) or sim.result.begins_with("助命")
	var player_survives := player_won or sim.result.begins_with("逃亡成功") or sim.result.begins_with("引き分け") or sim.result.begins_with("降参を受け入れ")
	if fight_kind == "wooden":
		if player_won:
			world.player.skill = mini(100, int(world.player.skill) + 1)
			world.player.fatigue = minf(100.0, float(world.player.fatigue) + 9.0)
			world.player.stamina = maxf(42.0, float(world.player.stamina) - 13.0)
		else:
			world.player.fatigue = minf(100.0, float(world.player.fatigue) + 5.0)
		_advance_days(1)
		_save_world()
		_show_result("木刀稽古", player_won)
		return
	if not player_survives:
		var p: Dictionary = world.player.duplicate(true)
		var sword: Dictionary = p.equipment[0].duplicate(true) if not p.equipment.is_empty() else {"id":"lost-%d" % Time.get_ticks_msec(),"name":"無銘の刀","kind":"刀"}
		world.lost_sword = {"item":sword, "expires":int(world.day)+30, "captured_by":str(sim.fighters[1].name), "owner":str(p.name)}
		world.deceased.append({"name":p.name, "age":p.age, "cause":sim.result, "day":world.day})
		world.player = {}
	else:
		var fighter: Dictionary = sim.fighters[0]
		world.player.wounds = fighter.wounds.duplicate(true)
		world.player.blood = fighter.blood
		world.player.injury = fighter.injury
		world.player.stamina = fighter.stamina
		world.player.renown = int(world.player.renown) + (12 if player_won else 0) - sim.renown_loss
		world.player.fatigue = minf(100.0, float(world.player.fatigue) + 18.0)
		var natural_death := _advance_days(1)
		if not natural_death and world.player.renown >= 20 and not world.player.titles.has("宿場の生還者"):
			world.player.titles.append("宿場の生還者")
	_save_world()
	_show_result("真剣勝負", player_won)

func _show_result(label: String, player_won: bool) -> void:
	current_page = "result"
	_clear_content()
	_section(label + "　—　" + ("生還" if player_won else "落命"))
	_text(sim.result, 20)
	if demo_mode:
		arena = ARENA_SCENE.new()
		arena.custom_minimum_size = Vector2(0, 500)
		arena.set_bout(sim, fight_kind == "wooden", "江戸")
		content.add_child(arena)
		_text("seed %d　•　経過 %.1f秒" % [sim.seed_value, sim.elapsed], 13)
	for event in sim.events:
		_text("%02d:%02d　%s" % [int(event.t) / 60, int(event.t) % 60, event.text], 13)
	if demo_mode:
		_text("この試合はデモ専用です。通常のセーブデータは変更していません。")
	elif fight_kind == "wooden":
		_text("木刀稽古では生命・出血を扱わない。体勢と息だけが削れる。")
	elif player_won:
		_text("部位別の傷は次の戦いに持ち越される。名声 +%d" % (12 - sim.renown_loss))
	else:
		_text("剣豪は失われた。刀は宿場で%d日目まで回収できる。" % int(world.lost_sword.expires))
	if demo_mode:
		_button("再戦する", _rematch_demo)
		_button("入口に戻る", _return_to_demo_entry)
	else:
		_button("世界に戻る", _after_result)

func _rematch_demo() -> void:
	_start_demo(fight_kind, demo_scenario, demo_label)

func _return_to_demo_entry() -> void:
	demo_mode = false
	_show_intro()

func _after_result() -> void:
	if world.player.is_empty():
		_show_next_life("%sは%sで命を落とした。次の剣豪が同じ世界を継ぐ。" % [world.deceased[-1].name, world.deceased[-1].cause])
	else:
		_show_hub()

func _save_world() -> void:
	if world.is_empty():
		return
	var file := FileAccess.open(SAVE_PATH + ".tmp", FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(world, "\t"))
	file.flush()
	file = null
	DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE_PATH + ".tmp"), ProjectSettings.globalize_path(SAVE_PATH))
	_update_header()

func _load_world() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		world = {}
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		world = {}
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary and int(parsed.get("version", 0)) == 1:
		world = parsed
	else:
		world = {}



