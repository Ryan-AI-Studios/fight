extends RefCounted

const Strings = preload("res://simulation/madame_strings.gd")
const Grapple = preload("res://simulation/grapple.gd")

static func run(check: Callable, data: Dictionary) -> void:
	var pair := Strings.double_take(data)
	var first := Strings.pair_tick(pair, 2, 0, 0)
	check.call(first.first_hits == 2 and first.first_damage == int(data.puppet.double_take[0]),
			"Double Take puppet swipe lands first")
	var state: Dictionary = first.state
	for tick in range(1, int(data.puppet.pair_gap_ticks)):
		var gap := Strings.pair_tick(state, 0, 2, 0)
		check.call(gap.second_hits == 0, "paired glove waits through gap tick %d" % tick)
		state = gap.state
	var follow := Strings.pair_tick(state, 0, 2, 0)
	var canceled := Strings.pair_tick(state, 0, 2, 0, true)
	check.call(not canceled.second_hits and not Strings.pair_tick(canceled.state, 0, 2, 0).second_hits,
			"striking the puppet cancels even a same-frame follow-up")
	check.call(follow.second_hits == 2 and follow.second_damage == int(data.puppet.double_take[1]),
			"Double Take glove follows on the configured gap")
	check.call(Strings.pair_tick(follow.state, 0, 2, 0).second_hits == 0,
			"each paired swipe resolves once")
	var blocked := Strings.pair_tick(Strings.double_take(data), 2, 0, 2)
	check.call(blocked.first_hits == 0, "shield blocks puppet swipe")

	var ready := Strings.initial()
	var send := Strings.begin_puppet(ready)
	for tick in range(int(data.puppet.send_ticks)):
		var step := Strings.puppet_tick(send, false, data)
		send = step.state
	check.call(send.puppet_phase == Strings.PuppetPhase.AWAY and send.puppet_ticks == 0,
			"puppet reaches its limit after configured send time")
	var hit := Strings.puppet_tick(send, true, data)
	check.call(hit.interrupted and not hit.can_attack and hit.state.puppet_phase == Strings.PuppetPhase.RETURNING
			and hit.state.puppet_ticks == int(data.puppet.return_ticks), "puppet hit interrupts and starts return")
	var returning: Dictionary = hit.state
	check.call(Strings.begin_puppet(returning) == returning, "cannot resend a returning puppet")
	for tick in range(int(data.puppet.return_ticks)):
		returning = Strings.puppet_tick(returning, false, data).state
	check.call(returning.puppet_phase == Strings.PuppetPhase.READY, "puppet becomes ready after return delay")

	var clip_start := Strings.begin_loose_end(ready, 0)
	var contacts := [hanger(7, 12), hanger(2, 4), hanger(4, 3, 0, true, true), hanger(1, 1, 0, false)]
	var warning := clip_until(clip_start, 18, contacts, false, data)
	check.call(warning.target == -1 and warning.damage == 0 and warning.state.clip.phase == Grapple.Clip.WARNING,
			"Loose End warning lasts through frame 18")
	var success := Strings.loose_end_tick(warning.state, contacts, false, 0, data)
	check.call(success.target == 2 and success.damage == int(data.puppet.clip_damage),
			"Loose End selects longest eligible hang from stage contacts")
	check.call(Strings.loose_end_tick(success.state, contacts, false, 0, data).target == -1,
			"successful ledge clip resolves once")
	for miss in [Strings.loose_end_tick(warning.state, [], false, 0, data),
			Strings.loose_end_tick(warning.state, contacts, false, -1, data)]:
		check.call(miss.target == -1 and miss.state.clip.remaining == int(data.puppet.clip_miss_ticks),
				"missing contact or changed lip starts miss recovery")
	var interrupted := Strings.loose_end_tick(warning.state, contacts, true, 0, data)
	check.call(interrupted.interrupted and interrupted.target == -1
			and interrupted.state.clip.remaining == int(data.puppet.clip_miss_ticks),
			"puppet hit interrupts Loose End")
	check.call(Grapple.longest_hang(0, [hanger(7, 9), hanger(1, 9)]) == 1,
			"equal hang durations select lower player slot")

	for depth in range(4, 8):
		var correction_tick := 20 - depth
		var clean := replay_clip(clip_start, 1, contacts, correction_tick, data)
		var predicted := replay_clip(clip_start, 1, contacts, -1, data)
		var corrected := predicted.slice(0, correction_tick - 1)
		corrected.append_array(replay_clip(corrected.back().state, correction_tick, contacts, correction_tick, data))
		check.call(corrected == clean and predicted.back().target == 2 and corrected.back().target == -1,
				"late puppet-hit correction rolls back Loose End at depth %d" % depth)

static func hanger(slot: int, since: int, lip: int = 0, overlaps: bool = true,
		protected_now: bool = false) -> Dictionary:
	return {"slot": slot, "since": since, "lip": lip, "overlaps": overlaps, "protected_now": protected_now}

static func clip_until(state: Dictionary, frame: int, contacts: Array, interrupt: bool,
		data: Dictionary) -> Dictionary:
	var result := {"state": state, "target": -1, "damage": 0}
	for tick in range(frame):
		result = Strings.loose_end_tick(result.state, contacts, interrupt, 0, data)
	return result

static func replay_clip(initial: Dictionary, first_frame: int, contacts: Array, interrupt_tick: int,
		data: Dictionary) -> Array:
	var history := []
	var state := initial
	for frame in range(first_frame, int(data.puppet.clip_frame) + 1):
		var event := Strings.loose_end_tick(state, contacts, frame == interrupt_tick, 0, data)
		history.append(event)
		state = event.state
	return history
