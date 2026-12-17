extends RefCounted

const Spotlight = preload("res://simulation/spotlight.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_spotlight()

func test_spotlight() -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/max.json").simplify_path()
	var fighter: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var duration := int(fighter.spotlight_duration_ticks)
	check.call(duration == 5 * Engine.physics_ticks_per_second, "Max has five seconds of light")
	check.call(int(fighter.air_jumps) == 2, "Max has two air jumps")
	var up := Spotlight.Launch.UP
	var side := Spotlight.Launch.SIDEWAYS
	var marks := Spotlight.place({}, 0, 20, duration, 1, -50, 50)
	var wide := Spotlight.radius(50, true)
	check.call(wide == 75 and Spotlight.radius(50, false) == 50, "Prime Time is 50 percent wider")
	var premium := Spotlight.place(marks, 0, 20, duration, 1, -wide, wide)
	check.call(Spotlight.launch_for_hit(10, premium, 0, 319, 1, 75) == up, "Prime Time outer edge")
	check.call(Spotlight.launch_for_hit(10, premium, 0, 320, 1, 75) == side, "Prime Time still lasts five seconds")
	for move_slot in range(1, 23):
		var lit := Spotlight.launch_for_hit(move_slot, marks, 0, 21, 1, 0)
		var unlit := Spotlight.launch_for_hit(move_slot, marks, 0, 21, 1, 100)
		if move_slot == 10:
			check.call(lit == up and unlit == side, "only Take a Bow redirects")
		else:
			check.call(lit == Spotlight.Launch.UNCHANGED and unlit == lit,
					"spotlight leaves Max move %d unchanged" % move_slot)
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 19, 1, 0) == side, "before placement")
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 20, 1, -50) == up, "left edge at placement")
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 319, 1, 50) == up, "right edge on last tick")
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 320, 1, 0) == side, "expired spotlight")
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 21, 1, 51) == side, "outside spotlight")
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 21, 2, 0) == side, "platform above the light")
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 1, 21, 1, 0) == side, "cannot borrow a rival's light")
	marks = Spotlight.place(marks, 1, 21, duration, 1, -50, 50)
	var moved := Spotlight.place(marks, 0, 22, duration, 1, 100, 200)
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, moved, 0, 23, 1, 0) == side, "recast removes first light")
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, moved, 0, 23, 1, 150) == up, "recast moves the light")
	check.call(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, moved, 1, 23, 1, 0) == up, "other Max keeps his light")
	# A late placement replaces a predicted sideways hit on the last tick.
	for depth in range(4, 8):
		var first := 321 - depth
		var expected := replay_spotlight(marks, 310, first)
		var predicted := replay_spotlight(marks, 310, -1)
		check.call(predicted.back().launch == side and expected.back().launch == up, "recast changes hit")
		var corrected := predicted.slice(0, first - 310)
		corrected.append_array(replay_spotlight(corrected.back().marks, first, first))
		check.call(corrected == expected, "spotlight rollback depth %d" % depth)

func replay_spotlight(initial: Dictionary, first: int, placement: int) -> Array:
	var marks := initial
	var history := []
	for tick in range(first, 321):
		if tick == placement:
			marks = Spotlight.place(marks, 0, tick, 300, 1, 100, 200)
		history.append({"marks": marks, "launch": Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, tick, 1, 150)})
	return history
