extends RefCounted
const Session = preload("res://simulation/match_session.gd")
const Move = preload("res://simulation/training_movement.gd")

static func run(check: Callable) -> void:
	var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/training.json"))
	_reversal(config, check)
	_riders(config, check)
	_play(config, check)
	_rollback(config, check)
	_input_edges(config, check)
	_stall(config, check)
	_credit(config, check)

static func _stall(config: Dictionary, check: Callable) -> void:
	check.call(not Session.new({}, 2).is_valid(), "reject missing spawn data")
	var session := Session.new(config, 2)
	for tick in range(Session.HISTORY):
		check.call(session.step([0, 0]), "within rollback window")
	var before := session.fingerprint()
	check.call(not session.step([0, 0]) and session.fingerprint() == before, "full window stalls without mutation")
	check.call(session.correct(1, 0, Move.JUMP) and session.state.fighters[0].y > 0, "oldest prediction remains correctable")
	session.confirm_through(1)
	check.call(session.step([0, 0]) and not session.step([0, 0]), "one confirmation frees one tick")

static func _credit(config: Dictionary, check: Callable) -> void:
	var game = _setup(config)
	var gus: Dictionary = game.state.fighters[1]
	gus.last_hit = 0
	gus.credit_until = 240
	game.state.board.arrow = -1
	for tick in range(30):
		game.step_local([0, Move.SPECIAL if tick == 0 else 0])
	check.call(gus.damage == 15 and gus.last_hit == 0 and gus.credit_until == 240, "prop preserves earlier opponent credit and expiry")
	gus.action = "idle"
	gus.x = -300
	gus.y = 1
	gus.vy = -2
	game.step_local([0, 0])
	check.call(gus.grounded and gus.last_hit == -1, "safe landing clears credit")

static func _input_edges(config: Dictionary, check: Callable) -> void:
	var centered := config.duplicate(true)
	centered.arena.spawn_x = [0, 265]
	var game := Session.new(centered, 2)
	check.call(game.state.fighters[0].facing == 1, "center spawn faces right")
	check.call(Session.new(centered, 3).state.is_empty(), "spawn count bounds apply in release")
	check.call(not Session.new(config, 1).step([0]), "reject an invalid slot count")
	for invalid in [[0], [0, 0, 0], [0, 64], [-1, 0], [0, false]]:
		check.call(not game.step(invalid) and game.state.tick == 0, "invalid row leaves history intact")
	game.step([Move.JUMP, 0])
	game.step([Move.JUMP | Move.RECOVER, 0])
	var fighter: Dictionary = game.state.fighters[0]
	check.call(fighter.action == "recover" and fighter.jumps == 1, "recovery preserves simultaneous air jump")
	check.call(not game.correct(2, 0, 64), "reject unknown correction bits")

static func _setup(config: Dictionary, slots := 2):
	var game := Session.new(config, slots)
	game.state.fighters[0].x = 130
	game.state.fighters[0].facing = -1
	game.state.fighters[1].x = -110
	game.state.fighters[1].facing = 1
	return game

static func _reversal(config: Dictionary, check: Callable) -> void:
	for start in [12, 22, 23, 24]:
		var game = _setup(config)
		for tick in range(1, 31):
			game.step_local([Move.SPECIAL if tick == start else 0, Move.SPECIAL if tick == 1 else 0])
		var reversed: bool = start < 23
		var launched := int(reversed)
		var fighters: Array = game.state.fighters
		check.call(game.state.board.arrow == (-1 if reversed else 1), "shove start %d arrow" % start)
		check.call(fighters[launched].damage == 15 and fighters[1 - launched].damage == 0, "one launch per slam")
		check.call(fighters[launched].last_hit == 1 - launched, "board attributes knockout")
		check.call(game.state.board.reset == 45, "slam starts 45 full ticks of reset")
		var events := []
		for i in range(45):
			events.append_array(game.step_local([0, 0]))
		check.call(game.state.board.reset == 0, "ready after 45 ticks")
		check.call(events.filter(func(e): return e.kind == "ready").size() == 1, "exactly one ready cue")

static func _riders(config: Dictionary, check: Callable) -> void:
	var game = _setup(config, 8)
	var lineup := [25, -100, 26, 180, 181, 100, -26, 0]
	for i in range(8):
		game.state.fighters[i].x = lineup[i]
	for tick in range(1, 31):
		game.step_local([0, Move.SPECIAL if tick == 1 else 0, 0, 0, 0, Move.JUMP if tick == 30 else 0, 0, 0])
	for i in range(8):
		check.call(game.state.fighters[i].damage == (15 if i in [2, 3] else 0), "rider boundaries %d" % i)
	var empty = _setup(config)
	empty.state.fighters[0].x = 0
	for tick in range(30):
		empty.step_local([0, Move.SPECIAL if tick == 0 else 0])
	check.call(empty.state.fighters[0].damage == 0 and empty.state.board.reset == 45, "empty end protects pivot")
	empty.step_local([Move.SPECIAL, 0])
	for tick in range(7):
		empty.step_local([0, 0])
	check.call(empty.state.board.arrow == 1, "shove cannot flip a resetting board")

static func _play(config: Dictionary, check: Callable) -> void:
	var game := Session.new(config, 2)
	for tick in range(17):
		game.step_local([Move.RIGHT, Move.LEFT])
	for tick in range(6):
		game.step_local([Move.JAB if tick == 0 else 0, 0])
	check.call(game.state.fighters[1].damage == 3, "jab contacts once over two active ticks")
	game.step([Move.JUMP, 0])
	var air := Session.new(config, 2)
	air.step([Move.JUMP, 0])
	air.step([Move.JUMP, 0])
	air.step([Move.JUMP, 0])
	check.call(air.state.fighters[0].jumps == 0 and air.state.fighters[0].vy == 29, "one air jump")
	air.step([Move.RECOVER, 0])
	check.call(air.state.fighters[0].recovered and air.state.fighters[0].vy == 38, "recovery lifts")
	var fall := Session.new(config, 2)
	for stock in range(3):
		while fall.state.winner == -1 and fall.state.fighters[0].stocks == 3 - stock and fall.state.tick < 400:
			fall.step_local([Move.LEFT, 0])
		check.call(fall.state.fighters[0].stocks == 2 - stock, "fall costs exactly one life")
	check.call(fall.state.winner == 1, "last survivor wins")
	var tie := Session.new(config, 2)
	for f in tie.state.fighters:
		f.stocks = 1
		f.y = -626
	tie.step([0, 0])
	check.call(tie.state.winner == -2, "simultaneous final falls draw")

static func _rollback(config: Dictionary, check: Callable) -> void:
	for depth in range(4, 8):
		var clean = _setup(config, 8)
		var late = _setup(config, 8)
		for session in [clean, late]:
			session.state.fighters[7].x = -175
			session.state.fighters[1].damage = 100
			session.state.fighters[1].stocks = 1
		var expected := []
		var confirmed := []
		for tick in range(1, 30 + depth):
			var row := [Move.SPECIAL if tick == 22 else 0, Move.SPECIAL if tick == 1 else 0, 0, 0, 0, 0, 0, 0]
			if tick < 30:
				expected.append_array(clean.step_local(row))
				confirmed.append_array(late.step_local(row))
				continue
			clean.step(row)
			# The extra rider escapes the predicted launch, then takes it on replay.
			row[7] = Move.JUMP if tick == 30 else 0
			late.step(row)
		check.call(clean.fingerprint() != late.fingerprint(), "late prediction diverges")
		check.call(late.state.fighters[7].damage == 0 and clean.state.fighters[7].damage == 15, "late jump changes riders")
		check.call(late.correct(30, 7, 0), "restore %d ticks" % depth)
		check.call(clean.fingerprint() == late.fingerprint(), "corrected hash matches")
		expected.append_array(clean.confirm_through(clean.state.tick))
		confirmed.append_array(late.confirm_through(late.state.tick))
		for tick in range(45):
			var none := [0, 0, 0, 0, 0, 0, 0, 0]
			expected.append_array(clean.step_local(none))
			confirmed.append_array(late.step_local(none))
		check.call(confirmed == expected, "same confirmed effects")
		if depth == 7:
			var digest := JSON.stringify([clean.fingerprint(), confirmed], "", true).sha256_text()
			print("Eight-slot reversal replay ", digest)
			check.call(digest == "83e45a1edf724a8ae58086dc568119d173fe3a7590e8f006ee6fd5a08bcb338d", "golden state and event digest")
		check.call(confirmed.filter(func(e): return e.kind == "out" and e.credit == 0).size() == 1, "reversed KO credited once")
		check.call(late.confirm_through(late.state.tick).is_empty(), "no duplicate effects")
		check.call(not late.correct(late.state.tick, 0, Move.JUMP), "cannot rewrite confirmed input")
