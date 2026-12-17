extends Node3D
## Presentation reads completed match states; no node here decides gameplay.
const Shapes = preload("res://presentation/rig_primitives.gd")
const Performer = preload("res://presentation/performer.gd")

var performers: Array[Node3D] = []
var board: Node3D
var arrow: Node3D
var ready_lamps: Array[MeshInstance3D] = []
var paint := {}

func _ready() -> void:
	_palette()
	_environment()
	_proscenium()
	_deck()
	_springboard()
	_backstage()
	for slot in range(2):
		var performer := Performer.new()
		add_child(performer)
		performer.configure(slot)
		performers.append(performer)

func _palette() -> void:
	paint.wood = Shapes.material(Color("523945"))
	paint.plank = Shapes.material(Color("68494d"))
	paint.ink = Shapes.material(Color("171a31"))
	paint.back = Shapes.material(Color("28243c"))
	paint.red = Shapes.material(Color("8b3049"))
	paint.red_light = Shapes.material(Color("af4659"))
	paint.gold = Shapes.material(Color("edb95c"), 0.15, 0.35)
	paint.teal = Shapes.material(Color("318c91"), 0.1)
	paint.cream = Shapes.material(Color("ffdd99"), 0.6)
	paint.lamp = Shapes.material(Color("ffe1a0"), 2.0)
	paint.beam = Shapes.material(Color(1.0, 0.78, 0.46, 0.035))
	paint.blue_beam = Shapes.material(Color(0.29, 0.7, 0.82, 0.025))

func _environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("15172b")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("99a4c2")
	environment.ambient_light_energy = 0.36
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	world.environment = environment
	add_child(world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = 24.0
	camera.position = Vector3(0, 4.4, 24)
	add_child(camera)
	camera.look_at(Vector3(0, 1.4, 0))
	camera.current = true
	var key := DirectionalLight3D.new()
	key.light_color = Color("ffe3b5")
	key.light_energy = 0.84
	key.rotation_degrees = Vector3(-38, -28, 0)
	key.shadow_enabled = false
	add_child(key)
	_light(Vector3(-7, 4, 2), Color("ff9a69"), 0.88, 13)
	_light(Vector3(7, 4, -1), Color("67d7e4"), 0.8, 13)

func _light(at: Vector3, color: Color, energy: float, reach: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach
	add_child(lamp)

func _proscenium() -> void:
	Shapes.box(self, Vector3(0, 3, -4.5), Vector3(28, 17, 0.35), paint.back)
	# Quiet inner stage leaves room for airborne fighters and the upper HUD.
	for side in [-1, 1]:
		Shapes.box(self, Vector3(side * 10.25, 2.5, -1.8), Vector3(1.1, 9, 1.1), paint.ink)
		Shapes.box(self, Vector3(side * 9.8, 2.7, -1.1), Vector3(0.16, 8.4, 0.17), paint.gold)
		for fold in range(6):
			var x: float = side * (9.45 + fold * 0.35)
			Shapes.cylinder(self, Vector3(x, 3.4, -2.7), 0.28, 6.5,
				paint.red if fold % 2 == 0 else paint.red_light, -1, 8)
		Shapes.box(self, Vector3(side * 10.1, 1.0, -2.3), Vector3(1.7, 0.18, 0.35), paint.gold)
	Shapes.box(self, Vector3(0, 6.6, -2.3), Vector3(22.3, 0.48, 0.8), paint.ink)
	Shapes.box(self, Vector3(0, 6.3, -1.8), Vector3(20, 0.09, 0.12), paint.gold)
	for i in range(25):
		Shapes.cylinder(self, Vector3(-10.2 + i * 0.85, 6.05, -2.5),
			0.44, 0.7, paint.red, 0.32, 8)
	for i in range(23):
		Shapes.cylinder(self, Vector3(-9.9 + i * 0.9, 6.42, -1.78), 0.055, 0.11, paint.lamp, -1, 8)
	for side in [-1, 1]:
		Shapes.star(self, Vector3(side * 8.05, 4.75, -3.7), 0.5, paint.gold)
		Shapes.star(self, Vector3(side * 6.8, 5.3, -3.7), 0.18, paint.teal)

func _deck() -> void:
	Shapes.box(self, Vector3(0, -0.32, 0), Vector3(18, 0.64, 3.2), paint.wood)
	for i in range(30):
		Shapes.box(self, Vector3(-8.7 + i * 0.6, -0.025, 0), Vector3(0.57, 0.05, 3.15),
			paint.plank if i % 3 == 0 else paint.wood)
	Shapes.box(self, Vector3(0, -0.15, 1.64), Vector3(18.08, 0.15, 0.12), paint.cream)
	Shapes.box(self, Vector3(0, -0.43, 1.64), Vector3(18, 0.22, 0.1), paint.teal)
	for i in range(35):
		Shapes.box(self, Vector3(-8.5 + i * 0.5, -0.44, 1.71), Vector3(0.06, 0.06, 0.05), paint.gold)
	for side in [-1, 1]:
		Shapes.box(self, Vector3(side * 8.9, -0.05, 0), Vector3(0.2, 0.1, 3.3), paint.gold)
		Shapes.box(self, Vector3(side * 5.2, 1.40, -0.25), Vector3(3.5, 0.3, 2.0), paint.teal)
		Shapes.box(self, Vector3(side * 5.2, 1.52, 0.78), Vector3(3.5, 0.06, 0.1), paint.cream)
		for offset in [-1.4, 1.4]:
			Shapes.cylinder(self, Vector3(side * 5.2 + offset, 3.85, -0.85), 0.023, 4.65, paint.gold, -1, 6)
		# A lower support stays visually separate from the playable ledge.
		Shapes.box(self, Vector3(side * 6.6, -1.15, -0.5), Vector3(0.25, 1.3, 1.6), paint.ink)

func _springboard() -> void:
	Shapes.cylinder(self, Vector3(0, 0.1, 0), 0.5, 0.35, paint.ink, 0.28, 6)
	board = Node3D.new()
	add_child(board)
	board.position.y = 0.19
	Shapes.box(board, Vector3.ZERO, Vector3(3.6, 0.16, 1.65), paint.teal)
	for i in range(12):
		var stripe := Shapes.box(board, Vector3(-1.65 + i * 0.3, 0.09, 0), Vector3(0.15, 0.035, 1.6),
			paint.cream if i % 2 == 0 else paint.gold)
		stripe.rotation.y = 0.13
	for side in [-1, 1]:
		ready_lamps.append(Shapes.box(board, Vector3(side * 1.68, 0, 0.86), Vector3(0.17, 0.12, 0.06), paint.lamp))
	arrow = Node3D.new()
	board.add_child(arrow)
	# Keep the target indicator on the apron so it cannot cover fighters.
	Shapes.box(self, Vector3(0, -0.3, 1.65), Vector3(1.48, 0.54, 0.08), paint.ink)
	arrow.position = Vector3(0, -0.49, 1.72)
	Shapes.box(arrow, Vector3(-0.1, 0, 0), Vector3(0.62, 0.13, 0.08), paint.lamp)
	var tip := Shapes.cylinder(arrow, Vector3(0.38, 0, 0), 0.24, 0.42, paint.lamp, 0, 3)
	tip.rotation.z = -PI / 2.0

func _backstage() -> void:
	# All scenery sits behind the playable XY lane, without collision.
	for side in [-1, 1]:
		Shapes.box(self, Vector3(side * 8.65, -0.5, -2.8), Vector3(0.65, 2, 0.7), paint.ink)
		for level in range(4):
			Shapes.box(self, Vector3(side * 8.65, level * 0.65, -3), Vector3(0.72, 0.065, 0.1), paint.gold)
		var housing := Shapes.cylinder(self, Vector3(side * 7.2, 5.5, -2), 0.29, 0.7, paint.ink, -1, 8)
		housing.rotation.z = side * 0.35
		var beam := Shapes.cylinder(self, Vector3(side * 5.5, 2.6, -2.6), 1.7, 5.6,
			paint.beam if side < 0 else paint.blue_beam, 0.12, 16)
		beam.rotation.z = -side * 0.35
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Shapes.cylinder(self, Vector3(side * 3.8, -0.005, -1.1), 1.0, 0.012,
			paint.teal, -1, 24).scale.z = 0.35
	for i in range(3):
		Shapes.box(self, Vector3(-7.9 + i * 0.48, -0.15 + i * 0.16, -2.7), Vector3(0.65, 0.72, 0.7), paint.wood)
		Shapes.box(self, Vector3(-7.9 + i * 0.48, -0.15 + i * 0.16, -2.32), Vector3(0.08, 0.72, 0.03), paint.gold)
	Shapes.star(self, Vector3(7.9, 0.2, -3), 0.65, paint.red_light)

func present(state: Dictionary) -> void:
	if board == null:
		return
	var board_state: Dictionary = state.get("board", {})
	var direction: int = int(board_state.get("arrow", 1))
	var resetting: bool = int(board_state.get("reset", 0)) > 0
	board.scale.y = 0.38 if resetting else 1.0
	board.rotation.z = 0.0 if resetting else direction * 0.035
	arrow.rotation.y = 0.0 if direction > 0 else PI
	arrow.visible = not resetting
	for slot in range(ready_lamps.size()):
		ready_lamps[slot].material_override = paint.lamp if (slot == 1) == (direction > 0) and not resetting else paint.teal
	var fighters: Array = state.get("fighters", [])
	for slot in range(mini(fighters.size(), performers.size())):
		performers[slot].present(fighters[slot])
