extends Node3D

@export var pop_height: float = 0.65
@export var min_airtime: float = 0.35
@export var max_airtime: float = 0.85

var _board: Node3D
var _base_pos: Vector3
var _active_tweens: Array[Tween] = []

func _ready() -> void:
	_base_pos = position
	_configure_viewport_and_rig()
	_build_skateboard()

func _configure_viewport_and_rig() -> void:
	var vp := get_parent() as SubViewport
	if vp == null:
		return

	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	var container := vp.get_parent() as SubViewportContainer
	if container != null:
		container.stretch = true
		container.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var cam := vp.get_node_or_null("Camera3D") as Camera3D
	if cam == null:
		cam = Camera3D.new()
		cam.name = "Camera3D"
		vp.add_child(cam)

	cam.current = true
	cam.fov = 42.0
	cam.position = Vector3(0.0, 1.55, 3.4)
	cam.look_at(Vector3.ZERO, Vector3.UP)

	var light := vp.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if light == null:
		light = DirectionalLight3D.new()
		light.name = "DirectionalLight3D"
		vp.add_child(light)

	light.rotation_degrees = Vector3(-45.0, 35.0, 0.0)
	light.light_energy = 1.5

func _build_skateboard() -> void:
	if _board != null and is_instance_valid(_board):
		_board.queue_free()

	_board = Node3D.new()
	_board.name = "BoardMesh"
	add_child(_board)

	# Üst yüz (siyah grip tape)
	var top_mat := StandardMaterial3D.new()
	top_mat.albedo_color = Color(0.08, 0.08, 0.08)
	top_mat.roughness = 0.9

	var top_deck := MeshInstance3D.new()
	var top_box := BoxMesh.new()
	top_box.size = Vector3(1.65, 0.035, 0.46)
	top_deck.mesh = top_box
	top_deck.material_override = top_mat
	top_deck.position = Vector3(0.0, 0.0175, 0.0)
	_board.add_child(top_deck)

	# Alt yüz (ahşap deck)
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.76, 0.56, 0.34)
	wood_mat.roughness = 0.65

	var bot_deck := MeshInstance3D.new()
	var bot_box := BoxMesh.new()
	bot_box.size = Vector3(1.65, 0.035, 0.46)
	bot_deck.mesh = bot_box
	bot_deck.material_override = wood_mat
	bot_deck.position = Vector3(0.0, -0.0175, 0.0)
	_board.add_child(bot_deck)

	# Truck'lar (metal)
	var metal_mat := StandardMaterial3D.new()
	metal_mat.albedo_color = Color(0.78, 0.80, 0.84)
	metal_mat.metallic = 0.85
	metal_mat.roughness = 0.25

	for x_pos in [-0.48, 0.48]:
		var truck := MeshInstance3D.new()
		var t_box := BoxMesh.new()
		t_box.size = Vector3(0.08, 0.08, 0.48)
		truck.mesh = t_box
		truck.material_override = metal_mat
		truck.position = Vector3(x_pos, -0.075, 0.0)
		_board.add_child(truck)

	# 4 Tekerlek (krem)
	var wheel_mat := StandardMaterial3D.new()
	wheel_mat.albedo_color = Color(0.96, 0.93, 0.84)
	wheel_mat.roughness = 0.35

	for x_pos in [-0.48, 0.48]:
		for z_pos in [-0.24, 0.24]:
			var wheel := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.07
			cyl.bottom_radius = 0.07
			cyl.height = 0.055
			wheel.mesh = cyl
			wheel.material_override = wheel_mat
			wheel.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			wheel.position = Vector3(x_pos, -0.095, z_pos)
			_board.add_child(wheel)

func _kill_tweens() -> void:
	for tw in _active_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_active_tweens.clear()

func play_trick(trick_name: String, airtime: float = 0.55) -> void:
	if _board == null:
		_build_skateboard()

	_kill_tweens()

	var n := trick_name.to_lower().strip_edges()
	var dur := clampf(airtime, min_airtime, max_airtime)

	position = _base_pos
	rotation = Vector3.ZERO
	_board.rotation = Vector3.ZERO

	# 1) Pop (yukarı zıplayıp inme)
	var pop_tw := create_tween()
	_active_tweens.append(pop_tw)
	pop_tw.tween_property(self, "position:y", _base_pos.y + pop_height, dur * 0.45) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pop_tw.tween_property(self, "position:y", _base_pos.y, dur * 0.55) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# 2) Yatay dönüş (shuv / 360 / tre / laser) ve takla (X ekseni)
	var flip_turns := 0.0
	var shuv_turns := 0.0

	if "double" in n:
		flip_turns = 2.0
	elif "flip" in n or "heel" in n or "impossible" in n or "dolphin" in n:
		flip_turns = 1.0

	if "360" in n or "tre" in n or "laser" in n:
		shuv_turns = 1.0
	elif "shuv" in n or "varial" in n or "big" in n or "hardflip" in n or "inward" in n:
		shuv_turns = 0.5

	if "heel" in n or "laser" in n:
		flip_turns *= -1.0
	if "bs" in n or "backside" in n or "front" in n:
		shuv_turns *= -1.0

	var target_rot := Vector3(TAU * flip_turns, TAU * shuv_turns, 0.0)
	var rot_tw := create_tween()
	_active_tweens.append(rot_tw)
	rot_tw.tween_property(_board, "rotation", target_rot, dur) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

	# Hareket bitiminde açıyı tam sıfırla
	var reset_tw := create_tween()
	_active_tweens.append(reset_tw)
	reset_tw.tween_interval(dur + 0.02)
	reset_tw.tween_callback(func() -> void:
		if is_instance_valid(_board):
			_board.rotation = Vector3.ZERO
		position = _base_pos
	)
