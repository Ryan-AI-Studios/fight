extends RefCounted

const DJ = preload("res://simulation/dj_claws.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Attack = DJ.Attack
const Release = DJ.Release
const Direction = DJ.Direction
const ANCHOR := Vector2i(240, 30)
const BREAK_TICKS := 6 # Shared defense fixture.

static func run(check: Callable) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/dj-claws.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	check.call(data.air_jumps == 1 and data.passive == "Turn the Tables", "DJ Claws identity and jumps")
	var fresh := DJ.caught(7, 0, ANCHOR, 1, BREAK_TICKS, data)
	var state := fresh
	for tick in range(72):
		var event := DJ.pivot(state, data, {"walk": 100})
		check.call(event.state.anchor == ANCHOR and event.state.owner == 7 and event.state.captive == 0,
				"DJ Claws stays planted, tick %d" % tick)
		check.call(event.pulse == (tick in [30, 60]), "one cue per beat at tick %d" % tick)
		check.call(event.release == (Release.TIMEOUT if tick == 71 else Release.NONE)
				and event.knockback_percent == 0, "holding without a throw gives no launch")
		if tick in [0, 15, 30, 45, 60]:
			var expected := 100 if tick in [0, 60] else (-100 if tick == 30 else 0)
			check.call(event.offset_percent == expected and DJ.pivot_offset(tick, -1, data) == -expected,
					"mirror the pivot across the planted claw")
		if tick >= BREAK_TICKS:
			var timed := DJ.pivot(state, data, {"throw": Direction.BACK})
			var bonus := absi(tick - 30) <= 2 or absi(tick - 60) <= 2
			check.call(timed.release == Release.THROW and timed.direction == Direction.BACK
					and timed.on_beat == bonus and timed.knockback_percent == (120 if bonus else 100),
					"ordinary or boosted throw without delay on tick %d" % tick)
			var repeat := DJ.pivot(timed.state, data, {"throw": Direction.FORWARD})
			check.call(repeat.release == Release.NONE and not repeat.pulse, "one launch per grab")
		state = event.state
	check.call(fresh.elapsed == 0 and fresh.queued == Direction.NONE, "pivot preserves input snapshot")
	for direction in [Direction.FORWARD, Direction.BACK, Direction.UP, Direction.DOWN]:
		var held := fresh
		for tick in range(BREAK_TICKS):
			var queued := DJ.pivot(held, data, {"throw": direction} if tick == 0 else {})
			check.call(queued.release == Release.NONE, "early throw preserves break window")
			var escape := DJ.pivot(held, data, {"grab_break": true, "throw": direction})
			check.call(escape.release == Release.BREAK and not escape.knockback_percent, "break beats throw")
			held = queued.state
		var launch := DJ.pivot(held, data, {})
		check.call(launch.direction == direction and launch.knockback_percent == 100,
				"ordinary throw fires immediately after break window")
		check.call(launch.throw_name == ["Eject Button", "B-Side", "Chart Topper", "Heavy Rotation"][direction - 1]
				and launch.bounce == (direction == Direction.DOWN)
				and DJ.beat_feedback(launch, false).airhorn == (direction == Direction.UP),
				"throw identifier, airhorn and short bounce")
	test_perfect(check, fresh, data)
	test_concert(check, data)
	test_controls(check, data)
	test_escape(check, data)
	test_normals(check, data)
	test_specials(check, data)
	test_damage_proposal(check, data)
	test_sold_out(check, data)
	test_balance(check, data)
	test_hustle(check, data)
	test_enhancements(check, data)
	test_fishing(check, data)
	test_counter(check, data)
	test_rollback(check, data, fresh)

static func test_perfect(check: Callable, fresh: Dictionary, data: Dictionary) -> void:
	for tick in [27, 28, 30, 32, 33]:
		var state := fresh.duplicate()
		state.elapsed = tick
		var event := DJ.pivot(state, data, {"throw": Direction.FORWARD})
		var perfect: bool = tick >= 28 and tick <= 32
		var normal := DJ.beat_feedback(event, false, "maestro_peck", 3)
		var joke := DJ.beat_feedback(event, false, "maestro_peck", 4)
		var other := DJ.beat_feedback(event, false, "ruckus", 4)
		check.call(normal.gold_note == perfect and normal.grin == perfect and normal.perfect_bass == perfect
				and not normal.bass and not normal.sneeze, "single distinct perfect cue across bonus window")
		check.call(joke.sneeze == perfect and joke.peck_furious == perfect and not joke.bass and not joke.perfect_bass
				and not other.sneeze and other.perfect_bass == perfect, "sneeze replaces bass only for Peck")
		check.call(event.knockback_percent == (120 if perfect else 100)
				and DJ.beat_feedback(event, false, "maestro_peck", 4) == joke, "replaying feedback cannot change launch")
	for facing in [-1, 1]:
		var state := fresh.duplicate()
		state.elapsed = 60
		state.facing = facing
		var forward := DJ.pivot(state, data, {"throw": Direction.FORWARD})
		var back := DJ.pivot(state, data, {"throw": Direction.BACK})
		check.call(forward.launch == Vector2i(facing, 0) and back.launch == -forward.launch,
				"side throws mirror across the planted claw")
		var broken := DJ.pivot(state, data, {"throw": Direction.UP, "interrupted": true})
		var feedback := DJ.beat_feedback(broken, false, "maestro_peck", 4)
		check.call(not feedback.gold_note and not feedback.sneeze and not feedback.airhorn, "no interrupted throw cues")

static func test_concert(check: Callable, data: Dictionary) -> void:
	var area := Rect2i(-100, 0, 200, 100)
	var inside := Rect2i(10, 20, 20, 40)
	var above := Rect2i(10, 100, 20, 40)
	var crowd := {}
	for slot in range(8):
		crowd[slot] = inside
	for args in [[Meter.CAP - 1, true, true], [Meter.CAP, false, true], [Meter.CAP, true, false]]:
		check.call(DJ.begin_concert(0, area, args[0], args[1], args[2]).is_empty(), "ultimate eligibility")
	var start := DJ.begin_concert(0, area, Meter.CAP, true, true)
	var state := start
	for tick in range(60):
		var warning := DJ.concert_tick(state, data, crowd, false)
		check.call(warning.warning and not warning.hits and not warning.cost, "full warning tick %d" % tick)
		if tick == 59:
			var interrupt := DJ.concert_tick(state, data, crowd, true)
			var canceled := DJ.concert_tick(interrupt.state, data, crowd, false)
			check.call(interrupt.cost == Meter.SEGMENT * 2 and not canceled.hits and not canceled.cost
					and not canceled.goodnight, "last warning frame can still cancel the concert")
		state = warning.state
	var all_rivals := state
	var total := 0
	var spent := 0
	var ticks := int(data.ultimate.trial_gap_ticks)
	for tick in range(3 * ticks + 2):
		var event := DJ.concert_tick(all_rivals, data, crowd, false)
		all_rivals = event.state
		total += int(event.damage_per_hit)
		spent += int(event.cost)
		if tick in [0, ticks, ticks * 2]:
			check.call(event.hits == 0xfe and event.damage_per_hit == 5 and event.push_x == (-1 if tick == ticks else 1),
					"alternating blast covers seven opponents")
		elif tick == 3 * ticks:
			check.call(event.finisher and event.hits == 0xfe and event.goodnight and event.damage_per_hit == 15,
					"simultaneous speakers deliver just one finisher")
		else:
			check.call(not event.hits and not event.goodnight and not event.damage_per_hit, "no extra blast")
	check.call(total == 30 and spent == Meter.CAP and start.elapsed == 0, "30 damage per rival and one meter cost")
	var mixed := DJ.concert_tick(state, data, {1: above, 2: Rect2i(100, 0, 20, 20), 3: inside}, false)
	check.call(mixed.hits == 8, "vertical and sideways exits clear the marked area")
	var empty := DJ.concert_tick(state, data, {}, false)
	check.call(empty.cost == Meter.CAP and not empty.hits, "full meter even when everyone escapes")
	for depth in range(4, 8):
		var first := 59
		var end := first + depth
		var predicted := replay_concert(start, data, crowd, 0, end, false)
		var revised := predicted.slice(0, first)
		revised.append_array(replay_concert(revised.back().state, data, crowd, first, end, true))
		check.call(revised == replay_concert(start, data, crowd, 0, end, true)
				and predicted[60].hits == 0xfe and revised[59].cost == Meter.SEGMENT * 2
				and not revised[60].hits, "late windup interruption at depth %d" % depth)

static func replay_concert(initial: Dictionary, data: Dictionary, crowd: Dictionary,
		first: int, end: int, interrupt: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, end):
		var event := DJ.concert_tick(state, data, crowd, interrupt and tick == 59)
		history.append(event)
		state = event.state
	return history

static func test_controls(check: Callable, data: Dictionary) -> void:
	var idle := Vector2i.ZERO
	for facing in [-1, 1]:
		var state := DJ.caught(2, 7, ANCHOR, facing, BREAK_TICKS, data)
		for tick in range(30):
			var spin := DJ.control_tick(state, data, Vector2i.RIGHT, true, idle, {})
			check.call(spin.release == Release.NONE and spin.marker_ticks == 30 - tick
					and spin.state.anchor == ANCHOR, "holding LB spins without throwing")
			state = spin.state
		var beat := DJ.control_tick(state, data, idle, false, idle, {})
		var quiet := DJ.beat_feedback(beat, false)
		var rumble := DJ.beat_feedback(beat, true)
		check.call(quiet.bass and quiet.marker_ticks == 0 and not quiet.vibrate and rumble.vibrate
				and rumble.owner == 2, "audio and optional rumble match the correct record")
		var forward := Vector2i(facing, 0)
		for aim in [forward, -forward, Vector2i(0, 1), Vector2i(0, -1)]:
			var expected := Direction.FORWARD if aim == forward else Direction.BACK
			if aim.y != 0:
				expected = Direction.UP if aim.y > 0 else Direction.DOWN
			var button := DJ.control_tick(beat.state, data, aim, true, idle, {})
			var flick := DJ.control_tick(beat.state, data, -aim, true, aim, {})
			check.call(button.direction == expected and flick.direction == expected and button.on_beat
					and flick.on_beat and button.knockback_percent == 120, "both bindings work facing either way")

static func test_escape(check: Callable, data: Dictionary) -> void:
	for damage in [0, 24, 25, 50, 75, 100, 125, 149, 150, 999]:
		@warning_ignore("integer_division")
		var required := mini(12, 6 + damage / 25)
		var escape_tick := BREAK_TICKS + (required - 1) * 6
		for method in ["button_pressed", "direction_changed", "accessible_hold", "all"]:
			var state := DJ.caught(0, 1, ANCHOR, 1, BREAK_TICKS, data, damage, 400)
			for tick in range(72):
				var commands := {"accessible_hold": true, "button_pressed": true, "direction_changed": true}
				if method != "all":
					commands = {}
					commands[method] = true
				if tick == escape_tick:
					commands["throw"] = Direction.FORWARD
				var event := DJ.pivot(state, data, commands)
				state = event.state
				if event.release != Release.NONE:
					break
			var expected := Release.STRUGGLE if escape_tick < 72 else Release.TIMEOUT
			check.call(state.released == expected and state.elapsed == mini(72, escape_tick + 1)
					and state.blocked_until == 400 + state.elapsed - 1 + 30,
					"escape or automatic release at %d damage by %s" % [damage, method])
	var held := DJ.caught(0, 1, ANCHOR, 1, BREAK_TICKS, data, 100)
	var event := {}
	for tick in range(61):
		event = DJ.pivot(held, data, {"accessible_hold": true, "throw": Direction.UP if tick == 60 else Direction.NONE})
		held = event.state
	check.call(event.release == Release.STRUGGLE and not event.pulse and not event.knockback_percent,
			"struggle beats a simultaneous second-beat throw")

static func test_specials(check: Callable, data: Dictionary) -> void:
	var pulse := DJ.subwoofer(0, 0x1fe, 0x82)
	var repeat := DJ.subwoofer(pulse.history, 0xfe, 0)
	check.call(pulse.pull == 0x7c and pulse.blocked == 0x82 and not repeat.pull,
			"Subwoofer skips shields even when dropped during the same pulse")
	var limits: Vector2i = DJ.special(11, data, false, 0).limits
	var step := Vector2i(900, 600)
	for sign_x in [-1, 1]:
		var offset := Vector2i.ZERO
		for tick in range(5):
			offset = DJ.tornado_step(offset, sign_x, step, limits)
		check.call(offset == Vector2i(sign_x * 4000, 2500)
				and DJ.tornado_step(offset, -sign_x, step, limits) == Vector2i(sign_x * 3100, 2500),
				"ordinary recovery reaches four widths and 2.5 heights with steering")
		var pose := DJ.leg_pose(31, sign_x, -sign_x * 2, data)
		check.call(pose.phase == 1 and pose.moonwalk and not DJ.leg_pose(31, sign_x, sign_x, data).moonwalk
				and not DJ.leg_pose(30, sign_x, 0, data).walking, "backward moonwalk and idle on beat")
	for slot in [11, 13, 14, 15, 16, 21]:
		var count := 3 if slot in [11, 13] else 1
		var start := DJ.begin_attack(slot, data)
		var state := start
		for index in range(count):
			var event := DJ.attack_tick(state, index, 6)
			state = event.state
			var overlap := DJ.attack_tick(state, index, 14)
			check.call(event.hits == 6 and overlap.hits == 8 and start.history[index] == 0,
					"one contact per rival per attack phase, slot %d" % slot)
			check.call(event.light_hits == (6 if slot == 11 else 0)
					and event.diagonal == (6 if slot == 13 and index == count - 1 else 0)
					and event.side_finisher == (6 if slot == 14 else 0)
					and event.upward == (6 if slot in [15, 21] else 0)
					and event.outward == (6 if slot == 16 else 0), "launch effect for slot %d" % slot)
		check.call(not DJ.attack_tick(state, count, 0xfe).hits, "no extra phase after last contact")

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	var unit := Meter.SEGMENT
	for slot in range(9, 13):
		var base := DJ.special(slot, data, false, unit - 1)
		check.call(DJ.special(slot, data, true, unit - 1) == base and base.meter == unit - 1,
				"insufficient meter preserves the ordinary move, slot %d" % slot)
		var paid := DJ.special(slot, data, true, unit)
		check.call(paid.enhanced and paid.meter == 0 and DJ.special(slot, data, true, Meter.CAP).meter == 3 * unit
				and DJ.special(slot, data, false, Meter.CAP).meter == Meter.CAP, "one startup cost per special")
	var ordinary := DJ.special(9, data, false, unit)
	var loud := DJ.special(9, data, true, unit)
	var gaps := {1: -4200, 2: 3000, 3: 4200, 4: -4201, 5: 3001}
	var pulse := DJ.subwoofer(0, DJ.speaker_contacts(gaps, loud), 8)
	check.call(DJ.speaker_contacts(gaps, ordinary) == 4 and pulse.pull == 38 and pulse.blocked == 8,
			"speaker tests both limits, 3 and 4.2 widths, and keeps shield protection")
	check.call(DJ.pull_step(0, -3000, ordinary) == -1500 and DJ.pull_step(0, 3000, ordinary) == 1500
			and DJ.pull_step(0, 4200, loud) == 2250 and DJ.pull_step(0, -4200, loud) == -2250
			and DJ.pull_step(0, 500, loud) == 0, "ordinary and enhanced pull limits without overshoot")
	var storm := DJ.special(11, data, true, unit)
	var ordinary_spin := DJ.begin_attack(11, data, DJ.special(11, data, true, unit - 1))
	check.call(not DJ.attack_tick(ordinary_spin, 3, 0xfe).hits, "no bonus hit below one segment")
	check.call(storm.limits == Vector2i(5000, 3375) and DJ.tornado_step(Vector2i.ZERO, -1, Vector2i(6000, 4000), storm.limits)
			== Vector2i(-5000, 3375), "Hurricane Season reaches five widths and 3.375 heights")
	var spin := DJ.begin_attack(11, data, storm)
	for index in range(3):
		var light := DJ.attack_tick(spin, index, 0xfe)
		check.call(light.light_hits == 0xfe and not light.strong_finisher, "regular tornado hit")
		spin = light.state
	var finisher := DJ.attack_tick(spin, 3, 0xfe)
	check.call(finisher.strong_finisher == 0xfe and not finisher.light_hits
			and not DJ.attack_tick(finisher.state, 3, 0xfe).hits, "one added finisher per rival")
	var replay := DJ.special(12, data, true, unit)
	for frame in range(1, 40):
		var hit := DJ.reversal(frame, Attack.NORMAL, true, Vector2i.LEFT, false, data, 100, 2, 0, reference_launch, replay)
		check.call(hit.damage == (13 if frame <= 8 else 0) and hit.launch_hundredths == (12500 if frame <= 8 else 0)
				and hit.miss_recovery == (frame >= 9 and frame <= 38), "Instant Replay active and miss frames")
	var capped := DJ.reversal(8, Attack.AERIAL, true, Vector2i.RIGHT, false, data, 200, 7, 0, reference_launch, replay)
	check.call(capped.launch_hundredths == 13000 and capped.damage == 13, "same Loading Dock cap on the eighth frame")
	var ordinary_counter := DJ.special(12, data, true, unit - 1)
	var fallback := DJ.reversal(6, Attack.NORMAL, true, Vector2i.LEFT, false, data, 100, 2, 0, reference_launch, ordinary_counter)
	check.call(fallback.miss_recovery and not fallback.reversed, "underfunded counter closes after frame five")
	for attack in [Attack.GRAB, Attack.PROJECTILE, Attack.HAZARD]:
		check.call(not DJ.reversal(8, attack, true, Vector2i.LEFT, false, data, 50, 2, 0, reference_launch, replay).reversed,
				"Instant Replay keeps counter exclusions")

static func test_balance(check: Callable, data: Dictionary) -> void:
	var stats: Dictionary = data.relative_to_ruckus_percent
	check.call(stats.weight == 112 and stats.run_speed == 125 and stats.acceleration == 135
			and stats.air_steering == 90 and stats.jump_height == 85, "DJ Claws attributes relative to Ruckus")
	for frame in range(1, 33):
		var result := DJ.claw_grab(frame, 125, 100, true, 20, 20, data)
		check.call(result.catch == (frame in [8, 9, 10]) and result.active == result.catch
				and result.miss_recovery == (frame >= 11 and frame <= 31) and result.done == (frame == 32),
				"claw grab frame %d" % frame)
	for case in [[126, true, 0], [-1, true, 0], [100, false, 0], [125, true, 21]]:
		check.call(not DJ.claw_grab(8, case[0], 100, case[1], 20, case[2], data).catch,
				"range, facing, protection and regrab lock restrict grab")
	for first_enhanced in [false, true]:
		var first := DJ.special(9, data, first_enhanced, Meter.CAP, 50, 0)
		check.call(first.accepted and first.speaker_ready == 170, "120-tick speaker cooldown")
		for enhanced in [false, true]:
			var early := DJ.special(9, data, enhanced, first.meter, 169, first.speaker_ready)
			var ready := DJ.special(9, data, enhanced, first.meter, 170, first.speaker_ready)
			check.call(not early.accepted and early.meter == first.meter and early.speaker_ready == 170
					and DJ.speaker_contacts({1: 0}, early) == 0 and DJ.pull_step(0, 100, early) == 100,
					"blocked speaker cannot spend, pull or extend its cooldown")
			check.call(ready.accepted and ready.enhanced == enhanced and ready.speaker_ready == 290,
					"both speaker versions available exactly two seconds later")
		check.call(DJ.special(10, data, false, 0, 51, first.speaker_ready).accepted
				and DJ.special(9, data, false, 0, 51, 0).accepted, "cooldown is specific to the user and speaker")

static func test_hustle(check: Callable, data: Dictionary) -> void:
	for enhanced in [false, true]:
		var move := DJ.special(10, data, enhanced, Meter.SEGMENT)
		for facing in [-1, 1]:
			var state := DJ.begin_hustle(move, facing)
			var travel := 0
			for frame in range(1, 19):
				for command in ["grab", "claw"]:
					var controls := {}
					controls[command] = true
					var cancel := DJ.hustle_step(state, controls, data)
					var allowed := frame >= 6 and frame <= 16
					var phase := DJ.Hustle.GRAB if command == "grab" else DJ.Hustle.CLAW
					check.call((cancel.state.phase == phase) == allowed and (cancel.dx == 0) == allowed,
							"cancel %s on frame %d" % [command, frame])
					if allowed:
						var connected := DJ.hustle_step(cancel.state, {"connected": true}, data)
						var missed := DJ.hustle_step(cancel.state, {"missed": true}, data)
						check.call(connected.state.phase == DJ.Hustle.DONE and missed.state.phase == DJ.Hustle.BRAKE
								and missed.state.braking == 20, "only missed follow-ups brake")
						if frame == 6 and facing == 1:
							test_brake(check, data, missed.state)
				var event := DJ.hustle_step(state, {}, data)
				state = event.state
				travel += int(event.dx)
			check.call(travel == (4050 if enhanced else 3000) * facing and state.phase == DJ.Hustle.BRAKE,
					"18 dash frames cover exactly 3 or 4.05 widths")
			test_brake(check, data, state)
			var start := DJ.begin_hustle(move, facing)
			var turns := start
			var length := 0
			for frame in range(1, 19):
				var step := DJ.hustle_step(turns, {"reverse": frame in [5, 10]}, data)
				turns = step.state
				length += absi(step.dx)
				check.call(turns.facing == (-facing if enhanced and frame >= 5 else facing), "one enhanced turn only")
				if frame == 5:
					var follow := DJ.hustle_step(turns, {"grab": true, "reverse": true}, data)
					check.call(follow.state.phase == DJ.Hustle.GRAB and follow.state.facing == turns.facing,
							"attack commitment takes priority over a turn")
			check.call(length == move.distance and start.elapsed == 0, "turn keeps the original travel budget")
	var initial := DJ.begin_hustle(DJ.special(10, data, true, Meter.SEGMENT), 1)
	for depth in range(4, 8):
		var predicted := replay_hustle(initial, data, 0, depth + 3, false)
		var revised := predicted.slice(0, 3)
		revised.append_array(replay_hustle(revised.back().state, data, 3, depth + 3, true))
		check.call(revised == replay_hustle(initial, data, 0, depth + 3, true) and predicted.back().dx == 225
				and revised.back().dx == -225 and revised.back().state.reversals == 0,
				"late direction change consumes one reversal at depth %d" % depth)

static func test_brake(check: Callable, data: Dictionary, initial: Dictionary) -> void:
	var state := initial
	for tick in range(21):
		var event := DJ.hustle_step(state, {"grab": true, "reverse": true}, data)
		state = event.state
		check.call(event.exposed == (tick < 20) and event.dx == 0 and state.facing == initial.facing
				and state.phase == (DJ.Hustle.DONE if tick >= 19 else DJ.Hustle.BRAKE), "20 exposed braking frames")

static func replay_hustle(initial: Dictionary, data: Dictionary, first: int, end: int, reverse: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, end):
		var event := DJ.hustle_step(state, {"reverse": reverse and tick == 3}, data)
		history.append(event)
		state = event.state
	return history

static func test_fishing(check: Callable, data: Dictionary) -> void:
	check.call(DJ.grab_input(true, false, true, 0) == DJ.GrabInput.FISH
			and DJ.grab_input(true, true, true, 0) == DJ.GrabInput.DOWN_THROW,
			"down throw wins while a rival is spinning")
	check.call(DJ.grab_input(false, false, true, 0) == DJ.GrabInput.CATCH
			and DJ.grab_input(true, false, false, 0) == DJ.GrabInput.CATCH
			and DJ.grab_input(true, false, true, -1) == DJ.GrabInput.CATCH, "ordinary grab away from the lip")
	var crowd := [{"slot": 1, "lip": 0, "since": 2, "protected_now": true, "overlaps": true},
			{"slot": 7, "lip": 0, "since": 4, "protected_now": false, "overlaps": true},
			{"slot": 2, "lip": 0, "since": 6, "protected_now": false, "overlaps": true}]
	for side in [-1, 1]:
		var start := DJ.begin_fishing(0, side)
		var warning := DJ.fishing_tick(start, data, false, 0, crowd)
		var flip := DJ.fishing_tick(warning.state, data, true, 0, crowd)
		check.call(flip.damage == 7 and warning.damage == 0
				and DJ.fishing_tick(flip.state, data, true, 0, crowd).damage == 0, "one seven-percent ledge flip")
		check.call(warning.pinned and not warning.flip_inward and flip.target == 7 and flip.flip_inward == side
				and DJ.fishing_tick(flip.state, data, true, 0, crowd).target == -1, "one inward flip at either lip")
		var miss := DJ.fishing_tick(start, data, true, -1, crowd)
		check.call(miss.target == -1 and not miss.flip_inward and not miss.damage, "lost lip cannot flip a rival")
		var state: Dictionary = miss.state
		for tick in range(37):
			var event := DJ.fishing_tick(state, data, true, 0, crowd)
			check.call(event.exposed == (tick < 36) and event.pinned == event.exposed and event.target == -1,
					"miss pins the DJ for 36 frames, tick %d" % tick)
			state = event.state
	for depth in range(4, 8):
		var start := DJ.begin_fishing(0, 1)
		var predicted := replay_fishing(start, data, 0, depth + 3, crowd)
		var clean := replay_fishing(start, data, 0, depth + 3, [])
		var revised := predicted.slice(0, 3)
		revised.append_array(replay_fishing(revised.back().state, data, 3, depth + 3, []))
		check.call(predicted[3].flip_inward == 1 and clean == revised and revised.back().exposed,
				"late drop replaces inward flip with miss at depth %d" % depth)

static func replay_fishing(initial: Dictionary, data: Dictionary, first: int, end: int, crowd: Array) -> Array:
	var history := []
	var state := initial
	for tick in range(first, end):
		var event := DJ.fishing_tick(state, data, tick == 3, 0, crowd)
		state = event.state
		history.append(event)
	return history

static func test_normals(check: Callable, data: Dictionary) -> void:
	for slot in range(1, 9):
		var start := DJ.begin_normal(slot, data)
		var state := start
		var count := 4 if slot == 1 else (3 if slot in [4, 5] else 1)
		for index in range(count):
			var event := DJ.normal_tick(state, index, 6, 12)
			var later := DJ.normal_tick(event.state, index, 14, 12)
			state = later.state
			check.call(event.hits == 6 and later.hits == 8 and start.hits[index] == 0,
					"one contact per rival per strike, slot %d" % slot)
			check.call(event.pinch == (6 if slot == 1 and index == 3 else 0), "three snaps before final pinch")
			check.call(event.launch_up == (6 if slot in [3, 7] else 0), "record and headphone launches")
			check.call(event.grab_opportunity == (6 if slot == 4 and index == 2 else 0), "last ankle pinch sets up grab")
			check.call(event.strong_horizontal == (4 if slot == 6 else 0)
					and event.meteor == (4 if slot == 8 else 0), "only precise contacts get the special launch")
		check.call(not DJ.normal_tick(state, count, 0xff).hits, "no extra strike after sequence ends")
	for facing in [-1, 1]:
		check.call(DJ.crossfade_step(0, facing, 40, Vector2i(-80, 80)) == 40 * facing
				and DJ.crossfade_step(60 * facing, facing, 40, Vector2i(-80, 80)) == 80 * facing,
				"Crossfade slides toward the opponent within stage bounds")
	var dive := DJ.begin_normal(8, data)
	var falling := DJ.normal_tick(dive, 0, 2, 2)
	var landing := DJ.normal_tick(falling.state, 0, 6, 6, true)
	var again := DJ.normal_tick(landing.state, 0, 8, 8, true)
	check.call(not falling.record_skip and landing.record_skip and landing.repeat_syllable
			and landing.meteor == 4 and not again.hits and not again.repeat_syllable,
			"Needle Drop skips once at landing without a second hit")
	var miss := DJ.normal_tick(dive, -1, 0, 0, true)
	check.call(miss.record_skip and not miss.hits, "Needle Drop landing cue also plays on a miss")

# Fixture values exercise the lookup without assuming a live launch curve.
static func reference_launch(fighter: String, slot: int, charge: int, target: int, damage: int) -> int:
	assert(fighter == "ruckus" and slot == 14 and charge == 100)
	if target == 7:
		return 130 if damage == 0 else 170
	return 150

static func test_counter(check: Callable, data: Dictionary) -> void:
	var queries := []
	var lookup := func(fighter: String, slot: int, charge: int, target: int, damage: int) -> int:
		queries.append([fighter, slot, charge, target, damage])
		return reference_launch(fighter, slot, charge, target, damage)
	for sample in [[7, 0, 130], [7, 12525, 170], [0, 12525, 150], [7, 99900, 170]]:
		var cap := DJ.reversal(2, Attack.NORMAL, true, Vector2i.LEFT, false, data, 200, sample[0], sample[1], lookup)
		check.call(queries.back() == ["ruckus", 14, 100, sample[0], sample[1]]
				and cap.launch_hundredths == sample[2] * 100 and cap.damage == 10,
				"fully charged Loading Dock uses attacker's slot and current pre-hit damage")
	var bypass := DJ.reversal(1, Attack.GRAB, true, Vector2i.LEFT, false, data, 200, 7, 0, lookup)
	check.call(not bypass.reversed and queries.size() == 4, "bypass never queries counter ceiling")
	for attack in Attack.values():
		var valid: bool = attack in [Attack.NORMAL, Attack.AERIAL, Attack.SPECIAL]
		for incoming in [Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, -1)]:
			var result := DJ.reversal(1, attack, true, incoming, false, data, 101, 2, 0, reference_launch)
			check.call(result.damage == (10 if valid else 0) and result.launch_hundredths == (11110 if valid else 0)
					and result.record_scratch == valid and result.cut_personal_music == valid
					and result.max_eligible == valid, "damage, launch and feedback only for successful counter")
			check.call(result.reversed == valid and result.direction == (-incoming if valid else Vector2i.ZERO),
					"reverse eligible contact only, type %d" % attack)
	for frame in range(37):
		var spin := DJ.reversal(frame, Attack.NORMAL, true, Vector2i.RIGHT, false, data, 200, 2, 0, reference_launch)
		check.call(spin.reversed == (frame >= 1 and frame <= 5), "counter frame %d" % frame)
		check.call(spin.miss_recovery == (frame >= 6 and frame <= 35)
				and spin.launch_hundredths == (15000 if spin.reversed else 0), "30 vulnerable frames and capped launch")
	check.call(not DJ.reversal(2, Attack.SPECIAL, false, Vector2i.LEFT, false, data, 100, 2, 0, reference_launch).reversed,
			"noncontact special bypasses the counter")
	check.call(not DJ.reversal(2, Attack.NORMAL, true, Vector2i.LEFT, true, data, 100, 2, 0, reference_launch).reversed,
			"one reversal per spin")

static func test_rollback(check: Callable, data: Dictionary, fresh: Dictionary) -> void:
	for depth in range(4, 8):
		var end := 30 + depth
		var predicted := replay(fresh, data, 0, end, 33, false)
		var clean := replay(fresh, data, 0, end, 30, false)
		var corrected := predicted.slice(0, 30)
		corrected.append_array(replay(corrected.back().state, data, 30, end, 30, false))
		check.call(corrected == clean and predicted[33].knockback_percent == 100
				and corrected[30].knockback_percent == 120, "corrected release timing at depth %d" % depth)
		var interrupted := clean.slice(0, 30)
		interrupted.append_array(replay(interrupted.back().state, data, 30, end, 30, true))
		check.call(interrupted == replay(fresh, data, 0, end, 30, true)
				and interrupted[30].release == Release.INTERRUPTED and not interrupted[30].pulse,
				"late interruption removes launch and cue at depth %d" % depth)
		var hit := replay_spin(false, data, 1, depth + 5, Attack.AERIAL)
		var miss := replay_spin(false, data, 1, depth + 5, Attack.PROJECTILE)
		var revised := hit.slice(0, 4)
		revised.append_array(replay_spin(revised.back().used, data, 5, depth + 5, Attack.PROJECTILE))
		check.call(revised == miss and hit[4].record_scratch and hit[4].damage == 10
				and not revised[4].record_scratch and not revised[4].cut_personal_music
				and not revised[4].max_eligible and not revised[4].launch_hundredths
				and revised.back().miss_recovery, "late bypass replaces reversal and feedback at depth %d" % depth)
		var dive := DJ.begin_normal(8, data)
		var predicted_dive := replay_dive(dive, 1, depth + 5, 5, false)
		var fixed_dive := predicted_dive.slice(0, 4)
		fixed_dive.append_array(replay_dive(fixed_dive.back().state, 5, depth + 5, 6, true))
		check.call(fixed_dive == replay_dive(dive, 1, depth + 5, 6, true)
				and predicted_dive[4].record_skip and not fixed_dive[4].record_skip
				and fixed_dive[5].record_skip and fixed_dive[5].meteor == 4,
				"late precision hit moves landing cue and meteor at depth %d" % depth)

static func replay_dive(initial: Dictionary, first: int, end: int, landing: int, precise: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, end):
		var event := DJ.normal_tick(state, 0, 4 if tick == landing else 0, 4 if precise else 0, tick >= landing)
		history.append(event)
		state = event.state
	return history

# Only the last active frame has a contact. Other frames still advance
# through the miss recovery so a stale success flag changes the result.
static func replay_spin(used: bool, data: Dictionary, first: int, end: int, attack: Attack) -> Array:
	var history := []
	for frame in range(first, end):
		var incoming := Vector2i.LEFT if frame == 5 else Vector2i.ZERO
		var event := DJ.reversal(frame, attack, true, incoming, used, data, 200, 2, 0, reference_launch)
		history.append(event)
		used = event.used
	return history

static func replay(initial: Dictionary, data: Dictionary, first: int, end: int, command: int, interrupted: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, end):
		var event := DJ.pivot(state, data, {"throw": Direction.FORWARD if tick == command else Direction.NONE,
				"interrupted": interrupted and tick == 30})
		history.append(event)
		state = event.state
	return history

static func test_damage_proposal(check: Callable, data: Dictionary) -> void:
	var totals := [10, 9, 8, 6, 9, 11, 9, 13]
	for slot in range(1, 9):
		var state := DJ.begin_normal(slot, data)
		var total := 0
		for index in range(state.hits.size()):
			var event := DJ.normal_tick(state, index, 6, 4)
			total += int(event.damage_per_hit)
			check.call(DJ.normal_tick(event.state, index, 6, 4).damage_per_hit == 0,
					"repeat normal contact has zero damage")
			if slot == 6:
				check.call(event.strong_horizontal == 4 and DJ.horizontal_percent_for(event, 2) == 125
						and DJ.horizontal_percent_for(event, 1) == 100
						and event.vertical_percent == 100 and DJ.normal_tick(state, index, 2).horizontal_percent == 100,
						"precise pincers only boost horizontal launch")
			state = event.state
		check.call(total == totals[slot - 1], "proposed normal damage slot %d" % slot)
	for enhanced in [false, true]:
		for slot in [9, 10]:
			var special := DJ.special(slot, data, enhanced, Meter.CAP)
			check.call(special.damage == 0 and not special.forced_grab, "movement specials never deal damage or force grabs")
		var move := DJ.special(11, data, enhanced, Meter.CAP)
		var spin := DJ.begin_attack(11, data, move)
		var total := 0
		for index in range(spin.history.size()):
			var event := DJ.attack_tick(spin, index, 2)
			total += int(event.damage_per_hit)
			spin = event.state
		check.call(total == (11 if enhanced else 6), "three two-damage hits plus five-damage hurricane finisher")
	for charge in [0, 50, 100]:
		for slot in range(13, 17):
			var state := DJ.begin_attack(slot, data, {}, charge)
			var total := 0
			for index in range(state.history.size()):
				var event := DJ.attack_tick(state, index, 6)
				total += int(event.damage_per_hit)
				check.call(DJ.attack_tick(event.state, index, 6).damage_per_hit == 0, "charged strikes never double hit")
				state = event.state
			@warning_ignore("integer_division")
			var expected: int = [10, 14, 12, 10][slot - 13] + [8, 10, 9, 9][slot - 13] * charge / 100
			check.call(total == expected, "charged damage interpolates with integer rounding")
	check.call(DJ.attack_tick(DJ.begin_attack(21, data), 0, 2).damage_per_hit == 9, "Skip Track damage")
	for direction in range(1, 5):
		for tick in [6, 30]:
			var state := DJ.caught(0, 1, ANCHOR, 1, BREAK_TICKS, data)
			state.elapsed = tick
			check.call(DJ.pivot(state, data, {"throw": direction}).damage == [12, 11, 11, 7][direction - 1],
					"on-beat throw changes launch only")
	var hustle := DJ.begin_hustle(DJ.special(10, data, false, 0), 1)
	hustle.elapsed = 5
	var cancel := DJ.hustle_step(hustle, {"claw": true}, data)
	check.call(cancel.state.followup_slot == 2, "dash X cancel commits to Crossfade")
	var grab := DJ.hustle_step(hustle, {"grab": true}, data)
	var miss := DJ.hustle_step(grab.state, {"missed": true}, data)
	check.call(miss.state.braking == 20 and miss.grab_miss_ticks == 0, "dash grab miss adds only brake recovery")

static func test_sold_out(check: Callable, data: Dictionary) -> void:
	var area := Rect2i(0, 0, 100, 100)
	var crowd := {}
	for slot in range(8):
		crowd[slot] = Rect2i(10, 10, 10, 10)
	var finale := int(data.ultimate.warning_ticks) + int(data.ultimate.blasts) * int(data.ultimate.trial_gap_ticks)
	for owner in range(8):
		var start := DJ.begin_concert(owner, area, Meter.CAP, true, true)
		start.elapsed = finale
		var event := DJ.concert_tick(start, data, crowd, false)
		check.call(event.sold_out and event.achievement == "Sold Out!"
				and not DJ.concert_tick(event.state, data, crowd, false).sold_out,
				"all seven distinct opponents qualify once without KOs")
		var team := start.duplicate()
		team.opponents &= ~(1 << ((owner + 1) % 8))
		check.call(not DJ.concert_tick(team, data, crowd, false).sold_out, "friendly fire cannot turn ally into opponent")
		var small := start.duplicate()
		small.participants &= ~(1 << ((owner + 1) % 8))
		check.call(not DJ.concert_tick(small, data, crowd, false).sold_out, "requires eight participants")
	var start := DJ.begin_concert(0, area, Meter.CAP, true, true)
	start.elapsed = finale - 1
	for depth in range(4, 8):
		var predicted := replay_finale(start, data, crowd, 0, depth + 1, false)
		var revised := predicted.slice(0, 1)
		revised.append_array(replay_finale(revised.back().state, data, crowd, 1, depth + 1, true))
		check.call(predicted[1].sold_out and not revised[1].sold_out
				and revised == replay_finale(start, data, crowd, 0, depth + 1, true),
				"late finale escape removes achievement at rollback depth %d" % depth)

static func replay_finale(initial: Dictionary, data: Dictionary, crowd: Dictionary,
		first: int, end: int, escape: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, end):
		var contacts := crowd.duplicate()
		if escape and tick == 1:
			contacts.erase(7)
		var event := DJ.concert_tick(state, data, contacts, false)
		history.append(event)
		state = event.state
	return history
