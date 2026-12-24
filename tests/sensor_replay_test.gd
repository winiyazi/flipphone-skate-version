extends SceneTree

const SkateSensorScript = preload("res://skate_sensor.gd")
const GameExtrasScript = preload("res://game_extras.gd")
const BoardAnim2DScript = preload("res://board_anim_2d.gd")
const BoardRig3DScript = preload("res://board_rig_3d.gd")

var _failures := 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_confirmed_gyro_landing_emits_once()
	_test_no_midair_rotation_falls_back_to_ollie()
	_test_slow_midair_rotation_is_not_discarded()
	_test_magnetometer_fusion_mode()
	_test_accel_only_mode_is_scoped()
	_test_stance_names_do_not_prefix_footed_tricks()
	if _failures == 0:
		print("PASS: 6 deterministic sensor replay scenarios")
	quit(1 if _failures > 0 else 0)


func _test_confirmed_gyro_landing_emits_once() -> void:
	var counts := {"airborne": 0, "landed": 0, "tricks": 0, "name": ""}
	var sensor = _new_sensor(counts)
	var samples := _flight_samples(true, false)
	for _i in range(24):
		samples.append(_sample(Vector3(0.0, 0.0, 9.81), Vector3.ZERO))

	_assert(sensor.replay_sensor_samples(samples), "gyro replay should be accepted")
	_assert(counts["airborne"] == 1, "one flight should start")
	_assert(counts["landed"] == 1, "landing should be confirmed once")
	_assert(counts["tricks"] == 1, "one confirmed flight should emit one trick")
	_assert(counts["name"] == "KICKFLIP", "midair roll should classify as a kickflip")
	_assert(sensor.telemetry_line().contains("landing_confirmed=yes"), "telemetry should record confirmed landing")
	sensor.free()


func _test_no_midair_rotation_falls_back_to_ollie() -> void:
	var counts := {"airborne": 0, "landed": 0, "tricks": 0, "name": ""}
	var sensor = _new_sensor(counts)
	_assert(sensor.replay_sensor_samples(_flight_samples(false, false)), "stationary flight replay should be accepted")
	_assert(counts["landed"] == 1, "stationary flight should still confirm its landing")
	_assert(counts["tricks"] == 1 and counts["name"] == "OLLIE", "rotation outside the air window must not count as a flip")
	sensor.free()


func _test_slow_midair_rotation_is_not_discarded() -> void:
	var counts := {"airborne": 0, "landed": 0, "tricks": 0, "name": "", "rotation": Vector3.ZERO}
	var sensor = _new_sensor(counts)
	var samples: Array[Dictionary] = []
	for _i in range(10):
		samples.append(_sample(Vector3(0.0, 0.0, 9.81), Vector3(0.01, 0.0, 0.0), Vector3.ZERO, 0.0167))
	for _i in range(2):
		samples.append(_sample(Vector3(0.0, 0.0, 0.2), Vector3.ZERO, Vector3.ZERO, 0.0167))
	for _i in range(180):
		samples.append(_sample(Vector3(0.0, 0.0, 0.2), Vector3(0.0, 1.15, 0.0), Vector3.ZERO, 0.0167))
	samples.append(_sample(Vector3(0.0, 0.0, 24.0), Vector3.ZERO, Vector3.ZERO, 0.0167))
	for _i in range(24):
		samples.append(_sample(Vector3(0.0, 0.0, 9.81), Vector3.ZERO, Vector3.ZERO, 0.0167))

	_assert(sensor.replay_sensor_samples(samples), "slow gyro replay should be accepted")
	_assert(counts["landed"] == 1, "slow rotating flight should confirm its landing")
	var total_rotation: Vector3 = counts["rotation"]
	_assert(absf(total_rotation.y) >= 142.0, "replay should accumulate a full flip despite sub-gate sample increments")
	_assert(sensor.telemetry_line().contains("rotation_samples=0"), "the trace should stay below the per-sample rotation gate")
	_assert(counts["tricks"] == 1 and counts["name"] == "KICKFLIP", "accumulated in-air rotation should classify even when each sample step is below the per-frame gate")
	sensor.free()


func _test_magnetometer_fusion_mode() -> void:
	var counts := {"airborne": 0, "landed": 0, "tricks": 0, "name": ""}
	var sensor = _new_sensor(counts)
	_assert(sensor.replay_sensor_samples(_fusion_flight_samples()), "magnetometer replay should be accepted")
	_assert(counts["landed"] == 1, "fusion landing should be confirmed")
	_assert(counts["tricks"] == 1 and counts["name"] == "360 POP SHUVIT", "magnetometer yaw should classify exclusively")
	_assert(sensor.telemetry_line().contains("mode=FUSION"), "magnetometer-only device should use fusion mode")
	sensor.free()


func _test_accel_only_mode_is_scoped() -> void:
	var counts := {"airborne": 0, "landed": 0, "tricks": 0, "name": ""}
	var sensor = _new_sensor(counts)
	_assert(sensor.replay_sensor_samples(_flight_samples(false, true)), "accel-only replay should be accepted")
	_assert(sensor.telemetry_line().contains("mode=ACCEL_ONLY"), "missing gyro and magnetometer should select accel-only")
	_assert(sensor.is_trick_supported_in_current_mode("KICKFLIP"), "kickflip should be listed for accel-only")
	_assert(not sensor.is_trick_supported_in_current_mode("BACK FLIP"), "back flip should not be listed for accel-only")
	sensor.free()


func _test_stance_names_do_not_prefix_footed_tricks() -> void:
	var sensor = SkateSensorScript.new()
	root.add_child(sensor)
	sensor.set_stance("FAKIE GOOFY")
	_assert(sensor._apply_stance_name("GOOFY KICKFLIP") == "FAKIE KICKFLIP", "foot stance must not become a trick-name prefix")
	sensor.free()


func _new_sensor(counts: Dictionary):
	var sensor = SkateSensorScript.new()
	root.add_child(sensor)
	sensor.airborne_started.connect(func() -> void:
		counts["airborne"] += 1
	)
	sensor.landed.connect(func(_airtime: float) -> void:
		counts["landed"] += 1
	)
	sensor.trick_completed.connect(func(trick_name: String, _points: int, _airtime: float, total_rotation: Vector3) -> void:
		counts["tricks"] += 1
		counts["name"] = trick_name
		counts["rotation"] = total_rotation
	)
	return sensor


func _flight_samples(rotating: bool, accel_only: bool) -> Array[Dictionary]:
	var samples: Array[Dictionary] = []
	for i in range(10):
		var idle_gyro := Vector3(0.02, 0.0, 0.0) if i == 0 and not accel_only else Vector3.ZERO
		samples.append(_sample(Vector3(0.0, 0.0, 9.81), idle_gyro))
	for _i in range(2):
		samples.append(_sample(Vector3(0.0, 0.0, 0.2), Vector3.ZERO))
	for _i in range(24):
		var flight_gyro := Vector3(0.0, 6.0, 0.0) if rotating else Vector3.ZERO
		samples.append(_sample(Vector3(0.0, 0.0, 0.2), flight_gyro))
	samples.append(_sample(Vector3(0.0, 0.0, 24.0), Vector3.ZERO))
	for _i in range(12):
		samples.append(_sample(Vector3(0.0, 0.0, 9.81), Vector3.ZERO))
	return samples


func _fusion_flight_samples() -> Array[Dictionary]:
	var samples: Array[Dictionary] = []
	for _i in range(10):
		samples.append(_sample(Vector3(0.0, 0.0, 9.81), Vector3.ZERO, Vector3(50.0, 0.0, 0.0)))
	for _i in range(2):
		samples.append(_sample(Vector3(0.0, 0.0, 0.2), Vector3.ZERO, Vector3(50.0, 0.0, 0.0)))
	for i in range(24):
		var angle := -TAU * float(i + 1) / 24.0
		var mag := Vector3(50.0 * cos(angle), 50.0 * sin(angle), 0.0)
		samples.append(_sample(Vector3(0.0, 0.0, 0.2), Vector3.ZERO, mag))
	samples.append(_sample(Vector3(0.0, 0.0, 24.0), Vector3.ZERO, Vector3(50.0, 0.0, 0.0)))
	for _i in range(12):
		samples.append(_sample(Vector3(0.0, 0.0, 9.81), Vector3.ZERO, Vector3(50.0, 0.0, 0.0)))
	return samples


func _sample(accel: Vector3, gyro: Vector3, mag: Vector3 = Vector3.ZERO, dt: float = 0.05) -> Dictionary:
	return {
		"accel": accel,
		"gyro": gyro,
		"mag": mag,
		"dt": dt,
	}


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error(message)
