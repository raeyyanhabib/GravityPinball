extends Node2D

# ---- Screen and layout ----
const W := 1080.0
const H := 1920.0
const CHUNK_H := 600.0
const BAR_H := 40.0
const GAP_MIN := 180.0
const GAP_MAX := 300.0
const FLIPPER_Y := 1700.0
const FLIPPER_PIVOT_X := 195.0
const BALL_START := Vector2(540.0, 400.0)
const PARK_POS := Vector2(-500.0, -500.0)   # where the ball waits while a menu is open
const DEFAULT_GRAVITY := 0.3
const HUD_MARGIN := 32.0
const PAUSE_BTN_SIZE := Vector2(152.0, 84.0)
const SPEED_BAR_W := 240.0
const SPEED_BAR_H := 8.0
const MENU_W := 740.0                       # main, settings, and result cards
const PAUSE_W := 500.0                      # soft pause card
const TUTORIAL_W := 780.0                   # compact how-to-play card
const RAIL_W := 10.0                        # mechanical side rail width
const DOT_GRID_STEP := 80.0                 # subtle background grid spacing
const APRON_TOP_Y := 1530.0                 # bottom guide ramps funnel to flippers
const APRON_END_X := 186.0
const APRON_END_Y := 1694.0

# ---- Fonts and preloads ----
const FONT_REGULAR_PATH := "res://redaction50.ttf"
const FONT_BOLD_PATH := "res://redaction50bold.ttf"
const MUSIC_PATH := "res://music/loop.ogg"
const BumperScript := preload("res://bumper.gd")

# ---- Visual style (one colour, one meaning) ----
const BG_COLOR := "#0b0e17"
const ZONE_COLORS := {0.15: "#2fb3a6", 0.3: "#3b82f6", 0.5: "#f04e5a"}   # floaty, normal, heavy
const BAR_COLOR := "#3b82f6"
const TEAL := Color("#4fd1c5")              # flippers, speed meter, interactive cues
const AMBER := Color("#f6ad55")             # stuck/pin warnings & high combo
const GOLD := Color("#f6c343")              # score milestones, bests, near-miss
const RED := Color("#e53e3e")               # danger & life loss
const GREEN := Color("#68d391")             # extra life ghost star
const GLOW_COLOR := Color(0.9, 0.24, 0.24)
const GLOW_HEIGHT := 64.0
const GLOW_RANGE := 520.0
const TEXT := Color("#f2f4f8")
const MUTED := Color("#9aa3c7")
const ACCENT := Color("#3b82f6")
const BTN_BG := Color("#161b2b")
const BTN_HOVER := Color("#1f2740")
const BTN_PRESSED := Color("#0e1322")
const BTN_BORDER := Color("#2a3350")
const CARD_BG := Color(0.05, 0.07, 0.12, 0.94)
const BAR_RADIUS := 8

# ---- Timing and transitions (short, eased) ----
const CARD_FADE_S := 0.22
const FLASH_S := 0.30
const CRITICAL_FLASH_S := 0.25
const MILESTONE_BAND_S := 0.30
const POPUP_S := 0.75
const HINT_SHOW_S := 3.5
const RESULT_GUARD_MS := 350

# ---- Quality ----
const LOW_FPS := 40.0                       # below this for LOW_FPS_SECONDS, switch to low effects
const LOW_FPS_SECONDS := 3.0

# ---- Speed tuning ----
const BASE_SPEED := 90.0
const MAX_SPEED := 360.0
const DRIVER_CAP := 180.0
const SPEED_MILESTONES := [150.0, 225.0, 300.0, 360.0]

# ---- Score, stars, bumpers, and near-miss ----
const SPEED_SCORE_RATE := 0.1               # points per (px/s) per second
const STAR_CHANCE := 0.65
const STARS_PER_CHUNK := 2
const STAR_CLEARANCE := 30.0
const STAR_WHITE := 20.0
const STAR_GOLD := 50.0
const STAR_BLACK := 50.0
const STAR_CLEAR_BONUS := 30.0
const PICK_RADIUS := 44.0
const BUMPER_CHANCE := 0.45
const BUMPER_POINTS := 15.0
const BUMPER_CLEARANCE := 58.0
const BUMPER_BOUNCE_SPEED := 640.0
const NEAR_MISS_MARGIN := 20.0              # px from bar edge for a "CLOSE" reward
const NEAR_MISS_POINTS := 10.0
const NEAR_MISS_COOLDOWN := 0.7
const COMBO_WINDOW := 3.0
const BEST_SAVE_SECONDS := 2.0
const SIMPLE_MAX_LIVES := 3
const HARD_MAX_LIVES := 1

# ---- Steering and flippers ----
const TILT_DEAD := 0.6
const TILT_FULL := 4.0
const TILT_SMOOTH := 0.15
const STEER_LEFT_RECT := Rect2(0.0, 1440.0, 300.0, 220.0)
const STEER_RIGHT_RECT := Rect2(780.0, 1440.0, 300.0, 220.0)
const FLIPPER_KICK_X := 240.0
const FLIPPER_KICK_Y := 760.0

# ---- Collision layers ----
const LAYER_WORLD := 1
const LAYER_BARS := 2

# ---- Wedge tuning ----
const WEDGE_SPEED := 25.0
const WARN_TIME := 0.8
const WEDGE_TIME := 1.6
const STRUGGLE_SPEED := 140.0
const BREAK_HOLD := 0.25                    # hold time at base speed
const BREAK_HOLD_MIN := 0.16                # faster release at max speed for fairness
const BREAK_TILT := 0.6
const KICK_SPEED := 260.0
const GRACE_TIME := 1.2
const LIFE_COOLDOWN := 1.0

# ---- Sound and feedback ----
const HIT_SOUND_COOLDOWN := 0.25
const HIT_SOUND_MIN_SPEED := 80.0
const SHAKE_DECAY := 38.0
const TAP_DEBOUNCE_MS := 180

const BALL_STYLES := ["off_white", "silver", "black", "white"]

# ---- Saved settings ----
var settings: Dictionary = {}

# ---- Game state ----
var state: String = "menu"                  # "menu", "play", or "paused"
var screen: String = "main"                 # "main", "settings", "tutorial", "result", "pause", "none"
var lives: int = 3
var max_lives: int = 3
var time_played: float = 0.0
var obstacles_passed: int = 0
var current_scroll_speed: float = BASE_SPEED
var prev_scroll_speed: float = BASE_SPEED
var score: float = 0.0
var run_start_best: int = 0
var new_best_shown: bool = false
var best_dirty: bool = false
var best_save_timer: float = 0.0
var combo: int = 0
var max_combo: int = 0
var combo_timer: float = 0.0
var near_miss_cooldown: float = 0.0
var active_gravity: float = DEFAULT_GRAVITY
var auto_low: bool = false
var slow_time: float = 0.0
var top_inset: float = 0.0
var result_shown_ms: int = 0

# ---- Runtime ----
var camera: Camera2D
var shake_strength: float = 0.0
var ball: Ball
var chunks: Array = []
var chunk_bars: Array = []
var chunk_rows: Array = []                  # {"y", "gap_x", "gap_w", "checked"}
var left_flipper: Flipper
var right_flipper: Flipper
var tilt_smoothed: float = 0.0
var touches: Dictionary = {}                # finger index -> position (-1 = mouse)
var last_touch_tap_ms: int = 0
var wedge_timer: float = 0.0
var grace_timer: float = 0.0
var break_timer: float = 0.0
var life_cooldown: float = 0.0
var hit_timer: float = 0.0
var sfx_players: Dictionary = {}
var music_player: AudioStreamPlayer
var menu_buttons: Array = []                # [{"button": Button, "callback": Callable, "screen": String}]
var font_regular: FontFile
var font_bold: FontFile
var ui_theme: Theme

# ---- Layers and overlays ----
var fx_layer: CanvasLayer
var flash_rect: ColorRect
var milestone_band: ColorRect
var hud_layer: CanvasLayer
var hud_root: Control
var score_label: Label
var best_hud_label: Label
var new_badge_label: Label
var lives_label: Label
var speed_fill: ColorRect
var speed_ghost_mark: ColorRect
var status_stack: VBoxContainer
var combo_label: Label
var warning_label: Label
var hint_label: Label
var first_run_hint: Label
var hint_tween: Tween
var pause_btn: Button

var ui_layer: CanvasLayer
var dim_rect: ColorRect
var center_box: CenterContainer
var cards: Dictionary = {}

# ---- Dynamic card controls ----
var main_best_label: Label
var settings_mode_btn: Button
var settings_controls_btn: Button
var settings_ball_btn: Button
var settings_effects_btn: Button
var settings_haptics_btn: Button
var settings_music_btn: Button
var result_title_label: Label
var result_score_label: Label
var result_best_label: Label
var result_badge_label: Label
var result_meta_label: Label
var result_menu_btn: Button

func _ready() -> void:
	randomize()
	get_tree().auto_accept_quit = false
	RenderingServer.set_default_clear_color(Color(BG_COLOR))
	settings = SettingsStore.load_settings()
	GameLog.info("Game started. Mode %s, controls %s, effects %s, music %s" % [
		String(settings["mode"]), String(settings["controls"]),
		String(settings["effects"]), str(settings["music"])])

	_setup_camera()
	_update_insets()
	_load_fonts()
	ui_theme = _build_theme()
	_make_walls()

	for i in range(-1, 4):
		_spawn_chunk(float(i) * CHUNK_H)

	ball = Ball.new()
	add_child(ball)
	ball.set_style(String(settings["ball"]))
	_park_ball()

	left_flipper = Flipper.new()
	left_flipper.is_left = true
	left_flipper.position = Vector2(FLIPPER_PIVOT_X, FLIPPER_Y)
	add_child(left_flipper)

	right_flipper = Flipper.new()
	right_flipper.is_left = false
	right_flipper.position = Vector2(W - FLIPPER_PIVOT_X, FLIPPER_Y)
	add_child(right_flipper)

	_build_sounds()
	_build_music()
	_build_flash_layer()
	_build_hud()
	_build_ui()
	_show_screen("main")

# Shared cubic ease-out tween helper for consistent UI/FX motion
func _ease_tween() -> Tween:
	var tw: Tween = create_tween()
	tw.set_trans(Tween.TRANS_CUBIC)
	tw.set_ease(Tween.EASE_OUT)
	return tw

# Camera anchored top-left so shake offsets cleanly around (0, 0)
func _setup_camera() -> void:
	camera = Camera2D.new()
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	camera.enabled = true
	camera.position = Vector2.ZERO
	add_child(camera)

# Read the notch and status bar area in game units
func _update_insets() -> void:
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var sc: float = get_viewport().get_final_transform().get_scale().y
	if sc <= 0.0:
		sc = 1.0
	top_inset = float(safe.position.y) / sc

# Load font files from the project root
func _load_fonts() -> void:
	font_regular = load(FONT_REGULAR_PATH) as FontFile
	font_bold = load(FONT_BOLD_PATH) as FontFile
	if font_regular == null or font_bold == null:
		GameLog.error("Could not load font files from project root")

# Shared theme so all buttons, labels, and cards share one visual system
func _build_theme() -> Theme:
	var t: Theme = Theme.new()
	if font_regular != null:
		t.default_font = font_regular
	t.default_font_size = 34
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", TEXT)
	t.set_color("font_pressed_color", "Button", TEXT)
	if font_bold != null:
		t.set_font("font", "Button", font_bold)
	t.set_font_size("font_size", "Button", 38)
	t.set_stylebox("normal", "Button", _btn_style(BTN_BG, BTN_BORDER, 18))
	t.set_stylebox("hover", "Button", _btn_style(BTN_HOVER, BTN_BORDER.lightened(0.2), 18))
	t.set_stylebox("pressed", "Button", _btn_style(BTN_PRESSED, ACCENT, 18))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	return t

func _btn_style(bg: Color, border: Color, radius: int) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 24.0
	s.content_margin_right = 24.0
	s.content_margin_top = 14.0
	s.content_margin_bottom = 14.0
	return s

func _apply_primary_style(b: Button) -> void:
	b.add_theme_stylebox_override("normal", _btn_style(ACCENT, ACCENT.lightened(0.28), 18))
	b.add_theme_stylebox_override("hover", _btn_style(ACCENT.lightened(0.1), ACCENT.lightened(0.4), 18))
	b.add_theme_stylebox_override("pressed", _btn_style(ACCENT.darkened(0.18), ACCENT, 18))

func _apply_soft_style(b: Button) -> void:
	b.add_theme_stylebox_override("normal", _btn_style(Color(0.08, 0.11, 0.18, 0.44), Color(0.32, 0.40, 0.56, 0.48), 22))
	b.add_theme_stylebox_override("hover", _btn_style(Color(0.12, 0.16, 0.26, 0.65), Color(0.38, 0.48, 0.65, 0.62), 22))
	b.add_theme_stylebox_override("pressed", _btn_style(Color(0.05, 0.07, 0.13, 0.75), ACCENT, 22))

func _apply_subtle_style(b: Button) -> void:
	b.add_theme_stylebox_override("normal", _btn_style(Color(0.09, 0.11, 0.17, 0.65), BTN_BORDER, 18))
	b.add_theme_stylebox_override("hover", _btn_style(Color(0.14, 0.16, 0.24, 0.8), RED.darkened(0.2), 18))
	b.add_theme_stylebox_override("pressed", _btn_style(BTN_PRESSED, RED, 18))

func _panel_style(bg: Color, border: Color, radius: int, pad_x: float, pad_y: float) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 12
	return s

func _bar_style(color: Color) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = color.lightened(0.38)
	s.border_width_top = 3
	s.set_corner_radius_all(BAR_RADIUS)
	s.shadow_color = Color(color.r, color.g, color.b, 0.28)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	return s

# Full-screen color flash & top speed milestone band
func _build_flash_layer() -> void:
	fx_layer = CanvasLayer.new()
	fx_layer.layer = 5
	add_child(fx_layer)

	flash_rect = ColorRect.new()
	flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(flash_rect)

	milestone_band = ColorRect.new()
	milestone_band.position = Vector2(0.0, 0.0)
	milestone_band.size = Vector2(W, 22.0)
	milestone_band.color = Color(TEAL.r, TEAL.g, TEAL.b, 0.0)
	milestone_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(milestone_band)

# Procedural SFX players so multiple sounds can overlap cleanly
func _build_sounds() -> void:
	sfx_players = {
		"pin": _make_player(Sfx.tone(440.0, 880.0, 0.15)),
		"break": _make_player(Sfx.tone(660.0, 990.0, 0.12)),
		"life": _make_player(Sfx.tone(320.0, 120.0, 0.35)),
		"over": _make_player(Sfx.tone(260.0, 60.0, 0.7)),
		"click": _make_player(Sfx.tone(1200.0, 1100.0, 0.04, 0.18)),
		"star": _make_player(Sfx.tone(880.0, 1320.0, 0.12)),
		"near": _make_player(Sfx.tone(1040.0, 1520.0, 0.08, 0.16)),
		"hit": _make_player(Sfx.tone(200.0, 150.0, 0.05, 0.16)),
		"kick": _make_player(Sfx.tone(300.0, 660.0, 0.10, 0.24)),
		"bumper": _make_player(Sfx.tone(520.0, 980.0, 0.09, 0.24)),
		"milestone": _make_player(Sfx.arpeggio([440.0, 659.25, 880.0], 0.05, 0.2)),
		"extra_life": _make_player(Sfx.arpeggio([523.25, 659.25, 783.99, 1046.5], 0.06, 0.25)),
		"new_best": _make_player(Sfx.arpeggio([587.33, 739.99, 880.0, 1174.66], 0.07, 0.24)),
	}

func _make_player(stream: AudioStream) -> AudioStreamPlayer:
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = -4.0
	add_child(p)
	return p

func _play(sound: String, pitch: float = 1.0) -> void:
	if sfx_players.has(sound):
		var p: AudioStreamPlayer = sfx_players[sound] as AudioStreamPlayer
		p.pitch_scale = pitch
		p.play()

# Load optional background music loop gracefully (validates OggS header first)
func _build_music() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -10.0
	add_child(music_player)

	var stream: AudioStream = null
	var has_ogg_header: bool = false
	if FileAccess.file_exists(MUSIC_PATH):
		var f: FileAccess = FileAccess.open(MUSIC_PATH, FileAccess.READ)
		if f != null:
			var magic: PackedByteArray = f.get_buffer(4)
			f.close()
			has_ogg_header = magic.size() == 4 and magic.get_string_from_ascii() == "OggS"

	if has_ogg_header:
		var abs_path: String = ProjectSettings.globalize_path(MUSIC_PATH)
		var ogg: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(abs_path)
		if ogg != null:
			ogg.loop = true
			stream = ogg

	if stream == null:
		GameLog.info("No playable Ogg Vorbis music stream at %s" % MUSIC_PATH)
		return
	music_player.stream = stream
	_sync_music()

func _sync_music() -> void:
	if music_player == null or music_player.stream == null:
		return
	if not bool(settings["music"]):
		music_player.stop()
		return
	if state == "paused":
		music_player.stream_paused = true
	else:
		music_player.stream_paused = false
		if not music_player.playing:
			music_player.play()

# Clean, box-free floating HUD: Score + Best + Speed ghost bar (top-left), Lives (top-right), Pause (thumb zone)
func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 2
	add_child(hud_layer)

	hud_root = Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.visible = false
	hud_layer.add_child(hud_root)

	# Top-left floating stack: dominant score, subtle best, sleek speed bar + ghost marker
	var left_col: VBoxContainer = VBoxContainer.new()
	left_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_col.position = Vector2(HUD_MARGIN, HUD_MARGIN + top_inset)
	left_col.add_theme_constant_override("separation", 4)
	hud_root.add_child(left_col)

	score_label = _make_hud_label("0", 78, TEXT, true)
	left_col.add_child(score_label)

	var best_row: HBoxContainer = HBoxContainer.new()
	best_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	best_row.add_theme_constant_override("separation", 10)
	left_col.add_child(best_row)

	best_hud_label = _make_hud_label("BEST 0", 24, MUTED, false)
	best_row.add_child(best_hud_label)

	new_badge_label = _make_hud_label("NEW", 22, GOLD, true)
	new_badge_label.visible = false
	best_row.add_child(new_badge_label)

	var track_wrap: Control = Control.new()
	track_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track_wrap.custom_minimum_size = Vector2(SPEED_BAR_W, SPEED_BAR_H + 8.0)
	left_col.add_child(track_wrap)

	var speed_track: ColorRect = ColorRect.new()
	speed_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_track.position = Vector2(0.0, 4.0)
	speed_track.size = Vector2(SPEED_BAR_W, SPEED_BAR_H)
	speed_track.color = Color(0.18, 0.23, 0.34, 0.72)
	track_wrap.add_child(speed_track)

	speed_fill = ColorRect.new()
	speed_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_fill.position = Vector2.ZERO
	speed_fill.size = Vector2(0.0, SPEED_BAR_H)
	speed_fill.color = TEAL
	speed_track.add_child(speed_fill)

	# Thin ghost marker showing best speed ever reached
	speed_ghost_mark = ColorRect.new()
	speed_ghost_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_ghost_mark.position = Vector2(0.0, 0.0)
	speed_ghost_mark.size = Vector2(3.0, SPEED_BAR_H + 8.0)
	speed_ghost_mark.color = Color(GOLD.r, GOLD.g, GOLD.b, 0.9)
	speed_ghost_mark.visible = false
	track_wrap.add_child(speed_ghost_mark)

	# Top-right floating life dots only
	lives_label = _make_hud_label("", 34, TEXT, false)
	lives_label.position = Vector2(W - HUD_MARGIN - 200.0, HUD_MARGIN + top_inset + 14.0)
	lives_label.custom_minimum_size = Vector2(200.0, 0.0)
	lives_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud_root.add_child(lives_label)

	# Dynamic status stack (hidden unless combo, stuck, or escape active)
	status_stack = VBoxContainer.new()
	status_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_stack.position = Vector2(W * 0.5 - 260.0, HUD_MARGIN + top_inset + 150.0)
	status_stack.custom_minimum_size = Vector2(520.0, 0.0)
	status_stack.add_theme_constant_override("separation", 4)
	hud_root.add_child(status_stack)

	combo_label = _make_hud_label("", 36, GOLD, true)
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_label.visible = false
	status_stack.add_child(combo_label)

	warning_label = _make_hud_label("", 44, AMBER, true)
	warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_label.visible = false
	status_stack.add_child(warning_label)

	hint_label = _make_hud_label("", 26, TEXT, false)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.visible = false
	status_stack.add_child(hint_label)

	# Brief non-blocking first-run hint in lower playfield
	first_run_hint = _make_hud_label("", 34, TEXT, true)
	first_run_hint.position = Vector2(W * 0.5 - 320.0, 1210.0)
	first_run_hint.custom_minimum_size = Vector2(640.0, 0.0)
	first_run_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	first_run_hint.visible = false
	hud_root.add_child(first_run_hint)

	# Thumb-zone Pause button centered at the bottom, clear of both steer pads
	pause_btn = Button.new()
	pause_btn.theme = ui_theme
	pause_btn.text = "II"
	pause_btn.size = PAUSE_BTN_SIZE
	pause_btn.position = Vector2(W * 0.5 - PAUSE_BTN_SIZE.x * 0.5, H - 118.0)
	pause_btn.add_theme_font_size_override("font_size", 32)
	_apply_soft_style(pause_btn)
	pause_btn.pressed.connect(func() -> void: _fire_button(_pause_game))
	hud_root.add_child(pause_btn)

func _make_hud_label(text: String, font_size: int, color: Color, bold: bool) -> Label:
	var l: Label = Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 0.92))
	l.add_theme_constant_override("outline_size", 6)
	if bold and font_bold != null:
		l.add_theme_font_override("font", font_bold)
	return l

# Unified centered card system for Main, Settings, How to play, Result, and Soft Pause
func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)

	dim_rect = ColorRect.new()
	dim_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim_rect.color = Color(0.03, 0.04, 0.08, 0.52)
	dim_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(dim_rect)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", int(top_inset) + 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(margin)

	center_box = CenterContainer.new()
	center_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(center_box)

	_build_main_card()
	_build_settings_card()
	_build_tutorial_card()
	_build_result_card()
	_build_pause_card()

func _make_card(card_name: String, width: float, bg: Color, border: Color, pad_x: float, pad_y: float) -> VBoxContainer:
	var card: PanelContainer = PanelContainer.new()
	card.theme = ui_theme
	card.add_theme_stylebox_override("panel", _panel_style(bg, border, 28, pad_x, pad_y))
	card.visible = false
	center_box.add_child(card)
	cards[card_name] = card

	var box: VBoxContainer = VBoxContainer.new()
	box.custom_minimum_size = Vector2(width - pad_x * 2.0, 0.0)
	box.add_theme_constant_override("separation", 18)
	card.add_child(box)
	return box

func _make_card_button(parent: Control, text: String, width: float, height: float, screen_id: String, callback: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, height)
	b.pressed.connect(func() -> void: _fire_button(callback))
	parent.add_child(b)
	menu_buttons.append({"button": b, "callback": callback, "screen": screen_id})
	return b

# Streamlined main menu: Title, Best summary, Play / Settings / How to play only
func _build_main_card() -> void:
	var box: VBoxContainer = _make_card("main", MENU_W, CARD_BG, BTN_BORDER, 44.0, 48.0)
	var bw: float = MENU_W - 88.0

	var title: Label = Label.new()
	title.text = "GRAVITY PINBALL"
	title.add_theme_font_size_override("font_size", 68)
	if font_bold != null:
		title.add_theme_font_override("font", font_bold)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	main_best_label = Label.new()
	main_best_label.add_theme_font_size_override("font_size", 28)
	main_best_label.add_theme_color_override("font_color", MUTED)
	main_best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(main_best_label)

	var spacer: Control = Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 8.0)
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)

	var play_b: Button = _make_card_button(box, "Play", bw, 112.0, "main", _begin_run)
	_apply_primary_style(play_b)
	_make_card_button(box, "Settings", bw, 94.0, "main", func() -> void: _show_screen("settings"))
	_make_card_button(box, "How to play", bw, 94.0, "main", func() -> void: _show_screen("tutorial"))

func _build_settings_card() -> void:
	var box: VBoxContainer = _make_card("settings", MENU_W, CARD_BG, BTN_BORDER, 40.0, 38.0)
	var bw: float = MENU_W - 80.0

	var title: Label = Label.new()
	title.text = "SETTINGS"
	title.add_theme_font_size_override("font_size", 54)
	if font_bold != null:
		title.add_theme_font_override("font", font_bold)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	settings_mode_btn = _make_card_button(box, "", bw, 84.0, "settings", _on_mode)
	settings_controls_btn = _make_card_button(box, "", bw, 84.0, "settings", _on_controls)
	settings_ball_btn = _make_card_button(box, "", bw, 84.0, "settings", _on_ball)
	settings_effects_btn = _make_card_button(box, "", bw, 84.0, "settings", _on_effects)
	settings_haptics_btn = _make_card_button(box, "", bw, 84.0, "settings", _on_haptics)
	settings_music_btn = _make_card_button(box, "", bw, 84.0, "settings", _on_music)

	var back_b: Button = _make_card_button(box, "Back", bw, 92.0, "settings", func() -> void: _show_screen("main"))
	_apply_primary_style(back_b)

	var quit_b: Button = _make_card_button(box, "Quit game", bw, 76.0, "settings", func() -> void: get_tree().quit())
	_apply_subtle_style(quit_b)

func _build_tutorial_card() -> void:
	var box: VBoxContainer = _make_card("tutorial", TUTORIAL_W, CARD_BG, BTN_BORDER, 42.0, 40.0)
	var bw: float = TUTORIAL_W - 84.0

	var title: Label = Label.new()
	title.text = "HOW TO PLAY"
	title.add_theme_font_size_override("font_size", 54)
	if font_bold != null:
		title.add_theme_font_override("font", font_bold)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var body: Label = Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 30)
	body.add_theme_color_override("font_color", TEXT)
	body.text = (
		"• Tilt (or hold sides in Buttons mode) to steer.\n"
		+ "• Flippers kick up automatically on contact.\n"
		+ "• White star +20, Gold diamond +50, Bumper +15.\n"
		+ "• Black × star: -50 and costs 1 life.\n"
		+ "• Green + star: restores 1 life (+30 if full).\n"
		+ "• Stay below the top. Tilt hard to break pins."
	)
	box.add_child(body)

	var back_b: Button = _make_card_button(box, "Back", bw, 94.0, "tutorial", func() -> void: _show_screen("main"))
	_apply_primary_style(back_b)

# Result card: calm reset vs celebratory new best, plus tap-anywhere instant restart
func _build_result_card() -> void:
	var box: VBoxContainer = _make_card("result", MENU_W, CARD_BG, BTN_BORDER, 44.0, 44.0)
	var bw: float = MENU_W - 88.0

	result_title_label = Label.new()
	result_title_label.text = "RUN OVER"
	result_title_label.add_theme_font_size_override("font_size", 52)
	result_title_label.add_theme_color_override("font_color", MUTED)
	if font_bold != null:
		result_title_label.add_theme_font_override("font", font_bold)
	result_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(result_title_label)

	result_score_label = Label.new()
	result_score_label.text = "0"
	result_score_label.add_theme_font_size_override("font_size", 104)
	result_score_label.add_theme_color_override("font_color", TEXT)
	if font_bold != null:
		result_score_label.add_theme_font_override("font", font_bold)
	result_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(result_score_label)

	result_badge_label = Label.new()
	result_badge_label.text = "NEW BEST!"
	result_badge_label.add_theme_font_size_override("font_size", 36)
	result_badge_label.add_theme_color_override("font_color", GOLD)
	if font_bold != null:
		result_badge_label.add_theme_font_override("font", font_bold)
	result_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_badge_label.visible = false
	box.add_child(result_badge_label)

	result_best_label = Label.new()
	result_best_label.add_theme_font_size_override("font_size", 32)
	result_best_label.add_theme_color_override("font_color", MUTED)
	result_best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(result_best_label)

	result_meta_label = Label.new()
	result_meta_label.add_theme_font_size_override("font_size", 26)
	result_meta_label.add_theme_color_override("font_color", TEAL)
	result_meta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(result_meta_label)

	var again_b: Button = _make_card_button(box, "Play Again", bw, 108.0, "result", _begin_run)
	_apply_primary_style(again_b)
	result_menu_btn = _make_card_button(box, "Main Menu", bw, 88.0, "result", func() -> void: _show_screen("main"))

	var tap_hint: Label = Label.new()
	tap_hint.text = "Tap anywhere to restart"
	tap_hint.add_theme_font_size_override("font_size", 24)
	tap_hint.add_theme_color_override("font_color", Color(MUTED.r, MUTED.g, MUTED.b, 0.72))
	tap_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(tap_hint)

# Soft translucent pause card: only Resume and Quit to menu
func _build_pause_card() -> void:
	var box: VBoxContainer = _make_card(
		"pause", PAUSE_W, Color(0.03, 0.05, 0.09, 0.36),
		Color(0.32, 0.39, 0.54, 0.44), 36.0, 34.0)
	var bw: float = PAUSE_W - 72.0

	var heading: Label = Label.new()
	heading.text = "PAUSED"
	heading.add_theme_font_size_override("font_size", 50)
	heading.add_theme_color_override("font_color", AMBER)
	if font_bold != null:
		heading.add_theme_font_override("font", font_bold)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(heading)

	var resume_b: Button = _make_card_button(box, "Resume", bw, 92.0, "pause", _resume)
	_apply_soft_style(resume_b)
	var quit_b: Button = _make_card_button(box, "Quit to menu", bw, 92.0, "pause", _on_quit_run)
	_apply_soft_style(quit_b)

# Show one card (or none during play) with consistent cubic ease-out fade
func _show_screen(target: String) -> void:
	screen = target
	_refresh_menu_labels()

	for k: Variant in cards.keys():
		var card: PanelContainer = cards[k] as PanelContainer
		card.visible = (String(k) == target)

	if target == "none":
		ui_layer.visible = false
		if hud_root != null:
			hud_root.visible = true
		if pause_btn != null:
			pause_btn.visible = true
		return

	state = "paused" if target == "pause" else "menu"
	if target == "result":
		result_shown_ms = Time.get_ticks_msec()

	ui_layer.visible = true
	if hud_root != null:
		hud_root.visible = (target == "pause")
	if pause_btn != null:
		pause_btn.visible = false
	if status_stack != null:
		status_stack.visible = false
	dim_rect.color = Color(0.03, 0.04, 0.08, 0.30 if target == "pause" else 0.52)

	if target != "pause" and camera != null:
		camera.offset = Vector2.ZERO
		shake_strength = 0.0

	if not _effects_low() and cards.has(target):
		var active: PanelContainer = cards[target] as PanelContainer
		active.modulate.a = 0.0
		_ease_tween().tween_property(active, "modulate:a", 1.0, CARD_FADE_S)
	elif cards.has(target):
		(cards[target] as PanelContainer).modulate.a = 1.0

	_sync_music()
	queue_redraw()

func _refresh_menu_labels() -> void:
	var mode: String = String(settings["mode"])
	var best_map: Dictionary = settings["best"]
	var best_s: int = int(best_map["simple"])
	var best_h: int = int(best_map["hard"])

	if main_best_label != null:
		main_best_label.text = "Best  Simple %d   Hard %d" % [best_s, best_h]
	if settings_mode_btn != null:
		settings_mode_btn.text = "Mode: %s (%s)" % [
			mode.capitalize(), "1 life" if mode == "hard" else "3 lives"]
	if settings_controls_btn != null:
		settings_controls_btn.text = "Controls: %s" % ("Tilt" if String(settings["controls"]) == "tilt" else "Buttons")
	if settings_ball_btn != null:
		settings_ball_btn.text = "Ball: %s" % String(settings["ball"]).replace("_", " ").capitalize()
	if settings_effects_btn != null:
		settings_effects_btn.text = "Effects: %s" % ("Full" if String(settings["effects"]) == "full" else "Low")
	if settings_haptics_btn != null:
		settings_haptics_btn.text = "Haptics: %s" % ("On" if bool(settings["haptics"]) else "Off")
	if settings_music_btn != null:
		settings_music_btn.text = "Music: %s" % ("On" if bool(settings["music"]) else "Off")

# Brief non-blocking first-run hint instead of a modal text wall
func _show_first_run_hint() -> void:
	if first_run_hint == null:
		return
	if hint_tween != null and hint_tween.is_valid():
		hint_tween.kill()
	var ctl: String = String(settings["controls"])
	first_run_hint.text = "TILT TO STEER\nFlippers kick on contact" if ctl == "tilt" else "HOLD SIDES TO STEER\nFlippers kick on contact"
	first_run_hint.visible = true
	first_run_hint.modulate.a = 0.0
	hint_tween = _ease_tween()
	hint_tween.tween_property(first_run_hint, "modulate:a", 1.0, 0.25)
	hint_tween.tween_interval(HINT_SHOW_S - 0.65)
	hint_tween.tween_property(first_run_hint, "modulate:a", 0.0, 0.40)
	hint_tween.tween_callback(func() -> void: first_run_hint.visible = false)

# Android back button, app focus loss, and desktop window close
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if state == "play":
			_pause_game()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if state == "play":
			_pause_game()
		elif screen == "pause":
			_on_quit_run()
		elif screen == "settings" or screen == "tutorial" or screen == "result":
			_show_screen("main")
		else:
			get_tree().quit()

func _fire_button(callback: Callable) -> void:
	var now: int = Time.get_ticks_msec()
	if now - last_touch_tap_ms < TAP_DEBOUNCE_MS:
		return
	last_touch_tap_ms = now
	_play("click")
	callback.call()

func _try_menu_tap(pos: Vector2) -> bool:
	if state == "play":
		if pause_btn != null and pause_btn.visible and pause_btn.get_global_rect().grow(14.0).has_point(pos):
			_fire_button(_pause_game)
			return true
		return false

	# First check explicit buttons on the active card
	for entry_item: Variant in menu_buttons:
		var entry: Dictionary = entry_item as Dictionary
		if String(entry["screen"]) != screen:
			continue
		var b: Button = entry["button"] as Button
		if b.visible and b.get_global_rect().has_point(pos):
			_fire_button(entry["callback"] as Callable)
			return true

	# Tap anywhere outside Main Menu on the Result screen restarts immediately
	if screen == "result" and Time.get_ticks_msec() - result_shown_ms > RESULT_GUARD_MS:
		if result_menu_btn == null or not result_menu_btn.get_global_rect().has_point(pos):
			_fire_button(_begin_run)
			return true
	return false

# Touch tracking, raw menu taps, and P key shortcut
func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_P:
			if state == "play":
				_pause_game()
			elif screen == "pause":
				_resume()
			return

	var has_touch: bool = DisplayServer.is_touchscreen_available()
	if event is InputEventScreenTouch:
		var te: InputEventScreenTouch = event as InputEventScreenTouch
		if te.pressed:
			touches[te.index] = te.position
			_try_menu_tap(te.position)
		else:
			touches.erase(te.index)
	elif event is InputEventScreenDrag:
		var de: InputEventScreenDrag = event as InputEventScreenDrag
		touches[de.index] = de.position
	elif event is InputEventMouseButton and not has_touch:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				touches[-1] = mb.position
				if screen == "result" and Time.get_ticks_msec() - result_shown_ms > RESULT_GUARD_MS:
					if result_menu_btn == null or not result_menu_btn.get_global_rect().has_point(mb.position):
						_fire_button(_begin_run)
			else:
				touches.erase(-1)
	elif event is InputEventMouseMotion and not has_touch and touches.has(-1):
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		touches[-1] = mm.position

# Watch FPS during play; drop to low effects if it stays below LOW_FPS
func _process(delta: float) -> void:
	_update_shake(delta)
	if state != "play" or auto_low:
		return
	if Engine.get_frames_per_second() < LOW_FPS:
		slow_time += delta
		if slow_time >= LOW_FPS_SECONDS:
			auto_low = true
			GameLog.warning("Frame rate stayed under %d, switched to low effects" % int(LOW_FPS))
	else:
		slow_time = maxf(0.0, slow_time - delta)

func _update_shake(delta: float) -> void:
	if camera == null:
		return
	if _effects_low() or state != "play" or shake_strength <= 0.1:
		shake_strength = 0.0
		camera.offset = Vector2.ZERO
		return
	camera.offset = Vector2(
		randf_range(-shake_strength, shake_strength),
		randf_range(-shake_strength, shake_strength))
	shake_strength = maxf(0.0, shake_strength - SHAKE_DECAY * delta)

func _shake(amount: float) -> void:
	if _effects_low():
		return
	shake_strength = maxf(shake_strength, amount)

# Critical flashes (life loss) still render as a brief tint in Low Effects for playable feedback
func _flash(color: Color, peak: float, critical: bool = false) -> void:
	if flash_rect == null:
		return
	if _effects_low() and not critical:
		return
	var use_peak: float = minf(peak, 0.22) if critical and _effects_low() else peak
	var dur: float = CRITICAL_FLASH_S if critical else FLASH_S
	flash_rect.color = Color(color.r, color.g, color.b, use_peak)
	_ease_tween().tween_property(flash_rect, "color:a", 0.0, dur)

func _milestone_flash() -> void:
	if _effects_low() or milestone_band == null:
		return
	milestone_band.color = Color(TEAL.r, TEAL.g, TEAL.b, 0.85)
	_ease_tween().tween_property(milestone_band, "color:a", 0.0, MILESTONE_BAND_S)

# Main simulation step
func _physics_process(delta: float) -> void:
	if state != "play":
		return

	time_played += delta
	life_cooldown = maxf(0.0, life_cooldown - delta)
	near_miss_cooldown = maxf(0.0, near_miss_cooldown - delta)
	if combo_timer > 0.0:
		combo_timer = maxf(0.0, combo_timer - delta)
		if combo_timer <= 0.0:
			combo = 0

	prev_scroll_speed = current_scroll_speed
	current_scroll_speed = PinballLogic.speed_for(
		time_played, obstacles_passed, BASE_SPEED, MAX_SPEED, DRIVER_CAP)
	var crossed: float = PinballLogic.speed_milestone_crossed(
		prev_scroll_speed, current_scroll_speed, SPEED_MILESTONES)
	if crossed > 0.0:
		_milestone_flash()
		_play("milestone")

	score += current_scroll_speed * delta * SPEED_SCORE_RATE
	_update_best(delta)

	_read_tilt()
	ball.trail_length = PinballLogic.trail_length_for_speed(
		ball.linear_velocity.length(), Ball.MAX_SPEED,
		Ball.TRAIL_MIN, Ball.TRAIL_MAX, _effects_low())
	_update_chunks(delta)
	active_gravity = _gravity_at_ball()
	ball.gravity_scale = active_gravity

	if ball.attached:
		_carry_ball(delta)
	else:
		_check_flippers()
		_check_bumpers()
		_check_near_misses()
		_check_wedge(delta)
		_check_bar_hit(delta)

	if state == "play":
		_collect_stars()
	if state == "play":
		_keep_ball_on_screen()

	queue_redraw()
	_refresh_hud()

# Track best score and ghost best speed, throttled to BEST_SAVE_SECONDS
func _update_best(delta: float) -> void:
	var mode: String = String(settings["mode"])
	var best_map: Dictionary = settings["best"]
	var now: int = int(score)
	if now > int(best_map[mode]):
		best_map[mode] = now
		best_dirty = true
	if current_scroll_speed > float(settings["best_speed"]):
		settings["best_speed"] = current_scroll_speed
		best_dirty = true
	if run_start_best > 0 and now > run_start_best and not new_best_shown:
		new_best_shown = true
		_popup("NEW BEST!", Vector2(W * 0.5, 520.0), GOLD, 52)
		_burst(Vector2(W * 0.5, 520.0), GOLD, 16)
		_flash(GOLD, 0.14)
		_play("new_best")

	best_save_timer = maxf(0.0, best_save_timer - delta)
	if best_dirty and best_save_timer <= 0.0:
		SettingsStore.save_settings(settings)
		best_dirty = false
		best_save_timer = BEST_SAVE_SECONDS

func _keep_ball_on_screen() -> void:
	if state != "play":
		return
	if ball.position.y <= Ball.RADIUS:
		_lose_life()
	elif ball.position.y > H + 200.0:
		GameLog.warning("Ball fell past the floor, replacing it")
		_respawn_ball()

# Clean playfield: subtle dot grid, gravity zone side strips, rails, aprons, warning glow, steer pads
func _draw() -> void:
	if not _effects_low():
		var dot_color: Color = Color(1.0, 1.0, 1.0, 0.035)
		var y: float = 40.0
		while y < H:
			var x: float = 40.0
			while x < W:
				draw_circle(Vector2(x, y), 2.0, dot_color)
				x += DOT_GRID_STEP
			y += DOT_GRID_STEP

	# Gravity zone wash & crisp rail strips
	for c_item: Variant in chunks:
		var c: Node2D = c_item as Node2D
		var g: float = float(c.get_meta("gravity_scale"))
		var zc: Color = Color(String(ZONE_COLORS.get(g, BAR_COLOR)))
		if not _effects_low():
			draw_rect(Rect2(0.0, c.position.y, W, CHUNK_H), Color(zc.r, zc.g, zc.b, 0.032))
		draw_rect(Rect2(0.0, c.position.y + 4.0, 6.0, CHUNK_H - 8.0), Color(zc.r, zc.g, zc.b, 0.6))
		draw_rect(Rect2(W - 6.0, c.position.y + 4.0, 6.0, CHUNK_H - 8.0), Color(zc.r, zc.g, zc.b, 0.6))

	# Mechanical side rails
	var rail_bg: Color = Color(TEAL.r, TEAL.g, TEAL.b, 0.22)
	draw_rect(Rect2(0.0, 0.0, RAIL_W, H), rail_bg)
	draw_rect(Rect2(W - RAIL_W, 0.0, RAIL_W, H), rail_bg)
	draw_line(Vector2(RAIL_W, 0.0), Vector2(RAIL_W, H), Color(TEAL.r, TEAL.g, TEAL.b, 0.45), 2.0)
	draw_line(Vector2(W - RAIL_W, 0.0), Vector2(W - RAIL_W, H), Color(TEAL.r, TEAL.g, TEAL.b, 0.45), 2.0)

	# Bottom sloped guide aprons
	var apron_fill: Color = Color("#131a2c")
	var apron_edge: Color = Color(TEAL.r, TEAL.g, TEAL.b, 0.55)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, APRON_TOP_Y),
		Vector2(APRON_END_X, APRON_END_Y),
		Vector2(0.0, APRON_END_Y + 26.0),
	]), apron_fill)
	draw_colored_polygon(PackedVector2Array([
		Vector2(W, APRON_TOP_Y),
		Vector2(W - APRON_END_X, APRON_END_Y),
		Vector2(W, APRON_END_Y + 26.0),
	]), apron_fill)
	draw_line(Vector2(0.0, APRON_TOP_Y), Vector2(APRON_END_X, APRON_END_Y), apron_edge, 4.0)
	draw_line(Vector2(W, APRON_TOP_Y), Vector2(W - APRON_END_X, APRON_END_Y), apron_edge, 4.0)

	# Floor rail line & top danger hairline
	draw_line(Vector2(0.0, H - 4.0), Vector2(W, H - 4.0), Color(TEAL.r, TEAL.g, TEAL.b, 0.65), 8.0)
	draw_line(Vector2(0.0, 2.0), Vector2(W, 2.0), Color(RED.r, RED.g, RED.b, 0.72), 4.0)

	if state != "play":
		return

	# Top-edge warning glow as ball nears the ceiling
	if not _effects_low():
		var near: float = clampf(1.0 - ball.position.y / GLOW_RANGE, 0.0, 1.0)
		if near > 0.0:
			for i in range(4):
				var band_h: float = GLOW_HEIGHT * float(i + 1) / 4.0
				draw_rect(Rect2(0.0, 0.0, W, band_h), Color(GLOW_COLOR, near * 0.13))

	if String(settings["controls"]) == "buttons":
		_draw_steer_pad(STEER_LEFT_RECT, true, _held_in(STEER_LEFT_RECT))
		_draw_steer_pad(STEER_RIGHT_RECT, false, _held_in(STEER_RIGHT_RECT))

func _draw_steer_pad(rect: Rect2, is_left: bool, active: bool) -> void:
	var bg_alpha: float = 0.22 if active else 0.08
	var edge_alpha: float = 0.65 if active else 0.26
	draw_rect(rect, Color(1.0, 1.0, 1.0, bg_alpha))
	draw_rect(rect, Color(TEAL.r, TEAL.g, TEAL.b, edge_alpha), false, 3.0)
	var c: Vector2 = rect.get_center()
	var dir: float = -1.0 if is_left else 1.0
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(dir * 26.0, 0.0),
		c + Vector2(-dir * 18.0, -28.0),
		c + Vector2(-dir * 18.0, 28.0),
	]), Color(1.0, 1.0, 1.0, 0.65 if active else 0.28))

# Single steer input: tilt or Buttons mode, plus A/D on desktop
func _read_tilt() -> void:
	var key: float = 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		key -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		key += 1.0

	var source: float = 0.0
	if String(settings["controls"]) == "buttons":
		var right_held: float = 1.0 if _held_in(STEER_RIGHT_RECT) else 0.0
		var left_held: float = 1.0 if _held_in(STEER_LEFT_RECT) else 0.0
		source = right_held - left_held
	else:
		var raw: float = Input.get_gravity().x
		if absf(raw) < TILT_DEAD:
			raw = 0.0
		source = raw / TILT_FULL

	var target: float = clampf(source + key, -1.0, 1.0)
	tilt_smoothed = lerpf(tilt_smoothed, target, TILT_SMOOTH)
	ball.tilt = tilt_smoothed

func _held_in(rect: Rect2) -> bool:
	for pos_item: Variant in touches.values():
		if rect.has_point(pos_item as Vector2):
			return true
	return false

# Auto-kick flippers on contact (no haptic buzz here; haptics stay on pin & life loss only)
func _check_flippers() -> void:
	var hit_dist: float = Ball.RADIUS + Flipper.THICK * 0.5 + 4.0
	for f: Flipper in [left_flipper, right_flipper]:
		var closest: Vector2 = Geometry2D.get_closest_point_to_segment(
			ball.global_position, f.global_position, f.get_tip_global())
		if ball.global_position.distance_to(closest) <= hit_dist and f.kick():
			ball.linear_velocity = PinballLogic.flipper_kick_velocity(
				f.is_left, FLIPPER_KICK_X, FLIPPER_KICK_Y)
			ball.trigger_hit_flash()
			_burst(closest, TEAL, 8)
			_play("kick")

# Pop-bumpers launch the ball radially and award bonus points
func _check_bumpers() -> void:
	var hit_dist: float = Ball.RADIUS + BumperScript.RADIUS + 3.0
	for c_item: Variant in chunks:
		var c: Node2D = c_item as Node2D
		for child: Node in c.get_children():
			if child.get_script() == BumperScript:
				var bmp: Node2D = child as Node2D
				if ball.global_position.distance_to(bmp.global_position) <= hit_dist and bool(bmp.call("trigger_hit")):
					ball.linear_velocity = PinballLogic.bumper_bounce_velocity(
						ball.global_position, bmp.global_position, BUMPER_BOUNCE_SPEED)
					ball.trigger_hit_flash()
					score += BUMPER_POINTS
					var bmp_accent: Color = bmp.get("accent") as Color
					_popup("+%d" % int(BUMPER_POINTS), bmp.global_position, GOLD, 32)
					_burst(bmp.global_position, bmp_accent, 9)
					_shake(3.0)
					_play("bumper")

# Reward tight gap threading with a quick "CLOSE" popup
func _check_near_misses() -> void:
	if near_miss_cooldown > 0.0 or _touching_bar():
		return
	for c_item: Variant in chunks:
		var c: Node2D = c_item as Node2D
		if not c.has_meta("bar_rows"):
			continue
		var rows: Array = c.get_meta("bar_rows") as Array
		for row_item: Variant in rows:
			var row: Dictionary = row_item as Dictionary
			if bool(row["checked"]):
				continue
			var row_global_y: float = c.position.y + float(row["y"]) + BAR_H * 0.5
			if absf(ball.position.y - row_global_y) <= 26.0:
				row["checked"] = true
				var gx: float = float(row["gap_x"])
				var gw: float = float(row["gap_w"])
				if PinballLogic.is_near_miss(ball.position.x, Ball.RADIUS, gx, gw, NEAR_MISS_MARGIN):
					score += NEAR_MISS_POINTS
					near_miss_cooldown = NEAR_MISS_COOLDOWN
					_popup("CLOSE", ball.position + Vector2(0.0, -34.0), GOLD, 30)
					_play("near")
					return

func _check_wedge(delta: float) -> void:
	grace_timer = maxf(0.0, grace_timer - delta)
	var touching: bool = _touching_bar()
	var stuck: bool = PinballLogic.is_stuck_motion(
		ball.linear_velocity, current_scroll_speed, WEDGE_SPEED)
	var can_pin: bool = grace_timer <= 0.0
	wedge_timer = PinballLogic.next_wedge_timer(wedge_timer, delta, touching, stuck, can_pin)
	if PinballLogic.should_pin(wedge_timer, WEDGE_TIME):
		ball.attach()
		GameLog.debug("Pinned at y=%d" % int(ball.position.y))
		_burst(ball.position, AMBER, 12)
		_popup("PINNED!", ball.position + Vector2(0.0, -40.0), AMBER, 36)
		_buzz(30)
		_play("pin")
		wedge_timer = 0.0
		break_timer = 0.0

func _check_bar_hit(delta: float) -> void:
	hit_timer = maxf(0.0, hit_timer - delta)
	if hit_timer <= 0.0 and ball.linear_velocity.length() > HIT_SOUND_MIN_SPEED and _touching_bar():
		ball.trigger_hit_flash()
		_burst(ball.position, Color.WHITE, 6)
		_play("hit")
		hit_timer = HIT_SOUND_COOLDOWN

func _touching_bar() -> bool:
	for b: Node in ball.get_colliding_bodies():
		if b.is_in_group("chunk"):
			return true
	return false

# Pinned: bar carries the ball up; break free by tilt/steer only
func _carry_ball(delta: float) -> void:
	ball.position.y -= current_scroll_speed * delta
	ball.position.x = clampf(
		ball.position.x + tilt_smoothed * STRUGGLE_SPEED * delta,
		Ball.RADIUS + RAIL_W, W - Ball.RADIUS - RAIL_W)

	if ball.position.y <= Ball.RADIUS:
		_lose_life()
		return

	var breaking: bool = absf(tilt_smoothed) > BREAK_TILT
	break_timer = PinballLogic.next_break_timer(break_timer, delta, breaking)
	var required_hold: float = PinballLogic.effective_break_hold(
		BREAK_HOLD, current_scroll_speed, BASE_SPEED, MAX_SPEED, BREAK_HOLD_MIN)
	if PinballLogic.should_break_free(break_timer, required_hold):
		_break_free()

func _break_free() -> void:
	var dir: float = 1.0 if tilt_smoothed >= 0.0 else -1.0
	ball.release(Vector2(dir * KICK_SPEED, 60.0))
	ball.trigger_hit_flash()
	grace_timer = GRACE_TIME
	break_timer = 0.0
	_burst(ball.position, TEAL, 9)
	_popup("FREE!", ball.position + Vector2(0.0, -34.0), TEAL, 34)
	_shake(3.5)
	_play("break")

func _lose_life() -> void:
	if PinballLogic.can_lose_life(life_cooldown):
		life_cooldown = LIFE_COOLDOWN
		lives -= 1
		combo = 0
		combo_timer = 0.0
		GameLog.warning("Life lost at y=%d, %d left" % [int(ball.position.y), lives])
		_burst(ball.position, RED, 20)
		_flash(RED, 0.28, true)
		_shake(12.0)
		_buzz(120)
		if lives <= 0:
			_play("over")
			_end_run("RUN OVER")
			return
		_play("life")
	_respawn_ball()

func _end_run(title: String) -> void:
	var mode: String = String(settings["mode"])
	var best_map: Dictionary = settings["best"]
	var final_score: int = int(score)
	var is_new_best: bool = final_score > run_start_best
	if final_score > int(best_map[mode]):
		best_map[mode] = final_score
	if current_scroll_speed > float(settings["best_speed"]):
		settings["best_speed"] = current_scroll_speed
	SettingsStore.save_settings(settings)
	best_dirty = false
	GameLog.info("Run ended (%s): score %d, mode %s, new best %s" % [
		title, final_score, mode, str(is_new_best)])

	_park_ball()
	left_flipper.reset_state()
	right_flipper.reset_state()

	result_title_label.text = "NEW BEST!" if is_new_best else title
	result_title_label.add_theme_color_override("font_color", GOLD if is_new_best else MUTED)
	result_score_label.text = "%d" % final_score
	result_badge_label.visible = false
	result_best_label.text = "Best (%s) %d" % [mode.capitalize(), int(best_map[mode])]
	result_meta_label.text = "%ds  ·  Top x%d" % [int(time_played), maxi(1, max_combo)]
	_show_screen("result")

func _begin_run() -> void:
	touches.clear()
	tilt_smoothed = 0.0
	var mode: String = String(settings["mode"])
	max_lives = HARD_MAX_LIVES if mode == "hard" else SIMPLE_MAX_LIVES
	lives = max_lives
	life_cooldown = 0.0
	near_miss_cooldown = 0.0
	time_played = 0.0
	obstacles_passed = 0
	current_scroll_speed = BASE_SPEED
	prev_scroll_speed = BASE_SPEED
	score = 0.0
	var best_map: Dictionary = settings["best"]
	run_start_best = int(best_map[mode])
	new_best_shown = false
	best_dirty = false
	best_save_timer = 0.0
	combo = 0
	max_combo = 0
	combo_timer = 0.0
	hit_timer = 0.0
	shake_strength = 0.0
	left_flipper.reset_state()
	right_flipper.reset_state()
	state = "play"
	_show_screen("none")
	GameLog.info("Run started, mode %s" % mode)
	_respawn_ball()
	_refresh_hud()
	_sync_music()

	# First run: show a brief non-blocking hint instead of a modal tutorial wall
	if not bool(settings["tutorial_seen"]):
		settings["tutorial_seen"] = true
		SettingsStore.save_settings(settings)
		_show_first_run_hint()

func _pause_game() -> void:
	if state != "play":
		return
	_show_screen("pause")
	GameLog.info("Paused")

func _resume() -> void:
	if screen != "pause":
		return
	touches.clear()
	state = "play"
	_show_screen("none")
	_sync_music()
	GameLog.info("Resumed")

func _on_quit_run() -> void:
	_end_run("RUN ENDED")

func _park_ball() -> void:
	ball.attached = false
	ball.freeze = true
	ball.freeze_mode = RigidBody2D.FREEZE_MODE_KINEMATIC
	ball.linear_velocity = Vector2.ZERO
	ball.angular_velocity = 0.0
	ball.position = PARK_POS
	ball.visible = false
	ball.collision_layer = 0
	ball.collision_mask = 0
	ball.clear_trail()

func _retire_ball(old: Ball) -> void:
	old.attached = false
	old.freeze = true
	old.freeze_mode = RigidBody2D.FREEZE_MODE_KINEMATIC
	old.linear_velocity = Vector2.ZERO
	old.angular_velocity = 0.0
	old.collision_layer = 0
	old.collision_mask = 0
	old.visible = false
	old.clear_trail()
	old.queue_free()

func _effects_low() -> bool:
	return String(settings["effects"]) == "low" or auto_low

func _burst(pos: Vector2, color: Color, amount: int) -> void:
	if _effects_low():
		return
	var p: CPUParticles2D = CPUParticles2D.new()
	p.position = pos
	p.amount = amount
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.45
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 260.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = color
	add_child(p)
	p.emitting = true
	get_tree().create_timer(0.75).timeout.connect(p.queue_free)

func _popup(text: String, pos: Vector2, color: Color, size: int = 32) -> void:
	if _effects_low():
		return
	var l: Label = Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = pos - Vector2(120.0, 24.0)
	l.custom_minimum_size = Vector2(240.0, 0.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.06, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	if font_bold != null:
		l.add_theme_font_override("font", font_bold)
	hud_layer.add_child(l)

	var tw: Tween = _ease_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 78.0, POPUP_S)
	tw.tween_property(l, "modulate:a", 0.0, POPUP_S)
	tw.set_parallel(false)
	tw.tween_callback(l.queue_free)

func _buzz(duration_ms: int) -> void:
	if bool(settings["haptics"]):
		Input.vibrate_handheld(duration_ms)

# ---- Settings callbacks ----
func _on_mode() -> void:
	settings["mode"] = "hard" if String(settings["mode"]) == "simple" else "simple"
	_save_and_refresh()

func _on_controls() -> void:
	settings["controls"] = "buttons" if String(settings["controls"]) == "tilt" else "tilt"
	_save_and_refresh()

func _on_ball() -> void:
	var i: int = BALL_STYLES.find(String(settings["ball"]))
	settings["ball"] = BALL_STYLES[(i + 1) % BALL_STYLES.size()]
	ball.set_style(String(settings["ball"]))
	_save_and_refresh()

func _on_effects() -> void:
	settings["effects"] = "low" if String(settings["effects"]) == "full" else "full"
	_save_and_refresh()

func _on_haptics() -> void:
	settings["haptics"] = not bool(settings["haptics"])
	_save_and_refresh()

func _on_music() -> void:
	settings["music"] = not bool(settings["music"])
	_sync_music()
	_save_and_refresh()

func _save_and_refresh() -> void:
	SettingsStore.save_settings(settings)
	_refresh_menu_labels()

func _respawn_ball() -> void:
	if ball != null:
		_retire_ball(ball)

	ball = Ball.new()
	ball.collision_mask = LAYER_WORLD | LAYER_BARS
	ball.set_style(String(settings["ball"]))
	add_child(ball)
	ball.position = _find_clear_spawn()
	GameLog.debug("Ball placed at (%d, %d)" % [int(ball.position.x), int(ball.position.y)])

	wedge_timer = 0.0
	break_timer = 0.0
	grace_timer = GRACE_TIME

func _find_clear_spawn() -> Vector2:
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = Ball.RADIUS + 8.0

	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = LAYER_BARS
	query.exclude = [ball.get_rid()]

	for dy: float in [0.0, 40.0, -40.0, 80.0, -80.0, 120.0, -120.0]:
		for x: float in [BALL_START.x, 300.0, 780.0, 180.0, 900.0, 80.0, 1000.0]:
			var p: Vector2 = Vector2(x, BALL_START.y + dy)
			query.transform = Transform2D(0.0, p)
			if space.intersect_shape(query, 1).is_empty():
				return p

	GameLog.warning("No clear spawn near the start, using default point")
	return BALL_START

func _update_chunks(delta: float) -> void:
	for c_item: Variant in chunks:
		var c: Node2D = c_item as Node2D
		var prev_y: float = c.position.y
		c.position.y -= current_scroll_speed * delta
		if PinballLogic.crossed_above(prev_y, c.position.y, ball.position.y, CHUNK_H):
			obstacles_passed += 1

	var keep: Array = []
	for c_item: Variant in chunks:
		var c: Node2D = c_item as Node2D
		if PinballLogic.should_recycle(c.position.y, CHUNK_H):
			c.queue_free()
		else:
			keep.append(c)
	chunks = keep

	var lowest: float = -INF
	for c_item: Variant in chunks:
		var c: Node2D = c_item as Node2D
		lowest = maxf(lowest, c.position.y)
	for y_item: Variant in PinballLogic.rows_to_fill(lowest, H, CHUNK_H):
		_spawn_chunk(float(y_item))

func _gravity_at_ball() -> float:
	var zones: Array = []
	for c_item: Variant in chunks:
		var c: Node2D = c_item as Node2D
		zones.append({"y": c.position.y, "g": c.get_meta("gravity_scale")})
	return PinballLogic.gravity_at(ball.position.y, zones, CHUNK_H, DEFAULT_GRAVITY)

func _collect_stars() -> void:
	for c_item: Variant in chunks:
		var c: Node2D = c_item as Node2D
		for child: Node in c.get_children():
			if child is Star:
				var s: Star = child as Star
				if s.collected:
					continue
				if ball.global_position.distance_to(s.global_position) < PICK_RADIUS:
					_collect_star(s)
					if s.kind == "black":
						return

func _collect_star(star: Star) -> void:
	star.collected = true
	var pos: Vector2 = star.global_position
	var kind: String = star.kind
	star.queue_free()

	if kind == "black":
		score = maxf(0.0, score - STAR_BLACK)
		combo = 0
		combo_timer = 0.0
		GameLog.info("Black star hit, -%d score" % int(STAR_BLACK))
		_popup("-%d" % int(STAR_BLACK), pos, RED, 38)
		_burst(pos, RED, 14)
		_shake(8.0)
		_lose_life()
		return

	if kind == "clear":
		if lives < max_lives:
			lives += 1
			_popup("+1 LIFE", pos, GREEN, 40)
		else:
			score += STAR_CLEAR_BONUS
			_popup("+%d" % int(STAR_CLEAR_BONUS), pos, GREEN, 38)
		_burst(pos, GREEN, 14)
		_flash(GREEN, 0.16)
		_play("extra_life")
		return

	combo = PinballLogic.next_combo(combo, combo_timer)
	max_combo = maxi(max_combo, combo)
	combo_timer = COMBO_WINDOW
	var gain: float = STAR_GOLD if kind == "gold" else STAR_WHITE
	score += gain
	var star_color: Color = Star.COLORS.get(kind, Color.WHITE) as Color
	_popup("+%d" % int(gain), pos, star_color, 36 if kind == "gold" else 32)
	_burst(pos, star_color, 10 if kind == "gold" else 8)
	_play("star", PinballLogic.combo_pitch(combo))

func _pick_star_kind() -> String:
	var roll: float = randf()
	if roll < 0.05:
		return "clear"
	if roll < 0.20:
		return "black"
	if roll < 0.45:
		return "gold"
	return "white"

func _add_star(chunk: Node2D, pos: Vector2) -> void:
	var s: Star = Star.new()
	s.kind = _pick_star_kind()
	s.position = pos
	chunk.add_child(s)

func _refresh_hud() -> void:
	if hud_root == null or state != "play":
		return
	var mode: String = String(settings["mode"])
	var best_map: Dictionary = settings["best"]
	var best: int = int(best_map[mode])
	var shown: int = int(score)

	score_label.text = "%d" % shown
	best_hud_label.text = "BEST %d" % best
	new_badge_label.visible = (run_start_best > 0 and shown > run_start_best)

	# Minimal life dots top-right
	var dots: String = ""
	for i in range(max_lives):
		dots += "● " if i < lives else "○ "
	lives_label.text = dots.strip_edges()

	# Teal speed bar + gold ghost marker at best speed reached
	var ratio: float = PinballLogic.speed_ratio(current_scroll_speed, BASE_SPEED, MAX_SPEED)
	speed_fill.size.x = SPEED_BAR_W * ratio
	speed_fill.color = TEAL
	var best_spd: float = float(settings["best_speed"])
	var ghost_ratio: float = PinballLogic.speed_ratio(best_spd, BASE_SPEED, MAX_SPEED)
	speed_ghost_mark.visible = ghost_ratio > 0.02
	speed_ghost_mark.position.x = clampf(SPEED_BAR_W * ghost_ratio - 1.5, 0.0, SPEED_BAR_W - 3.0)

	# Dynamic status stack (combo color escalates with tier)
	var show_combo: bool = combo >= 2
	combo_label.visible = show_combo
	if show_combo:
		combo_label.text = "COMBO x%d" % combo
		var tier: int = PinballLogic.combo_tier(combo)
		var combo_col: Color = TEXT
		if tier == 2:
			combo_col = TEAL
		elif tier == 3:
			combo_col = GOLD
		elif tier >= 4:
			combo_col = AMBER
		combo_label.add_theme_color_override("font_color", combo_col)

	if ball.attached:
		var window: float = PinballLogic.escape_window(ball.position.y, current_scroll_speed)
		warning_label.visible = true
		warning_label.text = "ESCAPE %.1fs" % window
		warning_label.add_theme_color_override("font_color", RED if window < 1.2 else AMBER)
		hint_label.visible = true
		hint_label.text = "Tilt hard to break free" if String(settings["controls"]) == "tilt" else "Hold steer to break free"
	elif wedge_timer >= WARN_TIME:
		warning_label.visible = true
		warning_label.text = "STUCK!"
		warning_label.add_theme_color_override("font_color", AMBER)
		hint_label.visible = false
	else:
		warning_label.visible = false
		hint_label.visible = false

	status_stack.visible = show_combo or warning_label.visible

# Side walls, bouncy floor, and bottom sloped guide aprons
func _make_walls() -> void:
	for x: float in [-10.0, W + 10.0]:
		var wall: StaticBody2D = StaticBody2D.new()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2(20.0, H * 4.0)
		var col: CollisionShape2D = CollisionShape2D.new()
		col.shape = shape
		wall.add_child(col)
		wall.position = Vector2(x, H * 0.5)
		add_child(wall)

	var floor_body: StaticBody2D = StaticBody2D.new()
	var floor_shape: RectangleShape2D = RectangleShape2D.new()
	floor_shape.size = Vector2(W + 200.0, 20.0)
	var floor_col: CollisionShape2D = CollisionShape2D.new()
	floor_col.shape = floor_shape
	floor_body.add_child(floor_col)
	floor_body.position = Vector2(W * 0.5, H + 10.0)
	var floor_mat: PhysicsMaterial = PhysicsMaterial.new()
	floor_mat.bounce = 0.65
	floor_mat.friction = 0.1
	floor_body.physics_material_override = floor_mat
	add_child(floor_body)

	_make_apron(Vector2(8.0, APRON_TOP_Y), Vector2(APRON_END_X, APRON_END_Y))
	_make_apron(Vector2(W - 8.0, APRON_TOP_Y), Vector2(W - APRON_END_X, APRON_END_Y))

func _make_apron(a: Vector2, b: Vector2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	var seg: SegmentShape2D = SegmentShape2D.new()
	seg.a = a
	seg.b = b
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = seg
	body.add_child(col)
	var mat: PhysicsMaterial = PhysicsMaterial.new()
	mat.bounce = 0.25
	mat.friction = 0.08
	body.physics_material_override = mat
	add_child(body)

# One chunk: gravity zone, up to three bar rows, optional pop-bumper, and stars
func _spawn_chunk(y: float) -> void:
	var chunk: AnimatableBody2D = AnimatableBody2D.new()
	chunk.position = Vector2(0.0, y)
	chunk.add_to_group("chunk")
	chunk.collision_layer = LAYER_BARS
	chunk.collision_mask = 0

	var grav_choices: Array = [0.3, 0.3, 0.15, 0.5]
	var g: float = float(grav_choices[randi() % grav_choices.size()])
	chunk.set_meta("gravity_scale", g)
	var bar_color: Color = Color(String(ZONE_COLORS.get(g, BAR_COLOR)))

	chunk_bars.clear()
	chunk_rows.clear()
	var band_h: float = CHUNK_H / 3.0
	for band in range(3):
		if randf() < 0.8:
			var row_y: float = float(band) * band_h + randf_range(20.0, band_h - 20.0 - BAR_H)
			var gap_w: float = randf_range(GAP_MIN, GAP_MAX)
			var gap_x: float = randf_range(26.0, W - gap_w - 26.0)
			_add_bar(chunk, row_y, gap_x, gap_w, bar_color)
			chunk_rows.append({"y": row_y, "gap_x": gap_x, "gap_w": gap_w, "checked": false})
	chunk.set_meta("bar_rows", chunk_rows.duplicate(true))

	_place_bumper(chunk, bar_color)
	_place_stars(chunk)
	add_child(chunk)
	chunks.append(chunk)

func _place_bumper(chunk: Node2D, accent: Color) -> void:
	if randf() > BUMPER_CHANCE:
		return
	for _attempt in range(12):
		var p: Vector2 = Vector2(randf_range(120.0, W - 120.0), randf_range(80.0, CHUNK_H - 80.0))
		if _clear_of_bars(p, BUMPER_CLEARANCE):
			var bmp: Node2D = BumperScript.new() as Node2D
			bmp.position = p
			bmp.set("accent", accent)
			chunk.add_child(bmp)
			return

func _place_stars(chunk: Node2D) -> void:
	for _i in range(STARS_PER_CHUNK):
		if randf() > STAR_CHANCE:
			continue
		for _attempt in range(12):
			var p: Vector2 = Vector2(randf_range(50.0, W - 50.0), randf_range(30.0, CHUNK_H - 30.0))
			if _clear_of_bars(p, STAR_CLEARANCE):
				_add_star(chunk, p)
				break

func _clear_of_bars(p: Vector2, clearance: float) -> bool:
	for r_item: Variant in chunk_bars:
		var r: Rect2 = r_item as Rect2
		if r.grow(clearance).has_point(p):
			return false
	return true

func _add_bar(chunk: Node2D, y: float, gap_x: float, gap_w: float, color: Color) -> void:
	_add_rect(chunk, 0.0, y, gap_x, BAR_H, color)
	_add_rect(chunk, gap_x + gap_w, y, W - gap_x - gap_w, BAR_H, color)

func _add_rect(parent: Node2D, x: float, y: float, w: float, h: float, color: Color) -> void:
	if w <= 0.0:
		return
	chunk_bars.append(Rect2(x, y, w, h))
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(w, h)
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(x + w * 0.5, y + h * 0.5)
	parent.add_child(col)

	var panel: Panel = Panel.new()
	panel.position = Vector2(x, y)
	panel.size = Vector2(w, h)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _bar_style(color))
	parent.add_child(panel)
