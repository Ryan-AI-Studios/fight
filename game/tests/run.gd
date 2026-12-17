extends SceneTree

const SUITES = [
	preload("res://tests/suites/springboard.gd"),
	preload("res://tests/suites/spotlight.gd"),
	preload("res://tests/suites/boingo.gd"),
	preload("res://tests/peck.gd"),
	preload("res://tests/squeezington.gd"),
	preload("res://tests/fender.gd"),
	preload("res://tests/zip.gd"),
	preload("res://tests/slush.gd"),
	preload("res://tests/dusty.gd"),
	preload("res://tests/swoop.gd"),
	preload("res://tests/lumi.gd"),
	preload("res://tests/big_top.gd"),
	preload("res://tests/dj_claws.gd"),
	preload("res://tests/madame_strings.gd"),
	preload("res://tests/madame_shatter.gd"),
	preload("res://tests/professor_ribbit.gd"),
	preload("res://tests/suites/limited_edition.gd"),
	preload("res://tests/suites/match_rules.gd"),
	preload("res://tests/suites/defense.gd"),
	preload("res://tests/suites/parry.gd"),
	preload("res://tests/suites/last_laugh.gd"),
	preload("res://tests/suites/ranked.gd"),
	preload("res://tests/suites/profiles.gd"),
	preload("res://tests/suites/party.gd"),
	preload("res://tests/suites/course.gd"),
	preload("res://tests/suites/community.gd"),
	preload("res://tests/suites/records.gd"),
	preload("res://tests/match_session.gd"),
]
const Fixtures = preload("res://tests/suites/fixtures.gd")

var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _registry_error(label: String) -> void:
	failures += 1
	printerr("FAIL suite registry: ", label)

func _validate_registry() -> bool:
	var registered := {}
	var names := {}
	for suite in SUITES:
		var path: String = suite.resource_path
		var name := path.get_file().get_basename()
		if registered.has(path) or names.has(name):
			_registry_error("duplicate " + path)
		registered[path] = true
		names[name] = true
	# Inspect test source only; never load arbitrary scripts to discover suites.
	# Fighter helpers and standalone scene/benchmark runners have no static run.
	var entry_point := RegEx.new()
	entry_point.compile("(?m)^static func run\\(")
	for directory in ["res://tests", "res://tests/suites"]:
		for filename in DirAccess.get_files_at(directory):
			if not filename.ends_with(".gd"):
				continue
			var path: String = directory.path_join(filename)
			if entry_point.search(FileAccess.get_file_as_string(path)) != null and not registered.has(path):
				_registry_error("unregistered " + path)
	return failures == 0

func _initialize() -> void:
	if _validate_registry():
		for suite in SUITES:
			var name: String = suite.resource_path.get_file().get_basename()
			var arguments: Array = [check]
			if name in ["madame_strings", "madame_shatter", "professor_ribbit"]:
				arguments.append(Fixtures.fighter_data(name.replace("_", "-")))
			var before := checks
			var started := Time.get_ticks_usec()
			suite.callv("run", arguments)
			var elapsed := Time.get_ticks_usec() - started
			var count := checks - before
			if count <= 0:
				_registry_error("empty " + name)
			else:
				print("Suite ", name, " checks=", count, " usec=", elapsed)
	print("Simulation checks: ", checks, ", failures: ", failures)
	quit(1 if failures else 0)
