class_name CardBar
extends Control
## Barra superior: amuletos (5 ranuras) a la izquierda y estampitas (2 ranuras) a la derecha.

signal amuleto_pressed(index: int, button_index: int)
signal consumable_pressed(index: int, button_index: int)

const GAP := 3

var run: RunState
var width := 460.0
var sell_mode := false
var _amuleto_cards: Array[CardView] = []
var _consumable_cards: Array[CardView] = []


func setup(p_run: RunState, p_width: float, p_sell_mode: bool = false) -> CardBar:
	run = p_run
	width = p_width
	sell_mode = p_sell_mode
	custom_minimum_size = Vector2(width, PixelArt.CARD_H + 2)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_PASS
	refresh()
	return self


func refresh() -> void:
	for c in get_children():
		c.queue_free()
	_amuleto_cards.clear()
	_consumable_cards.clear()
	var x := 0.0
	for i in run.max_amuletos():
		var card := CardView.new()
		if i < run.amuletos.size():
			card.setup_amuleto(run.amuletos[i])
			if sell_mode:
				card.extra = Lang.t("Clic para vender por %s") % UI.money_text(Shop.sell_value(run.amuletos[i]))
			card.pressed.connect(func(_c, b): amuleto_pressed.emit(i, b))
			_amuleto_cards.append(card)
		else:
			card.setup_empty()
		card.position = Vector2(x, 0)
		add_child(card)
		x += PixelArt.CARD_W + GAP
	var label := UI.label("%d/%d" % [run.amuletos.size(), run.max_amuletos()], UI.SMALL, Pal.CHALK_DIM)
	label.position = Vector2(x + 2, PixelArt.CARD_H - 12)
	add_child(label)

	x = width - run.max_consumables() * (PixelArt.CARD_W + GAP) + GAP
	for i in run.max_consumables():
		var card := CardView.new()
		if i < run.consumables.size():
			card.setup_estampita(run.consumables[i])
			card.extra = "Clic para venderla por $1" if sell_mode else "Clic para usarla en las fichas marcadas"
			card.pressed.connect(func(_c, b): consumable_pressed.emit(i, b))
			_consumable_cards.append(card)
		else:
			card.setup_empty()
		card.position = Vector2(x, 0)
		add_child(card)
		x += PixelArt.CARD_W + GAP


## La última carta de amuleto o de estampita (adonde vuela lo que se compra en la tienda).
func last_card(estampita: bool) -> CardView:
	var list := _consumable_cards if estampita else _amuleto_cards
	return list.back() if not list.is_empty() else null


## Destella el amuleto que acaba de activarse (por nombre).
func flash(display_name: String) -> Vector2:
	for card in _amuleto_cards:
		if card.title == display_name:
			card.trigger()
			return card.get_global_rect().get_center()
	return Vector2.ZERO
