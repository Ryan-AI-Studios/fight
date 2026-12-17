extends RefCounted

enum WallResult { NONE, REBOUND, RICOCHET }
enum Incoming { ORDINARY, HEAVY, GRAB }

# Scale the target distance, not the launch velocity. Round to the nearest
# simulation unit so repeated runs use the same playfield dimensions.
static func distance_for(base: int, percent: int) -> int:
	assert(base >= 0 and percent > 0)
	@warning_ignore("integer_division")
	return (base * percent + 50) / 100

# Reset this mask at activation. A ricochet never resets it. Only call
# on an accepted damage contact, after shields and invincibility.
static func pinball_hit(damaged: int, target: int) -> Dictionary:
	assert(target >= 0 and target < 8)
	var bit := 1 << target
	return {"damaged": damaged | bit, "hit": (damaged & bit) == 0}

# Only applies during the flattening window. Damage and launch strength
# are tuned separately from deciding whether the move continues.
static func flipper_contact(remaining: int, incoming: Incoming) -> Dictionary:
	if remaining > 0 and incoming == Incoming.ORDINARY:
		return {"remaining": remaining - 1, "interrupted": false}
	return {"remaining": 0, "interrupted": true}

# The stage supplies ledges on Boingo's current floor. The result describes
# the horizontal extent only. Collision still needs vertical overlap.
static func flipper_snatcher(x: int, reach: int, ledges: PackedInt32Array) -> Dictionary:
	assert(reach > 0)
	var nearest := x
	var distance := reach + 1
	for lip in ledges:
		var gap := absi(lip - x)
		if gap < distance or (gap == distance and lip < nearest):
			nearest = lip
			distance = gap
	if distance <= reach:
		return {"clip": true, "lip": nearest}
	return {"clip": false, "left": x - reach, "right": x + reach}

# One entry per player, regardless of how many Boingos are in the match.
# Placement and landing contacts come from the stage simulation.
static func place(pads: Dictionary, owner: int, tick: int, duration: int,
		surface: int, x: int, enhanced: bool = false) -> Dictionary:
	var next := pads.duplicate()
	next[owner] = {"surface": surface, "x": x, "first": tick, "expiry": tick + duration,
			"enhanced": enhanced, "ready": {}}
	return next

static func active(pads: Dictionary, owner: int, tick: int) -> bool:
	if not pads.has(owner):
		return false
	var pad: Dictionary = pads[owner]
	return pad.first <= tick and tick < pad.expiry

# Call for a resolved pad landing. A pad is not a grounded landing.
# Replace only the affected pad and rider, preserving rollback snapshots.
static func land_on_pad(pads: Dictionary, owner: int, tick: int, rider: Dictionary,
		data: Dictionary) -> Dictionary:
	if not active(pads, owner, tick) or tick < pads[owner].ready.get(rider.slot, 0):
		return {"pads": pads, "rider": rider, "launched": false}
	var updated := pads.duplicate()
	var pad: Dictionary = pads[owner].duplicate(true)
	pad.ready[rider.slot] = tick + int(data.pad_rider_cooldown_ticks)
	updated[owner] = pad
	var lifted := rider.duplicate()
	var height := int(data.pad_height_percent)
	if pad.enhanced:
		height = distance_for(height, int(data.enhancements.super_trampoline_height_percent))
	lifted.launch_height_percent = height
	return {"pads": updated, "rider": lifted, "launched": true}

# One history per castle. Only pass confirmed contacts for captured fighters.
# A negative count marks a completed final launch.
static func castle_contact(history: Dictionary, target: int, finish: bool, rules: Dictionary) -> Dictionary:
	var count := int(history.get(target, 0))
	if count < 0 or (not finish and count >= int(rules.damaging_bounces)):
		return {"history": history, "damage": 0, "launch": false}
	var next := history.duplicate()
	next[target] = -1 if finish else count + 1
	var damage := int(rules.finisher_damage if finish else rules.bounce_damage)
	return {"history": next, "damage": damage, "launch": finish}

# The caller supplies remaining uses for this airtime and this side special.
# One wall contact can trigger only one effect. A spent special cannot
# borrow the passive to ricochet twice during the same move.
static func wall_contact(air_uses: int, special_uses: int, self_propelled: bool,
		in_cannonball: bool) -> Dictionary:
	var result := WallResult.NONE
	if self_propelled:
		if in_cannonball and special_uses > 0:
			result = WallResult.RICOCHET
			special_uses -= 1
		elif not in_cannonball and air_uses > 0:
			result = WallResult.REBOUND
			air_uses -= 1
	return {"air": air_uses, "special": special_uses, "result": result}
