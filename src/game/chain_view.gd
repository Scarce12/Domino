class_name ChainView
extends Control
## La cadena sobre el paño, centrada. Las fichas dobles se dibujan perpendiculares, como en el dominó real.
## Las fichas en `ghost_tiles` (elegidas pero no jugadas) se ven semitransparentes.
## En los extremos se muestra el número abierto, con el color de sus puntos.

signal end_chosen(side: int)

const GAP := 1.0

var _row: Control
var _views: Dictionary = {}  # Tile -> TileView
var _left_button: Button
var _right_button: Button
var _left_end: Label
var _right_end: Label
var _empty_label: Label
var _width := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	_row = Control.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)
	_empty_label = UI.label("Mesa vacía: jugá cualquier ficha para abrirla", UI.SMALL, Color(Pal.CHALK, 0.55),
			HORIZONTAL_ALIGNMENT_CENTER)
	add_child(_empty_label)
	_left_end = _end_label()
	_right_end = _end_label()
	_left_button = _make_end_button("<", Chain.Side.LEFT)
	_right_button = _make_end_button(">", Chain.Side.RIGHT)


func _end_label() -> Label:
	var l := UI.label("", UI.BIG, Pal.CHALK, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Pal.INK)
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _make_end_button(text: String, side: int) -> Button:
	var b := UI.button(text, Pal.ORANGE)
	b.visible = false
	b.pressed.connect(func(): end_chosen.emit(side))
	add_child(b)
	return b


func show_chain(chain: Chain, ghost_tiles: Array = []) -> void:
	for child in _row.get_children():
		child.queue_free()
	_views.clear()
	_empty_label.visible = chain.is_empty()
	_empty_label.size = Vector2(size.x, 16)
	_empty_label.position = Vector2(0, size.y / 2.0 - 8)
	_left_end.visible = not chain.is_empty()
	_right_end.visible = not chain.is_empty()
	if chain.is_empty():
		return

	var x := 0.0
	var current := chain.left_end
	for t in chain.tiles:
		var is_double := t.is_double()
		var view := TileView.new().setup(t, not is_double, current)
		current = t.other(current)
		view.position = Vector2(x, -view.size.y / 2.0).round()
		if ghost_tiles.has(t):
			view.state = TileView.State.GHOST
		_row.add_child(view)
		_views[t] = view
		x += view.size.x + GAP
	_width = x - GAP
	var available := size.x - 90.0
	var s := minf(1.0, available / _width)
	_row.scale = Vector2(s, s)
	_row.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if s >= 1.0 else CanvasItem.TEXTURE_FILTER_LINEAR
	_row.position = Vector2(roundf((size.x - _width * s) / 2.0), roundf(size.y / 2.0))
	_place_end(_left_end, chain.left_end, _row.position.x - 16)
	_place_end(_right_end, chain.right_end, _row.position.x + _width * s + 16)


func _place_end(l: Label, value: int, center_x: float) -> void:
	l.text = str(value)
	l.add_theme_color_override("font_color", Pal.PIP_COLORS.get(value, Pal.CHALK).lightened(0.35))
	l.reset_size()
	l.position = Vector2(roundf(center_x - l.size.x / 2.0), roundf(size.y / 2.0 - l.size.y / 2.0 - 2))


func view_for(tile: Tile) -> TileView:
	return _views.get(tile)


## Muestra u oculta los botones para elegir extremo (reemplazan a los números de los extremos).
func show_end_choice(visible_choice: bool) -> void:
	_left_button.visible = visible_choice
	_right_button.visible = visible_choice
	if _views.size() > 0:
		_left_end.visible = not visible_choice
		_right_end.visible = not visible_choice
	if not visible_choice:
		return
	var s := _row.scale.x
	var mid_y := size.y / 2.0
	_left_button.reset_size()
	_right_button.reset_size()
	_left_button.position = Vector2(_row.position.x - _left_button.size.x - 4, mid_y - _left_button.size.y / 2.0).round()
	_right_button.position = Vector2(_row.position.x + _width * s + 4, mid_y - _right_button.size.y / 2.0).round()
	UI.pop(_left_button)
	UI.pop(_right_button)
