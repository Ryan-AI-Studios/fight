extends SceneTree

const Board = preload("res://simulation/springboard.gd")
const Boingo = preload("res://simulation/boingo.gd")
const PeckTests = preload("res://tests/peck.gd")
const SqueezingtonTests = preload("res://tests/squeezington.gd")
const FenderTests = preload("res://tests/fender.gd")
const ZipTests = preload("res://tests/zip.gd")
const SlushTests = preload("res://tests/slush.gd")
const DustyTests = preload("res://tests/dusty.gd")
const SwoopTests = preload("res://tests/swoop.gd")
const LumiTests = preload("res://tests/lumi.gd")
const BigTopTests = preload("res://tests/big_top.gd")
const DJClawsTests = preload("res://tests/dj_claws.gd")
const StringsTests = preload("res://tests/madame_strings.gd")
const ShatterTests = preload("res://tests/madame_shatter.gd")
const RibbitTests = preload("res://tests/professor_ribbit.gd")
const Spotlight = preload("res://simulation/spotlight.gd")
const Photos = preload("res://simulation/limited_edition.gd")
const Rules = preload("res://simulation/match_rules.gd")
const Defense = preload("res://simulation/defense.gd")
const Parry = preload("res://simulation/parry.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Ranked = preload("res://simulation/ranked_set.gd")
const Tournament = preload("res://simulation/tournament.gd")
const Mastery = preload("res://profile/mastery.gd")
const Replay = preload("res://profile/replay.gd")
const Profile = preload("res://profile/local_profile.gd")
const Party = preload("res://profile/couch_party.gd")
const Course = preload("res://simulation/course_rules.gd")
const Library = preload("res://profile/course_library.gd")
const Workshop = preload("res://profile/workshop.gd")
const Records = preload("res://profile/course_records.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

# The ready board's only persistent state is its arrow. Record each tick's
# launch separately so a correction must also replace the predicted outcome.
func replay_board(initial_arrow: int, first_tick: int, shove_tick: int) -> Array:
	var history := []
	var arrow := initial_arrow
	for tick in range(first_tick, 31):
		var state := Board.resolve(arrow, [], tick == shove_tick, tick == 30)
		history.append(state)
		arrow = state.arrow
	return history

func test_rollback() -> void:
	var predicted := replay_board(1, 1, -1)
	check(predicted.back().launch == 1, "unopposed slam goes right")
	for depth in range(4, 8):
		var first_tick := 31 - depth
		var expected := replay_board(1, 1, first_tick)
		check(expected.back().launch == -1, "early shove sends Gus left")
		# Preserve history through the tick before the corrected contact.
		var corrected := predicted.slice(0, first_tick - 1)
		corrected.append_array(replay_board(corrected.back().arrow, first_tick, first_tick))
		check(corrected == expected, "corrected board history at rewind depth %d" % depth)
	check(replay_board(1, 1, 30) == predicted, "same-tick shove cannot reverse the slam")

func test_spotlight() -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/max.json").simplify_path()
	var fighter: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var duration := int(fighter.spotlight_duration_ticks)
	check(duration == 5 * Engine.physics_ticks_per_second, "Max has five seconds of light")
	check(int(fighter.air_jumps) == 2, "Max has two air jumps")
	var up := Spotlight.Launch.UP
	var side := Spotlight.Launch.SIDEWAYS
	var marks := Spotlight.place({}, 0, 20, duration, 1, -50, 50)
	var wide := Spotlight.radius(50, true)
	check(wide == 75 and Spotlight.radius(50, false) == 50, "Prime Time is 50 percent wider")
	var premium := Spotlight.place(marks, 0, 20, duration, 1, -wide, wide)
	check(Spotlight.launch_for_hit(10, premium, 0, 319, 1, 75) == up, "Prime Time outer edge")
	check(Spotlight.launch_for_hit(10, premium, 0, 320, 1, 75) == side, "Prime Time still lasts five seconds")
	for move_slot in range(1, 23):
		var lit := Spotlight.launch_for_hit(move_slot, marks, 0, 21, 1, 0)
		var unlit := Spotlight.launch_for_hit(move_slot, marks, 0, 21, 1, 100)
		if move_slot == 10:
			check(lit == up and unlit == side, "only Take a Bow redirects")
		else:
			check(lit == Spotlight.Launch.UNCHANGED and unlit == lit,
					"spotlight leaves Max move %d unchanged" % move_slot)
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 19, 1, 0) == side, "before placement")
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 20, 1, -50) == up, "left edge at placement")
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 319, 1, 50) == up, "right edge on last tick")
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 320, 1, 0) == side, "expired spotlight")
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 21, 1, 51) == side, "outside spotlight")
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, 21, 2, 0) == side, "platform above the light")
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 1, 21, 1, 0) == side, "cannot borrow a rival's light")
	marks = Spotlight.place(marks, 1, 21, duration, 1, -50, 50)
	var moved := Spotlight.place(marks, 0, 22, duration, 1, 100, 200)
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, moved, 0, 23, 1, 0) == side, "recast removes first light")
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, moved, 0, 23, 1, 150) == up, "recast moves the light")
	check(Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, moved, 1, 23, 1, 0) == up, "other Max keeps his light")
	# A late placement replaces a predicted sideways hit on the last tick.
	for depth in range(4, 8):
		var first := 321 - depth
		var expected := replay_spotlight(marks, 310, first)
		var predicted := replay_spotlight(marks, 310, -1)
		check(predicted.back().launch == side and expected.back().launch == up, "recast changes hit")
		var corrected := predicted.slice(0, first - 310)
		corrected.append_array(replay_spotlight(corrected.back().marks, first, first))
		check(corrected == expected, "spotlight rollback depth %d" % depth)

func replay_spotlight(initial: Dictionary, first: int, placement: int) -> Array:
	var marks := initial
	var history := []
	for tick in range(first, 321):
		if tick == placement:
			marks = Spotlight.place(marks, 0, tick, 300, 1, 100, 200)
		history.append({"marks": marks, "launch": Spotlight.launch_for_hit(Spotlight.TAKE_A_BOW, marks, 0, tick, 1, 150)})
	return history

func test_limited_edition() -> void:
	var start := Photos.start(0)
	var first := Photos.contact(start, 0, 7, false)
	check(first.hit == {"owner": 0, "percent": 100, "target": 7}, "first photo damages slot eight")
	var bounce := Photos.contact(first.state, 1, 2, true)
	check(not bounce.has("hit") and bounce.state.photos[2].owner == 0, "only one photo changes hands")
	var duplicate := Photos.contact(bounce.state, 1, 7, false)
	check(not duplicate.has("hit"), "a reflection cannot reset the limit")
	var third := Photos.contact(duplicate.state, 2, 2, false)
	check(third.hit.target == 2, "reflecting is not taking damage")
	check(Photos.contact(Photos.start(0), 0, 7, false).has("hit"), "fresh activation resets the limit")
	var state := start
	for i in range(5):
		state = Photos.contact(state, 0, 1 + i % 2, true).state
	check(state.photos[0].destroyed and not state.photos[1].destroyed, "fifth reflection removes one photo")
	check(not Photos.contact(state, 0, 4, false).has("hit"), "destroyed photo cannot hit")
	for depth in range(4, 8):
		var expected := replay_photos(start, 1, 11 - depth)
		var predicted := replay_photos(start, 1, -1)
		var corrected := predicted.slice(0, 10 - depth)
		corrected.append_array(replay_photos(corrected.back().state, 11 - depth, 11 - depth))
		check(corrected == expected and corrected.back().hit.owner == 2
				and corrected.back().hit.percent == 125 and predicted.back().hit.owner == 0,
				"late reflection corrects photo credit at depth %d" % depth)

func replay_photos(initial: Dictionary, first: int, bounce_tick: int) -> Array:
	var history := []
	var step := {"state": initial}
	for tick in range(first, 11):
		if tick == 1:
			step = Photos.contact(step.state, 0, 7, false)
		elif tick == bounce_tick:
			step = Photos.contact(step.state, 1, 2, true)
		elif tick == 10:
			step = Photos.contact(step.state, 1, 3, false)
		else:
			step = {"state": step.state}
		history.append(step)
	return history

func test_boingo() -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/boingo.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var duration := int(data.pad_duration_ticks)
	test_boingo_enhancements(data)
	test_boingo_balance(data)
	check(duration == 6 * Engine.physics_ticks_per_second, "six seconds of Bouncy Business")
	check(int(data.air_jumps) == 1, "Boingo has one air jump")
	var clips := PackedInt32Array(data.ledge_clip_slots)
	for slot in range(1, 23):
		check(Defense.can_hit_hanging(true, false, clips.has(slot)) == (slot == 16),
				"only Flipper Snatcher clips from the deck, slot %d" % slot)
	check(not Defense.can_hit_hanging(false, false, clips.has(16)), "coiled flipper still needs contact")
	check(Defense.can_hit_hanging(true, true, clips.has(8)), "offstage Pancake Express can reach")
	check(not Defense.can_hit_hanging(false, true, clips.has(8)), "offstage meteor can miss")
	var ledges := PackedInt32Array([-900, 900])
	var middle := Boingo.flipper_snatcher(25, 100, ledges)
	check(middle == {"clip": false, "left": -75, "right": 125}, "floor strike covers both sides")
	check(not Defense.can_hit_hanging(true, false, middle.clip), "floor version cannot clip")
	check(not Boingo.flipper_snatcher(0, 100, PackedInt32Array()).clip, "floor without a ledge")
	for side in [-1, 1]:
		var edge := Boingo.flipper_snatcher(side * 800, 100, ledges)
		check(edge == {"clip": true, "lip": side * 900}, "coiled flipper reaches the correct lip")
		check(not Boingo.flipper_snatcher(side * 799, 100, ledges).clip, "one step beyond ledge reach")
		check(Defense.can_hit_hanging(true, false, edge.clip), "ledge version can connect below lip")
	for depth in range(4, 8):
		var first := 11 - depth
		var expected := replay_ledge(first, clips.has(8), 1, false)
		var predicted := replay_ledge(-1, clips.has(8), 1, false)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_ledge(first, clips.has(8), first, corrected.back().offstage))
		check(corrected == expected and corrected.back().hit and not predicted.back().hit,
				"corrected offstage attack at depth %d" % depth)
		for direction in [-1, 1]:
			var start_x := 799 if direction == 1 else 800
			var clean := replay_flipper(ledges, start_x, 1, first, direction)
			var guessed := replay_flipper(ledges, start_x, 1, -1, direction)
			var fixed := guessed.slice(0, first - 1)
			fixed.append_array(replay_flipper(ledges, fixed.back().x, first, first, direction))
			check(fixed == clean and fixed.back().hit == (direction == 1)
					and fixed.back().hit != guessed.back().hit,
					"flipper correction replaces wrong hit at depth %d direction %d" % [depth, direction])
	var pads := Boingo.place({}, 0, 5, duration, 1, 100)
	check(not Boingo.active(pads, 0, 4) and Boingo.active(pads, 0, 5), "pad placement boundary")
	check(Boingo.active(pads, 0, 364) and not Boingo.active(pads, 0, 365), "pad expiration boundary")
	var both := Boingo.place(pads, 7, 10, duration, 1, 200)
	var moved := Boingo.place(both, 0, 11, duration, 2, 300)
	check(moved.size() == 2 and moved[0].x == 300 and moved[7].x == 200, "one pad per Boingo")
	check(both[0].x == 100 and moved[0].expiry == 371, "replacement preserves earlier snapshot")
	var air := int(data.air_rebounds)
	var special := int(data.ricochets_per_cannonball)
	var forced := Boingo.wall_contact(air, special, false, true)
	check(forced.result == Boingo.WallResult.NONE and forced.air == air and forced.special == special,
			"enemy knockback cannot trigger either rebound")
	var bounce := Boingo.wall_contact(air, special, true, false)
	check(bounce.result == Boingo.WallResult.REBOUND and bounce.air == 0, "one passive rebound")
	check(Boingo.wall_contact(bounce.air, bounce.special, true, false).result == Boingo.WallResult.NONE,
			"second wall cannot repeat passive")
	var ball := Boingo.wall_contact(air, special, true, true)
	check(ball.result == Boingo.WallResult.RICOCHET and ball.special == 0 and ball.air == air,
			"only side special resolves on its wall contact")
	check(Boingo.wall_contact(ball.air, ball.special, true, true).result == Boingo.WallResult.NONE,
			"no second ricochet from passive")
	var after_ball := Boingo.wall_contact(ball.air, ball.special, true, false)
	check(after_ball.result == Boingo.WallResult.REBOUND and after_ball.air == 0,
			"later ordinary wall contact uses the saved passive")
	var after_bounce := Boingo.wall_contact(bounce.air, bounce.special, true, true)
	check(after_bounce.result == Boingo.WallResult.RICOCHET and after_bounce.special == 0,
			"the special still ricochets after Elastic Rebound")
	check(Boingo.wall_contact(after_bounce.air, after_bounce.special, true, false).result == Boingo.WallResult.NONE,
			"a ricochet cannot refill a spent passive")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_boingo(both, air, 1, -1)
		var expected := replay_boingo(both, air, 1, first)
		var corrected := predicted.slice(0, first - 1)
		var saved: Dictionary = corrected.back()
		corrected.append_array(replay_boingo(saved.pads, saved.air, first, first))
		check(corrected == expected and corrected.back().pads[0].x == 400
				and corrected.back().result == Boingo.WallResult.NONE
				and predicted.back().result == Boingo.WallResult.REBOUND,
				"late pad placement and earlier wall contact at depth %d" % depth)

func test_boingo_balance(data: Dictionary) -> void:
	var plus: Dictionary = data.enhancements
	check(int(data.pad_rider_cooldown_ticks) * 2 == Engine.physics_ticks_per_second, "half-second pad cooldown")
	check(Boingo.distance_for(int(data.pad_width_percent), int(plus.super_trampoline_width_percent)) == 300,
			"Super Trampoline is three character widths")
	check(Boingo.distance_for(int(data.recovery_height_percent), int(plus.party_balloon_distance_percent)) == 400
			and not data.recovery_invincible and plus.party_balloon_max_delay_ticks == 12, "Party Balloon recovery")
	check(data.flipper_flop_takes_damage and plus.extra_fluffy_launch_percent == 120, "Extra Fluffy launch")
	check(plus.pinball_wizard_steering_degrees == 15, "pinball steering limit")
	var initial := Boingo.place({}, 0, 0, int(data.pad_duration_ticks), 1, 0)
	var pads := initial
	for slot in range(8):
		var rider := {"slot": slot, "air_jumps": slot % 2, "recovery_available": slot < 4}
		var result := Boingo.land_on_pad(pads, 0, 10, rider, data)
		check(result.launched and result.rider.launch_height_percent == 200, "simultaneous bounce %d" % slot)
		check(result.rider.air_jumps == rider.air_jumps and result.rider.recovery_available == rider.recovery_available,
				"preserve rider resources %d" % slot)
		pads = result.pads
	check(initial[0].ready.is_empty(), "pad snapshot remains untouched")
	var spent := {"slot": 7, "air_jumps": 0, "recovery_available": false}
	check(not Boingo.land_on_pad(pads, 0, 39, spent, data).launched, "29 ticks is too soon")
	check(Boingo.land_on_pad(pads, 0, 40, spent, data).launched, "same rider eligible on tick 30")
	check(not Boingo.land_on_pad(pads, 0, 360, spent, data).launched, "expired pad never launches")
	var both := Boingo.place(pads, 1, 11, int(data.pad_duration_ticks), 2, 0, true)
	var high := Boingo.land_on_pad(both, 1, 11, spent, data)
	check(high.launched and high.rider.launch_height_percent == 250 and high.rider.air_jumps == 0
			and not high.rider.recovery_available, "independent pad, enhanced height, no refresh")
	check(int(data.ultimate_windup_ticks) * 5 == Engine.physics_ticks_per_second * 4, "0.8 second castle warning")
	var history := {}
	for slot in range(1, 8):
		var total := 0
		for i in range(4):
			var contact := Boingo.castle_contact(history, slot, false, data.castle)
			check(contact.damage == (3 if i < 2 else 0) and not contact.launch, "two scoring bounces only")
			total += contact.damage
			history = contact.history
		var finish := Boingo.castle_contact(history, slot, true, data.castle)
		check(finish.launch and finish.damage == 20 and total + finish.damage == 26, "one 26% sequence per captive")
		history = finish.history
		var repeat := Boingo.castle_contact(history, slot, true, data.castle)
		check(repeat.damage == 0 and not repeat.launch, "castle cannot finish twice")
	for depth in range(4, 8):
		var first := 11 - depth
		var expected := replay_pad(initial, data, spent, 1, first)
		var predicted := replay_pad(initial, data, spent, 1, -1)
		var fixed := predicted.slice(0, first - 1)
		fixed.append_array(replay_pad(fixed.back().pads, data, spent, first, first))
		check(fixed == expected and not fixed.back().launched and predicted.back().launched,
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
	check(plus.cost_segments == 1, "Boingo enhancements cost one segment")
	check(Boingo.distance_for(200, int(plus.super_trampoline_width_percent)) == 300, "wider shared pad")
	check(Boingo.distance_for(200, int(plus.super_trampoline_height_percent)) == 250, "higher shared bounce")
	check(Boingo.distance_for(320, int(plus.party_balloon_distance_percent)) == 400, "Party Balloon range")
	var pads := Boingo.place({}, 0, 5, int(data.pad_duration_ticks), 1, 100)
	var bigger := Boingo.place(pads, 0, 7, int(data.pad_duration_ticks), 1, 150, true)
	check(bigger.size() == 1 and bigger[0].enhanced and not pads[0].enhanced,
			"Super Trampoline replaces the base pad without changing the earlier snapshot")
	check(Boingo.active(bigger, 0, 366) and not Boingo.active(bigger, 0, 367), "same six seconds")
	var first := Boingo.wall_contact(1, int(plus.pinball_wizard_ricochets), true, true)
	var second := Boingo.wall_contact(first.air, first.special, true, true)
	var third := Boingo.wall_contact(second.air, second.special, true, true)
	check(first.result == Boingo.WallResult.RICOCHET and second.result == first.result,
			"Pinball Wizard allows two ricochets")
	check(third.result == Boingo.WallResult.NONE and third.air == 1, "no third bounce or passive loss")
	var mask := 0
	for slot in range(1, 8):
		var contact := Boingo.pinball_hit(mask, slot)
		check(contact.hit and not Boingo.pinball_hit(contact.damaged, slot).hit, "once per rival %d" % slot)
		mask = contact.damaged
	check(not Boingo.pinball_hit(mask, 1).hit and Boingo.pinball_hit(0, 1).hit, "new activation clears mask")
	var normal := Boingo.flipper_contact(int(data.flipper_flop_strikes), Boingo.Incoming.ORDINARY)
	check(not normal.interrupted and Boingo.flipper_contact(normal.remaining, Boingo.Incoming.ORDINARY).interrupted,
			"Flipper Flop withstands one ordinary strike")
	var left := int(plus.extra_fluffy_strikes)
	for i in range(2):
		for attack in [Boingo.Incoming.GRAB, Boingo.Incoming.HEAVY]:
			check(Boingo.flipper_contact(left, attack).interrupted, "grab or heavy beats Extra Fluffy")
		var strike := Boingo.flipper_contact(left, Boingo.Incoming.ORDINARY)
		check(not strike.interrupted, "Extra Fluffy withstands ordinary strike %d" % (i + 1))
		left = strike.remaining
	check(Boingo.flipper_contact(left, Boingo.Incoming.ORDINARY).interrupted, "third strike breaks Extra Fluffy")
	for depth in range(4, 8):
		var first_tick := 11 - depth
		var expected := replay_pinball(0, 1, first_tick)
		var predicted := replay_pinball(0, 1, -1)
		var corrected := predicted.slice(0, first_tick - 1)
		corrected.append_array(replay_pinball(corrected.back().damaged, first_tick, first_tick))
		check(corrected == expected and not corrected.back().hit and predicted.back().hit,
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

func test_match_rules() -> void:
	check(Rules.ranked_timeout(2, 180, 1, 0) == Rules.Timeout.FIRST_WINS, "stocks beat damage")
	check(Rules.ranked_timeout(1, 0, 2, 999) == Rules.Timeout.SECOND_WINS, "stocks in reverse order")
	check(Rules.ranked_timeout(1, 8, 1, 9) == Rules.Timeout.FIRST_WINS, "lower damage wins")
	check(Rules.ranked_timeout(1, 9, 1, 8) == Rules.Timeout.SECOND_WINS, "damage in reverse order")
	check(Rules.ranked_timeout(2, 10, 2, 10) == Rules.Timeout.SUDDEN_DEATH, "exact tie")
	var state := Rules.sudden_death(1, 8)
	for damage in [150, 200, 250, 300]:
		check(state.start_damage == damage, "sudden death at %d" % damage)
		check(Rules.sudden_death(state.attempt, 2) == state, "two survivors keep playing")
		check(Rules.sudden_death(state.attempt, 1).outcome == Rules.Outcome.WIN, "last survivor wins")
		state = Rules.sudden_death(state.attempt, 0)
	check(state.outcome == Rules.Outcome.DRAW, "fourth simultaneous finish draws")

# Three simultaneous finishes, then a predicted double ring-out in attempt four.
func replay_finish(attempt: int, survivor_counts: Array) -> Array:
	var history := []
	for count in survivor_counts:
		var state := Rules.sudden_death(attempt, count)
		history.append(state)
		if state.outcome != Rules.Outcome.PLAY:
			break
		attempt = state.attempt
	return history

func test_finish_rollback() -> void:
	var counts := [2, 0, 2, 0, 2, 0, 2, 0]
	var predicted := replay_finish(1, counts)
	check(predicted.back().outcome == Rules.Outcome.DRAW, "predicted draw")
	counts[-1] = 1
	var expected := replay_finish(1, counts)
	check(expected.back().outcome == Rules.Outcome.WIN, "one survivor after correction")
	for depth in range(4, 8):
		var start := counts.size() - depth
		var corrected := predicted.slice(0, start)
		corrected.append_array(replay_finish(corrected.back().attempt, counts.slice(start)))
		check(corrected == expected, "corrected finish at rewind depth %d" % depth)

func replay_respawn(snapshot: Dictionary, first: int, end: int, drop: int, offense: int) -> Array:
	var history := []
	for tick in range(first, end):
		var result := Defense.respawn_tick(snapshot, tick == drop, tick == offense)
		history.append(result)
		snapshot = result.next
	return history

func test_defense() -> void:
	var expected_frames := {
		Defense.Dodge.SPOT: [6, 4, 2],
		Defense.Dodge.FORWARD_ROLL: [5, 3, 1],
		Defense.Dodge.BACKWARD_ROLL: [5, 3, 1],
		Defense.Dodge.DIRECTIONAL_AIR: [4, 2, 0],
		Defense.Dodge.NEUTRAL_AIR: [7, 5, 3],
	}
	for move in expected_frames:
		for repeat in range(3):
			var frames := Defense.dodge_frames(move, repeat * Defense.REPEAT_COST)
			check(frames == expected_frames[move][repeat], "dodge %d repeat %d" % [move, repeat])
	check(Defense.TECH_FRAMES == 4, "wall and floor tech duration")
	var initial := Defense.boarding()
	for release in [0, 60, 180]:
		var drop: int = -1 if release == 180 else release
		var end: int = release + 120
		var history := replay_respawn(initial, 0, end + 1, drop, -1)
		check(history.slice(0, end).all(func(step): return step.protected_now), "unbroken protection until %d" % end)
		check(not history[end].protected_now, "vulnerable on tick %d" % end)
		check(history[release].next.protection == 119, "first tick of release at %d" % release)
		var cancel := replay_respawn(initial, 0, release + 2, drop, release)
		check(not cancel[release].protected_now and not cancel.back().protected_now, "cancel on release")

	# A late input drops the rider early. A follow-up grab cancels protection.
	var predicted := replay_respawn(initial, 0, 181, -1, -1)
	for depth in range(4, 8):
		var first := predicted.size() - depth
		var expected := replay_respawn(initial, 0, 181, first, first + 1)
		var corrected := predicted.slice(0, first)
		corrected.append_array(replay_respawn(corrected.back().next, first, 181, first, first + 1))
		check(corrected == expected and not corrected.back().protected_now, "corrected respawn at depth %d" % depth)

func replay_fatigue(initial: Dictionary, first: int, end: int, start_tick: int) -> Array:
	var state := initial
	var history := []
	for tick in range(first, end):
		state = Defense.fatigue_tick(state.penalty, state.rested, tick == start_tick, tick >= start_tick)
		history.append(state)
	return history

func test_fatigue() -> void:
	var state := {"penalty": 0, "rested": 0}
	var windows := []
	for move in [Defense.Dodge.SPOT, Defense.Dodge.FORWARD_ROLL, Defense.Dodge.DIRECTIONAL_AIR]:
		windows.append(Defense.dodge_frames(move, state.penalty))
		state = Defense.fatigue_tick(state.penalty, state.rested, true, true)
	check(windows == [6, 3, 0], "mixed dodges share fatigue")
	check(state.penalty == 4, "fatigue caps at four")
	check(Defense.fatigue_tick(4, 0, false, true) == state, "ongoing dodge holds fatigue")
	var rest := replay_fatigue(state, 0, 121, 999)
	for duration in [29, 30, 59, 60, 89, 90, 119, 120, 121]:
		var remaining := 4 - floori(duration / 30.0)
		check(rest[duration - 1].penalty == remaining, "rest for %d ticks" % duration)
	check(Defense.dodge_frames(Defense.Dodge.SPOT, rest[59].penalty) == 4, "one second recovery")
	# Correct a predicted rest just before the second fatigue point clears.
	for depth in range(4, 8):
		var first := 63 - depth
		var expected := replay_fatigue(state, 0, 63, first)
		var corrected := rest.slice(0, first)
		corrected.append_array(replay_fatigue(corrected.back(), first, 63, first))
		check(corrected == expected and corrected.back().penalty == 4 and corrected.back().rested == 0,
				"corrected dodge at depth %d" % depth)

func test_scaling() -> void:
	var rates := [100, 100, 100, 90, 90, 90, 80, 80, 80, 70, 70, 70, 60]
	for i in range(rates.size()):
		check(Rules.combo_damage_percent(i + 1) == rates[i], "damage on hit %d" % (i + 1))
	check(Rules.combo_damage_percent(100) == 60, "long combo damage floor")

func test_parry() -> void:
	var outcomes := [Parry.Result.EARLY, Parry.Result.PARRIED, Parry.Result.PARRIED,
			Parry.Result.PARRIED, Parry.Result.LATE]
	for press in range(27, 32):
		var expected_error: int = [-1, 0, 0, 0, 1][press - 27]
		check(Parry.timing_error(press, 30, Parry.PARRY_FRAMES) == expected_error, "drill timing %d" % press)
		check(Parry.judge(Parry.Attack.NORMAL, true, press, 30) == outcomes[press - 27], "parry %d" % press)
	check(Parry.timing_error(25, 30, Parry.PERFECT_SHIELD_FRAMES) == -1, "shield too early")
	check(Parry.timing_error(26, 30, Parry.PERFECT_SHIELD_FRAMES) == 0, "perfect shield opens")
	check(Parry.judge(Parry.Attack.NORMAL, false, 30, 30) == Parry.Result.WRONG_DIRECTION, "other side")
	for attack in [Parry.Attack.AERIAL, Parry.Attack.SPECIAL]:
		check(Parry.judge(attack, true, 30, 30) == Parry.Result.PARRIED, "eligible strike")
	for attack in [Parry.Attack.GRAB, Parry.Attack.ARMOR_BREAKER, Parry.Attack.ULTIMATE, Parry.Attack.HAZARD]:
		check(Parry.judge(attack, true, 30, 30) == Parry.Result.EXCLUDED, "excluded contact")
	check(Parry.judge(Parry.Attack.SPECIAL, true, 30, 30, true) == Parry.Result.EXCLUDED, "special exception")
	check(Parry.judge(Parry.Attack.PROJECTILE, true, 29, 30) == Parry.Result.REFLECTED, "reflect projectile")
	check(Parry.reward(Meter.CAP, 1, 98) == {"meter": Meter.CAP, "fatigue": 0, "shield": 100}, "resource limits")
	check(Parry.judge(Parry.Attack.PROJECTILE, true, 28, 30, false, 3) == Parry.Result.REFLECTED,
			"full reflection window after three melee parries")

# A correction can replace a predicted reward. Rebuild from the saved snapshot.
func replay_parry(snapshot: Dictionary, first: int, press: int) -> Array:
	var state := snapshot
	var history := []
	for tick in range(first, 31):
		if tick == press:
			state = state.merged({"press": tick}, true)
		if tick == 30 and Parry.judge(Parry.Attack.NORMAL, true, state.press, tick) == Parry.Result.PARRIED:
			state = state.merged(Parry.reward(state.meter, state.fatigue, state.shield), true)
		history.append(state)
	return history

func test_parry_rollback() -> void:
	var initial := {"meter": 320, "fatigue": 3, "press": -1, "shield": 40}
	var success := replay_parry(initial, 1, 28)
	var miss := replay_parry(initial, 1, 27)
	check(success.back().shield == 55 and miss.back().shield == 40, "restore 15 percent of maximum")
	check(success.back().meter == 384 and success.back().fatigue == 1, "parry rewards once")
	check(miss.back().meter == 320 and miss.back().fatigue == 3, "no reward on miss")
	for depth in range(4, 8):
		var corrected := success.slice(0, 30 - depth)
		corrected.append_array(replay_parry(corrected.back(), 31 - depth, 27))
		check(corrected == miss, "remove predicted parry reward at depth %d" % depth)

func test_counterplay() -> void:
	for successes in range(3):
		var first := 5 + successes
		check(Parry.judge(Parry.Attack.NORMAL, true, first, 7, false, successes) == Parry.Result.PARRIED,
				"first valid tick for parry %d" % (successes + 1))
		check(Parry.judge(Parry.Attack.NORMAL, true, first - 1, 7, false, successes) == Parry.Result.EARLY,
				"too early for parry %d" % (successes + 1))
	check(Parry.judge(Parry.Attack.NORMAL, true, 7, 7, false, 3) == Parry.Result.EXCLUDED, "no fourth parry")
	for priority in range(1, 5):
		check(Rules.clash(priority, priority) == Rules.Clash.BOTH_RECOIL, "equal clash %d" % priority)
		for weaker in range(1, priority):
			check(Rules.clash(priority, weaker) == Rules.Clash.FIRST_WINS, "first attack stronger")
			check(Rules.clash(weaker, priority) == Rules.Clash.SECOND_WINS, "second attack stronger")
	check(Defense.perfect_dodge(1, 1, true), "last remaining protected tick")
	check(Defense.perfect_dodge(2, 4, true), "second protected tick")
	check(not Defense.perfect_dodge(3, 4, true), "ordinary dodge")
	check(not Defense.perfect_dodge(1, 0, true), "exhausted dodge")
	check(not Defense.perfect_dodge(1, 4, false), "empty dodge")
	check(Defense.perfect_recovery(12) == 9 and Defense.perfect_recovery(13) == 10, "perfect recovery")
	check(8 * Meter.PERFECT_DODGE == Meter.SEGMENT, "perfect dodge earns one eighth")
	check(8 * Meter.FIRST_EQUAL_CLASH == Meter.SEGMENT, "first equal clash earns one eighth")

func replay_reflections(snapshot: Dictionary, first: int, owners: Dictionary) -> Array:
	var history := []
	var projectile := snapshot
	for tick in range(first, 16):
		if owners.has(tick):
			projectile = Parry.reflect(projectile.count, owners[tick])
		history.append(projectile)
	return history

func test_reflections() -> void:
	var initial := {"owner": 0, "count": 0, "percent": 100, "destroyed": false}
	var owners := {1: 1, 4: 0, 7: 2, 12: 3}
	var predicted := replay_reflections(initial, 1, owners)
	for tick in [1, 4, 7, 12]:
		var shot: Dictionary = predicted[tick - 1]
		check(shot.owner == owners[tick] and shot.percent == {1: 125, 4: 150, 7: 175, 12: 200}[tick],
				"reflection ownership and scaling on tick %d" % tick)
	check(Parry.reflect(predicted.back().count, 1) == {"destroyed": true}, "harmless fifth reflection")
	owners[12] = 1
	var expected := replay_reflections(initial, 1, owners)
	for depth in range(4, 8):
		var corrected := predicted.slice(0, 15 - depth)
		corrected.append_array(replay_reflections(corrected.back(), 16 - depth, owners))
		check(corrected == expected and corrected.back().owner == 1, "correct projectile owner at depth %d" % depth)

func test_last_laugh() -> void:
	var life := Meter.Allowance.LIFE
	var cost := 2 * Meter.SEGMENT
	for mode in [Meter.Mode.PARTY, Meter.Mode.DUEL, Meter.Mode.DOUBLES]:
		check(Meter.allowance(mode, false) == life, "per life or stock")
	check(Meter.allowance(Meter.Mode.TOUR, false) == Meter.Allowance.ENCOUNTER, "per encounter")
	check(Meter.allowance(Meter.Mode.RANKED, false) == Meter.Allowance.OFF, "ranked disabled")
	check(Meter.allowance(Meter.Mode.PRIVATE, false, false) == Meter.Allowance.OFF, "private toggle off")
	check(Meter.allowance(Meter.Mode.PRIVATE, false, true) == life, "private toggle on")
	check(Meter.allowance(Meter.Mode.TRAINING, true, true, true) == Meter.Allowance.OFF, "sudden death wins")
	var practice := Meter.allowance(Meter.Mode.TRAINING, false, true, true)
	check(Meter.can_last_laugh(practice, cost, true, 1), "unlimited practice repeats")
	for ticks in range(-1, 8):
		check(Meter.can_last_laugh(life, cost, false, ticks) == (ticks >= 1 and ticks <= 6),
				"window with %d ticks remaining" % ticks)
	check(not Meter.can_last_laugh(life, cost - 1, false, 3), "insufficient meter")
	check(not Meter.can_last_laugh(life, cost, true, 3), "already spent")
	check(Meter.brake(20) == 8 and Meter.brake(-20) == -20, "brake outward only")
	var laugh := Meter.defensive_press(true, true, true, Meter.CAP, life, false, 2)
	check(laugh.action == Meter.Action.LAST_LAUGH and laugh.meter == cost and laugh.spent, "one launch cost")
	var escape := Meter.defensive_press(true, false, true, Meter.CAP, life, false, 0)
	check(escape.action == Meter.Action.ESCAPE and escape.meter == Meter.SEGMENT, "one combo cost")
	var blocked := Meter.defensive_press(true, true, true, Meter.CAP, Meter.Allowance.OFF, false, 2)
	check(blocked.action == Meter.Action.NONE and blocked.meter == Meter.CAP, "no fallback during launch")
	var held := Meter.defensive_press(false, true, true, Meter.CAP, life, false, 1)
	check(held.action == Meter.Action.NONE and held.meter == Meter.CAP, "no press edge")

# A straight launch toward a fixed boundary. Re-evaluate the forecast each tick.
func replay_launch(snapshot: Dictionary, first: int, press: int) -> Array:
	var state := snapshot
	var history := []
	for tick in range(first, 11):
		@warning_ignore("integer_division")
		var remaining: int = (state.distance + state.speed - 1) / state.speed
		var event := Meter.defensive_press(tick == press, true, false, state.meter,
				Meter.Allowance.LIFE, state.spent, remaining)
		var speed: int = Meter.brake(state.speed) if event.action == Meter.Action.LAST_LAUGH else state.speed
		state = {"distance": state.distance - speed, "speed": speed, "meter": event.meter, "spent": event.spent}
		history.append(state)
	return history

func test_launch_rollback() -> void:
	var initial := {"distance": 100, "speed": 10, "meter": Meter.CAP, "spent": false}
	var predicted := replay_launch(initial, 1, -1)
	check(predicted.back().distance == 0, "unopposed launch reaches the boundary")
	check(replay_launch(initial, 1, 4) == predicted, "seven ticks early")
	for depth in range(4, 8):
		var first := 11 - depth
		var press := maxi(first, 5)
		var expected := replay_launch(initial, 1, press)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_launch(corrected.back(), first, press))
		check(corrected == expected and corrected.back().distance > 0 and corrected.back().meter == 512,
				"late save input at rewind depth %d" % depth)

func test_ranked_set() -> void:
	var state := Ranked.start()
	check(not Ranked.can_rematch(state), "no rematch before the set ends")
	state = Ranked.confirm(state, 1, Ranked.Result.FIRST)
	state = Ranked.resolve_pause(Ranked.disconnect_player(state, 0), 10000, true)
	var replay := Ranked.confirm(state, 2, Ranked.Result.DRAW)
	check(replay.phase == Ranked.Phase.REPLAY and replay.first == 1 and replay.second == 0,
			"replay keeps the score")
	check(replay.reconnects == [true, false] and not Ranked.can_rematch(replay), "replay keeps reconnect history")
	check(Ranked.confirm(replay, 2, Ranked.Result.DRAW) == replay, "duplicate draw ignored")
	var drawn := Ranked.confirm(replay, 3, Ranked.Result.DRAW)
	check(drawn.phase == Ranked.Phase.DRAW and drawn.first == 1, "two draws override a lead")
	check(Ranked.counts_for_placement(drawn, false), "drawn set counts once")
	check(not Ranked.counts_for_placement(drawn, true), "verified failure excluded")
	check(not Ranked.counts_for_placement(replay, false), "unfinished set excluded")
	check(Ranked.confirm(drawn, 4, Ranked.Result.FIRST) == drawn, "final result is stable")
	var reply := Ranked.confirm(replay, 3, Ranked.Result.SECOND)
	var later := Ranked.confirm(reply, 4, Ranked.Result.DRAW)
	check(later.phase == Ranked.Phase.REPLAY and later.first == 1 and later.second == 1,
			"a win breaks the draw streak")
	var won := Ranked.confirm(later, 5, Ranked.Result.SECOND)
	check(won.phase == Ranked.Phase.SECOND_WINS and Ranked.can_rematch(won), "second player wins 2-1")
	var extra := Ranked.rematch(won)
	check(extra.first == 0 and extra.second == 0 and extra.reconnects == [false, false], "fresh rematch")
	extra = Ranked.confirm(extra, 1, Ranked.Result.DRAW)
	extra = Ranked.confirm(extra, 2, Ranked.Result.FIRST)
	extra = Ranked.confirm(extra, 3, Ranked.Result.FIRST)
	check(extra.phase == Ranked.Phase.FIRST_WINS and not Ranked.can_rematch(extra), "return to queue after rematch")
	check(Ranked.reconnect_status(0, false) == Ranked.Connection.PAUSE, "pause on disconnect")
	check(Ranked.reconnect_status(29999, true) == Ranked.Connection.RESUME, "return before expiry")
	check(Ranked.reconnect_status(30000, false) == Ranked.Connection.FORFEIT, "forfeit at expiry")
	check(Ranked.reconnect_status(30001, true) == Ranked.Connection.FORFEIT, "return too late")

func test_ranked_policy() -> void:
	check(Ranked.matchmaking_rating(1600, 1200) == 1480, "account weight")
	check(Ranked.matchmaking_rating(1200, 1600) == 1320, "fighter weight")
	check(Ranked.placement_target(false) == 10 and Ranked.placement_target(true) == 5, "placement sets")
	var original := Ranked.start()
	var paused := Ranked.disconnect_player(original, 0)
	check(paused.paused_player == 0 and original.reconnects == [false, false], "snapshot intact")
	check(Ranked.disconnect_player(paused, 0) == paused, "duplicate pause ignored")
	check(Ranked.confirm(paused, 1, Ranked.Result.FIRST) == paused, "score frozen")
	var resumed := Ranked.resolve_pause(paused, 29999, true)
	var other := Ranked.disconnect_player(resumed, 1)
	check(other.paused_player == 1 and other.reconnects == [true, true], "independent pause")
	var both := Ranked.resolve_pause(other, 1500, true)
	check(Ranked.disconnect_player(both, 0).phase == Ranked.Phase.SECOND_WINS, "first player forfeits")
	check(Ranked.disconnect_player(both, 1).phase == Ranked.Phase.FIRST_WINS, "second player forfeits")
	check(Ranked.resolve_pause(other, 30000, false).phase == Ranked.Phase.FIRST_WINS, "timeout awards set")
	var history := {}
	var delays := [0, 300, 900, 3600, 21600, 86400, 86400]
	for i in range(delays.size()):
		check(Ranked.restriction_seconds(history, 90000, false) == delays[i], "restriction %d" % (i + 1))
		history[i] = 89900 + i
	check(Ranked.restriction_seconds(history, 90000, true) == 0, "verified outage exempt")
	check(Ranked.restriction_seconds(history, 180000, false) == 0, "old offenses expire")
	check(Ranked.restriction_seconds({1: 3600, 2: 3601}, 90000, false) == 300, "rolling day boundary")

func test_tournament() -> void:
	var draw := Tournament.Outcome.DRAW
	check(Tournament.elimination(draw, 0) == Tournament.Next.REPLAY, "first draw replays")
	for prior in [1, 2, 5]:
		check(Tournament.elimination(draw, prior) == Tournament.Next.TIEBREAKER, "decider until a win")
	check(Tournament.elimination(Tournament.Outcome.FIRST_WIN, 3) == Tournament.Next.RECORD_WIN, "decider winner")
	var rules := Tournament.tiebreaker_rules()
	check(rules.stocks == 1 and rules.damage == 100 and rules.shrinking_zones, "decider start")
	check(not rules.items and not rules.hazards and not rules.last_laugh, "decider exclusions")
	check(Tournament.round_robin_points(draw) == [1, 1], "draw splits points")
	check(Tournament.round_robin_points(Tournament.Outcome.FIRST_WIN) == [3, 0], "first player points")
	check(Tournament.round_robin_points(Tournament.Outcome.SECOND_WIN) == [0, 3], "second player points")

func test_mastery() -> void:
	var initial := {"ruckus": 4, "max": 49}
	var earned := Mastery.advance(initial, "ruckus", 15)
	check(earned.rewards.size() == 3, "cross three mastery milestones")
	check(earned.rewards[0].reward == "profile_icon" and earned.rewards[2].reward == "victory_pose",
			"mastery milestone order")
	check(initial.ruckus == 4 and earned.levels.max == 49, "independent fighter records")
	var restored: Dictionary = JSON.parse_string(JSON.stringify(earned.levels))
	check(Mastery.advance(restored, "ruckus", 15).rewards.is_empty(), "no duplicate reward after reload")
	var older := Mastery.advance(restored, "ruckus", 5)
	check(older.levels.ruckus == 15 and older.rewards.is_empty(), "old level cannot undo progress")
	var final_tier := Mastery.advance(restored, "max", 51)
	check(final_tier.levels.max == 50 and final_tier.rewards.size() == 1, "level cap")
	check(final_tier.rewards[0].reward == "mastery_costume", "Max mastery costume")
	check(Mastery.advance({}, "gus", 50).rewards.size() == 10, "ten milestones")

func test_takeover() -> void:
	var recording := {"simulation": 1, "version": "test-1", "revision": 7, "patch": "test-A",
			"rules": {"shove_delay": 7}, "inputs": []}
	for tick in range(1, 31):
		recording.inputs.append([tick == 23, tick == 30])
	var original := recording.duplicate(true)
	check(Replay.unavailable_reason(recording, [1], [7, 8]).is_empty(), "old patch data available")
	check(Replay.unavailable_reason(recording, [2], [7]).contains("test-1"), "missing simulation explained")
	check(Replay.unavailable_reason(recording, [1], [8]).contains("test-A"), "missing data explained")
	var practice := []
	for tick in range(1, 31):
		var row: Array = recording.inputs[tick - 1]
		if tick >= 22:
			row = Replay.takeover_inputs(row, {0: tick == 22})
		practice.append(row)
	check(practice[29][1] and not practice[22][0], "preserve slam and replace original shove")
	check(board_finish(recording.inputs, recording.rules.shove_delay) == 1, "original tie favors Gus")
	check(board_finish(practice, recording.rules.shove_delay) == -1, "earlier shove reverses board")
	check(recording == original, "takeover and compatibility checks preserve the recording")
	var recorded := [{"jump": false}, {"jump": false}, {"jump": true}]
	var overrides := {0: {"jump": true}, 1: {"jump": true}}
	var local := Replay.takeover_inputs(recorded, overrides)
	check(local[0].jump and local[1].jump and local[2].jump, "two takeover players and one recorded rival")
	local[1].jump = false
	local[2].jump = false
	check(overrides[1].jump and recorded[2].jump, "practice edits leave input sources intact")

func test_profiles() -> void:
	var saved := {}
	for i in range(8):
		check(Profile.promote(saved, Profile.guest("Player"), str(i)), "local profile %d" % i)
	var host: Dictionary = saved["0"]
	Profile.set_preset(host, "ruckus", 1, {"palette": "red"})
	var guest := Profile.guest("Player")
	guest.mastery.ruckus = 15
	guest.controls.jump = "Y"
	guest.accessibility.reduced_flash = true
	guest.achievements.append("upstaged")
	guest.stats.wins = 4
	guest.cosmetics.title = "Rigger"
	for slot in range(1, 6):
		check(Profile.set_preset(guest, "ruckus", slot, {"palette": "blue"}), "preset %d" % slot)
	check(not Profile.set_preset(guest, "ruckus", 6, {}), "sixth preset blocked")
	Profile.set_preset(guest, "max", 1, {"palette": "gold"})
	check(not Profile.promote(saved, guest, "0"), "guest cannot overwrite host")
	check(Profile.promote(saved, guest, "new") and saved.size() == 9, "save guest alongside eight profiles")
	var expected := guest.duplicate(true)
	expected.temporary = false
	guest.mastery.ruckus = 20
	guest.presets.ruckus["1"].palette = "green"
	check(saved.new == expected, "promotion preserves session independently")
	var restored: Dictionary = JSON.parse_string(JSON.stringify(saved))
	check(restored["0"].presets.ruckus["1"].palette == "red", "host preset unchanged")
	check(restored.new.presets.ruckus["1"].palette == "blue" and restored.new.presets.max["1"].palette == "gold",
			"preset number scoped to profile and fighter")
	check(restored.new.controls.jump == "Y" and restored.new.accessibility.reduced_flash, "guest settings restored")
	var level := Profile.advance_account(89, 101)
	check(level.milestones == [90, 100] and level.recognition == [100], "ten and hundred milestones")
	check(Profile.advance_account(101, 99).milestones.is_empty(), "no duplicate milestone on older save")
	check(Profile.advance_account(989, 1001).level == 999, "account level cap")

func board_finish(inputs: Array, delay: int) -> int:
	var arrow := 1
	for i in range(inputs.size()):
		var shove: bool = i >= delay and inputs[i - delay][0]
		var state := Board.resolve(arrow, [], shove, inputs[i][1])
		if state.launch != 0:
			return state.launch
		arrow = state.arrow
	return 0

func test_party() -> void:
	var order := range(32)
	var groups := Party.groups(order)
	check(groups.size() == 4, "32 people in four groups")
	var played := []
	for group in groups:
		check(group.size() == 8, "at most eight active fighters")
		played.append_array(group)
	check(played == order, "every participant included exactly once")
	check(Party.groups(range(9)) == [range(5), range(5, 9)], "nine split five and four")
	check(Party.groups(range(12)) == [range(6), range(6, 12)], "twelve split six and six")
	check(Party.groups(range(17)) == [range(6), range(6, 12), range(12, 17)], "seventeen split six six five")
	check(Party.groups([]).is_empty(), "empty registration")
	for count in range(2, 33):
		var rotation := Party.groups(range(count))
		var combined := []
		var sizes := []
		for group in rotation:
			combined.append_array(group)
			sizes.append(group.size())
		check(combined == range(count) and sizes.min() >= 2 and sizes.max() <= 8
				and sizes.max() - sizes.min() <= 1, "balanced rotation for %d" % count)
	check(Party.groups(range(33)).is_empty(), "registration limit")
	check(Party.groups(order, 9).is_empty(), "no ninth fighter")
	check(Party.groups([0, 1, 0]).is_empty(), "no duplicate participant")
	var preset := {"fighter": "ruckus", "palette": "blue", "marker": 1, "cosmetics": {"taunt": "wave"}}
	var picks := []
	for i in range(8):
		picks.append(preset)
	var saved := picks.duplicate(true)
	var choices := Party.appearances(picks)
	var palettes := {}
	var markers := {}
	for choice in choices:
		palettes[choice.palette] = true
		markers[choice.marker] = true
	check(choices.size() == 8 and palettes.size() == 8 and markers.size() == 8, "eight Ruckus picks")
	check(Party.appearances(picks) == choices, "same order gives same appearances")
	choices[0].cosmetics.taunt = "bow"
	check(picks == saved, "temporary changes leave presets intact")
	picks[7] = {"fighter": "ruckus", "palette": "original", "marker": 2}
	var revised := Party.appearances(picks)
	check(revised[7] == picks[7], "later unique preferences preserved")
	picks[7].fighter = "max"
	picks[7].palette = "blue"
	check(Party.appearances(picks)[7].palette == "blue", "different fighters may share a palette")
	check(Party.can_join_bot(true, true, true, 0), "available casual bot")
	check(not Party.can_join_bot(true, true, true, 1), "reserved until return window expires")
	check(not Party.can_join_bot(false, true, true, 0), "no ranked drop-in")
	check(not Party.can_join_bot(true, false, true, 0), "host disabled drop-in")
	check(not Party.can_join_bot(true, true, false, 0), "no displacing a human")

func test_playlist() -> void:
	var tables := {2: [10, 1], 4: [10, 6, 3, 1], 5: [10, 7, 5, 3, 1], 8: [10, 8, 6, 5, 4, 3, 2, 1]}
	for field in range(2, 9):
		var scores := []
		for place in range(1, field + 1):
			var score := Party.points(place, field, false)
			scores.append(score)
			check(Party.points(place, field, true) == score * 2
					and Party.points(place, field, true, false) == score, "finale for %d of %d" % [place, field])
		if tables.has(field):
			check(scores == tables[field], "placement table for %d" % field)
	check(Party.points(0, 8, false) == 0 and Party.points(9, 8, false) == 0, "invalid placements")
	check(Party.survival_wave(5) == {"boss": false, "upgrade_after_clear": true}, "first upgrade")
	check(Party.survival_wave(10) == {"boss": true, "upgrade_after_clear": true}, "boss and upgrade")
	check(Party.survival_wave(11) == {"boss": false, "upgrade_after_clear": false}, "ordinary wave")
	check(Party.boss_lineup(7, true) == {"player_slots": 8, "combatants": 8}, "human boss")
	check(Party.boss_lineup(8, false) == {"player_slots": 8, "combatants": 9}, "separate AI boss")
	check(Party.boss_lineup(8, true).is_empty(), "no ninth controller")

func test_course_rules() -> void:
	var initial := Course.start()
	var off := Course.Boundary.OFF
	var recovery := Course.Boundary.CHECKPOINT
	var survival := Course.Boundary.ELIMINATION
	var cost := 180
	var fall := Course.step(initial, false, true, false, off)
	check(fall.outcome == Course.Outcome.RESPAWN and fall.next.wait == 120, "two-second fall delay")
	var waiting: Dictionary = fall.next
	for tick in range(120):
		waiting = Course.step(waiting, true, false, false, off).next
	check(waiting.wait == 0 and waiting.penalty == 0, "no second charge during respawn")
	var behind := Course.step(initial, true, true, false, off)
	check(behind.outcome == Course.Outcome.TIME_ONLY and behind.next.wait == 0
			and behind.next.penalty == cost and not behind.next.out, "off-screen fall costs time only")
	var still := Course.step(behind.next, true, false, false, off)
	check(still.next.penalty == cost and still.outcome == Course.Outcome.CONTINUE, "one charge per incident")
	var overlap := Course.step(still.next, true, false, true, recovery)
	check(overlap.next.wait == 0 and overlap.next.penalty == cost, "no delayed boundary charge")
	var back := Course.step(still.next, false, false, false, off)
	check(Course.step(back.next, true, false, false, off).next.penalty == cost * 2, "new incident")
	check(Course.step(initial, false, false, true, off).outcome == Course.Outcome.CONTINUE,
			"moving boundary disabled")
	check(Course.step(initial, false, false, true, recovery).outcome == Course.Outcome.RESPAWN,
			"checkpoint boundary")
	check(Course.step(initial, true, false, false, survival).outcome == Course.Outcome.TIME_ONLY,
			"off-screen alone never eliminates")
	var out := Course.step(initial, true, false, true, survival)
	check(out.next.out and out.next.penalty == 0 and out.next.wait == 0, "explicit survival boundary only")

func replay_course(snapshot: Dictionary, first: int, behind_from: int) -> Array:
	var history := []
	var state := snapshot
	for tick in range(first, 11):
		var event := Course.step(state, tick >= behind_from, false, false, Course.Boundary.OFF)
		history.append(event)
		state = event.next
	return history

func test_course_rollback() -> void:
	var expected := replay_course(Course.start(), 1, 11)
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_course(Course.start(), 1, first)
		check(predicted.back().next.penalty == 180, "single predicted charge")
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_course(corrected.back().next, first, 11))
		check(corrected == expected, "remove off-screen charge at rewind depth %d" % depth)

func test_course_standings() -> void:
	var ruckus := Course.adjusted_ticks(60 * 60, 2 * Course.OFFSCREEN_TICKS, 0, false)
	var gus := Course.adjusted_ticks(63 * 60, 0, 0, false)
	var max_time := Course.adjusted_ticks(62 * 60, Course.OFFSCREEN_TICKS, 0, false)
	check(ruckus == 66 * 60 and max_time == 65 * 60 and gus == 63 * 60, "adjusted finish times")
	check(gus < max_time and max_time < ruckus, "Gus wins despite crossing last")
	check(Course.adjusted_ticks(3600, 180, 2, false) == 3660, "two golden tickets")
	check(Course.adjusted_ticks(3600, 180, 2, true) == 3780, "no ticket bonus in standard time trial")
	check(Course.can_grab(-1) and not Course.can_grab(0), "grab protection starts on release")
	check(not Course.can_grab(119) and Course.can_grab(120), "grab protection lasts two seconds")

func test_community() -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/courses/backstage-sprint.json").simplify_path()
	var course: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var listing := {"creator": "tester", "course": course, "minimum": 1, "maximum": 8}
	var solo := {"creator": "other", "minimum": 1, "maximum": 1}
	check(Library.available([solo, listing], 4) == [listing], "four players skip solo-only courses")
	check(Library.supports(listing, 8) and not Library.supports(listing, 9), "course player limit")
	var saved := {}
	Library.download(saved, listing)
	course.revision = 2
	course.seed = 999
	Library.download(saved, listing)
	var offline: Dictionary = JSON.parse_string(JSON.stringify(saved))
	var old := Library.offline_course(offline, course.id, 1, 4)
	check(old.seed == 241 and Library.offline_course(offline, course.id, 2, 4).seed == 999, "offline revisions")
	old.route.clear()
	check(Library.offline_course(offline, course.id, 1, 4).route.size() == 3, "play copy preserves download")
	check(Library.offline_course(offline, course.id, 3, 4).is_empty(), "missing revision stays unavailable")
	var votes := {}
	check(Library.summary(votes, "quality").average == null, "no votes shown as unrated")
	check(not offline[course.id]["1"].has("creator"), "download omits creator account")
	check(not Library.rate(votes, "tester", "tester", true, "quality", 5), "reject self rating")
	check(not Library.rate(votes, "tester", "p1", false, "quality", 4), "require play")
	check(not Library.rate(votes, "tester", "p1", true, "quality", 6), "reject out of range")
	Library.rate(votes, "tester", "p1", true, "quality", 2)
	Library.rate(votes, "tester", "p1", true, "difficulty", 5)
	Library.rate(votes, "tester", "p1", true, "quality", 5)
	Library.rate(votes, "tester", "p2", true, "quality", 4)
	check(Library.summary(votes, "quality") == {"count": 2, "average": 4.5}, "one editable rating per player")
	check(Library.summary(votes, "difficulty") == {"count": 1, "average": 5.0}, "difficulty stays separate")

func test_workshop() -> void:
	var stats := {"plays": 32, "followers": 4, "completion_percent": 75, "average_quality": 4.5,
			"private_account": "hidden", "age": 99, "location": "hidden", "follower_ids": [1, 2]}
	var allowed := Workshop.Access.ALLOWED
	for creator in Workshop.Access.values():
		for viewer in Workshop.Access.values():
			var card := Workshop.public_profile(creator, viewer, true, 0, 0, stats)
			if creator == allowed and viewer == allowed:
				check(card == {"alias": "TurboTurnip", "plays": 32, "followers": 4,
						"completion_percent": 75, "average_quality": 4.5}, "public fields only")
			else:
				check(card.is_empty(), "restricted or unknown creator or viewer")
	check(Workshop.public_profile(allowed, allowed, false, 0, 0, stats).is_empty(), "private by choice")
	check(not Workshop.public_profile(allowed, allowed, true, 0, 0, {"followers": ["id"]}).has("followers"),
			"no follower list in count field")
	for level in Workshop.Remix.values():
		check(Workshop.can_remix(level, false) == (level != Workshop.Remix.PLAY_ONLY), "local remix permission")
		check(Workshop.can_remix(level, true) == (level == Workshop.Remix.PUBLIC), "republication permission")
	var checks_needed := {"spawns": true, "checkpoints": true, "finish": true, "no_permanent_traps": true,
			"completion_run": true, "player_counts": true, "performance": true, "object_limit": true}
	check(Workshop.ready_to_publish(checks_needed), "all publication checks passed")
	for key in checks_needed:
		var partial := checks_needed.duplicate()
		partial.erase(key)
		check(not Workshop.ready_to_publish(partial), "missing check " + key)
		partial[key] = false
		check(not Workshop.ready_to_publish(partial), "failed check " + key)

func test_workshop_access() -> void:
	var teen := Workshop.AgeGroup.TEEN
	var adult := Workshop.AgeGroup.ADULT
	var child := Workshop.AgeGroup.CHILD
	check(Workshop.public_alias(1, 1) == "DiscoBadger" and Workshop.public_alias(-1, 0).is_empty(), "approved words")
	check(Workshop.profile_access(teen, true) == Workshop.Access.ALLOWED, "eligible teen")
	check(Workshop.profile_access(child, true) == Workshop.Access.RESTRICTED, "child profile hidden")
	check(Workshop.profile_access(adult, false) == Workshop.Access.RESTRICTED, "privacy setting wins")
	for channel in [Workshop.Channel.TEXT, Workshop.Channel.VOICE]:
		check(Workshop.can_communicate(teen, adult, channel, true, true), "eligible pair")
		check(not Workshop.can_communicate(teen, adult, channel, true, false), "recipient blocked")
		check(not Workshop.can_communicate(teen, adult, channel, false, true), "sender blocked")
		for group in [child, Workshop.AgeGroup.UNKNOWN]:
			check(not Workshop.can_communicate(group, adult, channel, true, true), "no free chat out")
			check(not Workshop.can_communicate(adult, group, channel, true, true), "no free chat in")
	check(Workshop.can_communicate(child, teen, Workshop.Channel.PRESET, true, true), "permitted wheel")
	check(not Workshop.can_communicate(child, teen, Workshop.Channel.PRESET, false, true), "blocked wheel")

func test_course_records() -> void:
	var board := {}
	var race := Records.Objective.RACE
	var id := Records.key("course-a", 1, "route", "standard", "solo", race)
	check(not board.has(id), "unplayed course")
	for ticks in [3960, 3780, 3900]:
		Records.submit(board, "course-a", 1, "route", "standard", "solo", race, ticks, true)
	check(board[id] == 3780, "fastest adjusted result")
	check(not Records.submit(board, "course-a", 1, "route", "standard", "solo", race, 1, false),
			"ineligible result ignored")
	Records.submit(board, "course-a", 2, "route", "standard", "solo", race, 5000, true)
	Records.submit(board, "course-b", 1, "route", "standard", "solo", race, 100, true)
	Records.submit(board, "course-a", 1, "route", "casual", "solo", race, 150, true)
	Records.submit(board, "course-a", 1, "route", "standard", "duo", race, 200, true)
	Records.submit(board, "course-a", 1, "alternate", "standard", "solo", race, 300, true)
	check(board.size() == 6 and board[id] == 3780, "separate comparable records")
	for goal in [Records.Objective.POINTS, Records.Objective.SURVIVAL]:
		for result in [100, 450, 200]:
			Records.submit(board, "course-a", 1, "route", "standard", "solo", goal, result, true)
		check(board[Records.key("course-a", 1, "route", "standard", "solo", goal)] == 450, "highest result wins")

func test_standings() -> void:
	var race := Records.Objective.RACE
	# Later submissions can finish verification first.
	var runs := [
		{"entrant": "b", "sequence": 3, "value": 2529, "verified": true},
		{"entrant": "c", "sequence": 2, "value": 2543, "verified": true},
		{"entrant": "a", "sequence": 1, "value": 2529, "verified": true},
		{"entrant": "a", "sequence": 4, "value": 2529, "verified": true},
		{"entrant": "d", "sequence": 5, "value": 2200, "verified": false},
	]
	var result := Records.standings(race, runs)
	check(result == [
		{"rank": 1, "value": 2529, "sequence": 1},
		{"rank": 1, "value": 2529, "sequence": 3},
		{"rank": 3, "value": 2543, "sequence": 2}
	], "oldest first, shared rank, no duplicate or pending result")
	check(Records.standings(race, []).is_empty(), "unclaimed record")
	check(runs[0].sequence == 3, "sorting leaves submission history intact")
	runs.reverse()
	check(Records.standings(race, runs) == result, "tie order independent of verification order")
	for goal in [Records.Objective.POINTS, Records.Objective.SURVIVAL]:
		var high := Records.standings(goal, runs)
		check(high[0].sequence == 2 and high[1].rank == 2 and high[2].rank == 2
				and high[1].sequence == 1, "higher scores first with shared second place")
	runs.append({"entrant": "b", "sequence": 6, "value": 2528, "verified": true})
	var faster := Records.standings(race, runs)
	check(faster.size() == 3 and faster[0].sequence == 6 and faster[1].rank == 2, "one tick faster wins")
	check(Records.beats(race, 2528, 2529) and not Records.beats(race, 2529, 2529), "strict builder time")
	check(Records.beats(Records.Objective.POINTS, 51, 50), "strict builder score")
	var original := Records.board_revision(0, 1, false, true)
	var painted := Records.board_revision(original, 2, true, true)
	check(painted == 1 and Records.board_revision(painted, 3, true, true) == 1, "cosmetic revision chain")
	check(Records.board_revision(painted, 3, false, true) == 3, "new obstacle gets new board")
	check(Records.board_revision(painted, 3, true, false) == 3, "unvalidated change cannot inherit")

func fighter_data(slug: String) -> Dictionary:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/" + slug + ".json").simplify_path()
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _initialize() -> void:
	var rig_path := ProjectSettings.globalize_path("res://").path_join("../data/arenas/stunt-rig.json").simplify_path()
	var rig = JSON.parse_string(FileAccess.get_file_as_string(rig_path))
	if not rig is Dictionary:
		printerr("Missing Stunt Rig data")
		quit(1)
		return
	check(int(rig.ticks_per_second) == Engine.physics_ticks_per_second, "simulation rate")
	check(rig.springboard.same_tick_winner == "slam", "tie rule")
	check(Board.resolve(1, [1], false, false).arrow == -1, "land on right")
	check(Board.resolve(-1, [-1], false, false).arrow == 1, "land on left")
	check(Board.resolve(1, [], false, false).arrow == 1, "walk across")
	check(Board.resolve(1, [-1, 1], false, false) == Board.resolve(1, [1, -1], false, false), "slot order")
	check(Board.resolve(-1, [1, -1], false, false).arrow == -1, "equal landings")
	check(Board.resolve(1, [1], true, true).launch == 1, "slam wins simultaneous contact")
	for example in rig.reversal_examples:
		var arrow := 1
		var launch := 0
		for tick in range(1, 31):
			var state := Board.resolve(arrow, [], tick == int(example.shove_start) + 7, tick == 30)
			arrow = state.arrow
			launch = state.launch
		check(launch == (-1 if example.winner == "shove" else 1), "shove start " + str(example.shove_start))
	test_rollback()
	test_spotlight()
	test_boingo()
	PeckTests.run(check)
	SqueezingtonTests.run(check)
	FenderTests.run(check)
	ZipTests.run(check)
	SlushTests.run(check)
	DustyTests.run(check)
	SwoopTests.run(check)
	LumiTests.run(check)
	BigTopTests.run(check)
	DJClawsTests.run(check)
	StringsTests.run(check, fighter_data("madame-strings"))
	ShatterTests.run(check, fighter_data("madame-shatter"))
	RibbitTests.run(check, fighter_data("professor-ribbit"))
	test_limited_edition()
	test_match_rules()
	test_finish_rollback()
	test_defense()
	test_fatigue()
	test_scaling()
	test_parry()
	test_parry_rollback()
	test_counterplay()
	test_reflections()
	test_last_laugh()
	test_launch_rollback()
	test_ranked_set()
	test_ranked_policy()
	test_tournament()
	test_mastery()
	test_takeover()
	test_profiles()
	test_party()
	test_playlist()
	test_course_rules()
	test_course_rollback()
	test_course_standings()
	test_community()
	test_workshop()
	test_workshop_access()
	test_course_records()
	test_standings()
	print("Simulation checks: ", checks, ", failures: ", failures)
	quit(1 if failures else 0)
