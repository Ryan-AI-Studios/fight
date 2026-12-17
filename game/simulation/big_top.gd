extends RefCounted

const Meter = preload("res://simulation/showmanship.gd")
const Grapple = preload("res://simulation/grapple.gd")

enum Release { NONE, BREAK, STRUGGLE, INTERRUPTED, TIMEOUT, THROW }
const Direction = Grapple.Direction
enum Action { WALK, THROW, JUMP, DODGE, SHIELD, NORMAL, SPECIAL, TRUNK_CALL }
enum GrabInput { NONE, CATCH, DOWN_THROW, TRUNK_CALL }
const Clip = Grapple.Clip
enum Dive { FALLING, RECOVERY, DONE }
enum GrabPhase { STARTUP, ACTIVE, RECOVERY, DONE }

static func allowed_while_carrying(action: Action) -> bool:
	return action == Action.WALK or action == Action.THROW

# Count from frame one. Stop advancing on a catch or interruption.
static func grab_phase(frame: int, data: Dictionary) -> GrabPhase:
	assert(frame >= 1)
	var rules: Dictionary = data.grab
	var elapsed := frame - int(rules.first_frame)
	if elapsed < 0:
		return GrabPhase.STARTUP
	if elapsed < int(rules.active_ticks):
		return GrabPhase.ACTIVE
	if elapsed < int(rules.active_ticks) + int(rules.miss_ticks):
		return GrabPhase.RECOVERY
	return GrabPhase.DONE

# The caller checks vertical reach, ledge protection and invincibility.
# A release lock belongs to this pair only. Its end tick is exclusive.
static func in_reach(distance_ahead: int, normal_reach: int, tick: int, blocked_until: int,
		data: Dictionary) -> bool:
	return tick >= blocked_until and distance_ahead >= 0 \
			and distance_ahead * 100 <= normal_reach * int(data.grab_reach_percent)

# A normal onstage LB grab cannot scoop a hanging fighter. Combat supplies
# the vertical overlap and protection result for the current frame.
static func grab_connects(frame: int, distance_ahead: int, normal_reach: int, tick: int,
		blocked_until: int, eligible: bool, data: Dictionary) -> bool:
	return eligible and grab_phase(frame, data) == GrabPhase.ACTIVE \
			and in_reach(distance_ahead, normal_reach, tick, blocked_until, data)

# Use the shared grab-break window supplied by combat, including for an
# immediate throw. Struggle difficulty uses damage at the catch.
static func caught(owner: int, captive: int, damage: int, break_ticks: int, data: Dictionary,
		facing: int = 1) -> Dictionary:
	assert(owner != captive and owner in range(8) and captive in range(8))
	assert(break_ticks > 0 and break_ticks < int(data.carry_ticks))
	assert(facing in [-1, 1])
	return {"owner": owner, "captive": captive, "elapsed": 0, "break_ticks": break_ticks,
			"facing": facing, "grab_held": true, "automatic_back": false,
			"needed": Grapple.steps_needed(damage, data.struggle),
			"steps": 0, "next_step": 0, "queued": Direction.NONE, "remainder": 0,
			"released": Release.NONE, "blocked_until": 0, "rescue_hits": []}

# The input layer supplies a cardinal movement direction and a right-stick
# flick edge. Positive Y is up. The original grab hold cannot select a throw.
static func control_tick(before: Dictionary, data: Dictionary, tick: int, x: int, bounds: Vector2i,
		move: Vector2i, walk_speed: int, grab_held: bool, flick: Vector2i, defense: Dictionary) -> Dictionary:
	assert(walk_speed >= 0)
	var input := defense.duplicate()
	input["throw"] = Grapple.throw_direction(before, move, grab_held, flick)
	input.walk = move.x * walk_speed
	var result := carry(before, data, tick, x, bounds, input)
	result.state.grab_held = grab_held
	return result

# Each entry in strikes is a separate confirmed hit in hundredths of a
# percentage point. Keep one subtotal per tick in the current carry.
static func rescue_hit(state: Dictionary, tick: int, strikes: Array, rules: Dictionary) -> bool:
	if strikes.is_empty():
		return false
	var incoming := 0
	for damage in strikes:
		assert(damage is int and damage >= 0)
		if damage >= int(rules.single_damage) * 100:
			return true
		incoming += damage
	var total := incoming
	var recent := []
	for hit in state.rescue_hits:
		if tick - hit.x < int(rules.window_ticks):
			recent.append(hit)
			total += hit.y
	if incoming > 0:
		recent.append(Vector2i(tick, incoming))
	state.rescue_hits = recent
	return total >= int(rules.combined_damage) * 100

# A signed walk step comes from normal ground movement. Bounds are safe
# center positions on the current floor. External launches bypass this clamp.
static func carry(before: Dictionary, data: Dictionary, tick: int, x: int, bounds: Vector2i,
		input: Dictionary) -> Dictionary:
	var state := before.duplicate()
	var event := {"state": state, "x": x, "release": Release.NONE, "direction": Direction.NONE,
			"invincible": false, "carrying": false, "throw_name": ""}
	if state.released != Release.NONE:
		return event
	var rules: Dictionary = data.struggle
	var opening: bool = state.elapsed < state.break_ticks
	var choice := int(input.get("throw", Direction.NONE))
	assert(choice >= Direction.NONE and choice <= Direction.DOWN)
	if state.automatic_back:
		state.queued = Direction.BACK
	elif choice != Direction.NONE:
		state.queued = choice
	if rescue_hit(state, tick, input.get("strikes", []), data.rescue):
		state.released = Release.INTERRUPTED
	elif opening and input.get("grab_break", false):
		state.released = Release.BREAK
	elif not opening:
		if Grapple.struggle(state, input, rules):
			state.released = Release.STRUGGLE
		elif state.queued != Direction.NONE:
			state.released = Release.THROW
			event.direction = state.queued
			event.throw_name = "Trunk and Disorderly" if state.automatic_back else data.throws[state.queued - 1]
			event.damage_sequence = []
			for part in data.hit_damage.get(event.throw_name, [data.damage_percent[event.throw_name]]):
				event.damage_sequence.append(int(part))
			event.knockback_percent = state.get("knockback_percent", 100)
			event.bystander_damage = int(data.bystander_damage)
	if state.released == Release.NONE and state.queued == Direction.NONE:
		assert(bounds.x <= x and x <= bounds.y)
		var walk := int(input.get("walk", 0))
		if walk != 0:
			state.facing = signi(walk)
		var scaled := walk * int(data.carry_walk_percent) + int(state.remainder)
		@warning_ignore("integer_division")
		var target := x + scaled / 100
		event.x = clampi(target, bounds.x, bounds.y)
		state.remainder = scaled % 100
		if (event.x == bounds.x and scaled < 0) or (event.x == bounds.y and scaled > 0):
			state.remainder = 0
	state.elapsed += 1
	if state.released == Release.NONE and state.elapsed >= int(data.carry_ticks):
		state.released = Release.TIMEOUT
	if state.released in [Release.BREAK, Release.STRUGGLE, Release.TIMEOUT, Release.INTERRUPTED]:
		state.blocked_until = tick + int(rules.regrab_delay_ticks)
	event.release = state.released
	event.carrying = state.released == Release.NONE
	return event

# Feed only throw events into this resolver. Teammates are relative to
# the thrower. Contact masks are supplied after the stage and defense tests.
static func throw_contacts(release: Dictionary, previous_hits: int, contacts: int,
		teammates: int, friendly_fire: bool, working_prop: bool, active_hazard: bool) -> Dictionary:
	var thrown: bool = release.release == Release.THROW
	var hits := 0
	if thrown:
		var pair := (1 << int(release.state.owner)) | (1 << int(release.state.captive))
		hits = contacts & 0xff & ~previous_hits & ~pair
		if not friendly_fire:
			hits &= ~teammates
	return {"history": previous_hits | hits, "damage_targets": hits, "knockback_targets": hits,
			"damage_per_hit": release.bystander_damage if hits else 0, "moderate_knockback": hits != 0,
			"prop_contact": thrown and working_prop, "hazard_contact": thrown and active_hazard}

# For single strikes and multi-hit sequences. Each zero-based strike has its
# own eight-player contact history. A late arrival can miss the first hit.
static func strike(name: String, index: int, history: int, contacts: int, data: Dictionary) -> Dictionary:
	var parts: Array = data.hit_damage.get(name, [data.damage_percent[name]])
	if index < 0 or index >= parts.size():
		return {"hits": 0, "history": history, "damage_per_hit": 0}
	var shift := index * 8
	var hits := contacts & 0xff & ~(history >> shift)
	return {"hits": hits, "history": history | (hits << shift),
			"damage_per_hit": int(parts[index]) if hits else 0}

# Charge ranges use hundredths of one damage point. All three tremors
# share one target mask across both sides of the stage.
static func charged_hit(name: String, charge_percent: int, phase: int, history: int,
		contacts: int, airborne: int, data: Dictionary) -> Dictionary:
	var damage: Array = data.damage_percent[name]
	var stomp := name == "Sumo Stomp"
	var count := int(data.stomp_tremors) if stomp else 1
	var hits := contacts & 0xff & ~history if phase >= 0 and phase < count else 0
	if stomp:
		hits &= ~airborne
	var amount := int(damage[0]) * 100 + (int(damage[1]) - int(damage[0])) * clampi(charge_percent, 0, 100)
	return {"hits": hits, "history": history | hits, "damage_hundredths": amount if hits else 0}

# Supply contacts after shielding. A normal Trunk Lift never starts a carry.
static func trunk_lift(overlap: int, shields: int, data: Dictionary) -> Dictionary:
	var launch := overlap & ~shields & 0xff
	return {"launch_up": launch, "blocked": overlap & shields & 0xff,
			"damage_per_hit": int(data.damage_percent["Trunk Lift"]) if launch else 0}

static func trapeze(contacts: int, fingertips: int, data: Dictionary) -> Dictionary:
	return {"hits": contacts & 0xff, "strong_horizontal": contacts & fingertips & 0xff,
			"tip_knockback_percent": int(data.tip_knockback_percent),
			"damage_per_hit": int(data.damage_percent["Flying Trapeze"]) if contacts & 0xff else 0}

static func begin_dismount() -> Dictionary:
	return {"phase": Dive.FALLING, "hit_slots": 0, "remaining": 0}

# The stage supplies confirmed direct contacts, the precise subset and
# both sides of the wave. Floor cracks and the salute are cosmetic cues.
static func dismount(before: Dictionary, data: Dictionary, contacts: int, precise: int,
		landed: bool, left_wave: int, right_wave: int) -> Dictionary:
	var state := before.duplicate()
	var direct := 0
	var wave := 0
	var impact: bool = landed and before.phase == Dive.FALLING
	if before.phase == Dive.FALLING:
		direct = contacts & 0xff & ~state.hit_slots
		state.hit_slots |= direct
		if impact:
			wave = (left_wave | right_wave) & 0xff & ~state.hit_slots
			state.hit_slots |= wave
			if state.hit_slots == 0:
				state.phase = Dive.RECOVERY
				state.remaining = int(data.dismount_miss_ticks)
			else:
				state.phase = Dive.DONE
	elif before.phase == Dive.RECOVERY:
		state.remaining -= 1
		if state.remaining == 0:
			state.phase = Dive.DONE
	return {"state": state, "direct": direct, "meteor": direct & precise, "wave": wave,
			"direct_damage": int(data.damage_percent["The Dismount"]) if direct else 0,
			"wave_damage": int(data.dismount_wave_damage) if wave else 0,
			"salute": impact, "floor_crack": impact, "invincible": false}

# Spend once at accepted startup. Keep the snapshot for all later contacts.
static func special(slot: int, data: Dictionary, requested: bool, meter: int, ball_active: bool = false) -> Dictionary:
	assert(slot in range(9, 13))
	if slot == 9 and ball_active:
		return {"accepted": false, "enhanced": false, "meter": meter}
	var rules: Dictionary = data.enhancements
	var cost := int(rules.cost_segments) * Meter.SEGMENT
	var enhanced := requested and meter >= cost
	var move := {"accepted": true, "enhanced": enhanced, "meter": meter - cost if enhanced else meter}
	match slot:
		9:
			move.size_percent = int(rules.ball_size_percent) if enhanced else 100
			move.initial_damage_percent = int(rules.ball_initial_damage_percent) if enhanced else 100
			move.damage_hundredths = int(data.damage_percent["Ball of Fame"]) * move.initial_damage_percent
		10:
			move.damage = int(data.damage_percent["Trunk and Disorderly"])
			move.reach_percent = int(rules.lunge_reach_percent) if enhanced else 100
			move.knockback_percent = int(rules.lunge_knockback_percent) if enhanced else 100
		11:
			move.damage = int(rules.recovery_gust_damage if enhanced else data.damage_percent["Jumbo Jet"])
			move.height_percent = int(rules.recovery_height_percent) if enhanced else 100
			# Travel is measured in hundredths of a Ruckus height or width.
			@warning_ignore("integer_division")
			move.rise = int(data.recovery_height_percent) * int(move.height_percent) / 100
			move.max_drift = int(rules.recovery_width_percent if enhanced else data.recovery_width_percent)
			move.improved_steering = enhanced
			move.takeoff_gust = enhanced
			move.invincible = false
		12:
			move.damage = int(data.damage_percent["Safety Net"])
			move.width_percent = int(rules.net_width_percent) if enhanced else 100
			move.height_percent = int(rules.net_height_percent) if enhanced else 100
	return move

# The stage supplies eligible contacts during the takeoff gust only.
static func gust_hits(move: Dictionary, previous_hits: int, contacts: int) -> int:
	return contacts & ~previous_hits & 0xff if move.takeoff_gust else 0

# Occupancy belongs to the original performer, even after a return.
# Each strike is a new contact supplied by the collision resolver.
static func ball_tick(before: Dictionary, owner: int, launch_facing: int, striker: int,
		expired: bool, data: Dictionary, move: Dictionary = {}) -> Dictionary:
	assert(owner in range(8) and launch_facing in [-1, 0, 1] and striker in range(-1, 8))
	var balls := before.duplicate()
	var confetti := false
	if expired:
		balls.erase(owner)
	elif balls.has(owner) and striker >= 0:
		var rules: Dictionary = data.rally
		var returns := int(balls[owner].returns) + 1
		if returns >= int(rules.burst_return):
			balls.erase(owner)
			confetti = true
		else:
			var scale := 100 + mini(returns, int(rules.max_boosts)) * int(rules.gain_percent)
			var ball: Dictionary = balls[owner].duplicate()
			ball.direction = -ball.direction
			ball.credit = striker
			ball.returns = returns
			ball.speed_percent = scale
			# Ten-thousandths preserve the enhanced cap of 181.25%.
			ball.damage_basis_points = ball.initial_damage_percent * scale
			@warning_ignore("integer_division")
			ball.damage_hundredths = int(data.damage_percent["Ball of Fame"]) * int(ball.damage_basis_points) / 100
			balls[owner] = ball
	elif not balls.has(owner) and launch_facing != 0 and move.get("accepted", true):
		var damage := int(move.get("initial_damage_percent", 100))
		balls[owner] = {"direction": launch_facing, "credit": owner,
				"returns": 0, "speed_percent": 100, "size_percent": move.get("size_percent", 100),
				"initial_damage_percent": damage, "damage_basis_points": damage * 100,
				"damage_hundredths": int(data.damage_percent["Ball of Fame"]) * damage}
	return {"state": balls, "confetti": confetti}

# Side B uses confirmed grab contact and the same break window as LB.
# It cannot steer, walk or change direction during that window.
static func lunge_catch(owner: int, captive: int, damage: int, break_ticks: int,
		data: Dictionary, facing: int, move: Dictionary = {}) -> Dictionary:
	var state := caught(owner, captive, damage, break_ticks, data, facing)
	state.automatic_back = true
	state.knockback_percent = move.get("knockback_percent", 100)
	state.queued = Direction.BACK
	return state

# Keep one shared rescue mask across all nets. Clear a fighter's bit on
# landing or respawn. A ledge grab alone does not start a new trip.
static func safety_net(owner: int, contacts: int, descending: int, teammates: int,
		spent_special: int, rescued: int, move: Dictionary) -> Dictionary:
	assert(owner in range(8))
	var caught_slots := contacts & descending & 0xff & ~(1 << owner)
	var allies := caught_slots & teammates
	var restore := allies & spent_special & ~rescued
	return {"bounce": allies, "launch_up": caught_slots & ~teammates,
			"rival_damage": move.damage if caught_slots & ~teammates else 0,
			"height_percent": move.get("height_percent", 100),
			"restore_special": restore, "rescued": rescued | restore}

# Called on a fresh LB press. The stage supplies a reachable lip on the
# current deck, even when no one hangs there. Carry commands take priority.
static func grab_input(down: bool, carrying: bool, grounded: bool, lip: int) -> GrabInput:
	if carrying:
		return GrabInput.DOWN_THROW if down else GrabInput.NONE
	if down and grounded and lip >= 0:
		return GrabInput.TRUNK_CALL
	return GrabInput.CATCH

static func begin_clip(lip: int) -> Dictionary:
	return Grapple.begin_clip(lip)

static func longest_hang(lip: int, opponents: Array) -> int:
	return Grapple.longest_hang(lip, opponents)

static func clip_tick(before: Dictionary, data: Dictionary, sweep: bool, current_lip: int,
		opponents: Array) -> Dictionary:
	var event := Grapple.clip_tick(before, int(data.ledge_clip.miss_ticks), sweep, current_lip, opponents)
	event.toss_up = event.target >= 0
	event.carrying = false
	event.damage = int(data.ledge_clip.damage) if event.toss_up else 0
	return event

# Supply horizontal stage bounds for the spotlight's short travel.
static func aim_spotlight(before: Dictionary, x: int, bounds: Vector2i, commit: bool) -> Dictionary:
	if before.get("locked", false):
		return before.duplicate()
	return {"x": clampi(x, bounds.x, bounds.y), "locked": commit}

# Phase 0 is landing, then each expanding wave gets an eight-player
# history mask. Contacts come from the stage at the committed spotlight.
static func ultimate(history: int, phase: int, contacts: int, center: int,
		airborne: int, data: Dictionary) -> Dictionary:
	var rules: Dictionary = data.ultimate
	var event := {"history": history, "hits": 0, "damage_per_hit": 0, "strongest": 0}
	if phase < 0 or phase > int(rules.waves):
		return event
	var offset := phase * 8
	var hits := contacts & 0xff & ~(history >> offset)
	if phase > 0:
		hits &= ~airborne
	if hits:
		event.hits = hits
		event.history = history | (hits << offset)
		event.damage_per_hit = int(rules.wave_damage)
		if phase == 0:
			event.strongest = hits & center
			event.damage_per_hit = int(rules.landing_damage)
	return event
