extends CanvasLayer
## Presentation only: the match supplies completed snapshots.

const INK := Color("211b2d")
const PAPER := Color("fff4dd")
const MUTED := Color("bdb0ca")
const ORANGE := Color("ffab62")
const BLUE := Color("83caff")

var _root: Control
var _damage: Array[Label] = []
var _lives: Array[Label] = []
var _last_damage: Array[int] = [-1, -1]
var _flashes: Array[Tween] = []
var _overlay: Control
var _headline: Label
var _subtitle: Label
var _status: Label
var _prompt: Label
var _overlay_key := ""

func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_fighter_card(0, "RUCKUS", "01 / THE RIGGER", ORANGE, 28)
	_fighter_card(1, "GRANITE GUS", "02 / THE STRONGMAN", BLUE, 938)
	_label(_root, "THE STUNT RIG", Rect2(440, 28, 400, 28), 22, PAPER, HORIZONTAL_ALIGNMENT_CENTER)
	_status = _label(_root, "LOCAL TRAINING  /  FIRST TO 3 RING-OUTS", Rect2(420, 60, 440, 22), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_line(_root, Rect2(590, 93, 100, 2), ORANGE)
	_guide(28, "P1", ORANGE, "A / D  MOVE    W  JUMP    F  HIT    G  SHOVE    H  RECOVER")
	_guide(662, "P2", BLUE, "← / →  MOVE    ↑  JUMP    K  HIT    L  SLAM    ;  RECOVER")
	_label(_root, "R  RESTART     •     ESC  PAUSE", Rect2(440, 688, 400, 20), 12, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_build_overlay()

func _fighter_card(slot: int, title: String, role: String, accent: Color, x: float) -> void:
	_panel(_root, Rect2(x, 22, 314, 85), Color(0.13, 0.10, 0.18, 0.94), Color(1, 1, 1, 0.12), 10)
	_line(_root, Rect2(x, 34, 3, 60), accent)
	_label(_root, role, Rect2(x + 17, 31, 190, 15), 10, MUTED)
	_label(_root, title, Rect2(x + 17, 48, 190, 27), 22, accent)
	_lives.append(_label(_root, "● ● ●", Rect2(x + 17, 78, 180, 19), 13, accent))
	_damage.append(_label(_root, "0%", Rect2(x + 196, 37, 103, 52), 38, PAPER, HORIZONTAL_ALIGNMENT_RIGHT))
	_flashes.append(null)
	_damage[slot].pivot_offset = Vector2(103, 26)

func _guide(x: float, player: String, accent: Color, keys: String) -> void:
	_panel(_root, Rect2(x, 635, 590, 43), Color(0.13, 0.10, 0.18, 0.93), Color(1, 1, 1, 0.10), 8)
	_label(_root, player, Rect2(x + 12, 646, 30, 20), 13, accent)
	_label(_root, keys, Rect2(x + 48, 646, 532, 20), 12, PAPER)

func _build_overlay() -> void:
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_overlay)
	_line(_overlay, Rect2(0, 0, 1280, 720), Color(0.07, 0.05, 0.11, 0.83))
	_panel(_overlay, Rect2(380, 229, 520, 250), INK, Color("62516e"), 18)
	_label(_overlay, "THE GREATEST SHOWDOWN", Rect2(400, 259, 480, 24), 13, ORANGE, HORIZONTAL_ALIGNMENT_CENTER)
	_headline = _label(_overlay, "PAUSED", Rect2(400, 300, 480, 60), 42, PAPER, HORIZONTAL_ALIGNMENT_CENTER)
	_subtitle = _label(_overlay, "Take a breath. The show will wait.", Rect2(400, 367, 480, 28), 16, MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_prompt = _label(_overlay, "R  PLAY AGAIN     /     ESC  RESUME", Rect2(400, 425, 480, 23), 13, PAPER, HORIZONTAL_ALIGNMENT_CENTER)
	_overlay.hide()

func present(state: Dictionary, paused: bool) -> void:
	if not is_instance_valid(_root):
		return
	var fighters: Array = state.get("fighters", [])
	for slot in range(mini(2, fighters.size())):
		var fighter: Dictionary = fighters[slot]
		var damage := int(fighter.get("damage", 0))
		var stocks := clampi(int(fighter.get("stocks", 3)), 0, 3)
		_damage[slot].text = "%d%%" % damage
		_lives[slot].text = "%s%s  /  %d LIVES" % ["● ".repeat(stocks), "○ ".repeat(3 - stocks), stocks]
		if damage > _last_damage[slot] and _last_damage[slot] >= 0:
			_flash(slot)
		_last_damage[slot] = damage
	var winner := int(state.get("winner", -1))
	var key := str(winner) if winner != -1 else ("paused" if paused else "")
	if key == _overlay_key:
		return
	_overlay_key = key
	_overlay.visible = not key.is_empty()
	_status.text = "SHOW COMPLETE" if winner != -1 else ("TRAINING PAUSED" if paused else "LOCAL TRAINING  /  FIRST TO 3 RING-OUTS")
	if key.is_empty():
		return
	_prompt.text = "R  REMATCH" if winner != -1 else "ESC  RESUME     /     R  RESTART"
	if winner == 0 or winner == 1:
		_headline.text = "RUCKUS WINS" if winner == 0 else "GUS WINS"
		_headline.add_theme_color_override("font_color", ORANGE if winner == 0 else BLUE)
		_subtitle.text = "That's a wrap. Ready for the next act?"
	elif winner == -2:
		_headline.text = "A DOUBLE EXIT"
		_headline.add_theme_color_override("font_color", PAPER)
		_subtitle.text = "A draw. One more for the crowd?"
	else:
		_headline.text = "PAUSED"
		_headline.add_theme_color_override("font_color", PAPER)
		_subtitle.text = "Take a breath. The show will wait."

func _flash(slot: int) -> void:
	if _flashes[slot] != null and _flashes[slot].is_valid():
		_flashes[slot].kill()
	_damage[slot].scale = Vector2(1.12, 1.12)
	_damage[slot].modulate = ORANGE if slot == 0 else BLUE
	var tween := create_tween().set_parallel(true)
	tween.tween_property(_damage[slot], "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_damage[slot], "modulate", Color.WHITE, 0.35)
	_flashes[slot] = tween

func _label(parent: Control, text: String, rect: Rect2, size: int, color: Color, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func _line(parent: Control, rect: Rect2, color: Color) -> void:
	var line := ColorRect.new()
	line.position = rect.position
	line.size = rect.size
	line.color = color
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)

func _panel(parent: Control, rect: Rect2, color: Color, border: Color, radius: int) -> void:
	var panel := Panel.new()
	panel.position = rect.position
	panel.size = rect.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
