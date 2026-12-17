extends SceneTree
## Informational eight-slot rollback benchmark; correctness has no speed threshold.
## Run: godot --headless --path game --script res://tests/benchmark.gd
const Session = preload("res://simulation/match_session.gd")
const Movement = preload("res://simulation/training_movement.gd")
const SAMPLES := 200
const WARMUP := 10
const DEPTH := 7
var combat_frames := 0
var moving_frames := 0
var confirmed_events := 0

func _initialize() -> void:
	var config: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/training.json"))
	if not config is Dictionary:
		printerr("Benchmark requires res://data/training.json")
		quit(1)
		return
	var durations: Array[int] = []
	for sample in range(SAMPLES + WARMUP):
		var elapsed := _sample(config, sample)
		if elapsed < 0:
			quit(1)
			return
		if sample >= WARMUP:
			durations.append(elapsed)
	durations.sort()
	var middle := floori(SAMPLES / 2.0)
	var median := (durations[middle - 1] + durations[middle]) / 2.0
	var p95: int = durations[ceili(SAMPLES * 0.95) - 1]
	print("Rollback benchmark: 8 slots, ", DEPTH, " replayed ticks, ", SAMPLES,
		" measured samples, ", WARMUP, " discarded warmups")
	print("correct() restoration + replay only: median ", median, " usec; p95 ", p95, " usec")
	print("Clean fingerprints + confirmed events matched; combat frames: ", combat_frames,
		", moving frames: ", moving_frames, ", confirmed events: ", confirmed_events)
	quit(0)

func _inputs(session, tick: int, scenario: int) -> Array:
	var inputs := []
	for slot in range(8):
		var fighter: Dictionary = session.state.fighters[slot]
		var mask: int = Movement.RIGHT if int(fighter.x) < 0 else Movement.LEFT
		var phase := (tick + slot * 5 + scenario * 3) % 43
		if phase == 4 or phase == 19:
			mask |= Movement.JAB
		if phase == 29:
			mask |= Movement.SPECIAL
		if phase == 38:
			mask |= Movement.JUMP
		if int(fighter.y) < -100:
			mask |= Movement.RECOVER
		inputs.append(mask)
	return inputs

func _candidate(session) -> int:
	for fighter in session.state.fighters:
		if fighter.action == "idle" and bool(fighter.grounded):
			return int(fighter.slot)
	return -1

func _activity(session) -> void:
	var fighting := false
	var moving := false
	for fighter in session.state.fighters:
		fighting = fighting or fighter.action in ["jab", "special", "recover", "hit"]
		moving = moving or int(fighter.vx) != 0 or int(fighter.vy) != 0
	combat_frames += int(fighting)
	moving_frames += int(moving)

func _sample(config: Dictionary, sample: int) -> int:
	# Short, independently seeded bouts prevent timing an already-decided match.
	var clean := Session.new(config, 8, sample + 1)
	var predicted := Session.new(config, 8, sample + 1)
	var prelude := sample % 64
	var clean_events := []
	var predicted_events := []
	for tick in range(1, prelude + 1):
		var row := _inputs(clean, tick, sample)
		clean_events.append_array(clean.step_local(row))
		predicted_events.append_array(predicted.step_local(row))
		_activity(clean)
	# Select a grounded idle actor so the changed input is actually consumed.
	var slot := _candidate(clean)
	for extra in range(40):
		if slot >= 0:
			break
		prelude += 1
		var row := _inputs(clean, prelude, sample)
		clean_events.append_array(clean.step_local(row))
		predicted_events.append_array(predicted.step_local(row))
		_activity(clean)
		slot = _candidate(clean)
	if slot < 0:
		return _fail(sample, "no active correction candidate")
	if clean_events != predicted_events:
		return _fail(sample, "prelude event mismatch")
	var corrected_tick := prelude + 1
	var corrected_mask := 0
	for tick in range(corrected_tick, corrected_tick + DEPTH):
		# Generate the canonical stream once; prediction receives the same later rows.
		var row := _inputs(clean, tick, sample)
		var wrong := row.duplicate()
		if tick == corrected_tick:
			corrected_mask = int(row[slot])
			wrong[slot] = (corrected_mask ^ (Movement.LEFT | Movement.RIGHT)) | Movement.JUMP
		clean.step(row)
		predicted.step(wrong)
		_activity(clean)
	if clean.fingerprint() == predicted.fingerprint():
		return _fail(sample, "prediction did not diverge")
	# Nothing except the real session correction is inside this timing interval.
	var start := Time.get_ticks_usec()
	var accepted: bool = predicted.correct(corrected_tick, slot, corrected_mask)
	var elapsed := Time.get_ticks_usec() - start
	if not accepted:
		return _fail(sample, "seven-tick correction rejected")
	if predicted.fingerprint() != clean.fingerprint():
		return _fail(sample, "corrected fingerprint mismatch")
	clean_events.append_array(clean.confirm_through(int(clean.state.tick)))
	predicted_events.append_array(predicted.confirm_through(int(predicted.state.tick)))
	if clean_events != predicted_events:
		return _fail(sample, "confirmed event mismatch")
	if not predicted.confirm_through(int(predicted.state.tick)).is_empty():
		return _fail(sample, "duplicate confirmed events")
	confirmed_events += clean_events.size()
	return elapsed

func _fail(sample: int, reason: String) -> int:
	printerr("Benchmark sample ", sample, ": ", reason)
	return -1
