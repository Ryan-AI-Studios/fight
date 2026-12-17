extends Node
## Fixed-tick match orchestration. Visual nodes only read the completed state.
const Session = preload("res://simulation/match_session.gd")
const LocalInput = preload("res://adapters/local_input.gd")
const RigView = preload("res://presentation/rig_view.gd")
const DebugOverlay = preload("res://presentation/debug_overlay.gd")
const TrainingHUD = preload("res://presentation/training_hud.gd")

var session
var _config: Dictionary
var _controls := LocalInput.new()
var _view: Node3D
var _hud: CanvasLayer
var _paused := false
var _debug: Node2D

func _ready() -> void:
	var source := FileAccess.get_file_as_string("res://data/training.json")
	var parsed: Variant = JSON.parse_string(source)
	if not parsed is Dictionary:
		push_error("Training configuration must be a JSON dictionary.")
		set_physics_process(false)
		return
	_config = parsed
	_view = RigView.new()
	add_child(_view)
	_hud = TrainingHUD.new()
	add_child(_hud)
	_debug = DebugOverlay.new()
	add_child(_debug)
	_restart()

func _physics_process(_delta: float) -> void:
	var command := _controls.poll()
	if command.restart:
		_restart()
		return
	if command.debug:
		_debug.visible = not _debug.visible
	if command.pause:
		_paused = not _paused
	if (not _paused or command.step) and int(session.state.get("winner", -1)) == -1:
		session.step(command.inputs)
		session.confirm_through(int(session.state.tick))
	_present()

func _restart() -> void:
	_paused = false
	session = Session.new(_config, 2)
	if session.state.is_empty():
		push_error("Training requires two valid spawn slots.")
		set_physics_process(false)
		return
	_present()

func _present() -> void:
	_view.present(session.state)
	# The inspector keeps the paused stage unobstructed for frame stepping.
	_hud.present(session.state, _paused and not _debug.visible)
	_debug.present(session.state, _config, _paused)
