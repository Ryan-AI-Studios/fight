extends RefCounted

# Prototype policy. The platform adapter supplies permissions, never a birth date.
enum Access { UNKNOWN, RESTRICTED, ALLOWED }
enum Remix { PLAY_ONLY, PRIVATE, PUBLIC }
enum AgeGroup { UNKNOWN, CHILD, TEEN, ADULT }
enum Channel { PRESET, TEXT, VOICE }
const PREFIXES := ["Turbo", "Disco", "Captain", "Suspicious"]
const NOUNS := ["Turnip", "Badger", "Confetti", "Penguin"]

static func public_alias(prefix: int, noun: int) -> String:
	if prefix < 0 or prefix >= PREFIXES.size() or noun < 0 or noun >= NOUNS.size():
		return ""
	return PREFIXES[prefix] + NOUNS[noun]

# Provisional regional threshold. The adapter checks the requested feature,
# including family controls, independently from the age classification.
static func profile_access(group: AgeGroup, permitted: bool) -> Access:
	if group == AgeGroup.UNKNOWN:
		return Access.UNKNOWN
	if permitted and group in [AgeGroup.TEEN, AgeGroup.ADULT]:
		return Access.ALLOWED
	return Access.RESTRICTED

# Resolve each channel for this pair. Both permissions include mute status.
static func can_communicate(sender: AgeGroup, recipient: AgeGroup, channel: Channel,
		sender_permitted: bool, recipient_permitted: bool) -> bool:
	if not sender_permitted or not recipient_permitted:
		return false
	if channel == Channel.PRESET:
		return true
	return channel in [Channel.TEXT, Channel.VOICE] and profile_access(sender, true) == Access.ALLOWED \
			and profile_access(recipient, true) == Access.ALLOWED

# Public tags are generated separately from account IDs and personal display names.
# The caller supplies aggregate statistics for published courses only.
static func public_profile(creator: Access, viewer: Access, opted_in: bool,
		prefix: int, noun: int, statistics: Dictionary) -> Dictionary:
	var name := public_alias(prefix, noun)
	if creator != Access.ALLOWED or viewer != Access.ALLOWED or not opted_in or name.is_empty():
		return {}
	var card := {"alias": name}
	for key in ["plays", "followers", "average_quality", "completion_percent"]:
		var value = statistics.get(key)
		if value is int or value is float:
			card[key] = value
	return card

static func can_remix(permission: Remix, publish: bool) -> bool:
	return permission == Remix.PUBLIC or (permission == Remix.PRIVATE and not publish)

# Accept only explicit passes from the separate course checks.
static func ready_to_publish(checks: Dictionary) -> bool:
	for key in ["spawns", "checkpoints", "finish", "no_permanent_traps",
			"completion_run", "player_counts", "performance", "object_limit"]:
		var passed = checks.get(key)
		if not (passed is bool and passed):
			return false
	return true
