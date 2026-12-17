extends RefCounted

const Party = preload("res://profile/couch_party.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_party()
	suite.test_playlist()

func test_party() -> void:
	var order := range(32)
	var groups := Party.groups(order)
	check.call(groups.size() == 4, "32 people in four groups")
	var played := []
	for group in groups:
		check.call(group.size() == 8, "at most eight active fighters")
		played.append_array(group)
	check.call(played == order, "every participant included exactly once")
	check.call(Party.groups(range(9)) == [range(5), range(5, 9)], "nine split five and four")
	check.call(Party.groups(range(12)) == [range(6), range(6, 12)], "twelve split six and six")
	check.call(Party.groups(range(17)) == [range(6), range(6, 12), range(12, 17)], "seventeen split six six five")
	check.call(Party.groups([]).is_empty(), "empty registration")
	for count in range(2, 33):
		var rotation := Party.groups(range(count))
		var combined := []
		var sizes := []
		for group in rotation:
			combined.append_array(group)
			sizes.append(group.size())
		check.call(combined == range(count) and sizes.min() >= 2 and sizes.max() <= 8
				and sizes.max() - sizes.min() <= 1, "balanced rotation for %d" % count)
	check.call(Party.groups(range(33)).is_empty(), "registration limit")
	check.call(Party.groups(order, 9).is_empty(), "no ninth fighter")
	check.call(Party.groups([0, 1, 0]).is_empty(), "no duplicate participant")
	var preset := {"fighter": "ruckus", "palette": "blue", "marker": 1, "cosmetics": {"taunt": "wave"}}
	var picks := []
	for i in range(8):
		picks.append(preset)
	var saved := picks.duplicate(true)
	var choices := Party.appearances(picks)
	var palettes := {}
	var markers := {}
	for choice in choices:
		palettes[choice.palette] = true
		markers[choice.marker] = true
	check.call(choices.size() == 8 and palettes.size() == 8 and markers.size() == 8, "eight Ruckus picks")
	check.call(Party.appearances(picks) == choices, "same order gives same appearances")
	choices[0].cosmetics.taunt = "bow"
	check.call(picks == saved, "temporary changes leave presets intact")
	picks[7] = {"fighter": "ruckus", "palette": "original", "marker": 2}
	var revised := Party.appearances(picks)
	check.call(revised[7] == picks[7], "later unique preferences preserved")
	picks[7].fighter = "max"
	picks[7].palette = "blue"
	check.call(Party.appearances(picks)[7].palette == "blue", "different fighters may share a palette")
	check.call(Party.can_join_bot(true, true, true, 0), "available casual bot")
	check.call(not Party.can_join_bot(true, true, true, 1), "reserved until return window expires")
	check.call(not Party.can_join_bot(false, true, true, 0), "no ranked drop-in")
	check.call(not Party.can_join_bot(true, false, true, 0), "host disabled drop-in")
	check.call(not Party.can_join_bot(true, true, false, 0), "no displacing a human")

func test_playlist() -> void:
	var tables := {2: [10, 1], 4: [10, 6, 3, 1], 5: [10, 7, 5, 3, 1], 8: [10, 8, 6, 5, 4, 3, 2, 1]}
	for field in range(2, 9):
		var scores := []
		for place in range(1, field + 1):
			var score := Party.points(place, field, false)
			scores.append(score)
			check.call(Party.points(place, field, true) == score * 2
					and Party.points(place, field, true, false) == score, "finale for %d of %d" % [place, field])
		if tables.has(field):
			check.call(scores == tables[field], "placement table for %d" % field)
	check.call(Party.points(0, 8, false) == 0 and Party.points(9, 8, false) == 0, "invalid placements")
	check.call(Party.survival_wave(5) == {"boss": false, "upgrade_after_clear": true}, "first upgrade")
	check.call(Party.survival_wave(10) == {"boss": true, "upgrade_after_clear": true}, "boss and upgrade")
	check.call(Party.survival_wave(11) == {"boss": false, "upgrade_after_clear": false}, "ordinary wave")
	check.call(Party.boss_lineup(7, true) == {"player_slots": 8, "combatants": 8}, "human boss")
	check.call(Party.boss_lineup(8, false) == {"player_slots": 8, "combatants": 9}, "separate AI boss")
	check.call(Party.boss_lineup(8, true).is_empty(), "no ninth controller")
