class_name GameExtras
extends Node

signal feedback_submitted(payload: Dictionary)
signal combo_changed(combo_count: int, multiplier: float)
signal clean_catch_triggered(bonus_points: int, error_deg: float)
signal new_high_score_triggered(score: int)

@export var combo_window_sec := 4.5
@export var clean_catch_max_error_deg := 22.0
@export var clean_catch_bonus_points := 150
@export var feedback_endpoint_url := "" # İsteğe bağlı webhook/API adresi

@export var new_record_sfx: AudioStream
@export var clean_catch_sfx: AudioStream
@export var combo_sfx: AudioStream

var combo_count := 0
var combo_timer := 0.0
var best_score := 0

var _sfx_player: AudioStreamPlayer
var _sensor_ref: Node
var _feedback_panel: PanelContainer
var _feedback_input: TextEdit
var _status_label: Label


func _ready() -> void:
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "ExtrasSfxPlayer"
	add_child(_sfx_player)
	_build_feedback_modal()


func _process(delta: float) -> void:
	if combo_count > 0 and combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			reset_combo()


func bind_sensor(sensor: Node) -> void:
	_sensor_ref = sensor
	if _sensor_ref == null:
		return
	if _sensor_ref.has_signal("trick_completed") and not _sensor_ref.trick_completed.is_connected(_on_trick_completed):
		_sensor_ref.trick_completed.connect(_on_trick_completed)


func get_multiplier() -> float:
	if combo_count <= 1:
		return 1.0
	return minf(1.0 + float(combo_count - 1) * 0.25, 4.0)


func reset_combo() -> void:
	combo_count = 0
	combo_timer = 0.0
	combo_changed.emit(0, 1.0)


func register_score(current_score: int) -> void:
	if current_score > best_score:
		best_score = current_score
		new_high_score_triggered.emit(best_score)
		_play_stream(new_record_sfx)


func _on_trick_completed(_trick_name: String, base_points: int, _airtime: float, total_rotation: Vector3) -> int:
	combo_count += 1
	combo_timer = combo_window_sec
	var mult := get_multiplier()
	combo_changed.emit(combo_count, mult)
	if combo_count > 1:
		_play_stream(combo_sfx)

	var clean_bonus := 0
	var error_deg := _calc_catch_error_deg(total_rotation)
	if base_points > 0 and error_deg <= clean_catch_max_error_deg:
		clean_bonus = clean_catch_bonus_points
		clean_catch_triggered.emit(clean_bonus, error_deg)
		_play_stream(clean_catch_sfx)

	var total_awarded := int(roundf(float(base_points + clean_bonus) * mult))
	return total_awarded


func _calc_catch_error_deg(rot: Vector3) -> float:
	var step := 90.0
	var ex := absf(snappedf(rot.x, step) - rot.x)
	var ey := absf(snappedf(rot.y, step) - rot.y)
	var ez := absf(snappedf(rot.z, step) - rot.z)
	return maxf(ex, maxf(ey, ez))


func _play_stream(stream: AudioStream) -> void:
	if stream == null:
		return
	_sfx_player.stream = stream
	_sfx_player.play()


func open_feedback_modal() -> void:
	if _feedback_panel != null:
		_status_label.text = ""
		_feedback_panel.visible = true
		_feedback_input.grab_focus()


func close_feedback_modal() -> void:
	if _feedback_panel != null:
		_feedback_panel.visible = false


func _build_feedback_modal() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 50
	add_child(canvas)

	_feedback_panel = PanelContainer.new()
	_feedback_panel.visible = false
	_feedback_panel.set_anchors_preset(Control.PRESET_CENTER)
	_feedback_panel.custom_minimum_size = Vector2(340, 260)
	_feedback_panel.position = Vector2(-170, -130)
	canvas.add_child(_feedback_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_feedback_panel.add_child(vbox)

	var title := Label.new()
	title.text = "Geri Bildirim / Hata Notu"
	vbox.add_child(title)

	_feedback_input = TextEdit.new()
	_feedback_input.custom_minimum_size = Vector2(0, 130)
	_feedback_input.placeholder_text = "Hangi hareket hatalıydı veya ne yaşandı? (Örn: 360 flip shuvit saydı)"
	vbox.add_child(_feedback_input)

	_status_label = Label.new()
	vbox.add_child(_status_label)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	vbox.add_child(btn_row)

	var send_btn := Button.new()
	send_btn.text = "Gönder"
	send_btn.pressed.connect(_on_send_feedback_pressed)
	btn_row.add_child(send_btn)

	var close_btn := Button.new()
	close_btn.text = "Kapat"
	close_btn.pressed.connect(close_feedback_modal)
	btn_row.add_child(close_btn)


func _on_send_feedback_pressed() -> void:
	var note := _feedback_input.text.strip_edges()
	if note.is_empty():
		_status_label.text = "Lütfen kısa bir not yaz."
		return

	var payload := {
		"note": note,
		"version_code": ProjectSettings.get_setting("application/config/version/code", 0),
		"sensor_mode": _sensor_ref.mode_text() if (_sensor_ref != null and _sensor_ref.has_method("mode_text")) else "unknown",
		"timestamp_unix": Time.get_unix_time_from_system(),
	}

	var log_file := FileAccess.open("user://feedback_notes.log", FileAccess.WRITE_READ)
	if log_file != null:
		log_file.seek_end()
		log_file.store_line(JSON.stringify(payload))
		log_file.close()

	if not feedback_endpoint_url.is_empty():
		var req := HTTPRequest.new()
		add_child(req)
		req.request_completed.connect(func(_r, _c, _h, _b): req.queue_free())
		var headers := PackedStringArray(["Content-Type: application/json"])
		req.request(feedback_endpoint_url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))

	feedback_submitted.emit(payload)
	_feedback_input.text = ""
	_status_label.text = "Not kaydedildi, teşekkürler!"
