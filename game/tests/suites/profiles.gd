extends RefCounted

const Board = preload("res://simulation/springboard.gd")
const Mastery = preload("res://profile/mastery.gd")
const Replay = preload("res://profile/replay.gd")
const Profile = preload("res://profile/local_profile.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_mastery()
	suite.test_takeover()
	suite.test_profiles()

func test_mastery() -> void:
	var initial := {"ruckus": 4, "max": 49}
	var earned := Mastery.advance(initial, "ruckus", 15)
	check.call(earned.rewards.size() == 3, "cross three mastery milestones")
	check.call(earned.rewards[0].reward == "profile_icon" and earned.rewards[2].reward == "victory_pose",
			"mastery milestone order")
	check.call(initial.ruckus == 4 and earned.levels.max == 49, "independent fighter records")
	var restored: Dictionary = JSON.parse_string(JSON.stringify(earned.levels))
	check.call(Mastery.advance(restored, "ruckus", 15).rewards.is_empty(), "no duplicate reward after reload")
	var older := Mastery.advance(restored, "ruckus", 5)
	check.call(older.levels.ruckus == 15 and older.rewards.is_empty(), "old level cannot undo progress")
	var final_tier := Mastery.advance(restored, "max", 51)
	check.call(final_tier.levels.max == 50 and final_tier.rewards.size() == 1, "level cap")
	check.call(final_tier.rewards[0].reward == "mastery_costume", "Max mastery costume")
	check.call(Mastery.advance({}, "gus", 50).rewards.size() == 10, "ten milestones")

func test_takeover() -> void:
	var recording := {"simulation": 1, "version": "test-1", "revision": 7, "patch": "test-A",
			"rules": {"shove_delay": 7}, "inputs": []}
	for tick in range(1, 31):
		recording.inputs.append([tick == 23, tick == 30])
	var original := recording.duplicate(true)
	check.call(Replay.unavailable_reason(recording, [1], [7, 8]).is_empty(), "old patch data available")
	check.call(Replay.unavailable_reason(recording, [2], [7]).contains("test-1"), "missing simulation explained")
	check.call(Replay.unavailable_reason(recording, [1], [8]).contains("test-A"), "missing data explained")
	var practice := []
	for tick in range(1, 31):
		var row: Array = recording.inputs[tick - 1]
		if tick >= 22:
			row = Replay.takeover_inputs(row, {0: tick == 22})
		practice.append(row)
	check.call(practice[29][1] and not practice[22][0], "preserve slam and replace original shove")
	check.call(board_finish(recording.inputs, recording.rules.shove_delay) == 1, "original tie favors Gus")
	check.call(board_finish(practice, recording.rules.shove_delay) == -1, "earlier shove reverses board")
	check.call(recording == original, "takeover and compatibility checks preserve the recording")
	var recorded := [{"jump": false}, {"jump": false}, {"jump": true}]
	var overrides := {0: {"jump": true}, 1: {"jump": true}}
	var local := Replay.takeover_inputs(recorded, overrides)
	check.call(local[0].jump and local[1].jump and local[2].jump, "two takeover players and one recorded rival")
	local[1].jump = false
	local[2].jump = false
	check.call(overrides[1].jump and recorded[2].jump, "practice edits leave input sources intact")

func test_profiles() -> void:
	var saved := {}
	for i in range(8):
		check.call(Profile.promote(saved, Profile.guest("Player"), str(i)), "local profile %d" % i)
	var host: Dictionary = saved["0"]
	Profile.set_preset(host, "ruckus", 1, {"palette": "red"})
	var guest := Profile.guest("Player")
	guest.mastery.ruckus = 15
	guest.controls.jump = "Y"
	guest.accessibility.reduced_flash = true
	guest.achievements.append("upstaged")
	guest.stats.wins = 4
	guest.cosmetics.title = "Rigger"
	for slot in range(1, 6):
		check.call(Profile.set_preset(guest, "ruckus", slot, {"palette": "blue"}), "preset %d" % slot)
	check.call(not Profile.set_preset(guest, "ruckus", 6, {}), "sixth preset blocked")
	Profile.set_preset(guest, "max", 1, {"palette": "gold"})
	check.call(not Profile.promote(saved, guest, "0"), "guest cannot overwrite host")
	check.call(Profile.promote(saved, guest, "new") and saved.size() == 9, "save guest alongside eight profiles")
	var expected := guest.duplicate(true)
	expected.temporary = false
	guest.mastery.ruckus = 20
	guest.presets.ruckus["1"].palette = "green"
	check.call(saved.new == expected, "promotion preserves session independently")
	var restored: Dictionary = JSON.parse_string(JSON.stringify(saved))
	check.call(restored["0"].presets.ruckus["1"].palette == "red", "host preset unchanged")
	check.call(restored.new.presets.ruckus["1"].palette == "blue" and restored.new.presets.max["1"].palette == "gold",
			"preset number scoped to profile and fighter")
	check.call(restored.new.controls.jump == "Y" and restored.new.accessibility.reduced_flash, "guest settings restored")
	var level := Profile.advance_account(89, 101)
	check.call(level.milestones == [90, 100] and level.recognition == [100], "ten and hundred milestones")
	check.call(Profile.advance_account(101, 99).milestones.is_empty(), "no duplicate milestone on older save")
	check.call(Profile.advance_account(989, 1001).level == 999, "account level cap")

func board_finish(inputs: Array, delay: int) -> int:
	var arrow := 1
	for i in range(inputs.size()):
		var shove: bool = i >= delay and inputs[i - delay][0]
		var state := Board.resolve(arrow, [], shove, inputs[i][1])
		if state.launch != 0:
			return state.launch
		arrow = state.arrow
	return 0
