extends RefCounted

# Fixed integer units keep small rewards and costs exact during replay.
const SEGMENT := 256
const CAP := 4 * SEGMENT
const PARRY := 64
const PERFECT_DODGE := 32
const FIRST_EQUAL_CLASH := 32
const LAST_LAUGH_WINDOW := 6

enum Mode { PARTY, DUEL, DOUBLES, RANKED, TOUR, PRIVATE, TRAINING }
enum Allowance { OFF, LIFE, ENCOUNTER, UNLIMITED }
enum Action { NONE, LAST_LAUGH, ESCAPE }

static func allowance(mode: Mode, sudden_death: bool, enabled: bool = true, unlimited: bool = false) -> Allowance:
	if sudden_death or mode == Mode.RANKED:
		return Allowance.OFF
	if mode == Mode.TOUR:
		return Allowance.ENCOUNTER
	if mode in [Mode.PRIVATE, Mode.TRAINING] and not enabled:
		return Allowance.OFF
	if mode == Mode.TRAINING and unlimited:
		return Allowance.UNLIMITED
	return Allowance.LIFE

static func gain(meter: int, amount: int) -> int:
	return mini(CAP, meter + amount)

# The launch simulation supplies a fresh prediction before movement. Zero
# indicates a crossing already resolved or no predicted exit.
static func can_last_laugh(limit: Allowance, meter: int, spent: bool, ticks_to_exit: int) -> bool:
	return limit != Allowance.OFF and (not spent or limit == Allowance.UNLIMITED) \
			and meter >= 2 * SEGMENT and ticks_to_exit >= 1 and ticks_to_exit <= LAST_LAUGH_WINDOW

# Resolve a single command edge. Combo eligibility excludes throws and a spent escape.
static func defensive_press(pressed: bool, finishing: bool, can_escape: bool, meter: int,
		limit: Allowance, spent: bool, ticks_to_exit: int) -> Dictionary:
	var action := Action.NONE
	if pressed and finishing:
		if can_last_laugh(limit, meter, spent, ticks_to_exit):
			action = Action.LAST_LAUGH
			meter -= 2 * SEGMENT
			spent = true
	elif pressed and can_escape and meter >= 3 * SEGMENT:
		action = Action.ESCAPE
		meter -= 3 * SEGMENT
	return {"action": action, "meter": meter, "spent": spent}

# Outward component in fixed-point simulation units. Round to nearest unit.
static func brake(outward: int) -> int:
	if outward <= 0:
		return outward
	@warning_ignore("integer_division")
	return (outward * 2 + 2) / 5
