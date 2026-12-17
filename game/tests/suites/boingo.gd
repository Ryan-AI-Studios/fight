extends RefCounted

const Boingo = preload("res://simulation/boingo.gd")
const Defense = preload("res://simulation/defense.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_boingo()

func test_boingo() -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/boingo.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var duration := int(data.pad_duration_ticks)
	test_boingo_enhancements(data)
	test_boingo_balance(data)
	check.call(duration == 6 * Engine.physics_ticks_per_second, "six seconds of Bouncy Business")
	check.call(int(data.air_jumps) == 1, "Boingo has one air jump")
	var clips := PackedInt32Array(data.ledge_clip_slots)
	for slot in range(1, 23):
		check.call(Defense.can_hit_hanging(true, false, clips.has(slot)) == (slot == 16),
				"only Flipper Snatcher clips from the deck, slot %d" % slot)
	check.call(not Defense.can_hit_hanging(false, false, clips.has(16)), "coiled flipper still needs contact")
	check.call(Defense.can_hit_hanging(true, true, clips.has(8)), "offstage Pancake Express can reach")
	check.call(not Defense.can_hit_hanging(false, true, clips.has(8)), "offstage meteor can miss")
	var ledges := PackedInt32Array([-900, 900])
	var middle := Boingo.flipper_snatcher(25, 100, ledges)
	check.call(middle == {"clip": false, "left": -75, "right": 125}, "floor strike covers both sides")
	check.call(not Defense.can_hit_hanging(true, false, middle.clip), "floor version cannot clip")
	check.call(not Boingo.flipper_snatcher(0, 100, PackedInt32Array()).clip, "floor without a ledge")
	for side in [-1, 1]:
		var edge := Boingo.flipper_snatcher(side * 800, 100, ledges)
		check.call(edge == {"clip": true, "lip": side * 900}, "coiled flipper reaches the correct lip")
		check.call(not Boingo.flipper_snatcher(side * 799, 100, ledges).clip, "one step beyond ledge reach")
		check.call(Defense.can_hit_hanging(true, false, edge.clip), "ledge version can connect below lip")
	for depth in range(4, 8):
		var first := 11 - depth
		var expected := replay_ledge(first, clips.has(8), 1, false)
		var predicted := replay_ledge(-1, clips.has(8), 1, false)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_ledge(first, clips.has(8), first, corrected.back().offstage))
		check.call(corrected == expected and corrected.back().hit and not predicted.back().hit,
				"corrected offstage attack at depth %d" % depth)
		for direction in [-1, 1]:
			var start_x := 799 if direction == 1 else 800
			var clean := replay_flipper(ledges, start_x, 1, first, direction)
			var guessed := replay_flipper(ledges, start_x, 1, -1, direction)
			var fixed := guessed.slice(0, first - 1)
			fixed.append_array(replay_flipper(ledges, fixed.back().x, first, first, direction))
			check.call(fixed == clean and fixed.back().hit == (direction == 1)
					and fixed.back().hit != guessed.back().hit,
					"flipper correction replaces wrong hit at depth %d direction %d" % [depth, direction])
	var pads := Boingo.place({}, 0, 5, duration, 1, 100)
	check.call(not Boingo.active(pads, 0, 4) and Boingo.active(pads, 0, 5), "pad placement boundary")
	check.call(Boingo.active(pads, 0, 364) and not Boingo.active(pads, 0, 365), "pad expiration boundary")
	var both := Boingo.place(pads, 7, 10, duration, 1, 200)
	var moved := Boingo.place(both, 0, 11, duration, 2, 300)
	check.call(moved.size() == 2 and moved[0].x == 300 and moved[7].x == 200, "one pad per Boingo")
	check.call(both[0].x == 100 and moved[0].expiry == 371, "replacement preserves earlier snapshot")
	var air := int(data.air_rebounds)
	var special := int(data.ricochets_per_cannonball)
	var forced := Boingo.wall_contact(air, special, false, true)
	check.call(forced.result == Boingo.WallResult.NONE and forced.air == air and forced.special == special,
			"enemy knockback cannot trigger either rebound")
	var bounce := Boingo.wall_contact(air, special, true, false)
	check.call(bounce.result == Boingo.WallResult.REBOUND and bounce.air == 0, "one passive rebound")
	check.call(Boingo.wall_contact(bounce.air, bounce.special, true, false).result == Boingo.WallResult.NONE,
			"second wall cannot repeat passive")
	var ball := Boingo.wall_contact(air, special, true, true)
	check.call(ball.result == Boingo.WallResult.RICOCHET and ball.special == 0 and ball.air == air,
			"only side special resolves on its wall contact")
	check.call(Boingo.wall_contact(ball.air, ball.special, true, true).result == Boingo.WallResult.NONE,
			"no second ricochet from passive")
	var after_ball := Boingo.wall_contact(ball.air, ball.special, true, false)
	check.call(after_ball.result == Boingo.WallResult.REBOUND and after_ball.air == 0,
			"later ordinary wall contact uses the saved passive")
	var after_bounce := Boingo.wall_contact(bounce.air, bounce.special, true, true)
	check.call(after_bounce.result == Boingo.WallResult.RICOCHET and after_bounce.special == 0,
			"the special still ricochets after Elastic Rebound")
	check.call(Boingo.wall_contact(after_bounce.air, after_bounce.special, true, false).result == Boingo.WallResult.NONE,
			"a ricochet cannot refill a spent passive")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_boingo(both, air, 1, -1)
		var expected := replay_boingo(both, air, 1, first)
		var corrected := predicted.slice(0, first - 1)
		var saved: Dictionary = corrected.back()
		corrected.append_array(replay_boingo(saved.pads, saved.air, first, first))
		check.call(corrected == expected and corrected.back().pads[0].x == 400
				and corrected.back().result == Boingo.WallResult.NONE
				and predicted.back().result == Boingo.WallResult.REBOUND,
				"late pad placement and earlier wall contact at depth %d" % depth)

func test_boingo_balance(data: Dictionary) -> void:
	var plus: Dictionary = data.enhancements
	check.call(int(data.pad_rider_cooldown_ticks) * 2 == Engine.physics_ticks_per_second, "half-second pad cooldown")
	check.call(Boingo.distance_for(int(data.pad_width_percent), int(plus.super_trampoline_width_percent)) == 300,
			"Super Trampoline is three character widths")
	check.call(Boingo.distance_for(int(data.recovery_height_percent), int(plus.party_balloon_distance_percent)) == 400
			and not data.recovery_invincible and plus.party_balloon_max_delay_ticks == 12, "Party Balloon recovery")
	check.call(data.flipper_flop_takes_damage and plus.extra_fluffy_launch_percent == 120, "Extra Fluffy launch")
	check.call(plus.pinball_wizard_steering_degrees == 15, "pinball steering limit")
	var initial := Boingo.place({}, 0, 0, int(data.pad_duration_ticks), 1, 0)
	var pads := initial
	for slot in range(8):
		var rider := {"slot": slot, "air_jumps": slot % 2, "recovery_available": slot < 4}
		var result := Boingo.land_on_pad(pads, 0, 10, rider, data)
		check.call(result.launched and result.rider.launch_height_percent == 200, "simultaneous bounce %d" % slot)
		check.call(result.rider.air_jumps == rider.air_jumps and result.rider.recovery_available == rider.recovery_available,
				"preserve rider resources %d" % slot)
		pads = result.pads
	check.call(initial[0].ready.is_empty(), "pad snapshot remains untouched")
	var spent := {"slot": 7, "air_jumps": 0, "recovery_available": false}
	check.call(not Boingo.land_on_pad(pads, 0, 39, spent, data).launched, "29 ticks is too soon")
	check.call(Boingo.land_on_pad(pads, 0, 40, spent, data).launched, "same rider eligible on tick 30")
	check.call(not Boingo.land_on_pad(pads, 0, 360, spent, data).launched, "expired pad never launches")
	var both := Boingo.place(pads, 1, 11, int(data.pad_duration_ticks), 2, 0, true)
	var high := Boingo.land_on_pad(both, 1, 11, spent, data)
	check.call(high.launched and high.rider.launch_height_percent == 250 and high.rider.air_jumps == 0
			and not high.rider.recovery_available, "independent pad, enhanced height, no refresh")
	check.call(int(data.ultimate_windup_ticks) * 5 == Engine.physics_ticks_per_second * 4, "0.8 second castle warning")
	var history := {}
	for slot in range(1, 8):
		var total := 0
		for i in range(4):
			var contact := Boingo.castle_contact(history, slot, false, data.castle)
			check.call(contact.damage == (3 if i < 2 else 0) and not contact.launch, "two scoring bounces only")
			total += contact.damage
			history = contact.history
		var finish := Boingo.castle_contact(history, slot, true, data.castle)
		check.call(finish.launch and finish.damage == 20 and total + finish.damage == 26, "one 26% sequence per captive")
		history = finish.history
		var repeat := Boingo.castle_contact(history, slot, true, data.castle)
		check.call(repeat.damage == 0 and not repeat.launch, "castle cannot finish twice")
	for depth in range(4, 8):
		var first := 11 - depth
		var expected := replay_pad(initial, data, spent, 1, first)
		var predicted := replay_pad(initial, data, spent, 1, -1)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay_pad(fixed.back().pads, data, spent, first, first))
		check.call(fixed == expected and not fixed.back().launched and predicted.back().launched,
				"rollback restores pad cooldown at depth %d" % depth)

func replay_pad(initial: Dictionary, data: Dictionary, rider: Dictionary, first: int, early: int) -> Array:
	var history := []
	var pads := initial
	for tick in range(first, 11):
		var step := {"pads": pads, "launched": false}
		if tick == early or tick == 10:
			step = Boingo.land_on_pad(pads, 0, tick, rider, data)
		pads = step.pads
		history.append(step)
	return history

func test_boingo_enhancements(data: Dictionary) -> void:
	var plus: Dictionary = data.enhancements
	check.call(plus.cost_segments == 1, "Boingo enhancements cost one segment")
	check.call(Boingo.distance_for(200, int(plus.super_trampoline_width_percent)) == 300, "wider shared pad")
	check.call(Boingo.distance_for(200, int(plus.super_trampoline_height_percent)) == 250, "higher shared bounce")
	check.call(Boingo.distance_for(320, int(plus.party_balloon_distance_percent)) == 400, "Party Balloon range")
	var pads := Boingo.place({}, 0, 5, int(data.pad_duration_ticks), 1, 100)
	var bigger := Boingo.place(pads, 0, 7, int(data.pad_duration_ticks), 1, 150, true)
	check.call(bigger.size() == 1 and bigger[0].enhanced and not pads[0].enhanced,
			"Super Trampoline replaces the base pad without changing the earlier snapshot")
	check.call(Boingo.active(bigger, 0, 366) and not Boingo.active(bigger, 0, 367), "same six seconds")
	var first := Boingo.wall_contact(1, int(plus.pinball_wizard_ricochets), true, true)
	var second := Boingo.wall_contact(first.air, first.special, true, true)
	var third := Boingo.wall_contact(second.air, second.special, true, true)
	check.call(first.result == Boingo.WallResult.RICOCHET and second.result == first.result,
			"Pinball Wizard allows two ricochets")
	check.call(third.result == Boingo.WallResult.NONE and third.air == 1, "no third bounce or passive loss")
	var mask := 0
	for slot in range(1, 8):
		var contact := Boingo.pinball_hit(mask, slot)
		check.call(contact.hit and not Boingo.pinball_hit(contact.damaged, slot).hit, "once per rival %d" % slot)
		mask = contact.damaged
	check.call(not Boingo.pinball_hit(mask, 1).hit and Boingo.pinball_hit(0, 1).hit, "new activation clears mask")
	var normal := Boingo.flipper_contact(int(data.flipper_flop_strikes), Boingo.Incoming.ORDINARY)
	check.call(not normal.interrupted and Boingo.flipper_contact(normal.remaining, Boingo.Incoming.ORDINARY).interrupted,
			"Flipper Flop withstands one ordinary strike")
	var left := int(plus.extra_fluffy_strikes)
	for i in range(2):
		for attack in [Boingo.Incoming.GRAB, Boingo.Incoming.HEAVY]:
			check.call(Boingo.flipper_contact(left, attack).interrupted, "grab or heavy beats Extra Fluffy")
		var strike := Boingo.flipper_contact(left, Boingo.Incoming.ORDINARY)
		check.call(not strike.interrupted, "Extra Fluffy withstands ordinary strike %d" % (i + 1))
		left = strike.remaining
	check.call(Boingo.flipper_contact(left, Boingo.Incoming.ORDINARY).interrupted, "third strike breaks Extra Fluffy")
	for depth in range(4, 8):
		var first_tick := 11 - depth
		var expected := replay_pinball(0, 1, first_tick)
		var predicted := replay_pinball(0, 1, -1)
		var corrected := predicted.slice(0, first_tick - 1)
		corrected.append_array(replay_pinball(corrected.back().damaged, first_tick, first_tick))
		check.call(corrected == expected and not corrected.back().hit and predicted.back().hit,
				"earlier Pinball Wizard contact cancels repeat hit at depth %d" % depth)

func replay_pinball(mask: int, first: int, earlier: int) -> Array:
	var history := []
	for tick in range(first, 11):
		var step := {"damaged": mask, "hit": false}
		if tick == earlier or tick == 10 or tick == 1:
			step = Boingo.pinball_hit(mask, 7 if tick == 1 else 2)
		mask = step.damaged
		history.append(step)
	return history

# A one-unit position correction changes the move at the reach boundary.

func replay_flipper(ledges: PackedInt32Array, x: int, first: int, adjust: int, delta: int) -> Array:
	var history := []
	for tick in range(first, 11):
		if tick == adjust:
			x += delta
		var area := Boingo.flipper_snatcher(x, 100, ledges)
		var hit := Defense.can_hit_hanging(tick == 10, false, area.clip)
		history.append({"x": x, "area": area, "hit": hit})
	return history

# A late correction puts Boingo beyond the edge before contact on tick 10.

func replay_ledge(crossing: int, clip: bool, first: int, offstage: bool) -> Array:
	var history := []
	for tick in range(first, 11):
		offstage = offstage or tick == crossing
		history.append({"offstage": offstage, "hit": Defense.can_hit_hanging(tick == 10, offstage, clip)})
	return history

func replay_boingo(initial: Dictionary, air: int, first: int, corrected_tick: int) -> Array:
	var history := []
	var pads := initial
	for tick in range(first, 11):
		if tick == corrected_tick:
			pads = Boingo.place(pads, 0, 100 + tick, 360, 1, 400)
		var result := Boingo.WallResult.NONE
		if tick == corrected_tick or tick == 10:
			var hit := Boingo.wall_contact(air, 0, true, false)
			air = hit.air
			result = hit.result
		history.append({"pads": pads, "air": air, "result": result})
	return history
