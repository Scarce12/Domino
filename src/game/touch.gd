class_name Touch
extends RefCounted
## Ayudas para pantallas táctiles (Android). Tocar = clic; mantener apretado = clic derecho.

## Segundos que hay que mantener apretado para que cuente como clic derecho.
const LONG_PRESS := 0.4

static var ENABLED: bool = OS.has_feature("mobile")


## Elige el texto de ayuda según el dispositivo.
static func hint(desktop: String, mobile: String) -> String:
	return mobile if ENABLED else desktop


## Vibración cortita al reconocer un toque largo.
static func buzz() -> void:
	if ENABLED:
		Input.vibrate_handheld(25)


## Lleva la cuenta de un toque sobre un control. Devuelve el botón a emitir (o -1 si todavía nada).
## `state` es un Dictionary del control: {"t": tiempo apretado o -1}.
static func on_input(state: Dictionary, event: InputEvent) -> int:
	if not (event is InputEventMouseButton) or event.button_index != MOUSE_BUTTON_LEFT:
		return -1
	if event.pressed:
		state["t"] = 0.0
		return -1
	if float(state.get("t", -1.0)) >= 0.0:
		state["t"] = -1.0
		return MOUSE_BUTTON_LEFT
	return -1


## Llamar en _process: devuelve MOUSE_BUTTON_RIGHT cuando el toque se volvió largo.
static func on_process(state: Dictionary, delta: float) -> int:
	var t := float(state.get("t", -1.0))
	if t < 0.0:
		return -1
	t += delta
	if t >= LONG_PRESS:
		state["t"] = -1.0
		buzz()
		return MOUSE_BUTTON_RIGHT
	state["t"] = t
	return -1
