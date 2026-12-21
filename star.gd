extends Node2D
class_name Star

# A blinking 10-point star. Collected by the ball in main.gd.
# Kinds: white (+20), gold (+50), black (-50 & -1 life), clear (ghost star, +1 life).
const OUTER := 20.0
const INNER := 9.0
const BLINK_SPEED := 4.5
const SPIN_SPEED := 0.55
const COLORS := {
	"white": Color("#ffffff"),
	"gold": Color("#f6c343"),
	"black": Color("#11131a"),
	"clear": Color("#68d391"),
}
const OUTLINE := Color("#c9ced8")   # black star gets a light outline so it's visible
const DANGER := Color("#f04e5a")    # danger pulse ring for black stars
const CLEAR_FILL_ALPHA := 0.18      # how see-through the clear star is

var kind: String = "white"
var time: float = 0.0
var collected: bool = false         # guards against double-collection in one frame

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var pulse: float = 0.65 + 0.35 * sin(time * BLINK_SPEED)
	var scale_pulse: float = 1.0 + 0.08 * sin(time * BLINK_SPEED)
	var base_rot: float = -PI * 0.5 + time * SPIN_SPEED
	var c: Color = COLORS.get(kind, COLORS["white"]) as Color

	var pts: PackedVector2Array = PackedVector2Array()
	for i in range(10):
		var r: float = (OUTER if i % 2 == 0 else INNER) * scale_pulse
		var a: float = base_rot + float(i) * PI / 5.0
		pts.append(Vector2(cos(a), sin(a)) * r)

	if kind == "clear":
		# Ghost extra-life star: faint emerald fill with crisp pulsing outline + ring
		draw_arc(Vector2.ZERO, OUTER + 6.0, 0.0, TAU, 24, Color(c.r, c.g, c.b, 0.38 * pulse), 2.0)
		draw_colored_polygon(pts, Color(c.r, c.g, c.b, CLEAR_FILL_ALPHA * pulse))
		var ghost: PackedVector2Array = pts.duplicate()
		ghost.append(pts[0])
		draw_polyline(ghost, Color(c.r, c.g, c.b, pulse), 2.5)
		return

	if kind == "black":
		# Danger halo ring so hazards never read like safe collectibles
		var ring_r: float = OUTER + 6.0 + 3.0 * sin(time * BLINK_SPEED * 1.4)
		draw_arc(Vector2.ZERO, ring_r, 0.0, TAU, 24, Color(DANGER.r, DANGER.g, DANGER.b, 0.65 * pulse), 2.5)
		draw_colored_polygon(pts, Color(c.r, c.g, c.b, 0.95))
		var outline: PackedVector2Array = pts.duplicate()
		outline.append(pts[0])
		draw_polyline(outline, Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.9), 2.2)
		return

	# White or gold collectible star with subtle inner gleam
	c.a = pulse
	draw_colored_polygon(pts, c)
	draw_circle(Vector2.ZERO, INNER * 0.5, Color(1.0, 1.0, 1.0, 0.55 * pulse))
