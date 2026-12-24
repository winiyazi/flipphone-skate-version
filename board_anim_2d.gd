extends Node2D

@export var sprite_path: NodePath = NodePath("AnimatedSprite2D")
@export var pop_height: float = 42.0
@export var min_airtime: float = 0.35
@export var max_airtime: float = 0.85

@onready var _sprite: AnimatedSprite2D = get_node_or_null(sprite_path)

var _base_pos: Vector2
var _base_scale: Vector2
var _active_tweens: Array[Tween] = []

func _ready() -> void:
	_base_pos = position
	_base_scale = scale if scale != Vector2.ZERO else Vector2.ONE
	if _sprite == null:
		_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if _sprite != null and _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation("default"):
		_sprite.play("default")

func _kill_active_tweens() -> void:
	for tw in _active_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_active_tweens.clear()

func _reset_transforms() -> void:
	position = _base_pos
	scale = _base_scale
	rotation = 0.0
	if _sprite != null:
		_sprite.position = Vector2.ZERO
		_sprite.rotation = 0.0
		_sprite.scale = Vector2.ONE
		_sprite.skew = 0.0
		_sprite.flip_v = false

func play_trick(trick_name: String, airtime: float = 0.55) -> void:
	if _sprite == null:
		_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if _sprite == null:
		return

	_kill_active_tweens()
	_reset_transforms()

	var n := trick_name.to_lower()
	var dur := clampf(airtime, min_airtime, max_airtime)

	# 1) Dikey pop ve iniş (sadece BoardAnim2D Y ekseni)
	var pop_tw := create_tween()
	_active_tweens.append(pop_tw)
	pop_tw.tween_property(self, "position:y", _base_pos.y - pop_height, dur * 0.45) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pop_tw.tween_property(self, "position:y", _base_pos.y, dur * 0.55) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# 2) Yatay dönüş (shuv / 360 / tre / laser)
	var turns := 0.0
	if "360" in n or "tre" in n or "laser" in n:
		turns = 1.0
	elif "shuv" in n or "varial" in n or "big" in n:
		turns = 0.5
	if "bs" in n or "front" in n:
		turns *= -1.0

	if not is_zero_approx(turns):
		var rot_tw := create_tween()
		_active_tweens.append(rot_tw)
		rot_tw.tween_property(_sprite, "rotation", TAU * turns, dur) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

	# 3) Flip / heel takla hissi (büyütmeden scale:y + flip_v + skew)
	var is_flip := (
		"flip" in n
		or "heel" in n
		or "impossible" in n
		or "dolphin" in n
		or "hardflip" in n
		or "inward" in n
	)
	if is_flip:
		var flips := 2 if "double" in n else 1
		var is_heel := ("heel" in n or "laser" in n)
		var skew_peak := 0.22 if is_heel else -0.22
		var step := dur / float(flips * 4)

		var flip_tw := create_tween()
		_active_tweens.append(flip_tw)
		for _i in range(flips):
			flip_tw.tween_property(_sprite, "scale:y", 0.22, step) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			flip_tw.tween_callback(func() -> void:
				if is_instance_valid(_sprite):
					_sprite.flip_v = not _sprite.flip_v
					_sprite.skew = skew_peak
			)
			flip_tw.tween_property(_sprite, "scale:y", 1.0, step) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			flip_tw.tween_property(_sprite, "scale:y", 0.22, step) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			flip_tw.tween_callback(func() -> void:
				if is_instance_valid(_sprite):
					_sprite.flip_v = not _sprite.flip_v
					_sprite.skew = 0.0
			)
			flip_tw.tween_property(_sprite, "scale:y", 1.0, step) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Bitişte tüm eksenleri kesin sıfırla
	var finish_tw := create_tween()
	_active_tweens.append(finish_tw)
	finish_tw.tween_interval(dur + 0.02)
	finish_tw.tween_callback(_reset_transforms)
