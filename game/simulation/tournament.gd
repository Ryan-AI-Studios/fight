extends RefCounted

enum Outcome { FIRST_WIN, SECOND_WIN, DRAW }
enum Next { RECORD_WIN, REPLAY, TIEBREAKER }

static func elimination(outcome: Outcome, previous_draws: int) -> Next:
	if outcome != Outcome.DRAW:
		return Next.RECORD_WIN
	return Next.TIEBREAKER if previous_draws >= 1 else Next.REPLAY

static func tiebreaker_rules() -> Dictionary:
	return {"stocks": 1, "damage": 100, "items": false, "hazards": false,
			"last_laugh": false, "shrinking_zones": true}

static func round_robin_points(outcome: Outcome) -> Array:
	if outcome == Outcome.DRAW:
		return [1, 1]
	return [3, 0] if outcome == Outcome.FIRST_WIN else [0, 3]
