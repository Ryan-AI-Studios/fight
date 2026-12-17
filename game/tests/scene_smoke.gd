extends SceneTree
## Exercise the actual entry scene, local input edges, pause, inspector and reset.
var failed := false

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		push_error(label)

func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _run() -> void:
	var scene = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	_key(KEY_ESCAPE, true)
	_key(KEY_F3, true)
	scene._physics_process(0.0)
	scene._physics_process(0.0)
	_check(scene._paused and scene._debug.visible and scene.session.state.tick == 0, "pause and debug held")
	_key(KEY_ESCAPE, false)
	_key(KEY_F3, false)
	_key(KEY_PERIOD, true)
	_key(KEY_F, true)
	_key(KEY_UP, true)
	for i in range(4):
		scene._physics_process(0.0)
	_check(scene.session.state.tick == 1, "one press advances one tick")
	_check(scene.session.state.fighters[0].action == "jab", "P1 action edge")
	_check(scene.session.state.fighters[1].y > 0, "P2 jumped")
	_key(KEY_PERIOD, false)
	_key(KEY_F, false)
	_key(KEY_UP, false)
	_key(KEY_ESCAPE, true)
	for i in range(4):
		scene._physics_process(0.0)
	_check(scene.session.state.tick == 5, "resume with active jab")
	await process_frame
	_key(KEY_ESCAPE, false)
	_key(KEY_R, true)
	scene._physics_process(0.0)
	_key(KEY_R, false)
	_check(scene.session.state.tick == 0 and not scene._paused, "restart")
	print("Playable scene checks: ", "FAIL" if failed else "PASS")
	quit(1 if failed else 0)
