extends RefCounted

const Attack = preload("res://simulation/parry.gd").Attack
const Grapple = preload("res://simulation/grapple.gd")
const Meter = preload("res://simulation/showmanship.gd")

enum Release { NONE, BREAK, INTERRUPTED, THROW, TIMEOUT, STRUGGLE }
enum Hustle { RUN, CLAW, GRAB, BRAKE, DONE }
enum GrabInput { NONE, CATCH, DOWN_THROW, FISH }
const Direction = Grapple.Direction

# Count the first LB frame as one. Stop on a catch. The caller supplies
# vertical overlap, ledge eligibility and invincibility checks.
static func claw_grab(frame: int, ahead: int, ordinary_reach: int, eligible: bool,
		tick: int, blocked_until: int, data: Dictionary) -> Dictionary:
	assert(frame > 0 and ordinary_reach > 0)
	var rules: Dictionary = data.grab
	var elapsed := frame - int(rules.first_frame)
	var active := elapsed >= 0 and elapsed < int(rules.active_ticks)
	var recovery := elapsed - int(rules.active_ticks)
	var reaches := ahead >= 0 and ahead * 100 <= ordinary_reach * int(rules.reach_percent)
	return {"active": active, "catch": active and reaches and eligible and tick >= blocked_until,
			"miss_recovery": recovery >= 0 and recovery < int(rules.miss_ticks),
			"done": recovery >= int(rules.miss_ticks)}

# Keep the planted claw in deck-local XY coordinates. A moving deck can
# translate the pair without giving the DJ a walking command.
static func caught(owner: int, captive: int, anchor: Vector2i, facing: int,
		break_ticks: int, data: Dictionary, damage: int = 0, catch_tick: int = 0) -> Dictionary:
	assert(owner in range(8) and captive in range(8) and owner != captive)
	assert(facing in [-1, 1] and break_ticks > 0 and break_ticks < int(data.hold_ticks))
	return {"owner": owner, "captive": captive, "anchor": anchor, "facing": facing,
			"grab_held": true, "catch_tick": catch_tick, "blocked_until": 0,
			"needed": Grapple.steps_needed(damage, data.struggle), "steps": 0, "next_step": 0,
			"break_ticks": break_ticks, "elapsed": 0, "queued": Direction.NONE, "released": Release.NONE}

# Call after the initial LB catch. Spin automatically even with both sticks centered.
static func control_tick(before: Dictionary, data: Dictionary, move: Vector2i, grab_held: bool,
		flick: Vector2i, defense: Dictionary) -> Dictionary:
	var input := defense.duplicate()
	input["throw"] = Grapple.throw_direction(before, move, grab_held, flick)
	var event := pivot(before, data, input)
	event.state.grab_held = grab_held
	return event

# One timing source for the visual cue, audio cue and release bonus. The
# first beat comes one full interval after the catch. Frame zero is silent.
static func rhythm(elapsed: int, data: Dictionary) -> Dictionary:
	var period := int(data.beat_ticks)
	var tolerance := int(data.tolerance_ticks)
	assert(period > 0 and tolerance >= 0 and tolerance * 2 < period)
	var phase := elapsed % period
	var distance := period - phase
	if elapsed >= period:
		distance = mini(phase, distance)
	return {"pulse": elapsed > 0 and phase == 0, "on_beat": distance <= tolerance,
			"until_beat": 0 if elapsed > 0 and phase == 0 else period - phase}

# The signed offset is a percentage of the stage-supplied pivot radius.
# The body turns through the center between the two sides of the claw.
static func pivot_offset(elapsed: int, facing: int, data: Dictionary) -> int:
	var period := int(data.beat_ticks)
	var phase := elapsed % (2 * period)
	@warning_ignore("integer_division")
	var offset := 100 - 200 * mini(phase, 2 * period - phase) / period
	return facing * offset

# A direction is an abstract throw command. A buffered command waits only
# for the shared grab break. Never snap a late release onto a future beat.
static func pivot(before: Dictionary, data: Dictionary, input: Dictionary) -> Dictionary:
	var state := before.duplicate()
	var event := {"state": state, "release": Release.NONE, "direction": Direction.NONE,
			"pulse": false, "on_beat": false, "knockback_percent": 0, "offset_percent": 0,
			"marker_ticks": -1, "throw_name": "", "launch": Vector2i.ZERO, "bounce": false, "damage": 0}
	if before.released != Release.NONE:
		return event
	var elapsed := int(before.elapsed)
	var cue := rhythm(elapsed, data)
	var opening := elapsed < int(before.break_ticks)
	var direction := int(input.get("throw", Direction.NONE))
	assert(direction >= Direction.NONE and direction <= Direction.DOWN)
	event.offset_percent = pivot_offset(elapsed, before.facing, data)
	if input.get("interrupted", false):
		state.released = Release.INTERRUPTED
	elif opening and input.get("grab_break", false):
		state.released = Release.BREAK
	elif not opening and Grapple.struggle(state, input, data.struggle):
		state.released = Release.STRUGGLE
	else:
		if direction != Direction.NONE:
			state.queued = direction
		event.pulse = cue.pulse
		event.marker_ticks = cue.until_beat
		if not opening and state.queued != Direction.NONE:
			state.released = Release.THROW
			event.direction = state.queued
			event.throw_name = data.throws[state.queued - 1]
			event.damage = int(data.damage.throws[state.queued - 1])
			if state.queued in [Direction.FORWARD, Direction.BACK]:
				var side := 1 if state.queued == Direction.FORWARD else -1
				event.launch = Vector2i(side * int(state.facing), 0)
			else:
				# Positive Y is up. Heavy Rotation ends with a short bounce.
				event.launch = Vector2i(0, 1)
				event.bounce = state.queued == Direction.DOWN
			event.on_beat = cue.on_beat
			event.knockback_percent = int(data.beat_knockback_percent) if cue.on_beat else 100
		elif elapsed + 1 >= int(data.hold_ticks):
			state.released = Release.TIMEOUT
	if state.released in [Release.BREAK, Release.STRUGGLE, Release.INTERRUPTED, Release.TIMEOUT]:
		state.blocked_until = int(state.catch_tick) + elapsed + int(data.struggle.regrab_delay_ticks)
	state.elapsed += 1
	event.release = state.released
	return event

# Read confirmed events only. The presentation layer counts perfect throws
# against Peck. Changing the sample cannot change the release or its power.
static func beat_feedback(event: Dictionary, vibration_enabled: bool, rival_id: String = "",
		peck_perfect_count: int = 0) -> Dictionary:
	var perfect: bool = event.release == Release.THROW and event.on_beat
	var sneeze := perfect and rival_id == "maestro_peck" and peck_perfect_count > 0 and peck_perfect_count % 4 == 0
	return {"owner": event.state.owner, "marker_ticks": event.marker_ticks,
			"bass": event.pulse and not perfect, "vibrate": event.pulse and vibration_enabled,
			"gold_note": perfect, "grin": perfect, "perfect_bass": perfect and not sneeze,
			"sneeze": sneeze, "peck_furious": sneeze,
			"airhorn": event.release == Release.THROW and event.direction == Direction.UP}

# Resolve once on accepted startup. Each subsequent step reads the same
# move snapshot, even after the segment has been spent.
static func special(slot: int, data: Dictionary, requested: bool, meter: int,
		tick: int = 0, speaker_ready: int = 0) -> Dictionary:
	assert(slot in range(9, 13))
	# Both speaker versions use the same ready tick for this player.
	if slot == 9 and tick < speaker_ready:
		return {"accepted": false, "enhanced": false, "meter": meter, "speaker_ready": speaker_ready}
	var rules: Dictionary = data.enhancements
	var cost := int(rules.cost_segments) * Meter.SEGMENT
	var enhanced := requested and meter >= cost
	var move := {"slot": slot, "accepted": true, "enhanced": enhanced, "meter": meter - cost if enhanced else meter,
			"damage": 0, "forced_grab": false}
	match slot:
		9:
			move.speaker_ready = tick + int(data.speaker.cooldown_ticks)
			move.reach = scaled_distance(data.speaker.range_milliwidths, int(rules.speaker_range_percent) if enhanced else 100)
			move.pull = scaled_distance(data.speaker.pull_milliwidths, int(rules.pull_strength_percent) if enhanced else 100)
		10:
			move.distance = scaled_distance(data.dash_rules.distance_milliwidths, int(rules.dash_distance_percent) if enhanced else 100)
			move.reversals = int(rules.dash_reversals) if enhanced else 0
		11:
			move.limits = Vector2i(
					scaled_distance(data.recovery.width_milliwidths, int(rules.recovery_width_percent) if enhanced else 100),
					scaled_distance(data.recovery.rise_milliheights, int(rules.recovery_height_percent) if enhanced else 100))
			move.extra_finisher = enhanced
		12:
			move.active_ticks = int(rules.counter_active_ticks if enhanced else data.counter.active_ticks)
			move.damage = int(rules.counter_damage if enhanced else data.counter.damage)
			move.knockback_percent = int(rules.counter_knockback_percent if enhanced else data.counter.knockback_percent)
	return move

# Use the attacking fighter's current damage before adding counter damage.
# Query only the launch magnitude. Loading Dock never hits the opponent.
static func reversal(frame: int, attack: Attack, physical: bool, incoming: Vector2i,
		used: bool, data: Dictionary, strength: int, attacker: int, damage_hundredths: int,
		launch_strength: Callable, move: Dictionary = {}) -> Dictionary:
	assert(strength >= 0 and attacker in range(8) and damage_hundredths >= 0 and damage_hundredths <= 99900)
	var rules: Dictionary = data.counter if move.is_empty() else move
	var eligible := attack in [Attack.NORMAL, Attack.AERIAL, Attack.SPECIAL]
	var active := frame >= 1 and frame <= int(rules.active_ticks)
	var success := active and not used and eligible and physical and incoming != Vector2i.ZERO
	var launch := 0
	if success:
		var cap: Dictionary = data.counter.cap
		var ceiling: int = launch_strength.call(cap.fighter, int(cap.slot), int(cap.charge_percent),
				attacker, damage_hundredths)
		assert(ceiling >= 0)
		launch = mini(strength * int(rules.knockback_percent), ceiling * 100)
	return {"reversed": success, "used": used or success,
			"miss_recovery": not used and frame > rules.active_ticks and frame <= rules.active_ticks + data.counter.miss_ticks,
			"damage": int(rules.damage) if success else 0, "launch_hundredths": launch,
			"record_scratch": success, "cut_personal_music": success, "max_eligible": success,
			"direction": -incoming if success else Vector2i.ZERO}

# Each strike has its own list of targets and damage from the same revision.
static func begin_normal(slot: int, data: Dictionary) -> Dictionary:
	assert(slot in range(1, 9))
	var contacts := PackedByteArray()
	contacts.resize(data.damage.normals[slot - 1].size())
	return {"slot": slot, "hits": contacts, "landed": false,
			"damage": data.damage.normals[slot - 1].duplicate(),
			"pincer_percent": int(data.pincer_horizontal_percent)}

# The stage supplies confirmed XY contacts after defense and ledge checks.
# Precision is a contact subset, never a second hit. Index from zero.
static func normal_tick(before: Dictionary, index: int, contacts: int,
		precise: int = 0, landed: bool = false) -> Dictionary:
	var state := before.duplicate()
	var slot := int(before.slot)
	var hits := 0
	if not before.landed and index >= 0 and index < before.hits.size():
		hits = contacts & 0xff & ~before.hits[index]
		state.hits = before.hits.duplicate()
		state.hits[index] |= hits
	var last: bool = index == before.hits.size() - 1
	var skip: bool = slot == 8 and landed and not before.landed
	state.landed = before.landed or (landed and slot >= 5)
	return {"state": state, "hits": hits,
			"damage_per_hit": int(before.damage[index]) if hits else 0,
			"horizontal_percent": int(before.pincer_percent) if slot == 6 and (hits & precise) else 100,
			"vertical_percent": 100,
			"pinch": hits if slot == 1 and last else 0,
			"launch_up": hits if slot in [3, 7] else 0,
			"grab_opportunity": hits if slot == 4 and last else 0,
			"strong_horizontal": hits & precise if slot == 6 else 0,
			"meteor": hits & precise if slot == 8 else 0,
			"record_skip": skip, "repeat_syllable": skip}

# A single frame can catch a rival at the wrist and another at the tips.
static func horizontal_percent_for(event: Dictionary, target: int) -> int:
	assert(target in range(8))
	return int(event.horizontal_percent) if event.strong_horizontal & (1 << target) else 100

# Use a signed facing and a nonnegative travel step provided by movement.
static func crossfade_step(x: int, facing: int, distance: int, bounds: Vector2i) -> int:
	assert(facing in [-1, 1] and distance >= 0 and bounds.x <= x and x <= bounds.y)
	return clampi(x + facing * distance, bounds.x, bounds.y)

# Scale integer distances once at the boundary of the movement step.
static func scaled_distance(distance: int, percent: int) -> int:
	assert(distance >= 0 and percent >= 0)
	@warning_ignore("integer_division")
	return distance * percent / 100

# The stage supplies eligible horizontal gaps by slot after vertical tests.
static func speaker_contacts(gaps: Dictionary, move: Dictionary) -> int:
	if not move.accepted:
		return 0
	var contacts := 0
	for slot in gaps:
		assert(slot in range(8))
		if absi(gaps[slot]) <= move.reach:
			contacts |= 1 << slot
	return contacts

# The stage supplies rivals within the speaker pulse after ledge and
# invincibility checks. Shield contact consumes this pulse for that rival.
static func subwoofer(history: int, contacts: int, shields: int) -> Dictionary:
	var fresh := contacts & 0xff & ~history
	return {"history": history | fresh, "pull": fresh & ~shields, "blocked": fresh & shields,
			"damage": 0, "forced_grab": false}

static func pull_step(source_x: int, rival_x: int, move: Dictionary) -> int:
	var pull := int(move.get("pull", 0))
	return rival_x + clampi(source_x - rival_x, -pull, pull)

# Share one distance allowance across both legs of Fast Forward.
static func begin_hustle(move: Dictionary, facing: int) -> Dictionary:
	assert(facing in [-1, 1] and move.slot == 10)
	return {"phase": Hustle.RUN, "facing": facing, "reversals": move.reversals,
			"distance": move.distance, "elapsed": 0, "braking": 0, "followup_slot": 0}

static func hustle_step(before: Dictionary, input: Dictionary, data: Dictionary) -> Dictionary:
	var rules: Dictionary = data.dash_rules
	var state := before.duplicate()
	var dx := 0
	match before.phase:
		Hustle.RUN:
			var frame := int(before.elapsed) + 1
			var cancel := frame >= int(rules.cancel_first) and frame <= int(rules.cancel_last)
			if cancel and input.get("grab", false):
				state.phase = Hustle.GRAB
			elif cancel and input.get("claw", false):
				state.phase = Hustle.CLAW
				state.followup_slot = 2
			else:
				if input.get("reverse", false) and state.reversals > 0:
					state.facing = -state.facing
					state.reversals -= 1
				# Difference of cumulative distances avoids rounding drift over 18 frames.
				var duration := int(rules.travel_ticks)
				var length := int(before.distance)
				@warning_ignore("integer_division")
				dx = (length * frame / duration - length * (frame - 1) / duration) * int(state.facing)
				state.elapsed = frame
				if frame == duration:
					state.phase = Hustle.BRAKE
		Hustle.GRAB, Hustle.CLAW:
			if input.get("connected", false):
				state.phase = Hustle.DONE
			elif input.get("missed", false):
				state.phase = Hustle.BRAKE
		Hustle.BRAKE:
			state.braking -= 1
			if state.braking == 0:
				state.phase = Hustle.DONE
	if state.phase == Hustle.BRAKE and before.phase != Hustle.BRAKE:
		state.braking = int(rules.brake_ticks)
	return {"state": state, "dx": dx, "exposed": before.phase == Hustle.BRAKE,
			"damage": 0, "forced_grab": false, "grab_miss_ticks": 0}

# Both claws of Shell Shock share one strike. Always load damage and
# strike count together so that a missing tuning argument cannot yield 0%.
static func begin_attack(slot: int, data: Dictionary, move: Dictionary = {},
		charge_percent: int = 0) -> Dictionary:
	assert(slot in [11, 13, 14, 15, 16, 21])
	var extra: bool = slot == 11 and move.get("extra_finisher", false)
	var damage: Array = []
	if slot == 11:
		damage = data.damage.tornado.duplicate()
		if extra:
			damage.append(data.damage.hurricane_finisher)
	elif slot == 21:
		damage = [data.damage.dash]
	else:
		assert(charge_percent in range(101))
		var rule: Dictionary = data.damage.charged[slot - 13]
		for index in range(rule.min.size()):
			@warning_ignore("integer_division")
			damage.append(int(rule.min[index]) + (int(rule.max[index]) - int(rule.min[index])) * charge_percent / 100)
	var history := PackedByteArray()
	history.resize(damage.size())
	return {"slot": slot, "history": history, "extra_finisher": extra, "damage": damage}

static func attack_tick(before: Dictionary, index: int, contacts: int) -> Dictionary:
	var state := before.duplicate()
	var slot := int(before.slot)
	var hits := 0
	if index >= 0 and index < before.history.size():
		hits = contacts & 0xff & ~before.history[index]
		state.history = before.history.duplicate()
		state.history[index] |= hits
	var finish: bool = index == before.history.size() - 1
	var hurricane: bool = before.extra_finisher and finish
	return {"state": state, "hits": hits, "light_hits": hits if slot == 11 and not hurricane else 0,
			"strong_finisher": hits if hurricane else 0,
			"damage_per_hit": int(before.damage[index]) if hits else 0,
			"diagonal": hits if slot == 13 and finish else 0,
			"side_finisher": hits if slot == 14 else 0,
			"upward": hits if slot in [15, 21] else 0,
			"outward": hits if slot == 16 else 0}

# Apply horizontal steering immediately, independent of the soundtrack.
# Positions use thousandths of Ruckus's width/height to preserve 3.375.
static func tornado_step(offset: Vector2i, steer: int, step: Vector2i, limits: Vector2i) -> Vector2i:
	assert(absi(steer) <= 1 and step.x >= 0 and step.y >= 0 and limits.x >= 0 and limits.y >= 0)
	return Vector2i(clampi(offset.x + steer * step.x, -limits.x, limits.x), mini(offset.y + step.y, limits.y))

# Down + LB is contextual. An existing captive always gets the down throw.
static func grab_input(down: bool, spinning: bool, grounded: bool, lip: int) -> GrabInput:
	if spinning:
		return GrabInput.DOWN_THROW if down else GrabInput.NONE
	if down and grounded and lip >= 0:
		return GrabInput.FISH
	return GrabInput.CATCH

static func begin_fishing(lip: int, inward: int) -> Dictionary:
	assert(inward in [-1, 1])
	var state := Grapple.begin_clip(lip)
	state.inward = inward
	return state

static func fishing_tick(before: Dictionary, data: Dictionary, sweep: bool, current_lip: int,
		opponents: Array) -> Dictionary:
	var event := Grapple.clip_tick(before, int(data.ledge_clip.miss_ticks), sweep, current_lip, opponents)
	event.flip_inward = before.inward if event.target >= 0 else 0
	event.damage = int(data.ledge_clip.damage) if event.target >= 0 else 0
	event.pinned = before.phase == Grapple.Clip.WARNING or event.exposed
	return event

# Read-only animation hints. Neither facing nor displacement is changed.
static func leg_pose(tick: int, facing: int, displacement: int, data: Dictionary) -> Dictionary:
	return {"phase": tick % int(data.beat_ticks), "walking": displacement != 0,
			"moonwalk": facing * displacement < 0}

# The stage fixes a marked XY rectangle on startup. Speakers and record
# are presentation only. An ineligible activation never starts a windup.
static func begin_concert(owner: int, area: Rect2i, meter: int, grounded: bool, enabled: bool,
		participants: int = 0xff, opponents: int = -1) -> Dictionary:
	assert(owner in range(8) and area.has_area())
	if not grounded or not enabled or meter < Meter.CAP:
		return {}
	var rivals := (participants & ~(1 << owner)) if opponents == -1 else opponents
	return {"owner": owner, "area": area, "elapsed": 0, "done": false,
			"participants": participants, "opponents": rivals}

# Each tick returns a one-shot meter cost. The stage supplies eligible
# XY hurtboxes by player slot after defense and friendly-fire checks.
# A simultaneous two-speaker finale is one damage event.
static func concert_tick(before: Dictionary, data: Dictionary, hurtboxes: Dictionary, interrupted: bool) -> Dictionary:
	var state := before.duplicate()
	var event := {"state": state, "warning": false, "cost": 0, "hits": 0, "push_x": 0,
			"damage_per_hit": 0, "finisher": false, "goodnight": false, "sold_out": false, "achievement": ""}
	if state.is_empty() or state.done:
		return event
	var rules: Dictionary = data.ultimate
	var elapsed := int(before.elapsed)
	var since_first := elapsed - int(rules.warning_ticks)
	state.elapsed += 1
	if since_first < 0:
		if interrupted:
			state.done = true
			event.cost = 2 * Meter.SEGMENT
		else:
			event.warning = true
		return event
	if since_first == 0:
		event.cost = Meter.CAP
	var gap := int(rules.trial_gap_ticks)
	if since_first % gap != 0:
		return event
	@warning_ignore("integer_division")
	var phase := since_first / gap
	var area: Rect2i = state.area
	for slot in hurtboxes:
		assert(slot in range(8))
		if slot != state.owner and area.intersects(hurtboxes[slot]):
			event.hits |= 1 << slot
	if phase == int(rules.blasts):
		event.finisher = true
		var seven := 0xff & ~(1 << int(state.owner))
		event.sold_out = state.participants == 0xff and state.opponents == seven and event.hits == seven
		if event.sold_out:
			event.achievement = data.ultimate.achievement
		event.goodnight = true
		state.done = true
	else:
		event.push_x = 1 if phase % 2 == 0 else -1
	if event.hits:
		event.damage_per_hit = int(rules.finisher_damage if event.finisher else rules.blast_damage)
	return event
