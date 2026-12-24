class_name SkateSensor
extends Node

## FlipPhone Skate - Gyroscope, Fusion (Gyro+Mag+Accel) ve Accel-Only modlari
## icin stance normalize edilmis, oncelik sirali ve guven kontrollu kaykay sensoru.

signal trick_completed(trick_name: String, base_points: int, airtime: float, total_rotation: Vector3)
signal airborne_started
signal calibration_finished
signal landed(airtime: float)
signal telemetry_updated(line: String)

enum State { IDLE, CALIBRATING, AIRBORNE, SETTLING, COOLDOWN }
enum Mode { PROBING, GYRO, FUSION, ACCEL_ONLY }

const RAD_TO_DEG_F := 180.0 / PI
const PROBE_DURATION := 1.5
const SPIN_HEAD_TRIM := 0.04
const SPIN_TAIL_TRIM := 0.05
const PRE_MIN_STEP_DEG := 1.8
const MAG_MIN_VALID_UT := 5.0
const MAX_SAMPLE_DT := 0.05
const ACCEL_ONLY_REQ_TEXT := "pusula/jiroskop gerekir"
const VALID_FEET := ["REGULAR", "GOOFY"]
const VALID_MODIFIERS := ["NONE", "SWITCH", "FAKIE"]
const ACCEL_ONLY_SUPPORTED_TRICKS := [
	"OLLIE", "KICKFLIP", "HEELFLIP", "DOUBLE KICKFLIP", "DOUBLE HEELFLIP",
	"POP SHUVIT", "FS POP SHUVIT", "360 POP SHUVIT", "360 FS POP SHUVIT",
	"360 FLIP", "360 HARDFLIP", "360 INWARD HEELFLIP", "LASER FLIP",
]

# Accel-only heuristik sabitleri
const ACCEL_ONLY_SHUVIT_MIN_AIRTIME := 0.22
const ACCEL_ONLY_360_FLIP_SPIN_G := 1.18
const ACCEL_ONLY_DOUBLE_FLIP_SPIN_G := 1.52

# Mutually exclusive imza ve guven sabitleri
const MIN_CONFIDENCE_GYRO := 0.54
const MIN_CONFIDENCE_FUSION := 0.50
const MIN_CONFIDENCE_ACCEL := 0.48
const SECONDARY_LOCK_RATIO := 0.36

@export_group("Dengeli tempo ve ardisik tetiklenme korumasi")
@export var min_airtime := 0.28
@export var max_airtime := 4.0
@export var freefall_min_time := 0.055
@export var pop_launch_g_ratio := 2.05
@export var pop_launch_min_time := 0.10
@export var launch_impact_lock_time := 0.32
@export var min_valid_rotation_deg := 110.0
@export var min_rotation_coherence := 0.44
@export var rest_gyro_limit := 1.80
@export var rest_acc_jitter := 1.65
@export var rest_tolerance := 0.36
@export var rest_time := 0.20
@export var settle_time := 0.16
@export var cooldown_time := 0.42
@export var calibration_time := 1.3
@export var pre_launch_window := 0.14

@export_group("Jiroskop ve Fusion kararlilik ayarlari")
@export var gyro_crosstalk_ratio := 0.24
@export var secondary_axis_keep_deg := 115.0
@export var gyro_smoothing := 0.10
@export var midair_spin_lock_rate := 2.2
@export var landing_tail_trim_sec := 0.05
@export_range(0.0, 0.5, 0.01) var mag_fusion_weight := 0.16

@export_group("Jiroskopsuz mod (Ivme + Pusula / Sadece Ivme)")
@export var landing_debounce_extra := 0.05
@export var contact_confirm_time := 0.045
@export var rest_mag_speed := 100.0
@export var flip_half_threshold := 142.0
@export var flip_full_threshold := 225.0
@export var flip_double_threshold := 505.0
@export var flip_triple_threshold := 795.0
@export var yaw_half_threshold := 130.0
@export var yaw_full_threshold := 265.0
@export var yaw_triple_threshold := 445.0
@export var spin_acc_threshold := 1.50
@export var spin_double_threshold := 2.20
@export var mag_dominance := 0.35
@export var mag_min_plane_ratio := 0.09
@export var fast_mag_gain := 1.25
@export var accel_only_min_peak_g := 1.32
@export var lateral_dir_threshold := 1.15

@export_group("Yon kurallari (telefonda ters cikarsa isareti cevir)")
@export var kick_roll_sign := 1.0
@export var bs_yaw_sign := 1.0
@export var back_flip_pitch_sign := 1.0
@export var goofy_inverts_axes := false

@export_group("Sensor")
@export var force_no_gyro := false
@export var swap_xy := false
@export var gyro_deadband := 0.035

@export_group("Durus Pozisyonu")
@export var foot_stance := "REGULAR": set = set_foot_stance
@export var stance_modifier := "NONE": set = set_stance_modifier
@export var stance_mode := "REGULAR": set = set_stance
@export_range(0.0, 1.0, 0.01) var sensitivity := 0.42: set = set_sensitivity
var mirrored := false

var _syncing_stance := false
var _state: State = State.IDLE
var _flight_mode: Mode = Mode.GYRO
var _flight_has_gyro := false
var _has_sensors := false
var _no_data := false
var _simulating := false
var _direct_simulation := false
var _probe_time := 0.0
var _flight_sample_count := 0
var _rotation_sample_count := 0
var _trick_emitted := false
var _landing_emitted := false
var _landing_confirmed := false

var _gravity := 9.81
var _gravity_vec := Vector3(0.0, 0.0, 9.81)
var _acc_noise_floor := 0.0
var _gyro_bias := Vector3.ZERO

var _acc := Vector3.ZERO
var _acc_prev_sample := Vector3.ZERO
var _acc_mag := 0.0
var _acc_jitter := 0.0
var _acc_sample_dt := 0.0
var _gyro_raw := Vector3.ZERO
var _gyro_rate := Vector3.ZERO
var _gyro_prev_rate := Vector3.ZERO
var _mag := Vector3.ZERO
var _mag_prev := Vector3.ZERO
var _gyro_alive := false
var _mag_alive := false
var _gyro_zero_time := 0.0
var _mag_zero_time := 0.0
var _haptic_guard := 0.0

var _mag_sample_dt := 0.0
var _mag_speed := 0.0
var _mag_hz := 0.0
var _mag_yaw_accum := 0.0

var _flight_quat := Quaternion.IDENTITY
var _rot_deg := Vector3.ZERO
var _rot_abs_sum := Vector3.ZERO
var _peak_acc_in_flight := 0.0
var _launch_lateral_x := 0.0
var _launch_pitch_y := 0.0
var _launch_lat_x_sum := 0.0
var _launch_pitch_y_sum := 0.0
var _launch_dir_samples := 0
var _flight_acc_x_sum := 0.0
var _flight_acc_y_sum := 0.0
var _flight_acc_z_sum := 0.0
var _flight_acc_samples := 0
var _roll_max := 0.0
var _roll_min := 0.0
var _air_time := 0.0
var _freefall_time := 0.0
var _pop_launch_time := 0.0
var _had_freefall := false
var _rest_timer := 0.0
var _cooldown_timer := 0.0

var _contact_pending := false
var _contact_timer := 0.0
var _contact_airtime := 0.0
var _last_contact_airtime := 0.0

var _spin_samples: PackedVector2Array = PackedVector2Array()
var _last_spin_mean := 0.0
var _last_classified_trick := "-"
var _last_confidence := 0.0
var _last_telemetry := ""

var _pre_queue: Array = []
var _pre_time := 0.0

var _g_smooth := Vector3.ZERO
var _g_before := Vector3.ZERO
var _g_after_sum := Vector3.ZERO
var _g_after_n := 0
var _mag_smooth := Vector3.ZERO
var _mag_start := Vector3.ZERO
var _mag_after_sum := Vector3.ZERO
var _mag_after_n := 0
var _settle_timer := 0.0
var _pending_airtime := 0.0
var _last_g_angle := 0.0
var _last_flipped := false

var _calib_timer := 0.0
var _calib_mag_sum := 0.0
var _calib_mag_dev_sum := 0.0
var _calib_acc_vec_sum := Vector3.ZERO
var _calib_gyro_sum := Vector3.ZERO
var _calib_samples := 0

var _last_trick_text := "-"
var _tricks := {}
var _trick_points := {}

# ------------------------------------------------------------------------------
# Yasam Dongusu ve Stance Normalizasyonu
# ------------------------------------------------------------------------------

func _ready() -> void:
	_has_sensors = OS.has_feature("android") or OS.has_feature("ios")
	set_stance(stance_mode)
	_build_trick_table()

func _exit_tree() -> void:
	_simulating = false
	_direct_simulation = false

func _exp_alpha(rate: float, dt: float) -> float:
	return clampf(1.0 - exp(-rate * dt), 0.0, 1.0)

func _is_vec_finite(v: Vector3) -> bool:
	return is_finite(v.x) and is_finite(v.y) and is_finite(v.z)

func set_sensitivity(v: float) -> void:
	sensitivity = clampf(v, 0.0, 1.0)

func set_foot_stance(new_foot: String) -> void:
	var f: String = new_foot.strip_edges().to_upper()
	if f in VALID_FEET and foot_stance != f:
		foot_stance = f
		_sync_stance_mode()

func set_stance_modifier(new_mod: String) -> void:
	var m: String = new_mod.strip_edges().to_upper()
	if m == "NORMAL" or m == "":
		m = "NONE"
	if m in VALID_MODIFIERS and stance_modifier != m:
		stance_modifier = m
		_sync_stance_mode()

func set_stance_parts(new_foot: String, new_modifier: String = "NONE") -> void:
	var f: String = new_foot.strip_edges().to_upper()
	var m: String = new_modifier.strip_edges().to_upper()
	if m == "NORMAL" or m == "":
		m = "NONE"
	var changed := false
	if f in VALID_FEET and foot_stance != f:
		foot_stance = f
		changed = true
	if m in VALID_MODIFIERS and stance_modifier != m:
		stance_modifier = m
		changed = true
	if changed or stance_mode.is_empty():
		_sync_stance_mode()

func set_stance(new_stance: String) -> void:
	if _syncing_stance:
		return
	var s: String = new_stance.strip_edges().to_upper()
	if s.is_empty():
		return

	var next_foot: String = _normalized_foot()
	var next_mod: String = _normalized_modifier()

	match s:
		"REGULAR":
			next_foot = "REGULAR"
			next_mod = "NONE"
		"GOOFY":
			next_foot = "GOOFY"
			next_mod = "NONE"
		"SWITCH":
			next_mod = "SWITCH"
		"FAKIE":
			next_mod = "FAKIE"
		"SWITCH REGULAR":
			next_foot = "REGULAR"
			next_mod = "SWITCH"
		"SWITCH GOOFY":
			next_foot = "GOOFY"
			next_mod = "SWITCH"
		"FAKIE REGULAR":
			next_foot = "REGULAR"
			next_mod = "FAKIE"
		"FAKIE GOOFY":
			next_foot = "GOOFY"
			next_mod = "FAKIE"
		_:
			return

	foot_stance = next_foot
	stance_modifier = next_mod
	_sync_stance_mode()

func _sync_stance_mode() -> void:
	if _syncing_stance:
		return
	_syncing_stance = true
	var formatted: String = get_stance_label()
	if stance_mode != formatted:
		stance_mode = formatted
	_syncing_stance = false

func get_stance_options() -> Array:
	return [
		"REGULAR", "GOOFY",
		"SWITCH REGULAR", "SWITCH GOOFY",
		"FAKIE REGULAR", "FAKIE GOOFY",
	]

func get_stance_label() -> String:
	var f: String = _normalized_foot()
	var m: String = _normalized_modifier()
	return f if m == "NONE" else "%s %s" % [m, f]

func cycle_stance() -> String:
	var options: Array = get_stance_options()
	var idx: int = options.find(get_stance_label())
	var next_idx: int = 0 if idx < 0 else (idx + 1) % options.size()
	set_stance(str(options[next_idx]))
	return get_stance_label()

func _normalized_foot() -> String:
	var f: String = foot_stance.strip_edges().to_upper()
	return f if f in VALID_FEET else "REGULAR"

func _normalized_modifier() -> String:
	var m: String = stance_modifier.strip_edges().to_upper()
	return m if m in VALID_MODIFIERS else "NONE"

func _stance_foot_sign() -> float:
	if goofy_inverts_axes and _normalized_foot() == "GOOFY":
		return -1.0
	return 1.0

func _stance_flip_sign() -> float:
	return -1.0 if _normalized_modifier() == "SWITCH" else 1.0

func _stance_yaw_sign() -> float:
	return -1.0 if _normalized_modifier() == "FAKIE" else 1.0

func _mirror_sign() -> float:
	return -1.0 if mirrored else 1.0

func _signed_kick(raw_y: float) -> float:
	return raw_y * kick_roll_sign * _stance_foot_sign() * _stance_flip_sign() * _mirror_sign()

func _signed_yaw(raw_z: float) -> float:
	return raw_z * bs_yaw_sign * _stance_foot_sign() * _stance_yaw_sign() * _mirror_sign()

func _signed_pitch(raw_x: float) -> float:
	return raw_x * back_flip_pitch_sign

func _kick_sign(dir: float = 1.0) -> float:
	return kick_roll_sign * _stance_foot_sign() * _stance_flip_sign() * _mirror_sign() * dir

func _yaw_sign(dir: float = 1.0) -> float:
	return bs_yaw_sign * _stance_foot_sign() * _stance_yaw_sign() * _mirror_sign() * dir

func _pitch_sign(dir: float = 1.0) -> float:
	return back_flip_pitch_sign * dir

func _stance_prefix() -> String:
	match _normalized_modifier():
		"FAKIE":
			return "FAKIE "
		"SWITCH":
			return "SWITCH "
	return ""

func _apply_stance_name(base_name: String) -> String:
	return _stance_prefix() + _strip_stance_prefix(base_name)

func _strip_stance_prefix(trick_name: String) -> String:
	var up: String = trick_name.strip_edges().to_upper()
	for p in ["GOOFY SWITCH ", "GOOFY FAKIE ", "SWITCH GOOFY ", "FAKIE GOOFY ", "GOOFY ", "SWITCH ", "FAKIE "]:
		if up.begins_with(p):
			return up.substr(p.length()).strip_edges()
	return up

# ------------------------------------------------------------------------------
# Mod Secimi ve Esik Yardimcilari
# ------------------------------------------------------------------------------

func _has_gyro_ready() -> bool:
	return _gyro_alive and not force_no_gyro

func _use_gyro() -> bool:
	if _state == State.AIRBORNE or _state == State.SETTLING:
		return _flight_has_gyro
	return _has_gyro_ready()

func _use_mag() -> bool:
	if _state == State.AIRBORNE or _state == State.SETTLING:
		return _flight_mode == Mode.FUSION and not _flight_has_gyro
	return _mag_alive and not _has_gyro_ready()

func _current_mode() -> Mode:
	if _has_gyro_ready():
		return Mode.FUSION if _mag_alive else Mode.GYRO
	if _probe_time < PROBE_DURATION:
		return Mode.PROBING
	if _mag_alive:
		return Mode.FUSION
	return Mode.ACCEL_ONLY

func is_accel_only_mode() -> bool:
	return _current_mode() == Mode.ACCEL_ONLY

func _freefall_ratio() -> float:
	return lerpf(0.48, 0.75, sensitivity)

func _impact_ratio() -> float:
	return lerpf(2.65, 1.85, sensitivity)

func _effective_rest_tolerance() -> float:
	return rest_tolerance + clampf(_acc_noise_floor * 2.5, 0.0, 0.18)

func _effective_rest_jitter() -> float:
	return rest_acc_jitter + clampf(_acc_noise_floor * 8.0, 0.0, 0.85)

func _min_half_step_gate() -> float:
	return lerpf(0.46, 0.35, sensitivity)

func _turn_margin() -> float:
	var m: float = lerpf(0.44, 0.56, sensitivity)
	if not _use_gyro():
		m += 0.05
	return clampf(m, 0.42, 0.62)

# ------------------------------------------------------------------------------
# Sensor Okuma ve State Machine
# ------------------------------------------------------------------------------

func _process(delta: float) -> void:
	if _simulating or not _has_sensors:
		return

	var dt: float = minf(delta, MAX_SAMPLE_DT)
	if not is_finite(dt) or dt <= 0.0:
		return

	ingest_sensor_sample(
		Input.get_accelerometer(),
		Input.get_gyroscope(),
		Input.get_magnetometer(),
		dt
	)

func ingest_sensor_sample(acceleration: Vector3, angular_velocity: Vector3, magnetic_field: Vector3, delta: float) -> void:
	var dt: float = minf(delta, MAX_SAMPLE_DT)
	if not is_finite(dt) or dt <= 0.0:
		return

	_probe_time += dt
	_haptic_guard = maxf(0.0, _haptic_guard - dt)

	var acc: Vector3 = acceleration
	var gyro: Vector3 = angular_velocity
	var mag: Vector3 = magnetic_field

	if not _is_vec_finite(acc):
		_no_data = true
		return
	if not _is_vec_finite(gyro):
		gyro = Vector3.ZERO
	if not _is_vec_finite(mag):
		mag = Vector3.ZERO

	_no_data = acc == Vector3.ZERO and not _simulating
	if _no_data:
		return

	acc = _normalize_sensor_axes(acc)
	gyro = _normalize_sensor_axes(gyro)
	mag = _normalize_sensor_axes(mag)

	_update_sensor_health(gyro, mag, dt)
	_update_acc_jitter(acc, dt)

	_acc = acc
	_acc_mag = acc.length()
	_gyro_raw = gyro
	var debiased: Vector3 = _apply_deadband(gyro - _gyro_bias)
	var smooth_rate: float = lerpf(55.0, 14.0, clampf(gyro_smoothing, 0.0, 1.0))
	var blend: float = _exp_alpha(smooth_rate, dt)
	_gyro_rate = _gyro_rate.lerp(debiased, blend) if _gyro_rate != Vector3.ZERO else debiased
	_mag = mag

	_advance_state(dt)
	_gyro_prev_rate = _gyro_rate

func _update_sensor_health(gyro: Vector3, mag: Vector3, delta: float) -> void:
	if gyro.length() > 0.008:
		_gyro_alive = true
		_gyro_zero_time = 0.0
	elif _gyro_alive:
		_gyro_zero_time += delta
		if _gyro_zero_time > 1.5:
			_gyro_alive = false
	if mag.length() >= MAG_MIN_VALID_UT:
		_mag_alive = true
		_mag_zero_time = 0.0
	elif _mag_alive:
		_mag_zero_time += delta
		if _mag_zero_time > 0.75:
			_mag_alive = false
			_mag_speed = 0.0
			_mag_hz = 0.0

func _normalize_sensor_axes(value: Vector3) -> Vector3:
	return Vector3(value.y, value.x, value.z) if swap_xy else value

func _advance_state(dt: float) -> void:
	match _state:
		State.CALIBRATING:
			_process_calibration(_gyro_raw, dt)
		State.IDLE:
			_process_idle(dt)
		State.AIRBORNE:
			_process_airborne(dt)
		State.SETTLING:
			_process_settling(dt)
		State.COOLDOWN:
			_cooldown_timer -= dt
			if _cooldown_timer <= 0.0:
				_reset_flight()
				_state = State.IDLE

func _update_acc_jitter(acc: Vector3, dt: float) -> void:
	_acc_sample_dt += dt
	if acc != _acc_prev_sample:
		var sample_dt: float = maxf(_acc_sample_dt, 0.008)
		var norm_delta: float = (acc - _acc_prev_sample).length() * (0.01667 / sample_dt)
		_acc_jitter = lerpf(_acc_jitter, minf(norm_delta, 40.0), _exp_alpha(20.0, sample_dt))
		_acc_prev_sample = acc
		_acc_sample_dt = 0.0
	elif _acc_sample_dt > 0.12:
		_acc_jitter = lerpf(_acc_jitter, 0.0, _exp_alpha(12.0, dt))

func _apply_deadband(v: Vector3) -> Vector3:
	return Vector3(
		_soft_deadband(v.x, gyro_deadband),
		_soft_deadband(v.y, gyro_deadband),
		_soft_deadband(v.z, gyro_deadband)
	)

func _soft_deadband(val: float, band: float) -> float:
	var a: float = absf(val)
	if a <= band:
		return 0.0
	return signf(val) * (a - band)

func _process_idle(delta: float) -> void:
	var use_g: bool = _has_gyro_ready()
	var calm_acc: bool = absf(_acc_mag - _gravity) < _gravity * (0.28 + clampf(_acc_noise_floor, 0.0, 0.10))
	var calm_gyro: bool = (not use_g) or _gyro_raw.length() < 0.28
	var calm: bool = calm_acc and calm_gyro

	if calm:
		var a: float = _exp_alpha(9.5, delta)
		_g_smooth = _acc if _g_smooth == Vector3.ZERO else _g_smooth.lerp(_acc, a)
		if _mag.length() >= MAG_MIN_VALID_UT:
			_mag_smooth = _mag if _mag_smooth == Vector3.ZERO else _mag_smooth.lerp(_mag, a)
		_pre_queue.clear()
		_pre_time = 0.0
		_mag_prev = _mag
		if use_g and _gyro_raw.length() < 0.14:
			_gyro_bias = _gyro_bias.lerp(_gyro_raw, _exp_alpha(1.5, delta))

	var is_freefall: bool = _acc_mag < _gravity * _freefall_ratio()
	var is_pop_launch: bool = (_haptic_guard <= 0.0) and (_acc_mag > _gravity * pop_launch_g_ratio)

	if is_freefall:
		_freefall_time += delta
		_pop_launch_time = maxf(0.0, _pop_launch_time - delta * 2.0)
		var step: Vector3 = _rotation_step(delta)
		_rot_deg += step
		_rot_abs_sum += step.abs()
		if _freefall_time >= freefall_min_time:
			_had_freefall = true
			_begin_flight(_freefall_time)
	elif is_pop_launch:
		_pop_launch_time += delta
		_freefall_time = maxf(0.0, _freefall_time - delta * 2.0)
		var step: Vector3 = _rotation_step(delta)
		_rot_deg += step
		_rot_abs_sum += step.abs()
		if _pop_launch_time >= pop_launch_min_time:
			_had_freefall = false
			_begin_flight(min_airtime * 0.65)
	else:
		_freefall_time = maxf(0.0, _freefall_time - delta * 3.0)
		_pop_launch_time = maxf(0.0, _pop_launch_time - delta * 3.0)
		if _freefall_time <= 0.0001 and _pop_launch_time <= 0.0001:
			_rot_deg = Vector3.ZERO
			_rot_abs_sum = Vector3.ZERO
		if not calm:
			var step: Vector3 = _rotation_step(delta)
			if step.length() >= PRE_MIN_STEP_DEG:
				_push_pre(step, delta)

func _begin_flight(initial_airtime: float) -> void:
	_flight_has_gyro = _has_gyro_ready()
	if _flight_has_gyro:
		_flight_mode = Mode.FUSION if _mag_alive else Mode.GYRO
	elif _mag_alive:
		_flight_mode = Mode.FUSION
	else:
		_flight_mode = Mode.ACCEL_ONLY

	_g_before = _g_smooth if _g_smooth != Vector3.ZERO else _gravity_vec
	_mag_start = _mag_smooth if _mag_smooth != Vector3.ZERO else _mag
	_mag_prev = _mag
	_mag_yaw_accum = 0.0
	_flight_quat = Quaternion.IDENTITY

	_rot_deg = Vector3.ZERO
	_rot_abs_sum = Vector3.ZERO
	_peak_acc_in_flight = _acc_mag
	_launch_lateral_x = _acc.x - _g_before.x
	_launch_pitch_y = _acc.y - _g_before.y
	_launch_lat_x_sum = _launch_lateral_x
	_launch_pitch_y_sum = _launch_pitch_y
	_launch_dir_samples = 1
	_flight_acc_x_sum = 0.0
	_flight_acc_y_sum = 0.0
	_flight_acc_z_sum = 0.0
	_flight_acc_samples = 0
	_pre_queue.clear()
	_pre_time = 0.0
	_roll_max = maxf(0.0, _rot_deg.y)
	_roll_min = minf(0.0, _rot_deg.y)
	_state = State.AIRBORNE
	_air_time = maxf(initial_airtime, 0.0)
	_flight_sample_count = 0
	_rotation_sample_count = 0
	_trick_emitted = false
	_landing_emitted = false
	_landing_confirmed = false
	_rest_timer = 0.0
	_gyro_zero_time = 0.0
	_contact_pending = false
	_contact_timer = 0.0
	_contact_airtime = 0.0
	_last_contact_airtime = 0.0
	_last_g_angle = 0.0
	_last_flipped = false
	_spin_samples.clear()
	airborne_started.emit()

func _is_actively_spinning() -> bool:
	if not _use_gyro():
		return false
	var speed: float = _gyro_rate.length()
	if speed > midair_spin_lock_rate:
		return true
	return (_air_time < 0.55) and (_rot_deg.length() < 260.0) and (speed > 1.05)

func _process_airborne(delta: float) -> void:
	_air_time += delta
	_flight_sample_count += 1
	_peak_acc_in_flight = maxf(_peak_acc_in_flight, _acc_mag)

	if _air_time <= 0.16:
		var lat_x: float = _acc.x - _g_before.x
		var pit_y: float = _acc.y - _g_before.y
		_launch_lat_x_sum += lat_x
		_launch_pitch_y_sum += pit_y
		_launch_dir_samples += 1
		if absf(lat_x) > absf(_launch_lateral_x):
			_launch_lateral_x = lat_x
		if absf(pit_y) > absf(_launch_pitch_y):
			_launch_pitch_y = pit_y

	_flight_acc_x_sum += absf(_acc.x)
	_flight_acc_y_sum += absf(_acc.y)
	_flight_acc_z_sum += absf(_acc.z)
	_flight_acc_samples += 1

	if _acc_mag < _gravity * _freefall_ratio():
		_had_freefall = true

	var actively_spinning: bool = _is_actively_spinning()
	var can_impact: bool = (_air_time >= maxf(min_airtime, launch_impact_lock_time)) and (_haptic_guard <= 0.0)
	var is_impact: bool = _use_gyro() and (not actively_spinning) and can_impact and (_acc_mag > _gravity * _impact_ratio())

	if not _contact_pending and not is_impact:
		var step: Vector3 = _rotation_step(delta)
		_rot_deg += step
		_rot_abs_sum += step.abs()
		if step.length() >= PRE_MIN_STEP_DEG:
			_rotation_sample_count += 1
		_roll_max = maxf(_roll_max, _rot_deg.y)
		_roll_min = minf(_roll_min, _rot_deg.y)

	if _spin_samples.size() < 600:
		_spin_samples.append(Vector2(_air_time, _acc_mag))

	if _air_time > max_airtime:
		var confirm_delay: float = contact_confirm_time + landing_debounce_extra
		if _contact_pending and _contact_timer >= confirm_delay:
			_confirm_landing()
		else:
			_cancel_flight()
		return
	if _air_time < min_airtime or _haptic_guard > 0.0:
		return

	if _use_gyro():
		_check_landing_gyro(delta, is_impact)
	else:
		_check_landing_fusion(delta)

func _check_landing_gyro(delta: float, is_impact: bool) -> void:
	var tol: float = _effective_rest_tolerance()
	var calm: bool = (_gyro_rate.length() < rest_gyro_limit * 0.75) and (absf(_acc_mag - _gravity) < _gravity * tol)
	if _contact_pending:
		if calm and _acc_jitter < _effective_rest_jitter():
			_contact_timer += delta
			if _contact_timer >= contact_confirm_time + landing_debounce_extra:
				_confirm_landing()
		else:
			_contact_timer = 0.0
			if _acc_mag < _gravity * _freefall_ratio() or _is_actively_spinning():
				_contact_pending = false
				_contact_airtime = 0.0
		return
	if is_impact:
		_start_contact(_air_time - landing_tail_trim_sec)
		return
	if calm and (_air_time >= 0.34 or _rot_abs_sum.length() >= 120.0):
		_rest_timer += delta
		if _rest_timer >= rest_time:
			_start_contact(_air_time - _rest_timer)
	else:
		_rest_timer = 0.0

func _check_landing_fusion(delta: float) -> void:
	var low_mag_hz: bool = _use_mag() and _mag_hz > 0.0 and _mag_hz < 30.0
	var extra_debounce: float = landing_debounce_extra + (0.04 if low_mag_hz else 0.0)

	if _contact_pending:
		if _use_mag():
			_mag_step(delta)
		if _is_settled():
			_contact_timer += delta
			if _contact_timer >= contact_confirm_time + extra_debounce:
				_confirm_landing()
		else:
			_contact_timer = 0.0
			if _acc_mag < _gravity * _freefall_ratio():
				_contact_pending = false
				_contact_airtime = 0.0
		return

	if _air_time >= launch_impact_lock_time and _acc_mag > _gravity * _impact_ratio():
		_start_contact(_air_time)
		return

	if _is_settled() and _air_time >= 0.36:
		_rest_timer += delta
		if _rest_timer >= rest_time + extra_debounce:
			_start_contact(_air_time - _rest_timer)
	else:
		_rest_timer = 0.0

func _start_contact(airtime: float) -> void:
	if _contact_pending:
		return
	_contact_pending = true
	_contact_timer = 0.0
	_contact_airtime = maxf(min_airtime, minf(airtime, _air_time))
	_last_contact_airtime = _contact_airtime

func _confirm_landing() -> void:
	if not _contact_pending or _landing_confirmed:
		return
	_landing_confirmed = true
	_contact_pending = false
	_land(_contact_airtime)

func _is_settled() -> bool:
	var calm_acc: bool = absf(_acc_mag - _gravity) < _gravity * _effective_rest_tolerance()
	var still: bool = _acc_jitter < _effective_rest_jitter()
	var mag_still: bool = (not _use_mag()) or _mag_speed < rest_mag_speed
	return calm_acc and still and mag_still

func _process_settling(delta: float) -> void:
	_settle_timer += delta
	if _haptic_guard <= 0.0 and absf(_acc_mag - _gravity) < _gravity * 0.42:
		_g_after_sum += _acc
		_g_after_n += 1
	if _use_mag() and _haptic_guard <= 0.0 and _mag.length() >= MAG_MIN_VALID_UT:
		_mag_after_sum += _mag
		_mag_after_n += 1

	if _settle_timer >= settle_time:
		if _g_after_n == 0 and _acc != Vector3.ZERO:
			_g_after_sum = _acc
			_g_after_n = 1
		if _use_mag() and _mag_after_n == 0 and _mag.length() >= MAG_MIN_VALID_UT:
			_mag_after_sum = _mag
			_mag_after_n = 1
		var rot: Vector3 = _finalize_fusion(_pending_airtime)
		_rot_deg = rot
		_finish_and_cooldown(_pending_airtime, rot)

func _process_calibration(gyro: Vector3, delta: float) -> void:
	_calib_timer += delta
	_calib_mag_sum += _acc_mag
	_calib_mag_dev_sum += absf(_acc_mag - _gravity)
	_calib_acc_vec_sum += _acc
	_calib_gyro_sum += gyro
	_calib_samples += 1

	if _calib_timer >= calibration_time and _calib_samples > 0:
		var inv_n: float = 1.0 / float(_calib_samples)
		_gravity = clampf(_calib_mag_sum * inv_n, 8.0, 11.5)
		var mean_g: Vector3 = _calib_acc_vec_sum * inv_n
		if mean_g.length() > 1.0:
			_gravity_vec = mean_g.normalized() * _gravity
		_acc_noise_floor = clampf((_calib_mag_dev_sum * inv_n) / _gravity, 0.0, 0.15)
		var bias: Vector3 = _calib_gyro_sum * inv_n
		_gyro_bias = bias if (_gyro_alive and bias.length() < 0.5) else Vector3.ZERO
		_g_smooth = _gravity_vec
		_mag_smooth = Vector3.ZERO
		_reset_flight()
		_freefall_time = 0.0
		_pop_launch_time = 0.0
		_state = State.IDLE
		calibration_finished.emit()

# ------------------------------------------------------------------------------
# Quaternion / Complementary Fusion Entegrasyonu
# ------------------------------------------------------------------------------

func _rotation_step(delta: float) -> Vector3:
	if _use_gyro():
		return _gyro_fusion_step(delta)
	if _mag_alive:
		if _haptic_guard > 0.0:
			_mag_sample_dt += delta
			return Vector3.ZERO
		return _mag_step(delta)
	return Vector3.ZERO

func _gyro_fusion_step(delta: float) -> Vector3:
	var w: Vector3 = (_gyro_prev_rate + _gyro_rate) * 0.5
	if w.length() < 0.0001:
		return Vector3.ZERO

	var angle_rad: float = w.length() * delta
	var dq := Quaternion(w.normalized(), angle_rad)
	_flight_quat = (_flight_quat * dq).normalized()

	var step_deg: Vector3 = w * delta * RAD_TO_DEG_F

	if _mag_alive and _state == State.AIRBORNE and _haptic_guard <= 0.0:
		var mag_d: Vector3 = _mag_step(delta)
		if absf(mag_d.z) > 0.5 and absf(mag_d.z) < 95.0:
			_mag_yaw_accum += mag_d.z
			var blend_w: float = clampf(mag_fusion_weight, 0.0, 0.45)
			step_deg.z = lerpf(step_deg.z, mag_d.z, blend_w)

	return step_deg

func _mag_step(delta: float) -> Vector3:
	_mag_sample_dt += delta
	var d := Vector3.ZERO
	if _mag != _mag_prev and _mag.length() >= MAG_MIN_VALID_UT and _mag_prev.length() >= MAG_MIN_VALID_UT:
		var r: float = _mag.length() * mag_min_plane_ratio
		d.x = -_plane_delta(Vector2(_mag_prev.y, _mag_prev.z), Vector2(_mag.y, _mag.z), r)
		d.y = -_plane_delta(Vector2(_mag_prev.z, _mag_prev.x), Vector2(_mag.z, _mag.x), r)
		d.z = -_plane_delta(Vector2(_mag_prev.x, _mag_prev.y), Vector2(_mag.x, _mag.y), r)
		if _mag_sample_dt > 0.001:
			var raw_speed: float = d.length() / _mag_sample_dt
			_mag_speed = lerpf(_mag_speed, minf(raw_speed, 2500.0), _exp_alpha(18.0, _mag_sample_dt))
			_mag_hz = lerpf(_mag_hz, clampf(1.0 / _mag_sample_dt, 5.0, 250.0), _exp_alpha(8.0, _mag_sample_dt))
		var mag_len: float = d.length()
		if mag_len > 180.0:
			d = d.normalized() * 180.0
		elif mag_len > 40.0:
			d *= fast_mag_gain
		_mag_sample_dt = 0.0
		_mag_prev = _mag
	elif _mag_sample_dt > 0.25:
		_mag_speed = lerpf(_mag_speed, 0.0, _exp_alpha(12.0, delta))
	return d

func _plane_delta(a_prev: Vector2, a_cur: Vector2, min_r: float) -> float:
	if a_prev.length() < min_r or a_cur.length() < min_r:
		return 0.0
	return rad_to_deg(wrapf(a_cur.angle() - a_prev.angle(), -PI, PI))

func _push_pre(d: Vector3, dt: float) -> void:
	_pre_queue.append(Vector4(d.x, d.y, d.z, dt))
	_pre_time += dt
	while _pre_time > pre_launch_window and _pre_queue.size() > 1:
		var first: Vector4 = _pre_queue[0]
		_pre_time -= first.w
		_pre_queue.pop_front()

func _pre_sum() -> Vector3:
	var s := Vector3.ZERO
	for q in _pre_queue:
		var v: Vector4 = q
		s += Vector3(v.x, v.y, v.z)
	return s

func _sgn(x: float) -> float:
	return 1.0 if x >= 0.0 else -1.0

func _spin_mean(t_end: float) -> float:
	var sum := 0.0
	var n := 0
	for s in _spin_samples:
		if s.x >= SPIN_HEAD_TRIM and s.x <= t_end - SPIN_TAIL_TRIM:
			sum += s.y
			n += 1
	if n < 2:
		return 0.0
	return sum / float(n)

func _yaw_start_end() -> float:
	if _mag_start.length() < MAG_MIN_VALID_UT or _mag_after_n == 0:
		return 0.0
	var m1: Vector3 = _mag_after_sum / float(_mag_after_n)
	if m1.length() < MAG_MIN_VALID_UT:
		return 0.0
	var v0 := Vector2(_mag_start.x, _mag_start.y)
	var v1 := Vector2(m1.x, m1.y)
	var gate: float = maxf(_mag_start.length() * mag_min_plane_ratio, _mag_start.length() * 0.14)
	if v0.length() < gate or v1.length() < gate:
		return 0.0
	return -rad_to_deg(wrapf(v1.angle() - v0.angle(), -PI, PI))

func _axis_sign(measured: float, axis_comp: float, fallback: float, min_measured: float = 1.1) -> float:
	if absf(measured) >= min_measured:
		return _sgn(measured)
	if absf(axis_comp) > 0.12:
		return _sgn(axis_comp)
	return fallback

# ------------------------------------------------------------------------------
# Accel-Only Heuristikler
# ------------------------------------------------------------------------------

func _is_accel_only_valid_flight(airtime: float, _spin: float) -> bool:
	if airtime < min_airtime:
		return false
	if _peak_acc_in_flight < _gravity * accel_only_min_peak_g and not _had_freefall:
		return false
	return true

func _finalize_accel_only(airtime: float, axis: Vector3, spin: float) -> Vector3:
	if not _is_accel_only_valid_flight(airtime, spin):
		return Vector3.ZERO

	var spin_g: float = spin / maxf(_gravity, 8.0)
	var lat_avg: float = _launch_lat_x_sum / float(maxi(1, _launch_dir_samples))
	var pit_avg: float = _launch_pitch_y_sum / float(maxi(1, _launch_dir_samples))
	var lat_signal: float = lat_avg if absf(lat_avg) >= lateral_dir_threshold * 0.7 else _launch_lateral_x
	var pit_signal: float = pit_avg if absf(pit_avg) >= lateral_dir_threshold * 0.7 else _launch_pitch_y

	var kick_dir: float = _axis_sign(lat_signal, axis.y, 1.0, lateral_dir_threshold)
	var pitch_dir: float = _axis_sign(pit_signal, axis.x, 1.0, lateral_dir_threshold)

	var denom: float = float(maxi(1, _flight_acc_samples))
	var mean_x: float = _flight_acc_x_sum / denom
	var mean_y: float = _flight_acc_y_sum / denom
	var mean_z: float = _flight_acc_z_sum / denom
	var is_flat_yaw: bool = (mean_z >= mean_x * 1.12) and (mean_z >= mean_y * 0.98) and (not _last_flipped)

	if mean_y >= mean_x * 1.32 and mean_z >= mean_x * 0.88 and (spin_g >= 1.32 or airtime >= 0.40):
		return Vector3(_pitch_sign(360.0 * pitch_dir), 0.0, _yaw_sign(180.0))

	if (mean_z >= mean_x * 1.15 and mean_y >= mean_x * 0.95) or (pitch_dir < 0.0 and mean_y > mean_x * 1.25 and spin_g >= 1.22):
		return Vector3(_pitch_sign(180.0 * pitch_dir), 0.0, 0.0)

	if is_flat_yaw and airtime >= 0.30 and spin_g >= 1.12:
		return Vector3(0.0, 0.0, _yaw_sign(360.0))

	if is_flat_yaw and airtime >= ACCEL_ONLY_SHUVIT_MIN_AIRTIME and spin_g >= 0.72:
		return Vector3(0.0, 0.0, _yaw_sign(180.0))

	if airtime >= 0.45 and spin_g >= ACCEL_ONLY_DOUBLE_FLIP_SPIN_G and _peak_acc_in_flight >= _gravity * 1.90 and mean_x >= mean_y * 0.65:
		return Vector3(0.0, _kick_sign(720.0 * kick_dir), 0.0)

	if airtime >= 0.35 and spin_g >= ACCEL_ONLY_360_FLIP_SPIN_G and mean_x >= mean_y * 0.46 and mean_z >= mean_x * 0.56:
		return Vector3(0.0, _kick_sign(360.0 * kick_dir), _yaw_sign(360.0))

	if airtime >= 0.25 and spin_g >= 1.10 and mean_x >= mean_y * 0.50 and mean_z >= mean_x * 0.54:
		return Vector3(0.0, _kick_sign(360.0 * kick_dir), _yaw_sign(-180.0))

	if _last_flipped or spin_g >= 0.78 or mean_x >= mean_y * 0.46:
		return Vector3(0.0, _kick_sign(360.0 * kick_dir), 0.0)

	return Vector3.ZERO

func _finalize_fusion(airtime: float) -> Vector3:
	var g0: Vector3 = _g_before
	var g1 := Vector3.ZERO
	if _g_after_n > 0:
		g1 = _g_after_sum / float(_g_after_n)

	_last_g_angle = 0.0
	_last_flipped = false
	var axis := Vector3.ZERO
	if g0 != Vector3.ZERO and g1 != Vector3.ZERO:
		var a: Vector3 = g0.normalized()
		var b: Vector3 = g1.normalized()
		_last_g_angle = rad_to_deg(a.angle_to(b))
		if absf(a.z) > 0.25 and absf(b.z) > 0.25:
			_last_flipped = (a.z * b.z) < 0.0
		else:
			_last_flipped = a.dot(b) < 0.15
		var cr: Vector3 = -a.cross(b)
		if cr.length() > 0.05:
			axis = cr.normalized()

	var spin: float = _spin_mean(airtime)
	var spin_g: float = spin / maxf(_gravity, 8.0)
	_last_spin_mean = spin

	if not _mag_alive:
		if not _flight_has_gyro:
			_flight_mode = Mode.ACCEL_ONLY
		return _finalize_accel_only(airtime, axis, spin)

	var mag_rot: Vector3 = _rot_deg
	var yaw: float = mag_rot.z
	var yaw_se: float = _yaw_start_end()
	if absf(yaw_se) > 12.0 and absf(mag_rot.z) < yaw_full_threshold:
		yaw = lerpf(yaw, yaw_se, 0.55)

	var ya: float = maxf(absf(yaw), absf(_rot_abs_sum.z) * 0.55)
	var ax_p: float = absf(mag_rot.x)
	var ax_r: float = maxf(absf(mag_rot.y), absf(_rot_abs_sum.y) * 0.50)
	var fa: float = maxf(ax_p, ax_r)

	var kick_dir: float = _axis_sign(mag_rot.y, axis.y, 1.0, 8.0)
	var pitch_dir: float = _axis_sign(mag_rot.x, axis.x, 1.0, 8.0)
	var sy: float = _sgn(yaw) if absf(yaw) >= 12.0 else 1.0

	if ax_p >= flip_full_threshold and ya >= yaw_half_threshold and ya < yaw_full_threshold:
		return Vector3(_pitch_sign(360.0 * pitch_dir), 0.0, _yaw_sign(180.0 * sy))
	if ax_p >= flip_half_threshold and ax_p < flip_full_threshold and ya < 95.0:
		return Vector3(_pitch_sign(180.0 * pitch_dir), 0.0, 0.0)
	if ya >= yaw_full_threshold and fa >= flip_double_threshold and airtime >= 0.42:
		return Vector3(0.0, _kick_sign(720.0 * kick_dir), _yaw_sign(360.0 * sy))
	if fa >= flip_double_threshold and airtime >= 0.40 and ya < 145.0:
		return Vector3(0.0, _kick_sign(720.0 * kick_dir), 0.0)
	if ya >= yaw_full_threshold:
		var has_flip: bool = _last_flipped or fa >= flip_half_threshold or spin_g >= 1.20
		if not has_flip:
			return Vector3(0.0, 0.0, _yaw_sign(360.0 * sy))
		return Vector3(0.0, _kick_sign(360.0 * kick_dir), _yaw_sign(360.0 * sy))
	if ya >= yaw_half_threshold:
		var has_flip: bool = _last_flipped or fa >= flip_full_threshold or spin_g >= 1.18
		if has_flip:
			return Vector3(0.0, _kick_sign(360.0 * kick_dir), _yaw_sign(180.0 * sy))
		return Vector3(0.0, 0.0, _yaw_sign(180.0 * sy))
	if (_last_flipped and fa >= flip_half_threshold * 0.70) or fa >= flip_half_threshold or spin_g >= 1.02:
		return Vector3(0.0, _kick_sign(360.0 * kick_dir), 0.0)
	return Vector3.ZERO

# ------------------------------------------------------------------------------
# Inis, Crosstalk Bastirma ve Mutually Exclusive Siniflandirma
# ------------------------------------------------------------------------------

func _is_shake_noise() -> bool:
	var abs_total: float = _rot_abs_sum.x + _rot_abs_sum.y + _rot_abs_sum.z
	var net_total: float = absf(_rot_deg.x) + absf(_rot_deg.y) + absf(_rot_deg.z)
	return abs_total > 210.0 and (net_total / abs_total) < min_rotation_coherence

func _land(airtime: float) -> void:
	if not _landing_confirmed and not _direct_simulation:
		return
	if _landing_emitted:
		return
	if airtime < min_airtime:
		_cancel_flight()
		return
	if _use_gyro() and _is_shake_noise():
		_cancel_flight()
		return

	_landing_emitted = true
	_pending_airtime = airtime
	landed.emit(airtime)
	if _use_gyro():
		var clean_rot: Vector3 = _suppress_crosstalk(_rot_deg)
		_rot_deg = clean_rot
		_finish_and_cooldown(airtime, clean_rot)
	else:
		_state = State.SETTLING
		_settle_timer = 0.0
		_g_after_sum = Vector3.ZERO
		_g_after_n = 0
		_mag_after_sum = Vector3.ZERO
		_mag_after_n = 0

func _suppress_crosstalk(rot: Vector3) -> Vector3:
	var ax: float = absf(rot.x)
	var ay: float = absf(rot.y)
	var az: float = absf(rot.z)
	var dominant: float = maxf(ax, maxf(ay, az))
	if dominant < 95.0:
		return rot

	var cutoff: float = dominant * maxf(gyro_crosstalk_ratio, 0.20)
	var pitch_keep: float = maxf(secondary_axis_keep_deg, 105.0)

	if ax >= 115.0 and az >= 90.0:
		return rot

	if az >= yaw_full_threshold and ay >= flip_half_threshold:
		var x_clean: float = 0.0 if (ax < cutoff and ax < pitch_keep) else rot.x
		return Vector3(x_clean, rot.y, rot.z)

	if ay >= flip_double_threshold:
		var x_clean: float = 0.0 if (ax < cutoff and ax < pitch_keep) else rot.x
		var z_clean: float = 0.0 if (az < cutoff and az < yaw_half_threshold) else rot.z
		return Vector3(x_clean, rot.y, z_clean)

	return Vector3(
		0.0 if (ax < cutoff and ax < pitch_keep) else rot.x,
		0.0 if (ay < cutoff and ay < 115.0) else rot.y,
		0.0 if (az < cutoff and az < 115.0) else rot.z
	)

func _finish_and_cooldown(airtime: float, rot: Vector3) -> void:
	if not _landing_confirmed and not _direct_simulation:
		return
	if not _use_gyro() and not _mag_alive:
		var spin: float = _spin_mean(airtime)
		if not _is_accel_only_valid_flight(airtime, spin):
			_cancel_flight()
			return
	_finish_trick(airtime, rot)
	_state = State.COOLDOWN
	_cooldown_timer = cooldown_time

func _compute_confidence(rot: Vector3, trick_name: String) -> float:
	if _direct_simulation:
		return 1.0
	var ax: float = absf(rot.x)
	var ay: float = absf(rot.y)
	var az: float = absf(rot.z)
	var total: float = ax + ay + az
	if total < 20.0:
		return 0.65 if trick_name == "OLLIE" else 0.25
	var dom: float = maxf(ax, maxf(ay, az))
	var dom_ratio: float = dom / total
	var coherence: float = 1.0
	var abs_sum: float = _rot_abs_sum.x + _rot_abs_sum.y + _rot_abs_sum.z
	if abs_sum > 10.0:
		coherence = clampf(total / abs_sum, 0.0, 1.0)
	return clampf(dom_ratio * 0.65 + coherence * 0.35, 0.0, 1.0)

func _finish_trick(airtime: float, rot: Vector3) -> void:
	if _trick_emitted:
		return
	var result: Array = _classify(rot)
	var base_name: String = _strip_stance_prefix(str(result[0]))
	var pts: int = int(result[1])
	var rotation_magnitude: float = maxf(absf(rot.x), maxf(absf(rot.y), absf(rot.z)))
	if not _direct_simulation and base_name != "OLLIE" and (
		_flight_sample_count == 0
		or _rotation_sample_count == 0
		or rotation_magnitude < min_valid_rotation_deg
	):
		base_name = "OLLIE"
		pts = int(_trick_points.get(base_name, 100))
	if _flight_mode == Mode.ACCEL_ONLY and base_name not in ACCEL_ONLY_SUPPORTED_TRICKS:
		base_name = "OLLIE"
		pts = int(_trick_points.get(base_name, 100))

	var conf: float = _compute_confidence(rot, base_name)
	var min_conf: float = MIN_CONFIDENCE_GYRO
	match _flight_mode:
		Mode.FUSION:
			min_conf = MIN_CONFIDENCE_FUSION
		Mode.ACCEL_ONLY:
			min_conf = MIN_CONFIDENCE_ACCEL

	if not _direct_simulation and conf < min_conf and base_name != "OLLIE":
		base_name = "OLLIE"
		pts = 100

	var final_name: String = _apply_stance_name(base_name)
	_last_classified_trick = final_name
	_last_confidence = conf
	_last_trick_text = "%s (%.2f sn)" % [final_name, airtime]
	var q_euler: Vector3 = _flight_quat.get_euler() * RAD_TO_DEG_F
	_last_telemetry = "mode=%s stance=%s air=%.2f conf=%.2f rot=(%.0f,%.0f,%.0f) q=(%.0f,%.0f,%.0f) samples=%d rotation_samples=%d landing_confirmed=%s -> %s" % [
		Mode.keys()[_flight_mode],
		get_stance_label(),
		airtime,
		conf,
		rot.x, rot.y, rot.z,
		q_euler.x, q_euler.y, q_euler.z,
		_flight_sample_count,
		_rotation_sample_count,
		"yes" if _landing_confirmed else "simulated",
		final_name,
	]
	_trick_emitted = true
	telemetry_updated.emit(_last_telemetry)
	trick_completed.emit(final_name, pts, airtime, rot)

func _cancel_flight() -> void:
	_reset_flight()
	_state = State.IDLE

func _reset_flight() -> void:
	_flight_has_gyro = false
	_flight_quat = Quaternion.IDENTITY
	_mag_yaw_accum = 0.0
	_rot_deg = Vector3.ZERO
	_rot_abs_sum = Vector3.ZERO
	_peak_acc_in_flight = 0.0
	_launch_lateral_x = 0.0
	_launch_pitch_y = 0.0
	_launch_lat_x_sum = 0.0
	_launch_pitch_y_sum = 0.0
	_launch_dir_samples = 0
	_flight_acc_x_sum = 0.0
	_flight_acc_y_sum = 0.0
	_flight_acc_z_sum = 0.0
	_flight_acc_samples = 0
	_roll_max = 0.0
	_roll_min = 0.0
	_air_time = 0.0
	_flight_sample_count = 0
	_rotation_sample_count = 0
	_trick_emitted = false
	_landing_emitted = false
	_landing_confirmed = false
	_freefall_time = 0.0
	_pop_launch_time = 0.0
	_had_freefall = false
	_rest_timer = 0.0
	_contact_pending = false
	_contact_timer = 0.0
	_last_contact_airtime = 0.0
	_gyro_rate = Vector3.ZERO
	_gyro_prev_rate = Vector3.ZERO
	_pre_queue.clear()
	_pre_time = 0.0
	_mag_prev = _mag

func _half_turns(v: float, margin: float) -> int:
	var half_steps: float = absf(v) / 180.0
	if half_steps < _min_half_step_gate():
		return 0
	var n: int = int(floorf(half_steps + margin))
	return n if v >= 0.0 else -n

func _yaw_half_turns_clean(v: float) -> int:
	var a: float = absf(v)
	if a < yaw_half_threshold:
		return 0
	if a < yaw_full_threshold:
		return 1 if v >= 0.0 else -1
	if a < yaw_triple_threshold:
		return 2 if v >= 0.0 else -2
	return 3 if v >= 0.0 else -3

func _shuvit_steps_from_raw(raw_bs: float) -> int:
	var a: float = absf(raw_bs)
	if a < yaw_half_threshold:
		return 0
	var s: int = 1 if raw_bs >= 0.0 else -1
	if a < yaw_full_threshold:
		return 1 * s
	if a < yaw_triple_threshold:
		return 2 * s
	return 3 * s

func _classify_shuvit_only(raw_kick: float, raw_bs: float, raw_pitch: float) -> Variant:
	var abs_kick: float = absf(raw_kick)
	var abs_pitch: float = absf(raw_pitch)
	var abs_bs: float = absf(raw_bs)

	if abs_pitch >= 145.0:
		return null
	if abs_kick >= flip_half_threshold and not (abs_bs >= yaw_full_threshold and abs_kick < abs_bs * SECONDARY_LOCK_RATIO):
		return null

	var y_steps: int = _shuvit_steps_from_raw(raw_bs)
	if y_steps == 0:
		return null

	var key := Vector3i(0, y_steps, 0)
	if _tricks.has(key):
		return _tricks[key]
	return _generic(0, y_steps, 0)

func _roll_half_turns_clean(v: float) -> int:
	var a: float = absf(v)
	if a < flip_half_threshold:
		return 0
	if a < flip_double_threshold:
		return 2 if v >= 0.0 else -2
	if a < flip_triple_threshold:
		return 4 if v >= 0.0 else -4
	return 6 if v >= 0.0 else -6

func _classify_gyro(rot: Vector3) -> Array:
	var margin: float = _turn_margin()
	var raw_kick: float = _signed_kick(rot.y)
	var raw_bs: float = _signed_yaw(rot.z)
	var raw_pitch: float = _signed_pitch(rot.x)

	var abs_kick: float = absf(raw_kick)
	var abs_bs: float = absf(raw_bs)
	var abs_pitch: float = absf(raw_pitch)

	var yaw_h: int = _yaw_half_turns_clean(raw_bs)
	var roll_h: int = _roll_half_turns_clean(raw_kick)
	var ph: int = _half_turns(raw_pitch, margin)

	# 1) 360 Flip / Laser / Hardflip / 360 Double Flip
	if absi(yaw_h) == 2 and abs_pitch < 245.0 and abs_kick >= flip_half_threshold:
		var y_dir: int = 2 if raw_bs >= 0.0 else -2
		var k_steps: int = 6 if abs_kick >= flip_triple_threshold else (4 if abs_kick >= flip_double_threshold else 2)
		var k_dir: int = k_steps if raw_kick >= 0.0 else -k_steps
		var key360 := Vector3i(k_dir, y_dir, 0)
		if _tricks.has(key360):
			return _tricks[key360]
		return _generic(k_dir, y_dir, 0)

	# 2) Impossible / Front Impossible
	if absi(yaw_h) == 1 and abs_pitch >= 120.0 and abs_kick < 150.0:
		var p_step: int = 2 if abs_pitch >= 240.0 else 1
		if raw_pitch < -120.0:
			var front_key := Vector3i(0, yaw_h, -2 if abs_pitch >= 240.0 else -1)
			if _tricks.has(front_key):
				return _tricks[front_key]
			return ["FRONT IMPOSSIBLE", 850]
		var imp_key := Vector3i(0, yaw_h, p_step if raw_pitch >= 0.0 else -p_step)
		if _tricks.has(imp_key):
			return _tricks[imp_key]
		return ["IMPOSSIBLE", 700]

	# 3) Dolphin Flip / Dolphin Heel
	if abs_pitch >= 125.0 and abs_pitch < 285.0 and abs_bs < 110.0:
		if abs_kick >= 145.0 and abs_kick < 285.0 and raw_kick < 0.0:
			return ["DOLPHIN HEEL", 750]
		if abs_kick < 145.0:
			return ["DOLPHIN FLIP", 500]

	# 4) Double / Triple Flip
	if absi(yaw_h) < 2 and abs_pitch < 215.0 and absi(roll_h) >= 4:
		var key_dbl := Vector3i(roll_h, 0, 0)
		if _tricks.has(key_dbl):
			return _tricks[key_dbl]
		return _generic(roll_h, 0, 0)

	# 5) Pop Shuvit / 360 Shuvit / FS muadilleri
	var shuvit_match: Variant = _classify_shuvit_only(raw_kick, raw_bs, raw_pitch)
	if shuvit_match != null:
		return shuvit_match

	# 6) Bigspin / Varial / 180 Flip
	if abs_kick >= 115.0 and abs_kick < flip_half_threshold and absi(yaw_h) >= 2 and abs_pitch < 190.0:
		var k_half: int = 1 if raw_kick >= 0.0 else -1
		var key_big := Vector3i(k_half, yaw_h, 0)
		if _tricks.has(key_big):
			return _tricks[key_big]

	if absi(yaw_h) == 1 and abs_kick >= flip_half_threshold and abs_pitch < 190.0:
		var signed_k180: int = 2 if raw_kick >= 0.0 else -2
		var key180 := Vector3i(signed_k180, yaw_h, 0)
		if _tricks.has(key180):
			return _tricks[key180]
		return _generic(signed_k180, yaw_h, 0)

	# 7) Tek Kickflip / Heelflip / Casper / Hospital
	if abs_bs < 125.0 and abs_pitch < 155.0 and absi(roll_h) == 2:
		return ["KICKFLIP" if roll_h > 0 else "HEELFLIP", 300]

	if abs_bs < yaw_half_threshold and abs_pitch < 120.0 and abs_kick >= 115.0 and abs_kick < 210.0:
		return ["CASPER FLIP", 600]

	if absi(roll_h) >= 2 and abs_pitch < 225.0:
		ph = 0

	if roll_h == 0 and yaw_h == 0 and ph == 0:
		var peak: float = maxf(absf(_roll_max), absf(_roll_min))
		if _half_turns(peak, margin) >= 1:
			return ["HOSPITAL FLIP", 500]

	var key := Vector3i(roll_h, yaw_h, ph)
	if _tricks.has(key):
		return _tricks[key]
	return _generic(roll_h, yaw_h, ph)

func _classify_non_gyro(rot: Vector3) -> Array:
	var margin: float = _turn_margin()
	var raw_kick: float = _signed_kick(rot.y)
	var raw_bs: float = _signed_yaw(rot.z)
	var raw_pitch: float = _signed_pitch(rot.x)

	var roll_h: int = _roll_half_turns_clean(raw_kick)
	var yaw_h: int = _yaw_half_turns_clean(raw_bs)
	var ph: int = _half_turns(raw_pitch, margin)

	if absi(yaw_h) == 2 and absf(raw_pitch) < 260.0 and absi(roll_h) in [2, 4, 6]:
		var y_dir: int = 2 if raw_bs >= 0.0 else -2
		var k_dir: int = absi(roll_h) if raw_kick >= 0.0 else -absi(roll_h)
		var combined_key := Vector3i(k_dir, y_dir, 0)
		if _tricks.has(combined_key):
			return _tricks[combined_key]
		return _generic(k_dir, y_dir, 0)

	if absi(yaw_h) < 2 and absf(raw_pitch) < 215.0 and absi(roll_h) >= 4:
		var key_dbl := Vector3i(roll_h, 0, 0)
		if _tricks.has(key_dbl):
			return _tricks[key_dbl]
		return _generic(roll_h, 0, 0)

	var shuvit_match: Variant = _classify_shuvit_only(raw_kick, raw_bs, raw_pitch)
	if shuvit_match != null:
		return shuvit_match

	var key := Vector3i(roll_h, yaw_h, ph)
	if _tricks.has(key):
		return _tricks[key]
	if roll_h == 0 and yaw_h == 0 and ph == 0:
		return ["OLLIE", 100]
	return _generic(roll_h, yaw_h, ph)

func _classify(rot: Vector3) -> Array:
	if _use_gyro() or _direct_simulation:
		return _classify_gyro(rot)
	return _classify_non_gyro(rot)

func _turn_prefix(half: int) -> String:
	match half:
		1:
			return "HALF "
		2:
			return ""
		3:
			return "1.5X "
		4:
			return "DOUBLE "
		6:
			return "TRIPLE "
	return "%sX " % str(half / 2.0)

func _generic(kick_h: int, bs_h: int, ph: int) -> Array:
	var nf: int = absi(kick_h)
	var ny: int = absi(bs_h)
	var np: int = absi(ph)
	var parts := PackedStringArray()
	if nf > 0:
		parts.append(_turn_prefix(nf) + ("KICKFLIP" if kick_h > 0 else "HEELFLIP"))
	if ny > 0:
		parts.append("%d %s SHUVIT" % [ny * 180, "BS" if bs_h > 0 else "FS"])
	if np > 0:
		parts.append(_turn_prefix(np) + ("BACK FLIP" if ph > 0 else "FRONT FLIP"))
	var kinds: int = (1 if nf > 0 else 0) + (1 if ny > 0 else 0) + (1 if np > 0 else 0)
	var pts: int = 100 + 150 * nf + 150 * ny + 200 * np + (200 if kinds > 1 else 0)
	return [" + ".join(parts), pts]

func _add(kick_h: int, bs_h: int, ph: int, trick_name: String, pts: int) -> void:
	_tricks[Vector3i(kick_h, bs_h, ph)] = [trick_name, pts]
	_trick_points[trick_name] = pts

func _register_trick(trick_name: String, pts: int) -> void:
	if not _trick_points.has(trick_name):
		_trick_points[trick_name] = pts

func _build_trick_table() -> void:
	_tricks.clear()
	_trick_points.clear()
	_add(0, 0, 0, "OLLIE", 100)
	_add(2, 0, 0, "KICKFLIP", 300)
	_add(4, 0, 0, "DOUBLE KICKFLIP", 1500)
	_add(6, 0, 0, "TRIPLE KICKFLIP", 2200)
	_add(-2, 0, 0, "HEELFLIP", 300)
	_add(-4, 0, 0, "DOUBLE HEELFLIP", 1500)
	_add(-6, 0, 0, "TRIPLE HEELFLIP", 2200)
	_add(0, 1, 0, "POP SHUVIT", 300)
	_add(0, -1, 0, "FS POP SHUVIT", 300)
	_add(0, 2, 0, "360 POP SHUVIT", 500)
	_add(0, -2, 0, "360 FS POP SHUVIT", 500)
	_add(0, 3, 0, "540 SHUVIT", 700)
	_add(0, -3, 0, "FS 540 SHUVIT", 700)
	_add(2, 1, 0, "VARIAL KICKFLIP", 600)
	_add(-2, -1, 0, "VARIAL HEELFLIP", 600)
	_add(2, 2, 0, "360 FLIP", 800)
	_add(2, -2, 0, "360 HARDFLIP", 1200)
	_add(-2, 2, 0, "360 INWARD HEELFLIP", 900)
	_add(-2, -2, 0, "LASER FLIP", 1000)
	_add(4, 2, 0, "360 DOUBLE FLIP", 1800)
	_add(-4, -2, 0, "DOUBLE LASER FLIP", 1800)
	_add(2, -1, 0, "HARDFLIP", 700)
	_add(-2, 1, 0, "INWARD HEELFLIP", 700)
	_add(0, 0, -2, "FRONT FLIP", 600)
	_add(0, 0, 2, "BACK FLIP", 600)
	_add(0, 0, -1, "DOLPHIN FLIP", 500)
	_add(0, 0, 1, "DOLPHIN FLIP", 500)
	_add(-2, 0, -1, "DOLPHIN HEEL", 750)
	_add(0, 1, 2, "IMPOSSIBLE", 700)
	_add(0, -1, 2, "IMPOSSIBLE", 700)
	_add(0, 1, -2, "FRONT IMPOSSIBLE", 850)
	_add(0, -1, -2, "FRONT IMPOSSIBLE", 850)
	_add(0, 1, 1, "IMPOSSIBLE", 700)
	_add(0, -1, 1, "IMPOSSIBLE", 700)
	_add(1, 0, 0, "CASPER FLIP", 600)
	_add(-1, 0, 0, "CASPER FLIP", 600)
	_add(1, 2, 0, "BIGSPIN", 900)
	_add(-1, 2, 0, "BIGSPIN", 900)
	_add(1, -2, 0, "FS BIGSPIN", 900)
	_add(-1, -2, 0, "FS BIGSPIN", 900)
	_add(1, 3, 0, "BIGGER SPIN", 1100)
	_add(-1, 3, 0, "BIGGER SPIN", 1100)
	_add(2, 3, 0, "GAZELLE FLIP", 1500)
	_register_trick("HOSPITAL FLIP", 500)

# ------------------------------------------------------------------------------
# Kalibrasyon, Simulasyon, Katalog ve Telemetri
# ------------------------------------------------------------------------------

func calibrate() -> void:
	if _simulating or _state == State.AIRBORNE or _state == State.SETTLING or _state == State.CALIBRATING:
		return
	if not _has_sensors:
		calibration_finished.emit()
		return
	_reset_flight()
	_last_spin_mean = 0.0
	_last_g_angle = 0.0
	_last_flipped = false
	_state = State.CALIBRATING
	_calib_timer = 0.0
	_calib_mag_sum = 0.0
	_calib_mag_dev_sum = 0.0
	_calib_acc_vec_sum = Vector3.ZERO
	_calib_gyro_sum = Vector3.ZERO
	_calib_samples = 0

func simulate(rot: Vector3, airtime: float, roll_peak: float = 0.0) -> void:
	if _simulating or _state == State.AIRBORNE or _state == State.CALIBRATING or _state == State.SETTLING:
		return
	_simulating = true
	_direct_simulation = true
	_state = State.AIRBORNE
	_flight_mode = Mode.GYRO
	_flight_has_gyro = true
	_reset_flight()
	_flight_has_gyro = true
	airborne_started.emit()

	var wait_time: float = maxf(0.0, airtime)
	if wait_time > 0.0:
		await get_tree().create_timer(wait_time).timeout
	if not is_inside_tree():
		_simulating = false
		_direct_simulation = false
		_state = State.IDLE
		return

	_rot_deg = rot
	_rot_abs_sum = rot.abs()
	var peak_abs: float = maxf(absf(roll_peak), absf(rot.y))
	_roll_max = maxf(_roll_max, peak_abs)
	_roll_min = minf(_roll_min, -peak_abs)
	_air_time = wait_time
	_landing_confirmed = true
	_landing_emitted = true
	landed.emit(wait_time)
	_finish_trick(wait_time, rot)
	_reset_flight()
	_last_spin_mean = 0.0
	_state = State.IDLE
	_simulating = false
	_direct_simulation = false

func replay_sensor_samples(samples: Array[Dictionary]) -> bool:
	if _simulating or samples.is_empty() or _state == State.AIRBORNE or _state == State.SETTLING or _state == State.CALIBRATING:
		return false

	for sample in samples:
		var acc_value: Variant = sample.get("accel", Vector3.ZERO)
		var gyro_value: Variant = sample.get("gyro", Vector3.ZERO)
		var mag_value: Variant = sample.get("mag", Vector3.ZERO)
		var dt_value: Variant = sample.get("dt", 0.0)
		if typeof(acc_value) != TYPE_VECTOR3:
			return false
		if typeof(gyro_value) != TYPE_VECTOR3:
			return false
		if typeof(mag_value) != TYPE_VECTOR3:
			return false
		if typeof(dt_value) != TYPE_FLOAT and typeof(dt_value) != TYPE_INT:
			return false
		var acceleration: Vector3 = acc_value
		var angular_velocity: Vector3 = gyro_value
		var magnetic_field: Vector3 = mag_value
		if not _is_vec_finite(acceleration) or not _is_vec_finite(angular_velocity) or not _is_vec_finite(magnetic_field):
			return false
		var sample_dt: float = float(dt_value)
		if not is_finite(sample_dt) or sample_dt <= 0.0:
			return false

	var had_sensors: bool = _has_sensors
	_simulating = true
	_has_sensors = true
	for sample in samples:
		var acceleration: Vector3 = sample.get("accel", Vector3.ZERO)
		var angular_velocity: Vector3 = sample.get("gyro", Vector3.ZERO)
		var magnetic_field: Vector3 = sample.get("mag", Vector3.ZERO)
		var dt: float = float(sample.get("dt", 0.0))
		ingest_sensor_sample(acceleration, angular_velocity, magnetic_field, dt)
	var replay_complete: bool = _state != State.AIRBORNE and _state != State.SETTLING
	if not replay_complete:
		_cancel_flight()
	_simulating = false
	_has_sensors = had_sensors
	return replay_complete

func get_trick_catalog() -> Array:
	var out: Array = []
	var seen := {}
	var prefixes: Array[String] = ["", "FAKIE ", "SWITCH "]
	for t_name in _trick_points.keys():
		var base_name: String = str(t_name)
		var base_pts: int = int(_trick_points[t_name])
		for prefix in prefixes:
			var full_name: String = prefix + base_name
			if not seen.has(full_name):
				seen[full_name] = true
				out.append([full_name, base_pts])
	return out

func is_trick_supported_in_current_mode(trick_name: String) -> bool:
	if _current_mode() != Mode.ACCEL_ONLY:
		return true
	var stripped: String = _strip_stance_prefix(trick_name)
	return stripped in ACCEL_ONLY_SUPPORTED_TRICKS

func trick_requirement_note(trick_name: String) -> String:
	if _current_mode() == Mode.ACCEL_ONLY and not is_trick_supported_in_current_mode(trick_name):
		return ACCEL_ONLY_REQ_TEXT
	return ""

func get_trick_catalog_with_status() -> Array:
	var base: Array = get_trick_catalog()
	var out: Array = []
	for item in base:
		var t_name: String = item[0]
		var pts: int = item[1]
		var ok: bool = is_trick_supported_in_current_mode(t_name)
		var note: String = "" if ok else ACCEL_ONLY_REQ_TEXT
		out.append([t_name, pts, ok, note])
	return out

func notify_haptic(duration_ms: int) -> void:
	_haptic_guard = maxf(_haptic_guard, float(duration_ms) / 1000.0 + 0.03)

func mode_id() -> int:
	if not _has_sensors:
		return -1
	return int(_current_mode())

func mode_text() -> String:
	if not _has_sensors:
		return "MOD: PC testi (klavye 1-9)"
	match _current_mode():
		Mode.GYRO:
			return "MOD: JIROSKOP (yuksek hassasiyet)"
		Mode.PROBING:
			return "MOD: sensorler taraniyor..."
		Mode.FUSION:
			return "MOD: FUSION (Gyro + Pusula + Ivme)"
	return "MOD: SADECE IVME (temel hareketler)"

func telemetry_line() -> String:
	return _last_telemetry

func debug_text() -> String:
	if not _has_sensors:
		return "Sensor yok (PC)\nTest: 1-9 tuslari\nSON: %s" % _last_trick_text
	if _no_data:
		return "IVMEOLCER VERISI GELMIYOR!\nProje Ayarlari > Input Devices > Sensors\naltinda sensorleri ac, yeniden disa aktar."
	var spin: float = _spin_mean(_air_time) if _state == State.AIRBORNE else _last_spin_mean
	var spin_g: float = spin / maxf(_gravity, 8.0)
	return "MOD: %s  DURUM: %s  DURUS: %s\nIVME  x:%+6.2f y:%+6.2f z:%+6.2f  LAT-X:%+5.2f\n|a| = %5.2f   (g = %.2f  gurultu: %.3f)\nJIRO  x:%+5.2f y:%+5.2f z:%+5.2f\nPUSULA x:%+5.0f y:%+5.0f z:%+5.0f  (%.0f Hz)\nDONUS°  PITCH:%+4.0f  ROLL:%+4.0f  YAW:%+4.0f\nCONF: %.2f   SPIN: %.1f (%.2fg)   Z-TERS: %s\nHAVADA: %.2f sn\nSON: %s\nLOG: %s" % [
		Mode.keys()[_current_mode()],
		State.keys()[_state],
		get_stance_label(),
		_acc.x, _acc.y, _acc.z, _launch_lateral_x,
		_acc_mag, _gravity, _acc_noise_floor,
		_gyro_raw.x, _gyro_raw.y, _gyro_raw.z,
		_mag.x, _mag.y, _mag.z, _mag_hz,
		_rot_deg.x, _rot_deg.y, _rot_deg.z,
		_last_confidence, spin, spin_g, "EVET" if _last_flipped else "hayir",
		_air_time,
		_last_trick_text,
		_last_telemetry,
	]
