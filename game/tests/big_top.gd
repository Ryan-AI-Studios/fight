extends RefCounted

const BigTop = preload("res://simulation/big_top.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Board = preload("res://simulation/springboard.gd")
const Release = BigTop.Release
const Direction = BigTop.Direction
const FLOOR := Vector2i(-900, 900)
# A fixture for the shared opening defense, not a cast-wide timing decision.
const OPENING := 6

const Attacks = preload("res://tests/fighters/big_top_attacks.gd")
const Specials = preload("res://tests/fighters/big_top_specials.gd")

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
	Attacks.test_normals(check, data)
	Attacks.test_damage(check, data)
	Specials.test_specials(check, data)
	Specials.test_enhancements(check, data)
	Attacks.test_clip(check, data)
	Specials.test_ultimate(check, data)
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
