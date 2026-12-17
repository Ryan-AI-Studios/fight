extends RefCounted

const Meter = preload("res://simulation/showmanship.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_last_laugh()
	suite.test_launch_rollback()

func test_last_laugh() -> void:
	var life := Meter.Allowance.LIFE
	var cost := 2 * Meter.SEGMENT
	for mode in [Meter.Mode.PARTY, Meter.Mode.DUEL, Meter.Mode.DOUBLES]:
		check.call(Meter.allowance(mode, false) == life, "per life or stock")
	check.call(Meter.allowance(Meter.Mode.TOUR, false) == Meter.Allowance.ENCOUNTER, "per encounter")
	check.call(Meter.allowance(Meter.Mode.RANKED, false) == Meter.Allowance.OFF, "ranked disabled")
	check.call(Meter.allowance(Meter.Mode.PRIVATE, false, false) == Meter.Allowance.OFF, "private toggle off")
	check.call(Meter.allowance(Meter.Mode.PRIVATE, false, true) == life, "private toggle on")
	check.call(Meter.allowance(Meter.Mode.TRAINING, true, true, true) == Meter.Allowance.OFF, "sudden death wins")
	var practice := Meter.allowance(Meter.Mode.TRAINING, false, true, true)
	check.call(Meter.can_last_laugh(practice, cost, true, 1), "unlimited practice repeats")
	for ticks in range(-1, 8):
		check.call(Meter.can_last_laugh(life, cost, false, ticks) == (ticks >= 1 and ticks <= 6),
				"window with %d ticks remaining" % ticks)
	check.call(not Meter.can_last_laugh(life, cost - 1, false, 3), "insufficient meter")
	check.call(not Meter.can_last_laugh(life, cost, true, 3), "already spent")
	check.call(Meter.brake(20) == 8 and Meter.brake(-20) == -20, "brake outward only")
	var laugh := Meter.defensive_press(true, true, true, Meter.CAP, life, false, 2)
	check.call(laugh.action == Meter.Action.LAST_LAUGH and laugh.meter == cost and laugh.spent, "one launch cost")
	var escape := Meter.defensive_press(true, false, true, Meter.CAP, life, false, 0)
	check.call(escape.action == Meter.Action.ESCAPE and escape.meter == Meter.SEGMENT, "one combo cost")
	var blocked := Meter.defensive_press(true, true, true, Meter.CAP, Meter.Allowance.OFF, false, 2)
	check.call(blocked.action == Meter.Action.NONE and blocked.meter == Meter.CAP, "no fallback during launch")
	var held := Meter.defensive_press(false, true, true, Meter.CAP, life, false, 1)
	check.call(held.action == Meter.Action.NONE and held.meter == Meter.CAP, "no press edge")

# A straight launch toward a fixed boundary. Re-evaluate the forecast each tick.

func replay_launch(snapshot: Dictionary, first: int, press: int) -> Array:
	var state := snapshot
	var history := []
	for tick in range(first, 11):
		@warning_ignore("integer_division")
		var remaining: int = (state.distance + state.speed - 1) / state.speed
		var event := Meter.defensive_press(tick == press, true, false, state.meter,
				Meter.Allowance.LIFE, state.spent, remaining)
		var speed: int = Meter.brake(state.speed) if event.action == Meter.Action.LAST_LAUGH else state.speed
		state = {"distance": state.distance - speed, "speed": speed, "meter": event.meter, "spent": event.spent}
		history.append(state)
	return history

func test_launch_rollback() -> void:
	var initial := {"distance": 100, "speed": 10, "meter": Meter.CAP, "spent": false}
	var predicted := replay_launch(initial, 1, -1)
	check.call(predicted.back().distance == 0, "unopposed launch reaches the boundary")
	check.call(replay_launch(initial, 1, 4) == predicted, "seven ticks early")
	for depth in range(4, 8):
		var first := 11 - depth
		var press := maxi(first, 5)
		var expected := replay_launch(initial, 1, press)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_launch(corrected.back(), first, press))
		check.call(corrected == expected and corrected.back().distance > 0 and corrected.back().meter == 512,
				"late save input at rewind depth %d" % depth)
