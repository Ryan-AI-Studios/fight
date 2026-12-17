extends RefCounted
## Hardware stays here; simulation receives only two integer command masks.
const Movement = preload("res://simulation/training_movement.gd")
const LEFT = Movement.LEFT
const RIGHT = Movement.RIGHT
const JUMP = Movement.JUMP
const JAB = Movement.JAB
const SPECIAL = Movement.SPECIAL
const RECOVER = Movement.RECOVER
const ACTIONS := JUMP | JAB | SPECIAL | RECOVER
const DEADZONE := 0.35

var _previous: Array[int] = [0, 0]
var _pause_held := false
var _restart_held := false
var _step_held := false
var _debug_held := false

func poll() -> Dictionary:
	var held: Array[int] = [_keyboard(0), _keyboard(1)]
	var pause_now := Input.is_physical_key_pressed(KEY_ESCAPE)
	var restart_now := Input.is_physical_key_pressed(KEY_R)
	var step_now := Input.is_physical_key_pressed(KEY_PERIOD)
	var debug_now := Input.is_physical_key_pressed(KEY_F3)
	var devices := Input.get_connected_joypads()
	for slot in range(mini(2, devices.size())):
		var device: int = devices[slot]
		held[slot] |= _gamepad(device)
		pause_now = pause_now or Input.is_joy_button_pressed(device, JOY_BUTTON_START)
		restart_now = restart_now or Input.is_joy_button_pressed(device, JOY_BUTTON_BACK)
	var commands: Array[int] = [0, 0]
	for slot in range(2):
		commands[slot] = (held[slot] & (LEFT | RIGHT)) | (held[slot] & ~_previous[slot] & ACTIONS)
		_previous[slot] = held[slot]
	var result := {"inputs": commands, "pause": pause_now and not _pause_held,
		"restart": restart_now and not _restart_held,
		"step": step_now and not _step_held, "debug": debug_now and not _debug_held}
	_pause_held = pause_now
	_restart_held = restart_now
	_step_held = step_now
	_debug_held = debug_now
	return result

func _keyboard(slot: int) -> int:
	var keys: Array = [KEY_A, KEY_D, KEY_W, KEY_F, KEY_G, KEY_H] if slot == 0 else [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_K, KEY_L, KEY_SEMICOLON]
	var mask := 0
	for index in range(keys.size()):
		if Input.is_physical_key_pressed(keys[index]):
			mask |= 1 << index
	return mask

func _gamepad(device: int) -> int:
	var mask := 0
	var axis := Input.get_joy_axis(device, JOY_AXIS_LEFT_X)
	if axis < -DEADZONE or Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_LEFT):
		mask |= LEFT
	if axis > DEADZONE or Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_RIGHT):
		mask |= RIGHT
	for binding in [[JOY_BUTTON_A, JUMP], [JOY_BUTTON_X, JAB], [JOY_BUTTON_B, SPECIAL], [JOY_BUTTON_Y, RECOVER]]:
		if Input.is_joy_button_pressed(device, binding[0]):
			mask |= int(binding[1])
	return mask
