class_name ChainView
extends Control
## Muestra la cadena de la mesa, centrada y escalada para que entre.
## Las fichas dobles se dibujan perpendiculares, como en el dominó real.
## Las fichas en `ghost_tiles` (elegidas pero no jugadas) se ven semitransparentes.

signal end_chosen(side: int)

const GAP := 1.0

var _row: Control
var _views: Dictionary = {}  # Tile -> TileView
var _left_button: Button
var _right_button: Button
var _empty_label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	_row = Control.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)
	_empty_label = UI.label("La mesa está vacía: jugá cualquier ficha para abrirla.", 10, UI.MUTED,
			HORIZONTAL_ALIGNMENT_CENTER)
	add_child(_empty_label)
	_left_button = _make_end_button("◀", Chain.Side.LEFT)
	_right_button = _make_end_button("▶", Chain.Side.RIGHT)


func _make_end_button(text: String, side: int) -> Button:
	var b := UI.button(text, UI.ORANGE)
	b.visible = false
	b.pressed.connect(func(): end_chosen.emit(side))
	add_child(b)
	return b


func show_chain(chain: Chain, ghost_tiles: Array = []) -> void:
	for child in _row.get_children():
		child.queue_free()
	_views.clear()
	_empty_label.visible = chain.is_empty()
	_empty_label.size = Vector2(size.x, 20)
	_empty_label.position = Vector2(0, size.y / 2.0 - 10)
	if chain.is_empty():
		return

	var x := 0.0
	var current := chain.left_end
	for t in chain.tiles:
		var is_double := t.is_double()
		var view := TileView.new().setup(t, not is_double, current)
		current = t.other(current)
		view.position = Vector2(x, -view.size.y / 2.0)
		if ghost_tiles.has(t):
			view.state = TileView.State.GHOST
		_row.add_child(view)
		_views[t] = view
		x += view.size.x + GAP
	var width := x - GAP
	var available := size.x - 60.0
	var s := minf(1.0, available / width)
	_row.scale = Vector2(s, s)
	_row.position = Vector2((size.x - width * s) / 2.0, size.y / 2.0)


func view_for(tile: Tile) -> TileView:
	return _views.get(tile)


## Muestra u oculta los botones para elegir extremo.
func show_end_choice(visible_choice: bool) -> void:
	_left_button.visible = visible_choice
	_right_button.visible = visible_choice
	if not visible_choice:
		return
	var width := 0.0
	for v in _row.get_children():
		width = maxf(width, v.position.x + v.size.x)
	width *= _row.scale.x
	var mid_y := size.y / 2.0
	_left_button.reset_size()
	_right_button.reset_size()
	_left_button.position = Vector2(_row.position.x - _left_button.size.x - 4, mid_y - _left_button.size.y / 2.0)
	_right_button.position = Vector2(_row.position.x + width + 4, mid_y - _right_button.size.y / 2.0)
	UI.pop(_left_button)
	UI.pop(_right_button)
