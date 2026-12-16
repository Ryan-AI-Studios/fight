extends SceneTree

const Board = preload("res://simulation/springboard.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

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
	check(predicted.back().launch == 1, "unopposed slam goes right")
	for depth in range(4, 8):
		var first_tick := 31 - depth
		var expected := replay_board(1, 1, first_tick)
		check(expected.back().launch == -1, "early shove sends Gus left")
		# Preserve history through the tick before the corrected contact.
		var corrected := predicted.slice(0, first_tick - 1)
		corrected.append_array(replay_board(corrected.back().arrow, first_tick, first_tick))
		check(corrected == expected, "corrected board history at rewind depth %d" % depth)
	check(replay_board(1, 1, 30) == predicted, "same-tick shove cannot reverse the slam")

func _initialize() -> void:
	var rig_path := ProjectSettings.globalize_path("res://").path_join("../data/arenas/stunt-rig.json").simplify_path()
	var rig = JSON.parse_string(FileAccess.get_file_as_string(rig_path))
	if not rig is Dictionary:
		printerr("Missing Stunt Rig data")
		quit(1)
		return
	check(int(rig.ticks_per_second) == Engine.physics_ticks_per_second, "simulation rate")
	check(rig.springboard.same_tick_winner == "slam", "tie rule")
	check(Board.resolve(1, [1], false, false).arrow == -1, "land on right")
	check(Board.resolve(-1, [-1], false, false).arrow == 1, "land on left")
	check(Board.resolve(1, [], false, false).arrow == 1, "walk across")
	check(Board.resolve(1, [-1, 1], false, false) == Board.resolve(1, [1, -1], false, false), "slot order")
	check(Board.resolve(-1, [1, -1], false, false).arrow == -1, "equal landings")
	check(Board.resolve(1, [1], true, true).launch == 1, "slam wins simultaneous contact")
	for example in rig.reversal_examples:
		var arrow := 1
		var launch := 0
		for tick in range(1, 31):
			var state := Board.resolve(arrow, [], tick == int(example.shove_start) + 7, tick == 30)
			arrow = state.arrow
			launch = state.launch
		check(launch == (-1 if example.winner == "shove" else 1), "shove start " + str(example.shove_start))
	test_rollback()
	print("Springboard checks: ", checks, ", failures: ", failures)
	quit(1 if failures else 0)
