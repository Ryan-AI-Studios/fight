extends RefCounted

const Zip = preload("res://simulation/zip.gd")
const Meter = preload("res://simulation/showmanship.gd")

static func run(check: Callable) -> void:
	test_strikes(check)
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/zip.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	test_enhancements(check, data)
	test_express(check, data)
	test_delivery(check, data)
	var fresh := Zip.initial(data)
	check.call(fresh.wall_ticks == 120 and fresh.jumps == 2, "Zip starts with two seconds and two air jumps")
	var state := fresh
	for tick in range(120):
		state = Zip.advance(state, Zip.Action.CLING, data, true).state
		if tick == 59:
			var kick := Zip.advance(state, Zip.Action.KICK, data, true)
			check.call(kick.kick_attack_available and not kick.state.clinging, "kick allows immediate aerial")
			check.call(kick.state.wall_ticks == 60 and kick.state.jumps == 2, "kick preserves remaining resources")
			state = kick.state
	check.call(state.clinging and state.wall_ticks == 0, "last climbing tick works across two walls")
	var drop := Zip.advance(state, Zip.Action.CLING, data, true)
	check.call(not drop.state.clinging and drop.state.wall_ticks == 0, "no tick 121")
	check.call(not Zip.advance(drop.state, Zip.Action.KICK, data, true).kick_attack_available,
			"exhausted reattachment grants no kick")
	var cling := Zip.advance(fresh, Zip.Action.CLING, data, true)
	check.call(not Zip.advance(cling.state, Zip.Action.HIT, data, true).state.clinging, "hit interrupts climb")
	check.call(not Zip.advance(cling.state, Zip.Action.CLING, data, false).state.clinging, "broken wall releases Zip")
	check.call(not Zip.advance(cling.state, Zip.Action.KICK, data, false).kick_attack_available, "no kick from lost wall")
	state = drop.state
	for attempt in range(3):
		var jump := Zip.advance(state, Zip.Action.AIR_JUMP, data)
		check.call(jump.jumped == (attempt < 2), "air jump attempt %d" % (attempt + 1))
		state = jump.state
	for reachable in [true, false]:
		var rise := Zip.advance(state, Zip.Action.RECOVER, data, false, reachable)
		check.call(rise.route == (Zip.Recovery.TONGUE if reachable else Zip.Recovery.LEAP), "tongue or fallback leap")
		check.call(Zip.advance(rise.state, Zip.Action.RECOVER, data, false, true).route == Zip.Recovery.NONE,
				"both routes spend the same recovery")
		var ledge := Zip.advance(rise.state, Zip.Action.CATCH_LEDGE, data)
		check.call(ledge.state.recovery_ready and ledge.state.jumps == 0 and ledge.state.wall_ticks == 0,
				"ledge restores recovery alone")
		check.call(Zip.advance(ledge.state, Zip.Action.LAND, data).state == fresh, "landing restores all options")
	for depth in range(4, 8):
		var first := 11 - depth
		var clean := replay(fresh, 1, first, data)
		var predicted := replay(fresh, 1, -1, data)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay(fixed.back().state, first, first, data))
		check.call(fixed == clean and predicted.back().kick_attack_available and not fixed.back().kick_attack_available,
				"corrected wall collapse cancels kick at depth %d" % depth)

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	for slot in range(9, 13):
		var base := Zip.special(slot, false, Meter.SEGMENT, data)
		var short := Zip.special(slot, true, Meter.SEGMENT - 1, data)
		var plus := Zip.special(slot, true, Meter.SEGMENT, data)
		check.call(not base.enhanced and base.meter == Meter.SEGMENT, "Zip saves meter %d" % slot)
		check.call(short == Zip.special(slot, false, Meter.SEGMENT - 1, data), "Zip fallback %d" % slot)
		check.call(plus.enhanced and plus.meter == 0 and Zip.special(slot, true, 2 * Meter.SEGMENT, data).meter
				== Meter.SEGMENT, "one segment upgrades Zip slot %d" % slot)
		match slot:
			9:
				check.call(base.reach_width_percent == 150 and plus.reach_width_percent == 225
						and plus.pull_width_percent == 50, "Registered Mail reach and pull")
				check.call(base.damage == 7 and plus.damage == 7, "glove damage stays fixed")
				check.call(Zip.retract_glove(base, 6, 0) == 0 and Zip.retract_glove(plus, 6, 2) == 4,
						"only upgraded retraction pulls unshielded rivals")
			10:
				check.call(base.travel_width_percent == 300 and plus.travel_width_percent == 405, "Fast Track distance")
				check.call(base.miss_ticks == 24 and plus.miss_ticks == 24 and base.damage == 8 and plus.damage == 8,
						"Express Lane and Fast Track share damage and miss penalty")
				var dash := Zip.begin_express(Zip.initial(data), 1, plus.enhanced)
				var hit := Zip.express_tick(dash, 20, 2, 0, false, data)
				for delay in range(1, 20):
					var turn := Zip.express_tick(hit.state, 20 + delay, 4, 0, true, data)
					check.call(turn.turned == (delay <= 18), "Fast Track delay %d" % delay)
					if turn.turned:
						var again := Zip.express_tick(turn.state, 21 + delay, 8, 0, true, data)
						check.call(turn.hits == 0 and not again.turned and again.hits == 0,
								"one harmless Fast Track reversal")
				check.call(Zip.begin_express(hit.state, 1) == Zip.begin_express(Zip.initial(data), 1),
						"Fast Track expires before the next dash")
				for depth in range(4, 8):
					var first := 11 - depth
					var predicted := replay_express(dash, 1, first, false, data)
					var clean := replay_express(dash, 1, first, true, data)
					var fixed := predicted.slice(0, first - 1)
					fixed.append_array(replay_express(fixed.back().state, first, first, true, data))
					check.call(fixed == clean and predicted.back().turned and not fixed.back().turned,
							"shield correction denies Fast Track at depth %d" % depth)
			11:
				check.call(base.reach_height_percent == 350 and base.leap_height_percent == 200
						and plus.reach_height_percent == 490 and plus.leap_height_percent == 250, "tongue reach and leap")
				check.call(base.damage == 0 and plus.damage == 0 and not base.invincible and not plus.invincible,
						"both recoveries leave Zip vulnerable and deal no damage")
				check.call(not Zip.adjust_recovery(plus, Zip.Recovery.NONE).adjusted, "no steering outside recovery")
				for route in [Zip.Recovery.TONGUE, Zip.Recovery.LEAP]:
					var steer := Zip.adjust_recovery(plus, route)
					check.call(steer.adjusted and not Zip.adjust_recovery(steer.move, route).adjusted
							and not Zip.adjust_recovery(base, route).adjusted, "one upgraded steering input per recovery")
			12:
				check.call(base.decoys == 1 and plus.decoys == 2, "Change of Address leaves two decoys")
				for move in [base, plus]:
					for offset in range(6):
						var escape := Zip.evade(move, offset, false)
						check.call(escape.evaded and escape.exit_width_percent == (150 if move.enhanced else 100)
								and escape.recovery_ticks == (12 if move.enhanced else 16), "evade tick %d" % offset)
					for failure in [Zip.evade(move, 0, true), Zip.evade(move, -1, false), Zip.evade(move, 6, false)]:
						check.call(not failure.evaded and failure.exit_width_percent == 0 and failure.recovery_ticks == 32,
								"no evasion benefit against grabs or poor timing")

static func test_express(check: Callable, data: Dictionary) -> void:
	var fresh := Zip.initial(data)
	var start := Zip.begin_express(fresh, 1)
	for blocked in [false, true]:
		var miss := Zip.express_tick(start, 20, 2 if blocked else 0, 2 if blocked else 0, false, data)
		var denied := Zip.express_tick(miss.state, 21, 0, 0, true, data)
		check.call(miss.hits == 0 and not denied.turned, "miss or shield alone cannot unlock reversal")
	var hit := Zip.express_tick(start, 20, 6, 4, true, data)
	check.call(hit.hits == 2 and not hit.turned, "only unblocked contact counts and turn follows hit")
	for delay in range(1, 14):
		var attempt := Zip.express_tick(hit.state, 20 + delay, 0, 0, true, data)
		check.call(attempt.turned == (delay <= 12), "Express Lane turn at delay %d" % delay)
	var later := Zip.express_tick(hit.state, 31, 10, 0, false, data)
	check.call(later.hits == 8 and not Zip.express_tick(later.state, 33, 0, 0, true, data).turned,
			"additional rival does not extend first window")
	var fighter := fresh
	for remaining in [2, 1, 0]:
		var dash := Zip.begin_express(fighter, -1)
		var strike := Zip.express_tick(dash, 10, 2, 0, false, data)
		var turn := Zip.express_tick(strike.state, 22, 4, 0, true, data)
		var repeat := Zip.express_tick(turn.state, 23, 0xff, 0, true, data)
		check.call(turn.turned and turn.state.direction == 1 and turn.hits == 0
				and not repeat.turned and repeat.hits == 0, "single harmless reversal")
		check.call(turn.state.jumps == remaining and turn.state.recovery_ready == fighter.recovery_ready,
				"reversal preserves remaining air jumps %d" % remaining)
		fighter = Zip.advance(fighter, Zip.Action.AIR_JUMP, data).state
	var early := Zip.express_tick(hit.state, 21, 0, 0, true, data)
	check.call(not Zip.express_tick(early.state, 22, 2, 0, true, data).turned, "no repeat within window")
	check.call(Zip.begin_express(early.state, 1) == start, "a fresh dash clears old hit and reversal")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_express(start, 1, first, false, data)
		var clean := replay_express(start, 1, first, true, data)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay_express(fixed.back().state, first, first, true, data))
		check.call(fixed == clean and predicted.back().turned and not fixed.back().turned,
				"corrected shield removes predicted reversal at depth %d" % depth)

static func replay_express(initial: Dictionary, first: int, contact_tick: int, blocked: bool, data: Dictionary) -> Array:
	var history := []
	var state := initial
	for tick in range(first, 11):
		var contacts := 2 if tick == contact_tick else 0
		var result := Zip.express_tick(state, tick, contacts, contacts if blocked else 0, tick == 10, data)
		history.append(result)
		state = result.state
	return history

static func test_delivery(check: Callable, data: Dictionary) -> void:
	var rivals := 0b11111110
	for tick in [0, 59]:
		var cue := Zip.delivery(tick, 0, rivals, 0, data)
		check.call(cue.phase == Zip.DeliveryPhase.WARNING and cue.riders == 0
				and cue.damage_per_hit == 0 and cue.finish == 0, "warning is harmless")
	for tick in range(60, 150):
		var belt := Zip.delivery(tick, 0, rivals, 0b110, data)
		check.call(belt.phase == Zip.DeliveryPhase.CONVEYOR and belt.riders == 0b11111000
				and belt.finish == 0 and belt.damage_per_hit == 0, "jump and dodge work on belt tick %d" % tick)
	var parcel := Zip.delivery(150, 0, rivals, 0b1110, data)
	check.call(parcel.finish == 0b11110000 and parcel.damage_per_hit == 26, "damage starts with parcel")
	var linger := Zip.delivery(151, parcel.launched, rivals, 0, data)
	check.call(linger.finish == 0b1110 and linger.launched == rivals, "each of seven rivals launches once")
	var repeat := Zip.delivery(152, linger.launched, rivals, 0, data)
	check.call(repeat.finish == 0 and repeat.damage_per_hit == 0, "no repeated parcel damage")
	var gag := Zip.delivery(153, 0, rivals, 0, data, false)
	check.call(gag.phase == Zip.DeliveryPhase.ADDRESS_CHECK and gag.damage_per_hit == 0, "harmless closing gag")
	for depth in range(4, 8):
		var first := 154 - depth
		var clean := replay_delivery(0, 145, true, data)
		var predicted := replay_delivery(0, 145, false, data)
		var fixed := predicted.slice(0, first - 145)
		fixed.append_array(replay_delivery(fixed.back().launched, first, true, data))
		check.call(fixed == clean and predicted.back().launched == 2 and fixed.back().launched == 0,
				"corrected escape avoids launch at depth %d" % depth)

static func replay_delivery(launched: int, first: int, escaped: bool, data: Dictionary) -> Array:
	var history := []
	for tick in range(first, 154):
		var result := Zip.delivery(tick, launched, 2, 2 if escaped and tick >= 150 else 0, data)
		launched = result.launched
		history.append(result)
	return history

static func test_strikes(check: Callable) -> void:
	var rivals := 0b11111110
	var punch := Zip.strike(Zip.Strike.PUNCH, 0, rivals)
	var stamp := Zip.strike(Zip.Strike.STAMP, 0, rivals)
	check.call(punch.delivered == 0 and stamp.delivered == rivals, "only the stamp marks rivals")
	check.call(Zip.strike(Zip.Strike.PACKING_PEANUTS, 0, rivals).hits == 0
			and Zip.strike(Zip.Strike.SATCHEL, 0, rivals).hits == rivals, "only the bag can strike")
	var knock := Zip.strike(Zip.Strike.KNOCK, 0, rivals)
	var second := Zip.strike(Zip.Strike.KNOCK, knock.history, rivals)
	var slam := Zip.strike(Zip.Strike.DOOR_SLAM, second.history, rivals)
	check.call(knock.hits == 0 and second.hits == 0 and slam.hits == rivals, "two warnings before slam")
	var kick := Zip.strike(Zip.Strike.KICK, 0, 0b110)
	check.call(Zip.strike(Zip.Strike.KICK, kick.history, 0b1100).hits == 0b1000
			and Zip.strike(Zip.Strike.KICK, 0, 0b1100).hits == 0b1100, "only a new kick can hit twice")
	var late := Zip.strike(Zip.Strike.STOMP, 0, rivals)
	var precise := Zip.strike(Zip.Strike.STOMP, 0, rivals, true)
	check.call(late.footprint == rivals and late.meteor == 0 and precise.meteor == rivals,
			"only a precise stomp delivers a meteor")
	for depth in range(4, 8):
		var first := 11 - depth
		var clean := replay_stomp(0, 1, first)
		var predicted := replay_stomp(0, 1, -1)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay_stomp(fixed.back().history, first, first))
		check.call(fixed == clean and predicted.back().meteor == 2 and fixed.back().meteor == 0
				and fixed.back().footprint == 0, "corrected earlier stomp prevents a second hit at depth %d" % depth)

static func replay_stomp(mask: int, first: int, early: int) -> Array:
	var history := []
	for tick in range(first, 11):
		var contacts := 2 if tick == early or tick == 10 else 0
		var result := Zip.strike(Zip.Strike.STOMP, mask, contacts, tick == 10)
		mask = result.history
		history.append(result)
	return history

static func replay(initial: Dictionary, first: int, collapse: int, data: Dictionary) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var wall := collapse < 0 or tick < collapse
		var action := Zip.Action.KICK if tick == 10 else Zip.Action.CLING
		var result := Zip.advance(state, action, data, wall)
		history.append(result)
		state = result.state
	return history
