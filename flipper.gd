class_name Flipper
extends AnimatableBody2D

const LEN := 165.0              # length of the flipper arm
const THICK := 28.0             # thickness of the flipper arm
const EASE_UP := 28.0           # snappy kick upward
const EASE_DOWN := 12.0         # smooth return to rest
const REST_ANGLE := 0.42        # resting angle (left flipper: down-right)
const UP_ANGLE := -0.58         # raised angle (left flipper: up-right)
const HOLD_TIME := 0.18         # seconds the flipper stays raised after kicking
const KICK_COOLDOWN := 0.24     # minimum time between auto-kicks
const FLASH_TIME := 0.22        # highlight flash duration on kick
const COLOR_HEX := "#4fd1c5"
const HOUSING_HEX := "#1a2238"

var is_left: bool = true        # which side this flipper is on
var hold_timer: float = 0.0     # > 0 while raised after an auto-kick
var cooldown_timer: float = 0.0 # prevents double-triggering on one contact
var flash_timer: float = 0.0    # visual flash on kick

func _ready() -> void:
	sync_to_physics = true
	collision_layer = 1
	collision_mask = 0

	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(LEN, THICK)
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(LEN / 2.0, 0.0)   # shape starts at the pivot
	add_child(col)

	# Calm material so passive contact never erratically flicks the ball
	var mat: PhysicsMaterial = PhysicsMaterial.new()
	mat.bounce = 0.15
	mat.friction = 0.1
	physics_material_override = mat

	rotation = _target_angle()

# Trigger an automatic upward kick if cooldown allows
func kick() -> bool:
	if cooldown_timer > 0.0:
		return false
	hold_timer = HOLD_TIME
	cooldown_timer = KICK_COOLDOWN
	flash_timer = FLASH_TIME
	return true

func is_kicking() -> bool:
	return hold_timer > 0.0

func reset_state() -> void:
	hold_timer = 0.0
	cooldown_timer = 0.0
	flash_timer = 0.0
	rotation = _target_angle()
	queue_redraw()

# Tip endpoint in global coordinates for clean segment collision tests
func get_tip_global() -> Vector2:
	return to_global(Vector2(LEN, 0.0))

func _target_angle() -> float:
	var a: float = UP_ANGLE if hold_timer > 0.0 else REST_ANGLE
	if not is_left:
		a = PI - a              # mirror the angle for the right flipper
	return a

func _physics_process(delta: float) -> void:
	hold_timer = maxf(0.0, hold_timer - delta)
	cooldown_timer = maxf(0.0, cooldown_timer - delta)
	flash_timer = maxf(0.0, flash_timer - delta)

	var rate: float = EASE_UP if hold_timer > 0.0 else EASE_DOWN
	var weight: float = 1.0 - exp(-rate * delta)
	rotation = lerp_angle(rotation, _target_angle(), weight)
	queue_redraw()

func _draw() -> void:
	var base: Color = Color(COLOR_HEX)
	var flash_t: float = clampf(flash_timer / FLASH_TIME, 0.0, 1.0)
	var c: Color = base.lightened(flash_t * 0.55)
	var bevel: Color = c.lightened(0.35)
	var housing: Color = Color(HOUSING_HEX)

	# Shadow/bezel beneath the arm
	draw_rect(Rect2(0.0, -THICK * 0.5 + 3.0, LEN, THICK), Color(0.0, 0.0, 0.0, 0.35))

	# Main capsule arm
	draw_rect(Rect2(0.0, -THICK * 0.5, LEN, THICK), c)
	draw_circle(Vector2.ZERO, THICK * 0.5 + 3.0, housing)
	draw_circle(Vector2.ZERO, THICK * 0.5, c)
	draw_circle(Vector2(LEN, 0.0), THICK * 0.5, c)

	# Highlight bevel along the top edge facing the playfield
	var bevel_y: float = -THICK * 0.25 if is_left else THICK * 0.25
	draw_line(Vector2(14.0, bevel_y), Vector2(LEN - 10.0, bevel_y), bevel, 3.0)

	# Pivot bolt cap
	draw_circle(Vector2.ZERO, THICK * 0.24, Color("#f2f4f8"))
	draw_circle(Vector2.ZERO, THICK * 0.12, housing)
