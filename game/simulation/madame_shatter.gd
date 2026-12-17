extends RefCounted

# XY positions use integer milliwidths. The stage owns surfaces, platform
# motion, collision, occupancy and wall tests; this file resolves the move.
enum Phase { NONE, WINDUP, ARRIVED, FIZZLED, LASHED }

static func active(mark: Dictionary, tick: int, platform_valid: bool = true) -> bool:
	return platform_valid and not mark.is_empty() and tick >= int(mark.first) and tick < int(mark.expiry)

static func place(before: Dictionary, owner: int, tick: int, surface: int,
		x: int, y: int, data: Dictionary) -> Dictionary:
	var next := before.duplicate(true)
	if tick < int(before.ready_tick) or before.move.phase == Phase.WINDUP:
		return next
	var rules: Dictionary = data.mark
	next.marks[owner] = {"surface": surface, "x": x, "y": y,
			"first": tick, "expiry": tick + int(rules.duration_ticks)}
	return next

static func begin_swap(before: Dictionary, owner: int, tick: int, enhanced: bool) -> Dictionary:
	var state := before.duplicate(true)
	var ready_tick := int(state.get("ready_tick", 0))
	if tick < ready_tick or state.get("move", {}).get("phase", Phase.NONE) in [Phase.WINDUP, Phase.ARRIVED]:
		return state
	state.move = {"owner": owner, "start_tick": tick, "phase": Phase.WINDUP,
			"enhanced": enhanced}
	return state

static func initial() -> Dictionary:
	return {"marks": {}, "ready_tick": 0, "move": {"phase": Phase.NONE}}

# Call once per simulation tick. The stage supplies the mark's current world
# coordinates and validity, plus wall and occupancy results for this tick.
static func advance(before: Dictionary, tick: int, origin_x: int, origin_y: int,
		mark_valid: bool, mark_x: int, mark_y: int, wall_blocked: bool,
		occupied: bool, redirect_x: int, redirect_y: int, data: Dictionary,
		interrupted: bool = false) -> Dictionary:
	var state := before.duplicate(true)
	# Each performer owns one snapshot. Remove a broken platform's mark even
	# while idle so a later platform in the same slot cannot restore it.
	var owner := int(state.move.get("owner", -1))
	if owner < 0 and not state.marks.is_empty():
		owner = int(state.marks.keys()[0])
	if state.marks.has(owner) and not active(state.marks[owner], tick, mark_valid):
		state.marks.erase(owner)
	if interrupted and state.move.phase in [Phase.WINDUP, Phase.ARRIVED]:
		state.move.phase = Phase.NONE
	if lash_due(state.move, tick):
		state.move.phase = Phase.LASHED
		return {"state": state, "arrived": false, "fizzled": false, "lash": true}
	if state.move.phase != Phase.WINDUP:
		return {"state": state, "arrived": false, "fizzled": false, "lash": false}
	var move: Dictionary = state.move.duplicate(true)
	var rules: Dictionary = data.mark
	var elapsed := tick - int(move.start_tick)
	var arrival_tick := int(rules.arrival_frame) - 1
	if elapsed < arrival_tick:
		return {"state": state, "arrived": false, "fizzled": false, "lash": false}
	var range_widths := int(rules.enhanced_range_widths if move.enhanced else rules.range_widths)
	var dx := mark_x - origin_x
	var dy := mark_y - origin_y
	var in_range := dx * dx + dy * dy <= range_widths * range_widths * 1000000
	var destination_x := mark_x
	var destination_y := mark_y
	var destination_ok: bool = state.marks.has(owner) and in_range and not wall_blocked
	if destination_ok and occupied:
		# Approach side is the origin side; the stage proposes its nearest safe
		# point and this check limits the redirect to half a width.
		var rx := redirect_x - mark_x
		var ry := redirect_y - mark_y
		destination_ok = rx * rx + ry * ry <= 250000 and rx * dx + ry * dy < 0
		if destination_ok:
			destination_x = redirect_x
			destination_y = redirect_y
	move.phase = Phase.ARRIVED if destination_ok else Phase.FIZZLED
	move.x = destination_x if destination_ok else origin_x
	move.y = destination_y if destination_ok else origin_y
	move.momentum_percent = 25 if destination_ok else 100
	move.facing_rival = destination_ok and occupied
	move.lash_tick = int(move.start_tick) + int(rules.lash_frame) - 1
	if destination_ok:
		var marks: Dictionary = state.marks.duplicate(true)
		marks.erase(int(move.owner))
		state.marks = marks
		state.ready_tick = tick + int(rules.lockout_ticks)
	else:
		state.ready_tick = tick + int(rules.fizzle_ticks)
	state.move = move
	return {"state": state, "arrived": destination_ok, "fizzled": not destination_ok, "lash": false}

# Lash checks are independent of destination occupancy and are resolved by
# the caller against ordinary strike, shield, parry and grab rules.
static func lash_due(move: Dictionary, tick: int) -> bool:
	return move.get("phase", Phase.NONE) == Phase.ARRIVED and tick == int(move.lash_tick)
