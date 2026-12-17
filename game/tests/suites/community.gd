extends RefCounted

const Library = preload("res://profile/course_library.gd")
const Workshop = preload("res://profile/workshop.gd")

var check: Callable

static func run(assertion: Callable) -> void:
	var suite := new()
	suite.check = assertion
	suite.test_community()
	suite.test_workshop()
	suite.test_workshop_access()

func test_community() -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/courses/backstage-sprint.json").simplify_path()
	var course: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var listing := {"creator": "tester", "course": course, "minimum": 1, "maximum": 8}
	var solo := {"creator": "other", "minimum": 1, "maximum": 1}
	check.call(Library.available([solo, listing], 4) == [listing], "four players skip solo-only courses")
	check.call(Library.supports(listing, 8) and not Library.supports(listing, 9), "course player limit")
	var saved := {}
	Library.download(saved, listing)
	course.revision = 2
	course.seed = 999
	Library.download(saved, listing)
	var offline: Dictionary = JSON.parse_string(JSON.stringify(saved))
	var old := Library.offline_course(offline, course.id, 1, 4)
	check.call(old.seed == 241 and Library.offline_course(offline, course.id, 2, 4).seed == 999, "offline revisions")
	old.route.clear()
	check.call(Library.offline_course(offline, course.id, 1, 4).route.size() == 3, "play copy preserves download")
	check.call(Library.offline_course(offline, course.id, 3, 4).is_empty(), "missing revision stays unavailable")
	var votes := {}
	check.call(Library.summary(votes, "quality").average == null, "no votes shown as unrated")
	check.call(not offline[course.id]["1"].has("creator"), "download omits creator account")
	check.call(not Library.rate(votes, "tester", "tester", true, "quality", 5), "reject self rating")
	check.call(not Library.rate(votes, "tester", "p1", false, "quality", 4), "require play")
	check.call(not Library.rate(votes, "tester", "p1", true, "quality", 6), "reject out of range")
	Library.rate(votes, "tester", "p1", true, "quality", 2)
	Library.rate(votes, "tester", "p1", true, "difficulty", 5)
	Library.rate(votes, "tester", "p1", true, "quality", 5)
	Library.rate(votes, "tester", "p2", true, "quality", 4)
	check.call(Library.summary(votes, "quality") == {"count": 2, "average": 4.5}, "one editable rating per player")
	check.call(Library.summary(votes, "difficulty") == {"count": 1, "average": 5.0}, "difficulty stays separate")

func test_workshop() -> void:
	var stats := {"plays": 32, "followers": 4, "completion_percent": 75, "average_quality": 4.5,
			"private_account": "hidden", "age": 99, "location": "hidden", "follower_ids": [1, 2]}
	var allowed := Workshop.Access.ALLOWED
	for creator in Workshop.Access.values():
		for viewer in Workshop.Access.values():
			var card := Workshop.public_profile(creator, viewer, true, 0, 0, stats)
			if creator == allowed and viewer == allowed:
				check.call(card == {"alias": "TurboTurnip", "plays": 32, "followers": 4,
						"completion_percent": 75, "average_quality": 4.5}, "public fields only")
			else:
				check.call(card.is_empty(), "restricted or unknown creator or viewer")
	check.call(Workshop.public_profile(allowed, allowed, false, 0, 0, stats).is_empty(), "private by choice")
	check.call(not Workshop.public_profile(allowed, allowed, true, 0, 0, {"followers": ["id"]}).has("followers"),
			"no follower list in count field")
	for level in Workshop.Remix.values():
		check.call(Workshop.can_remix(level, false) == (level != Workshop.Remix.PLAY_ONLY), "local remix permission")
		check.call(Workshop.can_remix(level, true) == (level == Workshop.Remix.PUBLIC), "republication permission")
	var checks_needed := {"spawns": true, "checkpoints": true, "finish": true, "no_permanent_traps": true,
			"completion_run": true, "player_counts": true, "performance": true, "object_limit": true}
	check.call(Workshop.ready_to_publish(checks_needed), "all publication checks passed")
	for key in checks_needed:
		var partial := checks_needed.duplicate()
		partial.erase(key)
		check.call(not Workshop.ready_to_publish(partial), "missing check " + key)
		partial[key] = false
		check.call(not Workshop.ready_to_publish(partial), "failed check " + key)

func test_workshop_access() -> void:
	var teen := Workshop.AgeGroup.TEEN
	var adult := Workshop.AgeGroup.ADULT
	var child := Workshop.AgeGroup.CHILD
	check.call(Workshop.public_alias(1, 1) == "DiscoBadger" and Workshop.public_alias(-1, 0).is_empty(), "approved words")
	check.call(Workshop.profile_access(teen, true) == Workshop.Access.ALLOWED, "eligible teen")
	check.call(Workshop.profile_access(child, true) == Workshop.Access.RESTRICTED, "child profile hidden")
	check.call(Workshop.profile_access(adult, false) == Workshop.Access.RESTRICTED, "privacy setting wins")
	for channel in [Workshop.Channel.TEXT, Workshop.Channel.VOICE]:
		check.call(Workshop.can_communicate(teen, adult, channel, true, true), "eligible pair")
		check.call(not Workshop.can_communicate(teen, adult, channel, true, false), "recipient blocked")
		check.call(not Workshop.can_communicate(teen, adult, channel, false, true), "sender blocked")
		for group in [child, Workshop.AgeGroup.UNKNOWN]:
			check.call(not Workshop.can_communicate(group, adult, channel, true, true), "no free chat out")
			check.call(not Workshop.can_communicate(adult, group, channel, true, true), "no free chat in")
	check.call(Workshop.can_communicate(child, teen, Workshop.Channel.PRESET, true, true), "permitted wheel")
	check.call(not Workshop.can_communicate(child, teen, Workshop.Channel.PRESET, false, true), "blocked wheel")
