extends RefCounted

const Board = preload("res://simulation/springboard.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_examples()
	suite.test_rollback()

# The ready board's only persistent state is its arrow. Record each tick's
# launch separately so a correction must also replace the predicted outcome.
func replay_board(initial_arrow: int, first_tick: int, shove_tick: int) -> Array:
	var history := []
	var arrow := initial_arrow
	for tick in range(first_tick, 31):
		var state := Board.resolve(arrow, [], tick == shove_tick, tick == 30)
		history.append(state)
		arrow = state.arrow
	return history

func test_rollback() -> void:
	var predicted := replay_board(1, 1, -1)
	check.call(predicted.back().launch == 1, "unopposed slam goes right")
	for depth in range(4, 8):
		var first_tick := 31 - depth
		var expected := replay_board(1, 1, first_tick)
		check.call(expected.back().launch == -1, "early shove sends Gus left")
		# Preserve history through the tick before the corrected contact.
		var corrected := predicted.slice(0, first_tick - 1)
		corrected.append_array(replay_board(corrected.back().arrow, first_tick, first_tick))
		check.call(corrected == expected, "corrected board history at rewind depth %d" % depth)
	check.call(replay_board(1, 1, 30) == predicted, "same-tick shove cannot reverse the slam")

func test_examples() -> void:
	var rig_path := ProjectSettings.globalize_path("res://").path_join("../data/arenas/stunt-rig.json").simplify_path()
	var rig = JSON.parse_string(FileAccess.get_file_as_string(rig_path))
	if not rig is Dictionary:
		printerr("Missing Stunt Rig data")
		check.call(false, "Stunt Rig fixture is available")
		return
	check.call(int(rig.ticks_per_second) == Engine.physics_ticks_per_second, "simulation rate")
	check.call(rig.springboard.same_tick_winner == "slam", "tie rule")
	check.call(Board.resolve(1, [1], false, false).arrow == -1, "land on right")
	check.call(Board.resolve(-1, [-1], false, false).arrow == 1, "land on left")
	check.call(Board.resolve(1, [], false, false).arrow == 1, "walk across")
	check.call(Board.resolve(1, [-1, 1], false, false) == Board.resolve(1, [1, -1], false, false), "slot order")
	check.call(Board.resolve(-1, [1, -1], false, false).arrow == -1, "equal landings")
	check.call(Board.resolve(1, [1], true, true).launch == 1, "slam wins simultaneous contact")
	for example in rig.reversal_examples:
		var arrow := 1
		var launch := 0
		for tick in range(1, 31):
			var state := Board.resolve(arrow, [], tick == int(example.shove_start) + 7, tick == 30)
			arrow = state.arrow
			launch = state.launch
		check.call(launch == (-1 if example.winner == "shove" else 1), "shove start " + str(example.shove_start))
