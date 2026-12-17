extends RefCounted

const Rules = preload("res://simulation/match_rules.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_match_rules()
	suite.test_finish_rollback()

func test_match_rules() -> void:
	check.call(Rules.ranked_timeout(2, 180, 1, 0) == Rules.Timeout.FIRST_WINS, "stocks beat damage")
	check.call(Rules.ranked_timeout(1, 0, 2, 999) == Rules.Timeout.SECOND_WINS, "stocks in reverse order")
	check.call(Rules.ranked_timeout(1, 8, 1, 9) == Rules.Timeout.FIRST_WINS, "lower damage wins")
	check.call(Rules.ranked_timeout(1, 9, 1, 8) == Rules.Timeout.SECOND_WINS, "damage in reverse order")
	check.call(Rules.ranked_timeout(2, 10, 2, 10) == Rules.Timeout.SUDDEN_DEATH, "exact tie")
	var state := Rules.sudden_death(1, 8)
	for damage in [150, 200, 250, 300]:
		check.call(state.start_damage == damage, "sudden death at %d" % damage)
		check.call(Rules.sudden_death(state.attempt, 2) == state, "two survivors keep playing")
		check.call(Rules.sudden_death(state.attempt, 1).outcome == Rules.Outcome.WIN, "last survivor wins")
		state = Rules.sudden_death(state.attempt, 0)
	check.call(state.outcome == Rules.Outcome.DRAW, "fourth simultaneous finish draws")

# Three simultaneous finishes, then a predicted double ring-out in attempt four.

func replay_finish(attempt: int, survivor_counts: Array) -> Array:
	var history := []
	for count in survivor_counts:
		var state := Rules.sudden_death(attempt, count)
		history.append(state)
		if state.outcome != Rules.Outcome.PLAY:
			break
		attempt = state.attempt
	return history

func test_finish_rollback() -> void:
	var counts := [2, 0, 2, 0, 2, 0, 2, 0]
	var predicted := replay_finish(1, counts)
	check.call(predicted.back().outcome == Rules.Outcome.DRAW, "predicted draw")
	counts[-1] = 1
	var expected := replay_finish(1, counts)
	check.call(expected.back().outcome == Rules.Outcome.WIN, "one survivor after correction")
	for depth in range(4, 8):
		var start := counts.size() - depth
		var corrected := predicted.slice(0, start)
		corrected.append_array(replay_finish(corrected.back().attempt, counts.slice(start)))
		check.call(corrected == expected, "corrected finish at rewind depth %d" % depth)
