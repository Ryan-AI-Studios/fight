extends RefCounted

const Slush = preload("res://simulation/slush.gd")
const Meter = preload("res://simulation/showmanship.gd")
const DECK := Vector2i(-100, 100)

static func run(check: Callable) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/slush.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	test_rinks(check, data)
	test_brain_freeze(check, data)
	test_avalanche(check, data)
	test_enhancements(check, data)
	test_skating(check, data)
	check.call(data.air_jumps == 2 and data.trail_ticks == 240, "Slush has two air jumps and four seconds of ice")
	var strip := Slush.trail(0, 10, 1, DECK, 40, 150, true, data)
	check.call(strip.left == 40 and strip.right == 100, "trail ends at right edge")
	var reverse := Slush.trail(0, 10, 1, DECK, 40, -150, true, data)
	check.call(reverse.left == -100 and reverse.right == 40, "trail ends at left edge")
	check.call(Slush.trail(0, 10, -1, DECK, 40, 50, true, data).is_empty(), "no ice across a gap")
	check.call(Slush.trail(0, 10, 1, DECK, 40, 50, false, data).is_empty(), "walking leaves no ice")
	check.call(Slush.trail(0, 10, 1, DECK, 40, 40, true, data).is_empty(), "stationary input cannot refresh ice")
	var track := Slush.advance([], 10, [1, 2], [strip])
	var owner := Slush.footing(track, 0, 1, 50, true, data)
	var other := Slush.footing(track, 1, 1, 50, true, data)
	check.call(owner.braking_percent > 0 and owner.braking_percent < 100
			and owner.braking_percent == other.braking_percent, "owner and rival both retain reduced braking")
	check.call(owner.sundae_bonus and owner.build_speed and not other.sundae_bonus and not other.build_speed,
			"only the owner gets the kick and skating bonuses")
	check.call(not Slush.footing(track, 0, 1, 50, false, data).build_speed, "speed buildup needs deliberate skating")
	for surface in [-1, 2]:
		var clear := Slush.footing(track, 0, surface, 50, true, data)
		check.call(clear.braking_percent == 100 and not clear.sundae_bonus, "jumping or crossing on another floor")
	check.call(Slush.footing(track, 0, 1, 101, true, data).braking_percent == 100, "no ice past the lip")
	check.call(Slush.advance(track, 249, [1], []).size() == 1, "last tick of trail")
	check.call(Slush.advance(track, 250, [1], []).is_empty(), "expired after 240 ticks")
	var broken := Slush.advance(track, 11, [2], [])
	check.call(Slush.advance(broken, 12, [1, 2], []).is_empty(), "replaced floor has no old ice")
	var additions := []
	for player in range(1, 8):
		additions.append(Slush.trail(player, 11, 1, DECK, 90, 10, true, data))
	var crowded := Slush.advance(track, 11, [1], additions)
	for player in range(8):
		check.call(Slush.footing(crowded, player, 1, 50, true, data) == owner,
				"eight overlapping trails apply one braking penalty to player %d" % player)
	var remaining := Slush.advance(crowded, 250, [1], [])
	check.call(Slush.footing(remaining, 0, 1, 50, true, data) == other, "own strip expires under rivals' ice")
	check.call(track.size() == 1 and crowded.size() == 8, "new layers preserve rewind snapshots")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay(track, 1, -1, data)
		var clean := replay(track, 1, first, data)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay(fixed.back().ice, first, first, data))
		check.call(fixed == clean and predicted.back().footing.sundae_bonus and not fixed.back().footing.sundae_bonus,
				"corrected floor collapse removes Sundae Driver bonus at depth %d" % depth)

static func test_skating(check: Callable, data: Dictionary) -> void:
	var ice := [Slush.rink(0, 0, 1, DECK, 0, data)]
	var own := Slush.footing(ice, 0, 1, 0, true, data)
	var rival := Slush.footing(ice, 1, 1, 0, true, data)
	check.call(own.braking_percent == 50 and rival.braking_percent == 50, "half braking for every skater")
	var ticks := 0
	for tick in range(1, 47):
		var step := Slush.skate(ticks, own, data)
		ticks = step.ticks
		if tick == 44:
			check.call(step.speed_percent < 155, "below cap until 45 continuous ticks")
		if tick >= 45:
			check.call(ticks == 45 and step.speed_percent == 155, "speed capped after three quarters of a second")
	for interrupted in [rival, Slush.footing(ice, 0, 1, 0, false, data), Slush.footing(ice, 0, -1, 0, true, data)]:
		var reset := Slush.skate(ticks, interrupted, data)
		check.call(reset.speed_percent == 125 and reset.ticks == 0, "continuous own-ice skating required")
	for depth in range(4, 8):
		var start := 46 - depth
		var predicted := replay_skate(ice, 35, 36, -1, data)
		var clean := replay_skate(ice, 35, 36, start, data)
		var fixed := predicted.slice(0, start - 36)
		fixed.append_array(replay_skate(ice, fixed.back().ticks, start, start, data))
		check.call(fixed == clean and predicted.back().speed_percent == 155 and fixed.back().ticks == depth - 1,
				"late jump breaks skating buildup at depth %d" % depth)
	for enhanced in [false, true]:
		var normal := Slush.special(10, enhanced, Meter.SEGMENT, data, rival.sundae_bonus)
		var boosted := Slush.special(10, enhanced, Meter.SEGMENT, data, own.sundae_bonus)
		check.call(normal.travel_width_percent == 250 and normal.knockback_percent == 100
				and normal.miss_ticks == 24 and normal.damage == 10, "rival rink gives no kick bonus")
		check.call(boosted.travel_width_percent == 350 and boosted.knockback_percent == 120
				and boosted.miss_ticks == 32 and boosted.damage == 10, "longer stronger kick risks longer miss")

static func replay_skate(ice: Array, ticks: int, first: int, airborne: int, data: Dictionary) -> Array:
	var history := []
	for tick in range(first, 46):
		var ground := Slush.footing(ice, 0, -1 if tick == airborne else 1, 0, true, data)
		var state := Slush.skate(ticks, ground, data)
		history.append(state)
		ticks = state.ticks
	return history

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	for slot in range(9, 13):
		var base := Slush.special(slot, false, Meter.SEGMENT, data)
		var short := Slush.special(slot, true, Meter.SEGMENT - 1, data)
		var plus := Slush.special(slot, true, Meter.SEGMENT, data)
		check.call(not base.enhanced and base.meter == Meter.SEGMENT, "base Slush special %d" % slot)
		check.call(short == Slush.special(slot, false, Meter.SEGMENT - 1, data), "Slush fallback %d" % slot)
		check.call(plus.enhanced and plus.meter == 0 and Slush.special(slot, true, 2 * Meter.SEGMENT, data).meter
				== Meter.SEGMENT, "one segment per upgrade %d" % slot)
		match slot:
			9:
				check.call(base.reach_width_percent == 200 and base.width_percent == 100
						and plus.reach_width_percent == 300 and plus.width_percent == 130, "Polar Vortex range and width")
				check.call(base.damage == 6 and plus.damage == 6, "mist damage unchanged")
				# Both versions route confirmed mist contacts through the same per-target timer.
				var hit := Slush.brain_freeze(-1, 0, true, data)
				check.call(hit.movement_speed_percent == 75 and hit.snowflake_ticks == 90
						and Slush.brain_freeze(hit.slow_until, 209, true, data).immune
						and not Slush.brain_freeze(hit.slow_until, 210, false, data).immune, "shared slowdown and immunity")
			10:
				test_double_dip(check, base, plus)
			11:
				check.call(base.height_percent == 300 and not base.limited_steering
						and plus.height_percent == 405 and plus.limited_steering, "Big Gulp rise and steering")
				check.call(not base.invincible and not plus.invincible and base.damage == 0 and plus.damage == 0,
						"both fountains leave Slush vulnerable and deal zero damage")
			12:
				var floor_span := Vector2i(-500, 500)
				var normal := Slush.rink(0, 0, 1, floor_span, 0, data)
				var wide := Slush.rink(0, 1, 1, floor_span, 0, data, plus.enhanced)
				check.call(base.rink_width_percent == 400 and normal.left == -200 and normal.right == 200
						and plus.rink_width_percent == 600 and wide.left == -300 and wide.right == 300, "rink sizes")
				check.call(base.damage == 6 and base.reach_each_side == 150 and plus.damage == 8
						and plus.reach_each_side == 200, "shockwave damage and reach on each side")
				var ice := Slush.advance([normal], 1, [1], [wide])
				check.call(ice == [wide] and Slush.advance(ice, 480, [1], []) == [wide]
						and Slush.advance(ice, 481, [1], []).is_empty(), "upgrade replaces rink for exactly eight seconds")
				var edge := Slush.rink(1, 2, 1, DECK, 70, data, true)
				var overlap := Slush.advance(ice, 2, [1], [edge])
				check.call(edge.right == 100 and Slush.footing(overlap, 0, 1, 20, true, data)
						== Slush.footing(ice, 0, 1, 20, true, data), "upgraded ice clips and never stacks")
				check.call(Slush.advance(overlap, 3, [], []).is_empty(), "broken platform clears upgraded rinks")
				var replacement := Slush.rink(0, 3, 1, DECK, 0, data)
				check.call(Slush.advance(ice, 3, [1], [replacement]) == [replacement], "base replaces upgraded rink")

static func test_double_dip(check: Callable, base: Dictionary, plus: Dictionary) -> void:
	var single := Slush.kick(base, 0, false, 2, 0)
	check.call(single.finish == 2 and not single.follow_up and Slush.kick(base, single.history, true, 2, 0).hits == 0,
			"base kick finishes immediately")
	for miss in [Slush.kick(plus, 0, false, 0, 0), Slush.kick(plus, 0, false, 2, 2)]:
		check.call(not miss.follow_up and Slush.kick(plus, miss.history, true, 2, 0).hits == 0,
				"miss or shield alone cannot unlock second kick")
	var first := Slush.kick(plus, 0, false, 6, 4)
	check.call(first.hits == 2 and first.follow_up and first.damage_percent == 100 and first.finish == 0,
			"only a clean hit starts Double Dip")
	var later := Slush.kick(plus, first.history, false, 10, 0)
	check.call(later.hits == 8 and not later.follow_up, "extra contacts cannot schedule a third kick")
	var second := Slush.kick(plus, later.history, true, 14, 8)
	check.call(first.damage_per_hit == 10 and second.damage_per_hit == 5, "Double Dip totals 15 damage")
	check.call(second.hits == 6 and second.finish == 6 and second.damage_percent == 50 and not second.follow_up,
			"follow-up rechecks contact and delivers half damage with finishing launch")
	check.call(Slush.kick(plus, second.history, true, 6, 0).damage_percent == 0, "no repeated second hit")
	for depth in range(4, 8):
		var start := 11 - depth
		var clean := replay_kicks(plus, 0, 1, start, true)
		var predicted := replay_kicks(plus, 0, 1, start, false)
		var fixed := predicted.slice(0, start - 1)
		fixed.append_array(replay_kicks(plus, fixed.back().history, start, start, true))
		check.call(fixed == clean and predicted.back().finish == 2 and fixed.back().finish == 0,
				"late shield correction cancels second kick at depth %d" % depth)

static func replay_kicks(move: Dictionary, mask: int, first: int, contact: int, blocked: bool) -> Array:
	var history := []
	for tick in range(first, 11):
		var contacts := 2 if tick == contact or tick == 10 else 0
		var result := Slush.kick(move, mask, tick == 10, contacts, 2 if tick == contact and blocked else 0)
		history.append(result)
		mask = result.history
	return history

static func test_brain_freeze(check: Callable, data: Dictionary) -> void:
	var clear := Slush.brain_freeze(-1, 9, false, data)
	check.call(clear.movement_speed_percent == 100 and not clear.immune, "no initial mist immunity")
	var hit := Slush.brain_freeze(-1, 10, true, data)
	check.call(hit.movement_speed_percent == 75 and hit.snowflake_ticks == 90, "first tick shows full snowflake")
	check.call(Slush.brain_freeze(hit.slow_until, 10, true, data) == hit, "two simultaneous hits cause one slow")
	var last := Slush.brain_freeze(hit.slow_until, 99, true, data)
	check.call(last.snowflake_ticks == 1 and last.movement_speed_percent == 75 and last.slow_until == 100,
			"another Slush cannot extend the last slow tick")
	for tick in [100, 219]:
		var protected := Slush.brain_freeze(last.slow_until, tick, true, data)
		check.call(protected.immune and protected.snowflake_ticks == 0 and protected.movement_speed_percent == 100
				and protected.slow_until == 100, "slowdown immunity at tick %d" % tick)
	check.call(Slush.brain_freeze(last.slow_until, 220, false, data) == clear, "immunity ends after 120 ticks")
	var renewed := Slush.brain_freeze(last.slow_until, 220, true, data)
	check.call(renewed.slow_until == 310 and renewed.movement_speed_percent == 75, "first fresh mist hit")
	var rink := Slush.rink(0, 10, 1, DECK, 0, data)
	var ice := Slush.advance([], 10, [1], [rink])
	var feet := Slush.footing(ice, 1, 1, 0, false, data)
	var air := Slush.footing(ice, 1, -1, 0, false, data)
	check.call(feet.braking_percent == data.ice_braking_percent and air.braking_percent == 100
			and Slush.brain_freeze(hit.slow_until, 11, false, data).movement_speed_percent == 75,
			"jumping clears slippery footing while mist retains its own timer")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_mist(-1, 1, first, data)
		var clean := replay_mist(-1, 1, -1, data)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay_mist(fixed.back().slow_until, first, -1, data))
		check.call(fixed == clean and predicted.back().snowflake_ticks > 0 and fixed.back() == clear,
				"corrected mist miss removes predicted slow and immunity at depth %d" % depth)

static func replay_mist(slow_until: int, first: int, hit_tick: int, data: Dictionary) -> Array:
	var history := []
	for tick in range(first, 11):
		var result := Slush.brain_freeze(slow_until, tick, tick == hit_tick, data)
		history.append(result)
		slow_until = result.slow_until
	return history

static func test_avalanche(check: Callable, data: Dictionary) -> void:
	var history := 0
	var rivals := 0b11111110
	var total := 0
	for elapsed in range(152):
		var wave := Slush.wave_at(elapsed, data)
		var contact := Slush.great_brain_freeze(history, wave, rivals, data)
		var expected := 4 if elapsed in [60, 90, 120] else (16 if elapsed == 150 else 0)
		check.call(contact.damage_per_hit == expected, "ultimate damage on tick %d" % elapsed)
		total += int(contact.damage_per_hit)
		history = contact.history
	check.call(total == 28, "full ultimate including one finishing avalanche")
	history = 0
	for wave in range(6):
		var result := Slush.great_brain_freeze(history, wave, rivals, data)
		check.call(result.hits == (rivals if wave in [1, 2, 3, 4] else 0), "scoop and avalanche contacts %d" % wave)
		check.call(result.launch == (rivals if wave == 4 else 0), "only avalanche delivers final launch")
		history = result.history
		check.call(Slush.great_brain_freeze(history, wave, rivals, data).hits == 0, "one hit per wave")
	var early := Slush.great_brain_freeze(0, 4, 0b110, data)
	var late := Slush.great_brain_freeze(early.history, 4, 0b1100, data)
	check.call(late.launch == 0b1000, "new rival caught late while earlier rival avoids duplicate launch")

static func test_rinks(check: Callable, source: Dictionary) -> void:
	# Use narrow patches on the small test deck so only part of each rink overlaps.
	var data := source.duplicate()
	data.rink_width_percent = 100
	var first := Slush.rink(0, 10, 1, DECK, -80, data)
	var rival := Slush.rink(1, 10, 1, DECK, -40, data)
	var strip := Slush.trail(0, 10, 1, DECK, 10, 50, true, data)
	var original := Slush.advance([], 10, [1, 2], [first, rival, strip])
	check.call(first.left == -100 and first.right == -30, "rink clips at the edge")
	var own := Slush.footing(original, 0, 1, -70, true, data)
	var other := Slush.footing(original, 2, 1, -70, true, data)
	check.call(own.build_speed and own.sundae_bonus and not other.build_speed and not other.sundae_bonus,
			"ice rink grants both bonuses to its owner")
	check.call(own.braking_percent == other.braking_percent and own.braking_percent < 100
			and Slush.footing(original, 0, 1, -95, true, data) == own, "one braking penalty across two rinks")
	check.call(Slush.advance(original, 369, [1], []) == [first, rival], "rinks outlast strips through tick 360")
	check.call(Slush.advance(original, 370, [1], []).is_empty(), "rink expires after six seconds")
	var invalid := Slush.rink(0, 11, -1, DECK, 0, data)
	check.call(Slush.advance(original, 11, [1], [invalid]) == original, "invalid placement keeps old rink")
	var next := Slush.rink(0, 11, 2, DECK, 90, data)
	var moved := Slush.advance(original, 11, [1, 2], [next])
	check.call(moved.size() == 3 and moved.has(next) and moved.has(rival) and moved.has(strip),
			"replacement preserves owner's trail and rival rink")
	check.call(Slush.footing(moved, 0, 1, -70, true, data) == other
			and Slush.footing(moved, 0, 2, 90, true, data) == own, "bonus moves to another platform")
	check.call(Slush.footing(moved, 1, 1, -70, true, data) == own, "rival keeps independent bonus")
	var broken := Slush.advance(moved, 12, [1], [])
	check.call(Slush.advance(broken, 13, [1, 2], []) == [rival, strip], "breaking a floor removes only its rink")
	check.call(original == [first, rival, strip], "replacement leaves earlier snapshot unchanged")
	for depth in range(4, 8):
		var start := 11 - depth
		var predicted := replay_rink(original, 1, -1, data)
		var clean := replay_rink(original, 1, start, data)
		var fixed := predicted.slice(0, start - 1)
		fixed.append_array(replay_rink(fixed.back().ice, start, start, data))
		check.call(fixed == clean and predicted.back().footing.sundae_bonus and not fixed.back().footing.sundae_bonus,
				"late rink replacement corrects kick bonus at depth %d" % depth)

static func replay_rink(initial: Array, first: int, replace_at: int, data: Dictionary) -> Array:
	var history := []
	var ice := initial
	for step in range(first, 11):
		var additions := []
		if step == replace_at:
			additions.append(Slush.rink(0, 10 + step, 2, DECK, 0, data))
		ice = Slush.advance(ice, 10 + step, [1, 2], additions)
		history.append({"ice": ice, "footing": Slush.footing(ice, 0, 1, -70, true, data)})
	return history

static func replay(initial: Array, first: int, collapse: int, data: Dictionary) -> Array:
	var history := []
	var ice := initial
	for step in range(first, 11):
		ice = Slush.advance(ice, 10 + step, [] if step == collapse else [1], [])
		history.append({"ice": ice, "footing": Slush.footing(ice, 0, 1, 50, true, data)})
	return history
