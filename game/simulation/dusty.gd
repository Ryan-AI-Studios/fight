extends RefCounted

const Meter = preload("res://simulation/showmanship.gd")

enum Action { STAND, SPRINT, ATTACK, JUMP, COUNTER }
enum Contact { STRIKE, GRAB, FLOOR_HAZARD }
enum Vault { AIRBORNE, STUMBLE, INTERRUPTED, COMPLETE }
enum Guard { OPEN, SHIELD, PARRY, INVINCIBLE }
enum Dive { FALLING, BURIED, BLOCKED, COMPLETE }
enum Stunt { WARNING, FACADE, HOOP, SHOCKWAVE, CREDITS }

static func scaled(value: int, percent: int) -> int:
	@warning_ignore("integer_division")
	return (value * percent + 50) / 100

# Resolve once at the start. Distances use hundredths of Ruckus's width or height.
static func special(slot: int, requested: bool, meter: int, data: Dictionary) -> Dictionary:
	assert(slot >= 9 and slot <= 12)
	var rules: Dictionary = data.enhancements
	var cost := int(rules.cost_segments) * Meter.SEGMENT
	var enhanced := requested and meter >= cost
	var move := {"meter": meter - cost if enhanced else meter, "enhanced": enhanced}
	match slot:
		9:
			move.pull_reach_width_percent = scaled(data.pull_reach_width_percent, rules.pull_reach_percent if enhanced else 100)
			move.damage = int(data.damage_percent["Dust Devil"])
		10:
			move.vault_reach_width_percent = int(rules.vault_reach_width_percent if enhanced else data.vault_reach_width_percent)
			move.vault_miss_ticks = int(data.vault_miss_ticks)
			move.air_jumps = int(data.air_jumps)
			move.adjustment = int(rules.adjustment_width_percent) if enhanced else 0
			move.damage = int(data.damage_percent["Stunt Double"])
		11:
			move.height_percent = scaled(data.ejection_height_percent, rules.ejection_height_percent if enhanced else 100)
			move.limited_steering = enhanced
			move.damage = int(data.damage_percent["Emergency Ejection"])
		12:
			move.active_ticks = int(data.counter_ticks) + (int(rules.extra_counter_ticks) if enhanced else 0)
			move.miss_ticks = int(data.counter_miss_ticks)
			move.damage = int(data.damage_percent["Take Two"])
			move.knockback_percent = int(rules.counter_knockback_percent) if enhanced else 100
	return move

# Count from the first active frame. Stop on a successful counter or interruption.
static func take_two(move: Dictionary, frame: int, kind: Contact) -> Dictionary:
	var active := frame >= 1 and frame <= int(move.active_ticks)
	var countered := active and kind == Contact.STRIKE
	var recovery: bool = frame > move.active_ticks and frame <= move.active_ticks + move.miss_ticks
	return {"countered": countered, "knockback_percent": move.knockback_percent if countered else 0,
			"damage": move.damage if countered else 0, "recovering": recovery}

# Sample the streak immediately before starting the attack.
static func sprint_ticks(previous: int, sprinting: bool, data: Dictionary) -> int:
	return mini(previous + 1, int(data.dash_sprint_ticks)) if sprinting else 0

static func rolling_thunder(ticks: int, missed: bool, data: Dictionary) -> Dictionary:
	var full := ticks >= int(data.dash_sprint_ticks)
	var damages: Array = data.damage_percent["Rolling Thunder"]
	return {"full": full, "damage": 0 if missed else int(damages[1 if full else 0]),
			"recovery_override": int(data.dash_full_miss_ticks) if full and missed else null}

# Ground actions are resolved before contacts. The sprint changes only
# Dusty's vertical extent. Attack and jump leave the low pose immediately.
static func pose(action: Action, data: Dictionary, reversed: bool = false) -> Dictionary:
	var rolling := action == Action.SPRINT
	return {"rolling": rolling, "height": int(data.roll_height_percent) if rolling else 100,
			"speed_percent": int(data.reversal_speed_percent) if rolling and reversed else 100,
			"counter": action == Action.COUNTER}

# Inputs already overlap horizontally. A strike's lowest point is relative
# to Dusty's feet in hundredths of his standing height. Grab and floor contacts have passed their own
# range checks. The caller marks only active Take Two ticks as COUNTER.
static func contact(body: Dictionary, kind: Contact, bottom: int = 0) -> Dictionary:
	var connects: bool = kind != Contact.STRIKE or bottom < int(body.height)
	var countered: bool = connects and body.counter and kind == Contact.STRIKE
	return {"hit": connects and not countered, "countered": countered}

# Candidate positions are in hundredths of Ruckus's width. The stage
# filters teams and vertical reach. Shielding still allows a vault.
static func begin_vault(x: int, facing: int, rivals: Dictionary, move: Dictionary,
		jumps: int, guards: Dictionary = {}) -> Dictionary:
	assert(facing in [-1, 1] and jumps >= 0 and jumps <= int(move.air_jumps))
	var target := -1
	var best := int(move.vault_reach_width_percent) + 1
	# Trial tie-break: lower player slot at equal distance.
	for slot in range(8):
		if not rivals.has(slot) or guards.get(slot, Guard.OPEN) == Guard.INVINCIBLE:
			continue
		var distance := (int(rivals[slot]) - x) * facing
		if distance >= 0 and distance < best:
			target = slot
			best = distance
	var miss_ticks := int(move.vault_miss_ticks)
	return {"phase": Vault.STUMBLE if target == -1 else Vault.AIRBORNE,
			"can_adjust": target != -1 and move.enhanced,
			"adjustment": move.adjustment, "damage": move.damage,
			"target": target, "jumps": jumps, "miss_ticks": miss_ticks,
			"remaining": miss_ticks if target == -1 else 0}

# Defense is resolved at impact, independently of the guard at takeoff.
# A miss starts recovery immediately. Count down once per elapsed tick.
static func vault_tick(before: Dictionary, intercepted: bool, descending_contact: bool,
		precise: bool, landed: bool, guard: Guard = Guard.OPEN, steer: int = 0) -> Dictionary:
	assert(steer in [-1, 0, 1])
	var state := before.duplicate()
	var adjustment := 0
	var hit := false
	var blocked := false
	var parried := false
	if before.phase == Vault.STUMBLE:
		state.remaining -= 1
		if state.remaining == 0:
			state.phase = Vault.COMPLETE
	elif before.phase == Vault.AIRBORNE:
		if intercepted:
			state.phase = Vault.INTERRUPTED
		elif descending_contact and guard != Guard.INVINCIBLE:
			blocked = guard == Guard.SHIELD
			parried = guard == Guard.PARRY
			hit = guard == Guard.OPEN
			state.phase = Vault.COMPLETE
		elif landed:
			state.phase = Vault.STUMBLE
			state.remaining = before.miss_ticks
		elif state.can_adjust and steer != 0:
			adjustment = steer * int(before.adjustment)
			state.can_adjust = false
	if state.phase != Vault.AIRBORNE:
		state.can_adjust = false
	return {"state": state, "hit": hit, "meteor": hit and precise, "damage": before.damage if hit else 0,
			"blocked": blocked, "parried": parried, "adjustment": adjustment}

static func begin_dive(jumps: int, recovery_ready: bool) -> Dictionary:
	return {"phase": Dive.FALLING, "jumps": jumps, "recovery_ready": recovery_ready, "remaining": 0}

# Resolve confirmed contacts before floor impact. A bounce isn't a landing.
# The shared movement rules handle resource refresh on an actual landing.
static func boots_first(before: Dictionary, data: Dictionary, contact_now: bool,
		precise: bool, floor_contact: bool, guard: Guard = Guard.OPEN) -> Dictionary:
	var state := before.duplicate()
	var rules: Dictionary = data.boots_first
	var bounce_height := 0
	if before.remaining > 0:
		state.remaining -= 1
		if state.remaining == 0:
			state.phase = Dive.COMPLETE
	elif before.phase == Dive.FALLING:
		if contact_now and guard == Guard.OPEN:
			bounce_height = int(rules.bounce_height_percent)
			state.phase = Dive.COMPLETE
		elif contact_now and guard == Guard.SHIELD:
			state.phase = Dive.BLOCKED
			state.remaining = int(rules.shield_recovery_ticks)
		elif contact_now and guard == Guard.PARRY:
			state.phase = Dive.COMPLETE
		elif floor_contact:
			state.phase = Dive.BURIED
			state.remaining = int(rules.burial_ticks)
	return {"state": state, "bounce_height_percent": bounce_height,
			"damage": int(data.damage_percent["Boots First"]) if bounce_height else 0,
			"meteor": bounce_height > 0 and precise}

# Elapsed ticks start at zero. Each impact samples all eight slots once.
# The hoop-to-landing gap is provisional and separate from the facade interval.
static func stunt_tick(elapsed: int, contacts: int, openings: int, data: Dictionary) -> Dictionary:
	var rules: Dictionary = data.ultimate
	var since_first := elapsed - int(rules.warning_ticks)
	var interval := int(rules.interval_ticks)
	var last := (int(rules.facades) - 1) * interval
	var wave := last + int(data.playtest.shockwave_delay_ticks)
	var phase := Stunt.WARNING
	var damage := 0
	if since_first >= 0 and since_first <= last and since_first % interval == 0:
		phase = Stunt.FACADE
		damage = int(rules.facade_damage)
	elif since_first == wave:
		phase = Stunt.SHOCKWAVE
		damage = int(rules.shockwave_damage)
	elif since_first > wave:
		phase = Stunt.CREDITS
	elif since_first > last:
		phase = Stunt.HOOP
	var result := stunt(phase, 0, contacts, openings)
	result.phase = phase
	result.damage_per_hit = damage if result.hits else 0
	return result

# Keep a separate contact mask for each falling facade and the final wave.
# The caller supplies current overlaps and the slots inside marked openings.
static func stunt(phase: Stunt, previous: int, contacts: int, openings: int = 0) -> Dictionary:
	var hits := contacts & 0xff & ~previous
	if phase == Stunt.FACADE:
		hits &= ~openings
	elif phase != Stunt.SHOCKWAVE:
		hits = 0
	return {"history": previous | hits, "hits": hits,
			"launch": hits if phase == Stunt.SHOCKWAVE else 0}
