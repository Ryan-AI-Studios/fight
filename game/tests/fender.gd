extends RefCounted

const Fender = preload("res://simulation/fender.gd")
const Meter = preload("res://simulation/showmanship.gd")

static func run(check: Callable) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/fender.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	test_crash_landing(check, data)
	test_grand_prix(check, data)
	test_enhancements(check, data)
	check.call(data.air_jumps == 1 and data.redline_levels == 3, "Fender jump and Redline levels")
	var stats: Dictionary = data.relative_to_granite_gus_percent
	check.call(stats.weight == 92 and stats.air_steering == 70, "weight and aerial steering relative to Gus")
	for level in range(4):
		check.call(stats.run_speed_by_level[level] == 90 + level * 20, "running speed level %d" % level)
		for slot in range(1, 23):
			var scale := Fender.attack_scale(slot, level, data)
			var bonus := level * 5 if slot in [2, 6, 10, 21] else 0
			check.call(scale.damage_percent == 100 and scale.knockback_percent == 100 + bonus,
					"Redline level %d changes only approved knockback for slot %d" % [level, slot])
	var start := Fender.initial(1)
	var state := start
	var rev := start
	for tick in range(1, 91):
		state = Fender.advance(state, Fender.Action.RUN, data, 1)
		rev = Fender.advance(rev, Fender.Action.REV, data)
		if tick in [29, 30, 59, 60, 89, 90]:
			check.call(state.level == floori(tick / 30.0), "running level at tick %d" % tick)
		if tick == 45:
			check.call(rev.level == 3 and state.level == 1, "stationary rev builds faster")
	check.call(Fender.advance(state, Fender.Action.RUN, data, 1) == state and state == rev, "Redline cap")
	check.call(Fender.advance(state, Fender.Action.CARRY, data) == state, "carry speed into takeoff")
	for action in [Fender.Action.HIT, Fender.Action.BRAKE]:
		check.call(Fender.advance(state, action, data) == start, "braking and hits clear momentum")
	var turn := Fender.advance(state, Fender.Action.RUN, data, -1)
	var slide := Fender.advance(state, Fender.Action.HAND_BRAKE, data)
	check.call(turn.direction == -1 and turn.level == 0, "normal reversal loses speed")
	check.call(slide.direction == -1 and slide.points == 45, "handbrake preserves half")
	check.call(Fender.advance(slide, Fender.Action.RUN, data, -1).points == 46, "continue in new direction")
	var charge := Fender.begin_charge(state)
	for slot in range(1, 8):
		var impact := Fender.contact(charge, Fender.Contact.RIVAL, slot)
		check.call(impact.hit, "charge reaches rival %d" % slot)
		charge = impact.state
	var wall := Fender.contact(charge, Fender.Contact.WALL)
	var ramp := Fender.contact(wall.state, Fender.Contact.RAMP)
	var shield := Fender.contact(ramp.state, Fender.Contact.SHIELD)
	check.call(wall.state.direction == -1 and not wall.hit, "wall reverses travel")
	check.call(ramp.launch_from_ramp and ramp.state == wall.state, "ramp continues same charge")
	check.call(shield.state == charge and not shield.hit, "shield reverses travel without damage")
	check.call(Fender.attack_scale(10, shield.state.level, data).knockback_percent == 115,
			"Full Throttle keeps its original bonus through rebounds")
	for slot in range(1, 8):
		check.call(not Fender.contact(shield.state, Fender.Contact.RIVAL, slot).hit,
				"rebound cannot repeat hit on rival %d" % slot)
	check.call(Fender.contact(Fender.begin_charge(state), Fender.Contact.RIVAL, 1).hit,
			"new charge can hit the same rival")
	for depth in range(4, 8):
		var first := 11 - depth
		var clean := replay(Fender.begin_charge(state), 1, first)
		var predicted := replay(Fender.begin_charge(state), 1, -1)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay(fixed.back().state, first, first))
		check.call(fixed == clean and predicted.back().hit and not fixed.back().hit,
				"late hit before rebound corrects return contact at depth %d" % depth)
		var expected := replay_run(state, 1, first, data)
		var forecast := replay_run(state, 1, -1, data)
		var corrected := forecast.slice(0, first - 1)
		corrected.append_array(replay_run(corrected.back().state, first, first, data))
		check.call(corrected == expected and forecast.back().scale.knockback_percent == 115
				and corrected.back().scale.knockback_percent == 100,
				"corrected hit removes Redline bonus before next attack at depth %d" % depth)

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	for slot in range(9, 13):
		var base := Fender.special(slot, false, Meter.SEGMENT, data)
		var short := Fender.special(slot, true, Meter.SEGMENT - 1, data)
		var plus := Fender.special(slot, true, 2 * Meter.SEGMENT, data)
		check.call(not base.enhanced and base.meter == Meter.SEGMENT, "ordinary special saves meter %d" % slot)
		check.call(short == Fender.special(slot, false, Meter.SEGMENT - 1, data), "base fallback %d" % slot)
		check.call(plus.enhanced and plus.meter == Meter.SEGMENT, "enhancement spends one segment %d" % slot)
		match slot:
			9:
				var regular := Fender.initial(1)
				var turbo := Fender.initial(1)
				for tick in range(1, 24):
					regular = Fender.advance(regular, base.action, data)
					turbo = Fender.advance(turbo, plus.action, data)
					if tick == 22:
						check.call(turbo.points == 2 * regular.points and turbo.level == 2, "double rev rate")
				check.call(turbo.points == 90 and turbo.level == 3, "Turbocharged caps on tick 23")
				check.call(Fender.advance(turbo, Fender.Action.HIT, data) == Fender.initial(1), "turbo can be interrupted")
			10:
				for move in [base, plus]:
					var duration := 48 if move.enhanced else 36
					check.call(Fender.charge_miss_remaining(move, 0) == duration
							and Fender.charge_miss_remaining(move, duration - 1) == 1
							and Fender.charge_miss_remaining(move, duration) == 0, "charge miss duration %d" % duration)
				for level in range(4):
					var normal := Fender.special(slot, false, Meter.SEGMENT, data, level)
					var nitro := Fender.special(slot, true, Meter.SEGMENT, data, level)
					check.call(normal.travel_width_percent == [200, 250, 300, 350][level]
							and nitro.travel_width_percent == [260, 325, 390, 455][level], "charge reach %d" % level)
					var scale := Fender.attack_scale(slot, level, data, plus.enhanced)
					check.call(scale.knockback_percent == 115 + 5 * level and scale.damage_percent == 100,
							"Nitro adds to Redline at level %d" % level)
				var charge := Fender.begin_charge(Fender.initial(1), plus.enhanced)
				var hit := Fender.contact(charge, Fender.Contact.RIVAL, 3)
				var bounce := Fender.contact(hit.state, Fender.Contact.WALL)
				check.call(bounce.state.enhanced and not Fender.contact(bounce.state, Fender.Contact.RIVAL, 3).hit,
						"Nitro stays enhanced through rebound without a duplicate strike")
			11:
				check.call(base.height_percent == 300 and not base.limited_steering
						and plus.height_percent == 390 and plus.limited_steering, "First Class height and steering")
				check.call(not base.invincible and not plus.invincible and base.damage == 0 and plus.damage == 0,
						"both recoveries are vulnerable and harmless")
			12:
				var full := Fender.initial(1)
				for tick in range(90):
					full = Fender.advance(full, Fender.Action.RUN, data, 1)
				var drift := Fender.advance(full, plus.action, data)
				check.call(base.strike_width_percent == 100 and plus.strike_width_percent == 140 and drift.direction == -1
						and drift.points == 81 and drift.level == 2, "Tokyo Drift keeps 90 percent and widens strike")
				check.call(Fender.advance(drift, plus.action, data).points == 72, "fractional drift points round down")
	for depth in range(4, 8):
		var first := 11 - depth
		var start := {"state": Fender.initial(1), "meter": Meter.SEGMENT, "action": Fender.Action.CARRY}
		var clean := replay_rev(start, 1, first, data)
		var predicted := replay_rev(start, 1, -1, data)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay_rev(fixed.back(), first, first, data))
		check.call(fixed == clean and fixed.back().meter == 0 and fixed.back().state.points == 4 * depth
				and predicted.back().meter == Meter.SEGMENT, "corrected turbo press spends once at depth %d" % depth)

static func replay_rev(initial: Dictionary, first: int, press: int, data: Dictionary) -> Array:
	var history := []
	var current := initial
	for tick in range(first, 11):
		if tick == press:
			var move := Fender.special(9, true, current.meter, data)
			current = {"state": current.state, "meter": move.meter, "action": move.action}
		current = {"state": Fender.advance(current.state, current.action, data),
				"meter": current.meter, "action": current.action}
		history.append(current)
	return history

static func test_crash_landing(check: Callable, data: Dictionary) -> void:
	var dive := Fender.begin_dive()
	var air := Fender.dive_tick(dive, 1, false, false, data)
	check.call(air.state.diving and not air.stuck, "open air cannot trap the horn")
	var impact := Fender.dive_tick(dive, 1, true, false, data)
	check.call(not Fender.dive_tick(impact.state, 2, false, true, data).stuck, "earlier hit avoids trap")
	check.call(not Fender.dive_tick(dive, 2, true, true, data).stuck, "hit on landing avoids trap")
	var state := dive
	for tick in range(10, 48):
		var result := Fender.dive_tick(state, tick, false, true, data)
		check.call(result.stuck == (tick < 46), "horn trap at tick %d including repeated floor contacts" % tick)
		state = result.state
	for depth in range(4, 8):
		var first := 11 - depth
		var clean := replay_dive(dive, 1, first, data)
		var predicted := replay_dive(dive, 1, -1, data)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_dive(corrected.back().state, first, first, data))
		check.call(corrected == clean and predicted.back().stuck and not corrected.back().stuck,
				"late hit clears false horn trap at rollback depth %d" % depth)

static func replay_dive(initial: Dictionary, first: int, hit_tick: int, data: Dictionary) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var result := Fender.dive_tick(state, tick, tick == hit_tick, tick >= 8, data)
		state = result.state
		history.append(result)
	return history

static func test_grand_prix(check: Callable, data: Dictionary) -> void:
	var rivals := 0b11111110
	var history := 0
	var total := 0
	var warning := Fender.grand_prix(0, 1, rivals, 59, data)
	check.call(warning.hits == 0 and warning.damage_per_hit == 0 and warning.history == 0,
			"no early contact in the last tick of countdown")
	for phase in range(5):
		var result := Fender.grand_prix(history, phase, rivals, 59 + phase, data)
		check.call(result.hits == (rivals if phase in [1, 2, 3] else 0), "Grand Prix contacts %d" % phase)
		check.call(result.finish == (rivals if phase == 3 else 0), "only third pass has finishing launch")
		check.call(result.damage_per_hit == [0, 5, 7, 18, 0][phase], "Grand Prix damage %d" % phase)
		total += int(result.damage_per_hit)
		history = result.history
		var repeat := Fender.grand_prix(history, phase, rivals, 60 + phase, data)
		check.call(repeat.hits == 0 and repeat.damage_per_hit == 0, "no repeated hit during a pass")
	check.call(total == 30, "all three passes before combo scaling")
	var early := Fender.grand_prix(0, 3, 0b110, 90, data)
	var late := Fender.grand_prix(early.history, 3, 0b1100, 91, data)
	check.call(late.finish == 0b1000, "a rival entering late can still take the final hit")
	for depth in range(4, 8):
		var first := 11 - depth
		var clean := replay_finish(0, 1, first, data)
		var predicted := replay_finish(0, 1, -1, data)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay_finish(fixed.back().history, first, first, data))
		check.call(fixed == clean and fixed[first - 1].damage_per_hit == 18
				and predicted.back().finish == 2 and fixed.back().finish == 0 and fixed.back().damage_per_hit == 0,
				"earlier Grand Prix hit replaces later damage and launch at depth %d" % depth)

static func replay_finish(mask: int, first: int, earlier: int, data: Dictionary) -> Array:
	var history := []
	for tick in range(first, 11):
		var contacts := 2 if tick == earlier or tick == 10 else 0
		var result := Fender.grand_prix(mask, 3, contacts, 90 + tick, data)
		mask = result.history
		history.append(result)
	return history

static func replay_run(initial: Dictionary, first: int, hit_tick: int, data: Dictionary) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var action := Fender.Action.HIT if tick == hit_tick else Fender.Action.RUN
		state = Fender.advance(state, action, data, 1)
		history.append({"state": state, "scale": Fender.attack_scale(21, state.level, data)})
	return history

static func replay(initial: Dictionary, first: int, early: int) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var result := {"state": state, "hit": false, "launch_from_ramp": false}
		if tick == early or tick == 10:
			result = Fender.contact(state, Fender.Contact.RIVAL, 7)
		elif tick == 8:
			result = Fender.contact(state, Fender.Contact.SHIELD)
		state = result.state
		history.append(result)
	return history
