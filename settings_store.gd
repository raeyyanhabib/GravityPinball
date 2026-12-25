extends RefCounted
class_name SettingsStore

# Saved to user://save.json on the device. Only known keys are kept.
const PATH := "user://save.json"
const TMP_NAME := "save.json.tmp"
const VERSION := 4

const DEFAULTS := {
	"version": VERSION,
	"mode": "simple",
	"controls": "tilt",
	"ball": "off_white",
	"effects": "full",
	"haptics": true,
	"music": true,
	"tutorial_seen": false,
	"best_speed": 90.0,
	"best": {"simple": 0, "hard": 0},
}

const VALID_MODES := ["simple", "hard"]
const VALID_CONTROLS := ["tilt", "buttons"]
const VALID_BALLS := ["off_white", "silver", "black", "white"]
const VALID_EFFECTS := ["full", "low"]

# Load the save file, or return defaults if it's missing or broken
static func load_settings() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return DEFAULTS.duplicate(true)

	var file: FileAccess = FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		GameLog.warning("Could not open save file, using defaults")
		return DEFAULTS.duplicate(true)

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		GameLog.warning("Save file was not valid JSON, using defaults")
		return DEFAULTS.duplicate(true)

	return sanitize(parsed as Dictionary)

# Keep only known keys, fix wrong types, and fill gaps from defaults.
# Anything that can't be fixed falls back to its default.
static func sanitize(data: Dictionary) -> Dictionary:
	var result: Dictionary = DEFAULTS.duplicate(true)
	result["version"] = VERSION
	result["mode"] = _pick(data.get("mode"), VALID_MODES, String(DEFAULTS["mode"]))
	result["controls"] = _pick(data.get("controls"), VALID_CONTROLS, String(DEFAULTS["controls"]))
	result["ball"] = _pick(data.get("ball"), VALID_BALLS, String(DEFAULTS["ball"]))
	result["effects"] = _pick(data.get("effects"), VALID_EFFECTS, String(DEFAULTS["effects"]))
	result["haptics"] = _pick_bool(data.get("haptics"), bool(DEFAULTS["haptics"]))
	result["music"] = _pick_bool(data.get("music"), bool(DEFAULTS["music"]))
	result["tutorial_seen"] = _pick_bool(data.get("tutorial_seen"), bool(DEFAULTS["tutorial_seen"]))
	result["best_speed"] = _pick_float(data.get("best_speed"), 0.0, 1000.0, float(DEFAULTS["best_speed"]))

	var best: Variant = data.get("best")
	if best is Dictionary:
		var best_dict: Dictionary = best as Dictionary
		var out_best: Dictionary = result["best"]
		for mode_item: Variant in VALID_MODES:
			var mode: String = String(mode_item)
			var raw_score: Variant = best_dict.get(mode, 0)
			if raw_score is int or raw_score is float:
				out_best[mode] = maxi(0, int(raw_score))
			else:
				out_best[mode] = 0
	return result

# Use the value only if it's a string from the valid list
static func _pick(value: Variant, valid: Array, fallback: String) -> String:
	if value is String and valid.has(value):
		return value as String
	return fallback

# Use the value only if it's a boolean
static func _pick_bool(value: Variant, fallback: bool) -> bool:
	if value is bool:
		return value as bool
	return fallback

# Use the value only if it's numeric, clamped to [min_v, max_v]
static func _pick_float(value: Variant, min_v: float, max_v: float, fallback: float) -> float:
	if value is int or value is float:
		return clampf(float(value), min_v, max_v)
	return fallback

# Write to a temp file first, then swap it in.
# A crash mid-write can't leave a half-written save behind.
static func save_settings(data: Dictionary) -> bool:
	var clean: Dictionary = sanitize(data)
	var file: FileAccess = FileAccess.open("user://" + TMP_NAME, FileAccess.WRITE)
	if file == null:
		GameLog.error("Could not write save file")
		return false
	file.store_string(JSON.stringify(clean, "\t"))
	file.close()

	var dir: DirAccess = DirAccess.open("user://")
	if dir == null:
		GameLog.error("Could not open user folder to save")
		return false
	if dir.file_exists("save.json"):
		dir.remove("save.json")
	return dir.rename(TMP_NAME, "save.json") == OK
