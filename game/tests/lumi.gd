extends RefCounted

const Lumi = preload("res://simulation/lumi.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Action = Lumi.Action
const Spotlight = preload("res://simulation/spotlight.gd")

static func run(check: Callable) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/lumi.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var fresh := Lumi.initial(data)
	var state := fresh
	for index in range(4):
		var jump := Lumi.step(state, data, Action.AIR_JUMP, true, Vector2i.ZERO)
		state = jump.state
		check.call(jump.jump_height_percent == (55 if index < 3 else 0)
				and Lumi.cues(state, data).lit_marks == maxi(0, 2 - index) and state.hover_ticks == 90,
				"equal flap and remaining antenna marks on attempt %d" % (index + 1))
	var rise := Lumi.step(state, data, Action.FREE, true, Vector2i(100, 1))
	var top := Lumi.step(state, data, Action.FREE, true, Vector2i(100, 0))
	check.call(rise.state == state and top.state == state, "a new hover begins only on descent")
	for tick in range(1, 91):
		var hover := Lumi.step(state, data, Action.FREE, true, Vector2i(-100, -10 if tick == 1 else 0))
		state = hover.state
		check.call(state.hovering and state.hover_ticks == 90 - tick and not hover.invincible
				and hover.motion == Vector2i(-50, 0), "hold altitude with half lateral movement tick %d" % tick)
	var empty := Lumi.cues(state, data)
	check.call(empty.glow_percent == 0 and empty.lit_marks == 0 and empty.outline_visible,
			"exhaustion never hides the outline")
	var fall := Lumi.step(state, data, Action.FREE, true, Vector2i(100, -12))
	check.call(not fall.state.hovering and fall.motion == Vector2i(100, -12), "normal fall resumes on tick 91")
	var ledge := Lumi.step(fall.state, data, Action.CATCH_LEDGE, true, Vector2i.ZERO)
	check.call(ledge.state == fall.state, "ledge cannot restore jumps or hover")
	check.call(Lumi.step(ledge.state, data, Action.LAND, true, Vector2i.ZERO).state == fresh,
			"landing restores all jumps and hover")
	state = fresh
	for tick in range(45):
		state = Lumi.step(state, data, Action.FREE, true, Vector2i(100, -8)).state
	var half := Lumi.cues(state, data)
	check.call(half.glow_percent == 50 and half.lit_marks == 3, "abdomen and antennae report independent supplies")
	var pause := Lumi.step(state, data, Action.FREE, false, Vector2i(100, -8))
	check.call(not pause.state.hovering and pause.state.hover_ticks == 45 and pause.motion == Vector2i(100, -8),
			"release pauses the clock")
	var jump := Lumi.step(pause.state, data, Action.AIR_JUMP, true, Vector2i.ZERO)
	var resumed := Lumi.step(jump.state, data, Action.FREE, true, Vector2i(100, -8))
	check.call(resumed.state.hover_ticks == 44 and resumed.motion == Vector2i(50, 0)
			and resumed.state.jumps == 2, "a jump cannot reset the shared allowance")
	var busy := Lumi.step(resumed.state, data, Action.BUSY, true, Vector2i(90, -15))
	check.call(not busy.state.hovering and busy.state.hover_ticks == 44 and busy.motion == Vector2i(90, -15),
			"holding jump cannot override an interruption")
	check.call(fresh == Lumi.initial(data), "earlier snapshots remain unchanged")
	test_warning(check)
	test_controls(check, data)
	test_attacks(check, data)
	test_specials(check, data)
	test_balance(check, data)
	test_enhancements(check, data)
	test_targeting(check, data)
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay(fresh, data, 1, -1)
		var clean := replay(fresh, data, 1, first)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay(corrected.back().state, data, first, first))
		check.call(predicted.back().state.hover_ticks == 80 and corrected.back().state.hover_ticks == 81
				and corrected == clean, "late hover release corrects movement and cues at depth %d" % depth)

static func test_controls(check: Callable, data: Dictionary) -> void:
	var fall := Vector2i(80, -10)
	var fresh := Lumi.controls(data)
	var takeoff := Lumi.control_tick(fresh, data, Action.BUSY, true, false, Vector2i(80, 10))
	var top := Lumi.control_tick(takeoff.state, data, Action.FREE, true, false, Vector2i(80, 0))
	var hover := Lumi.control_tick(top.state, data, Action.FREE, true, false, fall)
	check.call(not top.state.flight.hovering and hover.state.flight.hovering and hover.state.flight.jumps == 3,
			"holding jump starts hover on descent without spending an air jump")
	var attack := Lumi.control_tick(hover.state, data, Action.ATTACK, true, false, fall)
	var busy := Lumi.control_tick(attack.state, data, Action.BUSY, true, false, fall)
	check.call(attack.attack and not attack.state.flight.hovering and busy.state.flight.hover_ticks == 89,
			"immediate attack pauses the allowance through recovery")
	var rising := Lumi.control_tick(busy.state, data, Action.FREE, true, false, Vector2i(80, 10))
	var resumed := Lumi.control_tick(rising.state, data, Action.FREE, true, false, fall)
	check.call(not rising.state.flight.hovering and resumed.state.flight.hovering
			and resumed.state.flight.hover_ticks == 88 and resumed.state.flight.jumps == 3,
			"held jump resumes on first free descent after an attack")
	var released := Lumi.control_tick(busy.state, data, Action.FREE, false, false, fall)
	check.call(not released.state.flight.hovering and released.motion == fall, "release prevents auto-resume")
	var only := Lumi.control_tick(released.state, data, Action.FREE, false, true, fall)
	check.call(only.state.flight.hovering and only.state.flight.jumps == 3 and only.motion == Vector2i(40, 0),
			"Hover Only never spends an available jump")
	var state: Dictionary = released.state
	for remaining in [2, 1, 0]:
		var jump := Lumi.control_tick(state, data, Action.FREE, true, false, fall)
		check.call(jump.jump_height_percent == 55 and jump.state.flight.jumps == remaining
				and not jump.state.flight.hovering, "fresh jump spends exactly one flap")
		state = Lumi.control_tick(jump.state, data, Action.FREE, false, false, fall).state
	var empty := Lumi.control_tick(state, data, Action.FREE, true, false, fall)
	check.call(empty.state.flight.hovering and empty.state.flight.jumps == 0, "can hover with no jumps")
	var last := Lumi.controls(data)
	last.flight.hover_ticks = 1
	var spent := Lumi.control_tick(last, data, Action.FREE, false, true, fall)
	var strike := Lumi.control_tick(spent.state, data, Action.ATTACK, false, true, fall)
	var after := Lumi.control_tick(strike.state, data, Action.FREE, false, true, fall)
	check.call(not after.state.flight.hovering and after.state.flight.hover_ticks == 0,
			"attack cannot restore the last hover tick")

static func test_attacks(check: Callable, data: Dictionary) -> void:
	var touch := Lumi.light_touch(0b110, 0b1100, data)
	check.call(touch.hits == 6 and touch.strong_launch == 4 and touch.tip_knockback_percent == 120
			and touch.damage == 7, "only a confirmed antenna tip launches harder")
	var surfaces := {1: {"left": -100, "right": 100, "y": 0}}
	var feet := Vector2i(10, 80)
	var flight := {"jumps": 1, "hover_ticks": 34, "hovering": true}
	var star := Lumi.begin_star(flight)
	var candidates := {1: 10, 2: 10, 3: -140, 4: 160, 5: 20, 6: 35, 7: 70}
	for tick in range(18):
		var windup := Lumi.star_tick(star, data, feet, surfaces, 0xfe, true, candidates)
		check.call(windup.warning.outline == "butterfly" and not windup.direct and not windup.burst
				and not star.flight.hovering and flight.hovering, "harmless butterfly tick %d" % tick)
		star = windup.state
	var probe := star
	for frame in range(1, 7):
		var hit := Lumi.star_tick(probe, data, feet, surfaces, 2, true, {1: 10})
		check.call(hit.direct_damage == 15 and hit.meteor == (2 if frame <= 5 else 0)
				and not hit.burst and hit.burst_damage == 0, "direct priority on descent frame %d" % frame)
		probe = Lumi.star_tick(probe, data, feet, surfaces, 0, false, {}).state
	var direct := Lumi.star_tick(star, data, feet, surfaces, 6, false, candidates)
	check.call(direct.warning.is_empty() and direct.direct == 6 and direct.meteor == 6 and direct.burst == 0,
			"first descent frame meteors and open air produces no burst")
	var impact := Lumi.star_tick(direct.state, data, feet, surfaces, 6, true, candidates)
	check.call(impact.direct == 0 and impact.burst == 0xf8 and impact.burst_damage == 5
			and impact.state.phase == Lumi.Dive.DONE,
			"seven rivals split between descent and landing without duplicate hits")
	var repeated := Lumi.star_tick(impact.state, data, feet, surfaces, 0, true, candidates)
	check.call(not repeated.burst and repeated.state.flight.hover_ticks == 34 and repeated.state.flight.jumps == 1,
			"the burst cannot repeat or refill flight")
	var miss := Lumi.star_tick(star, data, feet, surfaces, 0, true, {1: -141, 2: 161})
	var state: Dictionary = miss.state
	check.call(state.phase == Lumi.Dive.RECOVERY and state.remaining == 30, "empty floor miss costs 30 frames")
	for elapsed in range(1, 31):
		var result := Lumi.star_tick(state, data, feet, surfaces, 0xfe, true, candidates)
		state = result.state
		check.call(state.remaining == 30 - elapsed and not result.direct and not result.burst
				and state.phase == (Lumi.Dive.DONE if elapsed == 30 else Lumi.Dive.RECOVERY),
				"vulnerable dive recovery tick %d" % elapsed)
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_star(star, data, 1, first, false)
		var clean := replay_star(star, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_star(corrected.back().state, data, first, first, true))
		check.call(corrected == clean and predicted.back().state.phase == Lumi.Dive.RECOVERY
				and corrected[first - 1].burst == 2 and corrected.back().state.phase == Lumi.Dive.DONE,
				"late burst contact replaces predicted miss at depth %d" % depth)

static func replay_star(initial: Dictionary, data: Dictionary, first: int, landing: int, caught: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var nearby := {1: 150} if caught and tick == landing else {}
		var result := Lumi.star_tick(state, data, Vector2i.ZERO, {}, 0, tick >= landing, nearby)
		history.append(result)
		state = result.state
	return history

static func test_balance(check: Callable, data: Dictionary) -> void:
	var dash := Lumi.blind_panic(false, data)
	var miss := Lumi.blind_panic(true, data)
	check.call(dash.damage == 9 and dash.diagonal_up and not dash.miss_ticks
			and miss.damage == 0 and not miss.diagonal_up and miss.miss_ticks == 22, "Blind Panic timing")
	check.call(data.target_hold_ticks == 4 and data.lantern_pulse_ticks == 12 and data.lantern_target_range == 300,
			"target hold, detonation pulse and lantern reach")
	for upgrade in [false, true]:
		var dash_move := Lumi.special(10, data, upgrade, Meter.SEGMENT)
		var rise := Lumi.special(11, data, upgrade, Meter.SEGMENT)
		var counter := Lumi.special(12, data, upgrade, Meter.SEGMENT)
		check.call(dash_move.damage == 9 and dash_move.travel_width_percent == (260 if upgrade else 200),
				"ordinary travel and enhanced travel")
		check.call(rise.rise_units == (47250 if upgrade else 35000) and rise.damage == 0
				and rise.arrival_damage == (6 if upgrade else 0), "only High Beams arrival deals damage")
		var final_frame := 10 if upgrade else 8
		check.call(counter.active_ticks == final_frame and counter.damage == 13, "counter timing and damage")
		for offset in range(32):
			check.call(Lumi.counter_recovering(final_frame + offset, counter) == (offset > 0 and offset <= 30),
					"counter recovery boundary %d" % offset)
	var history := 0
	var totals := [0, 0, 0, 0, 0, 0, 0, 0]
	for tick in range(181):
		# Rival 1 is hit only by the shockwave. Rival 2 dodges the second lamp.
		var contacts := 0xfe if tick == 150 else (0xf8 if tick == 90 else 0xfc)
		var event := Lumi.lights_tick(history, tick, contacts, data)
		history = event.history
		var damage := 4 if tick in [60, 90, 120] else (18 if tick == 150 else 0)
		check.call(event.damage_per_hit == damage and event.diagonal_launch == (0xfe if tick == 150 else 0),
				"lamp and chandelier timing %d" % tick)
		for slot in range(8):
			if event.hits & (1 << slot):
				totals[slot] += event.damage_per_hit
	check.call(totals == [0, 18, 26, 30, 30, 30, 30, 30], "Lumi ultimate caps at 30 per rival")
	for depth in range(4, 8):
		var first := 91 - depth
		var predicted := replay_lights(0, data, 60, false)
		var clean := replay_lights(0, data, 60, true)
		var corrected := predicted.slice(0, first - 60)
		corrected.append_array(replay_lights(corrected.back().history, data, first, true))
		check.call(corrected == clean and predicted.back().damage_per_hit == 4 and not corrected.back().hits,
				"late sidestep avoids the second lamp at depth %d" % depth)

static func replay_lights(history: int, data: Dictionary, first: int, evade: bool) -> Array:
	var events := []
	for tick in range(first, 91):
		var event := Lumi.lights_tick(history, tick, 0 if evade and tick == 90 else 2, data)
		history = event.history
		events.append(event)
	return events

static func test_specials(check: Callable, data: Dictionary) -> void:
	var rise := Lumi.special(11, data, false, 0)
	check.call(not rise.improved_steering and not rise.invincible and not rise.arrival_burst, "base recovery")
	var counter := Lumi.special(12, data, false, 0)
	var last := int(data.counter_ticks)
	check.call(not Lumi.bump(0, Lumi.Contact.STRIKE, counter) and Lumi.bump(1, Lumi.Contact.STRIKE, counter)
			and Lumi.bump(last, Lumi.Contact.STRIKE, counter) and not Lumi.bump(last + 1, Lumi.Contact.STRIKE, counter),
			"counter catches only active frames")
	for kind in [Lumi.Contact.GRAB, Lumi.Contact.HAZARD]:
		check.call(not Lumi.bump(1, kind, counter), "grabs and hazards bypass the light burst")
	var lamps := {}
	for slot in range(8):
		lamps = Lumi.lantern_tick(lamps, data, slot, 0, {"neutral": Vector2i(slot, 0)}).lamps
	check.call(lamps.size() == 8 and lamps[0].expiry == 240, "eight independent four-second lanterns")
	var origin := Vector2i.ZERO
	var input := {"redirect": Vector2i(3, 0), "contacts": 0xff}
	var locked := Lumi.lantern_tick(lamps, data, 0, 20, input, false)
	check.call(locked.lamps == lamps and locked.hazard_hits == 0, "disabled friendly redirects preserve lantern")
	var redirected := Lumi.lantern_tick(lamps, data, 0, 20, input)
	check.call(redirected.hazard_hits == 0xfe and redirected.contact_damage == 4 and redirected.lamps[0].expiry == 240
			and Lumi.lantern_position(redirected.lamps[0], 24) == Vector2i(12, 0),
			"moving hazard excludes owner and keeps original expiry")
	var again := Lumi.lantern_tick(redirected.lamps, data, 0, 24, {"redirect": Vector2i.LEFT, "contacts": 6})
	check.call(again.hazard_hits == 0 and again.contact_damage == 0 and Lumi.lantern_position(again.lamps[0], 25) == Vector2i(11, 0)
			and again.lamps[0].expiry == 240, "new direction preserves position and hit history")
	var pulse := Lumi.lantern_tick(redirected.lamps, data, 0, 21, {"neutral": origin})
	var due := 21 + int(data.lantern_pulse_ticks)
	check.call(pulse.lamps.size() == 8 and pulse.pulse and pulse.lamps[0].detonate == due,
			"owner can trigger moving lantern without placing a second one")
	var repeat := Lumi.lantern_tick(pulse.lamps, data, 0, due - 1, {"neutral": origin})
	check.call(repeat.pulse and repeat.burst == Lumi.Burst.NONE and repeat.lamps[0].detonate == due,
			"pulse lasts through last warning tick")
	var burst := Lumi.lantern_tick(repeat.lamps, data, 0, due, {})
	check.call(burst.burst == Lumi.Burst.UPWARD and burst.burst_damage == 10 and not burst.lamps.has(0) and burst.lamps.size() == 7
			and burst.position == Vector2i((due - 20) * 3, 0), "single upward blast at current position")
	var destroyed := Lumi.lantern_tick(repeat.lamps, data, 0, due, {"destroyed": true}, false)
	check.call(destroyed.burst == Lumi.Burst.NONE and not destroyed.lamps.has(0),
			"enemy strike wins even with friendly redirects off")
	var late := Lumi.lantern_tick(again.lamps, data, 0, 239, {"neutral": origin})
	var expired := Lumi.lantern_tick(late.lamps, data, 0, 240, {})
	check.call(not late.pulse and late.lamps.has(0) and not expired.lamps.has(0)
			and expired.burst == Lumi.Burst.NONE, "expiry never extends to fit a late pulse")
	var edge := Vector2i(0, int(data.lantern_target_range))
	var target := Lumi.flame_target(lamps, 0, 10, edge, data, true)
	check.call(target.target == origin and Lumi.flame_target(lamps, 0, 10, edge + Vector2i(0, 1), data, true).is_empty()
			and Lumi.flame_target(lamps, 0, 10, edge, data, false).is_empty()
			and Lumi.flame_target(lamps, 0, 240, origin, data, true).is_empty(), "optional seek and inclusive range")
	var contact := Lumi.lantern_tick(lamps, data, 0, 12, {"arrival": target})
	check.call(contact.burst == Lumi.Burst.ARRIVAL and contact.burst_damage == 6 and not contact.lamps.has(0)
			and contact.lamps[1] == lamps[1], "arrival consumes only own lantern")
	var replacement := Lumi.lantern_tick(contact.lamps, data, 0, 13, {"neutral": origin})
	check.call(Lumi.lantern_tick(replacement.lamps, data, 0, 14, {"arrival": target}).burst == Lumi.Burst.NONE
			and Lumi.lantern_tick(redirected.lamps, data, 0, 21, {"arrival": target}).burst == Lumi.Burst.NONE,
			"stale target cannot consume replacement or redirected lantern")
	check.call(lamps[0].velocity == Vector2i.ZERO and lamps[0].detonate == -1, "earlier snapshots preserved")
	for depth in range(4, 8):
		var first := due + 1 - depth
		var predicted := replay_lantern(pulse.lamps, data, 22, due, -1)
		var clean := replay_lantern(pulse.lamps, data, 22, due, first)
		var corrected := predicted.slice(0, first - 22)
		corrected.append_array(replay_lantern(corrected.back().lamps, data, first, due, first))
		check.call(corrected == clean and predicted.back().burst == Lumi.Burst.UPWARD
				and corrected.back().burst == Lumi.Burst.NONE, "late strike cancels blast at depth %d" % depth)

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	var unit := Meter.SEGMENT
	for slot in range(9, 13):
		var paid := Lumi.special(slot, data, true, unit + 1)
		check.call(paid.enhanced and paid.meter == 1, "one segment at startup for Lumi %d" % slot)
		check.call(Lumi.special(slot, data, true, unit - 1) == Lumi.special(slot, data, false, unit - 1),
				"insufficient meter keeps base action %d" % slot)
	var place := {"neutral": Vector2i.ZERO, "enhance": true, "meter": unit * 2}
	var first := Lumi.lantern_tick({}, data, 0, 0, place)
	check.call(first.meter == unit and first.lamps[0].expiry == 360, "six-second enhanced lifetime")
	var pulse := Lumi.lantern_tick(first.lamps, data, 0, 250, place)
	var sent := Lumi.lantern_tick(pulse.lamps, data, 0, 251, {"redirect": Vector2i.RIGHT})
	var explosion := Lumi.lantern_tick(sent.lamps, data, 0, pulse.lamps[0].detonate, {})
	check.call(pulse.pulse and pulse.meter == 2 * unit and sent.lamps.size() == 1
			and sent.lamps[0].expiry == 360 and explosion.radius_percent == 140,
			"no second charge and redirect preserves enhanced detonation")
	var rise := Lumi.special(11, data, true, unit)
	check.call(rise.rise_units == 47250 and rise.arrival_damage == 6 and rise.improved_steering and rise.arrival_burst
			and not rise.invincible, "High Beams rises higher but remains vulnerable")
	var counter := Lumi.special(12, data, true, unit)
	var last := int(data.counter_ticks) + 2
	check.call(counter.radius_percent == 135 and counter.knockback_percent == 115
			and Lumi.bump(last, Lumi.Contact.STRIKE, counter) and not Lumi.bump(last + 1, Lumi.Contact.STRIKE, counter)
			and not Lumi.bump(last, Lumi.Contact.GRAB, counter), "Night Terror still loses to grabs")
	var history := 0
	for phase in range(-1, 5):
		var hit := Lumi.lights(history, phase, 0xfe, data)
		var repeated := Lumi.lights(hit.history, phase, 0xfe, data)
		check.call(hit.hits == (0xfe if phase in range(4) else 0) and repeated.hits == 0
				and hit.shockwave == (0xfe if phase == 3 else 0), "lamp and shockwave phase %d" % phase)
		history = hit.history

static func test_targeting(check: Callable, data: Dictionary) -> void:
	var reach := int(data.lantern_target_range)
	var threshold := int(data.target_hold_ticks)
	var point := Vector2i(reach, 0)
	var lamps: Dictionary = Lumi.lantern_tick({}, data, 0, 0, {"neutral": point}).lamps
	var ordinary := Lumi.special(10, data, false, 0)
	var preview := Lumi.flame_tick(ordinary, data, lamps, 0, 1, Vector2i.ZERO, true)
	var tap := Lumi.flame_tick(preview.move, data, lamps, 0, 2, Vector2i.ZERO, false)
	check.call(preview.line.to == point and not preview.takeoff and tap.takeoff
			and tap.line.is_empty() and tap.move.destination.is_empty(), "tap commits to ordinary headbutt")
	var held := replay_aim(ordinary, data, lamps, 1, threshold, -1)
	var committed: Dictionary = held.back().move
	check.call(held.back().takeoff and committed.destination.target == point, "hold targets own lantern")
	var gone := Lumi.lantern_tick(lamps, data, 0, threshold + 1, {"destroyed": true})
	var moving := Lumi.flame_tick(committed, data, gone.lamps, 0, threshold + 2, Vector2i.ZERO, false)
	var arrived := Lumi.lantern_tick(gone.lamps, data, 0, threshold + 3, {"arrival": moving.move.destination})
	check.call(moving.move.destination.target == point and not moving.takeoff and arrived.burst == Lumi.Burst.NONE,
			"lost target keeps destination without burst")
	var fallback := replay_aim(ordinary, data, {}, 1, threshold, -1)
	check.call(fallback.back().takeoff and fallback.back().move.destination.is_empty(), "no lantern falls back")
	var guided := Lumi.special(10, data, true, Meter.SEGMENT)
	var edge := Vector2i(reach * 3 >> 1, 0)
	var far: Dictionary = Lumi.lantern_tick({}, data, 0, 0, {"neutral": edge}).lamps
	var enhanced := replay_aim(guided, data, far, 1, threshold, -1)
	check.call(guided.travel_width_percent == 260 and enhanced.back().move.destination.target == edge
			and Lumi.flame_target(far, 0, threshold, Vector2i.LEFT, data, true, true).is_empty()
			and Lumi.flame_target(far, 0, threshold, Vector2i.ZERO, data, true).is_empty(), "enhanced range boundary")
	var change := Lumi.flame_tick(enhanced.back().move, data, far, 0, threshold + 1, Vector2i.ZERO, false, 1)
	var again := Lumi.flame_tick(change.move, data, far, 0, threshold + 2, Vector2i.ZERO, false, -1)
	check.call(change.adjustment == 1 and again.adjustment == 0 and again.move.meter == 0, "one steering input")
	for depth in range(4, 8):
		var last := threshold + depth - 1
		var predicted := replay_aim(guided, data, lamps, 1, last, -1)
		var clean := replay_aim(guided, data, lamps, 1, last, threshold)
		var corrected := predicted.slice(0, threshold - 1)
		corrected.append_array(replay_aim(corrected.back().move, data, lamps, threshold, last, threshold))
		check.call(corrected == clean and corrected.back().move.destination.is_empty()
				and predicted.back().move.destination.target == point and corrected.back().move.meter == 0,
				"late release replaces predicted lock at depth %d" % depth)

static func replay_aim(initial: Dictionary, data: Dictionary, lamps: Dictionary, first: int, last: int, release: int) -> Array:
	var move := initial
	var history := []
	for tick in range(first, last + 1):
		var event := Lumi.flame_tick(move, data, lamps, 0, tick, Vector2i.ZERO, release < 0 or tick < release)
		history.append(event)
		move = event.move
	return history

static func replay_lantern(initial: Dictionary, data: Dictionary, first: int, last: int, destroy: int) -> Array:
	var lamps := initial
	var history := []
	for tick in range(first, last + 1):
		var event := Lumi.lantern_tick(lamps, data, 0, tick, {"destroyed": tick == destroy})
		history.append(event)
		lamps = event.lamps
	return history

static func replay(initial: Dictionary, data: Dictionary, first: int, release: int) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var result := Lumi.step(state, data, Action.FREE, tick != release, Vector2i(100, -8))
		state = result.state
		result.cues = Lumi.cues(state, data)
		history.append(result)
	return history

static func test_warning(check: Callable) -> void:
	var deck := {"left": -900, "right": 900, "y": 0}
	var platform := {"left": 345, "right": 695, "y": 155}
	var surfaces := {0: deck, 2: platform}
	var feet := Vector2i(520, 240)
	var marks := Spotlight.place({}, 1, 0, 60, 0, 500, 540)
	var cue := Lumi.warning(true, feet, surfaces)
	check.call(cue.surface == 2 and cue.y == 155 and cue.x == feet.x
			and cue.outline == "butterfly" and cue.color == "gold", "mark the nearest platform below")
	check.call(Lumi.warning(true, feet, {2: platform, 1: platform}).surface == 1,
			"equal heights resolve by surface ID")
	check.call(Lumi.warning(true, Vector2i(520, 100), surfaces).surface == 0,
			"ignore surfaces above Lumi")
	check.call(Lumi.warning(true, feet, {0: deck}).surface == 0, "removed platform exposes the lower deck")
	check.call(Lumi.warning(true, Vector2i(901, 100), surfaces).is_empty()
			and Lumi.warning(false, feet, surfaces).is_empty(), "no false warning over a gap or after cancellation")
	check.call(Spotlight.launch_for_hit(10, marks, 1, 10, cue.surface, cue.x) == Spotlight.Launch.SIDEWAYS
			and Spotlight.launch_for_hit(10, marks, 1, 10, 0, cue.x) == Spotlight.Launch.UP,
			"only Max's circle affects Take a Bow")
