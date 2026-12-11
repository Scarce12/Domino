class_name ShopScreen
extends Control
## La tienda entre rondas: 2 amuletos, 2 consumibles (tizas o estampitas) y un sobre.
## Clic en un amuleto tuyo dos veces para venderlo; clic derecho en una estampita para venderla.

signal done

const LEFT_W := 150.0
const RIGHT_X := 158.0
## Ancho del mostrador: crece en pantallas anchas (ver UI.W).
var RIGHT_W: float = UI.W - 162.0
const CARD_SCALE := 2

var run: RunState
var shop: Shop

var card_bar: CardBar
var offers_box: HBoxContainer
## Contenedor de cada oferta, por índice de shop.offers (para animar y ubicar efectos).
var _slots: Array[Control] = []
var _sections: HBoxContainer
var lbl_money: Label
var lbl_levels: Label
var lbl_msg: Label
var btn_reroll: Button
var btn_collection: Button
var fx_layer: Control
var _overlay: Control
var _sell_pending := -1


func setup(p_run: RunState) -> ShopScreen:
	run = p_run
	shop = Shop.new(run)
	return self


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_refresh()
	Tips.show(self, "tienda", Vector2(397, 3))


# ---------------------------------------------------------------- construcción

func _build() -> void:
	var board := PanelContainer.new()
	board.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.SLATE, 8))
	board.position = Vector2(4, 4)
	board.size = Vector2(LEFT_W, 352)
	add_child(board)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	board.add_child(v)
	var title := UI.label("TIENDA", UI.BIG, Pal.ORANGE, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_outline_color", Pal.INK)
	title.add_theme_constant_override("outline_size", 4)
	v.add_child(title)
	lbl_money = UI.label("", UI.BIG, Pal.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(lbl_money)
	v.add_child(HSeparator.new())

	v.add_child(UI.label("Próximo rival", UI.SMALL, Pal.CHALK_DIM))
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 4)
	var pframe := PanelContainer.new()
	pframe.add_theme_stylebox_override("panel", PixelArt.panel_style(Pal.SMOKE.darkened(0.3), Pal.INK, 0, 1))
	var pic := TextureRect.new()
	pic.texture = PixelArt.icon(Icons.rival_icon_id(run))
	pframe.add_child(pic)
	head.add_child(pframe)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", -2)
	names.add_child(UI.label(run.mesa_label(), UI.SMALL, Pal.CHALK_DIM))
	names.add_child(UI.label(run.rival_name(), UI.SMALL, Pal.NEON_PINK if run.is_capo_round() else Pal.GOLD_LIGHT))
	head.add_child(names)
	v.add_child(head)
	var target_row := HBoxContainer.new()
	target_row.add_child(UI.label("Objetivo", UI.SMALL, Pal.CHALK_DIM))
	var t := UI.label(UI.format_number(run.current_target()), UI.SMALL, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	target_row.add_child(t)
	v.add_child(target_row)
	if run.is_capo_round():
		var rule := UI.label(run.mesa_capo().description, UI.SMALL, Pal.MULT_LIGHT)
		rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rule.custom_minimum_size = Vector2(LEFT_W - 18, 0)
		v.add_child(rule)
	v.add_child(HSeparator.new())
	v.add_child(UI.label("Niveles de jugadas", UI.SMALL, Pal.CHALK_DIM))
	lbl_levels = UI.label("", UI.SMALL, Pal.CHIPS_LIGHT)
	v.add_child(lbl_levels)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	var btn_plays := UI.button("Jugadas", Pal.GRAY_DARK)
	btn_plays.pressed.connect(func():
		_close_overlay()
		_overlay = UI.jugadas_overlay(run.levels, _close_overlay)
		add_child(_overlay))
	btn_plays.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	row.add_child(btn_plays)
	row.add_child(UI.menu_button())
	v.add_child(row)
	btn_collection = UI.button("", Pal.WOOD)
	btn_collection.pressed.connect(_show_collection)
	v.add_child(btn_collection)

	card_bar = CardBar.new().setup(run, RIGHT_W, true)
	card_bar.position = Vector2(RIGHT_X, 4)
	card_bar.amuleto_pressed.connect(_on_amuleto)
	card_bar.consumable_pressed.connect(_on_consumable)
	add_child(card_bar)

	lbl_msg = UI.label("", UI.SMALL, Pal.CHALK, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_msg.position = Vector2(RIGHT_X, 60)
	lbl_msg.size = Vector2(RIGHT_W, 14)
	add_child(lbl_msg)

	var counter := PanelContainer.new()
	counter.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.FELT_DARK, 6))
	counter.position = Vector2(RIGHT_X, 76)
	counter.size = Vector2(RIGHT_W, 236)
	counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(counter)
	offers_box = HBoxContainer.new()
	offers_box.alignment = BoxContainer.ALIGNMENT_CENTER
	offers_box.add_theme_constant_override("separation", 12)
	offers_box.position = Vector2(RIGHT_X, 86)
	offers_box.size = Vector2(RIGHT_W, 220)
	add_child(offers_box)
	_sections = HBoxContainer.new()
	_sections.alignment = BoxContainer.ALIGNMENT_CENTER
	_sections.add_theme_constant_override("separation", 10)
	_sections.position = Vector2(RIGHT_X, 80)
	_sections.size = Vector2(RIGHT_W, 228)
	add_child(_sections)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	buttons.position = Vector2(RIGHT_X, 322)
	buttons.size = Vector2(RIGHT_W, 30)
	add_child(buttons)
	btn_reroll = UI.button("", Pal.CHIPS)
	btn_reroll.custom_minimum_size = Vector2(120, 26)
	btn_reroll.pressed.connect(_on_reroll)
	buttons.add_child(btn_reroll)
	var btn_next := UI.button("Siguiente rival >", Pal.ORANGE)
	btn_next.custom_minimum_size = Vector2(150, 26)
	btn_next.pressed.connect(func(): done.emit())
	buttons.add_child(btn_next)

	fx_layer = Control.new()
	fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx_layer)


func _refresh() -> void:
	lbl_money.text = UI.money_text(run.money)
	var lv: Array[String] = []
	for j in run.levels:
		if run.levels[j] > 1:
			lv.append(Lang.t("%s nv.%d") % [Scoring.NAMES[j], run.levels[j]])
	lbl_levels.text = "\n".join(lv) if not lv.is_empty() else "Todas en nivel 1"
	btn_reroll.text = Lang.t("Barajar $%d") % shop.reroll_cost
	btn_reroll.disabled = run.money < shop.reroll_cost
	btn_collection.text = Lang.t("Colección (%d)") % run.collection.size()
	card_bar.refresh()

	for c in offers_box.get_children():
		c.queue_free()
	for c in _sections.get_children():
		c.queue_free()
	_slots.clear()
	for i in shop.offers.size():
		_slots.append(_offer_slot(i))
	if Settings.shop_classic:
		for slot in _slots:
			offers_box.add_child(slot)
		return
	# Tienda por secciones: el mostrador (cambia al barajar) y el sobre (nuevo con cada rival)
	var counter := _section("MOSTRADOR", "Cambia al barajar", Pal.FELT_DARK.lightened(0.06))
	var pack := _section("SOBRE", "Se renueva", Color("3a2418"), true)
	for i in shop.offers.size():
		(pack if shop.offers[i]["kind"] == "sobre" else counter).add_child(_slots[i])


## Una sección de la tienda con su título; devuelve la fila donde van las ofertas.
func _section(title: String, subtitle: String, fill: Color, stacked: bool = false) -> HBoxContainer:
	var panel := UI.panel(fill, 5, Pal.INK, 2)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	panel.add_child(v)
	var head: BoxContainer = VBoxContainer.new() if stacked else HBoxContainer.new()
	head.add_theme_constant_override("separation", 0 if stacked else 6)
	head.add_child(UI.label(title, UI.SMALL, Pal.GOLD_LIGHT))
	var sub := UI.label(subtitle, UI.SMALL, Pal.CHALK_DIM)
	if stacked:
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.custom_minimum_size = Vector2(PixelArt.CARD_W * CARD_SCALE, 0)
	head.add_child(sub)
	v.add_child(head)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	v.add_child(row)
	_sections.add_child(panel)
	return row


## Color de la cinta de cada tipo de oferta.
const KIND_COLORS := {"amuleto": Color("8fb8ff"), "tiza": Color("e6efe9"), "estampita": Color("ff9bb5"),
		"sobre": Color("f2c76b")}


func _offer_slot(i: int) -> Control:
	var offer: Dictionary = shop.offers[i]
	var slot := VBoxContainer.new()
	slot.add_theme_constant_override("separation", 3)
	slot.alignment = BoxContainer.ALIGNMENT_BEGIN
	var kind_names := {"amuleto": "Amuleto", "tiza": "Tiza", "estampita": "Estampita", "sobre": "Sobre"}
	var ribbon := UI.label(kind_names[offer["kind"]], UI.SMALL, KIND_COLORS[offer["kind"]], HORIZONTAL_ALIGNMENT_CENTER)
	ribbon.tooltip_text = "El sobre cambia con cada rival: barajar no lo cambia." if offer["kind"] == "sobre" else ""
	# En la tienda por secciones el sobre ya tiene su título: no repite la cinta
	if offer["kind"] != "sobre" or Settings.shop_classic:
		slot.add_child(ribbon)
	var holder := CenterContainer.new()
	holder.custom_minimum_size = Vector2(PixelArt.CARD_W * CARD_SCALE, (PixelArt.CARD_H + 2) * CARD_SCALE)
	slot.add_child(holder)
	if offer["sold"]:
		var sold := UI.label("VENDIDO", UI.SMALL, Color(Pal.CHALK, 0.4), HORIZONTAL_ALIGNMENT_CENTER)
		holder.add_child(sold)
		return slot
	var card := CardView.new()
	match offer["kind"]:
		"amuleto":
			card.setup_amuleto(offer["amuleto"], CARD_SCALE)
		"tiza":
			card.setup_tiza(offer["jugada"], run.levels, CARD_SCALE)
		"estampita":
			card.setup_estampita(offer["id"], CARD_SCALE)
		"sobre":
			card.setup_sobre(offer["id"], CARD_SCALE)
	# En el celular tocar la carta muestra qué hace (TouchTip); se compra con el botón
	card.pressed.connect(func(_c, b):
		if b == MOUSE_BUTTON_LEFT and not Touch.ENABLED:
			_on_buy(i))
	holder.add_child(card)
	var name_label := UI.label(card.title.replace(Lang.t("Tiza: %s") % "", "").replace("Estampita del ", "").replace("Estampita de la ", "")
			.replace("Sobre de ", ""), UI.SMALL, card.title_color, HORIZONTAL_ALIGNMENT_CENTER)
	# Nombre en hasta 2 renglones (antes se recortaba, por ejemplo "Tres Mosqueteros")
	name_label.custom_minimum_size = Vector2(PixelArt.CARD_W * CARD_SCALE, 0)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.max_lines_visible = 2
	slot.add_child(name_label)
	var price := UI.label(UI.money_text(offer["price"]), UI.BIG, Pal.GOLD if run.money >= offer["price"] else Pal.MULT_LIGHT,
			HORIZONTAL_ALIGNMENT_CENTER)
	slot.add_child(price)
	var b := UI.button("Comprar", Pal.CHIPS if shop.why_not(i) == "" else Pal.GRAY_DARK)
	b.pressed.connect(func(): _on_buy(i))
	slot.add_child(b)
	return slot


func _msg(text: String, warn: bool = false) -> void:
	lbl_msg.text = text
	lbl_msg.add_theme_color_override("font_color", Pal.MULT_LIGHT if warn else Pal.CHALK)
	UI.pop(lbl_msg, 1.1)


# ---------------------------------------------------------------- acciones

func _on_buy(i: int) -> void:
	_sell_pending = -1
	var err := shop.why_not(i)
	if err != "":
		_msg(err, true)
		Sfx.play("error")
		return
	var offer: Dictionary = shop.offers[i]
	var slot_pos: Vector2 = _slots[i].get_global_rect().get_center()
	var bought: CardView = null
	for c in _slots[i].find_children("*", "CardView", true, false):
		bought = c
	var from_rect := bought.face.get_global_rect() if bought else Rect2(slot_pos, Vector2.ZERO)
	var tex: Texture2D = bought.face.texture if bought else null
	var choices := shop.buy(i)
	Profile.check_run(run)
	Sfx.play("buy")
	Fx.burst(fx_layer, slot_pos, Pal.GOLD, 16, 90)
	Fx.float_text(fx_layer, "-$%d" % offer["price"], lbl_money.get_global_rect().get_center() + Vector2(0, -16), Pal.MULT_LIGHT)
	match offer["kind"]:
		"amuleto":
			_msg(Lang.t("Compraste %s.") % offer["amuleto"].display_name)
		"tiza":
			_msg(Lang.t("%s sube al nivel %d.") % [Scoring.NAMES[offer["jugada"]], run.levels[offer["jugada"]]])
		"estampita":
			_msg(Lang.t("Guardaste %s. Usala durante una ronda.") % Estampitas.display_name(offer["id"]))
	_refresh()
	if tex and offer["kind"] in ["amuleto", "estampita"]:
		_fly_to_bar(tex, from_rect, card_bar.last_card(offer["kind"] == "estampita"))
	elif tex and offer["kind"] == "tiza":
		_chalk_away(tex, from_rect)
	if offer["kind"] == "sobre":
		_open_pack(offer["id"], choices)


## La carta comprada vuela del mostrador a su lugar en la barra, girando, y ahí destella.
func _fly_to_bar(tex: Texture2D, from_rect: Rect2, dest: CardView) -> void:
	if dest == null:
		return
	dest.face.modulate.a = 0.0
	var g := TextureRect.new()
	g.texture = tex
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_SCALE
	fx_layer.add_child(g)
	g.global_position = from_rect.position
	g.size = from_rect.size
	g.pivot_offset = g.size / 2.0
	var to := dest.get_global_rect()
	var tw := g.create_tween().set_parallel(true)
	var d := Settings.t(0.42)
	tw.tween_property(g, "global_position", to.position, d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(g, "size", tex.get_size(), d)
	tw.tween_property(g, "pivot_offset", tex.get_size() / 2.0, d)
	tw.tween_property(g, "rotation", TAU, d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func():
		g.queue_free()
		if is_instance_valid(dest):
			dest.face.modulate.a = 1.0
			dest.trigger()
			Fx.burst(fx_layer, to.get_center(), Pal.GOLD_LIGHT, 10, 60)
			Sfx.play("clack", 1.3, -6.0))


## La tiza se usa al toque: la carta sube y se deshace en polvo de tiza.
func _chalk_away(tex: Texture2D, from_rect: Rect2) -> void:
	var g := TextureRect.new()
	g.texture = tex
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_SCALE
	fx_layer.add_child(g)
	g.global_position = from_rect.position
	g.size = from_rect.size
	var tw := g.create_tween().set_parallel(true)
	tw.tween_property(g, "global_position:y", from_rect.position.y - 30, Settings.t(0.4)).set_ease(Tween.EASE_OUT)
	tw.tween_property(g, "modulate:a", 0.0, Settings.t(0.4)).set_delay(Settings.t(0.1))
	tw.chain().tween_callback(g.queue_free)
	for k in 3:
		Fx.burst(fx_layer, from_rect.get_center() + Vector2(randf_range(-20, 20), randf_range(-30, 10)), Pal.CHALK, 10, 50)


func _on_reroll() -> void:
	if shop.reroll():
		Sfx.play("shuffle")
		_refresh()
		for i in _slots.size():
			if shop.offers[i]["kind"] != "sobre":
				UI.pop(_slots[i], 1.1)
	else:
		Sfx.play("error")


func _on_amuleto(index: int, button: int) -> void:
	if button != MOUSE_BUTTON_LEFT:
		return
	var am := run.amuletos[index]
	if _sell_pending != index:
		_sell_pending = index
		_msg(Lang.t("Clic de nuevo en %s para venderlo por %s.") % [am.display_name, UI.money_text(Shop.sell_value(am))])
		Sfx.play("pick")
		return
	_sell_pending = -1
	shop.sell(index)
	Sfx.play("money")
	_msg(Lang.t("Vendiste %s.") % am.display_name)
	_refresh()


func _on_consumable(index: int, button: int) -> void:
	_sell_pending = -1
	var id: String = run.consumables[index]
	if button == MOUSE_BUTTON_RIGHT:
		shop.sell_consumable(index)
		Sfx.play("money")
		_msg(Lang.t("Vendiste %s por $1.") % Estampitas.display_name(id))
		_refresh()
		return
	if Estampitas.DEFS[id]["max"] == 0:
		var err := run.use_consumable(index, [] as Array[Tile], false)
		if err == "":
			Sfx.play("estampita")
			Profile.on_estampita_used()
			_msg(Lang.t("Usaste %s.") % Estampitas.display_name(id))
			_refresh()
			return
	_msg(Touch.hint("Esta estampita se usa durante una ronda (clic derecho: vender por $1).", "Esta estampita se usa durante una ronda (mantenela apretada: vender por $1)."), true)


# ---------------------------------------------------------------- sobre

func _open_pack(sobre_id: String, choices: Array[Dictionary]) -> void:
	Sfx.play("pack")
	_overlay = ColorRect.new()
	(_overlay as ColorRect).color = Color(Pal.INK, 0.8)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(v)
	var title := UI.label(Shop.SOBRES[sobre_id]["name"], UI.BIG, Pal.ORANGE, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_outline_color", Pal.INK)
	title.add_theme_constant_override("outline_size", 4)
	v.add_child(title)
	v.add_child(UI.label("Elegí una", UI.SMALL, Pal.CHALK_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	v.add_child(row)
	for k in choices.size():
		var choice: Dictionary = choices[k]
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		var holder := CenterContainer.new()
		holder.custom_minimum_size = Vector2(PixelArt.CARD_W * CARD_SCALE, (PixelArt.CARD_H + 2) * CARD_SCALE)
		var card := CardView.new()
		match choice["kind"]:
			"tile":
				card.setup_tile(choice["tile"], CARD_SCALE)
			"estampita":
				card.setup_estampita(choice["id"], CARD_SCALE)
			"tiza":
				card.setup_tiza(choice["jugada"], run.levels, CARD_SCALE)
		holder.add_child(card)
		col.add_child(holder)
		var name_label := UI.label(card.title, UI.SMALL, card.title_color, HORIZONTAL_ALIGNMENT_CENTER)
		name_label.custom_minimum_size = Vector2(96, 0)
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(name_label)
		var b := UI.button("Elegir", Pal.CHIPS)
		col.add_child(b)
		var pick := func(): _take_choice(choice, holder.get_global_rect().get_center())
		b.pressed.connect(pick)
		card.pressed.connect(func(_c, btn):
			if btn == MOUSE_BUTTON_LEFT:
				pick.call())
		row.add_child(col)
		# Las cartas se dan vuelta una por una
		card.scale = Vector2(0, 1)
		card.pivot_offset = card.size / 2.0
		var tw := card.create_tween()
		tw.tween_interval(Settings.t(0.15 + k * 0.15))
		tw.tween_callback(func(): Sfx.play("deal", 1.0 + k * 0.1))
		tw.tween_property(card, "scale", Vector2.ONE, Settings.t(0.18)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var skip := UI.button("Saltar", Pal.GRAY_DARK)
	skip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	skip.pressed.connect(_close_overlay)
	v.add_child(skip)


func _take_choice(choice: Dictionary, pos: Vector2) -> void:
	var err := shop.take_choice(choice)
	if err != "":
		Sfx.play("error")
		_msg(err, true)
		return
	Sfx.play("estampita" if choice["kind"] != "tile" else "buy")
	Fx.burst(fx_layer, pos, Pal.GOLD_LIGHT, 24, 110)
	_close_overlay()
	match choice["kind"]:
		"tile":
			var t: Tile = choice["tile"]
			_msg(Lang.t("[%d|%d] se suma a tu colección.") % [t.a, t.b])
		"estampita":
			_msg(Lang.t("Guardaste %s.") % Estampitas.display_name(choice["id"]))
		"tiza":
			_msg(Lang.t("%s sube al nivel %d.") % [Scoring.NAMES[choice["jugada"]], run.levels[choice["jugada"]]])
	_refresh()


func _close_overlay() -> void:
	if _overlay:
		_overlay.queue_free()
		_overlay = null


# ---------------------------------------------------------------- colección

func _show_collection() -> void:
	_close_overlay()
	_overlay = ColorRect.new()
	(_overlay as ColorRect).color = Color(Pal.INK, 0.85)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.FELT_DARK, 10))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	v.add_child(UI.label(Lang.t("Tu colección: %d fichas") % run.collection.size(), UI.SMALL, Pal.GOLD_LIGHT,
			HORIZONTAL_ALIGNMENT_CENTER))
	var grid := GridContainer.new()
	grid.columns = 16
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	var sorted := run.collection.duplicate()
	sorted.sort_custom(func(x: Tile, y: Tile): return x.a < y.a or (x.a == y.a and x.b < y.b))
	for t in sorted:
		var view := TileView.new().setup(t, false, -1, true)
		grid.add_child(view)
	v.add_child(grid)
	v.add_child(HSeparator.new())
	var info := HBoxContainer.new()
	info.add_theme_constant_override("separation", 6)
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(info)
	info.add_child(CardView.new().setup_juego(run.juego, false))
	var col := VBoxContainer.new()
	col.add_child(UI.label(Juegos.DEFS[run.juego]["name"], UI.SMALL, Pal.GOLD_LIGHT))
	col.add_child(UI.label(Lang.t("Apuesta %d: %s") % [run.apuesta, Apuestas.display_name(run.apuesta)], UI.SMALL,
			Color(Apuestas.DEFS[run.apuesta - 1]["color"]).lightened(0.25)))
	col.add_child(UI.label(Lang.t("Pactos firmados: %d") % run.pactos.size() if not run.pactos.is_empty()
			else "Sin pactos (se ofrecen al vencer a un Capo)", UI.SMALL, Pal.CHALK_DIM))
	info.add_child(col)
	for id in run.pactos:
		info.add_child(CardView.new().setup_pacto(id))
	var close := UI.button("Cerrar", Pal.ORANGE)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(_close_overlay)
	v.add_child(close)


func _unhandled_input(event: InputEvent) -> void:
	if _overlay and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close_overlay()
		get_viewport().set_input_as_handled()
