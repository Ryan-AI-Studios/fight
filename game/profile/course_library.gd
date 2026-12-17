extends RefCounted

# Local prototype. A listing contains a validated course, creator, and group limits.
# Use a new listing for each revision so recorded times keep the right layout.
static func supports(listing: Dictionary, players: int) -> bool:
	return players >= 1 and players <= 8 and players >= listing.minimum and players <= listing.maximum

static func available(listings: Array, players: int) -> Array:
	return listings.filter(func(entry): return supports(entry, players))

static func download(library: Dictionary, listing: Dictionary) -> void:
	var course: Dictionary = listing.course
	if not library.has(course.id):
		library[course.id] = {}
	var revisions: Dictionary = library[course.id]
	# JSON numbers may load as floats. Use the same integer key for 1 and 1.0.
	var revision := str(int(course.revision))
	if not revisions.has(revision):
		# Store the validated course payload and player limits without the
		# listing's creator record, account ID or private rating history.
		revisions[revision] = {"course": course.duplicate(true), "minimum": listing.minimum,
				"maximum": listing.maximum}

static func offline_course(library: Dictionary, id: String, revision: int, players: int) -> Dictionary:
	var listing: Dictionary = library.get(id, {}).get(str(revision), {})
	if listing.is_empty() or not supports(listing, players):
		return {}
	return listing.course.duplicate(true)

# The service supplies the owner and attempt status for this course's vote ledger.
static func rate(votes: Dictionary, creator: String, player: String, played: bool, category: String, value: int) -> bool:
	if creator.is_empty() or creator == player or player.is_empty() or not played:
		return false
	if category not in ["quality", "difficulty"] or value < 1 or value > 5:
		return false
	if not votes.has(player):
		votes[player] = {}
	votes[player][category] = value
	return true

static func summary(votes: Dictionary, category: String) -> Dictionary:
	var count := 0
	var total := 0
	for vote in votes.values():
		if vote.has(category):
			total += vote[category]
			count += 1
	return {"count": count, "average": float(total) / count if count else null}
