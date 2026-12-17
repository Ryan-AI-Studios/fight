extends RefCounted

const Swoop = preload("res://simulation/swoop.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Action = Swoop.Action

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
