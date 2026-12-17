extends RefCounted

const Shatter = preload("res://simulation/madame_shatter.gd")

static func run(check: Callable, data: Dictionary) -> void:
	var state := Shatter.initial()
	state = Shatter.place(state, 2, 0, 4, 4000, 0, data)
	check.call(Shatter.active(state.marks[2], 359), "gold mark lasts six seconds")
	check.call(not Shatter.active(state.marks[2], 360), "gold mark expires at six seconds")
	check.call(not Shatter.active(state.marks[2], 10, false), "broken platform removes mark")
	var marked := state
	var broken := Shatter.advance(marked, 1, 0, 0, false, 0, 0, false, false, 0, 0, data)
	check.call(broken.state.marks.is_empty(), "platform loss removes even an idle ring")
	var missing := Shatter.begin_swap(broken.state, 2, 2, false)
	check.call(Shatter.advance(missing, 8, 0, 0, true, 4000, 0, false, false, 0, 0, data).fizzled,
			"reusing a platform slot cannot restore a lost mark")
	state = Shatter.begin_swap(marked, 2, 1, false)
	var waiting := Shatter.advance(state, 6, 0, 0, true, 4000, 0, false, false, 4000, 0, data)
	check.call(not waiting.arrived and waiting.state.move.phase == Shatter.Phase.WINDUP,
			"Shatter remains at origin through frame six")
	var landed := Shatter.advance(waiting.state, 7, 0, 0, true, 4000, 0, false, false, 4000, 0, data)
	check.call(landed.arrived and landed.state.move.x == 4000, "mark arrival on frame seven")
	check.call(landed.state.move.momentum_percent == 25 and landed.state.marks.is_empty(),
			"successful swap slows momentum and consumes mark")
	check.call(landed.state.ready_tick == 52, "successful swap starts 45 tick lockout")
	check.call(Shatter.lash_due(landed.state.move, 12), "separate ribbon lash on frame twelve")
	check.call(not Shatter.lash_due(landed.state.move, 11), "lash has no early hitbox")

	var lash := Shatter.advance(landed.state, 12, 0, 0, true, 4000, 0, false, false, 0, 0, data)
	check.call(lash.lash and not Shatter.lash_due(lash.state.move, 12), "lash fires once")
	check.call(Shatter.place(lash.state, 2, 51, 4, 0, 0, data).marks.is_empty()
			and Shatter.place(lash.state, 2, 52, 4, 0, 0, data).marks.has(2), "new mark after lockout")
	var expired := Shatter.begin_swap(marked, 2, 354, false)
	check.call(Shatter.advance(expired, 360, 0, 0, true, 4000, 0, false, false, 0, 0, data).fizzled,
			"expiry beats the swap even with a valid surface")
	var interrupted := Shatter.advance(state, 7, 0, 0, true, 4000, 0, false, false, 0, 0, data, true)
	check.call(not interrupted.arrived and interrupted.state.marks.has(2), "interrupted vanish preserves the mark")
	var enhanced := Shatter.begin_swap(marked, 2, 1, true)
	var redirected := Shatter.advance(enhanced, 7, 0, 0, true, 6000, 0, false, true,
			5500, 0, data)
	check.call(redirected.arrived and redirected.state.move.x == 5500
			and redirected.state.move.facing_rival, "occupied ring redirects within half a width")
	var too_far_redirect := Shatter.advance(enhanced, 7, 0, 0, true, 6000, 0, false, true,
			5400, 0, data)
	check.call(too_far_redirect.fizzled and too_far_redirect.state.ready_tick == 37,
			"unsafe occupied destination fizzles for 30 ticks")
	var blocked := Shatter.advance(state, 7, 0, 0, true, 4000, 0, true, false,
			4000, 0, data)
	check.call(blocked.fizzled and blocked.state.move.x == 0, "solid wall keeps Shatter at origin")
	var out_of_range := Shatter.advance(state, 7, 0, 0, true, 4001, 0, false, false,
			4001, 0, data)
	check.call(out_of_range.fizzled, "base move fizzles beyond four widths")
	var beyond_enhanced := Shatter.advance(enhanced, 7, 0, 0, true, 6001, 0, false, false,
			6001, 0, data)
	check.call(beyond_enhanced.fizzled, "enhanced move fizzles beyond six widths")

	for depth in range(4, 8):
		var correction_tick := 7
		var last := correction_tick + depth - 1
		var predicted := _replay(state, 1, last, -1, data)
		var corrected := predicted.slice(0, correction_tick - 1)
		corrected.append_array(_replay(corrected.back().state, correction_tick, last, correction_tick, data))
		var expected := _replay(state, 1, last, correction_tick, data)
		check.call(corrected == expected and predicted[6].arrived and corrected[6].fizzled,
				"broken platform reverses arrival at %d ticks" % depth)

static func _replay(start: Dictionary, first: int, last: int, invalid_at: int,
		data: Dictionary) -> Array:
	var history: Array = []
	var state := start
	for tick in range(first, last + 1):
		var valid := invalid_at < 0 or tick < invalid_at
		var result := Shatter.advance(state, tick, 0, 0, valid, 4000, 0, false,
				false, 4000, 0, data)
		history.append(result)
		state = result.state
	return history
