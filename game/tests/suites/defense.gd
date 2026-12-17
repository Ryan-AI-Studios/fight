extends RefCounted

const Rules = preload("res://simulation/match_rules.gd")
const Defense = preload("res://simulation/defense.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_defense()
	suite.test_fatigue()
	suite.test_scaling()

func replay_respawn(snapshot: Dictionary, first: int, end: int, drop: int, offense: int) -> Array:
	var history := []
	for tick in range(first, end):
		var result := Defense.respawn_tick(snapshot, tick == drop, tick == offense)
		history.append(result)
		snapshot = result.next
	return history

func test_defense() -> void:
	var expected_frames := {
		Defense.Dodge.SPOT: [6, 4, 2],
		Defense.Dodge.FORWARD_ROLL: [5, 3, 1],
		Defense.Dodge.BACKWARD_ROLL: [5, 3, 1],
		Defense.Dodge.DIRECTIONAL_AIR: [4, 2, 0],
		Defense.Dodge.NEUTRAL_AIR: [7, 5, 3],
	}
	for move in expected_frames:
		for repeat in range(3):
			var frames := Defense.dodge_frames(move, repeat * Defense.REPEAT_COST)
			check.call(frames == expected_frames[move][repeat], "dodge %d repeat %d" % [move, repeat])
	check.call(Defense.TECH_FRAMES == 4, "wall and floor tech duration")
	var initial := Defense.boarding()
	for release in [0, 60, 180]:
		var drop: int = -1 if release == 180 else release
		var end: int = release + 120
		var history := replay_respawn(initial, 0, end + 1, drop, -1)
		check.call(history.slice(0, end).all(func(step): return step.protected_now), "unbroken protection until %d" % end)
		check.call(not history[end].protected_now, "vulnerable on tick %d" % end)
		check.call(history[release].next.protection == 119, "first tick of release at %d" % release)
		var cancel := replay_respawn(initial, 0, release + 2, drop, release)
		check.call(not cancel[release].protected_now and not cancel.back().protected_now, "cancel on release")

	# A late input drops the rider early. A follow-up grab cancels protection.
	var predicted := replay_respawn(initial, 0, 181, -1, -1)
	for depth in range(4, 8):
		var first := predicted.size() - depth
		var expected := replay_respawn(initial, 0, 181, first, first + 1)
		var corrected := predicted.slice(0, first)
		corrected.append_array(replay_respawn(corrected.back().next, first, 181, first, first + 1))
		check.call(corrected == expected and not corrected.back().protected_now, "corrected respawn at depth %d" % depth)

func replay_fatigue(initial: Dictionary, first: int, end: int, start_tick: int) -> Array:
	var state := initial
	var history := []
	for tick in range(first, end):
		state = Defense.fatigue_tick(state.penalty, state.rested, tick == start_tick, tick >= start_tick)
		history.append(state)
	return history

func test_fatigue() -> void:
	var state := {"penalty": 0, "rested": 0}
	var windows := []
	for move in [Defense.Dodge.SPOT, Defense.Dodge.FORWARD_ROLL, Defense.Dodge.DIRECTIONAL_AIR]:
		windows.append(Defense.dodge_frames(move, state.penalty))
		state = Defense.fatigue_tick(state.penalty, state.rested, true, true)
	check.call(windows == [6, 3, 0], "mixed dodges share fatigue")
	check.call(state.penalty == 4, "fatigue caps at four")
	check.call(Defense.fatigue_tick(4, 0, false, true) == state, "ongoing dodge holds fatigue")
	var rest := replay_fatigue(state, 0, 121, 999)
	for duration in [29, 30, 59, 60, 89, 90, 119, 120, 121]:
		var remaining := 4 - floori(duration / 30.0)
		check.call(rest[duration - 1].penalty == remaining, "rest for %d ticks" % duration)
	check.call(Defense.dodge_frames(Defense.Dodge.SPOT, rest[59].penalty) == 4, "one second recovery")
	# Correct a predicted rest just before the second fatigue point clears.
	for depth in range(4, 8):
		var first := 63 - depth
		var expected := replay_fatigue(state, 0, 63, first)
		var corrected := rest.slice(0, first)
		corrected.append_array(replay_fatigue(corrected.back(), first, 63, first))
		check.call(corrected == expected and corrected.back().penalty == 4 and corrected.back().rested == 0,
				"corrected dodge at depth %d" % depth)

func test_scaling() -> void:
	var rates := [100, 100, 100, 90, 90, 90, 80, 80, 80, 70, 70, 70, 60]
	for i in range(rates.size()):
		check.call(Rules.combo_damage_percent(i + 1) == rates[i], "damage on hit %d" % (i + 1))
	check.call(Rules.combo_damage_percent(100) == 60, "long combo damage floor")
