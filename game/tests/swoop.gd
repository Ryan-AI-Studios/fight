extends RefCounted

const Swoop = preload("res://simulation/swoop.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Action = Swoop.Action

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
	test_attacks(check, data)
	test_escape(check, data)
	test_specials(check, data)
	test_enhancements(check, data)
	test_ultimate(check, data)
	test_balance(check, data)
	test_trails(check, data)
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

static func test_attacks(check: Callable, data: Dictionary) -> void:
	var wing := Swoop.leading_edge(0b110, 0b1100, data)
	check.call(wing.hits == 0b110 and wing.strong_launch == 0b100, "only confirmed tip hits launch harder")
	for jumps in range(4):
		for ticks in [0, 75, 120]:
			var flight := {"jumps": jumps, "glide_ticks": ticks, "bank_ready": false}
			var dive := Swoop.begin_plummet(flight)
			var air := Swoop.plummet(dive, data, 0, false)
			check.call(air.state.phase == Swoop.Dive.DIVING and air.state.active_ticks == 1, "open air never embeds Swoop")
			var hit := Swoop.plummet(dive, data, 0xfe, true)
			check.call(hit.meteor == 0xfe and hit.diagonal_down == 0 and hit.state.phase == Swoop.Dive.DONE
					and hit.state.flight == flight, "resolve seven opponents once without refreshing flight")
			var repeated := Swoop.plummet(hit.state, data, 0xfe, true)
			check.call(repeated.meteor == 0 and repeated.diagonal_down == 0, "a resolved dive cannot hit again")
			var miss := Swoop.plummet(dive, data, 0, true)
			var state: Dictionary = miss.state
			check.call(state.phase == Swoop.Dive.EMBEDDED and state.flight == flight, "floor miss embeds beak")
			for tick in range(int(data.embedded_ticks)):
				state = Swoop.plummet(state, data, 0, true).state
			check.call(state.phase == Swoop.Dive.DONE and state.flight == flight, "pulling free grants no flight")
	var spent := Swoop.begin_plummet({"jumps": 0, "glide_ticks": 0, "bank_ready": false})
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_dive(spent, data, 1, first, false)
		var clean := replay_dive(spent, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_dive(corrected.back().state, data, first, first, true))
		check.call(predicted.back().state.phase == Swoop.Dive.EMBEDDED and corrected == clean
				and corrected[first - 1].meteor == (2 if first <= 4 else 0)
				and corrected[first - 1].diagonal_down == (0 if first <= 4 else 2)
				and corrected.back().state.phase == Swoop.Dive.DONE
				and corrected.back().state.flight == spent.flight,
				"late dive hit replaces a floor miss at depth %d" % depth)

static func replay_dive(initial: Dictionary, data: Dictionary, first: int, impact: int, hit: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var hits := 2 if hit and tick == impact else 0
		var result := Swoop.plummet(state, data, hits, tick >= impact)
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

static func test_specials(check: Callable, data: Dictionary) -> void:
	var fresh := Swoop.initial(data)
	var gust := Swoop.gust(Swoop.begin_gust(data, false, 0), 0b1110, 0b10101)
	check.call(gust.hits == 0b1110 and gust.extra_push == 0b100, "only airborne hits get extra wind push")
	for facing in [-1, 1]:
		for tilt in [-1, 0, 1]:
			var run := Swoop.ribbon_run(fresh, data, true, facing, tilt)
			check.call(run.accepted and run.travel_x == facing * 300 and run.tilt == tilt
					and run.state.jumps == 3 and not run.state.ribbon_ready, "three-width ribbon travel")
			var again := Swoop.ribbon_run(run.state, data, true, facing, tilt)
			check.call(not again.accepted and again.travel_x == 0, "one airborne Ribbon Run")
	check.call(Swoop.ribbon_run(fresh, data, false, 1, 0).state == fresh, "ground use preserves air use")
	var run := Swoop.ribbon_run(fresh, data, true, 1, 0)
	var first := Swoop.updraft(run.state, {}, data, 0, 10, Vector2i.ZERO)
	var denied := Swoop.updraft(first.state, first.currents, data, 0, 11, Vector2i.ONE)
	check.call(first.accepted and not denied.accepted and denied.currents == first.currents,
			"updraft spends recovery once")
	var end := 10 + int(data.updraft_ticks)
	for tick in [9, 10, end - 1, end]:
		var riders := Swoop.updraft_riders(first.currents, {0: 0xff}, tick)
		check.call(riders == (0xff if tick >= 10 and tick < end else 0), "shared current tick %d" % tick)
	var second := Swoop.updraft(fresh, first.currents, data, 7, 12, Vector2i.LEFT)
	var ledge := Swoop.step(first.state, data, Action.CATCH_LEDGE, false, false)
	check.call(ledge.state.recovery_ready and not ledge.state.ribbon_ready, "ledge restores only Updraft")
	var moved := Swoop.updraft(ledge.state, second.currents, data, 0, 13, Vector2i.RIGHT)
	check.call(moved.currents.size() == 2 and moved.currents[0].origin == Vector2i.RIGHT
			and moved.currents[7] == second.currents[7] and first.currents[0].origin == Vector2i.ZERO,
			"replacement only moves owner's current and preserves snapshots")
	check.call(Swoop.updraft_riders(moved.currents, {0: 6, 7: 12}, 14) == 14,
			"overlapping currents give each rider one lift")
	check.call(Swoop.step(moved.state, data, Action.LAND, false, false).state == fresh,
			"landing restores Ribbon Run and Updraft")
	for depth in range(4, 8):
		var change := 21 - depth
		var predicted := replay_wind(second.currents, ledge.state, data, 13, -1)
		var clean := replay_wind(second.currents, ledge.state, data, 13, change)
		var corrected := predicted.slice(0, change - 13)
		var saved: Dictionary = corrected.back()
		corrected.append_array(replay_wind(saved.currents, saved.flight, data, change, change))
		check.call(corrected == clean and predicted.back().riders == 10 and corrected.back().riders == 12
				and corrected.back().currents[7] == second.currents[7] and not corrected.back().flight.recovery_ready,
				"late replacement only moves one current at depth %d" % depth)
	var duration := int(data.air_brake_ticks)
	var stop := Swoop.begin_brake(fresh, data, true, false, 0)
	for elapsed in range(duration + 2):
		var brake := Swoop.brake_tick(stop, Vector2i(50, -15), false)
		stop = brake.move
		check.call(not brake.invincible and (brake.velocity == Vector2i.ZERO) == (elapsed < duration)
				and brake.kick == (elapsed == duration), "vulnerable stop and single kick tick %d" % elapsed)

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	var unit := Meter.SEGMENT
	var fresh := Swoop.initial(data)
	for amount in [unit - 1, unit, unit + 7]:
		var moves := [Swoop.begin_gust(data, true, amount),
				Swoop.ribbon_run(fresh, data, true, 1, 0, true, amount),
				Swoop.updraft(fresh, {}, data, 2, 10, Vector2i.ZERO, true, amount),
				Swoop.begin_brake(fresh, data, true, true, amount)]
		for move in moves:
			check.call(move.enhanced == (amount >= unit) and move.meter == (amount - unit if amount >= unit else amount),
					"one segment or exact base fallback")
	var gust := Swoop.begin_gust(data, true, unit)
	var normal := Swoop.begin_gust(data, false, unit)
	check.call(gust.push_percent == 125 and gust.reach_width_percent == 280 and normal.meter == unit
			and gust.damage == 5 and gust.damage == normal.damage, "Standing Gust increases reach and push only")
	var run := Swoop.ribbon_run(fresh, data, true, -1, 1, true, unit)
	var same := Swoop.adjust_ribbon(run, 1)
	var change := Swoop.adjust_ribbon(same, -1)
	check.call(same.can_adjust and change.tilt == -1 and change.travel_x == -400
			and not change.can_adjust and Swoop.adjust_ribbon(change, 0) == change, "one adjustment per run")
	var repeat_run := Swoop.ribbon_run(run.state, data, true, 1, 0, true, unit)
	check.call(not repeat_run.accepted and repeat_run.meter == unit, "upgrade cannot buy a second run")
	var wind := Swoop.updraft(fresh, {}, data, 1, 10, Vector2i.ZERO, true, unit)
	var current: Dictionary = wind.currents[1]
	check.call(current.height_percent == 130 and current.width_percent == 140
			and Swoop.updraft_riders(wind.currents, {1: 255}, 159) == 255
			and Swoop.updraft_riders(wind.currents, {1: 255}, 160) == 0, "Second Wind shared for 150 ticks")
	var denied := Swoop.updraft(wind.state, wind.currents, data, 1, 11, Vector2i.ONE, true, unit)
	check.call(not denied.accepted and denied.meter == unit and denied.currents == wind.currents,
			"no charge for spent recovery")
	var depleted := fresh.duplicate()
	depleted.jumps = 0
	depleted.glide_ticks = 0
	depleted.bank_ready = false
	for enhanced in [false, true]:
		var stop := Swoop.begin_brake(depleted, data, true, enhanced, unit)
		var ledge := Swoop.step(stop.state, data, Action.CATCH_LEDGE, false, false)
		for next in [true, false]:
			var attempt := Swoop.begin_brake(ledge.state, data, true, next, unit)
			check.call(not attempt.accepted and attempt.meter == unit and not attempt.active
					and attempt.state.jumps == 0 and attempt.state.glide_ticks == 0
					and not attempt.state.bank_ready, "brakes share one use through ledge catches")
		var land := Swoop.step(ledge.state, data, Action.LAND, false, false)
		check.call(Swoop.begin_brake(land.state, data, true, not enhanced, unit).accepted, "landing restores brake")
	var emergency := Swoop.begin_brake(depleted, data, true, true, unit)
	var full := replay_brake(emergency, 1, -1)
	for tick in range(1, 27):
		var event: Dictionary = full[tick - 1]
		check.call(not event.invincible and (event.velocity == Vector2i.ZERO) == (tick <= 24)
				and event.strong == (tick == 25) and event.kick == event.strong
				and event.move.meter == 0, "Emergency Stop tick %d" % tick)
	for depth in range(4, 8):
		var first := 27 - depth
		var corrected := full.slice(0, first - 1)
		corrected.append_array(replay_brake(corrected.back().move, first, first))
		check.call(corrected == replay_brake(emergency, 1, first) and corrected[first - 1].strong
				and not corrected[24].kick, "late release replaces automatic kick at depth %d" % depth)

static func replay_brake(initial: Dictionary, first: int, release: int) -> Array:
	var move := initial
	var history := []
	for tick in range(first, 27):
		var result := Swoop.brake_tick(move, Vector2i(90, -10), tick != release)
		history.append(result)
		move = result.move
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

static func test_trails(check: Callable, data: Dictionary) -> void:
	var spiral := 120 + int(data.playtest.spiral_delay_ticks)
	var history := 0
	var totals := [0, 0, 0, 0, 0, 0, 0, 0]
	for tick in range(spiral + 2):
		# Rival 1 stays in. Rival 2 enters each trail on its final tick.
		# Rival 3 arrives one tick late. Rival 4 catches only the spiral.
		var contacts := 2
		if tick in [79, 109, 139]:
			contacts |= 4
		if tick in [80, 110, 140]:
			contacts |= 8
		if tick == spiral:
			contacts |= 16
		var event := Swoop.perfect_ten_tick(history, tick, contacts, data)
		history = event.history
		var expected := 2 if tick in [60, 90, 120] else 0
		if tick in [79, 109, 139]:
			expected = 4
		if tick == spiral:
			expected = 18
		check.call(event.hits == expected and event.launch_up == (18 if tick == spiral else 0),
				"hoop and spiral contacts on tick %d" % tick)
		for slot in range(8):
			if event.hits & (1 << slot):
				totals[slot] += event.damage_per_hit
	check.call(totals == [0, 30, 12, 0, 18, 0, 0, 0], "three trails and one spiral cap out at 30")
	for depth in range(4, 8):
		var first := 83 - depth
		var predicted := replay_trail(0, data, 60, -1)
		var clean := replay_trail(0, data, 60, first)
		var corrected := predicted.slice(0, first - 60)
		corrected.append_array(replay_trail(corrected.back().history, data, first, first))
		check.call(corrected == clean and predicted.back().history == 0 and corrected.back().history == 2,
				"late trail contact before expiry at depth %d" % depth)

static func replay_trail(history: int, data: Dictionary, first: int, enter: int) -> Array:
	var events := []
	for tick in range(first, 83):
		var mask := 2 if enter >= 0 and tick >= enter else 0
		var event := Swoop.perfect_ten_tick(history, tick, mask, data)
		history = event.history
		events.append(event)
	return events

static func test_ultimate(check: Callable, data: Dictionary) -> void:
	var history := 0
	for phase in range(-1, 5):
		var first := Swoop.perfect_ten(history, phase, 6, data)
		var later := Swoop.perfect_ten(first.history, phase, 0xfe, data)
		var active := phase >= 0 and phase <= 3
		check.call(first.hits == (6 if active else 0) and later.hits == (0xf8 if active else 0)
				and later.launch_up == (0xf8 if phase == 3 else 0), "separate trail and finale contacts %d" % phase)
		history = later.history

static func replay_wind(initial: Dictionary, flight: Dictionary, data: Dictionary, first: int, change: int) -> Array:
	var currents := initial
	var history := []
	for tick in range(first, 21):
		if tick == change:
			var cast := Swoop.updraft(flight, currents, data, 0, tick, Vector2i.RIGHT)
			currents = cast.currents
			flight = cast.state
		# Slot 1 stands in the old column, 2 in the new one, 3 in the other Swoop's.
		var overlaps := {0: 2 if currents[0].origin == Vector2i.ZERO else 4, 7: 8}
		history.append({"flight": flight, "currents": currents,
				"riders": Swoop.updraft_riders(currents, overlaps, tick)})
	return history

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
