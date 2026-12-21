class_name Bumper
extends Node2D

# Arcade pop-bumper placed inside chunks to reinforce the pinball table feel.
const RADIUS := 28.0
const HIT_COOLDOWN := 0.20
const FLASH_TIME := 0.25

var accent: Color = Color("#4fd1c5")
var flash_timer: float = 0.0
var cooldown: float = 0.0

# Returns true if the bumper accepted the hit (not on cooldown)
func trigger_hit() -> bool:
	if cooldown > 0.0:
		return false
	flash_timer = FLASH_TIME
	cooldown = HIT_COOLDOWN
	queue_redraw()
	return true

func _process(delta: float) -> void:
	var dirty: bool = flash_timer > 0.0 or cooldown > 0.0
	flash_timer = maxf(0.0, flash_timer - delta)
	cooldown = maxf(0.0, cooldown - delta)
	if dirty:
		queue_redraw()

func _draw() -> void:
	var flash_t: float = clampf(flash_timer / FLASH_TIME, 0.0, 1.0)
	var r: float = RADIUS + flash_t * 5.0
	var ring_color: Color = accent.lightened(flash_t * 0.7)

	# Expanding ping ring on hit
	if flash_t > 0.0:
		draw_arc(Vector2.ZERO, r + (1.0 - flash_t) * 18.0, 0.0, TAU, 28, Color(ring_color.r, ring_color.g, ring_color.b, flash_t * 0.6), 3.0)

	# Dark outer housing rim
	draw_circle(Vector2.ZERO, r + 4.0, Color(0.04, 0.05, 0.09, 0.92))
	# Colored bumper ring
	draw_circle(Vector2.ZERO, r, ring_color)
	# Inner metallic dome
	draw_circle(Vector2.ZERO, r * 0.64, Color("#151b2c"))
	draw_circle(Vector2.ZERO, r * 0.42, accent.lightened(0.2 + flash_t * 0.5))
	# Specular highlight dot
	draw_circle(Vector2(-r * 0.16, -r * 0.16), r * 0.14, Color(1.0, 1.0, 1.0, 0.7))
