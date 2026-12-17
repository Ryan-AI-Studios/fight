extends RefCounted

const Ranked = preload("res://simulation/ranked_set.gd")
const Tournament = preload("res://simulation/tournament.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_ranked_set()
	suite.test_ranked_policy()
	suite.test_tournament()

func test_ranked_set() -> void:
	var state := Ranked.start()
	check.call(not Ranked.can_rematch(state), "no rematch before the set ends")
	state = Ranked.confirm(state, 1, Ranked.Result.FIRST)
	state = Ranked.resolve_pause(Ranked.disconnect_player(state, 0), 10000, true)
	var replay := Ranked.confirm(state, 2, Ranked.Result.DRAW)
	check.call(replay.phase == Ranked.Phase.REPLAY and replay.first == 1 and replay.second == 0,
			"replay keeps the score")
	check.call(replay.reconnects == [true, false] and not Ranked.can_rematch(replay), "replay keeps reconnect history")
	check.call(Ranked.confirm(replay, 2, Ranked.Result.DRAW) == replay, "duplicate draw ignored")
	var drawn := Ranked.confirm(replay, 3, Ranked.Result.DRAW)
	check.call(drawn.phase == Ranked.Phase.DRAW and drawn.first == 1, "two draws override a lead")
	check.call(Ranked.counts_for_placement(drawn, false), "drawn set counts once")
	check.call(not Ranked.counts_for_placement(drawn, true), "verified failure excluded")
	check.call(not Ranked.counts_for_placement(replay, false), "unfinished set excluded")
	check.call(Ranked.confirm(drawn, 4, Ranked.Result.FIRST) == drawn, "final result is stable")
	var reply := Ranked.confirm(replay, 3, Ranked.Result.SECOND)
	var later := Ranked.confirm(reply, 4, Ranked.Result.DRAW)
	check.call(later.phase == Ranked.Phase.REPLAY and later.first == 1 and later.second == 1,
			"a win breaks the draw streak")
	var won := Ranked.confirm(later, 5, Ranked.Result.SECOND)
	check.call(won.phase == Ranked.Phase.SECOND_WINS and Ranked.can_rematch(won), "second player wins 2-1")
	var extra := Ranked.rematch(won)
	check.call(extra.first == 0 and extra.second == 0 and extra.reconnects == [false, false], "fresh rematch")
	extra = Ranked.confirm(extra, 1, Ranked.Result.DRAW)
	extra = Ranked.confirm(extra, 2, Ranked.Result.FIRST)
	extra = Ranked.confirm(extra, 3, Ranked.Result.FIRST)
	check.call(extra.phase == Ranked.Phase.FIRST_WINS and not Ranked.can_rematch(extra), "return to queue after rematch")
	check.call(Ranked.reconnect_status(0, false) == Ranked.Connection.PAUSE, "pause on disconnect")
	check.call(Ranked.reconnect_status(29999, true) == Ranked.Connection.RESUME, "return before expiry")
	check.call(Ranked.reconnect_status(30000, false) == Ranked.Connection.FORFEIT, "forfeit at expiry")
	check.call(Ranked.reconnect_status(30001, true) == Ranked.Connection.FORFEIT, "return too late")

func test_ranked_policy() -> void:
	check.call(Ranked.matchmaking_rating(1600, 1200) == 1480, "account weight")
	check.call(Ranked.matchmaking_rating(1200, 1600) == 1320, "fighter weight")
	check.call(Ranked.placement_target(false) == 10 and Ranked.placement_target(true) == 5, "placement sets")
	var original := Ranked.start()
	var paused := Ranked.disconnect_player(original, 0)
	check.call(paused.paused_player == 0 and original.reconnects == [false, false], "snapshot intact")
	check.call(Ranked.disconnect_player(paused, 0) == paused, "duplicate pause ignored")
	check.call(Ranked.confirm(paused, 1, Ranked.Result.FIRST) == paused, "score frozen")
	var resumed := Ranked.resolve_pause(paused, 29999, true)
	var other := Ranked.disconnect_player(resumed, 1)
	check.call(other.paused_player == 1 and other.reconnects == [true, true], "independent pause")
	var both := Ranked.resolve_pause(other, 1500, true)
	check.call(Ranked.disconnect_player(both, 0).phase == Ranked.Phase.SECOND_WINS, "first player forfeits")
	check.call(Ranked.disconnect_player(both, 1).phase == Ranked.Phase.FIRST_WINS, "second player forfeits")
	check.call(Ranked.resolve_pause(other, 30000, false).phase == Ranked.Phase.FIRST_WINS, "timeout awards set")
	var history := {}
	var delays := [0, 300, 900, 3600, 21600, 86400, 86400]
	for i in range(delays.size()):
		check.call(Ranked.restriction_seconds(history, 90000, false) == delays[i], "restriction %d" % (i + 1))
		history[i] = 89900 + i
	check.call(Ranked.restriction_seconds(history, 90000, true) == 0, "verified outage exempt")
	check.call(Ranked.restriction_seconds(history, 180000, false) == 0, "old offenses expire")
	check.call(Ranked.restriction_seconds({1: 3600, 2: 3601}, 90000, false) == 300, "rolling day boundary")

func test_tournament() -> void:
	var draw := Tournament.Outcome.DRAW
	check.call(Tournament.elimination(draw, 0) == Tournament.Next.REPLAY, "first draw replays")
	for prior in [1, 2, 5]:
		check.call(Tournament.elimination(draw, prior) == Tournament.Next.TIEBREAKER, "decider until a win")
	check.call(Tournament.elimination(Tournament.Outcome.FIRST_WIN, 3) == Tournament.Next.RECORD_WIN, "decider winner")
	var rules := Tournament.tiebreaker_rules()
	check.call(rules.stocks == 1 and rules.damage == 100 and rules.shrinking_zones, "decider start")
	check.call(not rules.items and not rules.hazards and not rules.last_laugh, "decider exclusions")
	check.call(Tournament.round_robin_points(draw) == [1, 1], "draw splits points")
	check.call(Tournament.round_robin_points(Tournament.Outcome.FIRST_WIN) == [3, 0], "first player points")
	check.call(Tournament.round_robin_points(Tournament.Outcome.SECOND_WIN) == [0, 3], "second player points")
