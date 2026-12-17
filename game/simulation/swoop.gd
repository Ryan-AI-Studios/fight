extends RefCounted

const Meter = preload("res://simulation/showmanship.gd")

enum Action { FREE, FLAP, ATTACK, BUSY, CATCH_LEDGE, LAND }
enum Dive { DIVING, EMBEDDED, DONE }

static func initial(data: Dictionary) -> Dictionary:
	return {"jumps": int(data.air_jumps), "glide_ticks": int(data.glide.ticks),
			"bank_ready": true, "ribbon_ready": true, "recovery_ready": true, "brake_ready": true}

# Keep input history with the fighter so resimulation sees the same edges.
static func controls(data: Dictionary) -> Dictionary:
	return {"flight": initial(data), "jump": false, "stick": [0]}

# Jump combines the normal bindings. Glide-only is a separate optional action.
# The caller reports accepted ground takeoff as BUSY and supplies signed X
# stick samples in [-100, 100] after remapping and dead zone processing.
static func control_tick(before: Dictionary, data: Dictionary, action: Action, descending: bool,
		jump: bool, glide_only: bool, speed_x: int, stick_x: int) -> Dictionary:
	assert(stick_x >= -100 and stick_x <= 100)
	var rules: Dictionary = data.playtest
	var samples: Array = before.stick.duplicate()
	var opposite := -signi(speed_x)
	var bank := false
	if stick_x * opposite >= int(rules.flick_end_percent) and int(samples.back()) * opposite < int(rules.flick_end_percent):
		for sample in samples:
			if int(sample) * opposite <= int(rules.flick_start_percent):
				bank = true
				break
	samples.append(stick_x)
	if samples.size() > int(rules.flick_window_ticks):
		samples.pop_front()
	var jump_pressed: bool = jump and not before.jump
	if action == Action.FREE and jump_pressed and before.flight.jumps > 0:
		action = Action.FLAP
	var result := step(before.flight, data, action, descending, jump or glide_only, speed_x, bank)
	result.jump_pressed = jump_pressed
	result.state = {"flight": result.state, "jump": jump, "stick": samples}
	return result

# The caller resolves accepted actions before this tick. Holding jump alone
# never spends a flap. BUSY covers hitstun, attack recovery and other locks.
# All speed factors apply to normal movement, never to last tick's modifiers.
static func step(before: Dictionary, data: Dictionary, action: Action, descending: bool,
		held: bool, speed_x: int = 0, bank: bool = false) -> Dictionary:
	var state := initial(data) if action == Action.LAND else before.duplicate()
	if action == Action.CATCH_LEDGE:
		state.recovery_ready = true
	var result := {"state": state, "gliding": false, "attack": action == Action.ATTACK,
			"fall_speed_percent": 100, "steering_percent": 100, "flap_height_percent": 0,
			"speed_x": speed_x, "bank_lift_height_percent": 0, "invincible": false}
	if action == Action.FLAP and state.jumps > 0:
		var index := int(data.air_jumps) - int(state.jumps)
		result.flap_height_percent = int(data.flap_height_percent[index])
		state.jumps -= 1
		return result
	if action != Action.FREE or not descending or not held or state.glide_ticks == 0:
		return result
	var rules: Dictionary = data.glide
	state.glide_ticks -= 1
	result.gliding = true
	result.fall_speed_percent = int(rules.fall_speed_percent)
	result.steering_percent = int(rules.steering_percent)
	if bank and state.bank_ready and speed_x != 0:
		state.bank_ready = false
		@warning_ignore("integer_division")
		var retained := (absi(speed_x) * int(rules.bank_speed_percent) + 50) / 100
		result.speed_x = -signi(speed_x) * retained
		result.bank_lift_height_percent = int(rules.bank_lift_height_percent)
	return result

# The contact solver supplies confirmed 2D hits. An outer tip and an inner
# wing overlap on the same rival still produce a single launch.
static func leading_edge(hits: int, outer_tips: int, data: Dictionary) -> Dictionary:
	var confirmed := hits & 0xff
	return {"hits": confirmed, "strong_launch": confirmed & outer_tips,
			"tip_knockback_percent": int(data.wingtip_knockback_percent),
			"damage": int(data.damage_percent["Leading Edge"]) if confirmed else 0}

# Supply the fresh jump edge from control_tick with Action.BUSY during a dive.
# An impact on this tick already committed the dive. Only LAND refreshes flight.
static func plummet(before: Dictionary, data: Dictionary, hits: int, floor_hit: bool,
		jump_pressed: bool = false, shield: bool = false, speed_x: int = 0) -> Dictionary:
	var state := before.duplicate()
	var confirmed := 0
	var flap := 0
	if before.phase == Dive.EMBEDDED:
		state.remaining -= 1
		if state.remaining == 0:
			state.phase = Dive.DONE
	elif before.phase == Dive.DIVING:
		state.active_ticks += 1
		confirmed = hits & 0xff
		if confirmed or shield:
			state.phase = Dive.DONE
		elif floor_hit:
			state.phase = Dive.EMBEDDED
			state.remaining = int(data.embedded_ticks)
		elif jump_pressed and before.flight.jumps > 0:
			var escape := step(before.flight, data, Action.FLAP, true, false, speed_x)
			state.flight = escape.state
			state.phase = Dive.DONE
			flap = escape.flap_height_percent
	var meteor := confirmed if int(state.active_ticks) <= int(data.meteor_ticks) else 0
	return {"state": state, "meteor": meteor, "diagonal_down": confirmed & ~meteor,
			"damage": int(data.damage_percent["Plummeting Perfection"]) if confirmed else 0,
			"cancelled": flap > 0, "flap_height_percent": flap, "speed_x": speed_x}

static func begin_plummet(flight: Dictionary) -> Dictionary:
	return {"phase": Dive.DIVING, "remaining": 0, "active_ticks": 0, "flight": flight.duplicate()}

static func running_start(missed: bool, data: Dictionary) -> Dictionary:
	return {"damage": 0 if missed else int(data.damage_percent["Running Start"]),
			"launch_diagonally_up": not missed, "miss_ticks": int(data.dash_miss_ticks) if missed else 0}

# Charge once on acceptance. Unavailable moves cannot drain Showmanship.
static func start_special(data: Dictionary, accepted: bool, requested: bool, meter: int) -> Dictionary:
	var cost := int(data.enhancements.cost_segments) * Meter.SEGMENT
	var enhanced := accepted and requested and meter >= cost
	return {"accepted": accepted, "enhanced": enhanced, "meter": meter - cost if enhanced else meter}

static func begin_gust(data: Dictionary, requested: bool, meter: int) -> Dictionary:
	var move := start_special(data, true, requested, meter)
	@warning_ignore("integer_division")
	move.reach_width_percent = int(data.gust_reach_width_percent) * (int(data.enhancements.gust_reach_percent) if move.enhanced else 100) / 100
	move.push_percent = int(data.enhancements.gust_push_percent) if move.enhanced else 100
	move.air_push_percent = int(data.gust_air_push_percent)
	move.damage = int(data.damage_percent["Gust of Applause"])
	return move

# The stage tests the cone at the selected reach before supplying contacts.
static func gust(move: Dictionary, hits: int, airborne: int) -> Dictionary:
	# Hundredths of a percent keep both bonuses exact until motion is applied.
	return {"hits": hits & 0xff, "extra_push": hits & airborne & 0xff,
			"ground_push_bp": int(move.push_percent) * 100,
			"air_push_bp": int(move.push_percent) * int(move.air_push_percent)}

static func ribbon_run(before: Dictionary, data: Dictionary, airborne: bool, facing: int, tilt: int,
		requested: bool = false, meter: int = 0) -> Dictionary:
	assert(facing in [-1, 1] and tilt in [-1, 0, 1])
	var state := before.duplicate()
	var accepted: bool = not airborne or before.ribbon_ready
	if accepted and airborne:
		state.ribbon_ready = false
	var move := start_special(data, accepted, requested, meter)
	var rules: Dictionary = data.enhancements if move.enhanced else data
	move.state = state
	move.tilt = tilt if accepted else 0
	move.max_angle = int(data.ribbon_angle_degrees)
	move.angle_degrees = move.tilt * move.max_angle
	move.miss_ticks = int(data.ribbon_miss_ticks) if accepted else 0
	move.damage = int(data.damage_percent["Ribbon Run"]) if accepted else 0
	move.travel_x = facing * int(rules.ribbon_run_width_percent) if accepted else 0
	move.can_adjust = move.enhanced
	return move

# Called only during the active run. The initial direction is free.
static func adjust_ribbon(before: Dictionary, tilt: int) -> Dictionary:
	assert(tilt in [-1, 0, 1])
	var move := before.duplicate()
	if move.can_adjust and move.tilt != tilt:
		move.tilt = tilt
		move.angle_degrees = tilt * int(move.max_angle)
		move.can_adjust = false
	return move

# Each slot owns at most one current. The caller supplies overlap masks
# from the stage and applies vertical motion once per rider on each tick.
static func updraft(before: Dictionary, currents: Dictionary, data: Dictionary, owner: int,
		tick: int, origin: Vector2i, requested: bool = false, meter: int = 0) -> Dictionary:
	assert(owner >= 0 and owner < 8)
	var move := start_special(data, before.recovery_ready, requested, meter)
	move.state = before.duplicate()
	move.currents = currents.duplicate()
	if move.accepted:
		var rules: Dictionary = data.enhancements if move.enhanced else data
		move.state.recovery_ready = false
		var height_scale := int(rules.updraft_height_percent) if move.enhanced else 100
		@warning_ignore("integer_division")
		move.rise_height_percent = int(data.updraft_height_percent) * height_scale / 100
		move.damage = int(data.damage_percent["Updraft"])
		move.currents[owner] = {"origin": origin, "first": tick, "expiry": tick + int(rules.updraft_ticks),
				"height_percent": height_scale,
				"width_percent": int(rules.updraft_width_percent) if move.enhanced else 100}
	return move

static func updraft_riders(currents: Dictionary, overlaps: Dictionary, tick: int) -> int:
	var riders := 0
	for slot in currents:
		var wind: Dictionary = currents[slot]
		if wind.first <= tick and tick < wind.expiry:
			riders |= int(overlaps.get(slot, 0))
	return riders & 0xff

# Consume the shared aerial use at startup, even if an opponent interrupts.
static func begin_brake(before: Dictionary, data: Dictionary, airborne: bool,
		requested: bool, meter: int) -> Dictionary:
	var move := start_special(data, not airborne or before.brake_ready, requested, meter)
	move.state = before.duplicate()
	if move.accepted and airborne:
		move.state.brake_ready = false
	move.remaining = int(data.enhancements.stop_max_ticks if move.enhanced else data.air_brake_ticks)
	move.damage = int(data.enhancements.stop_damage if move.enhanced else data.damage_percent["Air Brake"])
	move.active = move.accepted
	return move

static func brake_tick(before: Dictionary, velocity: Vector2i, held: bool) -> Dictionary:
	var move := before.duplicate()
	var pause: bool = move.active and move.remaining > 0 and (held or not move.enhanced)
	var kick: bool = move.active and not pause
	if pause:
		move.remaining -= 1
	elif kick:
		move.active = false
	return {"move": move, "velocity": Vector2i.ZERO if pause else velocity,
			"kick": kick, "strong": kick and move.enhanced, "invincible": false,
			"damage": move.damage if kick else 0}

# Time begins at zero. Each new pass has its own per-rival contact history.
static func perfect_ten_tick(history: int, elapsed: int, contacts: int, data: Dictionary) -> Dictionary:
	var rules: Dictionary = data.ultimate
	var hoops := int(data.ultimate_hoops)
	var first := int(rules.warning_ticks)
	var interval := int(rules.interval_ticks)
	var spiral := first + (hoops - 1) * interval + int(data.playtest.spiral_delay_ticks)
	var phase := -1
	for index in range(hoops):
		var age := elapsed - first - index * interval
		if age >= 0 and age < int(rules.trail_ticks):
			phase = index
	if elapsed == spiral:
		phase = hoops
	var event := perfect_ten(history, phase, contacts, data)
	event.damage_per_hit = 0
	if event.hits:
		event.damage_per_hit = int(rules.spiral_damage if phase == hoops else rules.trail_damage)
	return event

# Three eight-slot masks for the trails, then one for the finishing spiral.
# Warning paths and scorecards are harmless. Supply confirmed overlaps only.
static func perfect_ten(history: int, pass_index: int, contacts: int, data: Dictionary) -> Dictionary:
	var finale := int(data.ultimate_hoops)
	if pass_index < 0 or pass_index > finale:
		return {"history": history, "hits": 0, "launch_up": 0}
	var shift := pass_index * 8
	var hits := contacts & 0xff & ~(history >> shift)
	return {"history": history | (hits << shift), "hits": hits,
			"launch_up": hits if pass_index == finale else 0}
