extends RefCounted

static func fighter_data(slug: String) -> Dictionary:
	var path := ProjectSettings.globalize_path("res://").path_join("../data/fighters/" + slug + ".json").simplify_path()
	return JSON.parse_string(FileAccess.get_file_as_string(path))
