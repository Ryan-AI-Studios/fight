extends RefCounted

const BigTop = preload("res://simulation/big_top.gd")
const Meter = preload("res://simulation/showmanship.gd")
const Release = BigTop.Release
const Direction = BigTop.Direction
const FLOOR := Vector2i(-900, 900)
# A fixture for the shared opening defense, not a cast-wide timing decision.
const OPENING := 6

static func test_specials(check: Callable, data: Dictionary) -> void:
	var balls := {}
	for owner in range(8):
		balls = BigTop.ball_tick(balls, owner, 1, -1, false, data).state
	var returned: Dictionary = BigTop.ball_tick(balls, 0, 0, 7, false, data).state
	check.call(balls.size() == 8 and balls[0].direction == 1 and returned[0].direction == -1
			and returned[0].credit == 7 and returned[7] == balls[7], "return keeps original ball slot")
	check.call(BigTop.ball_tick(returned, 0, 1, -1, false, data).state == returned, "cannot replace a returned ball")
	var expired: Dictionary = BigTop.ball_tick(returned, 0, 0, -1, true, data).state
	check.call(not expired.has(0) and BigTop.ball_tick(expired, 0, 1, -1, false, data).state == balls,
			"remove one ball and refill only its owner's slot")
	var rally := balls
	for count in range(1, 6):
		var event := BigTop.ball_tick(rally, 0, 0, count % 2, false, data)
		rally = event.state
		check.call(event.confetti == (count == 5) and rally[7] == balls[7], "burst only on fifth return")
		if count < 5:
			var scale: int = [115, 130, 145, 145][count - 1]
			check.call(rally[0].speed_percent == scale and rally[0].damage_basis_points == scale * 100
					and rally[0].returns == count and rally[0].credit == count % 2,
					"rally speed and damage at return %d" % count)
	check.call(rally == expired and not BigTop.ball_tick(rally, 0, 0, 2, false, data).confetti,
			"confetti fires once and frees just one slot")
	var base_net := BigTop.special(12, data, false, 0)
	var net := BigTop.safety_net(0, 0x17f, 0xff, 0x03, 0xff, 0, base_net)
	check.call(net.rival_damage == 9, "only launched rivals take net damage")
	check.call(net.bounce == 2 and net.launch_up == 0x7c, "save teammate and launch five falling rivals")
	check.call(net.restore_special == 2 and net.rescued == 2, "only falling ally regains recovery")
	var again := BigTop.safety_net(7, 6, 6, 6, 2, net.rescued, base_net)
	check.call(again.rival_damage == 0, "allied bounce is harmless")
	check.call(again.bounce == 6 and not again.restore_special and again.rescued == 2,
			"another net cannot refill twice or consume an unused special")
	var spent := BigTop.safety_net(0, 6, 6, 6, 6, again.rescued, base_net)
	check.call(spent.restore_special == 4 and spent.rescued == 6, "each ally has a separate rescue")
	var fresh := BigTop.safety_net(0, 6, 6, 6, 6, spent.rescued & ~2, base_net)
	check.call(fresh.restore_special == 2, "landing renews only the returning ally's allowance")
	check.call(BigTop.safety_net(0, 0xff, 1, 2, 2, 0, base_net) == {"bounce": 0, "launch_up": 0, "rival_damage": 0,
			"height_percent": 100, "restore_special": 0, "rescued": 0},
			"net ignores owner and rising fighters")
	for facing in [-1, 1]:
		var held := BigTop.lunge_catch(0, 1, 50, OPENING, data, facing)
		for tick in range(OPENING):
			var result := BigTop.carry(held, data, tick, 0, FLOOR, {"walk": -facing * 10, "throw": Direction.UP})
			check.call(result.x == 0 and result.state.facing == facing and result.release == Release.NONE,
					"lunge stays still for break window")
			if tick == OPENING - 1:
				var broken := BigTop.carry(held, data, tick, 0, FLOOR, {"grab_break": true})
				check.call(broken.release == Release.BREAK, "lunge allows final frame grab break")
			held = result.state
		var thrown := BigTop.carry(held, data, OPENING, 0, FLOOR, {"throw": Direction.FORWARD})
		check.call(thrown.direction == Direction.BACK and thrown.release == Release.THROW,
				"automatic back throw ignores manual redirection")

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	var unit := Meter.SEGMENT
	for slot in range(9, 13):
		var ordinary := BigTop.special(slot, data, false, unit - 1)
		check.call(BigTop.special(slot, data, true, unit - 1) == ordinary and ordinary.meter == unit - 1,
				"insufficient meter keeps ordinary special %d" % slot)
		var exact := BigTop.special(slot, data, true, unit)
		check.call(exact.accepted and exact.enhanced and exact.meter == 0, "exact segment pays for %d" % slot)
		check.call(BigTop.special(slot, data, true, Meter.CAP).meter == Meter.CAP - unit
				and BigTop.special(slot, data, false, Meter.CAP).meter == Meter.CAP, "one optional payment")
	var launch := BigTop.special(9, data, true, unit)
	var balls: Dictionary = BigTop.ball_tick({}, 0, 1, -1, false, data, launch).state
	var blocked := BigTop.special(9, data, true, unit, balls.has(0))
	check.call(not blocked.accepted and blocked.meter == unit, "occupied slot cannot spend another segment")
	var original := balls
	for count in range(5):
		check.call(balls[0].size_percent == 150 and balls[0].damage_basis_points == [12500, 14375, 16250, 18125, 18125][count]
				and balls[0].speed_percent == [100, 115, 130, 145, 145][count], "enhanced rally %d" % count)
		var strike := BigTop.ball_tick(balls, 0, 0, 1 - count % 2, false, data)
		check.call(strike.confetti == (count == 4), "same burst limit for enhanced ball")
		balls = strike.state
	check.call(balls.is_empty() and original[0].returns == 0, "earlier ball snapshot remains intact")
	var stretch := BigTop.special(10, data, true, unit)
	check.call(stretch.reach_percent == 135, "extend only the Side B lunge")
	var held := BigTop.lunge_catch(0, 1, 0, OPENING, data, -1, stretch)
	for tick in range(OPENING):
		var defense := BigTop.carry(held, data, tick, 0, FLOOR, {"grab_break": true})
		check.call(defense.release == Release.BREAK and not defense.has("knockback_percent"),
				"enhanced grab break on frame %d" % tick)
		held = BigTop.carry(held, data, tick, 0, FLOOR, {}).state
	var release := BigTop.carry(held, data, OPENING, 0, FLOOR, {})
	check.call(release.direction == Direction.BACK and release.knockback_percent == 120,
			"enhanced lunge boosts only the successful throw")
	var jet := BigTop.special(11, data, false, unit)
	var flight := BigTop.special(11, data, true, unit)
	check.call(not jet.invincible and not flight.invincible and flight.improved_steering
			and flight.height_percent == 135 and jet.height_percent == 100, "higher vulnerable flight")
	check.call(BigTop.gust_hits(jet, 0, 0xfe) == 0 and BigTop.gust_hits(flight, 0x06, 0x1fe) == 0xf8,
			"gust strikes each eligible rival once")
	var wide := BigTop.special(12, data, true, unit)
	var rescue := BigTop.safety_net(0, 6, 6, 2, 2, 0, wide)
	check.call(rescue.rival_damage == 9 and jet.damage == 0 and flight.damage == 6
			and stretch.damage == 13 and release.damage_sequence == [13], "special damage by version")
	check.call(wide.width_percent == 150 and rescue.height_percent == 125 and rescue.launch_up == 4
			and rescue.bounce == 2 and rescue.restore_special == 2, "wider net launches both groups higher")
	for net in [wide, BigTop.special(12, data, false, unit)]:
		var repeat := BigTop.safety_net(7, 2, 2, 2, 2, rescue.rescued, net)
		check.call(repeat.bounce == 2 and not repeat.restore_special, "net variants share the rescue limit")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_launch({}, data, 1, first, false)
		var clean := replay_launch({}, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_launch(corrected.back(), data, first, first, true))
		check.call(corrected == clean and predicted.back().meter == unit * 2 and corrected.back().meter == unit
				and corrected.back().balls[0].damage_basis_points == 18125,
				"late enhancement spends once at rollback depth %d" % depth)

static func replay_launch(initial: Dictionary, data: Dictionary, first: int, startup: int, enhanced: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var meter := int(state.get("meter", Meter.SEGMENT * 2))
		var move := BigTop.special(9, data, enhanced, meter) if tick == startup else {}
		var elapsed := tick - startup
		var striker := elapsed % 2 if elapsed in range(1, 4) else -1
		var event := BigTop.ball_tick(state.get("balls", {}), 0, 1 if tick == startup else 0, striker, false, data, move)
		state = {"balls": event.state, "meter": move.get("meter", meter)}
		history.append(state)
	return history

static func test_ultimate(check: Callable, data: Dictionary) -> void:
	var limits := Vector2i(-20, 20)
	var aim := BigTop.aim_spotlight({}, -40, limits, false)
	var locked := BigTop.aim_spotlight(aim, 45, limits, true)
	check.call(aim.x == -20 and locked.x == 20 and BigTop.aim_spotlight(locked, -5, limits, false) == locked,
			"spotlight follows bounded aim and stays fixed after commitment")
	var history := 0
	var total := 0
	for phase in range(-1, 5):
		var event := BigTop.ultimate(history, phase, 0x1fe, 6, 0x80, data)
		history = event.history
		total += int(event.damage_per_hit)
		if phase < 0 or phase > 3:
			check.call(not event.hits and not event.damage_per_hit, "no damage during warning or pedestal collapse")
		elif phase == 0:
			check.call(event.strongest == 6 and event.hits == 0xfe and event.damage_per_hit == 20,
					"only central impact has strongest knockback")
		else:
			check.call(event.hits == 0x7e and not event.strongest and event.damage_per_hit == 4,
					"jump clears wave %d" % phase)
		var repeated := BigTop.ultimate(history, phase, 0x7e, 6, 0, data)
		check.call(not repeated.hits and repeated.history == history and not repeated.damage_per_hit,
				"no duplicate hit during a sustained contact")
	check.call(total == 32, "landing plus three waves capped at 32 percent per rival")
	for depth in range(4, 8):
		var first := 11 - depth
		var predicted := replay_finale({}, data, 1, first, false)
		var clean := replay_finale({}, data, 1, first, true)
		var corrected := predicted.slice(0, first - 1)
		corrected.append_array(replay_finale(corrected.back(), data, first, first, true))
		check.call(corrected == clean and predicted.back().damage == 32 and corrected.back().damage == 28
				and predicted.back().confetti and not corrected.back().confetti
				and predicted.back().rescued == 0 and corrected.back().rescued == 4,
				"late jump, missed return and rescue replay at depth %d" % depth)

static func replay_finale(initial: Dictionary, data: Dictionary, first: int, change: int, late: bool) -> Array:
	var state := initial
	var history := []
	for tick in range(first, 11):
		var changed := late and tick == change
		var phase := tick - change + 1
		var impact := BigTop.ultimate(state.get("hits", 0), phase, 2, 2, 2 if changed else 0, data)
		var striker := tick % 2 if tick in range(3, 8) and not changed else -1
		var ball := BigTop.ball_tick(state.get("balls", {}), 0, 1 if tick == 1 else 0, striker, false, data)
		var net := BigTop.safety_net(7, 4 if changed else 0, 4, 4, 4, state.get("rescued", 0),
				BigTop.special(12, data, false, 0))
		state = {"hits": impact.history, "damage": state.get("damage", 0) + impact.damage_per_hit,
				"balls": ball.state, "confetti": ball.confetti or state.get("confetti", false), "rescued": net.rescued}
		history.append(state)
	return history
