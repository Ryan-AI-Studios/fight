extends RefCounted

enum Launch { SIDEWAYS, UP, UNCHANGED }
const TAKE_A_BOW := 10

# Choose an even base radius so the enhanced radius is an integer too.
static func radius(base: int, prime_time: bool) -> int:
	assert(base > 0 and base % 2 == 0)
	return base + (base >> 1) if prime_time else base

# Each placement replaces only the casting slot's mark. Coordinates are
# integer distances along the marked surface. Earlier snapshots stay intact.
static func place(marks: Dictionary, slot: int, tick: int, duration: int,
		surface: int, left: int, right: int) -> Dictionary:
	var next := marks.duplicate()
	next[slot] = {
		"start": tick, "end": tick + duration,
		"surface": surface, "left": left, "right": right
	}
	return next

# Call for a confirmed Max hit. The caller resolves contact, shielding
# and launch strength. The visual cone never enters the direction check.
static func launch_for_hit(move_slot: int, marks: Dictionary, slot: int, tick: int,
		surface: int, x: int) -> Launch:
	if move_slot != TAKE_A_BOW:
		return Launch.UNCHANGED
	if not marks.has(slot):
		return Launch.SIDEWAYS
	var mark: Dictionary = marks[slot]
	if tick < mark.start or tick >= mark.end or surface != mark.surface:
		return Launch.SIDEWAYS
	return Launch.UP if x >= mark.left and x <= mark.right else Launch.SIDEWAYS
