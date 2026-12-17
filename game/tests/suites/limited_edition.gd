extends RefCounted

const Photos = preload("res://simulation/limited_edition.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_limited_edition()

func test_limited_edition() -> void:
	var start := Photos.start(0)
	var first := Photos.contact(start, 0, 7, false)
	check.call(first.hit == {"owner": 0, "percent": 100, "target": 7}, "first photo damages slot eight")
	var bounce := Photos.contact(first.state, 1, 2, true)
	check.call(not bounce.has("hit") and bounce.state.photos[2].owner == 0, "only one photo changes hands")
	var duplicate := Photos.contact(bounce.state, 1, 7, false)
	check.call(not duplicate.has("hit"), "a reflection cannot reset the limit")
	var third := Photos.contact(duplicate.state, 2, 2, false)
	check.call(third.hit.target == 2, "reflecting is not taking damage")
	check.call(Photos.contact(Photos.start(0), 0, 7, false).has("hit"), "fresh activation resets the limit")
	var state := start
	for i in range(5):
		state = Photos.contact(state, 0, 1 + i % 2, true).state
	check.call(state.photos[0].destroyed and not state.photos[1].destroyed, "fifth reflection removes one photo")
	check.call(not Photos.contact(state, 0, 4, false).has("hit"), "destroyed photo cannot hit")
	for depth in range(4, 8):
		var expected := replay_photos(start, 1, 11 - depth)
		var predicted := replay_photos(start, 1, -1)
		var corrected := predicted.slice(0, 10 - depth)
		corrected.append_array(replay_photos(corrected.back().state, 11 - depth, 11 - depth))
		check.call(corrected == expected and corrected.back().hit.owner == 2
				and corrected.back().hit.percent == 125 and predicted.back().hit.owner == 0,
				"late reflection corrects photo credit at depth %d" % depth)

func replay_photos(initial: Dictionary, first: int, bounce_tick: int) -> Array:
	var history := []
	var step := {"state": initial}
	for tick in range(first, 11):
		if tick == 1:
			step = Photos.contact(step.state, 0, 7, false)
		elif tick == bounce_tick:
			step = Photos.contact(step.state, 1, 2, true)
		elif tick == 10:
			step = Photos.contact(step.state, 1, 3, false)
		else:
			step = {"state": step.state}
		history.append(step)
	return history
