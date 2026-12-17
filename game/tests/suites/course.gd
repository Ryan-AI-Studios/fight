extends RefCounted

const Course = preload("res://simulation/course_rules.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_course_rules()
	suite.test_course_rollback()
	suite.test_course_standings()

func test_course_rules() -> void:
	var initial := Course.start()
	var off := Course.Boundary.OFF
	var recovery := Course.Boundary.CHECKPOINT
	var survival := Course.Boundary.ELIMINATION
	var cost := 180
	var fall := Course.step(initial, false, true, false, off)
	check.call(fall.outcome == Course.Outcome.RESPAWN and fall.next.wait == 120, "two-second fall delay")
	var waiting: Dictionary = fall.next
	for tick in range(120):
		waiting = Course.step(waiting, true, false, false, off).next
	check.call(waiting.wait == 0 and waiting.penalty == 0, "no second charge during respawn")
	var behind := Course.step(initial, true, true, false, off)
	check.call(behind.outcome == Course.Outcome.TIME_ONLY and behind.next.wait == 0
			and behind.next.penalty == cost and not behind.next.out, "off-screen fall costs time only")
	var still := Course.step(behind.next, true, false, false, off)
	check.call(still.next.penalty == cost and still.outcome == Course.Outcome.CONTINUE, "one charge per incident")
	var overlap := Course.step(still.next, true, false, true, recovery)
	check.call(overlap.next.wait == 0 and overlap.next.penalty == cost, "no delayed boundary charge")
	var back := Course.step(still.next, false, false, false, off)
	check.call(Course.step(back.next, true, false, false, off).next.penalty == cost * 2, "new incident")
	check.call(Course.step(initial, false, false, true, off).outcome == Course.Outcome.CONTINUE,
			"moving boundary disabled")
	check.call(Course.step(initial, false, false, true, recovery).outcome == Course.Outcome.RESPAWN,
			"checkpoint boundary")
	check.call(Course.step(initial, true, false, false, survival).outcome == Course.Outcome.TIME_ONLY,
			"off-screen alone never eliminates")
	var out := Course.step(initial, true, false, true, survival)
	check.call(out.next.out and out.next.penalty == 0 and out.next.wait == 0, "explicit survival boundary only")

func replay_course(snapshot: Dictionary, first: int, behind_from: int) -> Array:
	var history := []
	var state := snapshot
	for tick in range(first, 11):
		var event := Course.step(state, tick >= behind_from, false, false, Course.Boundary.OFF)
		history.append(event)
		state = event.next
	return history

func test_course_rollback() -> void:
	var expected := replay_course(Course.start(), 1, 11)
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_course(Course.start(), 1, first)
		check.call(predicted.back().next.penalty == 180, "single predicted charge")
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_course(corrected.back().next, first, 11))
		check.call(corrected == expected, "remove off-screen charge at rewind depth %d" % depth)

func test_course_standings() -> void:
	var ruckus := Course.adjusted_ticks(60 * 60, 2 * Course.OFFSCREEN_TICKS, 0, false)
	var gus := Course.adjusted_ticks(63 * 60, 0, 0, false)
	var max_time := Course.adjusted_ticks(62 * 60, Course.OFFSCREEN_TICKS, 0, false)
	check.call(ruckus == 66 * 60 and max_time == 65 * 60 and gus == 63 * 60, "adjusted finish times")
	check.call(gus < max_time and max_time < ruckus, "Gus wins despite crossing last")
	check.call(Course.adjusted_ticks(3600, 180, 2, false) == 3660, "two golden tickets")
	check.call(Course.adjusted_ticks(3600, 180, 2, true) == 3780, "no ticket bonus in standard time trial")
	check.call(Course.can_grab(-1) and not Course.can_grab(0), "grab protection starts on release")
	check.call(not Course.can_grab(119) and Course.can_grab(120), "grab protection lasts two seconds")
