extends Node3D
## Procedural training actors. Poses only: combat remains in the simulation.

var _slot: int = 0
var _rig: Node3D
var _torso: Node3D
var _head: Node3D
var _arms: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _tail: Node3D
var _brows: Array[Node3D] = []
var _phase: float = 0.0
var _materials: Dictionary = {}


func configure(slot: int) -> void:
	_slot = slot
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_arms.clear()
	_legs.clear()
	_brows.clear()
	_materials.clear()
	_tail = null
	_rig = Node3D.new()
	add_child(_rig)
	_torso = Node3D.new()
	_rig.add_child(_torso)
	_head = Node3D.new()
	_torso.add_child(_head)
	if slot == 0:
		_build_ruckus()
	else:
		_build_gus()


func _material(color: String) -> StandardMaterial3D:
	if not _materials.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(color)
		material.roughness = 0.76
		_materials[color] = material
	return _materials[color]


func _mesh(parent: Node3D, shape: Mesh, at: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = shape
	instance.position = at
	instance.scale = size
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance


func _oval(parent: Node3D, at: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 16
	sphere.rings = 8
	return _mesh(parent, sphere, at, size, color)


func _box(parent: Node3D, at: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	return _mesh(parent, BoxMesh.new(), at, size, color)


func _pivot(parent: Node3D, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = at
	parent.add_child(node)
	return node


func _face(width: float, y: float, z: float, gus: bool) -> void:
	for side in [-1.0, 1.0]:
		var x: float = side * width
		if not gus:
			var mask := _oval(_head, Vector3(x, y, z), Vector3(0.25, 0.22, 0.07), '252b36')
			mask.rotation.z = side * 0.15
		_oval(_head, Vector3(x, y + 0.015, z + 0.045), Vector3(0.115, 0.135, 0.05), 'fff9dd')
		_oval(_head, Vector3(x + 0.018, y + 0.012, z + 0.075), Vector3(0.052, 0.076, 0.025), '172534')
		_oval(_head, Vector3(x + 0.004, y + 0.035, z + 0.09), Vector3.ONE * 0.022, 'ffffff')
		var brow := _box(_head, Vector3(x, y + 0.115, z + 0.04), Vector3(0.17, 0.045, 0.06), '394554')
		brow.rotation.z = side * 0.14
		_brows.append(brow)


func _limbs(gus: bool) -> void:
	var shoulder: float = 0.49 if gus else 0.29
	var shoulder_y: float = 1.3 if gus else 0.88
	for side in [-1.0, 1.0]:
		var arm := _pivot(_torso, Vector3(side * shoulder, shoulder_y, 0))
		_arms.append(arm)
		_oval(arm, Vector3(0, -0.12, 0), Vector3(0.36, 0.42, 0.35) if gus else Vector3(0.19, 0.31, 0.2), '8d9aab' if gus else '777d89')
		_oval(arm, Vector3(0, -0.34, 0.025), Vector3(0.32, 0.34, 0.34) if gus else Vector3(0.17, 0.26, 0.19), 'a6b2bf' if gus else '5b626f')
		_box(arm, Vector3(0, -0.46, 0.025), Vector3(0.4, 0.12, 0.38) if gus else Vector3(0.26, 0.095, 0.25), '3765ac' if gus else 'f5bb4d')
		_oval(arm, Vector3(0.035, -0.58, 0.06), Vector3(0.5, 0.43, 0.45) if gus else Vector3(0.33, 0.3, 0.3), 'bdc7cf' if gus else 'ffe1a0')
		_oval(arm, Vector3(0.14, -0.53, 0.16), Vector3.ONE * (0.18 if gus else 0.12), 'a6b2bf' if gus else 'f7ce78')
		var leg := _pivot(_rig, Vector3(side * (0.23 if gus else 0.16), 0.36, 0))
		_legs.append(leg)
		_oval(leg, Vector3(0, -0.09, 0), Vector3(0.22, 0.35, 0.24), '7e91a6' if gus else '515b6d')
		_oval(leg, Vector3(0.045, -0.27, 0.075), Vector3(0.32, 0.18, 0.37), '263b61' if gus else 'f3b44d')
		_box(leg, Vector3(0.045, -0.32, 0.08), Vector3(0.28, 0.055, 0.33), 'e5d7b6')


func _build_ruckus() -> void:
	_oval(_torso, Vector3(0, 0.67, 0), Vector3(0.58, 0.67, 0.42), '727c8a')
	_oval(_torso, Vector3(0, 0.72, 0.045), Vector3(0.6, 0.51, 0.44), 'eb762c')
	for side in [-1.0, 1.0]:
		_box(_torso, Vector3(side * 0.18, 0.76, 0.255), Vector3(0.08, 0.33, 0.025), 'ffdb79')
	_box(_torso, Vector3(0, 0.63, 0.265), Vector3(0.53, 0.055, 0.025), 'ffdb79')
	_box(_torso, Vector3(0, 0.81, 0.275), Vector3(0.035, 0.37, 0.025), '4f4240')
	_box(_torso, Vector3(-0.13, 0.78, 0.285), Vector3(0.09, 0.07, 0.015), 'fff2d2')
	_oval(_head, Vector3(0, 1.13, 0), Vector3(0.65, 0.48, 0.43), '929ca6')
	for side in [-1.0, 1.0]:
		_oval(_head, Vector3(side * 0.24, 1.36, -0.015), Vector3(0.22, 0.27, 0.15), '495260')
		_oval(_head, Vector3(side * 0.24, 1.37, 0.063), Vector3(0.12, 0.17, 0.03), 'dbb7ad')
		_oval(_head, Vector3(side * 0.23, 1.04, 0.04), Vector3(0.25, 0.19, 0.3), 'c6c9c2')
	_face(0.15, 1.15, 0.205, false)
	_oval(_head, Vector3(0.02, 1.03, 0.245), Vector3(0.28, 0.18, 0.19), 'e6decb')
	_oval(_head, Vector3(0.02, 1.08, 0.35), Vector3(0.12, 0.08, 0.07), '252b36')
	_box(_head, Vector3(0.055, 0.99, 0.327), Vector3(0.12, 0.02, 0.018), '3d3439')
	_tail = _pivot(_torso, Vector3(-0.1, 0.55, -0.12))
	for index in range(7):
		var t: float = float(index)
		_oval(_tail, Vector3(-0.14 - t * 0.105, -0.13 + t * 0.045, -0.08), Vector3(0.25, 0.27 - t * 0.012, 0.24), '3c4554' if index % 2 else 'aab1b5')
	_limbs(false)


func _build_gus() -> void:
	_oval(_torso, Vector3(0, 0.98, 0), Vector3(1.06, 1.17, 0.64), '8497ae')
	_oval(_torso, Vector3(0, 0.85, 0.035), Vector3(0.96, 0.8, 0.67), '345da0')
	for x in [-0.29, -0.1, 0.1, 0.29]:
		_box(_torso, Vector3(x, 0.87, 0.37), Vector3(0.075, 0.55, 0.025), '83b3da')
	for x in [-0.33, 0.33]:
		_box(_torso, Vector3(x, 1.28, 0.28), Vector3(0.14, 0.39, 0.12), '345da0')
	_oval(_torso, Vector3(0, 0.6, 0.03), Vector3(1.0, 0.18, 0.72), '263a5b')
	_box(_torso, Vector3(0, 0.61, 0.405), Vector3(0.34, 0.23, 0.09), 'edba52')
	_oval(_torso, Vector3(0, 0.61, 0.46), Vector3(0.15, 0.15, 0.04), 'ffe3a1')
	_oval(_head, Vector3(0, 1.64, 0), Vector3(0.63, 0.6, 0.52), 'b1c0cb')
	_box(_head, Vector3(0, 1.81, -0.025), Vector3(0.43, 0.2, 0.4), '8c9eaf')
	_face(0.14, 1.69, 0.255, true)
	_oval(_head, Vector3(0, 1.58, 0.29), Vector3(0.18, 0.13, 0.13), '91a5b5')
	_box(_head, Vector3(0, 1.49, 0.26), Vector3(0.2, 0.025, 0.035), '4e6378')
	for side in [-1.0, 1.0]:
		var crack := _box(_head, Vector3(side * 0.24, 1.57, 0.21), Vector3(0.025, 0.16, 0.025), '7b8e9f')
		crack.rotation.z = side * 0.35
	_limbs(true)


func present(fighter: Dictionary) -> void:
	if _rig == null:
		configure(_slot)
	position = Vector3(float(fighter.get('x', 0)) / 100.0, float(fighter.get('y', 0)) / 100.0, 0)
	var facing: float = float(fighter.get('facing', 1 if _slot == 0 else -1))
	_rig.scale.x = 1.0 if facing >= 0 else -1.0
	var speed: float = absf(float(fighter.get('vx', 0)))
	var grounded: bool = bool(fighter.get('grounded', true))
	var action: String = str(fighter.get('action', 'idle'))
	var frame: float = float(fighter.get('frame', 1))
	_phase += 0.12 # Decorative breathing continues while the idle action frame is held.
	var stride: float = sin(_phase * 2.4) * minf(speed / 150.0, 1.0)
	_rig.rotation.z = 0.0
	_torso.position = Vector3.ZERO
	_torso.rotation.z = 0.0
	_head.rotation.z = 0.0
	for index in range(2):
		var side: float = -1.0 if index == 0 else 1.0
		_arms[index].rotation.z = side * 0.15 - stride * side * 0.5
		_legs[index].rotation.z = stride * side * 0.55
		_brows[index].rotation.z = side * 0.14
	if grounded:
		_torso.position.y = sin(_phase) * 0.012 + absf(stride) * 0.035
	else:
		_legs[0].rotation.z = -0.5
		_legs[1].rotation.z = 0.7
		_arms[0].rotation.z = -0.8
		_arms[1].rotation.z = 0.8
		_torso.rotation.z = clampf(-float(fighter.get('vy', 0)) / 2400.0, -0.14, 0.14)
	if _tail != null:
		_tail.rotation.z = sin(_phase * 0.7) * 0.12 - stride * 0.15
	if action == 'jab':
		var reach: float = sin(clampf(frame / (14.0 if _slot == 0 else 20.0), 0, 1) * PI)
		_arms[1].rotation.z = reach * 1.6
		_torso.rotation.z = -reach * 0.13
	elif action == 'special':
		if _slot == 0:
			var shove: float = clampf((frame - 3.0) / 5.0, 0, 1) * clampf((30.0 - frame) / 14.0, 0, 1)
			_arms[0].rotation.z = 1.35 * shove
			_arms[1].rotation.z = 1.6 * shove
			_torso.rotation.z = -0.22 * shove
			_torso.position.x = 0.09 * shove
		else:
			var lift: float = clampf(frame / 18.0, 0, 1) if frame < 26 else clampf((30.0 - frame) / 4.0, 0, 1)
			_arms[0].rotation.z = -2.8 * lift
			_arms[1].rotation.z = 2.8 * lift
			_torso.position.y = lift * 0.06 - (0.17 if frame >= 30 else 0.0)
			_head.rotation.z = -0.08 * lift
	elif action == 'hit':
		_rig.rotation.z = 0.18
		_arms[0].rotation.z = -1.0
		_arms[1].rotation.z = 1.0
		_head.rotation.z = 0.16
		for brow in _brows:
			brow.rotation.z *= -2.0
	elif action == 'recover':
		_arms[0].rotation.z = -2.5
		_arms[1].rotation.z = 2.5
		_legs[0].rotation.z = -0.35
		_legs[1].rotation.z = 0.35
