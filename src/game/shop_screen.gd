class_name ShopScreen
extends Control
## La tienda entre rondas.

signal done

const RIGHT_X := 164.0
const RIGHT_W := 470.0

var run: RunState
var shop: Shop

var amuleto_bar: AmuletoBar
var cards_box: HBoxContainer
var lbl_money: Label
var lbl_levels: Label
var lbl_msg: Label
var btn_reroll: Button


func setup(p_run: RunState) -> ShopScreen:
	run = p_run
	shop = Shop.new(run)
	return self


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build()
	_refresh()


func _build() -> void:
	var side := UI.panel(UI.PANEL, 8)
	side.position = Vector2(6, 6)
	side.size = Vector2(150, 348)
	add_child(side)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	side.add_child(v)
	v.add_child(UI.label("TIENDA", 16, UI.ACCENT))
	lbl_money = UI.label("", 16, UI.MONEY)
	v.add_child(lbl_money)
	v.add_child(HSeparator.new())
	v.add_child(UI.label("Próximo rival", 8, UI.MUTED))
	var next := UI.label("%s\nMesa %d · Objetivo %s" % [run.rival_info()["name"], run.mesa,
			UI.format_number(run.current_target())], 10)
	v.add_child(next)
	v.add_child(HSeparator.new())
	v.add_child(UI.label("Niveles de jugadas", 8, UI.MUTED))
	lbl_levels = UI.label("", 8)
	v.add_child(lbl_levels)

	amuleto_bar = AmuletoBar.new().setup(run, true)
	amuleto_bar.position = Vector2(RIGHT_X + 12, 8)
	amuleto_bar.amuleto_clicked.connect(_on_sell)
	add_child(amuleto_bar)

	lbl_msg = UI.label("Clic en un amuleto tuyo para venderlo.", 8, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_msg.position = Vector2(RIGHT_X, 50)
	lbl_msg.size = Vector2(RIGHT_W, 12)
	add_child(lbl_msg)

	cards_box = HBoxContainer.new()
	cards_box.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_box.add_theme_constant_override("separation", 8)
	cards_box.position = Vector2(RIGHT_X, 72)
	cards_box.size = Vector2(RIGHT_W, 200)
	add_child(cards_box)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	buttons.position = Vector2(RIGHT_X, 310)
	buttons.size = Vector2(RIGHT_W, 30)
	add_child(buttons)
	btn_reroll = UI.button("", UI.CHIPS)
	btn_reroll.pressed.connect(_on_reroll)
	buttons.add_child(btn_reroll)
	var btn_next := UI.button("Siguiente rival  ▶", UI.ORANGE)
	btn_next.pressed.connect(func(): done.emit())
	buttons.add_child(btn_next)


func _refresh() -> void:
	lbl_money.text = UI.money_text(run.money)
	var lines := PackedStringArray()
	for j in Scoring.Jugada.values():
		lines.append("%s  nv.%d" % [Scoring.NAMES[j], run.levels.get(j, 1)])
	lbl_levels.text = "\n".join(lines)
	btn_reroll.text = "Barajar ofertas (%s)" % UI.money_text(shop.reroll_cost)
	btn_reroll.disabled = run.money < shop.reroll_cost
	amuleto_bar.refresh()

	for c in cards_box.get_children():
		c.queue_free()
	for i in shop.offers.size():
		cards_box.add_child(_card(i))


func _card(index: int) -> Control:
	var offer: Dictionary = shop.offers[index]
	var is_amuleto: bool = offer["kind"] == "amuleto"
	var card := UI.panel(UI.PANEL_LIGHT if is_amuleto else Color("2a2f3a"), 6,
			UI.ACCENT.darkened(0.3) if is_amuleto else UI.CHIPS)
	card.custom_minimum_size = Vector2(104, 190)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	card.add_child(v)

	v.add_child(UI.label("AMULETO" if is_amuleto else "TIZA", 8, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var title: String
	var desc: String
	if is_amuleto:
		var am: Amuleto = offer["amuleto"]
		title = am.display_name
		desc = am.description
	else:
		var j: int = offer["jugada"]
		var level: int = run.levels.get(j, 1)
		var base: Array = Scoring.BASE[j]
		title = Scoring.NAMES[j]
		desc = "Sube %s a nivel %d:\n+%d Fichas y +%d Mult." % [Scoring.NAMES[j], level + 1, base[2], base[3]]
	var t := UI.label(title, 10, UI.ACCENT if is_amuleto else UI.CHIPS.lightened(0.4), HORIZONTAL_ALIGNMENT_CENTER)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(92, 0)
	v.add_child(t)
	var d := UI.label(desc, 8, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(92, 0)
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(d)
	v.add_child(UI.label(UI.money_text(offer["price"]), 14, UI.MONEY, HORIZONTAL_ALIGNMENT_CENTER))

	var btn := UI.button("Vendido" if offer["sold"] else "Comprar", UI.MONEY.darkened(0.35))
	btn.disabled = offer["sold"] or run.money < offer["price"]
	btn.pressed.connect(_on_buy.bind(index))
	v.add_child(btn)
	if offer["sold"]:
		card.modulate = Color(1, 1, 1, 0.45)
	return card


func _on_buy(index: int) -> void:
	var reason := shop.why_not(index)
	if reason != "":
		_msg(reason, true)
		return
	shop.buy(index)
	_msg("¡Comprado!")
	_refresh()
	UI.pop(lbl_money)


func _on_sell(index: int) -> void:
	var am := run.amuletos[index]
	var value := Shop.sell_value(am)
	shop.sell(index)
	_msg("Vendiste %s por %s." % [am.display_name, UI.money_text(value)])
	_refresh()


func _on_reroll() -> void:
	if shop.reroll():
		_refresh()
	else:
		_msg("No te alcanza la plata.", true)


func _msg(text: String, warn: bool = false) -> void:
	lbl_msg.text = text
	lbl_msg.add_theme_color_override("font_color", UI.MULT.lightened(0.3) if warn else UI.MUTED)
	UI.pop(lbl_msg, 1.1)
