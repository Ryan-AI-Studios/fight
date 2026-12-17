extends RefCounted

const Rules = preload("res://simulation/match_rules.gd")
const Defense = preload("res://simulation/defense.gd")
const Parry = preload("res://simulation/parry.gd")
const Meter = preload("res://simulation/showmanship.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_parry()
	suite.test_parry_rollback()
	suite.test_counterplay()
	suite.test_reflections()

func test_parry() -> void:
	var outcomes := [Parry.Result.EARLY, Parry.Result.PARRIED, Parry.Result.PARRIED,
			Parry.Result.PARRIED, Parry.Result.LATE]
	for press in range(27, 32):
		var expected_error: int = [-1, 0, 0, 0, 1][press - 27]
		check.call(Parry.timing_error(press, 30, Parry.PARRY_FRAMES) == expected_error, "drill timing %d" % press)
		check.call(Parry.judge(Parry.Attack.NORMAL, true, press, 30) == outcomes[press - 27], "parry %d" % press)
	check.call(Parry.timing_error(25, 30, Parry.PERFECT_SHIELD_FRAMES) == -1, "shield too early")
	check.call(Parry.timing_error(26, 30, Parry.PERFECT_SHIELD_FRAMES) == 0, "perfect shield opens")
	check.call(Parry.judge(Parry.Attack.NORMAL, false, 30, 30) == Parry.Result.WRONG_DIRECTION, "other side")
	for attack in [Parry.Attack.AERIAL, Parry.Attack.SPECIAL]:
		check.call(Parry.judge(attack, true, 30, 30) == Parry.Result.PARRIED, "eligible strike")
	for attack in [Parry.Attack.GRAB, Parry.Attack.ARMOR_BREAKER, Parry.Attack.ULTIMATE, Parry.Attack.HAZARD]:
		check.call(Parry.judge(attack, true, 30, 30) == Parry.Result.EXCLUDED, "excluded contact")
	check.call(Parry.judge(Parry.Attack.SPECIAL, true, 30, 30, true) == Parry.Result.EXCLUDED, "special exception")
	check.call(Parry.judge(Parry.Attack.PROJECTILE, true, 29, 30) == Parry.Result.REFLECTED, "reflect projectile")
	check.call(Parry.reward(Meter.CAP, 1, 98) == {"meter": Meter.CAP, "fatigue": 0, "shield": 100}, "resource limits")
	check.call(Parry.judge(Parry.Attack.PROJECTILE, true, 28, 30, false, 3) == Parry.Result.REFLECTED,
			"full reflection window after three melee parries")

# A correction can replace a predicted reward. Rebuild from the saved snapshot.

func replay_parry(snapshot: Dictionary, first: int, press: int) -> Array:
	var state := snapshot
	var history := []
	for tick in range(first, 31):
		if tick == press:
			state = state.merged({"press": tick}, true)
		if tick == 30 and Parry.judge(Parry.Attack.NORMAL, true, state.press, tick) == Parry.Result.PARRIED:
			state = state.merged(Parry.reward(state.meter, state.fatigue, state.shield), true)
		history.append(state)
	return history

func test_parry_rollback() -> void:
	var initial := {"meter": 320, "fatigue": 3, "press": -1, "shield": 40}
	var success := replay_parry(initial, 1, 28)
	var miss := replay_parry(initial, 1, 27)
	check.call(success.back().shield == 55 and miss.back().shield == 40, "restore 15 percent of maximum")
	check.call(success.back().meter == 384 and success.back().fatigue == 1, "parry rewards once")
	check.call(miss.back().meter == 320 and miss.back().fatigue == 3, "no reward on miss")
	for depth in range(4, 8):
		var corrected := success.slice(0, 30 - depth)
		corrected.append_array(replay_parry(corrected.back(), 31 - depth, 27))
		check.call(corrected == miss, "remove predicted parry reward at depth %d" % depth)

func test_counterplay() -> void:
	for successes in range(3):
		var first := 5 + successes
		check.call(Parry.judge(Parry.Attack.NORMAL, true, first, 7, false, successes) == Parry.Result.PARRIED,
				"first valid tick for parry %d" % (successes + 1))
		check.call(Parry.judge(Parry.Attack.NORMAL, true, first - 1, 7, false, successes) == Parry.Result.EARLY,
				"too early for parry %d" % (successes + 1))
	check.call(Parry.judge(Parry.Attack.NORMAL, true, 7, 7, false, 3) == Parry.Result.EXCLUDED, "no fourth parry")
	for priority in range(1, 5):
		check.call(Rules.clash(priority, priority) == Rules.Clash.BOTH_RECOIL, "equal clash %d" % priority)
		for weaker in range(1, priority):
			check.call(Rules.clash(priority, weaker) == Rules.Clash.FIRST_WINS, "first attack stronger")
			check.call(Rules.clash(weaker, priority) == Rules.Clash.SECOND_WINS, "second attack stronger")
	check.call(Defense.perfect_dodge(1, 1, true), "last remaining protected tick")
	check.call(Defense.perfect_dodge(2, 4, true), "second protected tick")
	check.call(not Defense.perfect_dodge(3, 4, true), "ordinary dodge")
	check.call(not Defense.perfect_dodge(1, 0, true), "exhausted dodge")
	check.call(not Defense.perfect_dodge(1, 4, false), "empty dodge")
	check.call(Defense.perfect_recovery(12) == 9 and Defense.perfect_recovery(13) == 10, "perfect recovery")
	check.call(8 * Meter.PERFECT_DODGE == Meter.SEGMENT, "perfect dodge earns one eighth")
	check.call(8 * Meter.FIRST_EQUAL_CLASH == Meter.SEGMENT, "first equal clash earns one eighth")

func replay_reflections(snapshot: Dictionary, first: int, owners: Dictionary) -> Array:
	var history := []
	var projectile := snapshot
	for tick in range(first, 16):
		if owners.has(tick):
			projectile = Parry.reflect(projectile.count, owners[tick])
		history.append(projectile)
	return history

func test_reflections() -> void:
	var initial := {"owner": 0, "count": 0, "percent": 100, "destroyed": false}
	var owners := {1: 1, 4: 0, 7: 2, 12: 3}
	var predicted := replay_reflections(initial, 1, owners)
	for tick in [1, 4, 7, 12]:
		var shot: Dictionary = predicted[tick - 1]
		check.call(shot.owner == owners[tick] and shot.percent == {1: 125, 4: 150, 7: 175, 12: 200}[tick],
				"reflection ownership and scaling on tick %d" % tick)
	check.call(Parry.reflect(predicted.back().count, 1) == {"destroyed": true}, "harmless fifth reflection")
	owners[12] = 1
	var expected := replay_reflections(initial, 1, owners)
	for depth in range(4, 8):
		var corrected := predicted.slice(0, 15 - depth)
		corrected.append_array(replay_reflections(corrected.back(), 16 - depth, owners))
		check.call(corrected == expected and corrected.back().owner == 1, "correct projectile owner at depth %d" % depth)
