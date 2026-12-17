extends RefCounted

const PARTICIPANTS := 32
const SLOTS := 8
const PLACEMENT_POINTS := [10, 8, 6, 5, 4, 3, 2, 1]
const PALETTES := ["original", "red", "blue", "green", "yellow", "purple", "black", "white"]

# The session supplies the lineup order. Partition a single pass through it
# without assigning a controller to everyone waiting for a turn.
static func groups(order: Array, size: int = SLOTS) -> Array:
	if order.is_empty() or order.size() > PARTICIPANTS or size < 1 or size > SLOTS:
		return []
	var seen := {}
	for id in order:
		if seen.has(id):
			return []
		seen[id] = true
	var rounds := []
	var count := ceili(float(order.size()) / size)
	var base := floori(float(order.size()) / count)
	var extra := order.size() % count
	var first := 0
	for index in range(count):
		var end := first + base + (1 if index < extra else 0)
		rounds.append(order.slice(first, end))
		first = end
	return rounds

# In a team event, field is the number of teams. Award the result to each member.
# Playtest smaller fields by interpolating the original eight-place table.
static func points(place: int, field: int, finale: bool, double_finale: bool = true) -> int:
	if field < 2 or field > SLOTS or place < 1 or place > field:
		return 0
	var position := float((place - 1) * (SLOTS - 1)) / (field - 1)
	var low := floori(position)
	var high := ceili(position)
	var score := roundi(lerpf(PLACEMENT_POINTS[low], PLACEMENT_POINTS[high], position - low))
	return score * 2 if finale and double_finale else score

static func survival_wave(wave: int) -> Dictionary:
	assert(wave > 0)
	return {"boss": wave % 10 == 0, "upgrade_after_clear": wave % 5 == 0}

static func boss_lineup(challengers: int, human_boss: bool) -> Dictionary:
	var slots := challengers + int(human_boss)
	if challengers < 1 or slots > SLOTS:
		return {}
	return {"player_slots": slots, "combatants": challengers + 1}

# Give each requested value to its first claimant before allocating alternatives.
# This prevents a duplicate from taking a later player's unique choice.
static func reserve(used: Dictionary, requested: Variant) -> bool:
	if used.has(requested):
		return false
	used[requested] = true
	return true

static func appearances(picks: Array) -> Array:
	if picks.size() > SLOTS:
		return []
	var result := picks.duplicate(true)
	var colors := {}
	var markers := {}
	for pick in result:
		if not colors.has(pick.fighter):
			colors[pick.fighter] = {}
		if not reserve(colors[pick.fighter], pick.palette):
			pick.palette = null
		if not reserve(markers, pick.marker):
			pick.marker = null
	for pick in result:
		if pick.palette == null:
			for palette in PALETTES:
				if reserve(colors[pick.fighter], palette):
					pick.palette = palette
					break
		if pick.marker == null:
			for number in range(1, SLOTS + 1):
				if reserve(markers, number):
					pick.marker = number
					break
	return result

# Only available casual bot slots can accept a new participant.
static func can_join_bot(casual: bool, drop_in: bool, is_bot: bool, reserved_ms: int) -> bool:
	return casual and drop_in and is_bot and reserved_ms <= 0
