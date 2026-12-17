extends RefCounted

const DJ = preload("res://simulation/dj_claws.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Attack = DJ.Attack
const ANCHOR := Vector2i(240, 30)
const BREAK_TICKS := 6 # Shared defense fixture.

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
