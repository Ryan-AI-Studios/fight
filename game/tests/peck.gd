extends RefCounted

const Peck = preload("res://simulation/peck.gd")

static func run(check: Callable) -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/maestro-peck.json").simplify_path()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var delay := int(data.encore_delay_ticks)
	var pulses := int(data.metronome_pulses)
	check.call(delay == 24 and delay * 5 == Engine.physics_ticks_per_second * 2, "Encore after 0.4 seconds")
	check.call(data.air_jumps == 1 and pulses == 3, "Peck jump and pulse counts")
	var attack := {"kind": Peck.Kind.ORIGINAL, "owner": 0, "id": 5, "move_slot": 1, "finisher": false,
			"at": Vector2i(-40, 30), "tick": 10}
	for slot in range(1, 23):
		attack.move_slot = slot
		attack.finisher = false
		check.call(Peck.queue_encore([], attack, data).is_empty(), "no repeat for opening hit %d" % slot)
		attack.finisher = true
		var queued := Peck.queue_encore([], attack, data)
		check.call(queued.size() == (1 if slot in [1, 4] else 0), "Encore move eligibility %d" % slot)
		if not queued.is_empty():
			var repeat := Peck.advance(queued, attack.tick + delay)
			check.call(repeat.events[0].move_slot == slot and repeat.pending.is_empty(), "repeat keeps its finisher")
	attack.move_slot = 1
	var pending := Peck.queue_encore([], attack, data)
	check.call(Peck.queue_encore(pending, attack, data).size() == 1, "one Encore for a crowded hit")
	attack.at = Vector2i(300, 0)
	var before := Peck.advance(pending, 33)
	check.call(before.events.is_empty() and before.warnings[0].ticks_left == 1, "visual warning before Encore")
	var due := Peck.advance(before.pending, 34)
	check.call(due.events.size() == 1 and due.events[0].at == Vector2i(-40, 30)
			and due.events[0].damage_percent == 50 and due.events[0].knockback_percent == 40,
			"Encore repeats at original point with half damage and 40 percent knockback")
	check.call(due.pending.is_empty() and due.warnings.is_empty(), "Encore consumed")
	check.call(Peck.queue_encore([], due.events[0], data).is_empty(), "no recursive Encore")
	test_missed_finishers(check, data)
	test_symphony(check, data)
	test_enhancements(check, data)
	# Use 12 ticks as a test fixture. Coincide the second pulse with Encore.
	var placed := Peck.place_marker(pending, 0, 6, Vector2i.ZERO, 10, 12, pulses)
	var state := placed
	var beats := []
	for tick in range(10, 60):
		var step := Peck.advance(state, tick)
		if tick == 10:
			check.call(step.warnings[1].beats_left == 3 and step.warnings[1].ticks_left == 12,
					"marker tells renderer when and how many")
		if tick == 34:
			check.call(step.events.size() == 2 and step.warnings[0].beats_left == 1, "simultaneous rhythm cues")
		for event in step.events:
			if event.kind == Peck.Kind.PULSE:
				beats.append(tick)
				check.call(event.damage_percent == 100 and event.knockback_percent == 100, "pulse at normal power")
				check.call(Peck.queue_encore([], event, data).is_empty(), "marker cannot repeat itself")
		state = step.pending
	check.call(beats == [22, 34, 46] and state.is_empty(), "three pulses and then silence")
	check.call(placed[1].left == 3 and placed[1].due == 22, "earlier marker snapshot remains intact")
	var crowd := placed
	for owner in range(1, 8):
		crowd = Peck.place_marker(crowd, owner, 6, Vector2i(owner, 0), 10, 12, pulses)
	var blocked := Peck.place_marker(crowd, 0, 7, Vector2i.ONE, 11, 12, pulses)
	check.call(blocked == crowd and blocked.size() == 9, "recast preserves existing warning and Encore")
	var destroyed := Peck.strike_marker(blocked, 0, 6, 22, true)
	check.call(Peck.advance(destroyed, 22).events.size() == 7, "independent marker owners")
	for depth in range(4, 8):
		var first := 23 - depth
		var expected := replay(placed, 10, first)
		var predicted := replay(placed, 10, -1)
		var fixed := predicted.slice(0, first - 10)
		fixed.append_array(replay(fixed.back().pending, first, first))
		check.call(fixed == expected and predicted.back().events.size() == 1 and fixed.back().events.is_empty()
				and fixed.back().warnings.size() == 1, "destroyed marker rollback depth %d" % depth)

static func test_enhancements(check: Callable, data: Dictionary) -> void:
	check.call(data.enhancements.cost_segments == 1, "Peck spends one segment per enhancement")
	var base := Peck.drum_beats(6, 4, false, data)
	var faster := Peck.drum_beats(6, 4, true, data)
	check.call(base.size() == 4 and faster.size() == 4 and faster[0] == base[0]
			and faster[3] < base[3], "Thunderous Applause accelerates the same sequence")
	check.call(Peck.recovery_height(320, false, data) == 320
			and Peck.recovery_height(320, true, data) == 400, "Flight adds 25 percent height")
	check.call(data.enhancements.military_precision_musicians == 2, "two ghost musicians")
	var first := Peck.marching_finish(0, 0b110, 0b1010, 0b1110)
	check.call(first.hits == 0b1110, "three overlapping finishers hit each of three rivals once")
	var second := Peck.marching_finish(first.damaged, 0b10000010, 0b1110, 0b10000000)
	check.call(second.hits == 0b10000000, "only the new rival takes a hit on a later frame")
	check.call(Peck.marching_finish(second.damaged, 254, 254, 254).hits == 0b01110000,
			"all seven rivals can be reached independently")
	check.call(Peck.marching_finish(0, 0, 0b10, 0).hits == 0b10, "new swing resets hit history")
	test_marker_balance(check, data)
	var normal := Peck.cast_metronome([], 0, 5, Vector2i.ZERO, 0, false, data)
	var enhanced := Peck.cast_metronome([], 0, 6, Vector2i.ONE, 0, true, data)
	check.call(enhanced.size() == 1 and enhanced[0].id == 6 and enhanced[0].left == 5
			and enhanced[0].interval < normal[0].interval, "one faster five-pulse marker")
	var interval := int(enhanced[0].interval)
	var end := 5 * interval
	var clean := replay(enhanced, 0, -1, 6, end)
	var count := 0
	for step in clean:
		count += step.events.size()
	check.call(count == 5 and clean.back().warnings.is_empty(), "Double Time stops at five")
	check.call(clean[interval].warnings[0].beats_left == 4, "silent count updates after first pulse")
	for depth in range(4, 8):
		var first_tick := end - depth + 1
		var expected := replay(enhanced, 0, first_tick, 6, end)
		var corrected := clean.slice(0, first_tick)
		corrected.append_array(replay(corrected.back().pending, first_tick, first_tick, 6, end))
		check.call(corrected == expected and corrected.back().events.is_empty()
				and corrected.back().warnings.is_empty(), "Double Time destruction at depth %d" % depth)

static func test_marker_balance(check: Callable, data: Dictionary) -> void:
	check.call(data.marker_cooldown_ticks == Engine.physics_ticks_per_second, "one-second shared cooldown")
	check.call(data.encore_finisher_damage * data.encore_damage_percent == 200, "Encore adds 2 percent")
	check.call(Peck.recovery_height(int(data.recovery_height_percent), true, data) == 375, "enhanced rise")
	for enhanced in [false, true]:
		var marker := Peck.cast_metronome([], 0, 1, Vector2i.ZERO, 0, enhanced, data)
		var run := replay(marker, 0, -1, 1, 90)
		var beats := []
		var total := 0
		for step in run:
			for event in step.events:
				beats.append(event.tick)
				total += event.base_damage
		check.call(beats == ([18, 36, 54, 72, 90] if enhanced else [30, 60, 90]), "pulse timings")
		check.call(total == (10 if enhanced else 9), "marker damage before scaling")
		check.call(Peck.cast_metronome(marker, 0, 2, Vector2i.ONE, 10, not enhanced, data) == marker,
				"switching versions cannot reset an active marker")
		check.call(Peck.strike_marker(marker, 0, 1, 10, false) == marker, "indirect contact leaves marker")
		var first := int(marker[0].due)
		var broken := Peck.strike_marker(marker, 0, 1, first, true)
		var silent := Peck.advance(broken, first)
		check.call(silent.events.is_empty() and silent.warnings.is_empty(), "direct hit beats simultaneous pulse")
		for ended in [first, 90]:
			var state: Array = broken if ended == first else run.back().pending
			check.call(not Peck.marker_ready(state, 0, ended + 59) and Peck.marker_ready(state, 1, ended),
					"cooldown is per player")
			check.call(Peck.cast_metronome(state, 0, 2, Vector2i.ONE, ended + 59, not enhanced, data) == state,
					"cannot bypass cooldown")
			var recast := Peck.cast_metronome(state, 0, 2, Vector2i.ONE, ended + 60, not enhanced, data)
			var active := Peck.advance(recast, ended + 60)
			check.call(active.warnings.size() == 1 and active.warnings[0].id == 2,
					"recast on exact cooldown boundary")
			check.call(Peck.strike_marker(active.pending, 0, 1, ended + 61, true) == active.pending,
					"late hit on old marker cannot cancel the new one")

static func test_missed_finishers(check: Callable, data: Dictionary) -> void:
	# No targets or collision result. Scheduling uses the finisher's location.
	var miss := {"kind": Peck.Kind.ORIGINAL, "owner": 0, "id": 10, "move_slot": 1,
			"finisher": true, "at": Vector2i(-50, 0), "tick": 1}
	var later := miss.duplicate()
	later.merge({"id": 11, "move_slot": 4, "tick": 18, "at": Vector2i(70, 0)}, true)
	var first := Peck.queue_encore([], miss, data)
	check.call(first.size() == 1 and first[0].due == 25, "miss schedules repeat without a hit")
	var pending := Peck.queue_encore(first, later, data)
	check.call(pending == first and pending[0].at == miss.at, "first warning survives competing finisher")
	for slot in range(1, 8):
		var rival := miss.duplicate()
		rival.owner = slot
		pending = Peck.queue_encore(pending, rival, data)
	var together := Peck.advance(pending, 25)
	check.call(together.events.size() == 8 and together.pending.is_empty(), "one independent Encore per Peck")
	later.tick = 26
	var follow := Peck.advance(Peck.queue_encore(together.pending, later, data), 50)
	check.call(follow.events.size() == 1 and follow.events[0].move_slot == 4
			and follow.events[0].damage_percent == 50 and follow.events[0].knockback_percent == 40,
			"missed Tap Dance can repeat once earlier warning clears")
	# Correct a predicted interruption into a completed whiff. Compare the
	# warning state after replay and then advance to the scheduled repeat.
	for depth in range(4, 8):
		var first_tick := 11 - depth
		miss.tick = first_tick
		var clean := replay_finisher([], data, miss, 1)
		var predicted := replay_finisher([], data, {}, 1)
		var fixed := predicted.slice(0, first_tick - 1)
		fixed.append_array(replay_finisher(fixed.back().pending, data, miss, first_tick))
		var final_tick := first_tick + int(data.encore_delay_ticks)
		var resolved := replay(fixed.back().pending, 11, -1, 6, final_tick)
		check.call(fixed == clean and predicted.back().warnings.is_empty()
				and fixed.back().warnings.size() == 1 and resolved.back().events.size() == 1,
				"corrected missed finisher emits one Encore at depth %d" % depth)

static func replay_finisher(initial: Array, data: Dictionary, attack: Dictionary, first: int) -> Array:
	var pending := initial
	var history := []
	for tick in range(first, 11):
		if tick == attack.get("tick", -1):
			pending = Peck.queue_encore(pending, attack, data)
		var step := Peck.advance(pending, tick)
		history.append(step)
		pending = step.pending
	return history

static func test_symphony(check: Callable, data: Dictionary) -> void:
	var origin := Vector2i(80, 10)
	var cues := Peck.start_symphony([], 0, 42, origin, 0, 8, int(data.symphony_waves))
	var initial := cues
	var order := []
	for tick in range(40):
		var step := Peck.advance(cues, tick)
		if tick == 24:
			check.call(step.warnings[0].kind == Peck.Kind.GONG and step.warnings[0].beats_left == 1,
					"separate visual warning for the final gong")
		for event in step.events:
			check.call(event.at == origin and Peck.queue_encore([], event, data).is_empty(),
					"orchestra stays in the marked area and triggers no Encore")
			order.append(event.kind)
		cues = step.pending
	check.call(order == [Peck.Kind.WAVE, Peck.Kind.WAVE, Peck.Kind.WAVE, Peck.Kind.GONG]
			and cues.is_empty(), "three waves and exactly one finishing gong")
	# A predicted marker and the orchestra share an owner. Remove only the
	# marker during rollback, retaining the third wave and final warning.
	var both := Peck.place_marker(initial, 0, 43, origin, 0, 8, 3)
	for depth in range(4, 8):
		var first := 25 - depth
		var expected := replay(both, 0, first, 43, 24)
		var predicted := replay(both, 0, -1, 43, 24)
		var fixed := predicted.slice(0, first)
		fixed.append_array(replay(fixed.back().pending, first, first, 43, 24))
		var followup := replay(fixed.back().pending, 25, -1, 43, 32)
		check.call(fixed == expected and fixed[24].events.size() == 1 and predicted[24].events.size() == 2
				and followup.back().events[0].kind == Peck.Kind.GONG, "orchestra survives marker correction %d" % depth)

static func replay(initial: Array, first: int, destroyed: int, marker_id: int = 6, last: int = 22) -> Array:
	var history := []
	var state := initial
	for tick in range(first, last + 1):
		if tick == destroyed:
			state = Peck.strike_marker(state, 0, marker_id, tick, true)
		var step := Peck.advance(state, tick)
		history.append(step)
		state = step.pending
	return history
