extends RefCounted

const Parry = preload("res://simulation/parry.gd")

# Keep one snapshot per activation, even after photos change hands.
static func start(owner: int) -> Dictionary:
	var photos := []
	for i in range(3):
		photos.append({"destroyed": false, "count": 0, "owner": owner, "percent": 100})
	return {"photos": photos, "damaged": 0}

# Contact and team rules are resolved by the caller. Slot IDs run from 0 to 7.
static func contact(state: Dictionary, index: int, target: int, reflected: bool) -> Dictionary:
	var photo: Dictionary = state.photos[index]
	if photo.destroyed:
		return {"state": state}
	var photos: Array = state.photos.duplicate()
	var next := {"photos": photos, "damaged": state.damaged}
	if reflected:
		photos[index] = Parry.reflect(photo.count, target)
		return {"state": next}
	photos[index] = {"destroyed": true}
	var bit := 1 << target
	if (state.damaged & bit) != 0:
		return {"state": next}
	next.damaged |= bit
	return {"state": next, "hit": {"owner": photo.owner, "percent": photo.percent, "target": target}}
