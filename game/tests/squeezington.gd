extends RefCounted

const Walrus = preload("res://simulation/squeezington.gd")
const Meter = preload("res://simulation/showmanship.gd")

static func run(check: Callable) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/sir-squeezington.json").simplify_path()
	var fighter: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var empty := Walrus.initial(int(fighter.flop.armor_ticks))
	for press in range(25, 32):
		var block := Walrus.advance(empty, 30, Walrus.Event.SHIELD_CONTACT, press)
		check.call(block.state.charged == (press >= 26 and press <= 30), "perfect shield press %d" % press)
	check.call(not Walrus.advance(empty, 30, Walrus.Event.PARRY).state.charged, "parry is separate")
	var charged: Dictionary = Walrus.advance(empty, 30, Walrus.Event.SHIELD_CONTACT, 29).state
	check.call(Walrus.advance(charged, 40, Walrus.Event.SHIELD_CONTACT, 39).state == charged,
			"perfect shields never stack")
	check.call(Walrus.advance(charged, 41, Walrus.Event.INTERRUPTED).state == charged,
			"interrupted windup preserves the stored charge")
	var flop := int(fighter.charged_move_slot)
	for slot in range(1, 23):
		var active := Walrus.advance(charged, 45, Walrus.Event.MOVE_ACTIVE, slot)
		check.call(active.boosted == (slot == flop) and active.state.charged == (slot != flop),
				"only the belly flop spends Under Pressure, slot %d" % slot)
	var launch := Walrus.advance(charged, 45, Walrus.Event.MOVE_ACTIVE, flop)
	check.call(launch.boosted and not launch.state.charged, "takeoff spends charge without a hit")
	test_flop(check, charged, launch.state)
	test_enhancements(check, fighter, charged)
	check.call(not Walrus.advance(launch.state, 60, Walrus.Event.MOVE_ACTIVE, flop).boosted,
			"only the next belly flop benefits")
	test_philharmonic(check)
	# Short fixture duration, independent of final attack animation timings.
	var tea: Dictionary = Walrus.advance(empty, 0, Walrus.Event.TEA_START, 10).state
	check.call(not Walrus.advance(tea, 9, Walrus.Event.NONE).state.charged, "wait for the last sip")
	check.call(Walrus.advance(tea, 10, Walrus.Event.NONE).state == charged, "tea fills the same charge")
	var spill := Walrus.advance(tea, 10, Walrus.Event.INTERRUPTED)
	check.call(spill.spilled and spill.state == empty, "interruption beats completion on the same tick")
	var full: Dictionary = Walrus.advance(charged, 0, Walrus.Event.TEA_START, 10).state
	check.call(Walrus.advance(full, 10, Walrus.Event.NONE).state == charged, "tea cannot overfill")
	check.call(Walrus.advance(full, 8, Walrus.Event.INTERRUPTED).state == charged,
			"spilling tea leaves an earlier shield charge intact")
	for depth in range(4, 8):
		var first := 13 - depth
		var clean := replay(tea, 1, first)
		var predicted := replay(tea, 1, -1)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay(fixed.back().state, first, first))
		check.call(fixed == clean and predicted.back().boosted and not fixed.back().boosted,
				"late tea interruption corrects the next flop at rollback depth %d" % depth)

static func test_enhancements(check: Callable, data: Dictionary, charged: Dictionary) -> void:
	var empty := Walrus.initial(int(data.flop.armor_ticks))
	for slot in range(9, 13):
		var base := Walrus.special(slot, false, Meter.SEGMENT, 100, data)
		var short := Walrus.special(slot, true, Meter.SEGMENT - 1, 100, data)
		var plus := Walrus.special(slot, true, 2 * Meter.SEGMENT, 100, data)
		check.call(not base.enhanced and base.meter == Meter.SEGMENT and base.amount == 100,
				"base special holds meter %d" % slot)
		check.call(not short.enhanced and short.meter == Meter.SEGMENT - 1 and short.amount == 100,
				"insufficient meter uses base version %d" % slot)
		check.call(plus.enhanced and plus.meter == Meter.SEGMENT and plus.amount == [140, 100, 125, 60][slot - 9],
				"one segment upgrades special %d" % slot)
		check.call(plus.steering == (slot in [10, 11]), "steering only for enhanced flop and recovery")
	var pull := Walrus.special(9, true, Meter.SEGMENT, int(data.suction_width_percent), data)
	check.call(data.suction_width_percent == 200 and pull.amount == 280, "Grand Concertina pulls from 2.8 widths")
	var rise := Walrus.special(11, true, Meter.SEGMENT, int(data.recovery_height_percent), data)
	check.call(data.recovery_height_percent == 320 and rise.amount == 400 and not data.recovery_invincible,
			"The Hindenbelly reaches four heights with no invincibility")
	var regular := Walrus.special(12, false, Meter.SEGMENT, int(data.tea_ticks), data)
	var sip := Walrus.advance(empty, 0, Walrus.Event.TEA_START, regular.amount)
	check.call(sip.state.tea_due == 60 and not Walrus.advance(sip.state, 59, Walrus.Event.NONE).state.charged,
			"Afternoon Tea takes a full second")
	check.call(Walrus.advance(sip.state, 60, Walrus.Event.NONE).state == charged, "Afternoon Tea grants one")
	check.call(Walrus.advance(sip.state, 60, Walrus.Event.ORDINARY_HIT, 6).state == empty,
			"Afternoon Tea is interruptible on the last sip")
	var high := Walrus.special(12, true, Meter.SEGMENT, int(data.tea_ticks), data)
	var tea := Walrus.advance(empty, 0, Walrus.Event.TEA_START, high.amount)
	check.call(tea.state.tea_due == 36 and not Walrus.advance(tea.state, 35, Walrus.Event.NONE).state.charged,
			"High Tea shortens preparation by 40 percent")
	check.call(Walrus.advance(tea.state, 36, Walrus.Event.NONE).state == charged, "High Tea grants one")
	check.call(Walrus.advance(tea.state, 36, Walrus.Event.ORDINARY_HIT, 6).state == empty,
			"High Tea remains interruptible through the last sip")
	var full := Walrus.advance(charged, 0, Walrus.Event.TEA_START, high.amount)
	check.call(Walrus.advance(full.state, 36, Walrus.Event.NONE).state == charged, "High Tea cannot stack")
	for before in [empty, charged]:
		var taunt := Walrus.advance(before, 0, Walrus.Event.TAUNT)
		check.call(Walrus.advance(taunt.state, 48, Walrus.Event.NONE).state == before,
				"Table for One cannot change Under Pressure")
		for requested in [false, true]:
			var flop := Walrus.special(10, requested, Meter.SEGMENT, 100, data)
			var takeoff := Walrus.advance(before, 1, Walrus.Event.MOVE_ACTIVE, 10)
			var finish := Walrus.flop_finish(0, 0b110, 0b1100, flop.enhanced, takeoff.boosted)
			check.call(finish.direct == 0b110 and finish.wave == (0b1000 if requested and before.charged else 0),
					"only the charged Imperial flop has a wave, with no double hit")
			check.call(takeoff.state.armor == before.charged, "meter alone never adds armor")
	var landed := Walrus.flop_finish(0, 0b110, 0b1100, true, true)
	var later := Walrus.flop_finish(landed.history, 0b1110, 0b11111110, true, true)
	check.call(later.direct == 0 and later.wave == 0b11110000 and later.history == 254,
			"all seven rivals receive at most one finish")
	for depth in range(4, 8):
		var first := 11 - depth
		var clean := replay_flop(0, 1, first)
		var predicted := replay_flop(0, 1, -1)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay_flop(fixed.back().history, first, first))
		check.call(fixed == clean and predicted.back().wave == 6 and fixed.back().wave == 4,
				"late direct contact prevents duplicate wave damage at depth %d" % depth)

static func replay_flop(mask: int, start: int, direct: int) -> Array:
	var history := []
	for tick in range(start, 11):
		var step := Walrus.flop_finish(mask, 2 if tick == direct else 0, 6 if tick == 10 else 0, true, true)
		mask = step.history
		history.append(step)
	return history

static func test_flop(check: Callable, charged: Dictionary, flight: Dictionary) -> void:
	var empty := Walrus.initial(int(charged.armor_ticks))
	var normal := Walrus.advance(empty, 45, Walrus.Event.MOVE_ACTIVE, Walrus.ROYAL_BELLY_FLOP)
	check.call(not normal.state.armor and flight.armor, "only charged takeoff grants armor")
	for tick in range(45, 51):
		check.call(Walrus.advance(flight, tick, Walrus.Event.ORDINARY_HIT, 6).resisted,
				"first strike resisted on forward frame %d" % (tick - 44))
	check.call(Walrus.advance(flight, 51, Walrus.Event.ORDINARY_HIT, 6).interrupted,
			"frame seven is vulnerable even without an explicit armor end")
	check.call(Walrus.advance(flight, 51, Walrus.Event.NONE).state == empty, "unused armor expires")
	check.call(Walrus.advance(normal.state, 46, Walrus.Event.ORDINARY_HIT, 6).interrupted,
			"ordinary belly flop has no protection")
	for event in [Walrus.Event.ORDINARY_HIT, Walrus.Event.HEAVY_HIT, Walrus.Event.GRAB, Walrus.Event.ARMOR_BREAKER]:
		var startup := Walrus.advance(charged, 44, event)
		check.call(startup.interrupted and startup.state == charged, "interruptible windup keeps charge")
		var moving := Walrus.advance(flight, 46, event, 6)
		check.call(moving.interrupted == (event != Walrus.Event.ORDINARY_HIT)
				and moving.state == empty, "only ordinary strike can be resisted in flight")
	var first := Walrus.advance(flight, 46, Walrus.Event.ORDINARY_HIT, 7)
	check.call(first.damage == 7 and first.resisted and not first.interrupted, "armor preserves all damage")
	var second := Walrus.advance(first.state, 46, Walrus.Event.ORDINARY_HIT, 5)
	check.call(second.damage == 5 and second.interrupted, "second same-tick contact interrupts")
	var expired := Walrus.advance(flight, 50, Walrus.Event.ARMOR_END)
	check.call(Walrus.advance(expired.state, 50, Walrus.Event.ORDINARY_HIT, 4).interrupted,
			"no leftover armor after forward window")
	var drinking := Walrus.advance(charged, 20, Walrus.Event.TEA_START, 10)
	for saved in [charged, flight, drinking.state]:
		var lost := Walrus.advance(saved, 60, Walrus.Event.STOCK_LOST)
		check.call(lost.state == empty, "stock loss clears charge, armor and unfinished tea")
	for depth in range(4, 8):
		var first_tick := 11 - depth
		var contact := maxi(5, first_tick)
		var predicted := replay_hits(charged, 1, -1)
		var clean := replay_hits(charged, 1, contact)
		var fixed := predicted.slice(0, first_tick - 1)
		fixed.append_array(replay_hits(fixed.back().state, first_tick, contact))
		check.call(fixed == clean and fixed.back().interrupted and predicted.back().resisted,
				"corrected hit uses the only armor at depth %d" % depth)

# Replay across takeoff and through the last protected tick.
static func replay_hits(initial: Dictionary, first: int, earlier: int) -> Array:
	var history := []
	var state := initial
	for tick in range(first, 11):
		if tick == 5:
			state = Walrus.advance(state, tick, Walrus.Event.MOVE_ACTIVE, Walrus.ROYAL_BELLY_FLOP).state
		var event := Walrus.Event.ORDINARY_HIT if tick == earlier or tick == 10 else Walrus.Event.NONE
		var result := Walrus.advance(state, tick, event, 5)
		history.append(result)
		state = result.state
	return history

static func test_philharmonic(check: Callable) -> void:
	var rivals := 0b11111110
	var windup := Walrus.philharmonic(0, rivals, Walrus.OrganPhase.WINDUP)
	check.call(windup.chord == 0 and windup.finish == 0, "organ warning is harmless")
	var chord := Walrus.philharmonic(0, rivals, Walrus.OrganPhase.CHORD)
	check.call(chord.chord == rivals and chord.launched == 0, "sustained chord leaves the launch available")
	var early := Walrus.philharmonic(chord.launched, 0b1110, Walrus.OrganPhase.SHOCKWAVE)
	var late := Walrus.philharmonic(early.launched, rivals, Walrus.OrganPhase.SHOCKWAVE)
	check.call(early.finish == 0b1110 and late.finish == 0b11110000 and late.launched == rivals,
			"seven rivals get one launch each across the shockwave")
	check.call(Walrus.philharmonic(late.launched, rivals, Walrus.OrganPhase.SHOCKWAVE).finish == 0,
			"lingering contact cannot launch a rival twice")
	var hat := Walrus.philharmonic(0, rivals, Walrus.OrganPhase.HAT_RETURN)
	check.call(hat.chord == 0 and hat.finish == 0, "returning hat is cosmetic")
	for depth in range(4, 8):
		var start := 11 - depth
		var clean := replay_wave(0, 1, start)
		var predicted := replay_wave(0, 1, -1)
		var fixed := predicted.slice(0, start - 1)
		fixed.append_array(replay_wave(fixed.back().launched, start, start))
		check.call(fixed == clean and predicted.back().finish == 0b110 and fixed.back().finish == 0b100,
				"earlier contact prevents duplicate launch after rollback %d" % depth)

static func replay_wave(launched: int, first: int, early_contact: int) -> Array:
	var history := []
	for tick in range(first, 11):
		var contacts := 0b110 if tick == 10 else (0b010 if tick == early_contact else 0)
		var step := Walrus.philharmonic(launched, contacts, Walrus.OrganPhase.SHOCKWAVE)
		launched = step.launched
		history.append(step)
	return history

static func replay(initial: Dictionary, first: int, interrupted: int) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 13):
		var event := Walrus.Event.NONE
		if tick == interrupted:
			event = Walrus.Event.INTERRUPTED
		elif tick == 12:
			event = Walrus.Event.MOVE_ACTIVE
		var result := Walrus.advance(state, tick, event, Walrus.ROYAL_BELLY_FLOP)
		history.append(result)
		state = result.state
	return history
