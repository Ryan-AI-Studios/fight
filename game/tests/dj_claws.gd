extends RefCounted

const DJ = preload("res://simulation/dj_claws.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Attack = DJ.Attack
const Release = DJ.Release
const Direction = DJ.Direction
const ANCHOR := Vector2i(240, 30)
const BREAK_TICKS := 6 # Shared defense fixture.

const Combat = preload("res://tests/fighters/dj_claws_combat.gd")
const Specials = preload("res://tests/fighters/dj_claws_specials.gd")
const Concert = preload("res://tests/fighters/dj_claws_concert.gd")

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
	Concert.test_concert(check, data)
	test_controls(check, data)
	test_escape(check, data)
	Combat.test_normals(check, data)
	Specials.test_specials(check, data)
	Combat.test_damage_proposal(check, data)
	Concert.test_sold_out(check, data)
	test_balance(check, data)
	Specials.test_hustle(check, data)
	Specials.test_enhancements(check, data)
	Specials.test_fishing(check, data)
	Combat.test_counter(check, data)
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
		var event := DJ.reversal(frame, attack, true, incoming, used, data, 200, 2, 0, Combat.reference_launch)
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
