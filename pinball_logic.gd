extends RefCounted
class_name PinballLogic

# Pure game rules. No scene or physics here, so they can be tested headless.

# Scroll speed. Score S = T*O/5, driver = (T+S)/2, speed rises from base to top as driver reaches cap.
static func speed_for(time_played: float, obstacles: int, base: float, top: float, cap: float) -> float:
	var score: float = (time_played * float(obstacles)) / 5.0
	var driver: float = (time_played + score) / 2.0
	var factor: float = clampf(driver / maxf(1.0, cap), 0.0, 1.0)
	return lerpf(base, top, factor)

# Normalized progress from base speed to max speed (0..1)
static func speed_ratio(speed: float, base: float, top: float) -> float:
	return clampf((speed - base) / maxf(1.0, top - base), 0.0, 1.0)

# Dynamic trail length scaled by speed (0 in low effects)
static func trail_length_for_speed(speed: float, max_speed: float, min_len: int, max_len: int, low_effects: bool) -> int:
	if low_effects:
		return 0
	var t: float = clampf(speed / maxf(1.0, max_speed), 0.0, 1.0)
	return int(round(lerpf(float(min_len), float(max_len), t)))

# Scales break-free hold slightly shorter at high scroll speeds so pins stay fair
static func effective_break_hold(base_hold: float, scroll_speed: float, base_speed: float, max_speed: float, min_hold: float) -> float:
	var t: float = speed_ratio(scroll_speed, base_speed, max_speed)
	return lerpf(base_hold, min_hold, t)

# Consecutive star combo counter
static func next_combo(combo: int, combo_timer: float) -> int:
	if combo > 0 and combo_timer > 0.0:
		return combo + 1
	return 1

# Escalating combo tier for color and visual emphasis (0..4)
static func combo_tier(combo: int) -> int:
	if combo < 2:
		return 0
	if combo == 2:
		return 1
	if combo == 3:
		return 2
	if combo == 4:
		return 3
	return 4

# Pitch multiplier rising smoothly as a star combo grows
static func combo_pitch(combo: int) -> float:
	return clampf(1.0 + float(maxi(0, combo - 1)) * 0.08, 1.0, 1.6)

# True when the ball passes inside a gap closely brushing either bar edge
static func is_near_miss(ball_x: float, ball_radius: float, gap_x: float, gap_w: float, margin: float) -> bool:
	if ball_x <= gap_x or ball_x >= gap_x + gap_w:
		return false
	var left_clear: float = (ball_x - ball_radius) - gap_x
	var right_clear: float = (gap_x + gap_w) - (ball_x + ball_radius)
	var closest: float = minf(left_clear, right_clear)
	return closest >= 0.0 and closest <= margin

# Returns the first milestone crossed between prev_speed and new_speed, or -1.0
static func speed_milestone_crossed(prev_speed: float, new_speed: float, milestones: Array) -> float:
	for m_item: Variant in milestones:
		var m: float = float(m_item)
		if prev_speed < m and new_speed >= m:
			return m
	return -1.0

# Auto-kick flipper launch velocity (inward and upward)
static func flipper_kick_velocity(is_left: bool, kick_x: float, kick_y: float) -> Vector2:
	return Vector2(kick_x if is_left else -kick_x, -kick_y)

# Bumper radial bounce velocity with a slight upward bias so balls stay active
static func bumper_bounce_velocity(ball_pos: Vector2, bumper_pos: Vector2, bounce_speed: float) -> Vector2:
	var dir: Vector2 = ball_pos - bumper_pos
	if dir.length_squared() <= 0.0001:
		dir = Vector2.UP
	else:
		dir = dir.normalized()
	dir.y = minf(dir.y, -0.25)
	return dir.normalized() * bounce_speed

# Readable label for a gravity zone value
static func zone_name(g: float) -> String:
	if g <= 0.2:
		return "FLOATY"
	if g >= 0.4:
		return "HEAVY"
	return "NORMAL"

# Seconds until the bar carries the ball off the top
static func escape_window(ball_y: float, speed: float) -> float:
	if speed <= 0.0:
		return INF
	return maxf(0.0, ball_y / speed)

# Stuck = the ball moves with the bar. Bars move up at bar_speed.
static func is_stuck_motion(ball_velocity: Vector2, bar_speed: float, threshold: float) -> bool:
	var relative: Vector2 = ball_velocity + Vector2(0.0, bar_speed)
	return relative.length() < threshold

# The wedge timer only grows while every condition holds. Otherwise it resets.
static func next_wedge_timer(timer: float, delta: float, touching: bool, stuck: bool, can_pin: bool) -> float:
	if touching and stuck and can_pin:
		return timer + delta
	return 0.0

static func should_pin(timer: float, wedge_time: float) -> bool:
	return timer >= wedge_time

# Break-free timer grows while the player holds a hard tilt or steer button
static func next_break_timer(timer: float, delta: float, breaking: bool) -> float:
	if breaking:
		return timer + delta
	return 0.0

static func should_break_free(timer: float, hold: float) -> bool:
	return timer >= hold

static func can_lose_life(cooldown: float) -> bool:
	return cooldown <= 0.0

# A chunk counts once, when its bottom edge moves from at-or-below the ball to above it
static func crossed_above(prev_y: float, new_y: float, ball_y: float, chunk_h: float) -> bool:
	return prev_y + chunk_h >= ball_y and new_y + chunk_h < ball_y

# Chunks that have fully left the top are removed
static func should_recycle(chunk_y: float, chunk_h: float) -> bool:
	return chunk_y < -chunk_h

# Y positions for new chunks needed below the lowest one. Empty list if there are no chunks.
static func rows_to_fill(lowest_y: float, screen_h: float, chunk_h: float) -> Array:
	var ys: Array = []
	if is_inf(lowest_y):
		return ys
	var y: float = lowest_y
	while y < screen_h:
		y += chunk_h
		ys.append(y)
	return ys

# Gravity for the chunk containing y. zones is an array of {"y": float, "g": float}.
static func gravity_at(y: float, zones: Array, chunk_h: float, default_g: float) -> float:
	for z_item: Variant in zones:
		var z: Dictionary = z_item as Dictionary
		var zy: float = float(z["y"])
		if y >= zy and y < zy + chunk_h:
			return float(z["g"])
	return default_g
