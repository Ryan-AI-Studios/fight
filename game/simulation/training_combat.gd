extends RefCounted
## Gather all contacts before changing anyone's action. Integer coordinates.
const Board = preload("res://simulation/springboard.gd")

static func boxes(f: Dictionary, kit: Dictionary) -> Dictionary:
	var wide := 40 if kit.id == "ruckus" else 57
	var tall := 130 if kit.id == "ruckus" else 180
	var shape := {"hurt": Rect2(f.x - wide, f.y, 2 * wide, tall), "hit": Rect2()}
	if not kit.has(f.action) or f.targets == -1:
		return shape
	var move: Array = kit[f.action]
	if f.frame < move[1] or f.frame >= move[1] + move[2]:
		return shape
	var reach := int(move[4])
	var x := int(f.x) if f.facing > 0 else int(f.x) - reach
	if f.action == "special" and kit.id == "granite-gus":
		shape.hit = Rect2(f.x - reach, f.y, 2 * reach, 50)
	elif f.action == "recover":
		shape.hit = Rect2(f.x - reach, f.y + 50, 2 * reach, tall)
	else:
		shape.hit = Rect2(x, f.y + 28, reach, 85)
	return shape

static func side(f: Dictionary, prop: Dictionary) -> int:
	if not f.grounded or f.y != 0 or absi(f.x) > prop.half_width or absi(f.x) <= prop.center_half_width:
		return 0
	return signi(f.x)

static func _board(state: Dictionary, rules: Dictionary, landings: Array, events: Array) -> int:
	var board: Dictionary = state.board
	var prop: Dictionary = rules.arena.springboard
	if board.reset > 0:
		board.reset -= 1
		if board.reset == 0:
			events.append({"tick": state.tick, "kind": "ready"})
		return -1
	var slam := -1
	var shove := -1
	for f in state.fighters:
		if not f.stocks or not f.grounded or f.y != 0 or f.action != "special":
			continue
		var kit: Dictionary = rules.fighters[f.kit]
		if f.frame != kit.special[1]:
			continue
		if kit.id == "granite-gus" and absi(f.x) <= prop.half_width:
			slam = f.slot if slam < 0 else slam
			f.targets = -1
		elif kit.id == "ruckus" and absi(f.x) <= kit.special[4] + prop.center_half_width and f.x * f.facing <= prop.center_half_width:
			shove = f.slot if shove < 0 else shove
			f.targets = -1
	var result := Board.resolve(board.arrow, landings, shove >= 0, slam >= 0)
	if result.arrow != board.arrow:
		board.reversed_by = shove
		board.arrow = result.arrow
		events.append({"tick": state.tick, "kind": "flip", "slot": shove})
	if slam >= 0:
		board.reset = int(prop.reset_ticks)
		events.append({"tick": state.tick, "kind": "slam", "slot": slam})
	return slam

static func _strike(f: Dictionary, hit: Dictionary, tick: int, events: Array) -> void:
	f.damage = mini(999, f.damage + hit.damage)
	# An unassisted prop hit neither steals credit nor extends the deadline.
	if hit.source >= 0 and hit.source != f.slot:
		f.last_hit = hit.source
		f.credit_until = tick + 300
	var force := 10 + int(hit.damage) + floori(f.damage / 5.0)
	if hit.board:
		force += 22
	f.vx = hit.direction * (6 if hit.up else force)
	f.vy = mini(55, force + 4) if hit.up else mini(27, 8 + int(hit.damage))
	f.action = "hit"
	f.frame = 1
	f.until = mini(42, 7 + int(hit.damage) + floori(f.damage / 8.0))
	f.grounded = false
	events.append({"tick": tick, "kind": "impact", "target": f.slot, "source": hit.source, "board": hit.board})

static func resolve(state: Dictionary, rules: Dictionary, landings: Array, events: Array) -> void:
	var slam := _board(state, rules, landings, events)
	var fighters: Array = state.fighters
	var hits := {}
	var shapes := []
	for f in fighters:
		shapes.append(boxes(f, rules.fighters[f.kit]))
		if slam < 0 or not f.stocks or f.guard or side(f, rules.arena.springboard) != state.board.arrow:
			continue
		var source := int(state.board.reversed_by) if f.slot == slam else slam
		hits[f.slot] = {"source": source, "board": true, "direction": state.board.arrow,
			"damage": int(rules.fighters[fighters[slam].kit].special[0]), "up": false}
	if slam >= 0:
		state.board.reversed_by = -1
	for attacker in fighters:
		var hit: Rect2 = shapes[attacker.slot].hit
		if not attacker.stocks or not hit.has_area():
			continue
		var kit: Dictionary = rules.fighters[attacker.kit]
		var ground_slam: bool = attacker.action == "special" and kit.id == "granite-gus"
		for target in fighters:
			if not target.stocks or target.guard or target.slot == attacker.slot:
				continue
			if ground_slam and (not target.grounded or target.y != attacker.y):
				continue
			if attacker.targets & (1 << target.slot) or not hit.intersects(shapes[target.slot].hurt):
				continue
			attacker.targets |= 1 << target.slot
			# Board has priority, then first direct contact in stable slot order.
			if not hits.has(target.slot):
				hits[target.slot] = {"source": attacker.slot, "board": false, "direction": attacker.facing,
					"damage": int(kit[attacker.action][0]), "up": ground_slam or attacker.action == "recover"}
	for f in fighters:
		if hits.has(f.slot):
			_strike(f, hits[f.slot], state.tick, events)
