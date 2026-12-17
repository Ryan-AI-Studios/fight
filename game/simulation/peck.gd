extends RefCounted

enum Kind { ORIGINAL, ENCORE, PULSE, WAVE, GONG, COOLDOWN }

# Resolve all three performers together. Each mask contains the slots that
# passed hit detection and defense checks for that performer this tick.
# Keep damaged until the finishing swing ends, including across active ticks.
static func marching_finish(damaged: int, peck: int, first: int, second: int) -> Dictionary:
	var reached := peck | first | second
	return {"hits": reached & ~damaged, "damaged": damaged | reached}

static func recovery_height(base: int, enhanced: bool, data: Dictionary) -> int:
	@warning_ignore("integer_division")
	return (base * int(data.enhancements.flight_height_percent) + 50) / 100 if enhanced else base

# Contacts and visible warning marks use these same simulation ticks.
static func drum_beats(first: int, taps: int, enhanced: bool, data: Dictionary) -> PackedInt32Array:
	var tuning: Dictionary = data.playtest
	var spacing := int(tuning.thunderous_applause_spacing_ticks if enhanced else tuning.drumroll_spacing_ticks)
	var beats := PackedInt32Array()
	for i in range(taps):
		beats.append(first + i * spacing)
	return beats

# Call on the first active tick of the finisher, even with no targets.
# Keep the existing warning when the same owner performs another finisher.
static func queue_encore(pending: Array, attack: Dictionary, data: Dictionary) -> Array:
	if attack.kind != Kind.ORIGINAL or not attack.finisher:
		return pending
	if not PackedInt32Array(data.encore_finisher_slots).has(attack.move_slot):
		return pending
	var delay := int(data.encore_delay_ticks)
	for cue in pending:
		if cue.kind == Kind.ENCORE and cue.owner == attack.owner:
			return pending
	var next := pending.duplicate()
	next.append({"kind": Kind.ENCORE, "owner": attack.owner, "id": attack.id, "move_slot": attack.move_slot,
			"damage_percent": int(data.encore_damage_percent), "knockback_percent": int(data.encore_knockback_percent),
			"at": attack.at, "due": attack.tick + delay, "interval": delay, "left": 1})
	return next

# Schedule after the shared ultimate rules accept the activation. The origin
# stays fixed while the move runs. The caller supplies playtest beat spacing.
static func start_symphony(pending: Array, owner: int, id: int, at: Vector2i,
		tick: int, interval: int, waves: int) -> Array:
	assert(interval > 0 and waves > 0)
	var next := pending.duplicate()
	next.append({"kind": Kind.WAVE, "owner": owner, "id": id, "move_slot": 22,
			"at": at, "due": tick + interval, "interval": interval, "left": waves + 1})
	return next

static func _cooldown(cue: Dictionary, tick: int) -> Dictionary:
	return {"kind": Kind.COOLDOWN, "owner": cue.owner, "due": tick + cue.cooldown}

# Process a confirmed opposing hit before the pulse on the same tick.
static func strike_marker(pending: Array, owner: int, marker_id: int, tick: int, direct: bool) -> Array:
	if not direct:
		return pending
	var next := []
	for cue in pending:
		if cue.kind == Kind.PULSE and cue.owner == owner and cue.id == marker_id:
			if cue.cooldown > 0:
				next.append(_cooldown(cue, tick))
			continue
		next.append(cue)
	return next

static func cast_metronome(pending: Array, owner: int, marker_id: int, at: Vector2i,
		tick: int, enhanced: bool, data: Dictionary) -> Array:
	var interval := int(data.enhancements.double_time_interval_ticks if enhanced else data.metronome_interval_ticks)
	var pulses := int(data.enhancements.double_time_pulses if enhanced else data.metronome_pulses)
	var damage := int(data.enhancements.double_time_damage if enhanced else data.damage_percent.Metronome)
	return place_marker(pending, owner, marker_id, at, tick, interval, pulses, int(data.marker_cooldown_ticks), damage)

# Both variants share the same slot and recovery period. Check before spending meter.
static func marker_ready(pending: Array, owner: int, tick: int) -> bool:
	for cue in pending:
		if cue.owner == owner and (cue.kind == Kind.PULSE or (cue.kind == Kind.COOLDOWN and tick < cue.due)):
			return false
	return true

static func place_marker(pending: Array, owner: int, marker_id: int, at: Vector2i,
		tick: int, interval: int, pulses: int, cooldown: int = 0, damage: int = 0) -> Array:
	assert(interval > 0 and pulses > 0)
	if not marker_ready(pending, owner, tick):
		return pending
	var next := pending.duplicate()
	next.append({"kind": Kind.PULSE, "owner": owner, "id": marker_id, "at": at, "move_slot": 12,
			"due": tick + interval, "interval": interval, "left": pulses, "cooldown": cooldown, "damage": damage})
	return next

# Run once per simulation tick after placement and destruction. Cues for the
# renderer are derived from this tick, never from music playback or wall time.
static func advance(pending: Array, tick: int) -> Dictionary:
	var next := []
	var events := []
	var warnings := []
	for cue in pending:
		var current: Dictionary = cue
		if current.kind == Kind.COOLDOWN:
			if tick < current.due:
				next.append(current)
			continue
		if current.due == tick:
			# Multipliers apply to the finishing strike only. Leave rounding to
			# the hit resolver so a fractional damage value survives combo scaling.
			events.append({"kind": current.kind, "owner": current.owner, "id": current.id, "move_slot": current.move_slot,
					"at": current.at, "tick": tick, "damage_percent": current.get("damage_percent", 100),
					"knockback_percent": current.get("knockback_percent", 100)})
			if current.kind == Kind.PULSE:
				events.back()["base_damage"] = current.damage
			if current.left == 1:
				if current.kind == Kind.PULSE and current.cooldown > 0:
					next.append(_cooldown(current, tick))
				continue
			current = current.duplicate()
			current.left -= 1
			current.due += current.interval
			if current.kind == Kind.WAVE and current.left == 1:
				current.kind = Kind.GONG
		next.append(current)
		warnings.append({"owner": current.owner, "id": current.id, "kind": current.kind, "move_slot": current.move_slot,
				"at": current.at, "ticks_left": current.due - tick,
				"interval": current.interval, "beats_left": current.left})
	return {"pending": next, "events": events, "warnings": warnings}
