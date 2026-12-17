extends RefCounted
## Shared, original primitive construction for the rehearsal stage.

static func material(color: Color, glow: float = 0.0, metallic: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.76
	result.metallic = metallic
	if glow > 0.0:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = glow
	if color.a < 1.0:
		result.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		result.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		result.cull_mode = BaseMaterial3D.CULL_DISABLED
	return result

static func mesh(parent: Node3D, shape: Mesh, at: Vector3, surface: Material) -> MeshInstance3D:
	var result := MeshInstance3D.new()
	result.mesh = shape
	result.material_override = surface
	result.position = at
	parent.add_child(result)
	return result

static func box(parent: Node3D, at: Vector3, size: Vector3, surface: Material) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size
	return mesh(parent, shape, at, surface)

static func cylinder(parent: Node3D, at: Vector3, radius: float, height: float,
		surface: Material, top: float = -1.0, sides: int = 12) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.bottom_radius = radius
	shape.top_radius = radius if top < 0.0 else top
	shape.height = height
	shape.radial_segments = sides
	return mesh(parent, shape, at, surface)

static func star(parent: Node3D, at: Vector3, radius: float, surface: Material) -> Node3D:
	var result := Node3D.new()
	parent.add_child(result)
	result.position = at
	for i in range(5):
		var angle := i * TAU / 5.0
		var spike := cylinder(result, Vector3(sin(angle), cos(angle), 0) * radius * 0.36,
			radius * 0.24, radius * 0.85, surface, 0.0, 3)
		spike.rotation.z = -angle
	return result
