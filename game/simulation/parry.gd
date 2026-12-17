extends RefCounted

const Meter = preload("res://simulation/showmanship.gd")

enum Attack { NORMAL, AERIAL, SPECIAL, PROJECTILE, GRAB, ARMOR_BREAKER, ULTIMATE, HAZARD }
enum Result { PARRIED, REFLECTED, EARLY, LATE, WRONG_DIRECTION, EXCLUDED }

const PERFECT_SHIELD_FRAMES := 5
const PARRY_FRAMES := 3
const ADVANTAGE := 12
const MISS_RECOVERY := 18
const MAX_PARRIES := 3
const INPUT_TOLERANCE := 2
const REFLECTION_PERCENT := [125, 150, 175, 200]

static func exchange_window(successes: int) -> int:
	assert(successes >= 0)
	return maxi(0, MAX_PARRIES - successes)

# A projectile carries its own bounce history. Always scale from its base stats.
static func reflect(previous_count: int, defender: int) -> Dictionary:
	assert(previous_count >= 0)
	if previous_count >= REFLECTION_PERCENT.size():
		return {"destroyed": true}
	return {"destroyed": false, "owner": defender, "count": previous_count + 1,
			"percent": REFLECTION_PERCENT[previous_count]}

# Positive means late, negative means early. Tick zero of the input counts.
# The drill can evaluate a late press after the hit without changing history.
static func timing_error(press: int, impact: int, window: int) -> int:
	assert(window > 0)
	var first := impact - window + 1
	return press - clampi(press, first, impact)

# Resolve one directional attempt against one incoming contact. Physics supplies
# the incoming direction and flags any exceptions to the default move rules.
static func judge(attack: Attack, aimed_correctly: bool, press: int, impact: int,
		excluded: bool = false, successes: int = 0) -> Result:
	var window := PARRY_FRAMES if attack == Attack.PROJECTILE else exchange_window(successes)
	if window == 0 or excluded or attack in [Attack.GRAB, Attack.ARMOR_BREAKER, Attack.ULTIMATE, Attack.HAZARD]:
		return Result.EXCLUDED
	if not aimed_correctly:
		return Result.WRONG_DIRECTION
	var error := timing_error(press, impact, window)
	if error < 0:
		return Result.EARLY
	if error > 0:
		return Result.LATE
	return Result.REFLECTED if attack == Attack.PROJECTILE else Result.PARRIED

# Shield is expressed as a percentage of maximum durability.
static func reward(meter: int, fatigue: int, shield: int) -> Dictionary:
	return {"meter": Meter.gain(meter, Meter.PARRY), "fatigue": maxi(0, fatigue - 2),
			"shield": mini(100, shield + 15)}
