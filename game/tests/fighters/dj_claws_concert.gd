extends RefCounted

const DJ = preload("res://simulation/dj_claws.gd")
const Meter = preload("res://simulation/showmanship.gd")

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
