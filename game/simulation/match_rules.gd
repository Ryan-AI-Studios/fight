extends RefCounted

enum Timeout { FIRST_WINS, SECOND_WINS, SUDDEN_DEATH }
const START_DAMAGE := [150, 200, 250, 300]
enum Outcome { PLAY, WIN, DRAW }
enum Clash { BOTH_RECOIL, FIRST_WINS, SECOND_WINS }

static func clash(first: int, second: int) -> Clash:
	assert(first >= 1 and first <= 4 and second >= 1 and second <= 4)
	if first == second:
		return Clash.BOTH_RECOIL
	return Clash.FIRST_WINS if first > second else Clash.SECOND_WINS

# One-based count supplied by combat. Keep the percentage integral until
# damage is applied so this function never rounds a fractional hit.
static func combo_damage_percent(counted_hit: int) -> int:
	assert(counted_hit >= 1)
	@warning_ignore("integer_division")
	var tier := mini(4, (counted_hit - 1) / 3)
	return 100 - 10 * tier

static func ranked_timeout(stocks_a: int, damage_a: int, stocks_b: int, damage_b: int) -> Timeout:
	if stocks_a != stocks_b:
		return Timeout.FIRST_WINS if stocks_a > stocks_b else Timeout.SECOND_WINS
	if damage_a != damage_b:
		return Timeout.FIRST_WINS if damage_a < damage_b else Timeout.SECOND_WINS
	return Timeout.SUDDEN_DEATH

# Call once after all ring-outs for this tick. Attempt numbers start at 1.
# The caller retains the player slots and resolves the winner from the survivors.
static func sudden_death(attempt: int, survivors: int) -> Dictionary:
	assert(attempt >= 1 and attempt <= START_DAMAGE.size())
	assert(survivors >= 0)
	if survivors == 1:
		return {"outcome": Outcome.WIN, "attempt": attempt}
	if survivors == 0:
		if attempt == START_DAMAGE.size():
			return {"outcome": Outcome.DRAW, "attempt": attempt}
		attempt += 1
	return {"outcome": Outcome.PLAY, "attempt": attempt, "start_damage": START_DAMAGE[attempt - 1]}
