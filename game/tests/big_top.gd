extends RefCounted

const BigTop = preload("res://simulation/big_top.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Board = preload("res://simulation/springboard.gd")
const Release = BigTop.Release
const Direction = BigTop.Direction
const FLOOR := Vector2i(-900, 900)
# A fixture for the shared opening defense, not a cast-wide timing decision.
const OPENING := 6

static func run(check: Callable) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/big-top.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	test_balance(check, data)
	test_rescues(check, data)
	check.call(data.air_jumps == 1 and BigTop.in_reach(200, 100, 0, 0, data)
			and not BigTop.in_reach(201, 100, 0, 0, data)
			and not BigTop.in_reach(-1, 100, 0, 0, data), "one air jump and double forward reach")
	for action in BigTop.Action.values():
		check.call(BigTop.allowed_while_carrying(action) == (action in [BigTop.Action.WALK, BigTop.Action.THROW]),
				"carry action %d" % action)
	var fresh := BigTop.caught(0, 1, 0, OPENING, data)
	for sign_x in [-1, 1]:
		var x := 0
		var state := fresh
		for tick in range(20):
			var event := BigTop.carry(state, data, tick, x, FLOOR, {"walk": sign_x * 3})
			state = event.state
			x = event.x
		check.call(x == 27 * sign_x, "45 percent of ordinary walk in either direction")
		var edge := BigTop.carry(state, data, 20, sign_x * 890, FLOOR, {"walk": sign_x * 100})
		check.call(edge.x == sign_x * 900 and not edge.invincible, "stop at ledge without invincibility")
	var held := fresh
	for tick in range(150):
		var event := BigTop.carry(held, data, tick, 0, FLOOR, {})
		held = event.state
		check.call(event.carrying == (tick < 149) and event.direction == Direction.NONE
				and event.release == (Release.NONE if tick < 149 else Release.TIMEOUT),
				"no forced throw on timeout, tick %d" % tick)
	var timed_out := BigTop.carry(held, data, 150, 0, FLOOR, {"throw": Direction.FORWARD})
	check.call(timed_out.release == Release.NONE and not timed_out.carrying, "no throw after release")
	for direction in [Direction.FORWARD, Direction.BACK, Direction.UP, Direction.DOWN]:
		var queued := fresh
		for tick in range(OPENING):
			var input := {"throw": direction} if tick == 0 else {}
			var attempt := BigTop.carry(queued, data, tick, 0, FLOOR, input)
			check.call(attempt.carrying and attempt.release == Release.NONE, "immediate throw waits for grab break")
			if tick == OPENING - 1:
				var escape := BigTop.carry(queued, data, tick, 0, FLOOR, {"grab_break": true})
				check.call(escape.release == Release.BREAK and escape.direction == Direction.NONE,
						"final opening frame still allows escape")
			queued = attempt.state
		var throw_event := BigTop.carry(queued, data, OPENING, 0, FLOOR, {})
		check.call(throw_event.release == Release.THROW and throw_event.direction == direction, "queued direction")
		check.call(throw_event.throw_name == ["Cheap Seats", "Wrong Exit", "Juggling Act", "Floor Routine"][direction - 1],
				"direction resolves to the approved throw")
		check.call(throw_event.damage_sequence == [[15], [14], [3, 3, 3, 6], [9]][direction - 1],
				"throw sequence separates juggle hits from finisher")
		var interrupted := BigTop.carry(queued, data, OPENING, 0, FLOOR, {"strikes": [800]})
		check.call(interrupted.release == Release.INTERRUPTED and interrupted.direction == Direction.NONE,
				"a strong strike frees captive before throw")
		if direction == Direction.FORWARD:
			test_contacts(check, throw_event, interrupted)
	test_escape(check, data)
	test_controls(check, data)
	test_normals(check, data)
	test_damage(check, data)
	test_specials(check, data)
	test_enhancements(check, data)
	test_clip(check, data)
	test_ultimate(check, data)
	check.call(fresh.elapsed == 0 and fresh.queued == Direction.NONE, "past catch stays unchanged")
	for depth in range(4, 8):
		var first := 21 - depth
		var predicted := replay(fresh, data, 1, -1)
		var clean := replay(fresh, data, 1, first)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay(corrected.back().state, data, first, first))
		check.call(corrected == clean and predicted.back().release == Release.THROW
				and corrected.back().state.released == Release.INTERRUPTED,
				"late rescue cancels predicted throw at depth %d" % depth)

static func test_balance(check: Callable, data: Dictionary) -> void:
	var stats: Dictionary = data.relative_to_granite_gus_percent
	check.call(stats.weight == 97 and stats.run_speed == 95 and stats.acceleration == 90
			and stats.air_steering == 85 and stats.jump_height == 105, "physical attributes relative to Gus")
	for frame in range(1, 44):
		var expected := BigTop.GrabPhase.STARTUP
		if frame >= 43:
			expected = BigTop.GrabPhase.DONE
		elif frame >= 16:
			expected = BigTop.GrabPhase.RECOVERY
		elif frame >= 12:
			expected = BigTop.GrabPhase.ACTIVE
		check.call(BigTop.grab_phase(frame, data) == expected, "ordinary trunk grab frame %d" % frame)
		check.call(BigTop.grab_connects(frame, 200, 100, 50, 50, true, data) == (frame in range(12, 16))
				and not BigTop.grab_connects(frame, 201, 100, 50, 50, true, data)
				and not BigTop.grab_connects(frame, 200, 100, 50, 51, true, data)
				and not BigTop.grab_connects(frame, 200, 100, 50, 50, false, data),
				"timing, reach, regrab lock and protection on frame %d" % frame)
	var jet := BigTop.special(11, data, true, Meter.SEGMENT - 1)
	var flight := BigTop.special(11, data, true, Meter.SEGMENT)
	check.call(jet.rise == 400 and jet.max_drift == 100, "ordinary recovery limits in Ruckus units")
	check.call(flight.rise == 540 and flight.max_drift == 200, "enhanced recovery limits in Ruckus units")

static func test_rescues(check: Callable, data: Dictionary) -> void:
	var fresh := BigTop.caught(0, 1, 0, OPENING, data)
	for damage in [799, 800, 801]:
		var impact := BigTop.carry(fresh, data, 10, 0, FLOOR, {"strikes": [damage]})
		check.call(impact.carrying == (damage < 800), "single rescue threshold %d" % damage)
	var first := BigTop.carry(fresh, data, 10, 0, FLOOR, {"strikes": [400, 400]})
	check.call(first.carrying and fresh.rescue_hits.is_empty(), "two simultaneous fours count as separate strikes")
	var partial := BigTop.carry(first.state, data, 11, 0, FLOOR, {"strikes": [399]})
	check.call(partial.carrying and first.state.rescue_hits.size() == 1, "11.99 damage leaves carry intact")
	var exact := BigTop.carry(partial.state, data, 12, 0, FLOOR, {"strikes": [1]})
	check.call(exact.release == Release.INTERRUPTED and exact.state.blocked_until == 42,
			"exact 12 damage frees captive with regrab delay")
	var together := BigTop.carry(fresh, data, 10, 0, FLOOR, {"strikes": [600, 600]})
	check.call(together.release == Release.INTERRUPTED, "simultaneous strikes can reach combined threshold")
	var state: Dictionary = first.state
	for tick in range(11, 39):
		state = BigTop.carry(state, data, tick, 0, FLOOR, {}).state
	var last := BigTop.carry(state, data, 39, 0, FLOOR, {"strikes": [400], "throw": Direction.UP})
	check.call(last.release == Release.INTERRUPTED and last.direction == Direction.NONE,
			"last tick inside the window preempts a throw")
	var newer := BigTop.carry(state, data, 39, 0, FLOOR, {"strikes": [300]})
	var outside := BigTop.carry(newer.state, data, 40, 0, FLOOR, {"strikes": [400]})
	check.call(outside.carrying and outside.state.rescue_hits.size() == 2, "only the oldest strikes expire")
	var later := BigTop.carry(outside.state, data, 41, 0, FLOOR, {"strikes": [500]})
	check.call(later.release == Release.INTERRUPTED, "rolling window preserves recent strikes")
	var caught_again := BigTop.caught(0, 1, 0, OPENING, data)
	check.call(BigTop.carry(caught_again, data, 42, 0, FLOOR, {"strikes": [700]}).carrying,
			"new catch starts with no rescue damage")

static func test_controls(check: Callable, data: Dictionary) -> void:
	for facing in [-1, 1]:
		var fresh := BigTop.caught(0, 1, 0, OPENING, data, facing)
		var back := Vector2i(-facing, 0)
		var turn := BigTop.control_tick(fresh, data, 0, 0, FLOOR, back, 100, true, Vector2i.ZERO, {})
		check.call(turn.x == -45 * facing and turn.state.facing == -facing
				and turn.state.queued == Direction.NONE, "holding initial LB walks and turns")
		var reset := BigTop.control_tick(turn.state, data, 1, turn.x, FLOOR, Vector2i.ZERO, 100, false, Vector2i.ZERO, {})
		for aim in [back, -back, Vector2i(0, 1), Vector2i(0, -1)]:
			var expected := Direction.FORWARD if aim == back else Direction.BACK
			if aim.y != 0:
				expected = Direction.UP if aim.y > 0 else Direction.DOWN
			var second := BigTop.control_tick(reset.state, data, 2, reset.x, FLOOR, aim, 100, true, Vector2i.ZERO, {})
			var flick := BigTop.control_tick(reset.state, data, 2, reset.x, FLOOR, -back, 100, false, aim, {})
			check.call(second.state.queued == expected and flick.state.queued == expected and second.x == reset.x
					and flick.x == reset.x and second.state.facing == -facing, "both throw bindings use facing before input")
			var released := flick
			for tick in range(3, OPENING + 1):
				released = BigTop.control_tick(released.state, data, tick, released.x, FLOOR,
						-back, 100, false, Vector2i.ZERO, {})
			check.call(released.direction == expected and released.release == Release.THROW
					and released.state.facing == -facing, "queued throw keeps intended side after opening window")
		var broken := BigTop.control_tick(fresh, data, 0, 0, FLOOR, back, 100, true, back, {"grab_break": true})
		check.call(broken.release == Release.BREAK and broken.direction == Direction.NONE,
				"right stick cannot skip the initial grab break")
		var ready := fresh
		for tick in range(OPENING):
			ready = BigTop.control_tick(ready, data, tick, 0, FLOOR, Vector2i.ZERO, 0, false, Vector2i.ZERO, {}).state
		var immediate := BigTop.control_tick(ready, data, OPENING, 0, FLOOR, back, 100, true, -back, {})
		check.call(immediate.direction == Direction.FORWARD and immediate.release == Release.THROW,
				"flick wins simultaneous commands after break window")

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

static func test_specials(check: Callable, data: Dictionary) -> void:
	var balls := {}
	for owner in range(8):
		balls = BigTop.ball_tick(balls, owner, 1, -1, false, data).state
	var returned: Dictionary = BigTop.ball_tick(balls, 0, 0, 7, false, data).state
	check.call(balls.size() == 8 and balls[0].direction == 1 and returned[0].direction == -1
			and returned[0].credit == 7 and returned[7] == balls[7], "return keeps original ball slot")
	check.call(BigTop.ball_tick(returned, 0, 1, -1, false, data).state == returned, "cannot replace a returned ball")
	var expired: Dictionary = BigTop.ball_tick(returned, 0, 0, -1, true, data).state
	check.call(not expired.has(0) and BigTop.ball_tick(expired, 0, 1, -1, false, data).state == balls,
			"remove one ball and refill only its owner's slot")
	var rally := balls
	for count in range(1, 6):
		var event := BigTop.ball_tick(rally, 0, 0, count % 2, false, data)
		rally = event.state
		check.call(event.confetti == (count == 5) and rally[7] == balls[7], "burst only on fifth return")
		if count < 5:
			var scale: int = [115, 130, 145, 145][count - 1]
			check.call(rally[0].speed_percent == scale and rally[0].damage_basis_points == scale * 100
					and rally[0].returns == count and rally[0].credit == count % 2,
					"rally speed and damage at return %d" % count)
	check.call(rally == expired and not BigTop.ball_tick(rally, 0, 0, 2, false, data).confetti,
			"confetti fires once and frees just one slot")
	var base_net := BigTop.special(12, data, false, 0)
	var net := BigTop.safety_net(0, 0x17f, 0xff, 0x03, 0xff, 0, base_net)
	check.call(net.rival_damage == 9, "only launched rivals take net damage")
	check.call(net.bounce == 2 and net.launch_up == 0x7c, "save teammate and launch five falling rivals")
	check.call(net.restore_special == 2 and net.rescued == 2, "only falling ally regains recovery")
	var again := BigTop.safety_net(7, 6, 6, 6, 2, net.rescued, base_net)
	check.call(again.rival_damage == 0, "allied bounce is harmless")
	check.call(again.bounce == 6 and not again.restore_special and again.rescued == 2,
			"another net cannot refill twice or consume an unused special")
	var spent := BigTop.safety_net(0, 6, 6, 6, 6, again.rescued, base_net)
	check.call(spent.restore_special == 4 and spent.rescued == 6, "each ally has a separate rescue")
	var fresh := BigTop.safety_net(0, 6, 6, 6, 6, spent.rescued & ~2, base_net)
	check.call(fresh.restore_special == 2, "landing renews only the returning ally's allowance")
	check.call(BigTop.safety_net(0, 0xff, 1, 2, 2, 0, base_net) == {"bounce": 0, "launch_up": 0, "rival_damage": 0,
			"height_percent": 100, "restore_special": 0, "rescued": 0},
			"net ignores owner and rising fighters")
	for facing in [-1, 1]:
		var held := BigTop.lunge_catch(0, 1, 50, OPENING, data, facing)
		for tick in range(OPENING):
			var result := BigTop.carry(held, data, tick, 0, FLOOR, {"walk": -facing * 10, "throw": Direction.UP})
			check.call(result.x == 0 and result.state.facing == facing and result.release == Release.NONE,
					"lunge stays still for break window")
			if tick == OPENING - 1:
				var broken := BigTop.carry(held, data, tick, 0, FLOOR, {"grab_break": true})
				check.call(broken.release == Release.BREAK, "lunge allows final frame grab break")
			held = result.state
		var thrown := BigTop.carry(held, data, OPENING, 0, FLOOR, {"throw": Direction.FORWARD})
		check.call(thrown.direction == Direction.BACK and thrown.release == Release.THROW,
				"automatic back throw ignores manual redirection")

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	var unit := Meter.SEGMENT
	for slot in range(9, 13):
		var ordinary := BigTop.special(slot, data, false, unit - 1)
		check.call(BigTop.special(slot, data, true, unit - 1) == ordinary and ordinary.meter == unit - 1,
				"insufficient meter keeps ordinary special %d" % slot)
		var exact := BigTop.special(slot, data, true, unit)
		check.call(exact.accepted and exact.enhanced and exact.meter == 0, "exact segment pays for %d" % slot)
		check.call(BigTop.special(slot, data, true, Meter.CAP).meter == Meter.CAP - unit
				and BigTop.special(slot, data, false, Meter.CAP).meter == Meter.CAP, "one optional payment")
	var launch := BigTop.special(9, data, true, unit)
	var balls: Dictionary = BigTop.ball_tick({}, 0, 1, -1, false, data, launch).state
	var blocked := BigTop.special(9, data, true, unit, balls.has(0))
	check.call(not blocked.accepted and blocked.meter == unit, "occupied slot cannot spend another segment")
	var original := balls
	for count in range(5):
		check.call(balls[0].size_percent == 150 and balls[0].damage_basis_points == [12500, 14375, 16250, 18125, 18125][count]
				and balls[0].speed_percent == [100, 115, 130, 145, 145][count], "enhanced rally %d" % count)
		var strike := BigTop.ball_tick(balls, 0, 0, 1 - count % 2, false, data)
		check.call(strike.confetti == (count == 4), "same burst limit for enhanced ball")
		balls = strike.state
	check.call(balls.is_empty() and original[0].returns == 0, "earlier ball snapshot remains intact")
	var stretch := BigTop.special(10, data, true, unit)
	check.call(stretch.reach_percent == 135, "extend only the Side B lunge")
	var held := BigTop.lunge_catch(0, 1, 0, OPENING, data, -1, stretch)
	for tick in range(OPENING):
		var defense := BigTop.carry(held, data, tick, 0, FLOOR, {"grab_break": true})
		check.call(defense.release == Release.BREAK and not defense.has("knockback_percent"),
				"enhanced grab break on frame %d" % tick)
		held = BigTop.carry(held, data, tick, 0, FLOOR, {}).state
	var release := BigTop.carry(held, data, OPENING, 0, FLOOR, {})
	check.call(release.direction == Direction.BACK and release.knockback_percent == 120,
			"enhanced lunge boosts only the successful throw")
	var jet := BigTop.special(11, data, false, unit)
	var flight := BigTop.special(11, data, true, unit)
	check.call(not jet.invincible and not flight.invincible and flight.improved_steering
			and flight.height_percent == 135 and jet.height_percent == 100, "higher vulnerable flight")
	check.call(BigTop.gust_hits(jet, 0, 0xfe) == 0 and BigTop.gust_hits(flight, 0x06, 0x1fe) == 0xf8,
			"gust strikes each eligible rival once")
	var wide := BigTop.special(12, data, true, unit)
	var rescue := BigTop.safety_net(0, 6, 6, 2, 2, 0, wide)
	check.call(rescue.rival_damage == 9 and jet.damage == 0 and flight.damage == 6
			and stretch.damage == 13 and release.damage_sequence == [13], "special damage by version")
	check.call(wide.width_percent == 150 and rescue.height_percent == 125 and rescue.launch_up == 4
			and rescue.bounce == 2 and rescue.restore_special == 2, "wider net launches both groups higher")
	for net in [wide, BigTop.special(12, data, false, unit)]:
		var repeat := BigTop.safety_net(7, 2, 2, 2, 2, rescue.rescued, net)
		check.call(repeat.bounce == 2 and not repeat.restore_special, "net variants share the rescue limit")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_launch({}, data, 1, first, false)
		var clean := replay_launch({}, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_launch(corrected.back(), data, first, first, true))
		check.call(corrected == clean and predicted.back().meter == unit * 2 and corrected.back().meter == unit
				and corrected.back().balls[0].damage_basis_points == 18125,
				"late enhancement spends once at rollback depth %d" % depth)

static func replay_launch(initial: Dictionary, data: Dictionary, first: int, startup: int, enhanced: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var meter := int(state.get("meter", Meter.SEGMENT * 2))
		var move := BigTop.special(9, data, enhanced, meter) if tick == startup else {}
		var elapsed := tick - startup
		var striker := elapsed % 2 if elapsed in range(1, 4) else -1
		var event := BigTop.ball_tick(state.get("balls", {}), 0, 1 if tick == startup else 0, striker, false, data, move)
		state = {"balls": event.state, "meter": move.get("meter", meter)}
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

static func test_ultimate(check: Callable, data: Dictionary) -> void:
	var limits := Vector2i(-20, 20)
	var aim := BigTop.aim_spotlight({}, -40, limits, false)
	var locked := BigTop.aim_spotlight(aim, 45, limits, true)
	check.call(aim.x == -20 and locked.x == 20 and BigTop.aim_spotlight(locked, -5, limits, false) == locked,
			"spotlight follows bounded aim and stays fixed after commitment")
	var history := 0
	var total := 0
	for phase in range(-1, 5):
		var event := BigTop.ultimate(history, phase, 0x1fe, 6, 0x80, data)
		history = event.history
		total += int(event.damage_per_hit)
		if phase < 0 or phase > 3:
			check.call(not event.hits and not event.damage_per_hit, "no damage during warning or pedestal collapse")
		elif phase == 0:
			check.call(event.strongest == 6 and event.hits == 0xfe and event.damage_per_hit == 20,
					"only central impact has strongest knockback")
		else:
			check.call(event.hits == 0x7e and not event.strongest and event.damage_per_hit == 4,
					"jump clears wave %d" % phase)
		var repeated := BigTop.ultimate(history, phase, 0x7e, 6, 0, data)
		check.call(not repeated.hits and repeated.history == history and not repeated.damage_per_hit,
				"no duplicate hit during a sustained contact")
	check.call(total == 32, "landing plus three waves capped at 32 percent per rival")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_finale({}, data, 1, first, false)
		var clean := replay_finale({}, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_finale(corrected.back(), data, first, first, true))
		check.call(corrected == clean and predicted.back().damage == 32 and corrected.back().damage == 28
				and predicted.back().confetti and not corrected.back().confetti
				and predicted.back().rescued == 0 and corrected.back().rescued == 4,
				"late jump, missed return and rescue replay at depth %d" % depth)

static func replay_finale(initial: Dictionary, data: Dictionary, first: int, change: int, late: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var changed := late and tick == change
		var phase := tick - change + 1
		var impact := BigTop.ultimate(state.get("hits", 0), phase, 2, 2, 2 if changed else 0, data)
		var striker := tick % 2 if tick in range(3, 8) and not changed else -1
		var ball := BigTop.ball_tick(state.get("balls", {}), 0, 1 if tick == 1 else 0, striker, false, data)
		var net := BigTop.safety_net(7, 4 if changed else 0, 4, 4, 4, state.get("rescued", 0),
				BigTop.special(12, data, false, 0))
		state = {"hits": impact.history, "damage": state.get("damage", 0) + impact.damage_per_hit,
				"balls": ball.state, "confetti": ball.confetti or state.get("confetti", false), "rescued": net.rescued}
		history.append(state)
	return history

static func test_escape(check: Callable, data: Dictionary) -> void:
	for band in range(7):
		for damage in [band * 25, band * 25 + 24]:
			var grab := BigTop.caught(0, 1, damage, OPENING, data)
			check.call(grab.needed == 6 + band, "struggle count at %d percent" % damage)
	var previous := 0
	for damage in [0, 25, 100, 150, 999]:
		var durations := []
		for method in ["direction_changed", "button_pressed", "accessible_hold", "combined"]:
			var state := BigTop.caught(0, 1, damage, OPENING, data)
			var input := {"direction_changed": true, "button_pressed": true, "accessible_hold": true}
			if method != "combined":
				input = {}
				input[method] = true
			for tick in range(150):
				var result := BigTop.carry(state, data, tick, 0, FLOOR, input)
				state = result.state
				if result.release == Release.STRUGGLE:
					durations.append(tick)
					check.call(tick == OPENING + 6 * (state.needed - 1), "exact six-frame input cadence")
					check.call(not BigTop.in_reach(1, 100, tick + 29, state.blocked_until, data)
							and BigTop.in_reach(1, 100, tick + 30, state.blocked_until, data),
							"same-pair grab delay has an exact end")
					break
		check.call(durations.size() == 4 and durations.min() == durations.max(),
				"hold matches rapid inputs at %d damage" % damage)
		if not durations.is_empty():
			check.call(durations[0] > previous if damage <= 150 else durations[0] == previous,
					"escape gets harder but remains possible at high damage")
			previous = durations[0]

static func test_contacts(check: Callable, thrown: Dictionary, interrupted: Dictionary) -> void:
	var flat := BigTop.throw_contacts(thrown, 0, 0xff, 4, false, false, false)
	check.call(flat.damage_targets == 0xf8 and flat.knockback_targets == 0xf8 and not flat.prop_contact
			and not flat.hazard_contact, "Flat excludes pair and teammate with friendly fire off")
	var party := BigTop.throw_contacts(thrown, 0, 0xff, 4, true, true, true)
	check.call(flat.damage_per_hit == 8 and flat.moderate_knockback and party.damage_per_hit == 8
			and party.moderate_knockback, "eight damage and moderate knockback per eligible bystander")
	check.call(party.damage_targets == 0xfc and party.knockback_targets == 0xfc and party.hazard_contact,
			"friendly fire allows six secondary targets")
	var repeated := BigTop.throw_contacts(thrown, party.history, 0xff, 4, true, false, false)
	check.call(not repeated.damage_per_hit and not repeated.moderate_knockback, "repeat overlap deals no damage")
	var early := BigTop.throw_contacts(thrown, 0, 0x0c, 0, false, false, false)
	var later := BigTop.throw_contacts(thrown, early.history, 0x1c, 0, false, false, false)
	check.call(later.damage_targets == 0x10 and later.damage_per_hit == 8,
			"only the newly reached bystander takes the second contact")
	check.call(not repeated.damage_targets and not repeated.knockback_targets, "one hit per secondary rival")
	var board := Board.resolve(1, [1] if party.prop_contact else [], false, false)
	check.call(board.arrow == -1, "throw to the right pad changes the working springboard")
	var rescue := BigTop.throw_contacts(interrupted, 0, 0xff, 4, true, true, true)
	check.call(not rescue.prop_contact and not rescue.hazard_contact and not rescue.damage_targets,
			"an interrupted carry triggers no throw contacts")

static func replay(initial: Dictionary, data: Dictionary, first: int, rescue: int) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 21):
		var strikes := [500] if tick == 10 else ([700] if tick == rescue else [])
		var input := {"strikes": strikes, "throw": Direction.UP if tick == 20 else Direction.NONE}
		var result := BigTop.carry(state, data, tick, 0, FLOOR, input)
		history.append(result)
		state = result.state
	return history
