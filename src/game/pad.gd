extends Node
## Autoload "Pad": juego con mando (y Steam Deck) usando un cursor virtual.
## Stick izquierdo / cruceta: mueve el puntero. A: clic. X: clic derecho (marcar). Y: jugar (Enter).
## B o Start: volver / pausa (Esc). LB / RB: elegir extremo (A / D). Back: deshacer.

const SPEED := 420.0
const DEADZONE := 0.2

var active := false
var _pos := Vector2.ZERO
var _cursor: TextureRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 128
	add_child(layer)
	_cursor = TextureRect.new()
	_cursor.texture = _cursor_texture()
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.visible = false
	layer.add_child(_cursor)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and active:
		# Un movimiento que no vino del cursor virtual: volvió el mouse de verdad.
		if event.position.distance_to(_window_pos()) > 3.0 and event.relative.length() > 2.0:
			_set_active(false)
		return
	if event is InputEventJoypadMotion:
		if absf(event.axis_value) > DEADZONE and event.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
			_set_active(true)
		get_viewport().set_input_as_handled()
		return
	if not (event is InputEventJoypadButton):
		return
	get_viewport().set_input_as_handled()
	_set_active(true)
	match event.button_index:
		JOY_BUTTON_A:
			_click(MOUSE_BUTTON_LEFT, event.pressed)
		JOY_BUTTON_X:
			_click(MOUSE_BUTTON_RIGHT, event.pressed)
		JOY_BUTTON_Y:
			_key(KEY_ENTER, event.pressed)
		JOY_BUTTON_B, JOY_BUTTON_START:
			_key(KEY_ESCAPE, event.pressed)
		JOY_BUTTON_LEFT_SHOULDER:
			_key(KEY_A, event.pressed)
		JOY_BUTTON_RIGHT_SHOULDER:
			_key(KEY_D, event.pressed)
		JOY_BUTTON_BACK:
			_key(KEY_BACKSPACE, event.pressed)


func _process(delta: float) -> void:
	if not active:
		return
	var v := Vector2.ZERO
	for device in Input.get_connected_joypads():
		var stick := Vector2(Input.get_joy_axis(device, JOY_AXIS_LEFT_X), Input.get_joy_axis(device, JOY_AXIS_LEFT_Y))
		if stick.length() > DEADZONE:
			v += stick * (stick.length() - DEADZONE) / (1.0 - DEADZONE)
		v += Vector2(
			float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_RIGHT)) - float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_LEFT)),
			float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_DOWN)) - float(Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_UP))) * 0.5
	if v != Vector2.ZERO:
		var rect := get_viewport().get_visible_rect()
		_pos = (_pos + v * SPEED * delta).clamp(rect.position, rect.end - Vector2.ONE)
		_move_mouse()
	_cursor.position = _pos.round() - Vector2(1, 1)


func _set_active(on: bool) -> void:
	if on == active:
		return
	active = on
	_cursor.visible = on
	if on:
		_pos = get_viewport().get_mouse_position()
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _move_mouse() -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = _window_pos()
	ev.global_position = ev.position
	Input.parse_input_event(ev)


func _click(button: MouseButton, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = pressed
	ev.position = _window_pos()
	ev.global_position = ev.position
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if button == MOUSE_BUTTON_LEFT and pressed else 0
	Input.parse_input_event(ev)


func _key(keycode: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _window_pos() -> Vector2:
	return get_viewport().get_screen_transform() * _pos


## Flecha de puntero en pixel art (con borde para que se vea sobre cualquier fondo).
func _cursor_texture() -> Texture2D:
	const ROWS := [
		"X.........", "XX........", "XOX.......", "XOOX......", "XOOOX.....", "XOOOOX....", "XOOOOOX...",
		"XOOOOOOX..", "XOOOOXXXX.", "XOXOOX....", "XX.XOOX...", "X...XOX...", "....XX....",
	]
	var img := Image.create_empty(10, 13, false, Image.FORMAT_RGBA8)
	for y in ROWS.size():
		for x in ROWS[y].length():
			match ROWS[y][x]:
				"X":
					img.set_pixel(x, y, Pal.INK)
				"O":
					img.set_pixel(x, y, Pal.GOLD_LIGHT)
	return ImageTexture.create_from_image(img)
