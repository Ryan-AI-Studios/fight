extends RefCounted

# Headless state for The Stepper. The stage owns geometry and supplies the
# placement verdict and confirmed contact mask; this script owns its timing.
static func initial() -> Dictionary:
	return {"phase": "ready", "build_elapsed": 0, "age": 0, "cooldown": 0,
		"enhanced": false, "hits_taken": 0}

static func start(before: Dictionary, data: Dictionary, enhanced: bool = false,
		grounded: bool = true) -> Dictionary:
	var rules := _rules(data)
	var state := before.duplicate(true)
	var accepted: bool = grounded and state.phase == "ready" and int(state.cooldown) == 0
	if accepted:
		state.phase = "building"
		state.build_elapsed = 0
		state.enhanced = enhanced
		state.hits_taken = 0
	var build_ticks := int(rules.enhanced_build_ticks if enhanced else rules.build_ticks)
	return {"state": state, "accepted": accepted,
		"build_ticks": build_ticks if accepted else 0}

# Tick one authoritative step. `valid_placement` is evaluated by the stage
# only when assembly completes; contacts are an eight-slot confirmed-hit mask.
static func tick(before: Dictionary, data: Dictionary, valid_placement: bool = true,
		contacts: int = 0, interrupted: bool = false) -> Dictionary:
	var rules := _rules(data)
	var state := before.duplicate(true)
	var event := {"built": false, "failed": false, "destroyed": false, "expired": false,
		"collision": false}
	if state.phase == "building":
		if interrupted:
			state.phase = "ready"
			state.build_elapsed = 0
			return {"state": state, "event": event}
		state.build_elapsed += 1
		var required := int(rules.enhanced_build_ticks if state.enhanced else rules.build_ticks)
		if state.build_elapsed >= required:
			state.build_elapsed = 0
			if valid_placement:
				state.phase = "active"
				state.age = 0
				event.built = true
				event.collision = true
			else:
				state.phase = "failure"
				state.age = int(rules.failure_ticks)
				event.failed = true
		return {"state": state, "event": event}
	if state.phase == "active":
		# Destruction is same-tick: contacts cannot stand on a broken surface.
		var mask := int(contacts) & 0xff
		state.hits_taken += _bit_count(mask)
		var limit := int(rules.enhanced_hits if state.enhanced else rules.hits)
		if mask != 0 and state.hits_taken >= limit:
			_finish(state, data)
			event.destroyed = true
		else:
			event.collision = true
			state.age += 1
			if state.age >= int(rules.lifetime_ticks):
				_finish(state, data)
				event.expired = true
				event.collision = false
		return {"state": state, "event": event}
	if state.phase == "failure":
		state.age -= 1
		if state.age <= 0:
			state.age = 0
			state.phase = "ready"
		return {"state": state, "event": event}
	if int(state.cooldown) > 0:
		state.cooldown -= 1
	return {"state": state, "event": event}

static func interrupt(before: Dictionary) -> Dictionary:
	var state := before.duplicate(true)
	if state.phase == "building":
		state.phase = "ready"
		state.build_elapsed = 0
	return state

# Resolve multiple candidate placements in deterministic ascending slot order.
# Call the supplied conflict predicate against already accepted placements.
static func resolve_placements(candidates: Array, conflicts: Callable) -> Array:
	var ordered := candidates.duplicate(true)
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.slot) < int(b.slot))
	var accepted: Array = []
	var rejected: Array = []
	for candidate in ordered:
		var blocked := false
		for prior in accepted:
			if conflicts.call(candidate, prior):
				blocked = true
				break
		if blocked:
			rejected.append(candidate)
		else:
			accepted.append(candidate)
	return [accepted, rejected]

static func _finish(state: Dictionary, data: Dictionary) -> void:
	var rules := _rules(data)
	state.phase = "ready"
	state.age = 0
	state.hits_taken = 0
	state.cooldown = int(rules.cooldown_ticks)

static func _rules(data: Dictionary) -> Dictionary:
	return data.stepper if data.has("stepper") else data

static func _bit_count(value: int) -> int:
	var count := 0
	while value != 0:
		value &= value - 1
		count += 1
	return count
