extends SceneTree

const PeckTests = preload("res://tests/peck.gd")
const SqueezingtonTests = preload("res://tests/squeezington.gd")
const FenderTests = preload("res://tests/fender.gd")
const ZipTests = preload("res://tests/zip.gd")
const SlushTests = preload("res://tests/slush.gd")
const DustyTests = preload("res://tests/dusty.gd")
const SwoopTests = preload("res://tests/swoop.gd")
const LumiTests = preload("res://tests/lumi.gd")
const BigTopTests = preload("res://tests/big_top.gd")
const DJClawsTests = preload("res://tests/dj_claws.gd")
const StringsTests = preload("res://tests/madame_strings.gd")
const ShatterTests = preload("res://tests/madame_shatter.gd")
const RibbitTests = preload("res://tests/professor_ribbit.gd")
const Fixtures = preload("res://tests/suites/fixtures.gd")

var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _initialize() -> void:
	preload("res://tests/suites/springboard.gd").run(check)
	preload("res://tests/suites/spotlight.gd").run(check)
	preload("res://tests/suites/boingo.gd").run(check)
	PeckTests.run(check)
	SqueezingtonTests.run(check)
	FenderTests.run(check)
	ZipTests.run(check)
	SlushTests.run(check)
	DustyTests.run(check)
	SwoopTests.run(check)
	LumiTests.run(check)
	BigTopTests.run(check)
	DJClawsTests.run(check)
	StringsTests.run(check, Fixtures.fighter_data("madame-strings"))
	ShatterTests.run(check, Fixtures.fighter_data("madame-shatter"))
	RibbitTests.run(check, Fixtures.fighter_data("professor-ribbit"))
	preload("res://tests/suites/limited_edition.gd").run(check)
	preload("res://tests/suites/match_rules.gd").run(check)
	preload("res://tests/suites/defense.gd").run(check)
	preload("res://tests/suites/parry.gd").run(check)
	preload("res://tests/suites/last_laugh.gd").run(check)
	preload("res://tests/suites/ranked.gd").run(check)
	preload("res://tests/suites/profiles.gd").run(check)
	preload("res://tests/suites/party.gd").run(check)
	preload("res://tests/suites/course.gd").run(check)
	preload("res://tests/suites/community.gd").run(check)
	preload("res://tests/suites/records.gd").run(check)
	preload("res://tests/match_session.gd").run(check)
	print("Simulation checks: ", checks, ", failures: ", failures)
	quit(1 if failures else 0)
