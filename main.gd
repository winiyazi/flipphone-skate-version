extends Control

## FlipPhone Skate - ana sahne (Google Play sürümü).

const SETTINGS_PATH := "user://skate_settings.cfg"
const LEADERBOARD_NAME := "high_scores"
const SKATE_CHANNEL_NAME := "skate_arena"
const COMBO_WINDOW_MS := 4000
const STANCE_MULT := 1.5
const CLEAN_LANDING_MULT := 1.35
const HISTORY_MAX := 20
const SKATE_RECONNECT_GRACE_SEC := 6.0
const SKATE_HEARTBEAT_INTERVAL := 2.5

enum Mode { FREE, TIME_ATTACK, CHALLENGE, SKATE }
const MODE_KEYS := ["mode_free", "mode_ta", "mode_ch", "mode_skate"]
const TA_DURATION := 60.0
const CHALLENGE_BONUS := 1000
const SKATE_TURN_TIME := 22.0
const SKATE_MATCH_WAIT := 8.0
const SKATE_LETTERS: Array[String] = ["S", "K", "A", "T", "E"]

enum Lang { TR, EN }

const SENSOR_MODE_KEYS := {
	-1: "sm_pc",
	0: "sm_probe",
	1: "sm_gyro",
	2: "sm_fusion",
	3: "sm_accel",
}

const SENSOR_MODE_TAGS := {
	-1: "PC",
	0: "PROBE",
	1: "GYRO",
	2: "FUSION",
	3: "ACCEL",
}

const TEXTS := {
	"sound_on": ["🔊", "🔊"],
	"sound_off": ["🔇", "🔇"],
	"sound_on_tip": ["SES: AÇIK", "SOUND: ON"],
	"sound_off_tip": ["SES: KAPALI", "SOUND: OFF"],
	"settings_btn": ["⚙️", "⚙️"],
	"feedback_btn": ["NOT", "NOTE"],
	"feedback_tip": ["Geri Bildirim / Hata Notu", "Feedback / Bug Note"],
	"settings_title": ["AYARLAR", "SETTINGS"],
	"settings_sens_desc": [
		"Hassasiyet: Hareket ve dönüş eşiklerini belirler. Yüksek değer küçük hareketleri daha kolay algılar; düşük değer istemsiz sarsıntıları azaltır.",
		"Sensitivity: Sets trick and rotation thresholds. Higher picks up smaller moves easily; lower reduces accidental shakes."
	],
	"settings_lang_label": ["DİL / LANGUAGE: %s", "LANGUAGE / DİL: %s"],
	"settings_sound_label": ["SES / SOUND: %s", "SOUND / SES: %s"],
	"settings_warn_every": ["Her açılışta güvenlik uyarısı", "Safety warning on every launch"],
	"settings_dev_mode": ["DEV modu (hata ayıklama)", "DEV mode (debug overlay)"],
	"settings_on": ["AÇIK", "ON"],
	"settings_off": ["KAPALI", "OFF"],
	"book_btn": ["HAREKETLER (%d/%d)", "TRICKS (%d/%d)"],
	"book_tip": ["Hareket Kitabı (%d/%d)", "Trick Book (%d/%d)"],
	"lb_btn": ["TOP 100", "TOP 100"],
	"player_line": ["%s", "%s"],
	"player_unset": ["---", "---"],
	"score": ["PUAN: %s", "SCORE: %s"],
	"score_combo": ["PUAN: %s  (x%.1f)", "SCORE: %s  (x%.1f)"],
	"rec_free": ["REKOR", "RECORD"],
	"rec_ta": ["60 SN REKORU", "60s RECORD"],
	"rec_ch": ["GÖREV REKORU", "CHALLENGE RECORD"],
	"rec_skate": ["S.K.A.T.E. GALİBİYET", "S.K.A.T.E. WINS"],
	"best_trick": ["EN İYİ HAREKET: %s  +%s", "BEST TRICK: %s  +%s"],
	"stats_line_1": ["İSTATİSTİK: %s hareket  •  Temiz iniş: %%%d", "STATS: %s tricks  •  Clean land: %d%%"],
	"stats_line_2": ["Favori: %s (%d)  •  S.K.A.T.E.: %dG / %dM", "Top move: %s (%d)  •  S.K.A.T.E.: %dW / %dL"],
	"last": ["SON", "LAST"],
	"time": ["SÜRE: %d", "TIME: %d"],
	"paused_note": [" (DURAKLATILDI)", " (PAUSED)"],
	"target": ["HEDEF: %s YAP!", "TARGET: %s!"],
	"mode_btn": ["MOD: %s", "MODE: %s"],
	"mode_free": ["SERBEST", "FREE"],
	"mode_ta": ["60 SN YARIŞ", "60s RUSH"],
	"mode_ch": ["GÖREV", "CHALLENGE"],
	"mode_skate": ["S.K.A.T.E.", "S.K.A.T.E."],
	"skip": ["ATLA", "SKIP"],
	"ready_btn": ["HAZIR ✓", "READY ✓"],
	"unready_btn": ["HAZIR DEĞİL", "NOT READY"],
	"start_match": ["BAŞLAT", "START"],
	"shuffle_turn": ["KARIŞTIR", "SHUFFLE"],
	"sens": ["Hassasiyet: %d%%", "Sensitivity: %d%%"],
	"stance": ["%s", "%s"],
	"calibrate": ["Kalibre Et", "Calibrate"],
	"hold_still": ["Sabit tut...", "Hold still..."],
	"calibrating_hint": ["KALİBRASYON: Telefonu sabit tutun...", "CALIBRATING: Keep phone still..."],
	"sensor_probing_hint": ["Sensörler taranıyor...", "Scanning sensors..."],
	"sensor_accel_hint": ["Sadece ivme sensörü aktif: sabit kalibrasyon önerilir.", "Accelerometer only: steady calibration recommended."],
	"sm_pc": ["MOD: PC testi (klavye 1-9)", "MODE: PC test (keys 1-9)"],
	"sm_probe": ["MOD: sensörler taranıyor...", "MODE: scanning sensors..."],
	"sm_gyro": ["MOD: JİROSKOP (yüksek hassasiyet)", "MODE: GYROSCOPE (high precision)"],
	"sm_fusion": ["MOD: İVME + PUSULA füzyonu (jiro yok, yaklaşık)", "MODE: ACCEL + COMPASS fusion (no gyro, approximate)"],
	"sm_accel": ["MOD: SADECE İVME (sınırlı hareketler)", "MODE: ACCELEROMETER ONLY (limited tricks)"],
	"accel_only_req": ["pusula/jiroskop gerekir", "compass/gyro required"],
	"warn_title": ["DİKKAT!", "WARNING!"],
	"warn_body": [
		"Telefonunuzun kırılmaması için oyunu mutlaka yatak, koltuk veya yumuşak bir zemin üzerinde oynayın.",
		"Play only over a bed, sofa, or soft surface to protect your phone!"
	],
	"warn_ok": ["ANLADIM, BAŞLA", "GOT IT, START"],
	"book_title": ["HAREKET KİTABI", "TRICK BOOK"],
	"book_progress": ["%d / %d hareket açıldı", "%d / %d tricks unlocked"],
	"book_filter_all": ["TÜMÜ", "ALL"],
	"book_filter_unlocked": ["AÇIK", "UNLOCKED"],
	"book_filter_locked": ["KİLİTLİ", "LOCKED"],
	"book_empty_filter": ["Bu filtrede hareket yok.", "No tricks in this filter."],
	"book_locked_item": ["%s  [KİLİTLİ]", "%s  [LOCKED]"],
	"locked": ["??? (Kilitli)", "??? (Locked)"],
	"close": ["KAPAT", "CLOSE"],
	"res_title": ["SÜRE DOLDU!", "TIME'S UP!"],
	"res_score": ["PUAN: %s", "SCORE: %s"],
	"res_best": ["EN İYİ 60 SN: %s", "BEST 60s: %s"],
	"again": ["TEKRAR OYNA", "PLAY AGAIN"],
	"rematch": ["RÖVANŞ İSTE", "REMATCH"],
	"rematch_waiting": ["RÖVANŞ YANITI BEKLENİYOR...", "WAITING FOR REMATCH..."],
	"back_free": ["SERBEST MODA DÖN", "BACK TO FREE MODE"],
	"points_fmt": ["+%s  •  %.2f sn", "+%s  •  %.2f s"],
	"rarity_basic": ["BASIC", "BASIC"],
	"rarity_rare": ["RARE", "RARE"],
	"rarity_epic": ["EPIC", "EPIC"],
	"rarity_legendary": ["LEGENDARY", "LEGENDARY"],
	"clean_land": ["MÜKEMMEL İNİŞ!  (x1.35)", "CLEAN LANDING!  (x1.35)"],
	"unlock": ["YENİ HAREKET AÇILDI!", "NEW TRICK UNLOCKED!"],
	"challenge_done": ["GÖREV TAMAM!  +%s", "CHALLENGE DONE!  +%s"],
	"new_record": ["YENİ REKOR!", "NEW RECORD!"],
	"lb_title": ["DÜNYA SIRALAMASI (TOP 100)", "GLOBAL TOP 100 (60s)"],
	"lb_my_rank_top": ["SIRAN: #%d  •  ZİRVEDESİN!", "YOUR RANK: #%d  •  AT THE TOP!"],
	"lb_my_rank_gap": ["SIRAN: #%d  •  ÜST SIRAYA: +%s", "YOUR RANK: #%d  •  NEXT RANK: +%s"],
	"lb_unranked": ["HENÜZ LİSTEDE DEĞİLSİN", "NOT ON LEADERBOARD YET"],
	"lb_loading": ["Yükleniyor...", "Loading..."],
	"lb_empty": ["Henüz skor yok. İlk sen ol!", "No scores yet. Be the first!"],
	"lb_err": ["Bağlantı hatası! İnternetini kontrol et.", "Connection error! Check your internet."],
	"nick_title": ["OYUNCU ADI", "PLAYER NAME"],
	"nick_body": ["Dünya sıralamasında görünecek takma adını yaz (3-15 karakter):", "Enter your nickname for the global leaderboard (3-15 chars):"],
	"nick_placeholder": ["Kaykaycı...", "Skater..."],
	"nick_save": ["KAYDET", "SAVE"],
	"nick_invalid": ["En az 3 harf veya rakam gir!", "Enter at least 3 letters or numbers!"],
	"lock_btn": ["🔒 KİLİT", "🔒 LOCK"],
	"slide_unlock": ["KİLİDİ AÇMAK İÇİN KAYDIR  >>>", "SLIDE TO UNLOCK  >>>"],
	"skate_searching": ["CANLI RAKİP ARANIYOR... (%d sn)", "SEARCHING LIVE OPPONENT... (%ds)"],
	"skate_searching_room": ["ODA [%s] (%d KİŞİ) • BAŞLATILMAYI BEKLİYOR", "ROOM [%s] (%d PLAYERS) • WAITING TO START"],
	"skate_room_btn": ["ODA: %s", "ROOM: %s"],
	"skate_room_public": ["GENEL", "PUBLIC"],
	"skate_room_title": ["ÖZEL ODA KODU", "PRIVATE ROOM CODE"],
	"skate_room_body": ["Arkadaşlarınla aynı kodu yaz veya yeni kod üret (2+ kişi oynayabilir, boşsa genel lobi):", "Enter the same code as your friends or generate one (2+ players supported, blank for public):"],
	"skate_room_placeholder": ["Örn: SK8A", "e.g. SK8A"],
	"skate_room_gen": ["KOD ÜRET", "GEN CODE"],
	"skate_room_copy": ["KODU KOPYALA", "COPY CODE"],
	"skate_room_copied": ["Kopyalandı: %s", "Copied: %s"],
	"skate_room_clear": ["GENEL LOBİ", "PUBLIC LOBBY"],
	"skate_room_join": ["BAĞLAN", "JOIN"],
	"skate_prompt_title": ["CANLI RAKİP BULUNAMADI", "NO LIVE OPPONENT FOUND"],
	"skate_prompt_body": ["Şu an lobide başka canlı oyuncu yok. Nasıl devam etmek istersin?", "No other live players in lobby right now. How would you like to play?"],
	"skate_opt_wait": ["CANLI RAKİP BEKLE", "KEEP WAITING LIVE"],
	"skate_opt_ghost": ["GÖLGE MEYDAN OKUMA (OYUNCU KAYDI)", "GHOST DUEL (ASYNC PLAYER)"],
	"skate_wait_opp": ["SEN: %s  |  %s: %s\nSIRA: %s", "YOU: %s  |  %s: %s\nTURN: %s"],
	"skate_opp_bg": ["%s ARKA PLANDA / DURAKLATILDI", "%s IN BACKGROUND / PAUSED"],
	"skate_reconnect_wait": ["%s BAĞLANTISI KOPTU • YENİDEN BAĞLANMA BEKLENİYOR (%d sn)", "%s DISCONNECTED • WAITING FOR RECONNECT (%ds)"],
	"skate_reconnected": ["%s YENİDEN BAĞLANDI! MAÇ DEVAM EDİYOR.", "%s RECONNECTED! MATCH RESUMED."],
	"skate_defend": ["SEN: %s  |  %s: %s\n▶ SAVUNMA: %s (%d sn) ◀", "YOU: %s  |  %s: %s\n▶ DEFEND: %s (%ds) ◀"],
	"skate_defend_urgent": ["SEN: %s  |  %s: %s\n⚠ SON %d SN! SAVUN: %s ⚠", "YOU: %s  |  %s: %s\n⚠ %dS LEFT! DEFEND: %s ⚠"],
	"skate_defend_ok": ["SAVUNMA BAŞARILI: %s!", "DEFENDED: %s!"],
	"skate_defend_timeout": ["SÜRE DOLDU (%s)! HARF: %s", "TIME OUT (%s)! LETTER: %s"],
	"skate_attack": ["SEN: %s  |  %s: %s  •  SENİN SIRAN! HAREKET YAP", "YOU: %s  |  %s: %s  •  YOUR TURN! SET ANY TRICK"],
	"skate_opp_land": ["%s %s YAPTI! SIRA: %s.", "%s LANDED %s! TURN: %s."],
	"skate_opp_bail": ["%s %s DÜŞTÜ! HARF ALDI: %s", "%s BAILED %s! GOT LETTER: %s"],
	"skate_eliminated_note": ["ELENDİ: %s", "ELIMINATED: %s"],
	"skate_you_letter": ["KAÇIRDIN! HARF ALDIN: %s", "MISSED! YOU GOT LETTER: %s"],
	"skate_you_saved": ["TEMİZ! ŞİMDİ SEN HAREKET BELİRLE.", "CLEAN! NOW SET YOUR TRICK."],
	"skate_sent": ["HAREKET GÖNDERİLDİ! SIRA: %s", "TRICK SENT! TURN: %s"],
	"skate_opp_left": ["%s AYRILDI!", "%s LEFT!"],
	"skate_winner_banner": ["KAZANAN: %s", "WINNER: %s"],
	"skate_win_title": ["KAZANDIN! (S.K.A.T.E.)", "YOU WON! (S.K.A.T.E.)"],
	"skate_lose_title": ["KAYBETTİN! (S.K.A.T.E.)", "YOU LOST! (S.K.A.T.E.)"],
	"skate_res_body": ["KAZANAN: %s\nSONUÇ — SEN: %s   |   %s: %s\nTOPLAM GALİBİYET: %d", "WINNER: %s\nFINAL — YOU: %s   |   %s: %s\nTOTAL WINS: %d"],
	"skate_summary_card": [
		"ÖZET • Atılan: %d  |  Savunulan: %d  |  Verilen Harf: %d  |  Alınan Harf: %d",
		"SUMMARY • Set: %d  |  Defended: %d  |  Letters Given: %d  |  Letters Taken: %d"
	],
}

const MIX_RATE := 22050.0
const SUCCESS_MIN_BASE := 800
const DOUBLE_VIBRATE_MIN := 1000
const VIB_LAUNCH_MS := 25
const VIB_TRICK_MS := 70

const REF_SIZE := 720.0
const SCORE_FONT := 60
const PLAYER_FONT := 24
const RECORD_FONT := 22
const MODE_FONT := 20
const DEBUG_FONT := 22
const SENS_FONT := 26
const BUTTON_FONT := 30
const SMALL_BUTTON_FONT := 24
const TOP_BUTTON_FONT := 19
const INFO_FONT := 34
const TRICK_FONT := 120
const POINTS_FONT := 50
const DIALOG_TITLE_FONT := 64
const DIALOG_BODY_FONT := 34
const DIALOG_BUTTON_FONT := 40
const BOOK_ROW_FONT := 30
const BUTTON_HEIGHT := 98.0
const MODE_BUTTON_HEIGHT := 86.0
const SLIDER_HEIGHT := 56.0

const COL_BG_TOP := Color("#0b0f1a")
const COL_BG_MID := Color("#1a1235")
const COL_BG_BOTTOM := Color("#3a0f3f")
const COL_ACCENT := Color("#ff9f1c")
const COL_TEXT := Color("#f5f5f7")
const COL_MUTED := Color("#9aa4bf")
const COL_GOLD := Color("#ffd60a")
const COL_RED := Color("#ff4d4d")
const COL_GREEN := Color("#90be6d")
const COL_PANEL := Color(1.0, 1.0, 1.0, 0.08)
const COL_DIALOG := Color("#161033")

enum Stance {
	REGULAR,
	GOOFY,
	SWITCH_REGULAR,
	SWITCH_GOOFY,
	FAKIE_REGULAR,
	FAKIE_GOOFY,
}
const STANCE_NAMES := [
	"REGULAR",
	"GOOFY",
	"SWITCH REGULAR",
	"SWITCH GOOFY",
	"FAKIE REGULAR",
	"FAKIE GOOFY",
]

@export var warn_every_launch := true
@export var vibrate_on_launch := true
@export var show_mode_label := true
@export var show_debug := false
@export var board_anim_2d_path: NodePath = NodePath()
@export var board_rig_3d_path: NodePath = NodePath()

@onready var sensor = $SkateSensor
@onready var ui: MarginContainer = $UI
@onready var vbox: VBoxContainer = $UI/VBox
@onready var top_row: HBoxContainer = $UI/VBox/TopRow
@onready var dev_button: Button = $UI/VBox/TopRow/DevButton
@onready var top_spacer: Control = $UI/VBox/TopRow/TopSpacer
@onready var sound_button: Button = $UI/VBox/TopRow/SoundButton
@onready var feedback_button: Button = $UI/VBox/TopRow/FeedbackButton if has_node("UI/VBox/TopRow/FeedbackButton") else null
@onready var score_label: Label = $UI/VBox/ScoreLabel
@onready var record_label: Label = $UI/VBox/HighScoreLabel
@onready var mode_label: Label = $UI/VBox/ModeLabel
@onready var debug_label: Label = $UI/VBox/DebugLabel
@onready var spacer: Control = $UI/VBox/Spacer
@onready var sens_row: HBoxContainer = $UI/VBox/SensRow
@onready var sens_label: Label = $UI/VBox/SensRow/SensLabel
@onready var sens_slider: HSlider = $UI/VBox/SensRow/SensitivitySlider
@onready var button_row: HBoxContainer = $UI/VBox/ButtonRow
@onready var stance_button: Button = $UI/VBox/ButtonRow/StanceButton
@onready var calibrate_button: Button = $UI/VBox/ButtonRow/CalibrateButton
@onready var trick_label: Label = $TrickLabel
@onready var points_label: Label = $TrickLabel/PointsLabel

var top_scroll: ScrollContainer
var player_name_row: HBoxContainer
var player_name_button: Button
var info_label: Label
var _combo_bar: PanelContainer
var _combo_fill: ColorRect
var _flash_overlay: ColorRect
var settings_button: Button
var book_button: Button
var lb_button: Button
var lock_button: Button
var nick_button: Button
var lang_button: Button
var mode_row: HBoxContainer
var mode_button: Button
var room_button: Button
var ready_room_button: Button
var shuffle_room_button: Button
var start_room_button: Button
var skip_button: Button
var _extras: Node
var _board_visual_consumers: Array[Node] = []

var score := 0
var combo := 0
var sensitivity := 0.5
var _lang: int = Lang.EN
var _lang_needs_save := false
var _calibrating := false
var _stance: int = Stance.REGULAR
var _base_goofy := false
var _sound_on := true
var _dev_mode := false
var _app_paused := false

var _mode: int = Mode.FREE
var _ta_running := false
var _ta_time_left := TA_DURATION
var _challenge_target := ""

var _skate_state := 0
var _skate_is_live := false
var _skate_channel_id := -1
var _skate_searching_busy := false
var _skate_match_id := ""
var _skate_room_code := ""
var _skate_room_members: Array[String] = []
var _skate_room_ready := {}
var _skate_room_started := false
var _skate_turn_order: Array[String] = []
var _skate_active_turn_player := ""
var _skate_defender_player := ""
var _skate_member_letters := {}
var _skate_winner_name := ""
var _skate_opp_name := "GHOST_PRO"
var _skate_opp_pool: Array = []
var _skate_player_letters := 0
var _skate_opp_letters := 0
var _skate_target := ""
var _skate_timer := 0.0
var _skate_last_warn_sec := 0
var _skate_heartbeat_timer := 0.0
var _skate_wins := 0
var _skate_losses := 0
var _skate_rematch_pending := false
var _skate_reconnect_waiting := false
var _skate_reconnect_opp := ""
var _skate_reconnect_timer := 0.0
var _skate_prev_state_before_dc := 0
var _skate_prev_timer_before_dc := 0.0
var _skate_opp_in_bg := false
var _skate_tricks_set := 0
var _skate_tricks_defended := 0
var _skate_letters_given := 0
var _skate_letters_taken := 0

var _last_clean_landing := false
var _last_diag_text := ""

var _safety_ack := false
var _welcome_open := false
var _settings_open := false
var _book_open := false
var _book_filter := 0
var _result_open := false
var _nick_open := false
var _lb_open := false
var _skate_prompt_open := false
var _room_dialog_open := false
var _screen_locked := false
var _welcome_overlay: Control
var _settings_overlay: Control
var _book_overlay: Control
var _result_overlay: Control
var _nick_overlay: Control
var _lb_overlay: Control
var _skate_prompt_overlay: Control
var _room_dialog_overlay: Control
var _lock_overlay: Control
var _unlock_slider: HSlider
var _unlock_valid_drag := false

var _player_name := ""
var _previous_player_names: Array[String] = []

var _best_mode: Array[int] = [0, 0, 0, 0]
var _best_trick_pts := 0
var _best_trick_name := ""
var _total_tricks_done := 0
var _clean_landings_done := 0
var _trick_counts := {}
var _history: Array = []
var _total_record_announced := false
var _catalog: Array = []
var _catalog_pts := {}
var _unlocked := {}

var _last_trick_ms := -100000
var _tween: Tween
var _shake_tween: Tween
var _flash_tween: Tween
var _ui := 1.0
var _bg: TextureRect
var _sfx := {}

func _ready() -> void:
	randomize()
	DisplayServer.screen_set_keep_on(true)
	RenderingServer.set_default_clear_color(COL_BG_TOP)

	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_setup_background()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	trick_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_catalog = sensor.get_trick_catalog()
	for e in _catalog:
		_catalog_pts[str(e[0])] = int(e[1])

	_create_extras()

	if dev_button != null:
		dev_button.visible = false
	if sens_row != null:
		sens_row.visible = false
	if sens_slider != null:
		sens_slider.visible = false
	if sens_label != null:
		sens_label.visible = false

	for c in [ui, vbox, spacer, top_scroll, top_row, top_spacer, mode_row, sens_row, button_row, score_label, player_name_row, _combo_bar, _combo_fill, _flash_overlay, record_label, info_label, mode_label, debug_label, sens_label, trick_label, points_label]:
		if c != null:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_spacer.visible = false

	trick_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trick_label.visible = false
	debug_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	record_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	record_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	debug_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sens_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	trick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	trick_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	points_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	sens_slider.min_value = 0.0
	sens_slider.max_value = 1.0
	sens_slider.step = 0.01
	sens_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stance_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	calibrate_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stance_button.clip_text = true
	calibrate_button.clip_text = true

	_load_settings()
	sens_slider.value = sensitivity
	sensor.sensitivity = sensitivity
	_apply_stance()
	_dev_mode = show_debug
	_apply_dev_mode()
	_apply_language()

	_setup_audio()
	_connect_talo_channels()

	sensor.trick_completed.connect(_on_trick_completed)
	sensor.airborne_started.connect(_on_airborne_started)
	sensor.landed.connect(_on_landed)
	sensor.calibration_finished.connect(_on_calibration_finished)
	_bind_board_visual_consumers()
	calibrate_button.pressed.connect(_on_calibrate_pressed)
	stance_button.pressed.connect(_on_stance_pressed)
	sound_button.pressed.connect(_on_sound_pressed)
	settings_button.pressed.connect(_show_settings_dialog)
	book_button.pressed.connect(_show_book)
	lb_button.pressed.connect(_show_leaderboard)
	lock_button.pressed.connect(_lock_screen)
	player_name_button.pressed.connect(_show_nickname_dialog)
	lang_button.pressed.connect(_on_lang_pressed)
	mode_button.pressed.connect(_on_mode_pressed)
	room_button.pressed.connect(_show_room_dialog)
	ready_room_button.pressed.connect(_on_toggle_room_ready_pressed)
	shuffle_room_button.pressed.connect(_on_shuffle_room_turn_pressed)
	start_room_button.pressed.connect(_on_start_room_match_pressed)
	skip_button.pressed.connect(_on_skip_pressed)
	sens_slider.value_changed.connect(_on_sensitivity_changed)
	sens_slider.drag_ended.connect(func(_changed: bool): _save_settings())

	if feedback_button != null:
		feedback_button.pressed.connect(_on_feedback_button_pressed)

	get_viewport().size_changed.connect(_apply_layout)
	_apply_layout()

	if _lang_needs_save:
		_save_settings()

	if warn_every_launch or not _safety_ack:
		_show_welcome()
	else:
		if _player_name.is_empty():
			_show_nickname_dialog()
		else:
			_talo_identify(_player_name)

func _bind_board_visual_consumers() -> void:
	_board_visual_consumers.clear()
	_add_board_visual_consumer(board_anim_2d_path)
	_add_board_visual_consumer(board_rig_3d_path)

func _add_board_visual_consumer(visual_path: NodePath) -> void:
	if visual_path.is_empty():
		return
	var consumer: Node = get_node_or_null(visual_path)
	if consumer != null and consumer.has_method("play_trick") and not _board_visual_consumers.has(consumer):
		_board_visual_consumers.append(consumer)

func _dispatch_trick_visuals(trick_name: String, airtime: float) -> void:
	for consumer in _board_visual_consumers:
		if is_instance_valid(consumer):
			consumer.call("play_trick", trick_name, airtime)

func _strip_stance_prefix_ui(trick_name: String) -> String:
	var up := trick_name.strip_edges().to_upper()
	for prefix in ["GOOFY SWITCH ", "GOOFY FAKIE ", "SWITCH GOOFY ", "FAKIE GOOFY ", "GOOFY ", "FAKIE ", "SWITCH "]:
		if up.begins_with(prefix):
			return up.substr(prefix.length()).strip_edges()
	return up

func _notify_extras_score(value: int) -> void:
	if _extras != null and _extras.has_method("register_score"):
		_extras.call("register_score", value)

func _on_feedback_button_pressed() -> void:
	if not _gameplay_enabled():
		return
	if _extras != null and _extras.has_method("open_feedback_modal"):
		_extras.open_feedback_modal()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if not _app_paused:
			_app_paused = true
			_stop_sfx("whoosh")
			if _mode == Mode.SKATE and _skate_is_live and not _skate_match_id.is_empty():
				_send_skate_packet({
					"t": "PAUSE_NOTICE",
					"m": _skate_match_id,
					"from": _player_name,
					"room": _skate_room_code,
					"paused": true
				})
			_update_info_label()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if _app_paused:
			_app_paused = false
			if _mode == Mode.SKATE and _skate_is_live and not _skate_match_id.is_empty():
				_send_skate_packet({
					"t": "PAUSE_NOTICE",
					"m": _skate_match_id,
					"from": _player_name,
					"room": _skate_room_code,
					"paused": false
				})
				if not _skate_room_code.is_empty():
					_broadcast_room_state_sync()
				else:
					_send_skate_packet({
						"t": "REJOIN",
						"m": _skate_match_id,
						"from": _player_name,
						"room": _skate_room_code
					})
			_update_info_label()

func _close_top_modal() -> bool:
	if _extras != null and _extras.has_method("close_feedback_modal"):
		_extras.close_feedback_modal()
	if _room_dialog_open:
		_close_room_dialog()
		return true
	if _skate_prompt_open:
		_close_skate_prompt()
		return true
	if _lb_open:
		_close_leaderboard()
		return true
	if _book_open:
		_close_book()
		return true
	if _nick_open and not _player_name.is_empty():
		_close_nickname_dialog()
		return true
	if _settings_open:
		_close_settings_dialog()
		return true
	if _result_open:
		_on_result_free()
		return true
	return false

func _gameplay_enabled() -> bool:
	return not (_app_paused or _calibrating or _welcome_open or _settings_open or _book_open or _result_open or _nick_open or _lb_open or _skate_prompt_open or _room_dialog_open)

func _can_register_skate_action() -> bool:
	if _mode != Mode.SKATE or _skate_reconnect_waiting or _app_paused:
		return false
	if not _skate_room_code.is_empty() and not _skate_room_started:
		return false
	return _skate_state == 3 or _skate_state == 4

func _t(key: String) -> String:
	if not TEXTS.has(key):
		return key
	var e: Array = TEXTS[key]
	return str(e[_lang])

func _detect_device_lang() -> int:
	return Lang.TR if OS.get_locale_language() == "tr" else Lang.EN

func _on_lang_pressed() -> void:
	_lang = Lang.EN if _lang == Lang.TR else Lang.TR
	_apply_language()
	_save_settings()
	if _welcome_open:
		if _welcome_overlay:
			_welcome_overlay.queue_free()
			_welcome_overlay = null
		_show_welcome()
	elif _settings_open:
		_close_settings_dialog()
		_show_settings_dialog()

func _apply_language() -> void:
	lang_button.text = "EN" if _lang == Lang.TR else "TR"
	if settings_button:
		settings_button.text = _t("settings_btn")
	if feedback_button:
		feedback_button.text = _t("feedback_btn")
		feedback_button.tooltip_text = _t("feedback_tip")
	skip_button.text = _t("skip")
	if ready_room_button:
		var is_r := bool(_skate_room_ready.get(_player_name, false))
		ready_room_button.text = _t("ready_btn") if is_r else _t("unready_btn")
	if shuffle_room_button:
		shuffle_room_button.text = _t("shuffle_turn")
	if start_room_button:
		start_room_button.text = _t("start_match")
	lb_button.text = _t("lb_btn")
	if lock_button:
		lock_button.text = _t("lock_btn")
	_update_nick_button()
	_update_sound_button()
	_update_book_button()
	_update_sens_label()
	_apply_stance_text()
	_update_calibrate_text()
	_update_score_label()
	_update_mode_ui()

func _create_extras() -> void:
	if ResourceLoader.exists("res://game_extras.gd"):
		var extras_script := load("res://game_extras.gd")
		if extras_script != null:
			_extras = extras_script.new()
			_extras.name = "GameExtras"
			add_child(_extras)
			if _extras.has_method("bind_sensor") and sensor != null:
				_extras.bind_sensor(sensor)

	_flash_overlay = ColorRect.new()
	_flash_overlay.name = "FeedbackFlash"
	_flash_overlay.color = Color(1.0, 1.0, 1.0, 0.0)
	_flash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash_overlay)
	move_child(_flash_overlay, ui.get_index())
	_flash_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_combo_bar = PanelContainer.new()
	_combo_bar.name = "ComboBar"
	_combo_bar.clip_contents = true
	_combo_bar.visible = false
	vbox.add_child(_combo_bar)
	vbox.move_child(_combo_bar, score_label.get_index() + 1)

	_combo_fill = ColorRect.new()
	_combo_fill.name = "ComboFill"
	_combo_fill.color = COL_GOLD
	_combo_bar.add_child(_combo_fill)

	player_name_row = HBoxContainer.new()
	player_name_row.name = "PlayerNameRow"
	player_name_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(player_name_row)
	vbox.move_child(player_name_row, record_label.get_index() + 1)

	player_name_button = Button.new()
	player_name_button.name = "PlayerNameButton"
	player_name_button.clip_text = true
	player_name_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_name_row.add_child(player_name_button)
	nick_button = player_name_button

	info_label = Label.new()
	info_label.name = "InfoLabel"
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.visible = false
	vbox.add_child(info_label)
	vbox.move_child(info_label, player_name_row.get_index() + 1)

	var top_idx := top_row.get_index()
	vbox.remove_child(top_row)
	top_scroll = ScrollContainer.new()
	top_scroll.name = "TopScroll"
	top_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	top_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	top_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(top_scroll)
	vbox.move_child(top_scroll, top_idx)
	top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_scroll.add_child(top_row)

	book_button = Button.new()
	book_button.name = "BookButton"
	book_button.clip_text = false
	top_row.add_child(book_button)

	lb_button = Button.new()
	lb_button.name = "LeaderboardButton"
	lb_button.clip_text = false
	top_row.add_child(lb_button)

	lock_button = Button.new()
	lock_button.name = "LockButton"
	lock_button.clip_text = false
	top_row.add_child(lock_button)

	settings_button = Button.new()
	settings_button.name = "SettingsButton"
	settings_button.clip_text = false
	top_row.add_child(settings_button)
	top_row.move_child(settings_button, top_row.get_child_count() - 1)

	lang_button = Button.new()
	lang_button.name = "LangButton"
	lang_button.visible = false
	top_row.add_child(lang_button)
	if sound_button != null:
		sound_button.visible = false

	mode_row = HBoxContainer.new()
	mode_row.name = "ModeRow"
	vbox.add_child(mode_row)
	vbox.move_child(mode_row, button_row.get_index())

	mode_button = Button.new()
	mode_button.name = "ModeButton"
	mode_button.clip_text = true
	mode_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_row.add_child(mode_button)

	room_button = Button.new()
	room_button.name = "RoomButton"
	room_button.clip_text = true
	room_button.visible = false
	mode_row.add_child(room_button)

	ready_room_button = Button.new()
	ready_room_button.name = "ReadyRoomButton"
	ready_room_button.clip_text = true
	ready_room_button.visible = false
	mode_row.add_child(ready_room_button)

	shuffle_room_button = Button.new()
	shuffle_room_button.name = "ShuffleRoomButton"
	shuffle_room_button.clip_text = true
	shuffle_room_button.visible = false
	mode_row.add_child(shuffle_room_button)

	start_room_button = Button.new()
	start_room_button.name = "StartRoomButton"
	start_room_button.clip_text = true
	start_room_button.visible = false
	mode_row.add_child(start_room_button)

	skip_button = Button.new()
	skip_button.name = "SkipButton"
	skip_button.clip_text = true
	skip_button.visible = false
	mode_row.add_child(skip_button)

func _setup_background() -> void:
	_bg = TextureRect.new()
	_bg.name = "Background"
	var paths := [
		"res://assets/bg_concrete_1.jpeg",
		"res://assets/bg_concrete_2.jpeg",
		"res://assets/bg_concrete_3.jpeg",
		"res://assets/bg_concrete_1.jpg",
		"res://assets/bg_concrete_2.jpg",
		"res://assets/bg_concrete_3.jpg",
	]
	var available: Array[Texture2D] = []
	for p in paths:
		if ResourceLoader.exists(p):
			var tex := load(p) as Texture2D
			if tex != null:
				available.append(tex)
	if not available.is_empty():
		_bg.texture = available.pick_random()
	else:
		var fallback := GradientTexture2D.new()
		var g := Gradient.new()
		g.set_color(0, COL_BG_TOP)
		g.set_color(1, COL_BG_BOTTOM)
		fallback.gradient = g
		_bg.texture = fallback
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	move_child(_bg, 0)
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scrim := ColorRect.new()
	scrim.name = "BackgroundScrim"
	scrim.color = Color(0.03, 0.04, 0.09, 0.38)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg.add_child(scrim)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _make_knob(px: int) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, COL_ACCENT)
	g.set_color(1, Color(COL_ACCENT, 0.0))
	g.add_point(0.82, COL_ACCENT)
	g.add_point(0.92, Color(COL_ACCENT, 0.0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = px
	t.height = px
	return t

func _box(bg: Color, border: Color, radius: float, border_w: float, pad_x: float, pad_y: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(int(border_w * _ui))
	sb.set_corner_radius_all(int(radius * _ui))
	sb.content_margin_left = pad_x * _ui
	sb.content_margin_right = pad_x * _ui
	sb.content_margin_top = pad_y * _ui
	sb.content_margin_bottom = pad_y * _ui
	return sb

func _style_button(b: Button, bg: Color, border: Color, font_col: Color, font_size: int) -> void:
	b.add_theme_stylebox_override("normal", _box(bg, border, 18.0, 2.5, 10.0, 6.0))
	b.add_theme_stylebox_override("hover", _box(bg.lightened(0.12), border, 18.0, 2.5, 10.0, 6.0))
	b.add_theme_stylebox_override("pressed", _box(bg.darkened(0.25), border, 18.0, 2.5, 10.0, 6.0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", font_col)
	b.add_theme_color_override("font_hover_color", font_col)
	b.add_theme_color_override("font_pressed_color", font_col)
	b.add_theme_color_override("font_focus_color", font_col)
	b.add_theme_font_size_override("font_size", int(font_size * _ui))

func _style_label(l: Label, font_size: int, outline: int, color: Color) -> void:
	l.add_theme_font_size_override("font_size", int(font_size * _ui))
	l.add_theme_constant_override("outline_size", int(outline * _ui))
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_color_override("font_color", color)

func _apply_layout() -> void:
	var vp := get_viewport_rect().size
	var h_scale := vp.y / 960.0
	var w_scale := vp.x / REF_SIZE
	_ui = clampf(minf(w_scale, h_scale), 0.55, 2.2)

	var inset := _safe_insets()
	ui.add_theme_constant_override("margin_left", int(20.0 * _ui + inset.x))
	ui.add_theme_constant_override("margin_top", int(12.0 * _ui + inset.y))
	ui.add_theme_constant_override("margin_right", int(20.0 * _ui + inset.z))
	ui.add_theme_constant_override("margin_bottom", int(20.0 * _ui + inset.w))

	vbox.add_theme_constant_override("separation", int(6.0 * _ui))
	top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_theme_constant_override("separation", int(8.0 * _ui))
	mode_row.add_theme_constant_override("separation", int(10.0 * _ui))
	sens_row.add_theme_constant_override("separation", int(14.0 * _ui))
	button_row.add_theme_constant_override("separation", int(14.0 * _ui))

	if dev_button != null:
		dev_button.visible = false
	if sound_button != null:
		sound_button.visible = false
	if lang_button != null:
		lang_button.visible = false
	if sens_row != null:
		sens_row.visible = false

	_style_label(score_label, SCORE_FONT, 10, COL_TEXT)
	if _combo_bar:
		_combo_bar.custom_minimum_size = Vector2(0.0, 10.0 * _ui)
		_combo_bar.add_theme_stylebox_override("panel", _box(Color(1.0, 1.0, 1.0, 0.12), Color(1.0, 1.0, 1.0, 0.25), 5.0, 1.0, 0.0, 0.0))
	if _combo_fill:
		_combo_fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_style_label(record_label, RECORD_FONT, 5, COL_GOLD)
	_style_label(info_label, INFO_FONT, 6, COL_GOLD)
	_style_label(mode_label, MODE_FONT, 3, COL_MUTED)
	_style_label(debug_label, DEBUG_FONT, 5, Color("#ffe66d"))
	_style_label(sens_label, SENS_FONT, 4, COL_TEXT)
	mode_label.visible = show_mode_label

	var top_fs := int(TOP_BUTTON_FONT * _ui)
	_style_button(calibrate_button, COL_ACCENT, COL_ACCENT, Color("#1a1235"), BUTTON_FONT)
	_style_button(stance_button, COL_PANEL, COL_ACCENT, COL_TEXT, SMALL_BUTTON_FONT)
	_style_button(settings_button, COL_PANEL, COL_ACCENT, COL_TEXT, top_fs)
	if feedback_button != null:
		_style_button(feedback_button, COL_PANEL, COL_ACCENT, COL_TEXT, top_fs)
		feedback_button.custom_minimum_size = Vector2(96.0 * _ui, 56.0 * _ui)
	_style_button(book_button, COL_PANEL, COL_ACCENT, COL_TEXT, top_fs)
	_style_button(lb_button, COL_PANEL, COL_GOLD, COL_GOLD, top_fs)
	if player_name_button != null:
		_style_button(player_name_button, COL_PANEL, COL_ACCENT, COL_GOLD, PLAYER_FONT)
		player_name_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		player_name_button.custom_minimum_size = Vector2(0.0, 62.0 * _ui)
	_style_button(lock_button, COL_PANEL, COL_RED, COL_RED, top_fs)
	_style_button(mode_button, COL_PANEL, COL_GOLD, COL_GOLD, BUTTON_FONT)
	_style_button(room_button, COL_PANEL, COL_ACCENT, COL_ACCENT, SMALL_BUTTON_FONT)
	_style_button(ready_room_button, COL_PANEL, COL_GREEN, COL_GREEN, SMALL_BUTTON_FONT)
	_style_button(shuffle_room_button, COL_PANEL, COL_GOLD, COL_GOLD, SMALL_BUTTON_FONT)
	_style_button(start_room_button, COL_GREEN, COL_GREEN, Color("#102010"), SMALL_BUTTON_FONT)
	_style_button(skip_button, COL_PANEL, COL_MUTED, COL_TEXT, BUTTON_FONT)

	var top_h := 56.0 * _ui
	if top_scroll:
		top_scroll.custom_minimum_size = Vector2(0.0, top_h + 6.0 * _ui)
	book_button.custom_minimum_size = Vector2(215.0 * _ui, top_h)
	lb_button.custom_minimum_size = Vector2(138.0 * _ui, top_h)
	lock_button.custom_minimum_size = Vector2(124.0 * _ui, top_h)
	settings_button.custom_minimum_size = Vector2(68.0 * _ui, top_h)
	mode_button.custom_minimum_size = Vector2(0.0, MODE_BUTTON_HEIGHT * _ui)
	room_button.custom_minimum_size = Vector2(105.0 * _ui, MODE_BUTTON_HEIGHT * _ui)
	ready_room_button.custom_minimum_size = Vector2(108.0 * _ui, MODE_BUTTON_HEIGHT * _ui)
	shuffle_room_button.custom_minimum_size = Vector2(108.0 * _ui, MODE_BUTTON_HEIGHT * _ui)
	start_room_button.custom_minimum_size = Vector2(108.0 * _ui, MODE_BUTTON_HEIGHT * _ui)
	skip_button.custom_minimum_size = Vector2(130.0 * _ui, MODE_BUTTON_HEIGHT * _ui)
	stance_button.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT * _ui)
	calibrate_button.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT * _ui)

	var groove := StyleBoxFlat.new()
	groove.bg_color = Color(1.0, 1.0, 1.0, 0.15)
	groove.set_corner_radius_all(int(8.0 * _ui))
	groove.content_margin_top = 8.0 * _ui
	groove.content_margin_bottom = 8.0 * _ui
	var fill := groove.duplicate() as StyleBoxFlat
	fill.bg_color = COL_ACCENT
	sens_slider.add_theme_stylebox_override("slider", groove)
	sens_slider.add_theme_stylebox_override("grabber_area", fill)
	sens_slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	var knob := _make_knob(int(40.0 * _ui))
	sens_slider.add_theme_icon_override("grabber", knob)
	sens_slider.add_theme_icon_override("grabber_highlight", knob)
	sens_slider.custom_minimum_size = Vector2(0.0, SLIDER_HEIGHT * _ui)
	_style_label(trick_label, TRICK_FONT, 16, Color.WHITE)
	_style_label(points_label, POINTS_FONT, 8, COL_TEXT)
	points_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	trick_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _safe_insets() -> Vector4:
	if not (OS.has_feature("android") or OS.has_feature("ios")):
		return Vector4.ZERO
	var win_size := get_window().size
	var scr := DisplayServer.screen_get_size()
	if win_size.x <= 0 or win_size.y <= 0 or scr.x <= 0 or scr.y <= 0:
		return Vector4.ZERO
	var safe := DisplayServer.get_display_safe_area()
	var vp := get_viewport_rect().size
	var kx := vp.x / float(win_size.x)
	var ky := vp.y / float(win_size.y)
	return Vector4(
		maxf(0.0, float(safe.position.x)) * kx,
		maxf(0.0, float(safe.position.y)) * ky,
		maxf(0.0, float(scr.x - safe.end.x)) * kx,
		maxf(0.0, float(scr.y - safe.end.y)) * ky
	)

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	var loaded := cfg.load(SETTINGS_PATH) == OK
	if loaded and cfg.has_section_key("game", "lang"):
		_lang = clampi(int(cfg.get_value("game", "lang", Lang.EN)), 0, 1)
	else:
		_lang = _detect_device_lang()
		_lang_needs_save = true
	if not loaded:
		return
	sensitivity = clampf(float(cfg.get_value("game", "sensitivity", 0.5)), 0.0, 1.0)
	_stance = clampi(int(cfg.get_value("game", "stance", Stance.REGULAR)), 0, 5)
	_base_goofy = bool(cfg.get_value("game", "base_goofy", false))
	_sound_on = bool(cfg.get_value("game", "sound_on", true))
	_safety_ack = bool(cfg.get_value("game", "safety_ack", false))
	warn_every_launch = bool(cfg.get_value("game", "warn_every_launch", warn_every_launch))
	show_debug = bool(cfg.get_value("game", "dev_mode", show_debug))
	_player_name = str(cfg.get_value("online", "player_name", "")).strip_edges()
	_previous_player_names.clear()
	var prev_names = cfg.get_value("online", "previous_player_names", [])
	if prev_names is Array:
		for pn in prev_names:
			var clean_pn := str(pn).strip_edges()
			if not clean_pn.is_empty() and clean_pn != _player_name and not _previous_player_names.has(clean_pn):
				_previous_player_names.append(clean_pn)
	_skate_room_code = str(cfg.get_value("online", "skate_room_code", "")).strip_edges().to_upper()
	_best_mode[Mode.FREE] = maxi(0, int(cfg.get_value("records", "best_total", 0)))
	_best_mode[Mode.TIME_ATTACK] = maxi(0, int(cfg.get_value("records", "best_ta", 0)))
	_best_mode[Mode.CHALLENGE] = maxi(0, int(cfg.get_value("records", "best_challenge", 0)))
	_skate_wins = maxi(0, int(cfg.get_value("records", "skate_wins", 0)))
	_skate_losses = maxi(0, int(cfg.get_value("records", "skate_losses", 0)))
	_best_mode[Mode.SKATE] = _skate_wins
	_best_trick_pts = maxi(0, int(cfg.get_value("records", "best_trick_pts", 0)))
	_best_trick_name = str(cfg.get_value("records", "best_trick_name", ""))
	_total_tricks_done = maxi(0, int(cfg.get_value("records", "total_tricks_done", 0)))
	_clean_landings_done = maxi(0, int(cfg.get_value("records", "clean_landings_done", 0)))
	_trick_counts.clear()
	var tc = cfg.get_value("records", "trick_counts", {})
	if tc is Dictionary:
		for k in tc.keys():
			_trick_counts[str(k)] = maxi(0, int(tc[k]))
	_history.clear()
	var h = cfg.get_value("records", "history", [])
	if h is Array:
		for e in h:
			if e is Dictionary and e.has("n") and e.has("p"):
				_history.append({"n": str(e["n"]), "p": int(e["p"]), "tag": str(e.get("tag", ""))})
		while _history.size() > HISTORY_MAX:
			_history.pop_front()
	_unlocked.clear()
	var u = cfg.get_value("book", "unlocked", [])
	if u is Array:
		for n in u:
			if _catalog_pts.has(str(n)):
				_unlocked[str(n)] = true

func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("game", "lang", _lang)
	cfg.set_value("game", "sensitivity", sensitivity)
	cfg.set_value("game", "stance", _stance)
	cfg.set_value("game", "base_goofy", _base_goofy)
	cfg.set_value("game", "sound_on", _sound_on)
	cfg.set_value("game", "safety_ack", _safety_ack)
	cfg.set_value("game", "warn_every_launch", warn_every_launch)
	cfg.set_value("game", "dev_mode", _dev_mode)
	cfg.set_value("online", "player_name", _player_name)
	cfg.set_value("online", "previous_player_names", _previous_player_names)
	cfg.set_value("online", "skate_room_code", _skate_room_code)
	cfg.set_value("records", "best_total", _best_mode[Mode.FREE])
	cfg.set_value("records", "best_ta", _best_mode[Mode.TIME_ATTACK])
	cfg.set_value("records", "best_challenge", _best_mode[Mode.CHALLENGE])
	cfg.set_value("records", "skate_wins", _skate_wins)
	cfg.set_value("records", "skate_losses", _skate_losses)
	cfg.set_value("records", "best_trick_pts", _best_trick_pts)
	cfg.set_value("records", "best_trick_name", _best_trick_name)
	cfg.set_value("records", "total_tricks_done", _total_tricks_done)
	cfg.set_value("records", "clean_landings_done", _clean_landings_done)
	cfg.set_value("records", "trick_counts", _trick_counts)
	cfg.set_value("records", "history", _history)
	cfg.set_value("book", "unlocked", _unlocked.keys())
	cfg.save(SETTINGS_PATH)
	_lang_needs_save = false

func _fmt(n: int) -> String:
	var sep := "." if _lang == Lang.TR else ","
	var s := str(absi(n))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = sep + out
	return ("-" if n < 0 else "") + out

func _current_sensor_tag() -> String:
	return str(SENSOR_MODE_TAGS.get(sensor.mode_id(), "ACCEL"))

func _rarity_badge(base_points: int) -> String:
	if base_points >= 1800:
		return "[" + _t("rarity_legendary") + "]"
	if base_points >= 1200:
		return "[" + _t("rarity_epic") + "]"
	if base_points >= 700:
		return "[" + _t("rarity_rare") + "]"
	return "[" + _t("rarity_basic") + "]"

func _top_trick_summary() -> Dictionary:
	var best_k := "---"
	var best_c := 0
	for k in _trick_counts.keys():
		var c := int(_trick_counts[k])
		if c > best_c:
			best_c = c
			best_k = str(k)
	return {"name": best_k, "count": best_c}

func _trigger_screen_shake(strength: float = 4.5, duration: float = 0.24) -> void:
	if ui == null:
		return
	if _shake_tween:
		_shake_tween.kill()
	var inset := _safe_insets()
	var base_l := int(20.0 * _ui + inset.x)
	var base_r := int(20.0 * _ui + inset.z)
	var base_t := int(12.0 * _ui + inset.y)
	var base_b := int(20.0 * _ui + inset.w)
	var amp := maxf(2.0, strength * _ui)
	_shake_tween = create_tween()
	var steps := 6
	for i in steps:
		var decay := 1.0 - (float(i) / float(steps))
		var dx := int(round(randf_range(-amp, amp) * decay))
		var dy := int(round(randf_range(-amp, amp) * decay))
		_shake_tween.tween_callback(func():
			if is_instance_valid(ui):
				ui.add_theme_constant_override("margin_left", base_l + dx)
				ui.add_theme_constant_override("margin_right", base_r - dx)
				ui.add_theme_constant_override("margin_top", base_t + dy)
				ui.add_theme_constant_override("margin_bottom", base_b - dy)
		)
		_shake_tween.tween_interval(duration / float(steps))
	_shake_tween.tween_callback(func():
		if is_instance_valid(ui):
			ui.add_theme_constant_override("margin_left", base_l)
			ui.add_theme_constant_override("margin_right", base_r)
			ui.add_theme_constant_override("margin_top", base_t)
			ui.add_theme_constant_override("margin_bottom", base_b)
	)

func _trigger_feedback_flash(col: Color, peak_alpha: float = 0.16, duration: float = 0.26) -> void:
	if _flash_overlay == null:
		return
	if _flash_tween:
		_flash_tween.kill()
	_flash_overlay.color = Color(col.r, col.g, col.b, clampf(peak_alpha, 0.0, 0.45))
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash_overlay, "color:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _update_record_label() -> void:
	var lines: PackedStringArray = PackedStringArray()
	var rec_key := "rec_free"
	if _mode == Mode.TIME_ATTACK:
		rec_key = "rec_ta"
	elif _mode == Mode.CHALLENGE:
		rec_key = "rec_ch"
	elif _mode == Mode.SKATE:
		rec_key = "rec_skate"
	lines.append("%s: %s" % [_t(rec_key), _fmt(_best_mode[_mode])])
	if _best_trick_pts > 0:
		lines.append(_t("best_trick") % [_best_trick_name, _fmt(_best_trick_pts)])
	var clean_pct := int(round((float(_clean_landings_done) / float(_total_tricks_done)) * 100.0)) if _total_tricks_done > 0 else 0
	lines.append(_t("stats_line_1") % [_fmt(_total_tricks_done), clean_pct])
	var top_t := _top_trick_summary()
	lines.append(_t("stats_line_2") % [str(top_t["name"]), int(top_t["count"]), _skate_wins, _skate_losses])
	if _history.size() > 0:
		var recent: PackedStringArray = PackedStringArray()
		var start := maxi(0, _history.size() - 3)
		for i in range(_history.size() - 1, start - 1, -1):
			var h_item: Dictionary = _history[i]
			var h_txt := "%s +%s" % [str(h_item["n"]), _fmt(int(h_item["p"]))]
			var h_tag := str(h_item.get("tag", ""))
			if not h_tag.is_empty():
				h_txt += " [%s]" % h_tag
			recent.append(h_txt)
		lines.append(_t("last") + ": " + "  •  ".join(recent))
	record_label.text = "\n".join(lines)

func _unlocked_count() -> int:
	return _unlocked.size()

func _update_book_button() -> void:
	var un := _unlocked_count()
	var tot := _catalog.size()
	book_button.text = _t("book_btn") % [un, tot]
	book_button.tooltip_text = _t("book_tip") % [un, tot]

func _on_sensitivity_changed(value: float) -> void:
	sensitivity = value
	sensor.sensitivity = value
	_update_sens_label()

func _update_sens_label() -> void:
	sens_label.text = _t("sens") % int(round(sensitivity * 100.0))

func _on_stance_pressed() -> void:
	_stance = (_stance + 1) % STANCE_NAMES.size()
	_apply_stance()
	_save_settings()

func _apply_stance() -> void:
	if sensor == null:
		_apply_stance_text()
		return
	match _stance:
		Stance.REGULAR:
			_base_goofy = false
			sensor.mirrored = false
			sensor.set_stance_parts("REGULAR", "NONE")
		Stance.GOOFY:
			_base_goofy = true
			sensor.mirrored = true
			sensor.set_stance_parts("GOOFY", "NONE")
		Stance.SWITCH_REGULAR:
			_base_goofy = false
			sensor.mirrored = true
			sensor.set_stance_parts("REGULAR", "SWITCH")
		Stance.SWITCH_GOOFY:
			_base_goofy = true
			sensor.mirrored = false
			sensor.set_stance_parts("GOOFY", "SWITCH")
		Stance.FAKIE_REGULAR:
			_base_goofy = false
			sensor.mirrored = false
			sensor.set_stance_parts("REGULAR", "FAKIE")
		Stance.FAKIE_GOOFY:
			_base_goofy = true
			sensor.mirrored = true
			sensor.set_stance_parts("GOOFY", "FAKIE")
	_apply_stance_text()

func _apply_stance_text() -> void:
	stance_button.text = _t("stance") % STANCE_NAMES[_stance]

func _on_sound_pressed() -> void:
	_sound_on = not _sound_on
	if not _sound_on:
		_stop_sfx("whoosh")
	_update_sound_button()
	_save_settings()

func _update_sound_button() -> void:
	if sound_button != null:
		sound_button.text = _t("sound_on") if _sound_on else _t("sound_off")
		sound_button.tooltip_text = _t("sound_on_tip") if _sound_on else _t("sound_off_tip")

func _apply_dev_mode() -> void:
	debug_label.visible = _dev_mode

func _on_calibrate_pressed() -> void:
	_calibrating = true
	_update_calibrate_text()
	_update_info_label()
	sensor.calibrate()

func _on_calibration_finished() -> void:
	_calibrating = false
	_update_calibrate_text()
	_update_info_label()

func _update_calibrate_text() -> void:
	calibrate_button.text = _t("hold_still") if _calibrating else _t("calibrate")

func _show_settings_dialog() -> void:
	if _settings_open or _welcome_open or _book_open or _result_open or _nick_open or _lb_open:
		return
	_settings_open = true
	_settings_overlay = _new_overlay()
	var v := _dialog_body(_settings_overlay, _dialog_width(), COL_ACCENT)
	v.add_child(_make_label(_t("settings_title"), 48, COL_GOLD, 4))
	v.add_child(_make_label(_t("settings_sens_desc"), 24, COL_MUTED))
	var s_lbl := _make_label(_t("sens") % int(round(sensitivity * 100.0)), 28, COL_TEXT)
	v.add_child(s_lbl)
	var s_sl := HSlider.new()
	s_sl.min_value = 0.0
	s_sl.max_value = 1.0
	s_sl.step = 0.01
	s_sl.value = sensitivity
	s_sl.custom_minimum_size = Vector2(0.0, SLIDER_HEIGHT * _ui)
	s_sl.value_changed.connect(func(val: float):
		_on_sensitivity_changed(val)
		sens_slider.set_value_no_signal(val)
		s_lbl.text = _t("sens") % int(round(sensitivity * 100.0))
	)
	s_sl.drag_ended.connect(func(_c: bool): _save_settings())
	v.add_child(s_sl)
	var lang_btn := _make_button(_t("settings_lang_label") % ("TÜRKÇE (TR)" if _lang == Lang.TR else "ENGLISH (EN)"), false, SMALL_BUTTON_FONT, 86.0)
	lang_btn.pressed.connect(_on_lang_pressed)
	v.add_child(lang_btn)
	var sound_btn := _make_button(_t("settings_sound_label") % ("%s %s" % [_t("sound_on") if _sound_on else _t("sound_off"), _t("settings_on") if _sound_on else _t("settings_off")]), false, SMALL_BUTTON_FONT, 86.0)
	sound_btn.pressed.connect(func():
		_on_sound_pressed()
		sound_btn.text = _t("settings_sound_label") % ("%s %s" % [_t("sound_on") if _sound_on else _t("sound_off"), _t("settings_on") if _sound_on else _t("settings_off")])
	)
	v.add_child(sound_btn)
	var warn_btn := _make_button("%s: %s" % [_t("settings_warn_every"), _t("settings_on") if warn_every_launch else _t("settings_off")], false, SMALL_BUTTON_FONT, 86.0)
	warn_btn.pressed.connect(func():
		warn_every_launch = not warn_every_launch
		warn_btn.text = "%s: %s" % [_t("settings_warn_every"), _t("settings_on") if warn_every_launch else _t("settings_off")]
		_save_settings()
	)
	v.add_child(warn_btn)
	var dev_btn := _make_button("%s: %s" % [_t("settings_dev_mode"), _t("settings_on") if _dev_mode else _t("settings_off")], false, SMALL_BUTTON_FONT, 86.0)
	dev_btn.pressed.connect(func():
		_dev_mode = not _dev_mode
		show_debug = _dev_mode
		_apply_dev_mode()
		dev_btn.text = "%s: %s" % [_t("settings_dev_mode"), _t("settings_on") if _dev_mode else _t("settings_off")]
		_save_settings()
	)
	v.add_child(dev_btn)
	var cal_btn := _make_button(_t("calibrate"), false, SMALL_BUTTON_FONT, 86.0)
	cal_btn.pressed.connect(func():
		_close_settings_dialog()
		_on_calibrate_pressed()
	)
	v.add_child(cal_btn)
	var close_btn := _make_button(_t("close"), true, BUTTON_FONT, 100.0)
	close_btn.pressed.connect(_close_settings_dialog)
	v.add_child(close_btn)

func _close_settings_dialog() -> void:
	_settings_open = false
	if _settings_overlay:
		_settings_overlay.queue_free()
		_settings_overlay = null

func _make_label(text: String, font_size: int, color: Color, outline: int = 0, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", int(font_size * _ui))
	l.add_theme_color_override("font_color", color)
	if outline > 0:
		l.add_theme_constant_override("outline_size", int(outline * _ui))
		l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l

func _make_button(text: String, primary: bool, font_size: int, height: float = BUTTON_HEIGHT) -> Button:
	var b := Button.new()
	b.text = text
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0.0, height * _ui)
	if primary:
		_style_button(b, COL_ACCENT, COL_ACCENT, Color("#1a1235"), font_size)
	else:
		_style_button(b, COL_PANEL, COL_MUTED, COL_TEXT, font_size)
	return b

func _new_overlay(dim_alpha: float = 0.84) -> Control:
	var o := Control.new()
	o.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(o)
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.08, clampf(dim_alpha, 0.0, 1.0))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	o.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return o

func _dialog_width() -> float:
	return minf(get_viewport_rect().size.x * 0.9, 900.0 * _ui)

func _dialog_body(overlay: Control, width: float, border: Color = COL_ACCENT) -> VBoxContainer:
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, 0.0)
	panel.add_theme_stylebox_override("panel", _box(COL_DIALOG, border, 28.0, 4.0, 28.0, 26.0))
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(20.0 * _ui))
	panel.add_child(v)
	return v

func _update_nick_button() -> void:
	if nick_button != null:
		var display_name := _player_name if not _player_name.is_empty() else _t("player_unset")
		nick_button.text = "👤  " + (_t("player_line") % display_name)

func _talo_identify(username: String) -> void:
	if username.is_empty() or not has_node("/root/Talo"):
		return
	await Talo.players.identify("username", username)

func _is_retired_nickname(p_name: String) -> bool:
	var clean := p_name.strip_edges()
	return not clean.is_empty() and clean != _player_name and _previous_player_names.has(clean)

func _purge_stale_nickname_entries(entries: Array = [], names_to_remove: Array[String] = []) -> void:
	if not has_node("/root/Talo"):
		return
	var targets: Array[String] = []
	if names_to_remove.is_empty():
		for pn in _previous_player_names:
			if not pn.is_empty() and pn != _player_name and not targets.has(pn):
				targets.append(pn)
	else:
		for pn in names_to_remove:
			var clean_pn := str(pn).strip_edges()
			if not clean_pn.is_empty() and clean_pn != _player_name and not targets.has(clean_pn):
				targets.append(clean_pn)
	if targets.is_empty():
		return
	var lb = Talo.leaderboards
	var target_entries: Array = entries
	if target_entries.is_empty():
		for page_idx in 2:
			var opts = lb.GetEntriesOptions.new()
			opts.page = page_idx
			var res = await lb.get_entries(LEADERBOARD_NAME, opts)
			if res == null or not ("entries" in res):
				break
			target_entries.append_array(res.entries)
			if res.entries.size() < 50:
				break
	for entry in target_entries:
		if entry == null:
			continue
		var e_name := ""
		if entry.player_alias != null and not str(entry.player_alias.identifier).is_empty():
			e_name = str(entry.player_alias.identifier).strip_edges()
		if targets.has(e_name):
			if lb.has_method("delete_entry") and "id" in entry:
				await lb.delete_entry(LEADERBOARD_NAME, entry.id)
			elif lb.has_method("delete_entries") and entry.player_alias != null and "id" in entry.player_alias:
				await lb.delete_entries(LEADERBOARD_NAME, entry.player_alias.id)

func _submit_online_score(final_score: int) -> void:
	if final_score <= 0 or _player_name.is_empty() or not has_node("/root/Talo"):
		return
	if not _previous_player_names.is_empty():
		await _purge_stale_nickname_entries()
	if Talo.current_player == null:
		await _talo_identify(_player_name)
	await Talo.leaderboards.add_entry(LEADERBOARD_NAME, float(final_score))
	await _purge_stale_nickname_entries()

func _show_nickname_dialog() -> void:
	if _nick_open or _welcome_open or _book_open or _result_open or _lb_open:
		return
	_nick_open = true
	_nick_overlay = _new_overlay()
	var v := _dialog_body(_nick_overlay, _dialog_width(), COL_ACCENT)
	v.add_child(_make_label(_t("nick_title"), 48, COL_GOLD, 4))
	v.add_child(_make_label(_t("nick_body"), 28, COL_TEXT))
	var input := LineEdit.new()
	input.text = _player_name
	input.placeholder_text = _t("nick_placeholder")
	input.max_length = 15
	input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	input.custom_minimum_size = Vector2(0.0, 90.0 * _ui)
	input.add_theme_font_size_override("font_size", int(36 * _ui))
	input.add_theme_stylebox_override("normal", _box(Color(0, 0, 0, 0.4), COL_ACCENT, 16.0, 2.0, 16.0, 12.0))
	input.add_theme_stylebox_override("focus", _box(Color(0, 0, 0, 0.6), COL_GOLD, 16.0, 3.0, 16.0, 12.0))
	v.add_child(input)
	var err_lbl := _make_label("", 24, COL_RED)
	err_lbl.visible = false
	v.add_child(err_lbl)
	var save_btn := _make_button(_t("nick_save"), true, BUTTON_FONT, 100.0)
	save_btn.pressed.connect(func():
		var clean := input.text.strip_edges()
		if clean.length() < 3:
			err_lbl.text = _t("nick_invalid")
			err_lbl.visible = true
			return
		var old_name := _player_name
		var removed_names: Array[String] = []
		if not old_name.is_empty() and old_name != clean:
			if not _previous_player_names.has(old_name):
				_previous_player_names.append(old_name)
			removed_names.append(old_name)
		_previous_player_names.erase(clean)
		_player_name = clean
		_save_settings()
		_update_nick_button()
		_close_nickname_dialog()
		await _purge_stale_nickname_entries([], removed_names)
		await _talo_identify(_player_name)
		if _best_mode[Mode.TIME_ATTACK] > 0:
			await _submit_online_score(_best_mode[Mode.TIME_ATTACK])
	)
	v.add_child(save_btn)
	if not _player_name.is_empty():
		var cancel_btn := _make_button(_t("close"), false, SMALL_BUTTON_FONT, 80.0)
		cancel_btn.pressed.connect(_close_nickname_dialog)
		v.add_child(cancel_btn)

func _close_nickname_dialog() -> void:
	_nick_open = false
	if _nick_overlay:
		_nick_overlay.queue_free()
		_nick_overlay = null

func _show_leaderboard() -> void:
	if _lb_open or _welcome_open or _book_open or _result_open or _nick_open:
		return
	_lb_open = true
	_lb_overlay = _new_overlay()
	var inset := _safe_insets()
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lb_overlay.add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", int(20.0 * _ui + inset.x))
	m.add_theme_constant_override("margin_top", int(20.0 * _ui + inset.y))
	m.add_theme_constant_override("margin_right", int(20.0 * _ui + inset.z))
	m.add_theme_constant_override("margin_bottom", int(20.0 * _ui + inset.w))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box(COL_DIALOG, COL_GOLD, 28.0, 4.0, 20.0, 18.0))
	m.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", int(12.0 * _ui))
	panel.add_child(col)
	col.add_child(_make_label(_t("lb_title"), 42, COL_GOLD, 4))
	var rank_summary_lbl := _make_label("", 26, COL_ACCENT)
	rank_summary_lbl.visible = false
	col.add_child(rank_summary_lbl)
	var status_lbl := _make_label(_t("lb_loading"), 28, COL_MUTED)
	col.add_child(status_lbl)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", int(8.0 * _ui))
	scroll.add_child(list)
	var close := _make_button(_t("close"), true, BUTTON_FONT, 100.0)
	close.pressed.connect(_close_leaderboard)
	col.add_child(close)
	_fetch_leaderboard_entries(list, status_lbl, rank_summary_lbl)

func _fetch_leaderboard_entries(list: VBoxContainer, status_lbl: Label, rank_summary_lbl: Label = null) -> void:
	if not has_node("/root/Talo"):
		status_lbl.text = _t("lb_err")
		return
	if not _previous_player_names.is_empty():
		await _purge_stale_nickname_entries()
	if not is_instance_valid(list):
		return
	var all_entries: Array = []
	for page_idx in 2:
		var opts = Talo.leaderboards.GetEntriesOptions.new()
		opts.page = page_idx
		var res = await Talo.leaderboards.get_entries(LEADERBOARD_NAME, opts)
		if not is_instance_valid(list):
			return
		if res == null or not ("entries" in res):
			if page_idx == 0:
				status_lbl.text = _t("lb_err")
			return
		all_entries.append_array(res.entries)
		if res.entries.size() < 50:
			break
	var filtered_entries: Array = []
	for entry in all_entries:
		var p_name := "Player"
		if entry.player_alias != null and not str(entry.player_alias.identifier).is_empty():
			p_name = str(entry.player_alias.identifier).strip_edges()
		if _is_retired_nickname(p_name):
			continue
		filtered_entries.append(entry)
	if filtered_entries.is_empty():
		status_lbl.text = _t("lb_empty")
		return
	status_lbl.visible = false
	var count := mini(filtered_entries.size(), 100)
	var my_idx := -1
	for i in count:
		var entry = filtered_entries[i]
		var p_name := "Player"
		if entry.player_alias != null and not str(entry.player_alias.identifier).is_empty():
			p_name = str(entry.player_alias.identifier).strip_edges()
		if not _player_name.is_empty() and p_name == _player_name and my_idx == -1:
			my_idx = i
		list.add_child(_leaderboard_row(i + 1, p_name, int(entry.score)))
	if rank_summary_lbl != null and not _player_name.is_empty():
		rank_summary_lbl.visible = true
		if my_idx == -1:
			rank_summary_lbl.text = _t("lb_unranked")
		elif my_idx == 0:
			rank_summary_lbl.text = _t("lb_my_rank_top") % 1
		else:
			var above_pts := int(filtered_entries[my_idx - 1].score)
			var my_pts := int(filtered_entries[my_idx].score)
			rank_summary_lbl.text = _t("lb_my_rank_gap") % [my_idx + 1, _fmt(maxi(1, above_pts - my_pts + 1))]

func _leaderboard_row(rank: int, p_name: String, pts: int) -> Control:
	var is_me := (p_name == _player_name)
	var row := PanelContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var border := COL_GOLD if rank == 1 else (COL_ACCENT if is_me else Color(1.0, 1.0, 1.0, 0.15))
	var bg := Color(1.0, 0.84, 0.04, 0.14) if is_me else Color(1.0, 1.0, 1.0, 0.05)
	row.add_theme_stylebox_override("panel", _box(bg, border, 16.0, 2.0, 16.0, 12.0))
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", int(12.0 * _ui))
	row.add_child(h)
	var r_lbl := _make_label("#%d" % rank, BOOK_ROW_FONT, COL_GOLD if rank <= 3 else COL_MUTED, 0, HORIZONTAL_ALIGNMENT_LEFT)
	r_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	r_lbl.custom_minimum_size.x = 84.0 * _ui
	h.add_child(r_lbl)
	var n_lbl := _make_label(p_name, BOOK_ROW_FONT, COL_GOLD if is_me else COL_TEXT, 0, HORIZONTAL_ALIGNMENT_LEFT)
	n_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	n_lbl.clip_text = true
	n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(n_lbl)
	var p_lbl := _make_label(_fmt(pts), BOOK_ROW_FONT, COL_GOLD, 0, HORIZONTAL_ALIGNMENT_RIGHT)
	p_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	h.add_child(p_lbl)
	return row

func _close_leaderboard() -> void:
	_lb_open = false
	if _lb_overlay:
		_lb_overlay.queue_free()
		_lb_overlay = null

func _show_welcome() -> void:
	_welcome_open = true
	_welcome_overlay = _new_overlay()
	var v := _dialog_body(_welcome_overlay, _dialog_width(), COL_GOLD)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sp := Control.new()
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	var lb := _make_button("EN" if _lang == Lang.TR else "TR", false, SMALL_BUTTON_FONT, 56.0)
	lb.size_flags_horizontal = Control.SIZE_SHRINK_END
	lb.custom_minimum_size = Vector2(90.0 * _ui, 56.0 * _ui)
	lb.pressed.connect(_on_lang_pressed)
	top.add_child(lb)
	v.add_child(top)
	v.add_child(_make_label(_t("warn_title"), DIALOG_TITLE_FONT, COL_GOLD, 6))
	v.add_child(_make_label(_t("warn_body"), DIALOG_BODY_FONT, COL_TEXT))
	var ok := _make_button(_t("warn_ok"), true, DIALOG_BUTTON_FONT, 130.0)
	ok.pressed.connect(_on_welcome_ok)
	v.add_child(ok)

func _on_welcome_ok() -> void:
	_welcome_open = false
	_safety_ack = true
	_save_settings()
	if _welcome_overlay:
		_welcome_overlay.queue_free()
		_welcome_overlay = null
	if _player_name.is_empty():
		_show_nickname_dialog()
	else:
		_talo_identify(_player_name)

func _accel_only_note_for_trick(trick_name: String) -> String:
	if sensor == null or not sensor.has_method("is_trick_supported_in_current_mode"):
		return ""
	if sensor.mode_id() == 3 and not sensor.is_trick_supported_in_current_mode(trick_name):
		return _t("accel_only_req")
	return ""

func _show_book() -> void:
	if _book_open or _welcome_open or _result_open or _nick_open or _lb_open:
		return
	_book_open = true
	_book_overlay = _new_overlay()
	var inset := _safe_insets()
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_overlay.add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", int(20.0 * _ui + inset.x))
	m.add_theme_constant_override("margin_top", int(20.0 * _ui + inset.y))
	m.add_theme_constant_override("margin_right", int(20.0 * _ui + inset.z))
	m.add_theme_constant_override("margin_bottom", int(20.0 * _ui + inset.w))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box(COL_DIALOG, COL_ACCENT, 28.0, 4.0, 20.0, 18.0))
	m.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", int(12.0 * _ui))
	panel.add_child(col)
	col.add_child(_make_label(_t("book_title"), 48, COL_GOLD, 4))
	col.add_child(_make_label(_t("book_progress") % [_unlocked_count(), _catalog.size()], 28, COL_MUTED))
	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", int(10.0 * _ui))
	col.add_child(filter_row)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", int(8.0 * _ui))
	scroll.add_child(list)
	var filter_buttons: Array[Button] = []
	var filter_keys := ["book_filter_all", "book_filter_unlocked", "book_filter_locked"]
	var rebuild_book_list := func():
		for child in list.get_children():
			child.queue_free()
		var shown := 0
		for e in _catalog:
			var t_name := str(e[0])
			var t_pts := int(e[1])
			var is_un := _unlocked.has(t_name)
			if _book_filter == 1 and not is_un:
				continue
			if _book_filter == 2 and is_un:
				continue
			list.add_child(_book_row(t_name, t_pts))
			shown += 1
		if shown == 0:
			list.add_child(_make_label(_t("book_empty_filter"), BOOK_ROW_FONT, COL_MUTED))
		for idx in filter_buttons.size():
			var active := (idx == _book_filter)
			_style_button(filter_buttons[idx], COL_ACCENT if active else COL_PANEL, COL_GOLD if active else COL_MUTED, Color("#1a1235") if active else COL_TEXT, SMALL_BUTTON_FONT)
	for idx in filter_keys.size():
		var f_btn := _make_button(_t(filter_keys[idx]), idx == _book_filter, SMALL_BUTTON_FONT, 72.0)
		var target_filter := idx
		f_btn.pressed.connect(func():
			_book_filter = target_filter
			rebuild_book_list.call()
		)
		filter_row.add_child(f_btn)
		filter_buttons.append(f_btn)
	rebuild_book_list.call()
	var close := _make_button(_t("close"), true, BUTTON_FONT, 100.0)
	close.pressed.connect(_close_book)
	col.add_child(close)

func _book_row(trick_name: String, pts: int) -> Control:
	var unlocked := _unlocked.has(trick_name)
	var req_note := _accel_only_note_for_trick(trick_name)
	var row := PanelContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var border := _tier_color(pts) if unlocked else Color(1.0, 1.0, 1.0, 0.18)
	var bg := Color(1.0, 1.0, 1.0, 0.07) if unlocked else Color(1.0, 1.0, 1.0, 0.03)
	row.add_theme_stylebox_override("panel", _box(bg, border, 16.0, 2.0, 16.0, 12.0))
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(h)
	var name_text := trick_name if unlocked else (_t("book_locked_item") % trick_name)
	if not req_note.is_empty():
		name_text += "  (%s)" % req_note
	var n := _make_label(name_text, BOOK_ROW_FONT, COL_TEXT if unlocked else COL_MUTED, 0, HORIZONTAL_ALIGNMENT_LEFT)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(n)
	var pts_text := ("+%s" % _fmt(pts)) if unlocked else "—"
	h.add_child(_make_label(pts_text, BOOK_ROW_FONT, COL_GOLD if unlocked else COL_MUTED, 0, HORIZONTAL_ALIGNMENT_RIGHT))
	return row

func _close_book() -> void:
	_book_open = false
	if _book_overlay:
		_book_overlay.queue_free()
		_book_overlay = null

func _on_mode_pressed() -> void:
	if not _gameplay_enabled():
		return
	_set_mode((_mode + 1) % 4)

func _set_mode(m: int) -> void:
	if _mode == Mode.SKATE and m != Mode.SKATE:
		_leave_skate_lobby()
	_mode = m
	score = 0
	combo = 0
	_last_trick_ms = -100000
	_total_record_announced = false
	_ta_running = false
	_challenge_target = ""
	_skate_state = 0
	_skate_winner_name = ""
	_skate_defender_player = ""
	_skate_last_warn_sec = 0
	_skate_heartbeat_timer = 0.0
	_skate_rematch_pending = false
	_skate_reconnect_waiting = false
	_skate_reconnect_opp = ""
	_skate_reconnect_timer = 0.0
	_skate_opp_in_bg = false
	_reset_skate_match_stats()
	if _tween:
		_tween.kill()
	trick_label.visible = false
	match _mode:
		Mode.TIME_ATTACK:
			_ta_time_left = TA_DURATION
			_ta_running = true
		Mode.CHALLENGE:
			_pick_target()
		Mode.SKATE:
			_start_online_skate_search()
	_update_score_label()
	_update_mode_ui()

func _reset_skate_match_stats() -> void:
	_skate_tricks_set = 0
	_skate_tricks_defended = 0
	_skate_letters_given = 0
	_skate_letters_taken = 0

func _update_mode_ui() -> void:
	mode_button.text = _t("mode_btn") % _t(MODE_KEYS[_mode])
	room_button.visible = (_mode == Mode.SKATE)
	if room_button.visible:
		var r_txt := _skate_room_code if not _skate_room_code.is_empty() else _t("skate_room_public")
		room_button.text = _t("skate_room_btn") % r_txt
	var in_room_lobby := (_mode == Mode.SKATE and not _skate_room_code.is_empty() and not _skate_room_started and _skate_room_members.size() >= 2)
	ready_room_button.visible = in_room_lobby
	if ready_room_button.visible:
		var is_r := bool(_skate_room_ready.get(_player_name, false))
		ready_room_button.text = _t("ready_btn") if is_r else _t("unready_btn")
		_style_button(ready_room_button, COL_GREEN if is_r else COL_PANEL, COL_GREEN if is_r else COL_MUTED, Color("#102010") if is_r else COL_TEXT, SMALL_BUTTON_FONT)
	var all_ready := _all_room_members_ready()
	shuffle_room_button.visible = in_room_lobby
	start_room_button.visible = in_room_lobby and all_ready
	skip_button.visible = (_mode == Mode.CHALLENGE) or (_mode == Mode.SKATE and _skate_state == 3 and not _skate_reconnect_waiting)
	info_label.visible = _calibrating or _app_paused or (_mode != Mode.FREE) or (sensor.mode_id() == 0) or (sensor.mode_id() == 3)
	_update_info_label()
	_update_record_label()

func _update_info_label() -> void:
	if _calibrating:
		info_label.text = _t("calibrating_hint")
		info_label.add_theme_color_override("font_color", COL_ACCENT)
		return
	if _mode == Mode.TIME_ATTACK:
		var p_suffix := _t("paused_note") if _app_paused else ""
		info_label.text = (_t("time") % ceili(_ta_time_left)) + p_suffix
		info_label.add_theme_color_override("font_color", COL_RED if _ta_time_left <= 10.0 else COL_GOLD)
	elif _mode == Mode.CHALLENGE:
		info_label.text = _t("target") % _challenge_target
		info_label.add_theme_color_override("font_color", COL_GOLD)
	elif _mode == Mode.SKATE:
		var p_str := _skate_letters_str(_skate_player_letters)
		var o_str := _skate_letters_str(_skate_opp_letters)
		var turn_who := _skate_active_turn_player if not _skate_active_turn_player.is_empty() else _skate_opp_name
		var roster_line := _format_room_roster_summary()
		if _app_paused:
			info_label.text = (_t("time") % ceili(maxf(0.0, _skate_timer))) + _t("paused_note")
			info_label.add_theme_color_override("font_color", COL_GOLD)
			return
		if _skate_reconnect_waiting:
			info_label.text = _t("skate_reconnect_wait") % [_skate_reconnect_opp, ceili(_skate_reconnect_timer)]
			if not roster_line.is_empty():
				info_label.text += "\n" + roster_line
			info_label.add_theme_color_override("font_color", COL_RED)
			return
		match _skate_state:
			1:
				if _skate_room_code.is_empty():
					info_label.text = _t("skate_searching") % ceili(_skate_timer)
				else:
					info_label.text = _t("skate_searching_room") % [_skate_room_code, maxi(1, _skate_room_members.size())]
				if not roster_line.is_empty():
					info_label.text += "\n" + roster_line
				info_label.add_theme_color_override("font_color", COL_GOLD)
			2:
				info_label.text = _t("skate_wait_opp") % [p_str, _skate_opp_name, o_str, turn_who]
				if _skate_opp_in_bg:
					info_label.text += "\n" + (_t("skate_opp_bg") % _skate_opp_name)
				if not roster_line.is_empty():
					info_label.text += "\n" + roster_line
				info_label.add_theme_color_override("font_color", COL_MUTED)
			3:
				var rem := ceili(_skate_timer)
				var def_key := "skate_defend_urgent" if rem <= 3 else "skate_defend"
				info_label.text = _t(def_key) % [p_str, _skate_opp_name, o_str, _skate_target, rem]
				if not roster_line.is_empty():
					info_label.text += "\n" + roster_line
				info_label.add_theme_color_override("font_color", COL_RED if _skate_timer <= 5.0 else COL_GOLD)
			4:
				info_label.text = _t("skate_attack") % [p_str, _skate_opp_name, o_str]
				if not roster_line.is_empty():
					info_label.text += "\n" + roster_line
				info_label.add_theme_color_override("font_color", COL_GREEN)
	else:
		var sm: int = sensor.mode_id()
		if sm == 0:
			info_label.text = _t("sensor_probing_hint")
			info_label.add_theme_color_override("font_color", COL_MUTED)
		elif sm == 3:
			info_label.text = _t("sensor_accel_hint")
			info_label.add_theme_color_override("font_color", COL_ACCENT)

func _pick_target() -> void:
	var pool: Array = []
	for e in _catalog:
		var p := int(e[1])
		if p >= 300 and p <= 1200 and str(e[0]) != _challenge_target:
			pool.append(str(e[0]))
	_challenge_target = "KICKFLIP" if pool.is_empty() else str(pool.pick_random())
	_update_info_label()

func _on_skip_pressed() -> void:
	if not _gameplay_enabled():
		return
	if _mode == Mode.CHALLENGE:
		_pick_target()
	elif _mode == Mode.SKATE and _skate_state == 3 and not _skate_reconnect_waiting:
		_on_skate_player_missed()

func _on_toggle_room_ready_pressed() -> void:
	if not _gameplay_enabled() or _mode != Mode.SKATE or _skate_room_code.is_empty() or _skate_room_started:
		return
	var cur_ready := bool(_skate_room_ready.get(_player_name, false))
	_skate_room_ready[_player_name] = not cur_ready
	_send_skate_packet({"t": "READY_STATE", "m": _skate_match_id, "from": _player_name, "room": _skate_room_code, "ready": _skate_room_ready})
	_update_mode_ui()
	_play_sfx("pop")

func _all_room_members_ready() -> bool:
	if _skate_turn_order.size() < 2:
		return false
	for m_name in _skate_turn_order:
		if not bool(_skate_room_ready.get(m_name, false)):
			return false
	return true

func _on_shuffle_room_turn_pressed() -> void:
	if not _gameplay_enabled() or _mode != Mode.SKATE or _skate_room_code.is_empty() or _skate_room_started:
		return
	_rebuild_multi_turn_order()
	if _skate_turn_order.size() < 2:
		return
	var alive := _active_non_eliminated_members()
	var pool := alive if alive.size() > 0 else _skate_turn_order
	_skate_active_turn_player = pool[randi() % pool.size()]
	_send_skate_packet({"t": "SHUFFLE", "m": _skate_match_id, "from": _player_name, "room": _skate_room_code, "turn": _skate_active_turn_player})
	_broadcast_room_state_sync()
	_update_mode_ui()
	_play_sfx("pop")

func _on_start_room_match_pressed() -> void:
	if not _gameplay_enabled() or _mode != Mode.SKATE or _skate_room_code.is_empty():
		return
	_rebuild_multi_turn_order()
	if _skate_turn_order.size() < 2 or not _all_room_members_ready():
		return
	var first_turn := _skate_active_turn_player if _skate_turn_order.has(_skate_active_turn_player) else _skate_turn_order[0]
	_activate_room_match(first_turn)
	_send_skate_packet({"t": "MATCH_START", "m": _skate_match_id, "from": _player_name, "room": _skate_room_code, "members": _skate_room_members, "ready": _skate_room_ready, "turn": first_turn})
	_broadcast_room_state_sync()

func _activate_room_match(first_turn: String) -> void:
	_reset_skate_match_stats()
	_skate_reconnect_waiting = false
	_skate_reconnect_opp = ""
	_skate_reconnect_timer = 0.0
	_skate_room_started = true
	_skate_is_live = true
	_skate_winner_name = ""
	_skate_defender_player = ""
	_skate_last_warn_sec = 0
	_skate_player_letters = 0
	_skate_opp_letters = 0
	_skate_target = ""
	if _skate_match_id.is_empty():
		_skate_match_id = "ROOM_" + _skate_room_code
	_reset_room_member_letters()
	_skate_active_turn_player = first_turn if not first_turn.is_empty() else _player_name
	_skate_state = 4 if _skate_active_turn_player == _player_name else 2
	_update_mode_ui()
	_play_sfx("success")
	_vibrate(60)

func _broadcast_room_state_sync() -> void:
	if _skate_room_code.is_empty():
		return
	_send_skate_packet({
		"t": "STATE_SYNC",
		"m": _skate_match_id,
		"from": _player_name,
		"room": _skate_room_code,
		"members": _skate_room_members,
		"ready": _skate_room_ready,
		"letters": _skate_member_letters,
		"started": _skate_room_started,
		"turn": _skate_active_turn_player,
		"defender": _skate_defender_player,
		"trick": _skate_target
	})

func _generate_room_code() -> String:
	const CHARS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var code := ""
	for i in 4:
		code += CHARS[randi() % CHARS.length()]
	return code

func _close_private_room_if_any() -> void:
	_skate_room_members.clear()
	_skate_room_ready.clear()
	_skate_turn_order.clear()
	_skate_member_letters.clear()
	_skate_active_turn_player = ""
	_skate_defender_player = ""
	_skate_room_started = false
	if not _skate_room_code.is_empty():
		_skate_room_code = ""
		_save_settings()
	_update_mode_ui()

func _reset_room_member_letters() -> void:
	_skate_member_letters.clear()
	for m_name in _skate_turn_order:
		_skate_member_letters[m_name] = 0
	if not _player_name.is_empty() and not _skate_member_letters.has(_player_name):
		_skate_member_letters[_player_name] = 0

func _get_member_letters(m_name: String) -> int:
	if m_name == _player_name:
		return _skate_player_letters
	return int(_skate_member_letters.get(m_name, 0))

func _set_member_letters(m_name: String, count: int) -> void:
	var clamped := clampi(count, 0, 5)
	_skate_member_letters[m_name] = clamped
	if m_name == _player_name:
		_skate_player_letters = clamped

func _active_non_eliminated_members() -> Array[String]:
	var alive: Array[String] = []
	for m_name in _skate_turn_order:
		if _get_member_letters(m_name) < 5:
			alive.append(m_name)
	return alive

func _format_room_roster_summary() -> String:
	if _skate_room_code.is_empty() or _skate_turn_order.is_empty():
		return ""
	var parts: PackedStringArray = PackedStringArray()
	for m_name in _skate_turn_order:
		var l_count := _get_member_letters(m_name)
		var l_txt := _skate_letters_str(l_count)
		var tag := ""
		if l_count >= 5:
			tag = " [ELENDİ]" if _lang == Lang.TR else " [OUT]"
		elif not _skate_room_started:
			var r_ok := bool(_skate_room_ready.get(m_name, false))
			tag = (" [HAZIR]" if r_ok else " [BEKLİYOR]") if _lang == Lang.TR else (" [READY]" if r_ok else " [WAIT]")
		else:
			if _skate_state == 3 and _skate_defender_player == m_name:
				tag = " [SAVUNMA]" if _lang == Lang.TR else " [DEF]"
			elif _skate_active_turn_player == m_name:
				tag = " [HAREKET]" if _lang == Lang.TR else " [TRICK]"
			else:
				tag = " [BEKLE]" if _lang == Lang.TR else " [WAIT]"
		parts.append("%s: %s%s" % [m_name, l_txt, tag])
	return "  |  ".join(parts)

func _rebuild_multi_turn_order() -> void:
	var ordered: Array[String] = []
	if not _player_name.is_empty():
		ordered.append(_player_name)
	for m_name in _skate_room_members:
		if not m_name.is_empty() and not ordered.has(m_name):
			ordered.append(m_name)
	_skate_turn_order = ordered
	for m_name in _skate_turn_order:
		if not _skate_member_letters.has(m_name):
			_skate_member_letters[m_name] = 0
		if not _skate_room_ready.has(m_name):
			_skate_room_ready[m_name] = false
	if _skate_turn_order.size() >= 2:
		var alive := _active_non_eliminated_members()
		if _skate_active_turn_player.is_empty() or not alive.has(_skate_active_turn_player):
			_skate_active_turn_player = alive[0] if alive.size() > 0 else _skate_turn_order[0]
		if _skate_room_started:
			if _skate_active_turn_player == _player_name and _skate_state != 3:
				_skate_state = 4
			elif _skate_state != 3:
				_skate_state = 2
	else:
		_skate_state = 1
	var others: PackedStringArray = PackedStringArray()
	for n in _skate_turn_order:
		if n != _player_name:
			others.append(n)
	_skate_opp_name = ", ".join(others) if others.size() > 0 else "GHOST_PRO"

func _advance_multi_turn(setter_name: String) -> String:
	var alive := _active_non_eliminated_members()
	if alive.is_empty():
		return _player_name
	if alive.size() == 1:
		return alive[0]
	var idx := _skate_turn_order.find(setter_name)
	if idx == -1:
		return alive[0]
	for offset in range(1, _skate_turn_order.size() + 1):
		var candidate := _skate_turn_order[(idx + offset) % _skate_turn_order.size()]
		if alive.has(candidate):
			return candidate
	return alive[0]

func _show_room_dialog() -> void:
	if _room_dialog_open or _mode != Mode.SKATE:
		return
	if _skate_prompt_open:
		_close_skate_prompt()
	_room_dialog_open = true
	_room_dialog_overlay = _new_overlay()
	var v := _dialog_body(_room_dialog_overlay, _dialog_width(), COL_ACCENT)
	v.add_child(_make_label(_t("skate_room_title"), 44, COL_GOLD, 4))
	v.add_child(_make_label(_t("skate_room_body"), 28, COL_TEXT))
	var input := LineEdit.new()
	input.text = _skate_room_code
	input.placeholder_text = _t("skate_room_placeholder")
	input.max_length = 8
	input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	input.custom_minimum_size = Vector2(0.0, 90.0 * _ui)
	input.add_theme_font_size_override("font_size", int(36 * _ui))
	input.add_theme_stylebox_override("normal", _box(Color(0, 0, 0, 0.4), COL_ACCENT, 16.0, 2.0, 16.0, 12.0))
	input.add_theme_stylebox_override("focus", _box(Color(0, 0, 0, 0.6), COL_GOLD, 16.0, 3.0, 16.0, 12.0))
	v.add_child(input)
	var status_lbl := _make_label("", 24, COL_GREEN)
	status_lbl.visible = false
	v.add_child(status_lbl)
	var helper_row := HBoxContainer.new()
	helper_row.add_theme_constant_override("separation", int(12.0 * _ui))
	var gen_btn := _make_button(_t("skate_room_gen"), false, SMALL_BUTTON_FONT, 82.0)
	gen_btn.pressed.connect(func():
		input.text = _generate_room_code()
		status_lbl.visible = false
	)
	helper_row.add_child(gen_btn)
	var copy_btn := _make_button(_t("skate_room_copy"), false, SMALL_BUTTON_FONT, 82.0)
	copy_btn.pressed.connect(func():
		var code_to_copy := input.text.strip_edges().to_upper()
		if code_to_copy.is_empty():
			code_to_copy = _generate_room_code()
			input.text = code_to_copy
		DisplayServer.clipboard_set(code_to_copy)
		status_lbl.text = _t("skate_room_copied") % code_to_copy
		status_lbl.visible = true
	)
	helper_row.add_child(copy_btn)
	var pub_btn := _make_button(_t("skate_room_clear"), false, SMALL_BUTTON_FONT, 82.0)
	pub_btn.pressed.connect(func():
		input.text = ""
		status_lbl.visible = false
	)
	helper_row.add_child(pub_btn)
	v.add_child(helper_row)
	var join_btn := _make_button(_t("skate_room_join"), true, BUTTON_FONT, 100.0)
	join_btn.pressed.connect(func():
		var clean_code := input.text.strip_edges().to_upper()
		_close_room_dialog()
		_apply_room_code(clean_code)
	)
	v.add_child(join_btn)
	var cancel_btn := _make_button(_t("close"), false, SMALL_BUTTON_FONT, 80.0)
	cancel_btn.pressed.connect(_close_room_dialog)
	v.add_child(cancel_btn)

func _close_room_dialog() -> void:
	_room_dialog_open = false
	if _room_dialog_overlay:
		_room_dialog_overlay.hide()
		_room_dialog_overlay.queue_free()
		_room_dialog_overlay = null

func _apply_room_code(new_code: String) -> void:
	if not _skate_room_code.is_empty() or (_skate_is_live and not _skate_match_id.is_empty()):
		_send_skate_packet({"t": "LEAVE", "m": _skate_match_id, "from": _player_name, "room": _skate_room_code})
	_skate_room_code = new_code
	_save_settings()
	_skate_room_members.clear()
	_skate_room_ready.clear()
	_skate_turn_order.clear()
	_skate_member_letters.clear()
	_skate_active_turn_player = ""
	_skate_defender_player = ""
	_skate_winner_name = ""
	_skate_room_started = false
	_skate_reconnect_waiting = false
	_skate_reconnect_opp = ""
	_skate_reconnect_timer = 0.0
	_skate_opp_in_bg = false
	if not _skate_room_code.is_empty() and not _player_name.is_empty():
		_skate_room_members.append(_player_name)
		_skate_room_ready[_player_name] = false
		_skate_member_letters[_player_name] = 0
	_skate_is_live = false
	_skate_match_id = ""
	_skate_player_letters = 0
	_skate_opp_letters = 0
	_skate_target = ""
	_skate_state = 1
	_skate_timer = SKATE_MATCH_WAIT if _skate_room_code.is_empty() else 0.0
	_update_mode_ui()
	if _skate_channel_id != -1:
		_send_skate_packet({"t": "SEEK", "from": _player_name, "room": _skate_room_code})
	else:
		_start_online_skate_search()

func _connect_talo_channels() -> void:
	if not has_node("/root/Talo"):
		return
	if Talo.channels.has_signal("message_received"):
		if not Talo.channels.message_received.is_connected(_on_talo_channel_msg):
			Talo.channels.message_received.connect(_on_talo_channel_msg)

func _skate_letters_str(count: int) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for i in range(5):
		parts.append(SKATE_LETTERS[i] if i < count else "·")
	return " ".join(parts)

func _start_online_skate_search() -> void:
	_reset_skate_match_stats()
	_skate_player_letters = 0
	_skate_opp_letters = 0
	_skate_is_live = false
	_skate_match_id = ""
	_skate_opp_name = "GHOST_PRO"
	_skate_room_members.clear()
	_skate_room_ready.clear()
	_skate_turn_order.clear()
	_skate_member_letters.clear()
	_skate_active_turn_player = ""
	_skate_defender_player = ""
	_skate_winner_name = ""
	_skate_room_started = false
	_skate_reconnect_waiting = false
	_skate_reconnect_opp = ""
	_skate_reconnect_timer = 0.0
	_skate_opp_in_bg = false
	_skate_target = ""
	_skate_state = 1
	_skate_timer = SKATE_MATCH_WAIT if _skate_room_code.is_empty() else 0.0
	_skate_rematch_pending = false
	skip_button.visible = false
	_update_info_label()
	if not has_node("/root/Talo"):
		if _skate_room_code.is_empty():
			_show_skate_fallback_prompt()
		return
	if _skate_searching_busy:
		return
	_skate_searching_busy = true
	if _player_name.is_empty():
		_player_name = "Skater" + str(randi() % 900 + 100)
		_update_nick_button()
	if not _skate_room_code.is_empty() and not _skate_room_members.has(_player_name):
		_skate_room_members.append(_player_name)
		_skate_room_ready[_player_name] = false
		_skate_member_letters[_player_name] = 0
	if Talo.current_player == null:
		await _talo_identify(_player_name)
	var channels = await Talo.channels.get_channels()
	_skate_searching_busy = false
	if _mode != Mode.SKATE or _skate_state != 1:
		return
	if channels != null and "channels" in channels:
		for ch in channels.channels:
			if str(ch.name) == SKATE_CHANNEL_NAME:
				_skate_channel_id = int(ch.id)
				break
	if _skate_channel_id != -1:
		await Talo.channels.join(_skate_channel_id)
		_send_skate_packet({"t": "SEEK", "from": _player_name, "room": _skate_room_code})

func _leave_skate_lobby() -> void:
	if _skate_is_live and not _skate_match_id.is_empty():
		_send_skate_packet({"t": "LEAVE", "m": _skate_match_id, "from": _player_name, "room": _skate_room_code})
	elif not _skate_room_code.is_empty():
		_send_skate_packet({"t": "LEAVE", "m": "", "from": _player_name, "room": _skate_room_code})
	if _skate_channel_id != -1 and has_node("/root/Talo"):
		Talo.channels.leave(_skate_channel_id)
	_skate_searching_busy = false
	_skate_is_live = false
	_skate_match_id = ""
	_skate_rematch_pending = false
	_skate_reconnect_waiting = false
	_skate_reconnect_opp = ""
	_skate_reconnect_timer = 0.0
	_skate_opp_in_bg = false
	_close_private_room_if_any()

func _send_skate_packet(data: Dictionary) -> void:
	if _skate_channel_id != -1 and has_node("/root/Talo"):
		Talo.channels.send_message(_skate_channel_id, JSON.stringify(data))

func _begin_reconnect_grace(opp_name: String) -> void:
	if _skate_reconnect_waiting or _result_open or _mode != Mode.SKATE:
		return
	_skate_reconnect_waiting = true
	_skate_reconnect_opp = opp_name if not opp_name.is_empty() else _skate_opp_name
	_skate_reconnect_timer = SKATE_RECONNECT_GRACE_SEC
	_skate_prev_state_before_dc = _skate_state
	_skate_prev_timer_before_dc = _skate_timer
	_update_mode_ui()

func _resolve_reconnect_success(opp_name: String) -> void:
	if not _skate_reconnect_waiting:
		return
	_skate_reconnect_waiting = false
	_skate_reconnect_opp = ""
	_skate_reconnect_timer = 0.0
	if _skate_prev_state_before_dc != 0:
		_skate_state = _skate_prev_state_before_dc
		_skate_timer = maxf(4.0, _skate_prev_timer_before_dc)
	_show_trick(_t("skate_reconnected") % opp_name, 1100, 0, 0.0, false, PackedStringArray())
	_update_mode_ui()
	_play_sfx("pop")

func _on_talo_channel_msg(_channel, sender_alias, message: String) -> void:
	var sender_name := str(sender_alias.identifier) if sender_alias != null else ""
	if sender_name == _player_name or sender_name.is_empty():
		return
	var parsed = JSON.parse_string(message)
	if not (parsed is Dictionary):
		return
	var msg_type := str(parsed.get("t", ""))
	var m_id := str(parsed.get("m", ""))
	var to_name := str(parsed.get("to", ""))
	var pkt_room := str(parsed.get("room", ""))
	if msg_type == "PAUSE_NOTICE" and _mode == Mode.SKATE and (m_id == _skate_match_id or sender_name == _skate_opp_name):
		_skate_opp_in_bg = bool(parsed.get("paused", false))
		if not _skate_opp_in_bg and _skate_reconnect_waiting:
			_resolve_reconnect_success(sender_name)
		_update_info_label()
		return
	if _skate_reconnect_waiting and _skate_room_code.is_empty() and (m_id == _skate_match_id or sender_name == _skate_reconnect_opp):
		if msg_type == "REJOIN" or msg_type == "STATE_SYNC" or msg_type == "TRICK" or msg_type == "MISS":
			_resolve_reconnect_success(sender_name)
	if not _skate_room_code.is_empty() and pkt_room == _skate_room_code:
		if msg_type == "SEEK":
			if not _skate_room_members.has(sender_name):
				_skate_room_members.append(sender_name)
				_skate_room_ready[sender_name] = false
				_skate_member_letters[sender_name] = 0
				_skate_room_started = false
			if _skate_prompt_open:
				_close_skate_prompt()
			if _room_dialog_open:
				_close_room_dialog()
			if _skate_match_id.is_empty():
				_skate_match_id = "ROOM_" + _skate_room_code
			_rebuild_multi_turn_order()
			_send_skate_packet({"t": "ROOM_SYNC", "m": _skate_match_id, "from": _player_name, "room": _skate_room_code, "members": _skate_room_members, "ready": _skate_room_ready, "letters": _skate_member_letters, "started": _skate_room_started, "turn": _skate_active_turn_player})
			_update_mode_ui()
			_play_sfx("pop")
			return
		elif msg_type == "READY_STATE" and not _skate_room_started:
			var r_map = parsed.get("ready", {})
			if r_map is Dictionary:
				for rk in r_map.keys():
					_skate_room_ready[str(rk)] = bool(r_map[rk])
			else:
				_skate_room_ready[sender_name] = bool(parsed.get("is_ready", false))
			_rebuild_multi_turn_order()
			_update_mode_ui()
			return
		elif msg_type == "SHUFFLE" and not _skate_room_started:
			var sh_turn := str(parsed.get("turn", ""))
			if not sh_turn.is_empty():
				_skate_active_turn_player = sh_turn
			_rebuild_multi_turn_order()
			_update_mode_ui()
			_play_sfx("pop")
			return
		elif msg_type == "ROOM_SYNC" or msg_type == "STATE_SYNC" or msg_type == "REJOIN":
			var prev_count := _skate_room_members.size()
			var synced = parsed.get("members", [])
			if synced is Array:
				for sm in synced:
					var s_name := str(sm)
					if not s_name.is_empty() and not _skate_room_members.has(s_name):
						_skate_room_members.append(s_name)
						_skate_room_ready[s_name] = false
			if not _skate_room_members.has(sender_name):
				_skate_room_members.append(sender_name)
				_skate_room_ready[sender_name] = false
			if not _player_name.is_empty() and not _skate_room_members.has(_player_name):
				_skate_room_members.append(_player_name)
			var r_map = parsed.get("ready", {})
			if r_map is Dictionary:
				for rk in r_map.keys():
					if str(rk) != _player_name:
						_skate_room_ready[str(rk)] = bool(r_map[rk])
			var synced_letters = parsed.get("letters", {})
			if synced_letters is Dictionary:
				for k in synced_letters.keys():
					var k_name := str(k)
					if k_name != _player_name:
						_skate_member_letters[k_name] = clampi(int(synced_letters[k]), 0, 5)
			if msg_type == "ROOM_SYNC" and _skate_room_members.size() > prev_count:
				_skate_room_started = false
			if _skate_prompt_open:
				_close_skate_prompt()
			if _room_dialog_open:
				_close_room_dialog()
			if _skate_match_id.is_empty():
				_skate_match_id = m_id if not m_id.is_empty() else ("ROOM_" + _skate_room_code)
			if bool(parsed.get("started", false)) and (_skate_room_members.size() <= prev_count or msg_type == "STATE_SYNC" or msg_type == "REJOIN"):
				_skate_room_started = true
			var synced_turn := str(parsed.get("turn", ""))
			if not synced_turn.is_empty():
				_skate_active_turn_player = synced_turn
			if parsed.has("defender"):
				_skate_defender_player = str(parsed.get("defender", ""))
			if parsed.has("trick") and _skate_defender_player == _player_name and not str(parsed.get("trick", "")).is_empty():
				_skate_target = str(parsed.get("trick", _skate_target))
			_rebuild_multi_turn_order()
			if _skate_room_started and not _result_open:
				var alive := _active_non_eliminated_members()
				if alive.size() == 1:
					_finish_skate_game(alive[0] == _player_name, alive[0])
					return
			_update_mode_ui()
			return
		elif msg_type == "LEAVE":
			_skate_room_members.erase(sender_name)
			_skate_room_ready.erase(sender_name)
			_skate_turn_order.erase(sender_name)
			_skate_member_letters.erase(sender_name)
			if _skate_defender_player == sender_name:
				_skate_defender_player = ""
			if _skate_active_turn_player == sender_name:
				_skate_active_turn_player = _advance_multi_turn(sender_name)
			if _skate_room_started and not _result_open:
				var alive := _active_non_eliminated_members()
				if alive.size() == 1:
					_finish_skate_game(alive[0] == _player_name, alive[0])
					return
			if _skate_room_members.size() <= 1:
				_close_private_room_if_any()
			else:
				_rebuild_multi_turn_order()
				_broadcast_room_state_sync()
			_update_mode_ui()
			return
	if _result_open and _mode == Mode.SKATE and not _skate_match_id.is_empty() and m_id == _skate_match_id:
		if msg_type == "REMATCH_REQ" and (to_name.is_empty() or to_name == _player_name):
			var new_m_id := _player_name + "_" + str(Time.get_ticks_msec())
			_send_skate_packet({"t": "REMATCH_OK", "m": m_id, "new_m": new_m_id, "to": sender_name, "from": _player_name, "room": _skate_room_code})
			_close_result()
			_begin_live_rematch(new_m_id, true)
			return
		elif msg_type == "REMATCH_OK" and to_name == _player_name and _skate_rematch_pending:
			_close_result()
			_begin_live_rematch(str(parsed.get("new_m", m_id)), false)
			return
	if _mode != Mode.SKATE:
		return
	if not _skate_room_code.is_empty() and pkt_room == _skate_room_code and msg_type == "MATCH_START":
		var s_members = parsed.get("members", [])
		if s_members is Array:
			for sm in s_members:
				var s_name := str(sm)
				if not s_name.is_empty() and not _skate_room_members.has(s_name):
					_skate_room_members.append(s_name)
		if not _skate_room_members.has(sender_name):
			_skate_room_members.append(sender_name)
		if not _player_name.is_empty() and not _skate_room_members.has(_player_name):
			_skate_room_members.append(_player_name)
		var r_map = parsed.get("ready", {})
		if r_map is Dictionary:
			for rk in r_map.keys():
				_skate_room_ready[str(rk)] = bool(r_map[rk])
		if _skate_prompt_open:
			_close_skate_prompt()
		if _room_dialog_open:
			_close_room_dialog()
		if _result_open:
			_close_result()
		if not m_id.is_empty():
			_skate_match_id = m_id
		_rebuild_multi_turn_order()
		var start_turn := str(parsed.get("turn", ""))
		if start_turn.is_empty() and _skate_turn_order.size() > 0:
			start_turn = _skate_turn_order[0]
		_activate_room_match(start_turn)
		return
	if msg_type == "SEEK" and _skate_state == 1 and pkt_room.is_empty() and _skate_room_code.is_empty():
		if _skate_prompt_open:
			_close_skate_prompt()
		if _room_dialog_open:
			_close_room_dialog()
		_reset_skate_match_stats()
		_skate_match_id = _player_name + "_" + str(Time.get_ticks_msec())
		_skate_opp_name = sender_name
		_skate_winner_name = ""
		_skate_defender_player = ""
		_skate_opp_in_bg = false
		_skate_is_live = true
		_skate_state = 4
		_send_skate_packet({"t": "ACCEPT", "m": _skate_match_id, "to": _skate_opp_name, "from": _player_name, "room": ""})
		_update_mode_ui()
		_play_sfx("success")
		_vibrate(60)
	elif msg_type == "ACCEPT" and _skate_state == 1 and to_name == _player_name and pkt_room.is_empty() and _skate_room_code.is_empty():
		if _skate_prompt_open:
			_close_skate_prompt()
		if _room_dialog_open:
			_close_room_dialog()
		_reset_skate_match_stats()
		_skate_match_id = m_id
		_skate_opp_name = sender_name
		_skate_winner_name = ""
		_skate_defender_player = ""
		_skate_opp_in_bg = false
		_skate_is_live = true
		_skate_state = 2
		_update_mode_ui()
		_play_sfx("success")
		_vibrate(60)
	elif _skate_is_live and m_id == _skate_match_id:
		if msg_type == "TRICK":
			var target_p := str(parsed.get("target", ""))
			if target_p.is_empty():
				target_p = _player_name
			_skate_defender_player = target_p
			if target_p == _player_name:
				_skate_target = str(parsed.get("trick", "KICKFLIP"))
				_skate_active_turn_player = _player_name
				_skate_state = 3
				_skate_timer = SKATE_TURN_TIME
				_skate_last_warn_sec = 0
				_update_mode_ui()
				_vibrate(50)
			else:
				_skate_active_turn_player = target_p
				_skate_state = 2
				_update_mode_ui()
		elif msg_type == "MISS":
			var missed_p := str(parsed.get("target", sender_name))
			if missed_p.is_empty():
				missed_p = sender_name
			if missed_p != _player_name:
				_skate_letters_given += 1
				if not _skate_room_code.is_empty():
					_set_member_letters(missed_p, _get_member_letters(missed_p) + 1)
					var new_l := _get_member_letters(missed_p)
					if missed_p == _skate_opp_name:
						_skate_opp_letters = new_l
					if new_l >= 5:
						_show_trick(_t("skate_eliminated_note") % missed_p, 1200, 0, 0.0, false, PackedStringArray())
						var alive := _active_non_eliminated_members()
						if alive.size() == 1:
							_finish_skate_game(alive[0] == _player_name, alive[0])
							return
					_skate_defender_player = ""
					_skate_active_turn_player = _advance_multi_turn(missed_p)
					_skate_state = 4 if _skate_active_turn_player == _player_name else 2
				else:
					_skate_opp_letters += 1
					_skate_defender_player = ""
					if _skate_opp_letters >= 5:
						_finish_skate_game(true, _player_name)
						return
					_skate_state = 4
			_update_mode_ui()
		elif msg_type == "LEAVE" and _skate_room_code.is_empty() and not _result_open:
			_begin_reconnect_grace(sender_name)

func _begin_live_rematch(new_match_id: String, player_starts: bool) -> void:
	_reset_skate_match_stats()
	_skate_match_id = new_match_id
	_skate_is_live = true
	_skate_winner_name = ""
	_skate_defender_player = ""
	_skate_last_warn_sec = 0
	_skate_rematch_pending = false
	_skate_reconnect_waiting = false
	_skate_reconnect_opp = ""
	_skate_reconnect_timer = 0.0
	_skate_opp_in_bg = false
	_skate_player_letters = 0
	_skate_opp_letters = 0
	_skate_target = ""
	_reset_room_member_letters()
	if not _skate_room_code.is_empty() and _skate_turn_order.size() >= 2:
		_skate_room_started = true
		_skate_active_turn_player = _player_name if player_starts else _skate_turn_order[1]
		_skate_state = 4 if _skate_active_turn_player == _player_name else 2
		_broadcast_room_state_sync()
	else:
		_skate_state = 4 if player_starts else 2
	_update_mode_ui()
	_play_sfx("success")
	_vibrate(60)

func _show_skate_fallback_prompt() -> void:
	if not _skate_room_code.is_empty() or _skate_prompt_open or _room_dialog_open or _mode != Mode.SKATE:
		return
	if _screen_locked:
		_unlock_screen()
	_skate_prompt_open = true
	_skate_prompt_overlay = _new_overlay()
	var v := _dialog_body(_skate_prompt_overlay, _dialog_width(), COL_GOLD)
	v.add_child(_make_label(_t("skate_prompt_title"), 44, COL_GOLD, 4))
	v.add_child(_make_label(_t("skate_prompt_body"), 28, COL_TEXT))
	var btn_wait := _make_button(_t("skate_opt_wait"), true, SMALL_BUTTON_FONT, 96.0)
	btn_wait.pressed.connect(func():
		_close_skate_prompt()
		_skate_timer = SKATE_MATCH_WAIT
		_send_skate_packet({"t": "SEEK", "from": _player_name, "room": _skate_room_code})
	)
	v.add_child(btn_wait)
	var btn_room := _make_button(_t("skate_room_title"), false, SMALL_BUTTON_FONT, 92.0)
	btn_room.pressed.connect(_show_room_dialog)
	v.add_child(btn_room)
	var btn_ghost := _make_button(_t("skate_opt_ghost"), false, SMALL_BUTTON_FONT, 96.0)
	btn_ghost.pressed.connect(func():
		_close_skate_prompt()
		_start_async_ghost_skate()
	)
	v.add_child(btn_ghost)

func _close_skate_prompt() -> void:
	_skate_prompt_open = false
	if _skate_prompt_overlay:
		_skate_prompt_overlay.hide()
		_skate_prompt_overlay.queue_free()
		_skate_prompt_overlay = null

func _start_async_ghost_skate() -> void:
	_reset_skate_match_stats()
	_close_private_room_if_any()
	_skate_state = 0
	_skate_winner_name = ""
	_skate_defender_player = ""
	_skate_timer = 0.0
	_skate_last_warn_sec = 0
	_skate_player_letters = 0
	_skate_opp_letters = 0
	_skate_is_live = false
	_skate_rematch_pending = false
	_skate_reconnect_waiting = false
	_skate_reconnect_opp = ""
	_skate_reconnect_timer = 0.0
	_skate_opp_in_bg = false
	_skate_opp_name = "GHOST_PRO"
	_skate_opp_pool.clear()
	for e in _catalog:
		var p := int(e[1])
		if p >= 300 and p <= 1400:
			_skate_opp_pool.append(str(e[0]))
	if has_node("/root/Talo"):
		var opts = Talo.leaderboards.GetEntriesOptions.new()
		opts.page = 0
		var res = await Talo.leaderboards.get_entries(LEADERBOARD_NAME, opts)
		if res != null and "entries" in res and res.entries.size() > 0:
			var candidates: Array = []
			for ent in res.entries:
				if ent.player_alias != null:
					var cand_name := str(ent.player_alias.identifier).strip_edges()
					if not cand_name.is_empty() and cand_name != _player_name and not _is_retired_nickname(cand_name):
						candidates.append(cand_name)
			if not candidates.is_empty():
				_skate_opp_name = str(candidates.pick_random()) + " (👻)"
	_skate_pick_ghost_trick()

func _skate_pick_ghost_trick() -> void:
	_skate_target = "KICKFLIP" if _skate_opp_pool.is_empty() else str(_skate_opp_pool.pick_random())
	_skate_state = 3
	_skate_timer = SKATE_TURN_TIME
	_skate_last_warn_sec = 0
	_update_mode_ui()

func _on_skate_player_missed(timed_out: bool = false) -> void:
	_skate_player_letters += 1
	_skate_letters_taken += 1
	_set_member_letters(_player_name, _skate_player_letters)
	var expired_trick := _skate_target
	var letter_got: String = SKATE_LETTERS[mini(_skate_player_letters - 1, 4)]
	_skate_defender_player = ""
	_skate_last_warn_sec = 0
	_play_sfx("thud")
	_vibrate(120)
	_trigger_screen_shake(5.0, 0.28)
	_trigger_feedback_flash(COL_RED, 0.18, 0.30)
	if _skate_is_live:
		_send_skate_packet({"t": "MISS", "m": _skate_match_id, "target": _player_name, "from": _player_name, "room": _skate_room_code})
	if timed_out and not expired_trick.is_empty():
		_show_trick(_t("skate_defend_timeout") % [expired_trick, letter_got], 1100, 0, 0.0, false, PackedStringArray())
	elif not expired_trick.is_empty():
		_show_trick(_t("skate_you_letter") % letter_got, 1100, 0, 0.0, false, PackedStringArray())
	if not _skate_room_code.is_empty():
		if _skate_player_letters >= 5:
			_show_trick(_t("skate_eliminated_note") % _player_name, 1200, 0, 0.0, false, PackedStringArray())
			var alive := _active_non_eliminated_members()
			if alive.size() == 1:
				_finish_skate_game(alive[0] == _player_name, alive[0])
				return
		_skate_active_turn_player = _advance_multi_turn(_player_name)
		_skate_state = 4 if _skate_active_turn_player == _player_name else 2
		_broadcast_room_state_sync()
		_update_mode_ui()
		return
	if _skate_player_letters >= 5:
		_finish_skate_game(false, _skate_opp_name)
		return
	if _skate_is_live:
		_skate_state = 2
		_update_mode_ui()
	else:
		_skate_pick_ghost_trick()

func _handle_skate_trick(trick_name: String, base_points: int) -> PackedStringArray:
	var notes := PackedStringArray()
	if not _can_register_skate_action():
		return notes
	if _skate_state == 3:
		_skate_last_warn_sec = 0
		if trick_name == _skate_target:
			_skate_tricks_defended += 1
			_skate_state = 4
			_skate_defender_player = ""
			_skate_active_turn_player = _player_name
			notes.append(_t("skate_defend_ok") % trick_name)
			notes.append(_t("skate_you_saved"))
			_trigger_feedback_flash(COL_GREEN, 0.14, 0.24)
			_broadcast_room_state_sync()
			_update_mode_ui()
		else:
			_skate_player_letters += 1
			_skate_letters_taken += 1
			_set_member_letters(_player_name, _skate_player_letters)
			_skate_defender_player = ""
			_trigger_screen_shake(5.0, 0.28)
			_trigger_feedback_flash(COL_RED, 0.18, 0.30)
			var letter_got: String = SKATE_LETTERS[mini(_skate_player_letters - 1, 4)]
			notes.append(_t("skate_you_letter") % letter_got)
			if _skate_is_live:
				_send_skate_packet({"t": "MISS", "m": _skate_match_id, "target": _player_name, "from": _player_name, "room": _skate_room_code})
			if not _skate_room_code.is_empty():
				if _skate_player_letters >= 5:
					notes.append(_t("skate_eliminated_note") % _player_name)
					var alive := _active_non_eliminated_members()
					if alive.size() == 1:
						_finish_skate_game(alive[0] == _player_name, alive[0])
						return notes
				_skate_active_turn_player = _advance_multi_turn(_player_name)
				_skate_state = 4 if _skate_active_turn_player == _player_name else 2
				_broadcast_room_state_sync()
				_update_mode_ui()
				return notes
			if _skate_player_letters >= 5:
				_finish_skate_game(false, _skate_opp_name)
				return notes
			if _skate_is_live:
				_skate_state = 2
				_update_mode_ui()
			else:
				_skate_pick_ghost_trick()
	elif _skate_state == 4:
		_skate_tricks_set += 1
		if _skate_is_live:
			var next_target := _advance_multi_turn(_player_name) if (not _skate_room_code.is_empty() and _skate_turn_order.size() >= 2) else ""
			if not next_target.is_empty():
				_skate_defender_player = next_target
			_send_skate_packet({"t": "TRICK", "m": _skate_match_id, "trick": trick_name, "target": next_target, "from": _player_name, "room": _skate_room_code})
			_skate_state = 2
			if not next_target.is_empty():
				_skate_active_turn_player = next_target
			notes.append(_t("skate_sent") % (_skate_active_turn_player if not _skate_active_turn_player.is_empty() else _skate_opp_name))
			_broadcast_room_state_sync()
			_update_mode_ui()
		else:
			var opp_chance := clampf(0.92 - (float(base_points) / 2200.0), 0.30, 0.90)
			if randf() < opp_chance:
				notes.append(_t("skate_opp_land") % [_skate_opp_name, trick_name, _skate_opp_name])
				_skate_pick_ghost_trick()
			else:
				_skate_opp_letters += 1
				_skate_letters_given += 1
				var opp_letter: String = SKATE_LETTERS[mini(_skate_opp_letters - 1, 4)]
				notes.append(_t("skate_opp_bail") % [_skate_opp_name, trick_name, opp_letter])
				if _skate_opp_letters >= 5:
					_finish_skate_game(true, _player_name)
					return notes
				_update_mode_ui()
	return notes

func _finish_skate_game(player_won: bool, winner_name: String = "") -> void:
	if _screen_locked:
		_unlock_screen()
	var was_live := _skate_is_live and not _skate_match_id.is_empty()
	var saved_match_id := _skate_match_id
	var saved_opp_name := _skate_opp_name
	_skate_winner_name = winner_name if not winner_name.is_empty() else (_player_name if player_won else saved_opp_name)
	_skate_state = 0
	_skate_is_live = false
	_skate_room_started = false
	_skate_defender_player = ""
	_skate_last_warn_sec = 0
	_skate_rematch_pending = false
	_skate_reconnect_waiting = false
	_skate_reconnect_opp = ""
	_skate_reconnect_timer = 0.0
	_skate_opp_in_bg = false
	_result_open = true
	_stop_sfx("whoosh")
	if player_won:
		_skate_wins += 1
		_best_mode[Mode.SKATE] = _skate_wins
		_save_settings()
		_update_record_label()
		_play_sfx("success")
		_vibrate_double()
		_trigger_feedback_flash(COL_GOLD, 0.16, 0.35)
	else:
		_skate_losses += 1
		_save_settings()
		_update_record_label()
		_play_sfx("thud")
		_vibrate(150)
		_trigger_feedback_flash(COL_RED, 0.16, 0.35)
	_update_mode_ui()
	_show_trick(_t("skate_winner_banner") % _skate_winner_name, 1800, 0, 0.0, false, PackedStringArray())
	_result_overlay = _new_overlay()
	var border := COL_GOLD if player_won else COL_RED
	var v := _dialog_body(_result_overlay, _dialog_width(), border)
	v.add_child(_make_label(_t("skate_win_title" if player_won else "skate_lose_title"), 48, border, 6))
	v.add_child(_make_label(_t("skate_res_body") % [_skate_winner_name, _skate_letters_str(_skate_player_letters), saved_opp_name, _skate_letters_str(_skate_opp_letters), _skate_wins], DIALOG_BODY_FONT, COL_TEXT))
	var sum_card := PanelContainer.new()
	sum_card.add_theme_stylebox_override("panel", _box(Color(1.0, 1.0, 1.0, 0.06), COL_ACCENT, 16.0, 2.0, 14.0, 10.0))
	sum_card.add_child(_make_label(_t("skate_summary_card") % [_skate_tricks_set, _skate_tricks_defended, _skate_letters_given, _skate_letters_taken], 24, COL_GOLD))
	v.add_child(sum_card)
	var status_lbl := _make_label("", 26, COL_GOLD)
	status_lbl.visible = false
	v.add_child(status_lbl)
	var rematch_btn := _make_button(_t("rematch"), true, DIALOG_BUTTON_FONT, 116.0)
	rematch_btn.pressed.connect(func():
		if was_live:
			_skate_rematch_pending = true
			rematch_btn.disabled = true
			status_lbl.text = _t("rematch_waiting")
			status_lbl.visible = true
			_send_skate_packet({"t": "REMATCH_REQ", "m": saved_match_id, "to": saved_opp_name, "from": _player_name, "room": _skate_room_code})
		else:
			_close_result()
			_start_async_ghost_skate()
	)
	v.add_child(rematch_btn)
	var again := _make_button(_t("again"), false, BUTTON_FONT, 96.0)
	again.pressed.connect(func():
		_close_result()
		if not _skate_room_code.is_empty():
			_skate_room_started = false
			_skate_is_live = false
			_skate_winner_name = ""
			_skate_defender_player = ""
			_skate_player_letters = 0
			_skate_opp_letters = 0
			_skate_target = ""
			_skate_state = 1
			if not _player_name.is_empty() and not _skate_room_members.has(_player_name):
				_skate_room_members.append(_player_name)
			_rebuild_multi_turn_order()
			_reset_room_member_letters()
			_broadcast_room_state_sync()
			_update_mode_ui()
			if _skate_channel_id != -1:
				_send_skate_packet({"t": "SEEK", "from": _player_name, "room": _skate_room_code})
		else:
			_leave_skate_lobby()
			_set_mode(Mode.SKATE)
	)
	v.add_child(again)
	var back := _make_button(_t("back_free"), false, BUTTON_FONT, 90.0)
	back.pressed.connect(func():
		_leave_skate_lobby()
		_on_result_free()
	)
	v.add_child(back)

func _finish_time_attack() -> void:
	if _screen_locked:
		_unlock_screen()
	_ta_running = false
	_result_open = true
	_stop_sfx("whoosh")
	if _tween:
		_tween.kill()
	trick_label.visible = false
	var new_rec := score > _best_mode[Mode.TIME_ATTACK]
	if new_rec:
		_best_mode[Mode.TIME_ATTACK] = score
		_notify_extras_score(score)
		_save_settings()
		_update_record_label()
		await _submit_online_score(score)
	_show_result(new_rec)
	if new_rec:
		_play_sfx("success")
		_trigger_feedback_flash(COL_GOLD, 0.16, 0.32)
		_vibrate(VIB_TRICK_MS)

func _show_result(new_rec: bool) -> void:
	_result_overlay = _new_overlay()
	var v := _dialog_body(_result_overlay, _dialog_width(), COL_GOLD)
	v.add_child(_make_label(_t("res_title"), DIALOG_TITLE_FONT, COL_GOLD, 6))
	v.add_child(_make_label(_t("res_score") % _fmt(score), 56, COL_TEXT, 4))
	var best_text := _t("res_best") % _fmt(_best_mode[Mode.TIME_ATTACK])
	if new_rec:
		best_text += "\n" + _t("new_record")
	v.add_child(_make_label(best_text, DIALOG_BODY_FONT, COL_GOLD if new_rec else COL_MUTED))
	var again := _make_button(_t("again"), true, DIALOG_BUTTON_FONT, 120.0)
	again.pressed.connect(_on_result_again)
	v.add_child(again)
	var back := _make_button(_t("back_free"), false, BUTTON_FONT, 90.0)
	back.pressed.connect(_on_result_free)
	v.add_child(back)

func _close_result() -> void:
	_result_open = false
	if _result_overlay:
		_result_overlay.queue_free()
		_result_overlay = null

func _on_result_again() -> void:
	_close_result()
	_set_mode(Mode.TIME_ATTACK)

func _on_result_free() -> void:
	_close_result()
	_set_mode(Mode.FREE)

func _setup_audio() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260612
	_add_sfx("pop", _synth_pop(rng), 0.35, -3.0)
	_add_sfx("whoosh", _synth_whoosh(rng), 1.3, -13.0)
	_add_sfx("thud", _synth_thud(rng), 0.6, -2.0)
	_add_sfx("success", _synth_success(), 0.9, -6.0)

func _add_sfx(key: String, buffer: PackedVector2Array, buffer_len: float, volume_db: float) -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = MIX_RATE
	gen.buffer_length = buffer_len
	var p := AudioStreamPlayer.new()
	p.stream = gen
	p.volume_db = volume_db
	add_child(p)
	p.play()
	_sfx[key] = {"player": p, "buffer": buffer}

func _get_active_generator_playback(key: String) -> AudioStreamGeneratorPlayback:
	if not _sfx.has(key):
		return null
	var entry = _sfx[key]
	var p: AudioStreamPlayer = entry["player"] if entry is Dictionary and entry.has("player") else null
	if p == null or not is_instance_valid(p) or not p.playing or p.stream == null:
		return null
	return p.get_stream_playback() as AudioStreamGeneratorPlayback

func _play_sfx(key: String, pitch_scale: float = 1.0, vol_offset_db: float = 0.0) -> void:
	if not _sound_on or not _sfx.has(key):
		return
	var e: Dictionary = _sfx[key]
	var p: AudioStreamPlayer = e["player"]
	if p == null or not is_instance_valid(p):
		return
	p.pitch_scale = pitch_scale
	if not p.playing:
		p.play()
	var pb := _get_active_generator_playback(key)
	if pb == null:
		return
	var buf: PackedVector2Array = e["buffer"]
	var avail := pb.get_frames_available()
	if avail > 0:
		pb.push_buffer(buf if buf.size() <= avail else buf.slice(0, avail))
	if vol_offset_db != 0.0:
		p.volume_db = clampf(p.volume_db + vol_offset_db, -24.0, 2.0)

func _play_landing_sfx(impact_accel: float, is_clean: bool) -> void:
	if not _sound_on or not _sfx.has("thud"):
		return
	var e: Dictionary = _sfx["thud"]
	var p: AudioStreamPlayer = e["player"]
	if p == null or not is_instance_valid(p):
		return
	var severity := clampf((impact_accel - 9.8) / 22.0, 0.0, 1.0)
	p.pitch_scale = lerpf(1.18, 0.95, severity) if is_clean else lerpf(0.86, 0.65, severity)
	p.volume_db = lerpf(-5.0, -1.5, severity) if is_clean else lerpf(-1.5, 1.5, severity)
	if not p.playing:
		p.play()
	var pb := _get_active_generator_playback("thud")
	if pb != null:
		var buf: PackedVector2Array = e["buffer"]
		var avail := pb.get_frames_available()
		if avail > 0:
			pb.push_buffer(buf if buf.size() <= avail else buf.slice(0, avail))

func _stop_sfx(key: String) -> void:
	var pb := _get_active_generator_playback(key)
	if pb == null:
		return
	var e = _sfx.get(key, {})
	var p: AudioStreamPlayer = e.get("player", null) if e is Dictionary else null
	if p != null and is_instance_valid(p) and p.playing:
		p.stop()

func _frame(s: float) -> Vector2:
	var v := tanh(s)
	return Vector2(v, v)

func _synth_pop(rng: RandomNumberGenerator) -> PackedVector2Array:
	var n := int(MIX_RATE * 0.16)
	var buf := PackedVector2Array()
	buf.resize(n)
	var phase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var freq := lerpf(540.0, 150.0, minf(1.0, t / 0.045))
		phase += TAU * freq / MIX_RATE
		var tone := sin(phase) * exp(-t * 40.0)
		var noise := rng.randf_range(-1.0, 1.0)
		lp += (noise - lp) * 0.3
		var click := (noise - lp) * exp(-t * 150.0)
		buf[i] = _frame(tone * 0.9 + click * 0.8)
	return buf

func _synth_whoosh(rng: RandomNumberGenerator) -> PackedVector2Array:
	var dur := 0.9
	var n := int(MIX_RATE * dur)
	var buf := PackedVector2Array()
	buf.resize(n)
	var low := 0.0
	var band := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var u := t / dur
		var env := pow(sin(PI * u), 2.0)
		var fc := lerpf(350.0, 1500.0, u)
		var f := 2.0 * sin(PI * fc / MIX_RATE)
		var noise := rng.randf_range(-1.0, 1.0)
		low += f * band
		var high := noise - low - 0.7 * band
		band += f * high
		buf[i] = _frame(band * env * 1.6)
	return buf

func _synth_thud(rng: RandomNumberGenerator) -> PackedVector2Array:
	var n := int(MIX_RATE * 0.30)
	var buf := PackedVector2Array()
	buf.resize(n)
	var phase := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / MIX_RATE
		var freq := lerpf(130.0, 55.0, minf(1.0, t / 0.12))
		phase += TAU * freq / MIX_RATE
		var body := sin(phase) * exp(-t * 16.0)
		var noise := rng.randf_range(-1.0, 1.0)
		lp += (noise - lp) * 0.12
		var knock := lp * exp(-t * 45.0)
		var rattle := 0.0
		var t2 := t - 0.055
		if t2 > 0.0:
			rattle = (noise - lp) * exp(-t2 * 70.0) * 0.25
		buf[i] = _frame(body + knock * 2.2 + rattle)
	return buf

func _synth_success() -> PackedVector2Array:
	var n := int(MIX_RATE * 0.55)
	var buf := PackedVector2Array()
	buf.resize(n)
	var notes := [[659.25, 0.0], [880.0, 0.08], [1318.5, 0.16]]
	for i in n:
		var t := float(i) / MIX_RATE
		var s := 0.0
		for nt in notes:
			var tt := t - float(nt[1])
			if tt >= 0.0:
				var fr := float(nt[0])
				s += (sin(TAU * fr * tt) + 0.35 * sin(TAU * fr * 2.0 * tt)) * exp(-tt * 7.0) * 0.30
		buf[i] = _frame(s)
	return buf

func _vibrate(ms: int) -> void:
	if sensor != null and sensor.has_method("notify_haptic"):
		sensor.notify_haptic(ms)
	Input.vibrate_handheld(ms)

func _vibrate_double() -> void:
	_vibrate(VIB_TRICK_MS)
	await get_tree().create_timer((VIB_TRICK_MS + 70) / 1000.0).timeout
	_vibrate(VIB_TRICK_MS)

func _update_combo_bar() -> void:
	if _combo_bar == null or _combo_fill == null:
		return
	if combo <= 0:
		_combo_bar.visible = false
		return
	var elapsed := Time.get_ticks_msec() - _last_trick_ms
	if elapsed >= COMBO_WINDOW_MS:
		combo = 0
		_combo_bar.visible = false
		_update_score_label()
		return
	var ratio := clampf(1.0 - (float(elapsed) / float(COMBO_WINDOW_MS)), 0.0, 1.0)
	_combo_bar.visible = true
	_combo_fill.anchor_left = 0.0
	_combo_fill.anchor_top = 0.0
	_combo_fill.anchor_bottom = 1.0
	_combo_fill.anchor_right = ratio
	_combo_fill.color = COL_RED if ratio <= 0.25 else (COL_ACCENT if ratio <= 0.5 else COL_GOLD)

func _process(delta: float) -> void:
	if show_mode_label:
		mode_label.text = _t(SENSOR_MODE_KEYS.get(sensor.mode_id(), "sm_accel"))
	if _dev_mode:
		var acc_mag := Input.get_accelerometer().length()
		var thr_val := lerpf(420.0, 160.0, sensitivity)
		var diag_line := "acc: %.1f m/s² | eşik: %.0f | son: %s" % [acc_mag, thr_val, _last_diag_text if not _last_diag_text.is_empty() else "—"]
		debug_label.text = sensor.debug_text() + "\n" + diag_line
	_update_combo_bar()
	if _app_paused:
		return
	if _mode == Mode.TIME_ATTACK and _ta_running and _gameplay_enabled():
		_ta_time_left -= delta
		if _ta_time_left <= 0.0:
			_ta_time_left = 0.0
			_update_info_label()
			_finish_time_attack()
		else:
			_update_info_label()
	elif _mode == Mode.SKATE and _gameplay_enabled():
		if _skate_is_live and not _skate_match_id.is_empty() and not _skate_room_code.is_empty():
			_skate_heartbeat_timer -= delta
			if _skate_heartbeat_timer <= 0.0:
				_skate_heartbeat_timer = SKATE_HEARTBEAT_INTERVAL
				_broadcast_room_state_sync()
		if _skate_reconnect_waiting:
			_skate_reconnect_timer -= delta
			if _skate_reconnect_timer <= 0.0:
				_skate_reconnect_timer = 0.0
				_skate_reconnect_waiting = false
				_finish_skate_game(true, _player_name)
			else:
				_update_info_label()
			return
		if _skate_state == 1 and _skate_room_code.is_empty():
			_skate_timer -= delta
			if _skate_timer <= 0.0:
				_skate_timer = 0.0
				_show_skate_fallback_prompt()
			else:
				_update_info_label()
		elif _skate_state == 3:
			_skate_timer -= delta
			var rem_sec := ceili(_skate_timer)
			if rem_sec <= 3 and rem_sec >= 1 and rem_sec != _skate_last_warn_sec:
				_skate_last_warn_sec = rem_sec
				_play_sfx("pop")
				_vibrate(35)
				_show_trick("%d..." % rem_sec, 600, 0, 0.0, false, PackedStringArray())
			if _skate_timer <= 0.0:
				_skate_timer = 0.0
				_on_skate_player_missed(true)
			else:
				_update_info_label()

func _on_airborne_started() -> void:
	if not _gameplay_enabled():
		return
	_last_clean_landing = false
	if _tween:
		_tween.kill()
	trick_label.visible = false
	_play_sfx("pop")
	_play_sfx("whoosh")
	if vibrate_on_launch:
		_vibrate(VIB_LAUNCH_MS)

func _on_landed(_airtime: float) -> void:
	_stop_sfx("whoosh")
	if not _gameplay_enabled():
		return
	var g := Input.get_gravity()
	var accel := Input.get_accelerometer().length()
	if g.length() > 1.0:
		var tilt_deg := rad_to_deg(g.normalized().angle_to(Vector3(0.0, 0.0, -1.0)))
		_last_clean_landing = (tilt_deg <= 22.0 and accel < 24.0)
	else:
		_last_clean_landing = true
	_play_landing_sfx(accel if accel > 0.0 else 12.0, _last_clean_landing)
	if _last_clean_landing:
		_trigger_feedback_flash(COL_GREEN, 0.09, 0.18)

func _on_trick_completed(trick_name: String, base_points: int, airtime: float, rot: Vector3) -> void:
	if not _gameplay_enabled():
		return
	var now := Time.get_ticks_msec()
	if now - _last_trick_ms <= COMBO_WINDOW_MS:
		combo += 1
	else:
		combo = 0
	_last_trick_ms = now

	var base_trick_name := _strip_stance_prefix_ui(trick_name)
	var full_name := trick_name.strip_edges()
	var stance_mult := 1.0
	var stance_tag := ""
	var up_full := full_name.to_upper()
	if up_full.begins_with("SWITCH ") or _stance == Stance.SWITCH_REGULAR or _stance == Stance.SWITCH_GOOFY:
		stance_mult = STANCE_MULT
		stance_tag = "SWITCH"
		if not up_full.begins_with("SWITCH "):
			full_name = "SWITCH " + base_trick_name
	elif up_full.begins_with("FAKIE ") or _stance == Stance.FAKIE_REGULAR or _stance == Stance.FAKIE_GOOFY:
		stance_mult = STANCE_MULT
		stance_tag = "FAKIE"
		if not up_full.begins_with("FAKIE "):
			full_name = "FAKIE " + base_trick_name

	var clean_mult := CLEAN_LANDING_MULT if _last_clean_landing else 1.0
	var multiplier := (1.0 + 0.5 * combo) * stance_mult * clean_mult
	var points := int((base_points + airtime * 100.0) * multiplier)
	score += points

	_total_tricks_done += 1
	if _last_clean_landing:
		_clean_landings_done += 1
	_trick_counts[base_trick_name] = int(_trick_counts.get(base_trick_name, 0)) + 1
	_last_diag_text = "%s (%.2fs, rot=%.0f/%.0f/%.0f, clean=%s)" % [full_name, airtime, rot.x, rot.y, rot.z, "EVET" if _last_clean_landing else "HAYIR"]

	var extra: PackedStringArray = PackedStringArray()
	extra.append(_rarity_badge(base_points))
	var big_win := false
	if _last_clean_landing:
		extra.append(_t("clean_land"))
	if _catalog_pts.has(base_trick_name) and not _unlocked.has(base_trick_name):
		_unlocked[base_trick_name] = true
		_update_book_button()
		extra.append(_t("unlock"))
		big_win = true
	if _mode == Mode.CHALLENGE and base_trick_name == _challenge_target:
		score += CHALLENGE_BONUS
		extra.append(_t("challenge_done") % _fmt(CHALLENGE_BONUS))
		big_win = true
		_pick_target()
	elif _mode == Mode.SKATE and _can_register_skate_action():
		for sn in _handle_skate_trick(base_trick_name, base_points):
			extra.append(sn)

	_update_score_label()
	_update_combo_bar()

	var new_record := false
	if points > _best_trick_pts:
		new_record = _best_trick_pts > 0
		_best_trick_pts = points
		_best_trick_name = full_name
	if (_mode == Mode.FREE or _mode == Mode.CHALLENGE) and score > _best_mode[_mode]:
		if _best_mode[_mode] > 0 and not _total_record_announced:
			new_record = true
			_total_record_announced = true
		_best_mode[_mode] = score
	if new_record:
		extra.append(_t("new_record"))
		_notify_extras_score(score)

	var hist_tags: PackedStringArray = PackedStringArray()
	if not stance_tag.is_empty():
		hist_tags.append(stance_tag)
	if _last_clean_landing:
		hist_tags.append("CLEAN")
	hist_tags.append(_current_sensor_tag())
	_history.append({"n": full_name, "p": points, "tag": "+".join(hist_tags)})
	while _history.size() > HISTORY_MAX:
		_history.pop_front()
	_update_record_label()
	_save_settings()

	if points >= 1500 or big_win:
		_trigger_screen_shake(4.5, 0.24)
		_trigger_feedback_flash(COL_GOLD if new_record or big_win else COL_ACCENT, 0.14, 0.28)
	_show_trick(full_name, base_points, points, airtime, stance_mult > 1.0, extra)
	_dispatch_trick_visuals(full_name, airtime)
	if base_points >= SUCCESS_MIN_BASE or big_win:
		_play_sfx("success")
	if points >= DOUBLE_VIBRATE_MIN or big_win:
		_vibrate_double()
	else:
		_vibrate(VIB_TRICK_MS)

func _update_score_label() -> void:
	score_label.text = (_t("score") % _fmt(score)) if combo == 0 else (_t("score_combo") % [_fmt(score), 1.0 + 0.5 * combo])

func _tier_color(base_points: int) -> Color:
	if base_points >= 1800:
		return Color("#ffd60a")
	if base_points >= 1200:
		return Color("#90be6d")
	if base_points >= 800:
		return Color("#b5179e")
	if base_points >= 500:
		return Color("#f94144")
	if base_points >= 300:
		return Color("#f9c74f")
	return Color("#4cc9f0")

func _show_trick(full_name: String, base_points: int, points: int, airtime: float, stance_bonus: bool, extra: PackedStringArray) -> void:
	if _tween:
		_tween.kill()
	var vp := get_viewport_rect().size
	var max_fs := vp.x * 0.9 / (maxf(1.0, float(full_name.length())) * 0.66)
	var fs := maxf(minf(TRICK_FONT * _ui, max_fs), 28.0)
	trick_label.add_theme_font_size_override("font_size", int(fs))
	points_label.offset_top = (vp.y * 0.5) + (fs * 0.7)
	points_label.offset_bottom = 0.0
	trick_label.text = full_name
	var pt := ""
	if points > 0 or airtime > 0.0:
		pt = _t("points_fmt") % [_fmt(points), airtime]
	if stance_bonus:
		pt += "  (x1.5)"
	if extra.size() > 0:
		pt += ("\n" if not pt.is_empty() else "") + "\n".join(extra)
	points_label.text = pt
	points_label.visible = not pt.is_empty()
	trick_label.modulate = Color.WHITE
	trick_label.self_modulate = _tier_color(base_points)
	trick_label.pivot_offset = trick_label.size / 2.0
	trick_label.scale = Vector2(0.1, 0.1)
	trick_label.rotation_degrees = -15.0
	trick_label.visible = true
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(trick_label, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(trick_label, "rotation_degrees", 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.set_parallel(false)
	_tween.tween_interval(1.3)
	_tween.tween_property(trick_label, "modulate:a", 0.0, 0.5)
	_tween.tween_callback(func(): trick_label.visible = false)

func _lock_screen() -> void:
	if _screen_locked or _welcome_open or _book_open or _result_open or _nick_open or _lb_open:
		return
	_screen_locked = true
	_stop_sfx("whoosh")
	_lock_overlay = _new_overlay(0.0)
	var inset := _safe_insets()
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_STOP
	_lock_overlay.add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", int(32.0 * _ui + inset.x))
	m.add_theme_constant_override("margin_top", int(32.0 * _ui + inset.y))
	m.add_theme_constant_override("margin_right", int(32.0 * _ui + inset.z))
	m.add_theme_constant_override("margin_bottom", int(48.0 * _ui + inset.w))
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	m.add_child(box)
	var sp := Control.new()
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(sp)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box(COL_DIALOG, COL_RED, 28.0, 3.0, 24.0, 20.0))
	box.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(16.0 * _ui))
	panel.add_child(v)
	v.add_child(_make_label(_t("slide_unlock"), 34, COL_GOLD, 4))
	_unlock_slider = HSlider.new()
	_unlock_slider.min_value = 0.0
	_unlock_slider.max_value = 100.0
	_unlock_slider.value = 0.0
	_unlock_slider.step = 1.0
	_unlock_slider.custom_minimum_size = Vector2(0.0, 96.0 * _ui)
	var groove := StyleBoxFlat.new()
	groove.bg_color = Color(1.0, 1.0, 1.0, 0.14)
	groove.set_corner_radius_all(int(24.0 * _ui))
	groove.content_margin_top = 24.0 * _ui
	groove.content_margin_bottom = 24.0 * _ui
	var fill := groove.duplicate() as StyleBoxFlat
	fill.bg_color = COL_RED
	var knob := _make_knob(int(76.0 * _ui))
	_unlock_slider.add_theme_stylebox_override("slider", groove)
	_unlock_slider.add_theme_stylebox_override("grabber_area", fill)
	_unlock_slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	_unlock_slider.add_theme_icon_override("grabber", knob)
	_unlock_slider.add_theme_icon_override("grabber_highlight", knob)
	_unlock_slider.gui_input.connect(_on_unlock_slider_gui_input)
	_unlock_slider.value_changed.connect(_on_unlock_slider_changed)
	_unlock_slider.drag_ended.connect(_on_unlock_drag_ended)
	v.add_child(_unlock_slider)

func _on_unlock_slider_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed:
			_unlock_valid_drag = _unlock_slider.value <= 18.0
		else:
			if _unlock_slider.value < 88.0:
				_unlock_slider.value = 0.0
			_unlock_valid_drag = false
	elif event is InputEventScreenTouch:
		if event.pressed:
			_unlock_valid_drag = _unlock_slider.value <= 18.0
		else:
			if _unlock_slider.value < 88.0:
				_unlock_slider.value = 0.0
			_unlock_valid_drag = false

func _on_unlock_slider_changed(val: float) -> void:
	if _unlock_valid_drag and val >= 88.0:
		_unlock_valid_drag = false
		_unlock_screen()

func _on_unlock_drag_ended(_changed: bool) -> void:
	if not _screen_locked:
		return
	if _unlock_slider and _unlock_slider.value < 88.0:
		_unlock_slider.value = 0.0
	_unlock_valid_drag = false

func _unlock_screen() -> void:
	_screen_locked = false
	_unlock_valid_drag = false
	_unlock_slider = null
	if _lock_overlay:
		_lock_overlay.queue_free()
		_lock_overlay = null

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_BACK:
			if _screen_locked:
				get_viewport().set_input_as_handled()
				return
			if _close_top_modal():
				get_viewport().set_input_as_handled()
				return
			if _mode != Mode.FREE:
				_set_mode(Mode.FREE)
				get_viewport().set_input_as_handled()
				return
	if _screen_locked or not _gameplay_enabled():
		return
	if OS.has_feature("android") or OS.has_feature("ios"):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				sensor.simulate(Vector3.ZERO, 0.45)
			KEY_2:
				sensor.simulate(Vector3(0.0, 360.0, 0.0), 0.65, 180.0)
			KEY_3:
				sensor.simulate(Vector3(0.0, -360.0, 0.0), 0.65, 180.0)
			KEY_4:
				sensor.simulate(Vector3(0.0, 0.0, 180.0), 0.55)
			KEY_5:
				sensor.simulate(Vector3(0.0, 360.0, 180.0), 0.72, 180.0)
			KEY_6:
				sensor.simulate(Vector3(0.0, 360.0, 360.0), 0.85, 180.0)
			KEY_7:
				sensor.simulate(Vector3(360.0, 0.0, 0.0), 0.75)
			KEY_8:
				sensor.simulate(Vector3(0.0, 720.0, 0.0), 0.90, 360.0)
			KEY_9:
				sensor.simulate(Vector3(0.0, 0.0, 0.0), 0.55, 180.0)
