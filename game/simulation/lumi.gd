extends RefCounted

const Meter = preload("res://simulation/showmanship.gd")

enum Action { FREE, AIR_JUMP, BUSY, CATCH_LEDGE, LAND, ATTACK }
enum Dive { WARNING, FALLING, RECOVERY, DONE }
enum Burst { NONE, UPWARD, ARRIVAL }
enum Contact { STRIKE, GRAB, HAZARD }

static func initial(data: Dictionary) -> Dictionary:
	return {"jumps": int(data.air_jumps), "hover_ticks": int(data.hover_ticks), "hovering": false}

static func controls(data: Dictionary) -> Dictionary:
	return {"flight": initial(data), "jump": false}

# Sample both remapped actions even during takeoff and attack recovery.
# An accepted attack takes priority over a jump on the same tick.
static func control_tick(before: Dictionary, data: Dictionary, action: Action, jump: bool,
		hover_only: bool, motion: Vector2i) -> Dictionary:
	if action == Action.FREE and jump and not before.jump and before.flight.jumps > 0:
		action = Action.AIR_JUMP
	var result := step(before.flight, data, action, jump or hover_only, motion)
	result.state = {"flight": result.state, "jump": jump}
	result.attack = action == Action.ATTACK
	return result

# The caller resolves a fresh jump separately from a continuing hold.
# Y increases upward. Supply ordinary movement each tick, before hover.
static func step(before: Dictionary, data: Dictionary, action: Action, held: bool,
		motion: Vector2i) -> Dictionary:
	var state := initial(data) if action == Action.LAND else before.duplicate()
	state.hovering = false
	var jump_height := 0
	if action == Action.AIR_JUMP and state.jumps > 0:
		state.jumps -= 1
		jump_height = int(data.air_jump_height_percent)
	elif action == Action.FREE and held and state.hover_ticks > 0:
		# A sustained hover has already stopped falling. A rising lift breaks it.
		if motion.y < 0 or (before.hovering and motion.y == 0):
			state.hovering = true
			state.hover_ticks -= 1
			@warning_ignore("integer_division")
			motion.x = motion.x * int(data.hover_horizontal_percent) / 100
			motion.y = 0
	return {"state": state, "motion": motion, "jump_height_percent": jump_height, "invincible": false}

# Read only after simulation. The body outline stays visible independently
# of the abdomen's glow and the three illuminated antenna markings.
static func cues(state: Dictionary, data: Dictionary) -> Dictionary:
	@warning_ignore("integer_division")
	var glow := int(state.hover_ticks) * 100 / int(data.hover_ticks)
	return {"glow_percent": glow, "lit_marks": state.jumps, "outline_visible": true}

# During a designated dive windup the stage supplies current landable
# surfaces by stable integer ID. Never insert this cue into Max's marks.
static func warning(preparing: bool, feet: Vector2i, surfaces: Dictionary) -> Dictionary:
	var cue := {}
	if not preparing:
		return cue
	for id in surfaces:
		var floor_data: Dictionary = surfaces[id]
		var y := int(floor_data.y)
		if y > feet.y or feet.x < floor_data.left or feet.x > floor_data.right:
			continue
		if cue.is_empty() or y > cue.y or (y == cue.y and id < cue.surface):
			cue = {"surface": id, "x": feet.x, "y": y, "outline": "butterfly", "color": "gold"}
	return cue

# Each bit represents one of the eight slots after defense and contact checks.
static func light_touch(contacts: int, tips: int, data: Dictionary) -> Dictionary:
	var hits := contacts & 0xff
	return {"hits": hits, "strong_launch": hits & tips, "tip_knockback_percent": int(data.tip_knockback_percent),
			"damage": int(data.damage_percent["Light Touch"]) if hits else 0}

static func begin_star(flight: Dictionary) -> Dictionary:
	var saved := flight.duplicate()
	saved.hovering = false
	return {"flight": saved, "phase": Dive.WARNING, "hit_slots": 0, "remaining": 0,
			"warning_ticks": 0, "descent_ticks": 0}

# The stage filters burst candidates for vertical overlap, defense and ledge
# protection. Their X positions are in hundredths of a Ruckus width.
static func star_tick(before: Dictionary, data: Dictionary, feet: Vector2i, surfaces: Dictionary,
		contacts: int, landed: bool, candidates: Dictionary) -> Dictionary:
	var state := before.duplicate()
	var direct := 0
	var burst := 0
	if state.phase == Dive.WARNING:
		if state.warning_ticks < int(data.falling_star_warning_ticks):
			state.warning_ticks += 1
		else:
			state.phase = Dive.FALLING
	if state.phase == Dive.FALLING:
		state.descent_ticks += 1
		direct = contacts & 0xff & ~state.hit_slots
		state.hit_slots |= direct
		if landed:
			for slot in range(8):
				if candidates.has(slot) and absi(int(candidates[slot]) - feet.x) <= int(data.falling_star_burst_reach):
					burst |= 1 << slot
			burst &= ~state.hit_slots
			state.hit_slots |= burst
			if state.hit_slots == 0:
				state.phase = Dive.RECOVERY
				state.remaining = int(data.falling_star_miss_ticks)
			else:
				state.phase = Dive.DONE
	elif state.phase == Dive.RECOVERY:
		state.remaining -= 1
		if state.remaining == 0:
			state.phase = Dive.DONE
	return {"state": state, "warning": warning(state.phase == Dive.WARNING, feet, surfaces),
			"direct": direct, "meteor": direct if state.descent_ticks <= int(data.falling_star_meteor_ticks) else 0,
			"burst": burst, "direct_damage": int(data.damage_percent["Falling Star"]) if direct else 0,
			"burst_damage": int(data.falling_star_burst_damage) if burst else 0}

# Position in the gameplay plane, in hundredths of a Ruckus unit. A redirect
# changes the velocity and its origin tick without changing birth or expiry.
static func lantern_position(lamp: Dictionary, tick: int) -> Vector2i:
	return lamp.origin + lamp.velocity * (tick - int(lamp.moved))

# Called once at accepted startup. Placement pays for Lantern Festival.
# Redirects, detonation requests and the release of a hold never pay again.
static func special(slot: int, data: Dictionary, requested: bool, meter: int) -> Dictionary:
	assert(slot >= 9 and slot <= 12)
	var rules: Dictionary = data.enhancements
	var cost := int(rules.cost_segments) * Meter.SEGMENT
	var enhanced := requested and meter >= cost
	var move := {"enhanced": enhanced, "meter": meter - cost if enhanced else meter}
	match slot:
		9:
			move.duration = int(rules.lantern_ticks if enhanced else data.lantern_ticks)
			move.radius_percent = int(rules.lantern_radius_percent) if enhanced else 100
		10:
			var scale_percent := int(rules.ordinary_travel_percent) if enhanced else 100
			@warning_ignore("integer_division")
			move.travel_width_percent = int(data.ordinary_travel_width_percent) * scale_percent / 100
			move.damage = int(data.damage_percent["Moth to a Flame"])
			move.can_adjust = enhanced
			move.aiming = true
			move.held_ticks = 0
			move.destination = {}
		11:
			# Ten-thousandths keep the full 4.725-height enhanced rise exact.
			var factor := int(rules.recovery_height_percent) if enhanced else 100
			move.rise_units = int(data.recovery_height_percent) * factor
			move.damage = int(data.damage_percent["Emergency Lighting"])
			move.arrival_damage = int(rules.recovery_burst_damage) if enhanced else 0
			move.improved_steering = enhanced
			move.invincible = false
			move.arrival_burst = enhanced
		12:
			move.active_ticks = int(data.counter_ticks) + (int(rules.extra_counter_ticks) if enhanced else 0)
			move.miss_ticks = int(data.counter_miss_ticks)
			move.damage = int(data.damage_percent["Bump in the Night"])
			move.radius_percent = int(rules.counter_radius_percent) if enhanced else 100
			move.knockback_percent = int(rules.counter_knockback_percent) if enhanced else 100
	return move

# Resolve a side special at takeoff. A snapshot of the destination prevents
# a later teammate strike from steering Lumi across the entire arena.
static func flame_target(lamps: Dictionary, owner: int, tick: int, start: Vector2i,
		data: Dictionary, seek: bool, enhanced: bool = false) -> Dictionary:
	if not seek or not lamps.has(owner):
		return {}
	var lamp: Dictionary = lamps[owner]
	if tick < lamp.born or tick >= lamp.expiry:
		return {}
	var target := lantern_position(lamp, tick)
	var reach := int(data.lantern_target_range)
	if enhanced:
		@warning_ignore("integer_division")
		reach = reach * int(data.enhancements.target_range_percent) / 100
	if (target - start).length_squared() > reach * reach:
		return {}
	return {"owner": owner, "born": lamp.born, "target": target}

# Sample starting on the press tick. The line previews the live position.
# After takeoff the destination survives destruction, but arrival still
# requires contact with the original lantern at that position.
static func flame_tick(before: Dictionary, data: Dictionary, lamps: Dictionary, owner: int,
		tick: int, start: Vector2i, held: bool, steer: int = 0) -> Dictionary:
	assert(steer in [-1, 0, 1])
	var move := before.duplicate()
	var line := {}
	var adjustment := 0
	if move.aiming:
		if held:
			move.held_ticks += 1
		var target := flame_target(lamps, owner, tick, start, data, held, move.enhanced)
		if not target.is_empty():
			line = {"from": start, "to": target.target}
		if not held or move.held_ticks >= int(data.target_hold_ticks):
			move.aiming = false
			move.destination = target
	elif steer != 0 and move.can_adjust:
		move.can_adjust = false
		adjustment = steer
	return {"move": move, "line": line, "adjustment": adjustment,
			"takeoff": before.aiming and not move.aiming}

# Resolve once per owner per tick. The stage supplies confirmed rival strikes,
# allied velocity changes and opponent overlaps after team and defense checks.
static func lantern_tick(lamps: Dictionary, data: Dictionary, owner: int, tick: int,
		input: Dictionary, redirects_enabled: bool = true) -> Dictionary:
	assert(owner >= 0 and owner < 8)
	var next := lamps.duplicate()
	var event := {"lamps": next, "burst": Burst.NONE, "hazard_hits": 0, "pulse": false,
			"meter": int(input.get("meter", 0)), "burst_damage": 0, "contact_damage": 0}
	if next.has(owner) and tick >= next[owner].expiry:
		next.erase(owner)
	if not next.has(owner):
		if input.has("neutral"):
			var cast := special(9, data, input.get("enhance", false), event.meter)
			event.meter = cast.meter
			next[owner] = {"origin": input.neutral, "born": tick, "moved": tick,
					"velocity": Vector2i.ZERO, "expiry": tick + cast.duration, "radius_percent": cast.radius_percent,
					"detonate": -1, "hit_slots": 0}
		return event
	var lamp: Dictionary = next[owner].duplicate()
	var position := lantern_position(lamp, tick)
	event.position = position
	if input.get("destroyed", false):
		next.erase(owner)
		return event
	if lamp.detonate == tick:
		event.burst = Burst.UPWARD
		event.burst_damage = int(data.damage_percent["Paper Lantern"])
		event.radius_percent = lamp.radius_percent
		next.erase(owner)
		return event
	var arrival: Dictionary = input.get("arrival", {})
	if arrival.get("owner", -1) == owner and arrival.get("born", -1) == lamp.born and arrival.target == position:
		event.burst = Burst.ARRIVAL
		event.burst_damage = int(data.arrival_damage)
		next.erase(owner)
		return event
	if input.has("neutral") and lamp.detonate < 0:
		var due := tick + int(data.lantern_pulse_ticks)
		if due < lamp.expiry:
			lamp.detonate = due
	event.pulse = lamp.detonate >= 0
	if redirects_enabled and input.has("redirect"):
		lamp.origin = position
		lamp.velocity = input.redirect
		lamp.moved = tick
	if lamp.velocity != Vector2i.ZERO:
		event.hazard_hits = int(input.get("contacts", 0)) & 0xff & ~lamp.hit_slots & ~(1 << owner)
		lamp.hit_slots |= event.hazard_hits
		if event.hazard_hits:
			event.contact_damage = int(data.redirect_damage)
	next[owner] = lamp
	return event

# The light is local to Lumi. Only a confirmed strike inside the active
# window triggers a burst. Grabs and stage hazards bypass the counter.
static func bump(frame: int, kind: Contact, move: Dictionary) -> bool:
	return kind == Contact.STRIKE and frame >= 1 and frame <= int(move.active_ticks)

# Stop stepping the counter after a trigger or an interruption.
static func counter_recovering(frame: int, move: Dictionary) -> bool:
	return frame > move.active_ticks and frame <= move.active_ticks + move.miss_ticks

static func blind_panic(missed: bool, data: Dictionary) -> Dictionary:
	return {"damage": 0 if missed else int(data.damage_percent["Blind Panic"]),
			"diagonal_up": not missed, "miss_ticks": int(data.dash_miss_ticks) if missed else 0}

# Elapsed time starts at zero. After three lamp drops the chandelier lands
# on the next beat. The stage supplies contacts for the current impact.
static func lights_tick(history: int, elapsed: int, contacts: int, data: Dictionary) -> Dictionary:
	var rules: Dictionary = data.ultimate
	var since_first := elapsed - int(rules.warning_ticks)
	var interval := int(rules.interval_ticks)
	var phase := -1
	if since_first >= 0 and since_first % interval == 0:
		@warning_ignore("integer_division")
		phase = since_first / interval
	var event := lights(history, phase, contacts, data)
	event.damage_per_hit = 0
	if event.hits:
		event.damage_per_hit = int(rules.shockwave_damage if event.shockwave else rules.lamp_damage)
	event.diagonal_launch = event.shockwave
	return event

# Each lamp gets its own eight-slot hit mask. The chandelier shockwave
# uses the final mask. Warning and bedside-lamp phases cannot deal damage.
static func lights(history: int, phase: int, contacts: int, data: Dictionary) -> Dictionary:
	var finale := int(data.ultimate_lamps)
	if phase < 0 or phase > finale:
		return {"history": history, "hits": 0, "shockwave": 0}
	var offset := phase * 8
	var hits := contacts & 0xff & ~(history >> offset)
	return {"history": history | (hits << offset), "hits": hits,
			"shockwave": hits if phase == finale else 0}
