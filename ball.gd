class_name Ball
extends RigidBody2D

const RADIUS := 22.0
const MAX_SPEED := 900.0
const TILT_FORCE := 680.0
const TRAIL_MIN := 4
const TRAIL_MAX := 16
const FLASH_DURATION := 0.25

# Ball colors. Black gets a silver outline so it stays readable on navy.
const COLORS := {
	"off_white": Color("#f2f4f8"),
	"silver": Color("#c9ced8"),
	"black": Color("#0b0b0f"),
	"white": Color("#ffffff"),
}

var tilt: float = 0.0
var attached: bool = false          # true while pinned to a bar
var style: String = "off_white"     # set from the menu
var trail_length: int = TRAIL_MAX   # main.gd scales by speed, 0 in low effects
var trail: Array = []               # recent global positions, newest last
var flash_timer: float = 0.0        # fades after a bar, bumper, or flipper hit

func _ready() -> void:
	gravity_scale = 0.3
	lock_rotation = true
	contact_monitor = true
	max_contacts_reported = 8
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = RADIUS
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	add_child(col)
	var mat: PhysicsMaterial = PhysicsMaterial.new()
	mat.bounce = 0.4
	mat.friction = 0.18
	physics_material_override = mat

# Record trail only while visible and free, and decay the hit flash
func _process(delta: float) -> void:
	flash_timer = maxf(0.0, flash_timer - delta)
	if visible and not freeze and trail_length > 0:
		trail.append(global_position)
		while trail.size() > trail_length:
			trail.pop_front()
	elif not trail.is_empty():
		trail.clear()
	queue_redraw()

func _physics_process(_delta: float) -> void:
	if attached:
		return                  # main.gd moves the ball while pinned
	apply_central_force(Vector2(tilt * TILT_FORCE, 0.0))
	if linear_velocity.length() > MAX_SPEED:
		linear_velocity = linear_velocity.limit_length(MAX_SPEED)

# Freeze the ball so a bar can carry it
func attach() -> void:
	attached = true
	freeze = true
	freeze_mode = RigidBody2D.FREEZE_MODE_KINEMATIC
	trail.clear()

# Unfreeze and give the ball a starting velocity
func release(kick: Vector2) -> void:
	attached = false
	freeze = false
	linear_velocity = kick

# Brief lighten + ring when hitting a bar, bumper, or flipper
func trigger_hit_flash() -> void:
	flash_timer = FLASH_DURATION

func clear_trail() -> void:
	trail.clear()

# Change the ball color from the menu
func set_style(new_style: String) -> void:
	style = new_style
	queue_redraw()

func _draw() -> void:
	var base: Color = COLORS.get(style, COLORS["off_white"]) as Color
	var flash_t: float = clampf(flash_timer / FLASH_DURATION, 0.0, 1.0)
	var fill: Color = base.lightened(flash_t * 0.65)

	# Trail: older points are smaller and more transparent (no outer halo)
	for i in range(trail.size()):
		var t: float = float(i + 1) / float(trail.size() + 1)
		var p: Vector2 = to_local(trail[i] as Vector2)
		var tr: float = RADIUS * (0.28 + t * 0.56)
		draw_circle(p, tr, Color(base.r, base.g, base.b, t * 0.28))

	# Expanding crisp ring on hard impact
	if flash_t > 0.0 and trail_length > 0:
		var ring_r: float = RADIUS + (1.0 - flash_t) * 18.0
		draw_arc(Vector2.ZERO, ring_r, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, flash_t * 0.55), 3.0)

	# Dark contrast ring so the ball separates cleanly from bright bars
	draw_circle(Vector2.ZERO, RADIUS + 2.5, Color(0.02, 0.03, 0.06, 0.88))
	draw_circle(Vector2.ZERO, RADIUS, fill)

	# Subtle specular highlight for a metallic pinball look
	var hi_alpha: float = 0.25 if style == "black" else 0.42
	draw_circle(Vector2(-RADIUS * 0.3, -RADIUS * 0.3), RADIUS * 0.24, Color(1.0, 1.0, 1.0, hi_alpha))

	if style == "black":
		draw_arc(Vector2.ZERO, RADIUS - 1.0, 0.0, TAU, 32, COLORS["silver"] as Color, 2.5)
