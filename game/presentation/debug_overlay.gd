extends Node2D
## Optional training inspector: projected simulation boxes, never combat inputs.
const Combat = preload("res://simulation/training_combat.gd")
const HURT := Color("81efc0")
const HIT := Color("ff795c")

var _state: Dictionary = {}
var _config: Dictionary = {}
var _caption: Label

func _ready() -> void:
	visible = false
	z_index = 4096
	_caption = Label.new()
	_caption.position = Vector2(28, 119)
	_caption.add_theme_font_size_override("font_size", 13)
	_caption.add_theme_color_override("font_color", Color("fff4dd"))
	_caption.add_theme_color_override("font_shadow_color", Color("211b2d"))
	_caption.add_theme_constant_override("shadow_offset_x", 1)
	_caption.add_theme_constant_override("shadow_offset_y", 1)
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption)

func present(state: Dictionary, config: Dictionary, paused: bool) -> void:
	_state = state
	_config = config
	if not visible:
		return
	var lines := ["TICK %d  /  %s  /  F3 BOXES  /  ESC PAUSE  /  . STEP" % [int(state.tick), "PAUSED" if paused else "LIVE"]]
	for f in state.fighters:
		lines.append("P%d  %s  /  FRAME %d" % [int(f.slot) + 1, str(f.action).to_upper(), int(f.frame)])
	lines.append("GREEN: HURT  /  CORAL: ACTIVE HIT")
	_caption.text = "\n".join(lines)
	queue_redraw()

func _draw() -> void:
	if not visible or _state.is_empty():
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for f in _state.fighters:
		var kit: Dictionary = _config.fighters[int(f.kit)]
		var boxes: Dictionary = Combat.boxes(f, kit)
		_box(camera, boxes.hurt, HURT)
		_box(camera, boxes.hit, HIT)

func _box(camera: Camera3D, rect: Rect2, color: Color) -> void:
	if not rect.has_area():
		return
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	var points := PackedVector2Array()
	for corner: Vector2 in corners:
		var world := Vector3(corner.x / 100.0, corner.y / 100.0, 0)
		if camera.is_position_behind(world):
			return
		points.append(camera.unproject_position(world))
	draw_colored_polygon(points, Color(color, 0.12))
	points.append(points[0])
	draw_polyline(points, color, 2.0, true)
