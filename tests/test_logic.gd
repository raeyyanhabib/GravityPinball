extends SceneTree

# Headless unit tests for pure game rules and save-data sanitization.
# Run: godot --headless --path . --script res://tests/test_logic.gd

var passed: int = 0
var failed: int = 0

func _init() -> void:
	_test_speed()
	_test_escape_and_wedge()
	_test_chunks_and_gravity()
	_test_new_helpers()
	_test_settings_sanitize()

	print("RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + label)

func _near(a: float, b: float, eps: float = 0.001) -> bool:
	return absf(a - b) <= eps

func _test_speed() -> void:
	var s0: float = PinballLogic.speed_for(0.0, 0, 90.0, 360.0, 180.0)
	_check(_near(s0, 90.0), "speed_for starts at base speed")
	var s_cap: float = PinballLogic.speed_for(200.0, 100, 90.0, 360.0, 180.0)
	_check(_near(s_cap, 360.0), "speed_for clamps at max speed")
	_check(_near(PinballLogic.speed_ratio(90.0, 90.0, 360.0), 0.0), "speed_ratio min")
	_check(_near(PinballLogic.speed_ratio(225.0, 90.0, 360.0), 0.5), "speed_ratio mid")
	_check(_near(PinballLogic.speed_ratio(500.0, 90.0, 360.0), 1.0), "speed_ratio clamped high")

func _test_escape_and_wedge() -> void:
	_check(is_inf(PinballLogic.escape_window(300.0, 0.0)), "escape_window inf at zero speed")
	_check(_near(PinballLogic.escape_window(300.0, 100.0), 3.0), "escape_window y/speed")
	_check(PinballLogic.is_stuck_motion(Vector2(0.0, -100.0), 100.0, 25.0), "stuck when moving with bar")
	_check(not PinballLogic.is_stuck_motion(Vector2(0.0, 200.0), 100.0, 25.0), "not stuck when falling")
	_check(_near(PinballLogic.next_wedge_timer(0.5, 0.1, true, true, true), 0.6), "wedge grows")
	_check(_near(PinballLogic.next_wedge_timer(0.5, 0.1, false, true, true), 0.0), "wedge resets if not touching")
	_check(_near(PinballLogic.next_wedge_timer(0.5, 0.1, true, true, false), 0.0), "wedge resets during grace")
	_check(PinballLogic.should_pin(1.6, 1.6), "should_pin threshold")
	_check(_near(PinballLogic.next_break_timer(0.1, 0.1, true), 0.2), "break grows")
	_check(_near(PinballLogic.next_break_timer(0.1, 0.1, false), 0.0), "break resets")
	_check(PinballLogic.should_break_free(0.25, 0.25), "should_break_free threshold")
	_check(PinballLogic.can_lose_life(0.0), "can_lose_life ready")
	_check(not PinballLogic.can_lose_life(0.4), "can_lose_life cooldown")

func _test_chunks_and_gravity() -> void:
	_check(PinballLogic.crossed_above(100.0, -210.0, 400.0, 600.0), "crossed_above detects pass")
	_check(not PinballLogic.crossed_above(-210.0, -250.0, 400.0, 600.0), "crossed_above fires once")
	_check(PinballLogic.should_recycle(-601.0, 600.0), "should_recycle true below -chunk_h")
	_check(not PinballLogic.should_recycle(-599.0, 600.0), "should_recycle false while visible")
	var rows: Array = PinballLogic.rows_to_fill(1200.0, 1920.0, 600.0)
	_check(rows.size() == 2 and _near(float(rows[0]), 1800.0) and _near(float(rows[1]), 2400.0), "rows_to_fill adds below screen")
	var zones: Array = [{"y": 0.0, "g": 0.15}, {"y": 600.0, "g": 0.5}]
	_check(_near(PinballLogic.gravity_at(150.0, zones, 600.0, 0.3), 0.15), "gravity_at floaty zone")
	_check(_near(PinballLogic.gravity_at(750.0, zones, 600.0, 0.3), 0.5), "gravity_at heavy zone")
	_check(_near(PinballLogic.gravity_at(1800.0, zones, 600.0, 0.3), 0.3), "gravity_at default fallback")

func _test_new_helpers() -> void:
	_check(PinballLogic.trail_length_for_speed(0.0, 900.0, 4, 16, false) == 4, "trail min length")
	_check(PinballLogic.trail_length_for_speed(900.0, 900.0, 4, 16, false) == 16, "trail max length")
	_check(PinballLogic.trail_length_for_speed(900.0, 900.0, 4, 16, true) == 0, "trail off in low effects")
	_check(_near(PinballLogic.effective_break_hold(0.25, 90.0, 90.0, 360.0, 0.16), 0.25), "break hold at base speed")
	_check(_near(PinballLogic.effective_break_hold(0.25, 360.0, 90.0, 360.0, 0.16), 0.16), "break hold faster at max speed")
	_check(PinballLogic.next_combo(0, 0.0) == 1, "combo starts at 1")
	_check(PinballLogic.next_combo(2, 1.5) == 3, "combo increments within window")
	_check(PinballLogic.next_combo(4, 0.0) == 1, "combo resets after timeout")
	var kl: Vector2 = PinballLogic.flipper_kick_velocity(true, 240.0, 760.0)
	var kr: Vector2 = PinballLogic.flipper_kick_velocity(false, 240.0, 760.0)
	_check(kl.x > 0.0 and kl.y < 0.0, "left flipper kicks up-right")
	_check(kr.x < 0.0 and kr.y < 0.0, "right flipper kicks up-left")
	var bv: Vector2 = PinballLogic.bumper_bounce_velocity(Vector2(100.0, 100.0), Vector2(100.0, 100.0), 640.0)
	_check(_near(bv.length(), 640.0) and bv.y < 0.0, "bumper bounce fallback upward")
	_check(PinballLogic.zone_name(0.15) == "FLOATY", "zone_name floaty")
	_check(PinballLogic.zone_name(0.3) == "NORMAL", "zone_name normal")
	_check(PinballLogic.zone_name(0.5) == "HEAVY", "zone_name heavy")

func _test_settings_sanitize() -> void:
	var dirty: Dictionary = {
		"mode": "invalid",
		"controls": "gamepad",
		"ball": "neon",
		"effects": "ultra",
		"haptics": "yes",
		"music": false,
		"tutorial_seen": true,
		"best": {"simple": -50, "hard": 123.7, "extra": 99},
		"unknown_key": "drop_me",
	}
	var clean: Dictionary = SettingsStore.sanitize(dirty)
	_check(int(clean["version"]) == SettingsStore.VERSION, "version set to current")
	_check(String(clean["mode"]) == "simple", "invalid mode falls back")
	_check(String(clean["controls"]) == "tilt", "invalid controls fall back")
	_check(String(clean["ball"]) == "off_white", "invalid ball falls back")
	_check(String(clean["effects"]) == "full", "invalid effects fall back")
	_check(bool(clean["haptics"]) == true, "non-bool haptics falls back")
	_check(bool(clean["music"]) == false, "bool music preserved")
	_check(bool(clean["tutorial_seen"]) == true, "bool tutorial_seen preserved")
	var best: Dictionary = clean["best"]
	_check(int(best["simple"]) == 0, "negative best clamped to 0")
	_check(int(best["hard"]) == 123, "float best cast to int")
	_check(not best.has("extra"), "unknown best mode dropped")
	_check(not clean.has("unknown_key"), "unknown top-level key dropped")
