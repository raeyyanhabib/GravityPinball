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
		# Ghost extra-life star: hollow outline + pulsing ring + center plus (+) for accessibility
		draw_arc(Vector2.ZERO, OUTER + 6.0, 0.0, TAU, 24, Color(c.r, c.g, c.b, 0.38 * pulse), 2.0)
		draw_colored_polygon(pts, Color(c.r, c.g, c.b, CLEAR_FILL_ALPHA * pulse))
		var ghost: PackedVector2Array = pts.duplicate()
		ghost.append(pts[0])
		draw_polyline(ghost, Color(c.r, c.g, c.b, pulse), 2.5)
		var arm: float = 6.0
		var plus_col: Color = Color(c.r, c.g, c.b, pulse)
		draw_line(Vector2(-arm, 0.0), Vector2(arm, 0.0), plus_col, 2.5)
		draw_line(Vector2(0.0, -arm), Vector2(0.0, arm), plus_col, 2.5)
		return

	if kind == "black":
		# Hazard star: pulsing red danger ring + center X mark so colour isn't the only cue
		var ring_r: float = OUTER + 6.0 + 3.0 * sin(time * BLINK_SPEED * 1.4)
		draw_arc(Vector2.ZERO, ring_r, 0.0, TAU, 24, Color(DANGER.r, DANGER.g, DANGER.b, 0.7 * pulse), 2.5)
		draw_colored_polygon(pts, Color(c.r, c.g, c.b, 0.96))
		var outline: PackedVector2Array = pts.duplicate()
		outline.append(pts[0])
		draw_polyline(outline, Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.92), 2.2)
		var x_arm: float = 5.5
		var x_col: Color = Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, 0.95)
		draw_line(Vector2(-x_arm, -x_arm), Vector2(x_arm, x_arm), x_col, 2.4)
		draw_line(Vector2(-x_arm, x_arm), Vector2(x_arm, -x_arm), x_col, 2.4)
		return

	# White or gold collectible star: diamond inner glint for gold, round gleam for white
	c.a = pulse
	draw_colored_polygon(pts, c)
	if kind == "gold":
		var dr: float = INNER * 0.65
		var diamond: PackedVector2Array = PackedVector2Array([
			Vector2(0.0, -dr), Vector2(dr, 0.0), Vector2(0.0, dr), Vector2(-dr, 0.0)
		])
		draw_colored_polygon(diamond, Color(1.0, 1.0, 1.0, 0.65 * pulse))
	else:
		draw_circle(Vector2.ZERO, INNER * 0.45, Color(1.0, 1.0, 1.0, 0.55 * pulse))
