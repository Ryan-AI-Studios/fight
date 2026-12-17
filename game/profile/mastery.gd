extends RefCounted

const MAX_LEVEL := 50
const MILESTONES := {
	5: "profile_icon",
	10: "alternate_palette",
	15: "victory_pose",
	20: "fighter_title",
	25: "taunt",
	30: "profile_banner",
	35: "entrance",
	40: "cosmetic_effect",
	45: "prestige_badge",
	50: "mastery_costume",
}

# Apply a confirmed level, independent of the eventual XP curve. An older
# save or a repeated result cannot remove levels or pay out the same tier twice.
static func advance(levels: Dictionary, fighter: String, reached: int) -> Dictionary:
	var old: int = levels.get(fighter, 0)
	var level := clampi(reached, old, MAX_LEVEL)
	var updated := levels.duplicate()
	updated[fighter] = level
	var rewards := []
	for milestone in MILESTONES:
		if old < milestone and milestone <= level:
			rewards.append({"fighter": fighter, "level": milestone, "reward": MILESTONES[milestone]})
	return {"levels": updated, "rewards": rewards}
