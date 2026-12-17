extends RefCounted

const ACCOUNT_CAP := 999
const PRESETS_PER_FIGHTER := 5

static func guest(display_name: String) -> Dictionary:
	return {"name": display_name, "temporary": true, "level": 1, "mastery": {},
			"controls": {}, "accessibility": {}, "achievements": [], "cosmetics": {},
			"stats": {}, "presets": {}}

# Profiles are keyed by a stable ID independent of the controller or display name.
# The session can release its guest only after the caller saves the new record.
static func promote(saved: Dictionary, session: Dictionary, id: String) -> bool:
	if id.strip_edges().is_empty() or saved.has(id) or not session.get("temporary", false):
		return false
	var profile := session.duplicate(true)
	profile.temporary = false
	saved[id] = profile
	return true

# String keys survive a JSON save and reload without changing the slot lookup.
static func set_preset(profile: Dictionary, fighter: String, number: int, choices: Dictionary) -> bool:
	if number < 1 or number > PRESETS_PER_FIGHTER or fighter.is_empty():
		return false
	if not profile.presets.has(fighter):
		profile.presets[fighter] = {}
	profile.presets[fighter][str(number)] = choices.duplicate(true)
	return true

static func advance_account(previous: int, reached: int) -> Dictionary:
	var level := clampi(reached, previous, ACCOUNT_CAP)
	var milestones := []
	var recognition := []
	for current in range(previous + 1, level + 1):
		if current % 10 == 0:
			milestones.append(current)
		if current % 100 == 0:
			recognition.append(current)
	return {"level": level, "milestones": milestones, "recognition": recognition}
