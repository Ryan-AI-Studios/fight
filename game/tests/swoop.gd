extends RefCounted

const Swoop = preload("res://simulation/swoop.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Action = Swoop.Action

const Combat = preload("res://tests/fighters/swoop_combat.gd")

static func run(check: Callable) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/swoop.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var fresh := Swoop.initial(data)
	check.call(fresh.jumps == 3 and fresh.bank_ready and fresh.glide_ticks == 120, "Swoop starts fully rested")
	var state := fresh
	for height in [80, 60, 40, 0]:
		var flap := Swoop.step(state, data, Action.FLAP, true, true, 100, true)
		state = flap.state
		check.call(flap.flap_height_percent == height and not flap.gliding and state.bank_ready
				and state.glide_ticks == 120, "flap height relative to ground jump %d" % height)
	check.call(state.jumps == 0, "a fourth flap cannot spend a jump")
	var rising := Swoop.step(state, data, Action.FREE, false, true, 100, true)
	check.call(rising.state == state and not rising.gliding, "holding while rising spends nothing")
	for tick in range(1, 121):
		var glide := Swoop.step(state, data, Action.FREE, true, true)
		state = glide.state
		check.call(glide.gliding and not glide.invincible and glide.fall_speed_percent == 40
				and glide.steering_percent == 130 and state.glide_ticks == 120 - tick
				and state.jumps == 0, "glide after last flap, tick %d" % tick)
	var expired := Swoop.step(state, data, Action.FREE, true, true, 100, true)
	check.call(expired.state == state and not expired.gliding and expired.fall_speed_percent == 100
			and expired.steering_percent == 100 and expired.bank_lift_height_percent == 0,
			"normal descent resumes on tick 121 even with a bank left")
	var start := Swoop.step(fresh, data, Action.FREE, true, true, 0, true)
	check.call(start.state.bank_ready, "stationary bank request cannot create lift")
	for speed in [-125, 125]:
		var turn := Swoop.step(start.state, data, Action.FREE, true, true, speed, true)
		check.call(turn.speed_x == -signi(speed) * 100 and turn.bank_lift_height_percent == 25
				and not turn.state.bank_ready and not turn.invincible, "bank reverses at 80 percent")
		var attack := Swoop.step(turn.state, data, Action.ATTACK, true, true, turn.speed_x, true)
		check.call(attack.attack and not attack.gliding and attack.state == turn.state,
				"attack starts immediately without spending glide time")
		for action in [Action.BUSY, Action.CATCH_LEDGE, Action.FREE]:
			var pause := Swoop.step(attack.state, data, action, true, action != Action.FREE, 125, true)
			check.call(not pause.gliding and pause.state == attack.state, "pause preserves spent bank and time")
		var flap := Swoop.step(attack.state, data, Action.FLAP, false, true)
		var resumed := Swoop.step(flap.state, data, Action.FREE, true, true, turn.speed_x, true)
		check.call(resumed.gliding and resumed.state.glide_ticks == 117 and resumed.state.jumps == 2
				and resumed.speed_x == turn.speed_x and resumed.bank_lift_height_percent == 0,
				"flap and resumed glide share one bank and one timer")
		var ledge := Swoop.step(resumed.state, data, Action.CATCH_LEDGE, true, true)
		check.call(ledge.state == resumed.state, "ledge restores none of Swoop's flight resources")
		check.call(Swoop.step(ledge.state, data, Action.LAND, true, true).state == fresh, "landing restores all")
	check.call(fresh == Swoop.initial(data), "past flight snapshots stay intact")
	test_split_glide(check, data)
	test_controls(check, data)
	Combat.test_attacks(check, data)
	test_escape(check, data)
	Combat.test_specials(check, data)
	Combat.test_enhancements(check, data)
	Combat.test_ultimate(check, data)
	test_balance(check, data)
	Combat.test_trails(check, data)
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay(fresh, data, 1, first, false)
		var clean := replay(fresh, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay(corrected.back().state, data, first, first, true))
		check.call(corrected == clean and corrected[first - 1].attack and corrected.back().state.bank_ready
				and not predicted.back().state.bank_ready and corrected.back().state.glide_ticks == 111,
				"late attack cancels predicted turn and preserves glide tick at depth %d" % depth)

static func test_controls(check: Callable, data: Dictionary) -> void:
	var fresh := Swoop.controls(data)
	var takeoff := Swoop.control_tick(fresh, data, Action.BUSY, false, true, false, 100, 0)
	var ascent := Swoop.control_tick(takeoff.state, data, Action.FREE, false, true, false, 100, 0)
	var glide := Swoop.control_tick(ascent.state, data, Action.FREE, true, true, false, 100, 0)
	check.call(not ascent.gliding and glide.gliding and glide.state.flight.jumps == 3,
			"holding through takeoff glides on descent without a flap")
	var attack := Swoop.control_tick(glide.state, data, Action.ATTACK, true, true, false, 100, -90)
	var busy := Swoop.control_tick(attack.state, data, Action.BUSY, true, true, false, 100, -90)
	var resume := Swoop.control_tick(busy.state, data, Action.FREE, true, true, false, 100, -90)
	check.call(attack.attack and attack.speed_x == 100 and not busy.gliding and resume.gliding
			and resume.state.flight.glide_ticks == 118 and resume.state.flight.jumps == 3
			and resume.state.flight.bank_ready, "attack keeps momentum and held controls cannot retrigger")
	var state: Dictionary = resume.state
	for height in [80, 60, 40, 0]:
		var release := Swoop.control_tick(state, data, Action.FREE, true, false, false, 100, 0)
		var press := Swoop.control_tick(release.state, data, Action.FREE, true, true, false, 100, 0)
		check.call(press.flap_height_percent == height and press.gliding == (height == 0),
				"fresh jump spends one available flap, otherwise glides")
		state = press.state
	for direction in [-1, 1]:
		var only := Swoop.control_tick(fresh, data, Action.FREE, true, false, true, 100 * direction, 0)
		check.call(only.gliding and only.state.flight.jumps == 3, "dedicated glide preserves flaps")
		for ramp in [[25, 40, 79, 80], [25, 40, 60, 79, 80], [0, 79], [0, -100]]:
			state = only.state
			for amount in ramp:
				state = Swoop.control_tick(state, data, Action.FREE, true, false, true,
						100 * direction, -direction * int(amount)).state
			check.call(state.flight.bank_ready == (ramp != [25, 40, 79, 80]),
					"only sharp opposing flicks bank, direction %d, ramp %s" % [direction, ramp])
	check.call(fresh == Swoop.controls(data), "stick samples do not overwrite past snapshots")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_flick(fresh, data, 1, first, false)
		var clean := replay_flick(fresh, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_flick(corrected.back().state, data, first, first, true))
		check.call(clean == corrected and predicted.back().state.flight.bank_ready
				and not corrected.back().state.flight.bank_ready and corrected[first - 1].speed_x == -80,
				"late opposite flick restores stick history at depth %d" % depth)

static func replay_flick(initial: Dictionary, data: Dictionary, first: int, turn: int, sharp: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var stick := -80 if sharp and tick >= turn else 0
		var result := Swoop.control_tick(state, data, Action.FREE, true, false, true, 100, stick)
		history.append(result)
		state = result.state
	return history

static func test_escape(check: Callable, data: Dictionary) -> void:
	var held := Swoop.control_tick(Swoop.controls(data), data, Action.ATTACK, true, true, false, 80, 0)
	var same := Swoop.control_tick(held.state, data, Action.BUSY, true, true, false, 80, 0)
	var release := Swoop.control_tick(same.state, data, Action.BUSY, true, false, true, 80, 0)
	var press := Swoop.control_tick(release.state, data, Action.BUSY, true, true, false, 80, 0)
	check.call(not same.jump_pressed and not release.jump_pressed and press.jump_pressed,
			"held jump and Glide Only cannot trigger dive escape")
	for jumps in range(4):
		var flight := Swoop.initial(data)
		flight.jumps = jumps
		flight.glide_ticks = 19
		flight.bank_ready = false
		flight.ribbon_ready = false
		var dive := Swoop.begin_plummet(flight)
		var escape := Swoop.plummet(dive, data, 0, false, press.jump_pressed, false, -80)
		check.call(escape.cancelled == (jumps > 0) and escape.speed_x == -80
				and escape.flap_height_percent == [0, 40, 60, 80][jumps]
				and escape.state.flight.jumps == maxi(0, jumps - 1) and dive.flight.jumps == jumps
				and escape.state.flight.glide_ticks == 19 and not escape.state.flight.bank_ready
				and not escape.state.flight.ribbon_ready, "escape spends one flap with %d available" % jumps)
		var floor_miss := Swoop.plummet(escape.state, data, 0, true)
		check.call((floor_miss.state.phase == Swoop.Dive.EMBEDDED) == (jumps == 0),
				"only a successful escape avoids the floor")
		for kind in ["shield", "rival", "floor"]:
			var result := Swoop.plummet(dive, data, 2 if kind == "rival" else 0, kind == "floor",
					true, kind == "shield")
			var retry := Swoop.plummet(result.state, data, 0, false, true)
			check.call(not result.cancelled and not retry.cancelled and retry.state.flight == flight,
					"cannot cancel on or after %s contact" % kind)
	var start := Swoop.begin_plummet(Swoop.initial(data))
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_escape(start, data, 1, first, false)
		var clean := replay_escape(start, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_escape(corrected.back().state, data, first, first, true))
		check.call(corrected == clean and predicted.back().state.phase == Swoop.Dive.EMBEDDED
				and corrected[first - 1].cancelled and corrected.back().state.flight.jumps == 2,
				"late jump before impact cancels predicted miss at depth %d" % depth)

static func replay_escape(initial: Dictionary, data: Dictionary, first: int, press: int, jump: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var result := Swoop.plummet(state, data, 0, tick >= press + 1, tick == press and jump, false, 80)
		history.append(result)
		state = result.state
	return history

static func test_balance(check: Callable, data: Dictionary) -> void:
	var fresh := Swoop.initial(data)
	var state := Swoop.begin_plummet(fresh)
	for frame in range(1, 7):
		var contact := Swoop.plummet(state, data, 2, false)
		check.call(contact.damage == 14 and contact.meteor == (2 if frame <= 4 else 0)
				and contact.diagonal_down == (0 if frame <= 4 else 2), "beak active frame %d" % frame)
		state = Swoop.plummet(state, data, 0, false).state
	var wing := Swoop.leading_edge(6, 4, data)
	check.call(wing.damage == 11 and wing.strong_launch == 4 and wing.tip_knockback_percent == 125,
			"wingtip boosts knockback only")
	var base := Swoop.begin_gust(data, false, 0)
	var regular := Swoop.gust(base, 6, 4)
	var enhanced := Swoop.gust(Swoop.begin_gust(data, true, Meter.SEGMENT), 6, 4)
	check.call(base.reach_width_percent == 200 and regular.ground_push_bp == 10000 and regular.air_push_bp == 13500
			and enhanced.ground_push_bp == 12500 and enhanced.air_push_bp == 16875, "wind bonuses combine exactly")
	var dash := Swoop.running_start(false, data)
	var miss := Swoop.running_start(true, data)
	check.call(dash.launch_diagonally_up and dash.damage == 8 and dash.miss_ticks == 0
			and not miss.launch_diagonally_up and miss.damage == 0 and miss.miss_ticks == 20, "dash hit or miss")
	for tilt in [-1, 0, 1]:
		var ribbon := Swoop.ribbon_run(fresh, data, true, -1, tilt)
		check.call(ribbon.angle_degrees == 15 * tilt and ribbon.miss_ticks == 26 and ribbon.damage == 10,
				"ribbon angle, damage and miss penalty")
	for upgrade in [false, true]:
		var wind := Swoop.updraft(fresh, {}, data, 0, 0, Vector2i.ZERO, upgrade, Meter.SEGMENT)
		check.call(wind.damage == 0 and wind.rise_height_percent == (325 if upgrade else 250)
				and wind.currents[0].expiry == (150 if upgrade else 90), "wind lift and expiry")
		var brake := Swoop.begin_brake(fresh, data, true, upgrade, Meter.SEGMENT)
		var pause := 24 if upgrade else 8
		for elapsed in range(pause + 2):
			var event := Swoop.brake_tick(brake, Vector2i.ZERO, true)
			brake = event.move
			check.call(event.damage == ((13 if upgrade else 9) if elapsed == pause else 0),
					"brake damage only on kick tick %d" % elapsed)

static func test_split_glide(check: Callable, data: Dictionary) -> void:
	var state := Swoop.initial(data)
	for tick in range(45):
		state = Swoop.step(state, data, Action.FREE, true, true, 100, tick == 44).state
	for action in [Action.ATTACK, Action.BUSY, Action.FLAP, Action.CATCH_LEDGE]:
		state = Swoop.step(state, data, action, true, true).state
	check.call(state.glide_ticks == 75 and state.jumps == 2 and not state.bank_ready,
			"45-tick example preserves 75 ticks and two flaps after a ledge catch")
	for tick in range(75):
		state = Swoop.step(state, data, Action.FREE, true, true).state
		state = Swoop.step(state, data, Action.FREE, true, false).state
	check.call(state.glide_ticks == 0 and not Swoop.step(state, data, Action.FREE, true, true).gliding,
			"repeated releases cannot extend total glide time")

static func replay(initial: Dictionary, data: Dictionary, first: int, turn: int, attack: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var action := Action.ATTACK if attack and tick == turn else Action.FREE
		var result := Swoop.step(state, data, action, true, true, 100, tick == turn)
		history.append(result)
		state = result.state
	return history
