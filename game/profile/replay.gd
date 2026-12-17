extends RefCounted

# A supported simulation revision can play multiple balance patches when
# their original data is available. Never silently substitute current tuning.
static func unavailable_reason(recording: Dictionary, simulations: Array, revisions: Array) -> String:
	if recording.simulation not in simulations:
		return "Requires the simulation from game version %s." % recording.version
	if recording.revision not in revisions:
		return "Requires the original fighter and stage data for patch %s." % recording.patch
	return ""

# The caller restores the snapshot immediately before the selected tick.
# Each input row contains one entry per player, indexed by slot.
# Pass the active controller, CPU or dummy input for each overridden slot.
# Omitted slots continue playing their original inputs.
static func takeover_inputs(recorded: Array, overrides: Dictionary) -> Array:
	var practice := recorded.duplicate(true)
	for slot in overrides:
		assert(slot is int and slot >= 0 and slot < recorded.size())
		var value = overrides[slot]
		practice[slot] = value.duplicate(true) if value is Dictionary or value is Array else value
	return practice
