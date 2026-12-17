extends RefCounted

const Meter = preload("res://simulation/showmanship.gd")

enum Action { RUN, REV, BRAKE, HAND_BRAKE, HIT, CARRY, TURBOCHARGED, TOKYO_DRIFT }
enum Contact { RIVAL, WALL, SHIELD, RAMP }

static func initial(direction: int) -> Dictionary:
	assert(direction in [-1, 1])
	return {"direction": direction, "points": 0, "level": 0}

# Resolve once at move start. Repeated rev ticks and rebounds reuse the result.
static func special(slot: int, requested: bool, meter: int, data: Dictionary, level: int = 0) -> Dictionary:
	assert(slot >= 9 and slot <= 12)
	assert(level >= 0 and level <= int(data.redline_levels))
	var rules: Dictionary = data.enhancements
	var cost := int(rules.cost_segments) * Meter.SEGMENT
	var enhanced := requested and meter >= cost
	if enhanced:
		meter -= cost
	var result := {"enhanced": enhanced, "meter": meter}
	match slot:
		9:
			result.action = Action.TURBOCHARGED if enhanced else Action.REV
		10:
			var distance := int(data.charge_width_percent_by_level[level])
			var factor := int(rules.charge_distance_percent) if enhanced else 100
			@warning_ignore("integer_division")
			result.travel_width_percent = distance * factor / 100
			result.miss_ticks = int(rules.charge_miss_ticks if enhanced else data.charge_miss_ticks)
		11:
			var factor := int(rules.recovery_height_percent) if enhanced else 100
			@warning_ignore("integer_division")
			result.height_percent = int(data.recovery_height_percent) * factor / 100
			result.invincible = data.recovery_invincible
			result.damage = int(data.damage_percent["Emergency Takeoff"])
			result.limited_steering = enhanced
		12:
			result.action = Action.TOKYO_DRIFT if enhanced else Action.HAND_BRAKE
			result.strike_width_percent = int(rules.drift_strike_width_percent) if enhanced else 100
	return result

# Called only after a confirmed miss. The first recovery tick has elapsed zero.
static func charge_miss_remaining(move: Dictionary, elapsed_ticks: int) -> int:
	assert(elapsed_ticks >= 0)
	return maxi(0, int(move.miss_ticks) - elapsed_ticks)

# One resolved action per tick. RUN receives the actual ground direction.
# CARRY preserves existing momentum during a transition such as takeoff.
static func advance(before: Dictionary, action: Action, data: Dictionary, run_direction: int = 0) -> Dictionary:
	var rules: Dictionary = data.momentum
	var points: int = before.points
	var direction: int = before.direction
	var step := int(rules.points_per_level)
	match action:
		Action.RUN:
			assert(run_direction in [-1, 1])
			if direction != run_direction:
				points = 0
			direction = run_direction
			points += int(rules.run_points_per_tick)
		Action.REV, Action.TURBOCHARGED:
			var rate := int(rules.rev_points_per_tick)
			if action == Action.TURBOCHARGED:
				rate *= int(data.enhancements.rev_multiplier)
			points += rate
		Action.BRAKE, Action.HIT:
			points = 0
		Action.HAND_BRAKE, Action.TOKYO_DRIFT:
			direction = -direction
			var retain := int(rules.handbrake_retained_percent)
			if action == Action.TOKYO_DRIFT:
				retain = int(data.enhancements.drift_retained_percent)
			@warning_ignore("integer_division")
			points = points * retain / 100
	points = mini(points, step * int(data.redline_levels))
	@warning_ignore("integer_division")
	var level := points / step
	return {"direction": direction, "points": points, "level": level}

# Use the level at move start, including across Full Throttle rebounds.
# Return percentages so the common launch calculation can round once.
static func attack_scale(slot: int, level: int, data: Dictionary, enhanced: bool = false) -> Dictionary:
	assert(slot >= 1 and slot <= 22)
	assert(level >= 0 and level <= int(data.redline_levels))
	var bonus := 0
	# JSON slot numbers may be floats. Compare integer IDs explicitly.
	for eligible in data.redline_knockback_slots:
		if slot == int(eligible):
			bonus = int(data.redline_knockback_bonus_percent[level])
			break
	# Both bonuses use the same base knockback.
	if slot == 10 and enhanced:
		bonus += int(data.enhancements.charge_knockback_bonus_percent)
	return {"damage_percent": 100, "knockback_percent": 100 + bonus}

static func begin_charge(redline: Dictionary, enhanced: bool = false) -> Dictionary:
	return {"direction": redline.direction, "level": redline.level, "hit_mask": 0, "enhanced": enhanced}

# The caller resolves defenses and supplies each new impact in travel order.
# Keep the same charge across rebounds and ramp launches.
static func contact(before: Dictionary, kind: Contact, target: int = -1) -> Dictionary:
	var state := before.duplicate()
	var hit := false
	match kind:
		Contact.RIVAL:
			assert(target >= 0 and target < 8)
			var bit := 1 << target
			hit = (int(state.hit_mask) & bit) == 0
			state.hit_mask = int(state.hit_mask) | bit
		Contact.WALL, Contact.SHIELD:
			state.direction = -int(state.direction)
	return {"state": state, "hit": hit, "launch_from_ramp": kind == Contact.RAMP}

static func begin_dive() -> Dictionary:
	return {"diving": true, "hit": false, "free_at": -1}

# Resolve all rival contacts before the floor on the same tick. Only the
# first landing can start the penalty. The caller owns ordinary recovery.
static func dive_tick(before: Dictionary, tick: int, hit: bool, floor_contact: bool, data: Dictionary) -> Dictionary:
	var state := before.duplicate()
	if state.diving:
		state.hit = state.hit or hit
		if floor_contact:
			state.diving = false
			if not state.hit:
				state.free_at = tick + int(data.crash_landing_miss_ticks)
	return {"state": state, "stuck": tick < int(state.free_at)}

# One history mask per pass, shared by all active ticks of that pass.
# Countdown and finish props have no contacts. Reset history per ultimate.
static func grand_prix(history: int, pass_number: int, contacts: int, elapsed_ticks: int, data: Dictionary) -> Dictionary:
	var last := int(data.grand_prix_passes)
	if elapsed_ticks < int(data.ultimate_windup_ticks) or pass_number < 1 or pass_number > last:
		return {"history": history, "hits": 0, "finish": 0, "damage_per_hit": 0}
	var offset := (pass_number - 1) * 8
	var hits := contacts & 0xff & ~(history >> offset)
	return {"history": history | (hits << offset), "hits": hits,
			"damage_per_hit": int(data.grand_prix_damage[pass_number - 1]) if hits else 0,
			"finish": hits if pass_number == last else 0}
