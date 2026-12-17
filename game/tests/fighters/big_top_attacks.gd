extends RefCounted

const BigTop = preload("res://simulation/big_top.gd")
const Meter = preload("res://simulation/showmanship.gd")

static func test_normals(check: Callable, data: Dictionary) -> void:
	var lift := BigTop.trunk_lift(6, 4, data)
	check.call(lift.launch_up == 2 and lift.blocked == 4, "shield stops the upward trunk strike")
	var swing := BigTop.trapeze(6, 12, data)
	check.call(lift.damage_per_hit == 10 and swing.damage_per_hit == 13 and swing.tip_knockback_percent == 125,
			"extra knockback leaves fingertip damage unchanged")
	check.call(swing.hits == 6 and swing.strong_horizontal == 4, "fingertip boost only on confirmed hits")
	var start := BigTop.begin_dismount()
	var falling := BigTop.dismount(start, data, 6, 2, false, 8, 16)
	check.call(falling.direct == 6 and falling.meteor == 2 and not falling.wave and not falling.salute,
			"only precise contact meteors and no shockwave in open air")
	var landing := BigTop.dismount(falling.state, data, 4, 4, true, 14, 0xf8)
	check.call(landing.wave == 0xf8 and not landing.direct and landing.salute and landing.floor_crack
			and landing.state.phase == BigTop.Dive.DONE, "both sides hit five new rivals after two direct hits")
	var repeated := BigTop.dismount(landing.state, data, 2, 2, true, 2, 4)
	check.call(falling.direct_damage == 16 and falling.wave_damage == 0 and landing.direct_damage == 0
			and landing.wave_damage == 7 and repeated.wave_damage == 0, "one damage source per rival on Dismount")
	check.call(not repeated.wave and not repeated.salute and not repeated.floor_crack, "one landing per dive")
	var miss := BigTop.dismount(start, data, 0, 0, true, 0, 0)
	check.call(miss.salute and miss.floor_crack and miss.state.remaining == 36, "miss still gets the salute")
	var state: Dictionary = miss.state
	for tick in range(1, 37):
		var frame := BigTop.dismount(state, data, 2, 2, true, 2, 4)
		state = frame.state
		check.call(not frame.invincible and not frame.direct and not frame.wave and state.remaining == 36 - tick
				and state.phase == (BigTop.Dive.DONE if tick == 36 else BigTop.Dive.RECOVERY),
				"vulnerable recovery tick %d" % tick)
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_dive(start, data, 1, first, false)
		var clean := replay_dive(start, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_dive(corrected.back().state, data, first, first, true))
		check.call(corrected == clean and corrected[first - 1].wave == 2
				and predicted.back().state.phase == BigTop.Dive.RECOVERY
				and corrected.back().state.phase == BigTop.Dive.DONE, "late wave contact at depth %d" % depth)

static func replay_dive(initial: Dictionary, data: Dictionary, first: int, landing: int, hit: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var result := BigTop.dismount(state, data, 0, 0, tick >= landing, 2 if hit else 0, 0)
		history.append(result)
		state = result.state
	return history

static func test_damage(check: Callable, data: Dictionary) -> void:
	var sequences := {"Trunk Show": [3, 3, 5], "Pachyderm Pirouette": [3, 3, 3],
			"Juggling Act": [3, 3, 3, 6], "Heavy Applause": [12], "Tiptoe": [5],
			"Headstand": [11], "Weight Limit": [11]}
	for name in sequences:
		var history := 0
		var total := 0
		for index in range(sequences[name].size()):
			var hit := BigTop.strike(name, index, history, 2, data)
			history = hit.history
			total += int(hit.damage_per_hit)
			check.call(hit.damage_per_hit == sequences[name][index] and hit.hits == 2, "strike %d of %s" % [index, name])
			var late := BigTop.strike(name, index, history, 6, data)
			check.call(late.hits == 4, "a second rival can enter the same strike")
		check.call(total == data.damage_percent[name] and not BigTop.strike(name, sequences[name].size(), history, 2, data).hits,
				"complete sequence for " + name)
	var charges := {"Round of Applause": [12, 21], "Full Swing": [16, 27],
			"Standing Tall": [14, 24], "Sumo Stomp": [11, 20]}
	for name in charges:
		var low := int(charges[name][0])
		var high := int(charges[name][1])
		for charge in [0, 50, 100]:
			var event := BigTop.charged_hit(name, charge, 0, 0, 0xfe, 0, data)
			check.call(event.hits == 0xfe and event.damage_hundredths == low * 100 + (high - low) * charge,
					"charge %d for %s" % [charge, name])
	var first := BigTop.charged_hit("Sumo Stomp", 100, 0, 0, 6, 4, data)
	var second := BigTop.charged_hit("Sumo Stomp", 100, 1, first.history, 14, 4, data)
	var third := BigTop.charged_hit("Sumo Stomp", 100, 2, second.history, 14, 0, data)
	var extra := BigTop.charged_hit("Sumo Stomp", 100, 3, third.history, 0xfe, 0, data)
	check.call(first.hits == 2 and second.hits == 8 and third.hits == 4 and not extra.hits,
			"one hit per opponent over three tremors with two jumps")
	for enhanced in [false, true]:
		var move := BigTop.special(9, data, enhanced, Meter.SEGMENT)
		var amounts := [1000, 1150, 1300, 1450, 1450] if enhanced else [800, 920, 1040, 1160, 1160]
		var balls: Dictionary = BigTop.ball_tick({}, 0, 1, -1, false, data, move).state
		check.call(move.damage_hundredths == amounts[0], "opening ball damage")
		for amount in amounts:
			check.call(balls[0].damage_hundredths == amount, "precise rally damage %d" % amount)
			balls = BigTop.ball_tick(balls, 0, 0, 1 - int(balls[0].credit), false, data).state
		check.call(balls.is_empty(), "fifth return removes all damage")
	for depth in range(4, 8):
		var tick := 11 - depth
		var predicted := replay_stomp({}, data, 1, tick, false)
		var corrected := predicted.slice(0, tick - 1)
		corrected.append_array(replay_stomp(corrected.back(), data, tick, tick, true))
		check.call(corrected == replay_stomp({}, data, 1, tick, true)
				and predicted[tick - 1].damage == 1550 and corrected[tick - 1].damage == 0
				and corrected.back().damage == 1550, "corrected jump defers one stomp hit at depth %d" % depth)

static func replay_stomp(initial: Dictionary, data: Dictionary, first: int, start: int, jump: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var airborne := 2 if jump and tick < start + 2 else 0
		var wave := BigTop.charged_hit("Sumo Stomp", 50, tick - start, state.get("hits", 0), 2, airborne, data)
		state = {"hits": wave.history, "damage": state.get("damage", 0) + wave.damage_hundredths}
		history.append(state)
	return history

static func hanger(slot: int, since: int, lip: int = 0, overlaps: bool = true, protected_now: bool = false) -> Dictionary:
	return {"slot": slot, "since": since, "lip": lip, "overlaps": overlaps, "protected_now": protected_now}

static func test_clip(check: Callable, data: Dictionary) -> void:
	var input = BigTop.GrabInput
	check.call(BigTop.grab_input(true, false, true, 0) == input.TRUNK_CALL, "down LB at first lip")
	check.call(BigTop.grab_input(true, true, true, 0) == input.DOWN_THROW, "carry beats clip at lip")
	check.call(BigTop.grab_input(false, false, true, 0) == input.CATCH
			and BigTop.grab_input(true, false, true, -1) == input.CATCH
			and BigTop.grab_input(true, false, false, 0) == input.CATCH, "regular grabs never gain a clip")
	var start := BigTop.begin_clip(0)
	var crowd := [hanger(2, 20), hanger(1, 0, 1), hanger(4, 1, 0, true, true), hanger(6, 3, 0, false),
			hanger(7, 8), hanger(5, 9), hanger(3, 10)]
	var warning := BigTop.clip_tick(start, data, false, 0, crowd)
	check.call(warning.state == start and not warning.toss_up, "warning cannot toss early")
	var hit := BigTop.clip_tick(start, data, true, 0, crowd)
	check.call(hit.damage == 6 and warning.damage == 0, "only successful ledge clip deals six damage")
	check.call(hit.target == 7 and hit.toss_up and not hit.carrying and not BigTop.clip_tick(hit.state, data, true, 0, crowd).toss_up,
			"short upward toss occurs once without a carry")
	crowd.reverse()
	check.call(BigTop.longest_hang(0, crowd) == 7 and crowd.size() == 7, "pose order cannot change longest eligible hang")
	check.call(BigTop.longest_hang(0, [hanger(7, 10), hanger(0, 10)]) == 0, "simultaneous hangs use lower slot")
	check.call(BigTop.longest_hang(0, [hanger(7, 21), hanger(5, 9)]) == 5, "regrab restarts continuous hang")
	for miss in [BigTop.clip_tick(start, data, true, 0, [hanger(1, 0, 1)]),
			BigTop.clip_tick(start, data, true, -1, crowd),
			BigTop.clip_tick(start, data, true, 0, [hanger(1, 0, 0, false)]),
			BigTop.clip_tick(start, data, true, 0, [hanger(1, 0, 0, true, true)])]:
		check.call(not miss.toss_up and miss.state.remaining == 36, "other lip, lost lip, no contact or protection")
	var state: Dictionary = BigTop.clip_tick(start, data, true, 0, []).state
	for tick in range(37):
		var recovery := BigTop.clip_tick(state, data, true, 0, crowd)
		check.call(recovery.exposed == (tick < 36) and not recovery.toss_up,
				"empty ledge miss cannot recatch on recovery tick %d" % tick)
		state = recovery.state
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_clip(start, data, 1, first, false)
		var clean := replay_clip(start, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_clip(corrected.back().state, data, first, first, true))
		check.call(corrected == clean and predicted[first - 1].toss_up
				and corrected.back().state.remaining == 37 - depth, "late ledge drop at depth %d" % depth)

static func replay_clip(initial: Dictionary, data: Dictionary, first: int, sweep: int, drop: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var rivals := [] if drop and tick >= sweep else [hanger(1, 0)]
		var result := BigTop.clip_tick(state, data, tick == sweep, 0, rivals)
		history.append(result)
		state = result.state
	return history
