extends RefCounted
const LEFT := 1
const RIGHT := 2
const JUMP := 4
const JAB := 8
const SPECIAL := 16
const RECOVER := 32

static func spawn(slot: int, rules: Dictionary, stocks: int) -> Dictionary:
	var x := int(rules.arena.spawn_x[slot])
	var kit: int = slot % rules.fighters.size()
	return {
		"slot": slot, "kit": kit, "stocks": stocks, "damage": 0, "last_hit": -1,
		"x": x, "y": 0, "vx": 0, "vy": 0, "facing": -1 if x > 0 else 1, "grounded": true,
		"jumps": int(rules.fighters[kit].air_jumps), "recovered": false,
		"action": "idle", "frame": 0, "until": 0, "targets": 0, "guard": 0
	}

static func _start(f: Dictionary, action: String, move: Array) -> void:
	f.action = action
	f.frame = 1
	f.until = int(move[1]) + int(move[2]) + int(move[3]) - 1
	f.targets = 0
	f.guard = 0

static func _control(f: Dictionary, kit: Dictionary, mask: int, axis: int) -> void:
	if axis:
		f.facing = axis
	if mask & RECOVER and not f.recovered:
		_start(f, "recover", kit.recover)
		f.recovered = true
		f.grounded = false
		f.vy = 40
		return
	if mask & JUMP and (f.grounded or f.jumps > 0):
		if not f.grounded:
			f.jumps -= 1
		f.vy = int(kit.jump)
		f.grounded = false
	if mask & SPECIAL and f.grounded:
		_start(f, "special", kit.special)
	elif mask & JAB:
		_start(f, "jab", kit.jab)

# Return true on a fresh deck landing only. Pads are one-way surfaces.
static func move(f: Dictionary, kit: Dictionary, arena: Dictionary, mask: int) -> bool:
	var axis := int(bool(mask & RIGHT)) - int(bool(mask & LEFT))
	f.guard = maxi(0, f.guard - 1)
	f.frame += 1
	if f.action != "idle" and f.frame > f.until:
		f.action = "idle"
		f.frame = 1
	if f.action == "idle":
		_control(f, kit, mask, axis)
	match f.action:
		"hit":
			f.vx -= signi(f.vx)
		"special":
			f.vx = f.facing * 7 if kit.id == "ruckus" and f.frame <= 7 else 0
		"recover":
			f.vx = f.facing * 14 if kit.id == "ruckus" else axis * 6
		_:
			f.vx = axis * int(kit.speed) if f.action == "idle" or not f.grounded else 0
	var old_y := int(f.y)
	var was_grounded := bool(f.grounded)
	f.x += f.vx
	f.vy = maxi(-36, f.vy - 2)
	f.y += f.vy
	f.grounded = false
	if f.vy > 0:
		return false
	for pad in arena.platforms:
		if 2 * absi(f.x - int(pad.x)) <= int(pad.width) and old_y >= pad.y and f.y <= pad.y:
			_land(f, kit, int(pad.y), was_grounded)
			return false
	if f.x >= arena.deck.left and f.x <= arena.deck.right and old_y >= 0 and f.y <= 0:
		_land(f, kit, 0, was_grounded)
		return not was_grounded
	return false

static func _land(f: Dictionary, kit: Dictionary, height: int, was_grounded: bool) -> void:
	if not was_grounded and f.action != "hit":
		f.last_hit = -1
		f.erase("credit_until")
	f.y = height
	f.vy = 0
	f.grounded = true
	f.jumps = int(kit.air_jumps)
	f.recovered = false
