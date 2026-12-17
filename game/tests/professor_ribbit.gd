extends RefCounted

const Stepper = preload("res://simulation/professor_ribbit.gd")

static func run(check: Callable, data: Dictionary) -> void:
	var rules: Dictionary = data.stepper if data.has("stepper") else data
	var state := Stepper.initial()
	var start := Stepper.start(state, data, false, true)
	check.call(start.accepted and start.build_ticks == int(rules.build_ticks), "ordinary assembly starts on real ground")
	state = start.state
	for _tick in range(int(rules.build_ticks) - 1):
		state = Stepper.tick(state, data).state
	check.call(state.phase == "building", "step does not appear early")
	var built := Stepper.tick(state, data)
	state = built.state
	check.call(built.event.built and built.event.collision and state.age == 0, "step appears after full assembly")
	check.call(not Stepper.start(state, data).accepted, "only one active step and no overwrite")
	var interrupted: Dictionary = Stepper.start(Stepper.initial(), data).state
	for _tick in range(4):
		interrupted = Stepper.tick(interrupted, data).state
	interrupted = Stepper.interrupt(interrupted)
	check.call(interrupted.phase == "ready" and interrupted.build_elapsed == 0,
			"interrupted build leaves no step or partial progress")
	var invalid := _build(data, false, false)
	check.call(invalid.phase == "failure" and invalid.age == int(rules.failure_ticks), "invalid placement enters brief failure recovery")
	for _tick in range(int(rules.failure_ticks)):
		invalid = Stepper.tick(invalid, data).state
	check.call(invalid.phase == "ready", "failure recovery ends deterministically")
	var enhanced := Stepper.start(Stepper.initial(), data, true)
	check.call(enhanced.accepted and enhanced.build_ticks == int(rules.enhanced_build_ticks), "enhanced build uses editable timing")
	var reinforced := _build(data, true)
	var hit := Stepper.tick(reinforced, data, true, 1)
	check.call(hit.state.phase == "active" and not hit.event.destroyed, "enhanced step survives first ordinary hit")
	hit = Stepper.tick(hit.state, data, true, 2)
	check.call(hit.event.destroyed and not hit.event.collision and hit.state.cooldown == int(rules.cooldown_ticks),
			"enhanced step breaks at hit threshold with no break-tick collision")
	var base := _build(data)
	var broken := Stepper.tick(base, data, true, 1)
	check.call(broken.event.destroyed and broken.state.phase == "ready", "one confirmed hit breaks base step")
	for _tick in range(int(rules.lifetime_ticks) - 1):
		base = Stepper.tick(base, data).state
	var expired := Stepper.tick(base, data)
	base = expired.state
	check.call(expired.event.expired and not expired.event.collision, "expiry removes the collision surface immediately")
	check.call(base.phase == "ready" and base.cooldown == int(rules.cooldown_ticks), "step expires and starts shared cooldown")
	check.call(not Stepper.start(base, data).accepted, "cooldown blocks replacement step")
	for tick in range(int(rules.cooldown_ticks)):
		base = Stepper.tick(base, data).state
	check.call(Stepper.start(base, data).accepted and not Stepper.start(base, data, false, false).accepted,
			"new step requires ground after cooldown")
	var contacts := Stepper.resolve_placements([{"slot": 4, "x": 10}, {"slot": 1, "x": 9}],
		func(a: Dictionary, b: Dictionary) -> bool: return absi(int(a.x) - int(b.x)) < 3)
	check.call(contacts[0].size() == 1 and contacts[0][0].slot == 1 and contacts[1][0].slot == 4,
			"overlapping simultaneous builds prefer lower slot")
	var reversed := Stepper.resolve_placements([{"slot": 1, "x": 9}, {"slot": 4, "x": 10}],
		func(a: Dictionary, b: Dictionary) -> bool: return absi(int(a.x) - int(b.x)) < 3)
	check.call(reversed == contacts, "placement ignores arrival order")
	_check_rollback(check, data)

static func _build(data: Dictionary, enhanced: bool = false, valid: bool = true) -> Dictionary:
	var rules: Dictionary = data.stepper if data.has("stepper") else data
	var state: Dictionary = Stepper.start(Stepper.initial(), data, enhanced).state
	var ticks := int(rules.enhanced_build_ticks if enhanced else rules.build_ticks)
	for index in range(ticks):
		state = Stepper.tick(state, data, valid if index == ticks - 1 else true).state
	return state

static func _simulate(data: Dictionary, inputs: Array, from_tick: int, to_tick: int,
		initial_state: Dictionary = {}) -> Array:
	var events: Array = []
	var state := Stepper.initial() if initial_state.is_empty() else initial_state.duplicate(true)
	for tick_index in range(from_tick, to_tick + 1):
		var input: Dictionary = inputs[tick_index - 1]
		if input.start:
			state = Stepper.start(state, data, bool(input.enhanced)).state
		var result := Stepper.tick(state, data, bool(input.valid), int(input.contacts), bool(input.interrupted))
		state = result.state
		events.append({"state": state, "event": result.event})
	return events

static func _check_rollback(check: Callable, data: Dictionary) -> void:
	var inputs: Array = []
	var first_changed := int(data.stepper.build_ticks)
	for _tick in range(first_changed + 6):
		inputs.append({"start": false, "enhanced": false, "valid": true, "contacts": 0, "interrupted": false})
	inputs[0].start = true
	var predicted := _simulate(data, inputs, 1, inputs.size())
	inputs[first_changed - 1].valid = false
	for depth in range(4, 8):
		var last := first_changed + depth - 1
		var corrected := predicted.slice(0, first_changed - 1)
		corrected.append_array(_simulate(data, inputs, first_changed, last, corrected.back().state))
		var clean := _simulate(data, inputs, 1, last)
		check.call(corrected == clean and predicted[first_changed - 1].event.built
				and clean[first_changed - 1].event.failed, "Stepper corrected placement at rewind depth %d" % depth)
