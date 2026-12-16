extends RefCounted

# One ready board, one simulation tick. Right is +1 and left is -1.
# Aggregate the landings first so player slot order cannot decide a tie.
static func resolve(arrow: int, landings: Array, shove: bool, slam: bool) -> Dictionary:
	if slam:
		return {"arrow": arrow, "launch": arrow}
	if shove:
		arrow = -arrow
	else:
		var balance := 0
		for side in landings:
			balance += int(side)
		if balance != 0:
			arrow = -signi(balance)
	return {"arrow": arrow, "launch": 0}
