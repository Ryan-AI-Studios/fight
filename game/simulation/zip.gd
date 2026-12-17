extends RefCounted

const Meter = preload("res://simulation/showmanship.gd")

enum Action { FREE, CLING, KICK, AIR_JUMP, RECOVER, CATCH_LEDGE, LAND, HIT }
enum Recovery { NONE, TONGUE, LEAP }
enum Strike { PUNCH, STAMP, SATCHEL, PACKING_PEANUTS, KICK, STOMP, KNOCK, DOOR_SLAM }
enum DeliveryPhase { WARNING, CONVEYOR, PARCEL, ADDRESS_CHECK }

static func initial(data: Dictionary) -> Dictionary:
	return {"wall_ticks": int(data.wall_stamina_ticks), "clinging": false,
			"jumps": int(data.air_jumps), "recovery_ready": true}

# Distances are hundredths of a Ruckus width or height.
static func scaled(base: int, multiplier: int, enhanced: bool) -> int:
	@warning_ignore("integer_division")
	return (base * multiplier + 50) / 100 if enhanced else base

# Call once per accepted special. The move keeps its upgrade through recovery.
static func special(slot: int, requested: bool, meter: int, data: Dictionary) -> Dictionary:
	assert(slot >= 9 and slot <= 12)
	var rules: Dictionary = data.enhancements
	var cost := int(rules.cost_segments) * Meter.SEGMENT
	var enhanced := requested and meter >= cost
	var move := {"meter": meter - cost if enhanced else meter, "enhanced": enhanced}
	match slot:
		9:
			move.reach_width_percent = scaled(data.glove_width_percent, rules.glove_reach_percent, enhanced)
			move.pull_width_percent = int(rules.pull_width_percent) if enhanced else 0
			move.damage = int(data.damage_percent["Special Delivery"])
		10:
			move.travel_width_percent = scaled(data.dash_width_percent, rules.dash_distance_percent, enhanced)
			move.miss_ticks = int(data.dash_miss_ticks)
			move.damage = int(data.damage_percent["Express Lane"])
		11:
			move.reach_height_percent = scaled(data.tongue_height_percent, rules.tongue_reach_percent, enhanced)
			move.leap_height_percent = scaled(data.fallback_height_percent, rules.fallback_leap_percent, enhanced)
			move.damage = int(data.damage_percent["Next-Day Air"])
			move.invincible = data.recovery_invincible
			move.adjustments = int(rules.midair_adjustments) if enhanced else 0
		12:
			move.decoys = int(rules.decoys) if enhanced else 1
			move.window = int(data.evasion_ticks)
			move.success_ticks = scaled(data.successful_evasion_recovery_ticks,
					rules.successful_evasion_recovery_percent, enhanced)
			move.failure_ticks = int(data.failed_evasion_recovery_ticks)
			move.exit_width_percent = int(rules.exit_width_percent if enhanced else data.exit_width_percent)
	return move

static func retract_glove(move: Dictionary, contacts: int, shielded: int) -> int:
	return contacts & 0xff & ~shielded if move.pull_width_percent > 0 else 0

static func adjust_recovery(move: Dictionary, route: Recovery) -> Dictionary:
	var state := move.duplicate()
	var adjusted: bool = route != Recovery.NONE and move.adjustments > 0
	if adjusted:
		state.adjustments -= 1
	return {"move": state, "adjusted": adjusted}

# Offset zero is the first active tick. Negative offsets precede the window.
static func evade(move: Dictionary, offset: int, grabbed: bool) -> Dictionary:
	var success: bool = offset >= 0 and offset < move.window and not grabbed
	return {"evaded": success, "exit_width_percent": move.exit_width_percent if success else 0,
			"recovery_ticks": move.success_ticks if success else move.failure_ticks}

# One resolved action per tick. The stage supplies current wall contact
# and whether the tongue has a reachable surface along its path.
static func advance(before: Dictionary, action: Action, data: Dictionary,
		wall_present: bool = false, in_reach: bool = false) -> Dictionary:
	var state := before.duplicate()
	state.clinging = false
	var kicked := false
	var jumped := false
	var route := Recovery.NONE
	match action:
		Action.CLING:
			if wall_present and before.wall_ticks > 0:
				state.clinging = true
				state.wall_ticks -= 1
		Action.KICK:
			kicked = wall_present and before.clinging
		Action.AIR_JUMP:
			if before.jumps > 0:
				jumped = true
				state.jumps -= 1
		Action.RECOVER:
			if before.recovery_ready:
				state.recovery_ready = false
				route = Recovery.TONGUE if in_reach else Recovery.LEAP
		Action.CATCH_LEDGE:
			state.recovery_ready = true
		Action.LAND:
			state = initial(data)
		Action.FREE, Action.HIT:
			pass
	return {"state": state, "kick_attack_available": kicked, "jumped": jumped, "route": route}

# Start a fresh mask for each distinct strike, including each Bubble Wrap
# kick. Each bit is one eligible rival after collision and defense checks.
static func strike(kind: Strike, previous: int, contacts: int, meteor_timing: bool = false) -> Dictionary:
	var hits := contacts & 0xff & ~previous
	if kind in [Strike.PACKING_PEANUTS, Strike.KNOCK]:
		hits = 0
	return {"history": previous | hits, "hits": hits,
			"delivered": hits if kind == Strike.STAMP else 0,
			"footprint": hits if kind == Strike.STOMP else 0,
			"meteor": hits if kind == Strike.STOMP and meteor_timing else 0}

# Begin once per Express Lane. Keep the movement resources on the fighter.
static func begin_express(fighter: Dictionary, direction: int, enhanced: bool = false) -> Dictionary:
	assert(direction in [-1, 1])
	var state := fighter.duplicate()
	state.clinging = false
	state.direction = direction
	state.fast_track = enhanced
	state.first_hit = -1
	state.hit_mask = 0
	state.reversed = false
	return state

# A turn request is a fresh opposite input. The first clean hit opens the
# following 12 ticks or 18 with Fast Track. Other targets cannot restart it.
static func express_tick(before: Dictionary, tick: int, contacts: int, shielded: int,
		turn_requested: bool, data: Dictionary) -> Dictionary:
	var state := before.duplicate()
	var elapsed := tick - int(before.first_hit)
	var window: int = data.enhancements.express_reversal_ticks if before.fast_track else data.express_reversal_ticks
	var turned: bool = turn_requested and not before.reversed and before.first_hit >= 0 \
			and elapsed > 0 and elapsed <= window
	if turned:
		state.direction = -int(before.direction)
		state.reversed = true
	var hits := 0
	if not state.reversed:
		hits = contacts & 0xff & ~shielded & ~int(before.hit_mask)
		state.hit_mask = int(before.hit_mask) | hits
		if hits != 0 and before.first_hit < 0:
			state.first_hit = tick
	return {"state": state, "turned": turned, "hits": hits}

# The caller supplies overlaps, successful escapes and when the parcel leaves.
# Elapsed ticks start at zero. Riders can jump or dodge throughout the belt phase.
static func delivery(elapsed: int, launched: int, contacts: int, escaped: int,
		data: Dictionary, parcel_active: bool = true) -> Dictionary:
	var phase := DeliveryPhase.WARNING
	var belt_tick := elapsed - int(data.ultimate_windup_ticks)
	if belt_tick >= int(data.conveyor_ticks):
		phase = DeliveryPhase.PARCEL if parcel_active else DeliveryPhase.ADDRESS_CHECK
	elif belt_tick >= 0:
		phase = DeliveryPhase.CONVEYOR
	var eligible := contacts & 0xff & ~escaped
	var riders := eligible if phase == DeliveryPhase.CONVEYOR else 0
	var finish := eligible & ~launched if phase == DeliveryPhase.PARCEL else 0
	return {"phase": phase, "riders": riders, "finish": finish, "launched": launched | finish,
			"damage_per_hit": int(data.damage_percent["Same-Day Delivery"]) if finish else 0}
