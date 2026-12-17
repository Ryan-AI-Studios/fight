extends RefCounted
const Movement = preload("res://simulation/training_movement.gd")
const Combat = preload("res://simulation/training_combat.gd")

static func initial(rules: Dictionary, slots: int, seed_value: int) -> Dictionary:
	var fighters := []
	for slot in range(slots):
		fighters.append(Movement.spawn(slot, rules, int(rules.stocks)))
	return {
		"tick": 0, "seed": seed_value, "revision": int(rules.revision),
		"fighters": fighters, "winner": -1,
		"board": {"arrow": 1 if rules.arena.springboard.initial_side == "right" else -1,
			"reset": 0, "reversed_by": -1}
	}

static func advance(state: Dictionary, rules: Dictionary, masks: Array) -> Array:
	state.tick += 1
	var events := []
	if state.winner != -1:
		return events
	var landings := []
	for f in state.fighters:
		if f.stocks and Movement.move(f, rules.fighters[f.kit], rules.arena, masks[f.slot]):
			landings.append(Combat.side(f, rules.arena.springboard))
	Combat.resolve(state, rules, landings, events)
	_score(state, rules, events)
	return events

static func _score(state: Dictionary, rules: Dictionary, events: Array) -> void:
	var bounds: Dictionary = rules.arena.blast
	var remaining := []
	for f in state.fighters:
		if not f.stocks:
			continue
		if f.x < bounds.left or f.x > bounds.right or f.y < bounds.bottom or f.y > bounds.top:
			f.stocks -= 1
			var credit := int(f.last_hit) if state.tick <= f.get("credit_until", -1) else -1
			events.append({"tick": state.tick, "kind": "out", "slot": f.slot, "credit": credit})
			if f.stocks:
				var fresh := Movement.spawn(f.slot, rules, f.stocks)
				fresh.guard = 60
				state.fighters[f.slot] = fresh
		if f.stocks:
			remaining.append(f.slot)
	if remaining.size() < 2:
		state.winner = -2 if remaining.is_empty() else remaining[0]
		events.append({"tick": state.tick, "kind": "finish", "winner": state.winner})
