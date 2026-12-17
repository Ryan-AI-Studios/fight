extends RefCounted

const Records = preload("res://profile/course_records.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_course_records()
	suite.test_standings()

func test_course_records() -> void:
	var board := {}
	var race := Records.Objective.RACE
	var id := Records.key("course-a", 1, "route", "standard", "solo", race)
	check.call(not board.has(id), "unplayed course")
	for ticks in [3960, 3780, 3900]:
		Records.submit(board, "course-a", 1, "route", "standard", "solo", race, ticks, true)
	check.call(board[id] == 3780, "fastest adjusted result")
	check.call(not Records.submit(board, "course-a", 1, "route", "standard", "solo", race, 1, false),
			"ineligible result ignored")
	Records.submit(board, "course-a", 2, "route", "standard", "solo", race, 5000, true)
	Records.submit(board, "course-b", 1, "route", "standard", "solo", race, 100, true)
	Records.submit(board, "course-a", 1, "route", "casual", "solo", race, 150, true)
	Records.submit(board, "course-a", 1, "route", "standard", "duo", race, 200, true)
	Records.submit(board, "course-a", 1, "alternate", "standard", "solo", race, 300, true)
	check.call(board.size() == 6 and board[id] == 3780, "separate comparable records")
	for goal in [Records.Objective.POINTS, Records.Objective.SURVIVAL]:
		for result in [100, 450, 200]:
			Records.submit(board, "course-a", 1, "route", "standard", "solo", goal, result, true)
		check.call(board[Records.key("course-a", 1, "route", "standard", "solo", goal)] == 450, "highest result wins")

func test_standings() -> void:
	var race := Records.Objective.RACE
	# Later submissions can finish verification first.
	var runs := [
		{"entrant": "b", "sequence": 3, "value": 2529, "verified": true},
		{"entrant": "c", "sequence": 2, "value": 2543, "verified": true},
		{"entrant": "a", "sequence": 1, "value": 2529, "verified": true},
		{"entrant": "a", "sequence": 4, "value": 2529, "verified": true},
		{"entrant": "d", "sequence": 5, "value": 2200, "verified": false},
	]
	var result := Records.standings(race, runs)
	check.call(result == [
		{"rank": 1, "value": 2529, "sequence": 1},
		{"rank": 1, "value": 2529, "sequence": 3},
		{"rank": 3, "value": 2543, "sequence": 2}
	], "oldest first, shared rank, no duplicate or pending result")
	check.call(Records.standings(race, []).is_empty(), "unclaimed record")
	check.call(runs[0].sequence == 3, "sorting leaves submission history intact")
	runs.reverse()
	check.call(Records.standings(race, runs) == result, "tie order independent of verification order")
	for goal in [Records.Objective.POINTS, Records.Objective.SURVIVAL]:
		var high := Records.standings(goal, runs)
		check.call(high[0].sequence == 2 and high[1].rank == 2 and high[2].rank == 2
				and high[1].sequence == 1, "higher scores first with shared second place")
	runs.append({"entrant": "b", "sequence": 6, "value": 2528, "verified": true})
	var faster := Records.standings(race, runs)
	check.call(faster.size() == 3 and faster[0].sequence == 6 and faster[1].rank == 2, "one tick faster wins")
	check.call(Records.beats(race, 2528, 2529) and not Records.beats(race, 2529, 2529), "strict builder time")
	check.call(Records.beats(Records.Objective.POINTS, 51, 50), "strict builder score")
	var original := Records.board_revision(0, 1, false, true)
	var painted := Records.board_revision(original, 2, true, true)
	check.call(painted == 1 and Records.board_revision(painted, 3, true, true) == 1, "cosmetic revision chain")
	check.call(Records.board_revision(painted, 3, false, true) == 3, "new obstacle gets new board")
	check.call(Records.board_revision(painted, 3, true, false) == 3, "unvalidated change cannot inherit")
