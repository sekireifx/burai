extends Control
class_name ArenaView

const BURAI_FONT: Font = preload("res://assets/fonts/NotoSansJP-VF.ttf")

var sim: FightSim
var wooden := false
var room := "dojo"

func _ready() -> void:
	custom_minimum_size = Vector2(0, 600)
	queue_redraw()

func set_bout(value: FightSim, is_wooden: bool, location: String) -> void:
	sim = value
	wooden = is_wooden
	room = location
	queue_redraw()

func _draw() -> void:
	var size := get_size()
	var width := size.x
	var height := size.y
	_draw_room(width, height)
	if sim == null or sim.fighters.size() < 2:
		return
	var ground := height * 0.76
	draw_line(Vector2(30, ground + 4), Vector2(width - 30, ground + 4), Color("4c3d31"), 4.0)
	for f in sim.fighters:
		_draw_fighter(f, ground, width)
	_draw_distance_and_time(width, height)

func _draw_room(w: float, h: float) -> void:
	var wall := Color("282a28") if room == "station" else Color("33302a")
	var floor := Color("685443") if room == "station" else Color("796548")
	draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), wall)
	draw_rect(Rect2(Vector2(0, h * 0.69), Vector2(w, h * 0.31)), floor)
	for i in range(9):
		var x := float(i) * w / 8.0
		draw_line(Vector2(x, 12), Vector2(x, h * 0.69), Color("4b4439"), 3)
		draw_line(Vector2(x, h * 0.69), Vector2(x + 12, h), Color("4b4136"), 2)
	for i in range(5):
		var y := h * (0.13 + float(i) * 0.13)
		draw_line(Vector2(0, y), Vector2(w, y), Color("403a31"), 2)
	# Original paper lanterns and dojo banner, rendered from simple shapes.
	for x in [w * 0.12, w * 0.88]:
		draw_line(Vector2(x, 12), Vector2(x, 48), Color("b59a64"), 2)
		draw_colored_polygon(PackedVector2Array([Vector2(x-16,48),Vector2(x+16,48),Vector2(x+12,82),Vector2(x-12,82)]), Color("a34d35"))
		draw_circle(Vector2(x, 66), 4, Color("e5c98a"))
	draw_colored_polygon(PackedVector2Array([Vector2(w*0.43,38),Vector2(w*0.57,38),Vector2(w*0.55,143),Vector2(w*0.45,143)]), Color("ded0aa"))
	draw_string(BURAI_FONT, Vector2(w*0.47, 103), "無", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("462f27"))
	# Specks of warm light and dust.
	for i in range(18):
		var x := fmod(float(i * 83 + 21), w)
		var y := fmod(float(i * 47 + 17), h * 0.63)
		draw_circle(Vector2(x, y), 1.4, Color(0.86, 0.75, 0.55, 0.28))

func _draw_distance_and_time(w: float, h: float) -> void:
	var distance := absf(float(sim.fighters[1].x) - float(sim.fighters[0].x))
	var y := h * 0.55
	draw_line(Vector2(w*0.25, y), Vector2(w*0.75, y), Color(0.9,0.82,0.64,0.25), 1)
	draw_string(BURAI_FONT, Vector2(w*0.43, y-8), "間合い %03d" % int(distance), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("ddcfad"))
	draw_string(BURAI_FONT, Vector2(22, 32), "%s  •  seed %d" % ["木刀稽古" if wooden else "真剣勝負", sim.seed_value], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("e7d8b8"))
	draw_string(BURAI_FONT, Vector2(22, 58), "%02d:%02d" % [int(sim.elapsed) / 60, int(sim.elapsed) % 60], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("e7d8b8"))

func _draw_fighter(f: Dictionary, ground: float, w: float) -> void:
	var x := float(f.x) / 720.0 * w
	var y := ground - float(f.y)
	var side := int(f.side)
	var dir := 1.0 if side == 0 else -1.0
	var cloth := Color("9d3d30") if side == 0 else Color("314f66")
	var skin := Color("d6b38a")
	var pose := str(f.pose)
	var lean := 0.0
	if pose in ["cut", "thrust", "draw"]:
		lean = 15.0
	elif pose == "hit":
		lean = -17.0
	elif pose == "fall":
		lean = 32.0
	elif pose == "retreat":
		lean = -9.0
	elif pose == "bow":
		lean = 19.0
	var shoulder := Vector2(x + lean, y - 103)
	var hip := Vector2(x, y - 62)
	var head := Vector2(x + lean * 0.5, y - 139)
	if pose == "bow":
		head.y += 7.0
	# Feet remain planted against the dojo floor; injured legs shorten their stride.
	var leg_spread := 22.0 if str(f.injury) != "足を引きずる" else 9.0
	var stride := sin(float(sim.elapsed) * 13.0 + float(side) * PI) * 9.0 if pose in ["advance", "retreat"] else 0.0
	var left_foot := Vector2(x - leg_spread + stride, y)
	var right_foot := Vector2(x + leg_spread - stride, y - (6.0 if pose in ["advance", "retreat"] else 0.0))
	var left_knee := Vector2(x - 12, y - 31)
	var right_knee := Vector2(x + 12, y - 32)
	if pose == "fall":
		head.y = y - 48
		shoulder.y = y - 39
		hip.y = y - 31
		left_foot = Vector2(x - 54, y)
		right_foot = Vector2(x + 38, y)
		draw_line(shoulder, hip, cloth, 22)
		draw_line(hip, left_foot, cloth.darkened(0.2), 10)
		draw_circle(head, 14, skin)
		return
	# Legs and sandals.
	draw_line(hip, left_knee, cloth.darkened(0.18), 12)
	draw_line(left_knee, left_foot, cloth.darkened(0.25), 9)
	draw_line(hip, right_knee, cloth.darkened(0.1), 12)
	draw_line(right_knee, right_foot, cloth.darkened(0.2), 9)
	draw_line(left_foot + Vector2(-7,0), left_foot + Vector2(7,0), Color("241f1b"), 5)
	draw_line(right_foot + Vector2(-7,0), right_foot + Vector2(7,0), Color("241f1b"), 5)
	# Torso and crossed kimono.
	draw_line(shoulder, hip, cloth, 27)
	draw_line(Vector2(x - 8, y - 89), Vector2(x + 9, y - 77), Color("dac9a6"), 3)
	draw_line(Vector2(x + 8, y - 89), Vector2(x - 8, y - 77), Color("dac9a6"), 3)
	draw_line(Vector2(x - 14, y - 62), Vector2(x + 14, y - 62), Color("d8bc83"), 7)
	# Head, hair and visible expression.
	draw_circle(head, 18, skin)
	draw_arc(head + Vector2(0,-4), 18, PI, TAU, 18, Color("211d1a"), 8)
	draw_line(head + Vector2(dir*4,1), head + Vector2(dir*12,1), Color("382a23"), 2)
	if float(f.blood) > 0.0 and not wooden:
		draw_line(head + Vector2(-8,4), head + Vector2(2,13), Color("9e302b"), 3)
	# Arms: action poses are distinct silhouettes; the sword's hit is timed by FightSim.
	var back_shoulder := shoulder + Vector2(-dir*12, 5)
	var front_shoulder := shoulder + Vector2(dir*13, 5)
	var hand := front_shoulder + Vector2(dir*14, 28)
	if pose in ["cut", "draw"]:
		hand = front_shoulder + Vector2(dir*50, -34)
	elif pose == "thrust":
		hand = front_shoulder + Vector2(dir*59, 4)
	elif pose == "hit":
		hand = front_shoulder + Vector2(-dir*22, 18)
	elif pose == "bow":
		hand = front_shoulder + Vector2(dir*8, 34)
	elif pose in ["guard", "advance", "retreat", "recover"]:
		hand = front_shoulder + Vector2(dir*26, -9)
	elif pose == "blunt":
		hand = front_shoulder + Vector2(dir*42, -14)
	var other_hand := back_shoulder + Vector2(dir*8, 30)
	if pose in ["cut", "thrust", "draw", "blunt"]:
		other_hand = hand + Vector2(-dir*9, 7)
	elif pose == "bow":
		other_hand = back_shoulder + Vector2(-dir*8, 34)
	if str(f.injury) == "片手持ち":
		other_hand = back_shoulder + Vector2(-dir*6, 46)
	draw_line(shoulder + Vector2(-dir*10,0), back_shoulder, skin, 9)
	draw_line(back_shoulder, other_hand, skin, 8)
	draw_line(shoulder + Vector2(dir*10,0), front_shoulder, skin, 9)
	draw_line(front_shoulder, hand, skin, 8)
	# Blade follows the hand pose and stays on the same line used for reach readability.
	var blade_start := (hand + other_hand) * 0.5
	var blade_tip := blade_start + Vector2(dir * (108 if pose in ["cut", "draw", "thrust", "blunt"] else 74), (-2 if pose == "thrust" else -25 if pose in ["cut", "draw"] else -8))
	var blade_color := Color("b8b7aa") if not wooden else Color("9b7047")
	draw_line(blade_start, blade_tip, blade_color, 5 if wooden else 3)
	draw_line(blade_start + Vector2(-dir*5,5), blade_start + Vector2(dir*5,-5), Color("d8bd84"), 4)
	if str(f.injury) == "片手持ち":
		draw_string(BURAI_FONT, Vector2(x - 28, y - 178), "片手", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("f3d36e"))
	elif str(f.injury) == "足を引きずる":
		draw_string(BURAI_FONT, Vector2(x - 32, y - 178), "足傷", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("f3d36e"))
	if str(f.action) == "降参":
		draw_string(BURAI_FONT, Vector2(x-24, y-194), "降参", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffe2a6"))
	# Ground contact markers.
	draw_ellipse_placeholder(left_foot + Vector2(0, 3), Vector2(9, 3), Color(0,0,0,0.3))

func draw_ellipse_placeholder(center: Vector2, radii: Vector2, color: Color) -> void:
	draw_set_transform(center)
	draw_circle(Vector2.ZERO, radii.x, color)
	draw_set_transform(Vector2.ZERO)

