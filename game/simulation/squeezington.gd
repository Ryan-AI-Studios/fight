extends RefCounted

const Parry = preload("res://simulation/parry.gd")
const Meter = preload("res://simulation/showmanship.gd")
enum Event { NONE, SHIELD_CONTACT, PARRY, TEA_START, INTERRUPTED, MOVE_ACTIVE,
		ORDINARY_HIT, HEAVY_HIT, ARMOR_BREAKER, GRAB, ARMOR_END, STOCK_LOST, TAUNT }
enum OrganPhase { WINDUP, CHORD, SHOCKWAVE, HAT_RETURN }
const ROYAL_BELLY_FLOP := 10

static func initial(armor_ticks: int) -> Dictionary:
	return {"charged": false, "tea_due": -1, "armor": false,
			"armor_ticks": armor_ticks, "armor_until": -1}

# Resolve the request once at move start, before any interruptible windup.
# The caller supplies the base reach, recovery height or tea duration.
static func special(slot: int, requested: bool, meter: int, base: int, data: Dictionary) -> Dictionary:
	assert(slot >= 9 and slot <= 12)
	var rules: Dictionary = data.enhancements
	var cost := int(rules.cost_segments) * Meter.SEGMENT
	var enhanced := requested and meter >= cost
	var scale := 100
	if enhanced:
		meter -= cost
		match slot:
			9: scale = int(rules.suction_range_percent)
			11: scale = int(rules.recovery_height_percent)
			12: scale = int(rules.tea_duration_percent)
	@warning_ignore("integer_division")
	var amount := (base * scale + 50) / 100
	return {"meter": meter, "enhanced": enhanced, "amount": amount,
			"steering": enhanced and slot in [ROYAL_BELLY_FLOP, 11]}

# Pass the boost recorded at takeoff, even if the armor has already broken.
# Accumulate the mask for one flop. Body contact wins simultaneous overlap.
static func flop_finish(previous: int, body: int, wave: int, enhanced: bool, boosted: bool) -> Dictionary:
	var direct := body & ~previous
	var splash := wave & ~(body | previous) if enhanced and boosted else 0
	return {"direct": direct, "wave": splash, "history": previous | direct | splash}

# Resolve accepted events in simulation order. Input arbitration decides
# whether a contact was shielded or parried before calling this function.
# For SHIELD_CONTACT, value is the shield press tick. For TEA_START, it
# is the duration supplied by the move, independent of audio playback.
# MOVE_ACTIVE carries a move slot. For the flop this is the takeoff tick.
# Takeoff counts as the first protected tick. ARMOR_END can cut flight short.
# Strike events carry incoming damage.
static func advance(previous: Dictionary, tick: int, event: Event, value: int = 0) -> Dictionary:
	var charged: bool = previous.charged
	var due: int = previous.tea_due
	var armor_until: int = previous.armor_until
	var armor: bool = previous.armor and tick < armor_until
	var boosted := false
	var spilled := false
	var strike := event in [Event.ORDINARY_HIT, Event.HEAVY_HIT, Event.ARMOR_BREAKER]
	var resisted := armor and event == Event.ORDINARY_HIT
	var interrupted := (strike and not resisted) or event in [Event.INTERRUPTED, Event.GRAB]
	if event == Event.STOCK_LOST:
		charged = false
		due = -1
		armor = false
	elif interrupted or resisted:
		spilled = due >= 0
		due = -1
		armor = false
	elif due >= 0:
		if tick >= due:
			charged = true
			due = -1
	elif event != Event.NONE:
		armor = false
		if event == Event.TEA_START:
			assert(value > 0)
			due = tick + value
		elif event == Event.SHIELD_CONTACT:
			if Parry.timing_error(value, tick, Parry.PERFECT_SHIELD_FRAMES) == 0:
				charged = true
		elif event == Event.MOVE_ACTIVE and value == ROYAL_BELLY_FLOP:
			boosted = charged
			armor = charged
			armor_until = tick + int(previous.armor_ticks)
			charged = false
	return {"state": {"charged": charged, "tea_due": due, "armor": armor,
			"armor_ticks": previous.armor_ticks, "armor_until": armor_until if armor else -1},
			"boosted": boosted, "spilled": spilled, "interrupted": interrupted,
			"resisted": resisted, "damage": value if strike else 0}

# One bit per eligible target after collision and defense checks. Keep the
# launch history for the duration of one ultimate. The chord can affect a
# fighter without consuming their finishing launch.
static func philharmonic(launched: int, contacts: int, phase: OrganPhase) -> Dictionary:
	var chord := contacts if phase == OrganPhase.CHORD else 0
	var finish := contacts & ~launched if phase == OrganPhase.SHOCKWAVE else 0
	return {"chord": chord, "finish": finish, "launched": launched | finish}
