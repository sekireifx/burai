extends Control
class_name ArenaView

const BURAI_FONT: Font = preload("res://assets/fonts/NotoSansJP-VF.ttf")

var sim: FightSim
var wooden := false
var room := "dojo"
var stage: SubViewport
var world_root: Node3D
var camera: Camera3D
var fighters_3d: Array[Dictionary] = []
var elapsed_render := 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(0, 660)
	_build_stage()

func set_bout(value: FightSim, is_wooden: bool, location: String) -> void:
	sim = value
	wooden = is_wooden
	room = location
	if is_inside_tree():
		_update_scene(0.0)
	queue_redraw()

func _build_stage() -> void:
	var container := SubViewportContainer.new()
	container.name = "Combat3D"
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)
	stage = SubViewport.new()
	stage.name = "CombatViewport"
	stage.size = Vector2i(720, 660)
	stage.own_world_3d = true
	stage.transparent_bg = false
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(stage)
	world_root = Node3D.new()
	world_root.name = "Dojo3D"
	stage.add_child(world_root)
	_build_environment()
	_build_dojo()
	camera = Camera3D.new()
	camera.position = Vector3(0, 3.95, 15.2)
	camera.rotation_degrees = Vector3(-8.5, 0, 0)
	camera.fov = 24.5
	camera.current = true
	stage.add_child(camera)
	for side in 2:
		fighters_3d.append(_build_fighter(side))

func _build_environment() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("292925")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bdb4a2")
	env.ambient_light_energy = 0.58
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = env
	world_root.add_child(environment)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42, -24, 0)
	key.light_color = Color("f4dfba")
	key.light_energy = 0.82
	key.shadow_enabled = true
	world_root.add_child(key)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-4.4, 4.2, 3.0)
	fill.light_color = Color("9fb5d1")
	fill.light_energy = 0.24
	fill.omni_range = 12.0
	world_root.add_child(fill)

func _mat(color: Color, roughness: float = 0.82, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _mesh(parent: Node3D, name: String, shape: PrimitiveMesh, material: Material, pos: Vector3, scale_value: Vector3 = Vector3.ONE, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = name
	instance.mesh = shape
	instance.material_override = material
	instance.position = pos
	instance.scale = scale_value
	instance.rotation_degrees = rot
	parent.add_child(instance)
	return instance

func _box(parent: Node3D, name: String, size_value: Vector3, material: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size_value
	return _mesh(parent, name, shape, material, pos, Vector3.ONE, rot)

func _sphere(parent: Node3D, name: String, radius: float, material: Material, pos: Vector3, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radius = radius
	shape.height = radius * 2.0
	shape.radial_segments = 12
	shape.rings = 8
	return _mesh(parent, name, shape, material, pos, scale_value)

func _cylinder(parent: Node3D, name: String, top: float, bottom: float, height: float, material: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = top
	shape.bottom_radius = bottom
	shape.height = height
	shape.radial_segments = 10
	return _mesh(parent, name, shape, material, pos, Vector3.ONE, rot)

func _build_dojo() -> void:
	var plaster := _mat(Color("817765"))
	var beam := _mat(Color("44362b"))
	var tatami := _mat(Color("a48d60"))
	var edge := _mat(Color("4d4031"))
	_box(world_root, "Rear plaster wall", Vector3(15.0, 5.5, 0.24), plaster, Vector3(0, 2.45, -3.2))
	for x in [-7.1, -3.55, 0.0, 3.55, 7.1]:
		_box(world_root, "Timber post", Vector3(0.13, 5.45, 0.3), beam, Vector3(x, 2.45, -3.0))
	for y in [0.35, 4.85]:
		_box(world_root, "Dojo crossbeam", Vector3(14.3, 0.22, 0.34), beam, Vector3(0, y, -3.0))
	for i in range(7):
		var x := -5.8 + i * 1.93
		_box(world_root, "Shoji panel", Vector3(1.73, 3.35, 0.05), _mat(Color("c4b89a")), Vector3(x, 2.55, -3.03))
		for y in [1.55, 2.55, 3.55]:
			_box(world_root, "Shoji lattice", Vector3(1.72, 0.035, 0.06), beam, Vector3(x, y, -2.98))
	for x in [-5.8, -3.87, -1.94, 0, 1.94, 3.87, 5.8]:
		_box(world_root, "Shoji lattice", Vector3(0.035, 3.3, 0.06), beam, Vector3(x, 2.55, -2.98))
	var floor_shape := BoxMesh.new()
	floor_shape.size = Vector3(15.5, 0.2, 9.0)
	_mesh(world_root, "Raised dojo floor", floor_shape, edge, Vector3(0, -0.17, 0))
	for i in 5:
		var z := -2.7 + i * 1.25
		_box(world_root, "Tatami mat", Vector3(13.6, 0.035, 1.19), tatami, Vector3(0, -0.045, z))
		for x in [-6.85, 6.85]:
			_box(world_root, "Tatami border", Vector3(0.06, 0.04, 1.18), _mat(Color("514735")), Vector3(x, -0.02, z))
	# A modest hanging dojo plaque gives the back wall scale and depth.
	_box(world_root, "Hanging sign", Vector3(1.05, 1.7, 0.09), _mat(Color("d6c69f")), Vector3(0, 3.65, -2.72))
	_box(world_root, "Sign top cord", Vector3(1.35, 0.07, 0.1), beam, Vector3(0, 4.56, -2.68))
	var lantern_material := _mat(Color("a94b32"), 0.65)
	for x in [-6.55, 6.55]:
		_cylinder(world_root, "Lantern", 0.22, 0.28, 0.58, lantern_material, Vector3(x, 3.25, -2.45))
		var glow := OmniLight3D.new()
		glow.position = Vector3(x, 3.2, -2.0)
		glow.light_color = Color("ffbd69")
		glow.light_energy = 0.28
		glow.omni_range = 3.2
		world_root.add_child(glow)

func _build_fighter(side: int) -> Dictionary:
	var root := Node3D.new()
	root.name = "Fighter_%d" % side
	world_root.add_child(root)
	var red := side == 0
	var cloth := _mat(Color("8f392e") if red else Color("315269"))
	var cloth_light := _mat(Color("b2533e") if red else Color("527890"))
	var dark := _mat(Color("282724"))
	var skin := _mat(Color("d5ad83"))
	var cord := _mat(Color("d3b879"))
	var steel := _mat(Color("d0d2ce"), 0.27, 0.72)
	var wood := _mat(Color("91663e"), 0.58)
	var body := Node3D.new()
	body.name = "BodyRig"
	root.add_child(body)
	# Layered hakama and short haori with flared cloth panels.
	_cylinder(body, "Hakama waist", 0.46, 0.58, 0.35, dark, Vector3(0, 1.08, 0))
	_box(body, "Front hakama pleat", Vector3(0.82, 0.72, 0.19), _mat(Color("34322e")), Vector3(0, 0.73, 0.13))
	for s in [-1.0, 1.0]:
		_box(body, "Hakama side pleat", Vector3(0.32, 0.68, 0.36), dark, Vector3(s * 0.31, 0.73, -0.02), Vector3(0, 0, s * -8.0))
	_cylinder(body, "Obi sash", 0.48, 0.5, 0.18, cord, Vector3(0, 1.28, 0))
	_cylinder(body, "Lacquered scabbard", 0.065, 0.075, 0.92, dark, Vector3(-0.31, 1.3, -0.14), Vector3(0, 0, 90))
	var chest := _cylinder(body, "Crossed kimono torso", 0.39, 0.31, 0.92, cloth, Vector3(0, 1.83, 0))
	chest.rotation_degrees.z = 4 if red else -4
	_box(body, "Kimono lapel A", Vector3(0.11, 0.78, 0.46), _mat(Color("d8c6a1")), Vector3(-0.04, 1.8, 0.26), Vector3(0, 0, -30))
	_box(body, "Kimono lapel B", Vector3(0.1, 0.68, 0.47), cloth_light, Vector3(0.12, 1.74, 0.28), Vector3(0, 0, 28))
	# Head with cheeks, eyes, brows, tied hair, and topknot.
	var neck := _cylinder(body, "Neck", 0.12, 0.14, 0.22, skin, Vector3(0, 2.31, 0))
	var head := Node3D.new()
	head.name = "HeadJoint"
	head.position = Vector3(0, 2.56, 0)
	body.add_child(head)
	_sphere(head, "Face", 0.28, skin, Vector3(0, 0, 0), Vector3(0.86, 1.05, 0.86))
	_sphere(head, "Hair cap", 0.29, dark, Vector3(0, 0.16, -0.02), Vector3(1.0, 0.47, 0.94))
	_sphere(head, "Topknot", 0.115, dark, Vector3(0, 0.35, -0.01), Vector3(0.74, 1.25, 0.74))
	for s in [-1.0, 1.0]:
		_sphere(head, "Ear", 0.07, skin, Vector3(s * 0.245, -0.005, 0.0))
		_sphere(head, "Eye", 0.035, dark, Vector3(s * 0.09, 0.035, 0.245))
		_box(head, "Eyebrow", Vector3(0.105, 0.026, 0.035), dark, Vector3(s * 0.09, 0.1, 0.245), Vector3(0, 0, s * -8.0))
	_box(head, "Mouth", Vector3(0.09, 0.025, 0.025), dark, Vector3(0.015, -0.11, 0.245))
	# Pivoted shoulders and elbows let the weapon path read as jointed fencing.
	var arms: Array[Dictionary] = []
	for side_sign in [-1.0, 1.0]:
		var shoulder := Node3D.new()
		shoulder.name = "Shoulder_Back" if side_sign < 0.0 else "Shoulder_Front"
		shoulder.position = Vector3(side_sign * 0.3, 2.11, 0.02)
		body.add_child(shoulder)
		_sphere(shoulder, "Shoulder cloth", 0.23, cloth_light, Vector3(0, -0.02, 0), Vector3(1.2, 0.88, 1.0))
		_box(shoulder, "Haori sleeve", Vector3(0.32, 0.39, 0.38), cloth_light, Vector3(0, -0.18, 0.03), Vector3(0, 0, side_sign * 12.0))
		var elbow := Node3D.new()
		elbow.name = "Elbow_Back" if side_sign < 0.0 else "Elbow_Front"
		elbow.position = Vector3(-side_sign * 0.14, -0.27, 0.02)
		shoulder.add_child(elbow)
		_cylinder(elbow, "Forearm sleeve", 0.12, 0.15, 0.37, cloth, Vector3(side_sign * 0.03, -0.16, 0), Vector3(0, 0, side_sign * -20.0))
		var hand := Node3D.new()
		hand.name = "Hand_%s" % str(side_sign)
		hand.position = Vector3(-side_sign * 0.11, -0.35, 0.26)
		elbow.add_child(hand)
		_sphere(hand, "Hand", 0.105, skin, Vector3.ZERO, Vector3(0.9, 1.1, 0.8))
		arms.append({"shoulder": shoulder, "elbow": elbow, "hand": hand})
	# Articulated legs with visible wrapped calves and sandal feet.
	var legs: Array[Dictionary] = []
	for side_sign in [-1.0, 1.0]:
		var hip := Node3D.new()
		hip.name = "Hip_%s" % str(side_sign)
		hip.position = Vector3(side_sign * 0.22, 1.03, 0)
		body.add_child(hip)
		_cylinder(hip, "Upper hakama leg", 0.14, 0.22, 0.58, dark, Vector3(0, -0.3, 0), Vector3(0, 0, side_sign * -3.0))
		var knee := Node3D.new()
		knee.name = "Knee_%s" % str(side_sign)
		knee.position = Vector3(0, -0.58, 0)
		hip.add_child(knee)
		_cylinder(knee, "Shin wraps", 0.11, 0.14, 0.53, _mat(Color("746b59")), Vector3(0, -0.27, 0))
		var foot := Node3D.new()
		foot.name = "Foot_%s" % str(side_sign)
		foot.position = Vector3(0, -0.475, 0.04)
		knee.add_child(foot)
		_box(foot, "Straw sandal", Vector3(0.37, 0.09, 0.22), dark, Vector3(0.05, 0, 0.04))
		_box(foot, "Sandal thong", Vector3(0.11, 0.025, 0.16), cord, Vector3(0.07, 0.055, 0.04))
		legs.append({"hip": hip, "knee": knee, "foot": foot})
	# Separate sword grip, guard, and blade/wooden practice weapon meshes.
	var sword := Node3D.new()
	sword.name = "KatanaRig"
	sword.position = Vector3(0, 0.95, 0.32)
	body.add_child(sword)
	_box(sword, "Tsuka grip", Vector3(0.13, 0.72, 0.12), dark, Vector3(0, 0.34, 0))
	for i in 5:
		_box(sword, "Grip wrap", Vector3(0.15, 0.035, 0.14), cord, Vector3(0, 0.12 + i * 0.12, 0.01), Vector3(0, 0, 35 if i % 2 == 0 else -35))
	_cylinder(sword, "Tsuba guard", 0.2, 0.2, 0.07, cord, Vector3(0, 0.72, 0), Vector3(90, 0, 0))
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.075, 1.55, 0.035)
	_mesh(sword, "Bokken" if wooden else "Forged blade", blade_mesh, wood if wooden else steel, Vector3(0, 1.49, 0))
	_box(sword, "Blade ridge", Vector3(0.018, 1.44, 0.012), _mat(Color("b78a58") if wooden else Color("eef0e8"), 0.2, 0.7), Vector3(0.028, 1.49, 0.025))
	var animation_player := AnimationPlayer.new()
	animation_player.name = "CombatAnimationPlayer"
	root.add_child(animation_player)
	var library := AnimationLibrary.new()
	var motion_library := _authored_motion_keys()
	for key in motion_library:
		var animation: Animation = _make_animation(str(key), motion_library[key], side)
		library.add_animation(str(key), animation)
	animation_player.add_animation_library("", library)
	return {"root": root, "body": body, "head": head, "arms": arms, "legs": legs, "sword": sword, "side": side, "animation": animation_player, "active_animation": "", "last_pose": "", "pose_started": 0.0, "last_injury": "", "injury_started": -99.0}

func _authored_motion_keys() -> Dictionary:
	# Each sample is a distinct authored body lean, sword angle, and elbow bend.
	# The denser attack curve includes weight shift, strike path, contact, and recovery.
	return {
		"cut": [
			[0.00, 0.02, -0.08, 0.12], [0.06, -0.02, -0.20, 0.18], [0.12, -0.08, -0.36, 0.24],
			[0.18, -0.12, -0.52, 0.31], [0.24, -0.10, -0.66, 0.37], [0.30, -0.04, -0.78, 0.42],
			[0.36, 0.06, -0.82, 0.48], [0.42, 0.20, -0.68, 0.54], [0.48, 0.34, -0.35, 0.60],
			[0.54, 0.40, 0.18, 0.66], [0.60, 0.32, 0.76, 0.60], [0.66, 0.12, 1.12, 0.52],
			[0.72, -0.08, 1.30, 0.44], [0.78, -0.18, 1.12, 0.37], [0.84, -0.14, 0.76, 0.30],
			[0.90, -0.07, 0.40, 0.23], [0.96, -0.02, 0.12, 0.17], [1.00, 0.00, 0.02, 0.13]
		],
		"thrust": [[0.0,0.0,-0.06,0.10],[0.07,-0.03,-0.10,0.14],[0.14,-0.08,-0.16,0.20],[0.21,-0.13,-0.24,0.28],[0.28,-0.16,-0.32,0.35],[0.35,-0.10,-0.40,0.44],[0.42,0.0,-0.50,0.54],[0.49,0.13,-0.58,0.62],[0.56,0.27,-0.65,0.68],[0.63,0.39,-0.70,0.73],[0.70,0.45,-0.68,0.76],[0.76,0.40,-0.54,0.70],[0.82,0.29,-0.38,0.59],[0.88,0.17,-0.24,0.44],[0.94,0.08,-0.14,0.28],[1.0,0.0,-0.06,0.16]],
		"guard": [[0.0,0.0,0.0,0.14],[0.14,0.015,-0.02,0.17],[0.28,0.0,0.015,0.14],[0.42,-0.012,0.0,0.12],[0.56,0.0,-0.015,0.15],[0.70,0.012,0.01,0.17],[0.84,0.0,0.0,0.14],[1.0,0.0,0.0,0.14]],
		"retreat": [[0.0,0.0,0.0,0.14],[0.14,-0.06,-0.10,0.18],[0.28,-0.13,-0.20,0.24],[0.42,-0.17,-0.26,0.29],[0.56,-0.12,-0.22,0.27],[0.70,-0.06,-0.16,0.23],[0.84,-0.025,-0.08,0.18],[1.0,0.0,0.0,0.14]],
		"hit": [[0.0,0.0,0.0,0.14],[0.12,-0.08,0.16,0.22],[0.25,-0.20,0.42,0.34],[0.38,-0.28,0.68,0.45],[0.5,-0.22,0.54,0.39],[0.62,-0.14,0.34,0.31],[0.76,-0.07,0.16,0.22],[0.88,-0.02,0.04,0.16],[1.0,0.0,0.0,0.14]],
		"fall": [[0.0,0.0,0.0,0.15],[0.12,-0.12,0.20,0.25],[0.24,-0.26,0.42,0.36],[0.36,-0.44,0.72,0.52],[0.5,-0.72,1.04,0.72],[0.64,-0.98,1.26,0.90],[0.78,-1.15,1.18,0.82],[0.9,-1.22,0.82,0.53],[1.0,-1.24,0.58,0.42]],
		"bow": [[0.0,0.0,0.0,0.14],[0.14,-0.04,0.08,0.19],[0.28,-0.10,0.18,0.25],[0.42,-0.17,0.28,0.32],[0.56,-0.20,0.32,0.35],[0.7,-0.16,0.25,0.29],[0.84,-0.08,0.12,0.20],[1.0,0.0,0.0,0.14]],
		"one_hand": [[0.0,0.0,0.0,0.14],[0.14,0.0,-0.08,0.16],[0.28,-0.02,-0.20,0.22],[0.42,-0.04,-0.32,0.30],[0.56,-0.02,-0.36,0.34],[0.7,0.0,-0.30,0.31],[0.84,0.0,-0.20,0.23],[1.0,0.0,-0.12,0.16]]
	}

func _make_animation(name: String, poses: Array, side: int) -> Animation:
	var animation := Animation.new()
	animation.resource_name = name
	animation.length = 1.0
	animation.loop_mode = Animation.LOOP_LINEAR if name == "guard" else Animation.LOOP_NONE
	var direction := 1.0 if side == 0 else -1.0
	for path_name in ["BodyRig:rotation", "BodyRig/KatanaRig:rotation", "BodyRig/Shoulder_Front:rotation", "BodyRig/Shoulder_Front/Elbow_Front:rotation"]:
		var track := animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(track, NodePath(path_name))
		animation.value_track_set_update_mode(track, Animation.UPDATE_CONTINUOUS)
		for pose in poses:
			var t := float(pose[0])
			var body_angle := float(pose[1])
			var sword_angle := float(pose[2])
			var elbow_angle := float(pose[3])
			var value := Vector3(0, 0, -direction * body_angle)
			if path_name == "BodyRig:rotation":
				value = Vector3(0, 0, -direction * body_angle)
			elif path_name == "BodyRig/KatanaRig:rotation":
				value = Vector3(0, 0, -direction * sword_angle)
			elif path_name == "BodyRig/Shoulder_Front:rotation":
				value = Vector3(0, 0, -direction * (0.18 + sword_angle * 0.42))
			else:
				value = Vector3(0, 0, direction * elbow_angle)
			animation.track_insert_key(track, t, value)
		animation.track_set_interpolation_type(track, Animation.INTERPOLATION_CUBIC)
	return animation

func _process(delta: float) -> void:
	if sim == null or fighters_3d.size() != 2:
		return
	elapsed_render += delta
	_update_scene(delta)
	queue_redraw()

func _update_scene(_delta: float) -> void:
	if sim == null or sim.fighters.size() < 2:
		return
	for index in 2:
		var data: Dictionary = fighters_3d[index]
		var f: Dictionary = sim.fighters[index]
		var root: Node3D = data.root
		var body: Node3D = data.body
		var side := int(data.side)
		var dir := 1.0 if side == 0 else -1.0
		var pose := str(f.pose)
		var animation_player: AnimationPlayer = data.animation
		var sim_x := float(f.x) + (float(f.y) * 0.22)
		# Keep weapon trails and the whole fighter inside the narrower phone
		# camera when FightSim footwork reaches the arena boundary.
		var screen_x := clampf((sim_x - 360.0) / 55.0, -2.3, 2.3)
		root.position = Vector3(screen_x, 0, 0.15 if side == 0 else -0.18)
		root.rotation.y = 1.0 if side == 0 else -1.0
		var attacking := pose in ["cut", "thrust", "draw", "blunt"]
		var phase := fposmod(elapsed_render * 0.85 + side * 0.45, 1.0)
		var advance := pose == "advance"
		var retreat := pose in ["retreat", "miss"]
		var fall := pose == "fall"
		var hit := pose == "hit"
		var bow := pose == "bow"
		var transition := str(f.injury) == "片手持ち"
		if str(data.last_pose) != pose:
			data.last_pose = pose
			data.pose_started = elapsed_render
		if str(data.last_injury) != str(f.injury):
			data.last_injury = str(f.injury)
			data.injury_started = sim.elapsed
		var cycle := sin(elapsed_render * 8.0 + side * 1.4)
		var motion_name := "guard"
		if str(f.phase) in ["windup", "strike", "recovery"] and str(f.attack_id) in ["cut", "thrust", "draw", "blunt"]:
			motion_name = "thrust" if str(f.attack_id) == "thrust" else "cut"
		elif fall:
			motion_name = "fall"
		elif hit:
			motion_name = "hit"
		elif bow:
			motion_name = "bow"
		elif retreat:
			motion_name = "retreat"
		elif transition and sim.elapsed - float(data.injury_started) < 0.82:
			motion_name = "one_hand"
		var motion_position := fposmod(elapsed_render, 1.0)
		if motion_name in ["cut", "thrust"]:
			if str(f.phase) == "windup":
				motion_position = 0.30 * (1.0 - clampf(float(f.timer) / maxf(0.01, float(f.phase_total)), 0.0, 1.0))
			elif str(f.phase) == "strike":
				motion_position = 0.30 + 0.33 * (1.0 - clampf(float(f.timer) / 0.11, 0.0, 1.0))
			else:
				motion_position = 0.63 + 0.37 * clampf(1.0 - float(f.timer) / maxf(0.01, float(f.phase_total)), 0.0, 1.0)
		elif motion_name == "guard":
			motion_position = fposmod(elapsed_render * 0.72, 1.0)
		else:
			motion_position = clampf((elapsed_render - float(data.pose_started)) / 0.72, 0.0, 1.0)
		if str(data.active_animation) != motion_name:
			animation_player.play(motion_name, 0.12)
			data.active_animation = motion_name
		animation_player.seek(motion_position, true)
		body.position.y = 0.035 * sin(elapsed_render * 3.2 + side) if not fall else -0.63
		body.rotation.z = 0.0
		body.rotation.x = 0.0
		if advance:
			body.position.x = dir * 0.10
		elif retreat:
			body.position.x = -dir * 0.10
		var authored_pose := motion_name != "guard" and (motion_name in ["cut", "thrust", "fall", "hit", "bow", "retreat", "one_hand"])
		if authored_pose:
			pass
		elif bow:
			body.rotation.z = -0.14
		elif hit:
			body.rotation.z = -dir * 0.16
		elif fall:
			body.rotation.z = dir * 1.25
		elif attacking:
			# A multi-stage anticipation / lunge / follow-through curve, sampled from the simulation pose.
			var strike := sin(phase * PI)
			body.rotation.z = -dir * (0.12 + strike * (0.32 if pose != "thrust" else 0.16))
		for arm_index in 2:
			var arm: Dictionary = data.arms[arm_index]
			var sign_value := -1.0 if arm_index == 0 else 1.0
			var shoulder: Node3D = arm.shoulder
			var elbow: Node3D = arm.elbow
			if authored_pose:
				pass
			elif fall:
				shoulder.rotation.z = sign_value * 0.65
				elbow.rotation.z = sign_value * 0.75
			elif hit:
				shoulder.rotation.z = -dir * (0.9 if arm_index == 1 else -0.65)
				elbow.rotation.z = dir * 0.55
			elif bow:
				shoulder.rotation.z = sign_value * 0.28
				elbow.rotation.z = -0.25
			elif attacking:
				var wave := sin(phase * PI)
				shoulder.rotation.z = -dir * (0.52 + wave * 0.92) + sign_value * 0.08
				elbow.rotation.z = dir * (0.82 - wave * 0.76)
			elif advance or retreat:
				shoulder.rotation.z = sign_value * 0.20 + cycle * 0.07
				elbow.rotation.z = -0.25
			else:
				shoulder.rotation.z = -dir * (0.46 if arm_index == 1 else 0.16) + cycle * 0.025
				elbow.rotation.z = dir * (0.45 if arm_index == 1 else 0.12)
			if transition and arm_index == 0:
				shoulder.rotation.z = sign_value * 0.72
				elbow.rotation.z = -sign_value * 0.45
		for leg_index in 2:
			var leg: Dictionary = data.legs[leg_index]
			var sign_leg := -1.0 if leg_index == 0 else 1.0
			var walking := advance or retreat
			var swing := sin(elapsed_render * 9.0 + leg_index * PI) * (0.2 if walking else 0.025)
			var hip: Node3D = leg.hip
			var knee: Node3D = leg.knee
			var foot: Node3D = leg.foot
			hip.rotation.z = swing + (0.18 * sign_leg if fall else 0.0)
			knee.rotation.z = maxf(0.0, -swing * 0.65) + (0.2 if str(f.injury) == "足を引きずる" and leg_index == 0 else 0.0)
			foot.rotation.z = -hip.rotation.z - knee.rotation.z
			if walking and absf(sin(elapsed_render * 9.0 + leg_index * PI)) > 0.88:
				foot.position.y = -0.405
			else:
				foot.position.y = -0.475
		var sword: Node3D = data.sword
		if authored_pose:
			pass
		elif attacking:
			var arc := sin(phase * PI)
			sword.rotation.z = -dir * (0.38 + arc * (1.08 if pose == "cut" or pose == "blunt" else 0.55))
			sword.rotation.x = -0.18 if pose == "thrust" else 0.0
		elif retreat:
			sword.rotation.z = -dir * 0.3
		else:
			sword.rotation.z = -dir * 0.08
			sword.rotation.x = 0.0
		if fall:
			root.position.y = -0.2
		else:
			root.position.y = 0.0

func _draw() -> void:
	var w := size.x
	var h := size.y
	# The rendered world is real 3D; these labels are a compact 2D HUD over it.
	if sim == null or sim.fighters.size() < 2:
		return
	draw_rect(Rect2(12, 10, minf(w - 24, 235), 64), Color(0.08, 0.075, 0.07, 0.76), true)
	draw_string(BURAI_FONT, Vector2(22, 34), "%s • seed %d" % ["木刀稽古" if wooden else "真剣勝負", sim.seed_value], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("f0dfbd"))
	draw_string(BURAI_FONT, Vector2(22, 57), "%02d:%02d" % [int(sim.elapsed) / 60, int(sim.elapsed) % 60], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("f0dfbd"))
	var distance := absf(float(sim.fighters[1].x) - float(sim.fighters[0].x))
	draw_string(BURAI_FONT, Vector2(w * 0.5 - 42, h - 18), "間合い %03d" % int(distance), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("f0dfbd"))
	for i in 2:
		var fighter: Dictionary = sim.fighters[i]
		if str(fighter.injury) != "":
			var fx := (float(fighter.x) - 360.0) / 720.0 * w + w * 0.5
			draw_string(BURAI_FONT, Vector2(fx - 30, h * 0.29), "片手持ち" if str(fighter.injury) == "片手持ち" else "足傷", HORIZONTAL_ALIGNMENT_CENTER, 70, 14, Color("ffe09b"))

