extends SceneTree

const Board = preload("res://simulation/springboard.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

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
	print("Springboard checks: ", checks, ", failures: ", failures)
	quit(1 if failures else 0)
