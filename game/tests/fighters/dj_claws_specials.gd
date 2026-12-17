extends RefCounted

const DJ = preload("res://simulation/dj_claws.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Attack = DJ.Attack

const Combat = preload("res://tests/fighters/dj_claws_combat.gd")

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
		var hit := DJ.reversal(frame, Attack.NORMAL, true, Vector2i.LEFT, false, data, 100, 2, 0, Combat.reference_launch, replay)
		check.call(hit.damage == (13 if frame <= 8 else 0) and hit.launch_hundredths == (12500 if frame <= 8 else 0)
				and hit.miss_recovery == (frame >= 9 and frame <= 38), "Instant Replay active and miss frames")
	var capped := DJ.reversal(8, Attack.AERIAL, true, Vector2i.RIGHT, false, data, 200, 7, 0, Combat.reference_launch, replay)
	check.call(capped.launch_hundredths == 13000 and capped.damage == 13, "same Loading Dock cap on the eighth frame")
	var ordinary_counter := DJ.special(12, data, true, unit - 1)
	var fallback := DJ.reversal(6, Attack.NORMAL, true, Vector2i.LEFT, false, data, 100, 2, 0, Combat.reference_launch, ordinary_counter)
	check.call(fallback.miss_recovery and not fallback.reversed, "underfunded counter closes after frame five")
	for attack in [Attack.GRAB, Attack.PROJECTILE, Attack.HAZARD]:
		check.call(not DJ.reversal(8, attack, true, Vector2i.LEFT, false, data, 50, 2, 0, Combat.reference_launch, replay).reversed,
				"Instant Replay keeps counter exclusions")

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
