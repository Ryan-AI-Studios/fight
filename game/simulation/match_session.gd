extends RefCounted
## Tick-indexed input, bounded prediction history and one-way effect confirmation.
const Match = preload("res://simulation/training_match.gd")
const HISTORY := 8
var state: Dictionary
var _rules: Dictionary
var _before := {}
var _inputs := {}
var _events := {}
var _confirmed := 0

func _init(config: Dictionary, slots: int, seed_value := 1) -> void:
	assert(slots >= 2 and slots <= 8)
	_rules = config.duplicate(true)
	state = Match.initial(_rules, slots, seed_value)

func step(inputs: Array) -> void:
	assert(inputs.size() == state.fighters.size())
	var tick := int(state.tick) + 1
	_before[tick] = state.duplicate(true)
	_inputs[tick] = inputs.duplicate()
	_events[tick] = Match.advance(state, _rules, inputs)
	_before.erase(tick - HISTORY)
	_inputs.erase(tick - HISTORY)

func correct(tick: int, slot: int, mask: int) -> bool:
	if tick <= _confirmed or not _before.has(tick) or slot < 0 or slot >= state.fighters.size():
		return false
	if _inputs[tick][slot] == mask:
		return true
	_inputs[tick][slot] = mask
	var last := int(state.tick)
	state = _before[tick].duplicate(true)
	for frame in range(tick, last + 1):
		step(_inputs[frame])
	return true

func confirm_through(tick: int) -> Array:
	var ready := []
	while _confirmed < mini(tick, state.tick):
		_confirmed += 1
		ready.append_array(_events[_confirmed])
		_events.erase(_confirmed)
		_before.erase(_confirmed)
		_inputs.erase(_confirmed)
	return ready

# Diagnostic only. The match loop does not serialize on each update.
func fingerprint() -> String:
	return JSON.stringify(state, "", true).sha256_text()
