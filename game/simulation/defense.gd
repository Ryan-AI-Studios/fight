extends RefCounted

enum Dodge { SPOT, FORWARD_ROLL, BACKWARD_ROLL, DIRECTIONAL_AIR, NEUTRAL_AIR }
const BASE_FRAMES := {
	Dodge.SPOT: 6,
	Dodge.FORWARD_ROLL: 5,
	Dodge.BACKWARD_ROLL: 5,
	Dodge.DIRECTIONAL_AIR: 4,
	Dodge.NEUTRAL_AIR: 7,
}
const TECH_FRAMES := 4
const REPEAT_COST := 2
const MAX_FATIGUE := 4
const RECOVERY_TICKS := 30
const PLATFORM_TICKS := 180
const RELEASE_TICKS := 120

# Evaluate only against a hanging target. Use actual offstage position,
# not an airborne pose or a model stretching beyond the edge.
static func can_hit_hanging(overlaps: bool, offstage: bool, ledge_clip: bool) -> bool:
	return overlaps and (offstage or ledge_clip)

# Count from the first protected tick, after vulnerable startup.
static func perfect_dodge(protected_frame: int, available: int, avoided_hit: bool) -> bool:
	return avoided_hit and protected_frame >= 1 and protected_frame <= mini(2, available)

# Keep 75% of the recovery, rounding fractional ticks upward.
static func perfect_recovery(ticks: int) -> int:
	@warning_ignore("integer_division")
	return (ticks * 3 + 3) / 4

# Read the penalty at the start of a dodge, then advance fatigue once per tick.
static func dodge_frames(move: Dodge, penalty: int) -> int:
	assert(penalty >= 0 and penalty <= MAX_FATIGUE)
	return maxi(0, int(BASE_FRAMES[move]) - penalty)

static func fatigue_tick(penalty: int, rested: int, started: bool, dodging: bool) -> Dictionary:
	if started:
		return {"penalty": mini(MAX_FATIGUE, penalty + REPEAT_COST), "rested": 0}
	if dodging or penalty == 0:
		return {"penalty": penalty, "rested": 0}
	if rested + 1 >= RECOVERY_TICKS:
		return {"penalty": penalty - 1, "rested": 0}
	return {"penalty": penalty, "rested": rested + 1}

static func boarding() -> Dictionary:
	return {"platform": PLATFORM_TICKS, "protection": 0}

# Return protection for this tick and a separate snapshot for the next tick.
# An accepted attack, grab or special on release cancels before hit detection.
static func respawn_tick(previous: Dictionary, drop: bool, offense_started: bool) -> Dictionary:
	var platform: int = previous.platform
	var protection: int = previous.protection
	if platform > 0 and not drop:
		var next := {"platform": platform - 1, "protection": RELEASE_TICKS if platform == 1 else 0}
		return {"protected_now": true, "next": next}
	if platform > 0:
		protection = RELEASE_TICKS
	if offense_started:
		protection = 0
	var remaining := {"platform": 0, "protection": maxi(0, protection - 1)}
	return {"protected_now": protection > 0, "next": remaining}
