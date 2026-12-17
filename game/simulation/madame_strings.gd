extends RefCounted

const Grapple = preload("res://simulation/grapple.gd")

enum PuppetPhase { READY, SENDING, AWAY, RETURNING }

static func initial() -> Dictionary:
	return {"puppet_phase": PuppetPhase.READY, "puppet_ticks": 0, "pair": {},
			"clip": {"phase": Grapple.Clip.DONE, "lip": -1, "remaining": 0}}

# Contacts are stage-resolved slot masks. Each swipe has its own mask, so a
# rival may be hit once by each visibly separate part of the paired move.
static func begin_pair(first_damage: int, second_damage: int, data: Dictionary) -> Dictionary:
	return {"first_damage": first_damage, "second_damage": second_damage,
			"gap": int(data.puppet.pair_gap_ticks), "elapsed": 0,
			"first_done": false, "second_done": false, "first_history": 0, "second_history": 0}

static func double_take(data: Dictionary) -> Dictionary:
	var damage: Array = data.puppet.double_take
	return begin_pair(int(damage[0]), int(damage[1]), data)

static func pair_tick(before: Dictionary, puppet_contacts: int, hand_contacts: int,
		shielded: int, interrupted: bool = false) -> Dictionary:
	var state := before.duplicate(true)
	var first := 0
	var second := 0
	if interrupted:
		state.first_done = true
		state.second_done = true
	if not state.first_done:
		first = puppet_contacts & 0xff & ~shielded & ~int(state.first_history)
		state.first_history |= puppet_contacts & 0xff
		state.first_done = true
	elif state.elapsed >= int(state.gap) and not state.second_done:
		second = hand_contacts & 0xff & ~shielded & ~int(state.second_history)
		state.second_history |= hand_contacts & 0xff
		state.second_done = true
	state.elapsed += 1
	return {"state": state, "first_hits": first, "second_hits": second,
			"first_damage": int(state.first_damage) if first else 0,
			"second_damage": int(state.second_damage) if second else 0}

static func begin_puppet(before: Dictionary) -> Dictionary:
	var state := before.duplicate(true)
	if state.puppet_phase != PuppetPhase.READY or state.clip.phase != Grapple.Clip.DONE:
		return state
	state.puppet_phase = PuppetPhase.SENDING
	state.puppet_ticks = 0
	return state

# Interrupts return the puppet from either the send or away phase. The input
# is a resolved puppet hurtbox contact for this tick.
static func puppet_tick(before: Dictionary, interrupt_contact: bool, data: Dictionary) -> Dictionary:
	var state := before.duplicate(true)
	var interrupted := false
	match int(before.puppet_phase):
		PuppetPhase.SENDING:
			if interrupt_contact:
				state.puppet_phase = PuppetPhase.RETURNING
				state.puppet_ticks = int(data.puppet.return_ticks)
				interrupted = true
			else:
				state.puppet_ticks += 1
				if state.puppet_ticks >= int(data.puppet.send_ticks):
					state.puppet_phase = PuppetPhase.AWAY
					state.puppet_ticks = 0
		PuppetPhase.AWAY:
			if interrupt_contact:
				state.puppet_phase = PuppetPhase.RETURNING
				state.puppet_ticks = int(data.puppet.return_ticks)
				interrupted = true
		PuppetPhase.RETURNING:
			state.puppet_ticks = maxi(0, int(before.puppet_ticks) - 1)
			if state.puppet_ticks == 0:
				state.puppet_phase = PuppetPhase.READY
	return {"state": state, "interrupted": interrupted,
			"can_attack": state.puppet_phase == PuppetPhase.AWAY and not interrupted}

static func begin_loose_end(before: Dictionary, lip: int) -> Dictionary:
	assert(lip >= 0 and before.puppet_phase == PuppetPhase.READY)
	var state := before.duplicate(true)
	state.clip = {"phase": Grapple.Clip.WARNING, "lip": lip, "remaining": 0, "elapsed": 0}
	state.puppet_phase = PuppetPhase.SENDING
	state.puppet_ticks = 0
	return state

# Stage supplies current lip and contacts, including hang duration, overlap,
# and protection. A miss commits to the configured recovery window.
static func loose_end_tick(before: Dictionary, contacts: Array, puppet_hit: bool,
		current_lip: int, data: Dictionary) -> Dictionary:
	var state := before.duplicate(true)
	var clip: Dictionary = state.clip
	var target := -1
	var damage := 0
	var interrupted := false
	if clip.phase == Grapple.Clip.WARNING:
		if puppet_hit:
			clip.phase = Grapple.Clip.RECOVERY
			clip.remaining = int(data.puppet.clip_miss_ticks)
			interrupted = true
		else:
			clip.elapsed += 1
			if clip.elapsed == int(data.puppet.clip_frame):
				if current_lip == clip.lip:
					target = Grapple.longest_hang(current_lip, contacts)
				if target >= 0:
					clip.phase = Grapple.Clip.DONE
					damage = int(data.puppet.clip_damage)
				else:
					clip.phase = Grapple.Clip.RECOVERY
					clip.remaining = int(data.puppet.clip_miss_ticks)
	elif clip.phase == Grapple.Clip.RECOVERY:
		clip.remaining -= 1
		if clip.remaining <= 0:
			clip.phase = Grapple.Clip.DONE
	state.clip = clip
	if clip.phase == Grapple.Clip.RECOVERY:
		state.puppet_phase = PuppetPhase.RETURNING
		state.puppet_ticks = clip.remaining
	elif clip.phase == Grapple.Clip.DONE:
		state.puppet_phase = PuppetPhase.READY
		state.puppet_ticks = 0
	return {"state": state, "target": target, "damage": damage,
			"interrupted": interrupted, "exposed": clip.phase == Grapple.Clip.RECOVERY}
