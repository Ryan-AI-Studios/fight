extends RefCounted

const Meter = preload("res://simulation/showmanship.gd")

static func scaled(base: int, percent: int) -> int:
	@warning_ignore("integer_division")
	return (base * percent + 50) / 100

# Trial curve for the speed cap, expressed relative to Ruckus. Losing
# contact or stopping the skate breaks the continuous run.
static func skate(previous_ticks: int, ground: Dictionary, data: Dictionary) -> Dictionary:
	var duration := int(data.skating_ticks)
	var ticks := mini(previous_ticks + 1, duration) if ground.build_speed else 0
	var stats: Dictionary = data.relative_to_ruckus_percent
	var gain := int(stats.skating_speed) - int(stats.run_speed)
	@warning_ignore("integer_division")
	var speed := int(stats.run_speed) + gain * ticks / duration
	return {"ticks": ticks, "speed_percent": speed}

# Resolve once when the command is accepted. A second kick never spends again.
static func special(slot: int, requested: bool, meter: int, data: Dictionary, own_ice: bool = false) -> Dictionary:
	assert(slot >= 9 and slot <= 12)
	var rules: Dictionary = data.enhancements
	var cost := int(rules.cost_segments) * Meter.SEGMENT
	var enhanced := requested and meter >= cost
	var move := {"meter": meter - cost if enhanced else meter, "enhanced": enhanced}
	match slot:
		9:
			move.reach_width_percent = scaled(data.mist_reach_width_percent, rules.mist_reach_percent if enhanced else 100)
			move.width_percent = int(rules.mist_width_percent) if enhanced else 100
			move.damage = int(data.damage_percent["Brain Freeze"])
		10:
			var kick_rules: Dictionary = data.sundae_driver
			move.travel_width_percent = int(kick_rules.ice_travel_width_percent if own_ice else kick_rules.travel_width_percent)
			move.knockback_percent = int(kick_rules.ice_knockback_percent) if own_ice else 100
			move.miss_ticks = int(kick_rules.ice_miss_ticks if own_ice else kick_rules.miss_ticks)
			move.damage = int(data.damage_percent["Sundae Driver"])
			move.second_kick_percent = int(rules.second_kick_damage_percent) if enhanced else 0
		11:
			move.height_percent = scaled(data.fountain_height_percent, rules.fountain_height_percent if enhanced else 100)
			move.damage = int(data.damage_percent["Soda Fountain"])
			move.invincible = data.recovery_invincible
			move.limited_steering = enhanced
		12:
			move.rink_width_percent = scaled(data.rink_width_percent, rules.rink_width_percent if enhanced else 100)
			move.damage = int(rules.shockwave_damage if enhanced else data.damage_percent["Ice Rink"])
			var shockwave: Dictionary = rules if enhanced else data
			move.reach_each_side = int(shockwave.shockwave_reach_percent_each_side)
	return move

# The low eight bits record first-kick hits, the next eight record follow-ups.
# A missed or fully shielded opening cannot trigger Double Dip.
static func kick(move: Dictionary, history: int, second: bool, contacts: int, shielded: int) -> Dictionary:
	var offset := 8 if second else 0
	var hits := contacts & ~shielded & 0xff & ~(history >> offset)
	if second and (not move.enhanced or (history & 0xff) == 0):
		hits = 0
	var damage_percent := int(move.second_kick_percent) if second else 100
	return {"history": history | (hits << offset), "hits": hits,
			"follow_up": move.enhanced and not second and (history & 0xff) == 0 and hits != 0,
			"damage_percent": damage_percent if hits else 0,
			"damage_per_hit": scaled(move.damage, damage_percent) if hits else 0,
			"finish": hits if second or not move.enhanced else 0}

# One timer per affected fighter, shared across all sources. Start with -1.
# Contact is a confirmed mist hit. Damage is resolved separately. Only
# voluntary movement speed is scaled, never the fighter's action clock.
static func brain_freeze(slow_until: int, tick: int, contact: bool, data: Dictionary) -> Dictionary:
	var rules: Dictionary = data.brain_freeze
	var ready := slow_until < 0 or tick >= slow_until + int(rules.immunity_ticks)
	if ready:
		slow_until = tick + int(rules.slow_ticks) if contact else -1
	var remaining := maxi(0, slow_until - tick)
	return {"slow_until": slow_until, "snowflake_ticks": remaining,
			"immune": slow_until >= 0 and remaining == 0,
			"movement_speed_percent": int(rules.movement_speed_percent) if remaining > 0 else 100}

# The caller supplies contacts only while scoops or the avalanche overlap.
# Step zero starts the warning. After the third wave the stage can supply
# zero contacts while the machine shakes.
static func wave_at(elapsed: int, data: Dictionary) -> int:
	var since_start := elapsed - int(data.ultimate_windup_ticks)
	if since_start < 0:
		return 0
	var interval := int(data.wave_interval_ticks)
	var count := int(data.scoop_waves)
	var last := interval * (count - 1)
	if since_start >= last + int(data.playtest.avalanche_delay_ticks):
		return count + 1
	@warning_ignore("integer_division")
	return mini(1 + since_start / interval, count)

# One byte per wave tracks eligible fighter slots. Reset history for each
# ultimate. Warning markers, machine shake and closing gag have no hits.
static func great_brain_freeze(history: int, wave: int, contacts: int, data: Dictionary) -> Dictionary:
	var avalanche := int(data.scoop_waves) + 1
	if wave < 1 or wave > avalanche:
		return {"history": history, "hits": 0, "launch": 0, "damage_per_hit": 0}
	var offset := (wave - 1) * 8
	var hits := contacts & 0xff & ~(history >> offset)
	var damage := int(data.avalanche_damage if wave == avalanche else data.wave_damage)
	return {"history": history | (hits << offset), "hits": hits, "damage_per_hit": damage if hits else 0,
			"launch": hits if wave == avalanche else 0}

# A surface is one continuous piece of floor. Use surface-local X so ice
# rides with a moving platform. A negative surface means airborne.
static func trail(owner: int, tick: int, surface: int, bounds: Vector2i,
		previous_x: int, x: int, running: bool, data: Dictionary) -> Dictionary:
	if not running or surface < 0 or previous_x == x:
		return {}
	var left := maxi(bounds.x, mini(previous_x, x))
	var right := mini(bounds.y, maxi(previous_x, x))
	if left >= right:
		return {}
	return {"owner": owner, "surface": surface, "left": left, "right": right, "rink": false,
			"first": tick, "expiry": tick + int(data.trail_ticks)}

# The stage supplies the impact position in hundredths of a character width.
static func rink(owner: int, tick: int, surface: int, bounds: Vector2i,
		x: int, data: Dictionary, enhanced: bool = false) -> Dictionary:
	var half_width := scaled(data.rink_width_percent, 50)
	if surface < 0 or x < bounds.x or x > bounds.y or bounds.x >= bounds.y or half_width <= 0:
		return {}
	var duration := int(data.rink_ticks)
	if enhanced:
		half_width = scaled(half_width, data.enhancements.rink_width_percent)
		duration = int(data.enhancements.rink_ticks)
	return {"owner": owner, "surface": surface, "left": maxi(bounds.x, x - half_width),
			"right": mini(bounds.y, x + half_width), "rink": true,
			"first": tick, "expiry": tick + duration}

# Keep prior snapshots untouched. Remove ice with its floor, even if the
# stage will later replace that floor at the same position.
static func advance(before: Array, tick: int, surfaces: Array, additions: Array) -> Array:
	var active := []
	var rink_slots := {}
	for patch in before + additions:
		if patch.is_empty() or patch.surface not in surfaces or tick < patch.first or tick >= patch.expiry:
			continue
		if patch.rink:
			if rink_slots.has(patch.owner):
				active[rink_slots[patch.owner]] = patch
				continue
			rink_slots[patch.owner] = active.size()
		active.append(patch)
	return active

# Check existing ice before laying this tick's new strip. Multiple
# owners can share one spot, but the braking reduction applies only once.
static func footing(active: Array, player: int, surface: int, x: int,
		skating: bool, data: Dictionary) -> Dictionary:
	var slick := false
	var own := false
	if surface >= 0:
		for patch in active:
			if patch.surface == surface and patch.left <= x and x <= patch.right:
				slick = true
				if patch.owner == player:
					own = true
					break
	return {"braking_percent": int(data.ice_braking_percent) if slick else 100,
			"build_speed": own and skating, "sundae_bonus": own}
