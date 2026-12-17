extends RefCounted

const Dusty = preload("res://simulation/dusty.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Parry = preload("res://simulation/parry.gd")

static func run(check: Callable) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/dusty.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	check.call(data.air_jumps == 2, "Dusty has two air jumps")
	var standing := Dusty.pose(Dusty.Action.STAND, data)
	var roll := Dusty.pose(Dusty.Action.SPRINT, data)
	check.call(roll.rolling and roll.height < standing.height, "sprint rolls automatically")
	check.call(Dusty.contact(standing, Dusty.Contact.STRIKE, 75).hit
			and not Dusty.contact(roll, Dusty.Contact.STRIKE, 75).hit, "only the roll clears the high swing")
	check.call(not Dusty.contact(roll, Dusty.Contact.STRIKE, 60).hit
			and Dusty.contact(roll, Dusty.Contact.STRIKE, 59).hit, "one unit of overlap connects")
	for kind in [Dusty.Contact.STRIKE, Dusty.Contact.GRAB, Dusty.Contact.FLOOR_HAZARD]:
		check.call(Dusty.contact(roll, kind).hit, "rolling remains vulnerable to contact %d" % kind)
	check.call(roll.speed_percent == 100 and Dusty.pose(Dusty.Action.SPRINT, data, true).speed_percent == 75,
			"turning while rolling requests a speed loss")
	for action in [Dusty.Action.ATTACK, Dusty.Action.JUMP]:
		var transition := Dusty.pose(action, data)
		check.call(not transition.rolling and transition.height == standing.height, "immediate exit from roll")
	var pile := Dusty.pose(Dusty.Action.COUNTER, data)
	var counter := Dusty.contact(pile, Dusty.Contact.STRIKE)
	check.call(counter.countered and not counter.hit, "Take Two catches a strike")
	for kind in [Dusty.Contact.GRAB, Dusty.Contact.FLOOR_HAZARD]:
		var bypass := Dusty.contact(pile, kind)
		check.call(bypass.hit and not bypass.countered, "no counter against grab or floor hazard")
	check.call(not Dusty.contact(standing, Dusty.Contact.STRIKE).countered, "no counter outside window")
	test_vault(check, Dusty.special(10, false, 0, data))
	test_enhancements(check, data)
	test_boots_first(check, data)
	test_stunt(check)
	test_dash(check, data)
	test_timeline(check, data)

static func test_dash(check: Callable, data: Dictionary) -> void:
	var ticks := 0
	for elapsed in range(1, 32):
		ticks = Dusty.sprint_ticks(ticks, true, data)
		var hit := Dusty.rolling_thunder(ticks, false, data)
		var miss := Dusty.rolling_thunder(ticks, true, data)
		check.call(hit.damage == (12 if elapsed >= 30 else 9) and hit.recovery_override == null
				and miss.damage == 0 and miss.recovery_override == (24 if elapsed >= 30 else null),
				"Rolling Thunder after %d ticks" % elapsed)
	check.call(Dusty.sprint_ticks(ticks, false, data) == 0, "interruption clears a full sprint")
	for depth in range(4, 8):
		var interrupted := 31 - depth
		var clean := 0
		var predicted := 0
		var saved := 0
		for tick in range(1, 31):
			if tick == interrupted:
				saved = predicted
			predicted = Dusty.sprint_ticks(predicted, true, data)
			clean = Dusty.sprint_ticks(clean, tick != interrupted, data)
		for tick in range(interrupted, 31):
			saved = Dusty.sprint_ticks(saved, tick != interrupted, data)
		check.call(saved == clean and Dusty.rolling_thunder(predicted, false, data).damage == 12
				and Dusty.rolling_thunder(saved, false, data).damage == 9,
				"late sprint break removes charged dash at depth %d" % depth)

static func test_timeline(check: Callable, data: Dictionary) -> void:
	var totals := [0, 0, 0, 0, 0, 0, 0, 0]
	var wave := 120 + int(data.playtest.shockwave_delay_ticks)
	for tick in range(wave + 2):
		# Slot zero performs. One dodges all scenery, two dodges the second wall.
		var result := Dusty.stunt_tick(tick, 0xfe, 6 if tick == 90 else 2, data)
		var expected := 4 if tick in [60, 90, 120] else (18 if tick == wave else 0)
		check.call(result.damage_per_hit == expected and result.launch == (0xfe if tick == wave else 0),
				"only shockwave launches, timeline tick %d" % tick)
		for slot in range(8):
			if result.hits & (1 << slot):
				totals[slot] += result.damage_per_hit
	check.call(totals == [0, 18, 26, 30, 30, 30, 30, 30], "openings only protect against scenery")
	for depth in range(4, 8):
		var first := 91 - depth
		var predicted := 0
		var corrected := 0
		var clean := 0
		for tick in range(91):
			predicted += int(Dusty.stunt_tick(tick, 2, 0, data).damage_per_hit)
			clean += int(Dusty.stunt_tick(tick, 2, 2 if tick == 90 else 0, data).damage_per_hit)
			if tick < first:
				corrected = predicted
		for tick in range(first, 91):
			corrected += int(Dusty.stunt_tick(tick, 2, 2 if tick == 90 else 0, data).damage_per_hit)
		check.call(corrected == clean and corrected == 4 and predicted == 8,
				"late opening avoids second collapse at depth %d" % depth)

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	var unit := Meter.SEGMENT
	for slot in range(9, 13):
		var paid := Dusty.special(slot, true, unit + 1, data)
		check.call(paid.enhanced and paid.meter == 1, "one segment for Dusty special %d" % slot)
		var low := Dusty.special(slot, true, unit - 1, data)
		check.call(low == Dusty.special(slot, false, unit - 1, data) and low.meter == unit - 1
				and not low.enhanced, "insufficient meter preserves base move %d" % slot)
		var normal := Dusty.special(slot, false, unit, data)
		check.call(not normal.enhanced and normal.meter == unit, "no automatic spend %d" % slot)
	var pull := Dusty.special(9, true, unit, data)
	var base := Dusty.special(9, false, unit, data)
	check.call(pull.pull_reach_width_percent == 210 and base.pull_reach_width_percent == 150
			and pull.damage == 8 and base.damage == 8, "Prairie Cyclone changes only pull reach")
	var sky := Dusty.special(11, true, unit, data)
	var spring := Dusty.special(11, false, unit, data)
	check.call(sky.height_percent == 390 and sky.limited_steering and spring.height_percent == 300
			and not spring.limited_steering, "Sky High rises higher with steering")
	var lucky := Dusty.special(12, true, unit, data)
	var counter := Dusty.special(12, false, unit, data)
	for move_data in [counter, lucky]:
		var last := 10 if move_data.enhanced else 8
		check.call(Dusty.take_two(move_data, last, Dusty.Contact.STRIKE).damage == 14,
				"last active counter frame still deals 14")
		for offset in range(1, 30):
			var miss := Dusty.take_two(move_data, last + offset, Dusty.Contact.STRIKE)
			check.call(miss.recovering == (offset <= 28) and miss.damage == 0,
					"counter miss recovery frame %d" % offset)
	for frame in range(12):
		var regular := Dusty.take_two(counter, frame, Dusty.Contact.STRIKE)
		var extended := Dusty.take_two(lucky, frame, Dusty.Contact.STRIKE)
		check.call(regular.knockback_percent == (100 if frame in range(1, 9) else 0)
				and extended.knockback_percent == (115 if frame in range(1, 11) else 0),
				"Third Time Lucky counter frame %d" % frame)
	for kind in [Dusty.Contact.GRAB, Dusty.Contact.FLOOR_HAZARD]:
		check.call(not Dusty.take_two(lucky, 9, kind).countered, "extended counter still bypassed")
	var move := Dusty.special(10, true, unit, data)
	var miss := Dusty.begin_vault(0, 1, {1: 276}, move, 0)
	check.call(move.meter == 0 and miss.remaining == 30 and not miss.can_adjust,
			"one unit beyond Double Feature reach still costs meter and recovery")
	var start := Dusty.begin_vault(0, -1, {1: -275}, move, 0)
	check.call(start.target == 1 and start.can_adjust and start.jumps == 0, "exact enhanced vault limit")
	var basic := Dusty.begin_vault(0, 1, {1: 200}, Dusty.special(10, false, unit, data), 1)
	check.call(not basic.can_adjust, "base vault has no adjustment")
	for guard in [Dusty.Guard.SHIELD, Dusty.Guard.PARRY]:
		var defended := Dusty.vault_tick(start, false, true, true, false, guard, 1)
		check.call(not defended.hit and defended.adjustment == 0 and not defended.state.can_adjust
				and (defended.blocked or defended.parried), "defense ends enhanced vault before steering")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_steer(start, 1, -1)
		var clean := replay_steer(start, 1, first)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_steer(corrected.back().state, first, first))
		check.call(corrected == clean and corrected[first - 1].adjustment == -50
				and corrected.back().adjustment == 0 and predicted.back().adjustment == 50
				and corrected.back().state.jumps == 0, "late steering replaces the single turn at depth %d" % depth)

static func replay_steer(initial: Dictionary, first: int, turn: int) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var steer := -1 if tick == turn else (1 if tick == 10 else 0)
		var result := Dusty.vault_tick(state, false, false, false, false, Dusty.Guard.OPEN, steer)
		history.append(result)
		state = result.state
	return history

static func test_vault(check: Callable, data: Dictionary) -> void:
	var miss := Dusty.begin_vault(0, 1, {1: -5, 2: 201}, data, 1)
	check.call(miss.phase == Dusty.Vault.STUMBLE and miss.target == -1, "no rival ahead within reach")
	check.call(miss.remaining == 30 and miss.jumps == 1, "no target costs 30 frames and no jump")
	var recovering := miss
	for elapsed in range(1, 31):
		var tick := Dusty.vault_tick(recovering, false, true, true, true)
		recovering = tick.state
		check.call(not tick.hit and recovering.remaining == 30 - elapsed
				and recovering.phase == (Dusty.Vault.STUMBLE if elapsed < 30 else Dusty.Vault.COMPLETE),
				"stumble recovery after %d ticks" % elapsed)
	var takeoff := Dusty.begin_vault(0, -1, {3: -200, 2: 5}, data, 2)
	check.call(takeoff.target == 3 and takeoff.phase == Dusty.Vault.AIRBORNE, "left-facing vault at reach limit")
	var tie := Dusty.begin_vault(0, 1, {7: 20, 4: 20, 1: 40}, data, 0)
	check.call(tie.target == 4 and tie == Dusty.begin_vault(0, 1, {1: 40, 4: 20, 7: 20}, data, 0),
			"nearest vault tie resolves independently of input order")
	var guarded := {1: Dusty.Guard.INVINCIBLE, 2: Dusty.Guard.SHIELD}
	check.call(Dusty.begin_vault(50, 1, {1: 60}, data, 2, guarded).target == -1, "invincible rival cannot trigger")
	for jumps in range(3):
		var approach := Dusty.begin_vault(50, 1, {1: 60, 2: 250, 3: 251}, data, jumps, guarded)
		check.call(approach.target == 2 and approach.jumps == jumps, "shielded rival at two widths eligible")
		var shield := Dusty.vault_tick(approach, false, true, true, false, Dusty.Guard.SHIELD)
		check.call(shield.blocked and not shield.hit and not shield.meteor and shield.state.jumps == jumps,
				"guarded landing preserves %d air jumps" % jumps)
		var release := Dusty.vault_tick(approach, false, true, true, false)
		check.call(release.meteor and release.state.jumps == jumps, "released shield exposes rival on descent")
	var judged := Parry.judge(Parry.Attack.SPECIAL, true, 10, 12)
	var guard := Dusty.Guard.PARRY if judged == Parry.Result.PARRIED else Dusty.Guard.OPEN
	var parry := Dusty.vault_tick(takeoff, false, true, true, false, guard)
	check.call(parry.parried and not parry.hit and not parry.meteor, "directional parry cancels descending kick")
	var invulnerable := Dusty.vault_tick(takeoff, false, true, true, false, Dusty.Guard.INVINCIBLE)
	check.call(not invulnerable.hit and not invulnerable.meteor, "late invincibility avoids the descending kick")
	var precise := Dusty.vault_tick(takeoff, false, true, true, false)
	var ordinary := Dusty.vault_tick(takeoff, false, true, false, false)
	check.call(precise.meteor and ordinary.hit and not ordinary.meteor and precise.damage == 12
			and ordinary.damage == 12 and parry.damage == 0, "only a precise vault kick meteors")
	check.call(not Dusty.vault_tick(precise.state, false, true, true, false).hit, "kick resolves once")
	var landed := Dusty.vault_tick(takeoff, false, false, true, true)
	check.call(not landed.hit and landed.state.phase == Dusty.Vault.STUMBLE and landed.state.remaining == 30,
			"landing after a missed kick starts recovery")
	var clash := Dusty.vault_tick(takeoff, true, true, true, false)
	check.call(not clash.hit and clash.state.phase == Dusty.Vault.INTERRUPTED, "interception takes priority in trial")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay(takeoff, 1, -1)
		var clean := replay(takeoff, 1, first)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay(corrected.back().state, first, first))
		check.call(corrected == clean and predicted.back().meteor and not corrected.back().hit,
				"late vault interception cancels predicted kick at depth %d" % depth)

static func test_boots_first(check: Callable, data: Dictionary) -> void:
	for jumps in range(3):
		for ready in [true, false]:
			var dive := Dusty.begin_dive(jumps, ready)
			var perfect := Dusty.boots_first(dive, data, true, true, true)
			check.call(perfect.bounce_height_percent == 100 and perfect.meteor and perfect.damage == 13 and perfect.state.jumps == jumps
					and perfect.state.recovery_ready == ready, "one-height bounce preserves air resources")
			var repeated := Dusty.boots_first(perfect.state, data, true, true, true)
			check.call(repeated.bounce_height_percent == 0 and not repeated.meteor, "one bounce per dive")
	var start := Dusty.begin_dive(0, false)
	var late := Dusty.boots_first(start, data, true, false, false)
	check.call(late.bounce_height_percent == 100 and not late.meteor, "ordinary stomp still bounces")
	var fall := Dusty.boots_first(start, data, false, true, false)
	check.call(fall.state == start and not fall.meteor and fall.bounce_height_percent == 0, "normal fall offstage")
	var miss := Dusty.boots_first(start, data, false, false, true)
	var block := Dusty.boots_first(start, data, true, true, true, Dusty.Guard.SHIELD)
	for impact in [miss, block]:
		var duration := 20 if impact == block else 30
		var phase := Dusty.Dive.BLOCKED if impact == block else Dusty.Dive.BURIED
		var state: Dictionary = impact.state
		check.call(state.phase == phase and state.remaining == duration and not impact.meteor
				and impact.bounce_height_percent == 0, "no bounce on shield or floor")
		for elapsed in range(1, duration + 1):
			var tick := Dusty.boots_first(state, data, false, false, true)
			state = tick.state
			check.call(state.remaining == duration - elapsed and state.phase == (phase if elapsed < duration
					else Dusty.Dive.COMPLETE), "Boots First recovery %d of %d" % [elapsed, duration])
	for depth in range(4, 8):
		var first := 11 - depth
		var clean := replay_dive(start, 1, first, Dusty.Guard.SHIELD, data)
		var predicted := replay_dive(start, 1, first, Dusty.Guard.OPEN, data)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_dive(corrected.back().state, first, first, Dusty.Guard.SHIELD, data))
		check.call(corrected == clean and predicted[first - 1].meteor and corrected.back().state.phase == Dusty.Dive.BLOCKED,
				"late shield replaces predicted meteor with recovery at rollback depth %d" % depth)

static func replay_dive(initial: Dictionary, first: int, impact: int, guard: Dusty.Guard, data: Dictionary) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var result := Dusty.boots_first(state, data, tick == impact, true, tick >= impact, guard)
		history.append(result)
		state = result.state
	return history

static func test_stunt(check: Callable) -> void:
	var rivals := 0b11111110
	for cue in [Dusty.Stunt.WARNING, Dusty.Stunt.HOOP, Dusty.Stunt.CREDITS]:
		check.call(Dusty.stunt(cue, 0, rivals).hits == 0, "stunt cue is harmless")
	var facade := Dusty.stunt(Dusty.Stunt.FACADE, 0, rivals, 0b1010)
	check.call(facade.hits == 0b11110100 and facade.launch == 0, "marked openings protect against the facade")
	var early := Dusty.stunt(Dusty.Stunt.SHOCKWAVE, 0, 0b110)
	var late := Dusty.stunt(Dusty.Stunt.SHOCKWAVE, early.history, rivals)
	check.call(early.launch == 0b110 and late.launch == 0b11111000 and late.history == rivals,
			"one finishing launch for each of seven rivals")

static func replay(initial: Dictionary, first: int, intercept: int) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var result := Dusty.vault_tick(state, tick == intercept, tick == 10, true, false)
		history.append(result)
		state = result.state
	return history
