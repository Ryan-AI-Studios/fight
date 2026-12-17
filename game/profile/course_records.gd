extends RefCounted

# Times are integer simulation ticks. The caller computes adjusted race times
# and supplies the eligibility decision. A personal library can keep its own board.
enum Objective { RACE, POINTS, SURVIVAL }

# Only a validated cosmetic change can reuse the previous gameplay revision.
# Keep the exact published revision with the recording for playback.
static func board_revision(previous: int, published: int, cosmetic: bool, validated: bool) -> int:
	return previous if previous > 0 and cosmetic and validated else published

static func beats(objective: Objective, value: int, target: int) -> bool:
	return value < target if objective == Objective.RACE else value > target

# The caller supplies one eligible board and opaque entrant keys. Sequence is
# assigned at receipt, before verification. Only the best run per entrant ranks.
static func standings(objective: Objective, entries: Array) -> Array:
	var ordered := entries.filter(func(entry): return entry.verified == true)
	ordered.sort_custom(func(a, b):
		if a.value == b.value:
			return a.sequence < b.sequence
		return beats(objective, a.value, b.value)
	)
	var ranked := []
	var seen := {}
	var rank := 0
	for entry in ordered:
		if seen.has(entry.entrant):
			continue
		seen[entry.entrant] = true
		if ranked.is_empty() or ranked.back().value != entry.value:
			rank = ranked.size() + 1
		ranked.append({"rank": rank, "value": entry.value, "sequence": entry.sequence})
	return ranked

static func key(code: String, revision: int, route: String, rules: String,
		player_format: String, objective: Objective) -> String:
	return JSON.stringify([code, revision, route, rules, player_format, objective])

static func submit(records: Dictionary, code: String, revision: int, route: String,
		rules: String, player_format: String, objective: Objective, value: int, eligible: bool) -> bool:
	if not eligible or code.is_empty() or revision < 1 or route.is_empty() or rules.is_empty() or player_format.is_empty():
		return false
	if objective != Objective.POINTS and value < 0:
		return false
	var id := key(code, revision, route, rules, player_format, objective)
	if records.has(id):
		var current := int(records[id])
		if not beats(objective, value, current):
			return false
	records[id] = value
	return true
