extends RefCounted

const Defense = preload("res://simulation/defense.gd")
enum Clip { WARNING, RECOVERY, DONE }

enum Direction { NONE, FORWARD, BACK, UP, DOWN }

# A new LB press needs a cardinal direction. A right-stick flick takes
# priority. Holding the original grab never sends a throw by itself.
static func throw_direction(before: Dictionary, move: Vector2i, grab_held: bool, flick: Vector2i) -> Direction:
	assert(move.length_squared() <= 1 and flick.length_squared() <= 1)
	var aim := flick
	if aim == Vector2i.ZERO and grab_held and not before.grab_held:
		aim = move
	if aim.x != 0:
		return Direction.FORWARD if aim.x == before.facing else Direction.BACK
	if aim.y != 0:
		return Direction.UP if aim.y > 0 else Direction.DOWN
	return Direction.NONE

static func steps_needed(damage: int, rules: Dictionary) -> int:
	@warning_ignore("integer_division")
	var extra := clampi(damage, 0, 999) / int(rules.damage_per_extra_step)
	return mini(int(rules.max_steps), int(rules.base_steps) + extra)

# Advance a fresh snapshot only after the opening grab-break window.
static func struggle(state: Dictionary, input: Dictionary, rules: Dictionary) -> bool:
	var attempt: bool = input.get("direction_changed", false) or input.get("button_pressed", false) \
			or input.get("accessible_hold", false)
	if attempt and state.elapsed >= state.next_step:
		state.steps += 1
		state.next_step = state.elapsed + int(rules.struggle_step_ticks)
	return state.steps >= state.needed

static func begin_clip(lip: int) -> Dictionary:
	assert(lip >= 0)
	return {"phase": Clip.WARNING, "lip": lip, "remaining": 0}

# The stage supplies opponents on the sweep frame. Exclude protected
# targets (including regrab locks) before comparing continuous hangs.
static func longest_hang(lip: int, opponents: Array) -> int:
	var target := -1
	var earliest := 0
	for rival in opponents:
		if rival.lip != lip or rival.protected_now or not Defense.can_hit_hanging(rival.overlaps, false, true):
			continue
		if target < 0 or rival.since < earliest or (rival.since == earliest and rival.slot < target):
			target = rival.slot
			earliest = rival.since
	return target

static func clip_tick(before: Dictionary, miss_ticks: int, sweep: bool, current_lip: int,
		opponents: Array) -> Dictionary:
	var state := before.duplicate()
	var target := -1
	var exposed: bool = before.phase == Clip.RECOVERY
	if before.phase == Clip.WARNING and sweep:
		if current_lip == before.lip:
			target = longest_hang(current_lip, opponents)
		state.phase = Clip.DONE if target >= 0 else Clip.RECOVERY
		state.remaining = 0 if target >= 0 else miss_ticks
	elif exposed:
		state.remaining -= 1
		if state.remaining == 0:
			state.phase = Clip.DONE
	return {"state": state, "target": target, "exposed": exposed}
