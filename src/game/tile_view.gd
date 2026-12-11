class_name TileView
extends Control
## Una ficha en pantalla: textura pixel art + shader (brillo, anulada, destello), sombra,
## elevación suave al pasar el mouse o al elegirla, balanceo en la mano y vuelo entre lugares.

signal clicked(view: TileView, button_index: int)

enum State { NORMAL, STAGED, MARKED, GHOST }

const LONG := 42.0
const SHORT := 22.0
const SHADER := preload("res://assets/shaders/tile_fx.gdshader")
const EFFECTS := {
	Tile.Enhancement.GOLD: 1,
	Tile.Enhancement.GLASS: 2,
	Tile.Enhancement.FIRE: 3,
}

var tile: Tile
var first_value: int
var second_value: int
var horizontal := false
var interactive := false
var state: State = State.NORMAL:
	set(value):
		state = value
		if face:
			face.modulate.a = 0.55 if state == State.GHOST else 1.0
		queue_redraw()
## Número de orden que se muestra cuando la ficha está elegida para jugar.
var order: int = 0
## Si es false, se ve apagada (no encaja en ningún extremo).
var playable := true:
	set(value):
		playable = value
		_update_tint()
var bob := false
var face: TextureRect
var fly_offset := Vector2.ZERO:
	set(value):
		fly_offset = value
		queue_redraw()

var _hover := false
var _lift := 0.0
var _phase := 0.0
var _mat: ShaderMaterial


func setup(p_tile: Tile, p_horizontal: bool = false, p_first: int = -1, p_interactive: bool = false) -> TileView:
	tile = p_tile
	horizontal = p_horizontal
	interactive = p_interactive
	first_value = p_first if p_first >= 0 else tile.a
	second_value = tile.other(first_value)
	var s := Vector2(LONG, SHORT) if horizontal else Vector2(SHORT, LONG)
	custom_minimum_size = s
	size = s
	_phase = randf() * TAU
	face = TextureRect.new()
	face.texture = PixelArt.tile(first_value, second_value, tile.enhancement, horizontal)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = face.texture.get_size()
	face.pivot_offset = s / 2.0
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter("effect", EFFECTS.get(tile.enhancement, 0))
	_mat.set_shader_parameter("seed", randf() * 10.0)
	face.material = _mat
	add_child(face)
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	if interactive:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(func(): _hover = false)
		tooltip_text = " "
	return self


func _on_enter() -> void:
	_hover = true
	Sfx.play("hover", 1.3, -8.0)


func _make_custom_tooltip(_for_text: String) -> Object:
	var names := {
		Tile.Enhancement.GOLD: ["Dorada", "+$3 al jugarla", Pal.GOLD],
		Tile.Enhancement.GLASS: ["Cristal", "x1.5 Mult", Pal.CHIPS_LIGHT],
		Tile.Enhancement.FIRE: ["Fuego", "+4 Mult", Pal.ORANGE],
		Tile.Enhancement.STONE: ["Piedra", "+30 Fichas", Pal.GRAY_LIGHT],
	}
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.add_child(UI.label(Lang.t("[%d|%d]  %d puntos") % [tile.a, tile.b, tile.pips()], UI.SMALL, Pal.CHALK))
	if names.has(tile.enhancement):
		var n: Array = names[tile.enhancement]
		v.add_child(UI.label("%s: %s" % [n[0], n[1]], UI.SMALL, n[2]))
	return v


var _touch := {}


func _gui_input(event: InputEvent) -> void:
	if Touch.ENABLED and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var b := Touch.on_input(_touch, event)
		if b >= 0:
			clicked.emit(self, b)
		accept_event()
		return
	if event is InputEventMouseButton and event.pressed:
		clicked.emit(self, event.button_index)
		accept_event()


func _process(delta: float) -> void:
	if Touch.ENABLED:
		var lb := Touch.on_process(_touch, delta)
		if lb >= 0:
			clicked.emit(self, lb)
	if face == null:
		return
	var target := 0.0
	if state == State.STAGED:
		target = -10.0
	elif _hover and interactive:
		target = -4.0
	_lift = lerpf(_lift, target, 1.0 - exp(-delta * 16.0))
	var bob_y := 0.0
	if bob:
		bob_y = sin(Time.get_ticks_msec() / 1000.0 * 1.8 + _phase) * 1.2
	face.position = (Vector2(0, _lift + bob_y) + fly_offset).round()
	var rot_target := 0.0
	if _hover and interactive:
		rot_target = sin(Time.get_ticks_msec() / 1000.0 * 5.0 + _phase) * 0.035
	face.rotation = lerpf(face.rotation, rot_target, 1.0 - exp(-delta * 10.0))
	queue_redraw()


func _draw() -> void:
	if face == null:
		return
	var tex_size := face.texture.get_size()
	var lift_amount := clampf(-_lift / 10.0, 0.0, 1.0)
	# Sombra en el piso (se achica y aclara cuando la ficha se levanta)
	var shadow_pos := fly_offset.round() + Vector2(2, 3 + lift_amount * 2)
	draw_rect(Rect2(shadow_pos, tex_size - Vector2(0, 1)), Color(0, 0, 0, 0.38 - lift_amount * 0.15))
	if state == State.MARKED or state == State.STAGED:
		var col := Pal.MULT if state == State.MARKED else Pal.GOLD_LIGHT
		var r := Rect2(face.position - Vector2(2, 2), tex_size + Vector2(4, 4))
		draw_rect(r, col, false, 2.0)
	if state == State.STAGED and order > 0:
		var f := UI.font()
		draw_string(f, face.position + Vector2(size.x / 2.0 - 3, -5), str(order),
				HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL, Pal.GOLD_LIGHT)


func _update_tint() -> void:
	if face:
		face.self_modulate = Color.WHITE if playable else Color(0.55, 0.55, 0.6)


## Destello blanco y rebote (al puntuar).
func blink() -> void:
	_mat.set_shader_parameter("flash", 1.0)
	var tw := create_tween()
	tw.tween_method(func(v: float): _mat.set_shader_parameter("flash", v), 1.0, 0.0, Settings.t(0.3))
	face.scale = Vector2(1.25, 1.25)
	create_tween().tween_property(face, "scale", Vector2.ONE, Settings.t(0.22)).set_trans(Tween.TRANS_BACK)


func set_debuffed(value: bool) -> void:
	_mat.set_shader_parameter("debuff", 1.0 if value else 0.0)


## Hace que la ficha llegue volando desde una posición global.
func fly_from(global_from: Vector2, duration: float = 0.3, delay: float = 0.0) -> void:
	fly_offset = (global_from - global_position).round()
	var tw := create_tween()
	tw.tween_property(self, "fly_offset", Vector2.ZERO, Settings.t(duration)).set_delay(Settings.t(delay)) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func shake() -> void:
	var tw := create_tween()
	for dx in [3, -3, 2, -2, 0]:
		tw.tween_property(self, "fly_offset", Vector2(dx, 0), 0.03)
