class_name RoundScreen
extends Control
## Pantalla de una ronda: pizarra con el rival y el cálculo a la izquierda, amuletos arriba,
## la mesa de paño al centro y la mano sobre un atril de madera.
##
## Controles:
##   Clic izquierdo en una ficha: elegirla para jugar (otra vez: quitarla, junto con las siguientes)
##   Clic derecho: marcarla (para descartar o para usar una estampita)
##   Enter/Espacio: jugar - Retroceso: quitar la última - A/D o </>: elegir extremo - Esc: limpiar

signal round_finished(won: bool)

const LEFT_W := 150.0
const RIGHT_X := 158.0
## Ancho de la mesa: crece en pantallas anchas (ver UI.W).
var RIGHT_W: float = UI.W - 162.0
const TABLE_Y := 62.0
const TABLE_H := 154.0
const HAND_Y := 238.0

var run: RunState
var rs: RoundState
var staged: Array[Placement] = []
var marked: Array[Tile] = []
var pending: Tile = null
var busy := false

var _preview: PlayResult
var _shown_score := -1  ## puntaje en pantalla durante la animación (-1: el real)
var _intro_done := false
var chain_view: ChainView
var hand_layer: Control
var card_bar: CardBar
var fx_layer: Control
var pozo_view: Control
var lbl_mesa: Label
var lbl_rival: Label
var lbl_rule: Label
var portrait: TextureRect
var lbl_target: Label
var lbl_score: Label
var score_bar: ProgressBar
var lbl_jugada: Label
var lbl_chips: Label
var lbl_mult: Label
var chips_box: Control
var mult_box: Control
var lbl_turns: Label
var lbl_discards: Label
var lbl_money: Label
var lbl_pozo: Label
var lbl_msg: Label
var btn_play: Button
var btn_discard: Button
var btn_undo: Button
var btn_pass: Button
var _hand_views: Dictionary = {}  # Tile -> TileView
## El Capo que habla (null en rondas sin Capo).
var talk: CapoTalk
var _idle := 0.0
var _idle_next := 18.0
var _known_hand: Array = []
var _plays_overlay: Control


func setup(p_run: RunState) -> RoundScreen:
	run = p_run
	return self


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rs = run.start_round()
	rs.auto_capo_turn = false  # lo que hace el Capo se anima después de cada jugada
	_build()
	_refresh()
	_deal_in()
	if rs.capo:
		_capo_intro()
	else:
		if Profile.show_help():
			_msg(Touch.hint("Clic: elegir ficha - Clic derecho: marcar para descartar", "Tocá: elegir ficha - Mantené apretada: marcar para descartar"))
		_tip("descartar" if not Tips.pending("jugar") else "jugar")


# ---------------------------------------------------------------- construcción

func _build() -> void:
	_build_board()
	card_bar = CardBar.new().setup(run, RIGHT_W)
	card_bar.position = Vector2(RIGHT_X, 4)
	card_bar.consumable_pressed.connect(_on_consumable)
	add_child(card_bar)

	var table := PanelContainer.new()
	table.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.FELT, 6))
	table.position = Vector2(RIGHT_X, TABLE_Y)
	table.size = Vector2(RIGHT_W, TABLE_H)
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(table)
	var felt := TextureRect.new()
	felt.texture = PixelArt.felt_texture()
	felt.stretch_mode = TextureRect.STRETCH_TILE
	felt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	felt.position = Vector2(RIGHT_X + 5, TABLE_Y + 5)
	felt.size = Vector2(RIGHT_W - 10, TABLE_H - 10)
	felt.modulate = Color(1, 1, 1, 0.9)
	add_child(felt)
	# Luz de lámpara sobre el paño
	var glow := TextureRect.new()
	glow.texture = _glow_texture()
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.position = felt.position
	glow.size = felt.size
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(glow)

	chain_view = ChainView.new()
	chain_view.position = Vector2(RIGHT_X + 6, TABLE_Y + 6)
	chain_view.size = Vector2(RIGHT_W - 12, TABLE_H - 24)
	chain_view.end_chosen.connect(_on_end_chosen)
	add_child(chain_view)

	lbl_msg = UI.label("", UI.SMALL, Pal.CHALK, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_msg.position = Vector2(RIGHT_X + 8, TABLE_Y + TABLE_H - 22)
	lbl_msg.size = Vector2(RIGHT_W - 80, 14)
	lbl_msg.clip_text = true
	add_child(lbl_msg)

	# Pozo: pila de fichas boca abajo en la esquina de la mesa
	pozo_view = Control.new()
	pozo_view.position = Vector2(RIGHT_X + RIGHT_W - 40, TABLE_Y + TABLE_H - 54)
	pozo_view.size = Vector2(30, 46)
	pozo_view.mouse_filter = Control.MOUSE_FILTER_STOP
	pozo_view.tooltip_text = "Pozo: clic para ver todas tus fichas"
	pozo_view.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pozo_view.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_show_pozo())
	add_child(pozo_view)
	for i in 3:
		var back := TextureRect.new()
		back.texture = PixelArt.tile_back(false)
		back.position = Vector2(2 + i, -i * 2 + 4)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pozo_view.add_child(back)
	lbl_pozo = UI.label("", UI.SMALL, Pal.CHALK, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_pozo.add_theme_color_override("font_outline_color", Pal.INK)
	lbl_pozo.add_theme_constant_override("outline_size", 3)
	lbl_pozo.position = Vector2(-4, 16)
	lbl_pozo.size = Vector2(36, 14)
	pozo_view.add_child(lbl_pozo)

	# Atril de la mano
	var rack := TextureRect.new()
	rack.texture = PixelArt.rack_texture(int(RIGHT_W - 40))
	rack.position = Vector2(RIGHT_X + 20, HAND_Y + 40)
	rack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rack)
	hand_layer = Control.new()
	hand_layer.position = Vector2(RIGHT_X, HAND_Y)
	hand_layer.size = Vector2(RIGHT_W, 50)
	hand_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hand_layer)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 6)
	buttons.position = Vector2(RIGHT_X, 322)
	buttons.size = Vector2(RIGHT_W, 30)
	add_child(buttons)
	btn_undo = UI.button("Deshacer", Pal.GRAY_DARK)
	btn_undo.pressed.connect(_undo)
	btn_play = UI.button("Jugar", Pal.CHIPS)
	btn_play.pressed.connect(_play)
	btn_discard = UI.button("Descartar", Pal.MULT)
	btn_discard.pressed.connect(_discard)
	btn_pass = UI.button("Pasar turno", Pal.ORANGE)
	btn_pass.pressed.connect(_pass)
	for b in [btn_undo, btn_play, btn_discard, btn_pass]:
		b.custom_minimum_size = Vector2(96, 26)
		buttons.add_child(b)

	var hint := UI.label(Touch.hint("Clic: jugar - Clic der.: marcar - Enter: confirmar - Esc: menú", "Tocá: jugar - Mantené: marcar - Atrás: menú"), UI.SMALL,
			Color(Pal.CHALK, 0.4), HORIZONTAL_ALIGNMENT_CENTER)
	hint.position = Vector2(RIGHT_X, 302)
	hint.size = Vector2(RIGHT_W, 14)
	hint.visible = Profile.show_help()
	add_child(hint)

	fx_layer = Control.new()
	fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx_layer)

	if rs.capo and CapoFrases.has_capo(rs.capo.id):
		talk = CapoTalk.new().setup(rs.capo.id)
		talk.position = Vector2(RIGHT_X + 8, TABLE_Y + 6)
		add_child(talk)


## Pizarra izquierda: rival, objetivo, puntaje, cálculo de la jugada, turnos, descartes y dinero.
func _build_board() -> void:
	var board := PanelContainer.new()
	board.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.SLATE, 8))
	board.position = Vector2(4, 4)
	board.size = Vector2(LEFT_W, 352)
	add_child(board)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	board.add_child(v)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 4)
	var pframe := PanelContainer.new()
	pframe.add_theme_stylebox_override("panel", PixelArt.panel_style(Pal.SMOKE.darkened(0.3), Pal.INK, 0, 1))
	portrait = TextureRect.new()
	portrait.texture = PixelArt.icon(Icons.rival_icon_id(run))
	portrait.custom_minimum_size = Vector2(24, 24)
	pframe.add_child(portrait)
	head.add_child(pframe)
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", -2)
	lbl_mesa = UI.label("", UI.SMALL, Pal.CHALK_DIM)
	names.add_child(lbl_mesa)
	lbl_rival = UI.label("", UI.SMALL, Pal.NEON_PINK if run.is_capo_round() else Pal.GOLD_LIGHT)
	names.add_child(lbl_rival)
	head.add_child(names)
	v.add_child(head)

	lbl_rule = UI.label("", UI.SMALL, Pal.MULT_LIGHT)
	lbl_rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_rule.custom_minimum_size = Vector2(LEFT_W - 18, 0)
	v.add_child(lbl_rule)

	v.add_child(HSeparator.new())
	var target_row := HBoxContainer.new()
	target_row.add_child(UI.label("Objetivo", UI.SMALL, Pal.CHALK_DIM))
	lbl_target = UI.label("", UI.SMALL, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT)
	lbl_target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	target_row.add_child(lbl_target)
	v.add_child(target_row)
	lbl_score = UI.label("0", UI.BIG, Pal.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(lbl_score)
	score_bar = ProgressBar.new()
	score_bar.show_percentage = false
	score_bar.custom_minimum_size = Vector2(0, 5)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Pal.INK
	var fill := StyleBoxFlat.new()
	fill.bg_color = Pal.GOLD
	score_bar.add_theme_stylebox_override("background", bg)
	score_bar.add_theme_stylebox_override("fill", fill)
	v.add_child(score_bar)

	v.add_child(HSeparator.new())
	lbl_jugada = UI.label("", UI.SMALL, Pal.CHALK, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(lbl_jugada)
	var calc := HBoxContainer.new()
	calc.add_theme_constant_override("separation", 2)
	calc.alignment = BoxContainer.ALIGNMENT_CENTER
	chips_box = UI.panel(Pal.CHIPS, 2, Pal.INK, 2)
	chips_box.custom_minimum_size = Vector2(58, 0)
	lbl_chips = UI.label("0", UI.BIG, Pal.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	chips_box.add_child(lbl_chips)
	mult_box = UI.panel(Pal.MULT, 2, Pal.INK, 2)
	mult_box.custom_minimum_size = Vector2(58, 0)
	lbl_mult = UI.label("0", UI.BIG, Pal.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	mult_box.add_child(lbl_mult)
	calc.add_child(chips_box)
	calc.add_child(UI.label("x", UI.SMALL, Pal.MULT_LIGHT))
	calc.add_child(mult_box)
	v.add_child(calc)

	v.add_child(HSeparator.new())
	var counters := HBoxContainer.new()
	counters.add_theme_constant_override("separation", 3)
	lbl_turns = _counter(counters, "Turnos", Pal.CHIPS_LIGHT)
	lbl_discards = _counter(counters, "Descartes", Pal.MULT_LIGHT)
	v.add_child(counters)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var btn_plays := UI.button("Ver jugadas", Pal.GRAY_DARK)
	btn_plays.pressed.connect(_show_plays)
	btn_plays.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(btn_plays)
	row.add_child(UI.menu_button())
	v.add_child(row)
	lbl_money = UI.label("", UI.BIG, Pal.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(lbl_money)
	v.add_child(UI.label(Lang.t("Semilla %s") % run.seed_text, UI.SMALL, Color(Pal.CHALK, 0.3), HORIZONTAL_ALIGNMENT_CENTER))


func _show_plays() -> void:
	if busy:
		return
	_plays_overlay = UI.jugadas_overlay(run.levels, func(): pass)
	_plays_overlay.tree_exited.connect(func():
		busy = false
		_plays_overlay = null)
	busy = true
	add_child(_plays_overlay)


## Todas las fichas de la colección: las que siguen en el pozo se ven normales,
## las de tu mano marcadas y las que ya están en la mesa, oscurecidas.
func _show_pozo() -> void:
	if busy:
		return
	Sfx.play("deal", 1.1)
	var overlay := ColorRect.new()
	overlay.color = Color(Pal.INK, 0.85)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.SLATE, 10))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	v.add_child(UI.label("Tus fichas", UI.BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
	var tiles := run.collection.duplicate()
	tiles.sort_custom(func(x: Tile, y: Tile): return x.a < y.a or (x.a == y.a and x.b < y.b))
	var grid := GridContainer.new()
	grid.columns = 14 if tiles.size() <= 28 else 19
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	for t in tiles:
		var cell := Control.new()
		cell.custom_minimum_size = Vector2(22, 46)
		var tex := TextureRect.new()
		tex.texture = PixelArt.tile(t.a, t.b, t.enhancement, false)
		cell.add_child(tex)
		if rs.hand.has(t):
			var mark := ColorRect.new()
			mark.color = Pal.GOLD
			mark.position = Vector2(3, 44)
			mark.size = Vector2(16, 2)
			cell.add_child(mark)
		elif not rs.pozo.tiles.has(t):
			tex.modulate = Color(0.32, 0.32, 0.36)
		grid.add_child(cell)
	v.add_child(grid)
	var in_play := tiles.size() - rs.pozo.size() - rs.hand.size()
	var legend := UI.label(Lang.t("En el pozo: %d   En tu mano: %d (marcadas)   Ya jugadas: %d (oscuras)")
			% [rs.pozo.size(), rs.hand.size(), in_play], UI.SMALL, Pal.CHALK_DIM, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(legend)
	var close := UI.button("Cerrar", Pal.ORANGE)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(close)
	_plays_overlay = overlay
	overlay.tree_exited.connect(func():
		busy = false
		_plays_overlay = null)
	close.pressed.connect(overlay.queue_free)
	overlay.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			overlay.queue_free())
	busy = true
	add_child(overlay)


func _counter(parent: Container, title: String, color: Color) -> Label:
	var p := UI.panel(Pal.SLATE_LIGHT, 2, Pal.INK, 1)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -4)
	v.add_child(UI.label(title, UI.SMALL, Pal.CHALK_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var l := UI.label("", UI.BIG, color, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(l)
	p.add_child(v)
	parent.add_child(p)
	return l


static func _glow_texture() -> Texture2D:
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.2)
	g.fill_to = Vector2(1.1, 1.0)
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.85, 0.5, 0.16))
	grad.set_color(1, Color(0, 0, 0, 0.35))
	g.gradient = grad
	g.width = 120
	g.height = 40
	return g


# ---------------------------------------------------------------- estado - pantalla

func _refresh() -> void:
	lbl_mesa.text = run.mesa_label()
	lbl_rival.text = run.rival_name()
	lbl_rule.text = rs.capo.description if rs.capo else ""
	lbl_rule.visible = rs.capo != null
	lbl_target.text = UI.format_number(rs.target)
	# Mientras se anima una jugada, el puntaje mostrado es el de antes: lo actualiza la cuenta
	var shown := _shown_score if busy and _shown_score >= 0 else rs.score
	lbl_score.text = UI.format_number(shown)
	score_bar.max_value = rs.target
	score_bar.value = mini(shown, rs.target)
	lbl_turns.text = str(rs.turns_left)
	lbl_discards.text = str(rs.discards_left)
	lbl_money.text = UI.money_text(run.money + rs.money_earned)
	lbl_pozo.text = str(rs.pozo.size())

	_preview = null
	if staged.is_empty():
		lbl_jugada.text = "Elegí fichas"
		lbl_jugada.add_theme_color_override("font_color", Pal.CHALK_DIM)
		lbl_chips.text = "0"
		lbl_mult.text = "0"
		chain_view.show_chain(rs.chain)
	else:
		_preview = rs.preview(staged)
		if _preview.valid:
			var j := _preview.jugada
			var level: int = run.levels.get(j, 1)
			var base := Scoring.base_values(j, level)
			lbl_jugada.text = Scoring.NAMES[j] + (Lang.t(" nv.%d") % level if level > 1 else "")
			lbl_jugada.add_theme_color_override("font_color", Pal.GOLD_LIGHT)
			lbl_chips.text = str(base.x)
			lbl_mult.text = str(base.y)
			chain_view.show_chain(_preview.chain_after, staged.map(func(p): return p.tile))
		else:
			lbl_jugada.text = "Jugada inválida"
			lbl_jugada.add_theme_color_override("font_color", Pal.MULT_LIGHT)
			chain_view.show_chain(_current_chain(), staged.map(func(p): return p.tile))
			_msg(_preview.error, true)

	_refresh_hand()
	btn_play.disabled = busy or staged.is_empty() or (_preview != null and not _preview.valid)
	btn_undo.disabled = busy or (staged.is_empty() and pending == null)
	btn_discard.text = Lang.t("Descartar %d") % rs.discards_left
	btn_discard.disabled = busy or marked.is_empty() or rs.discards_left <= 0
	btn_pass.visible = not busy and staged.is_empty() and not rs.has_valid_play()
	btn_undo.visible = not btn_pass.visible


func _sorted_hand() -> Array:
	var sorted := rs.hand.duplicate()
	# Las boca abajo van al final: si se ordenaran, su lugar delataría qué ficha son
	var down := func(t: Tile) -> int: return 1 if rs.face_down.has(t) else 0
	sorted.sort_custom(func(x: Tile, y: Tile):
		if down.call(x) != down.call(y):
			return down.call(x) < down.call(y)
		return x.a < y.a or (x.a == y.a and x.b < y.b))
	return sorted


func _refresh_hand() -> void:
	for c in hand_layer.get_children():
		c.queue_free()
	_hand_views.clear()
	var sorted := _sorted_hand()
	var chain := _current_chain()
	var sides := rs.allowed_sides()
	var gap := 6.0
	var total_w := sorted.size() * TileView.SHORT + maxf(0, sorted.size() - 1) * gap
	var x := roundf((RIGHT_W - total_w) / 2.0)
	for t in sorted:
		var view := TileView.new().setup(t, false, -1, not busy)
		view.position = Vector2(x, 0)
		view.bob = true
		var idx := _staged_index(t)
		if idx >= 0:
			view.state = TileView.State.STAGED
			view.order = idx + 1
		elif t == pending:
			view.state = TileView.State.STAGED
		elif marked.has(t):
			view.state = TileView.State.MARKED
		if idx < 0 and t != pending and not busy:
			var fits := chain.is_empty()
			for s in sides:
				fits = fits or chain.can_place(t, s)
			view.playable = fits and staged.size() < rs.max_tiles
		if rs.capo and rs.capo.is_debuffed(t) and not rs.face_down.has(t):
			view.set_debuffed(true)
		if rs.face_down.has(t) and idx < 0:
			view.set_face_down(true)
		if rs.locked.has(t):
			view.set_locked(true)
		view.clicked.connect(_on_tile_clicked)
		view.draggable = not busy
		view.drag_started.connect(_on_drag_start)
		view.drag_ended.connect(_on_drag_end)
		hand_layer.add_child(view)
		_hand_views[t] = view
		x += TileView.SHORT + gap


## Las fichas nuevas de la mano llegan volando desde el pozo.
func _deal_in() -> void:
	var from := pozo_view.get_global_rect().get_center() - Vector2(TileView.SHORT, TileView.LONG) / 2.0
	var i := 0
	for t in _sorted_hand():
		if _known_hand.has(t):
			continue
		var view: TileView = _hand_views.get(t)
		if view:
			view.fly_from(from, 0.28, i * 0.05)
			get_tree().create_timer(Settings.t(i * 0.05 + 0.2)).timeout.connect(func(): Sfx.play("deal", 1.0 + i * 0.03, -4.0))
			i += 1
	_known_hand = rs.hand.duplicate()


func _msg(text: String, warn: bool = false) -> void:
	lbl_msg.text = text
	lbl_msg.add_theme_color_override("font_color", Pal.MULT_LIGHT if warn else Color(Pal.CHALK, 0.75))
	if warn:
		UI.pop(lbl_msg, 1.1)


## Presentación del Capo: cartel con su retrato y su regla.
func _capo_intro() -> void:
	busy = true
	Sfx.play("capo")
	var banner := UI.panel(Pal.CHARCOAL, 10, Pal.NEON_PINK, 3)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var pic := TextureRect.new()
	pic.texture = PixelArt.icon(rs.capo.id)
	pic.custom_minimum_size = Vector2(48, 48)
	pic.stretch_mode = TextureRect.STRETCH_SCALE
	h.add_child(pic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.add_child(UI.label("SE SIENTA EL CAPO", UI.SMALL, Pal.CHALK_DIM))
	v.add_child(UI.label(rs.capo.display_name, UI.BIG, Pal.NEON_PINK))
	var rule := UI.label(rs.capo.description, UI.SMALL, Pal.CHALK)
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule.custom_minimum_size = Vector2(220, 0)
	v.add_child(rule)
	h.add_child(v)
	banner.add_child(h)
	fx_layer.add_child(banner)
	banner.reset_size()
	banner.position = Vector2(RIGHT_X + (RIGHT_W - banner.size.x) / 2.0, TABLE_Y + 30).round()
	banner.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(banner, "modulate:a", 1.0, Settings.t(0.2))
	tw.tween_interval(Settings.t(2.0))
	tw.tween_property(banner, "modulate:a", 0.0, Settings.t(0.3))
	tw.tween_callback(banner.queue_free)
	UI.pop(banner, 1.2, 0.3)
	Fx.shake(2.0, 0.3)
	await tw.finished
	busy = false
	_refresh()
	if Profile.show_help():
		_msg("La regla del Capo está en la pizarra.")
	if talk:
		talk.say_moment("intro")
	busy = true
	await _capo_act()
	busy = false
	_refresh()
	_tip("capo")


func _tip(id: String) -> void:
	Tips.show(fx_layer, id, Vector2(RIGHT_X + RIGHT_W / 2.0, 3), RIGHT_W - 22)


# ---------------------------------------------------------------- interacción

func _staged_index(t: Tile) -> int:
	for i in staged.size():
		if staged[i].tile == t:
			return i
	return -1


## La mesa como quedaría con las fichas ya elegidas. Se simula aparte de la validación:
## un Capo como La Duquesa invalida jugar 1 sola ficha, pero la segunda igual tiene que encajar
## en la punta que dejó la primera.
func _current_chain() -> Chain:
	var c := rs.chain.clone()
	for p in staged:
		if c.is_empty() or c.can_place(p.tile, p.side):
			c.place(p.tile, p.side)
	return c


func _on_tile_clicked(view: TileView, button: int) -> void:
	if busy:
		return
	var t := view.tile
	_idle = 0.0
	if rs.locked.has(t):
		_msg(Lang.t("%s: esa ficha tiene candado este turno.") % rs.capo.display_name, true)
		Sfx.play("error")
		view.shake()
		return
	if button == MOUSE_BUTTON_RIGHT:
		if _staged_index(t) >= 0:
			return
		if marked.has(t):
			marked.erase(t)
			Sfx.play("unpick", 0.8)
		elif marked.size() >= RoundState.MAX_DISCARD:
			_msg(Lang.t("Podés marcar hasta %d fichas a la vez.") % RoundState.MAX_DISCARD, true)
			Sfx.play("error")
			return
		else:
			marked.append(t)
			Sfx.play("pick", 0.8)
		_cancel_pending()
		_refresh()
		return
	if button != MOUSE_BUTTON_LEFT:
		return

	var idx := _staged_index(t)
	if idx >= 0:
		staged.resize(idx)
		_cancel_pending()
		Sfx.play("unpick")
		_refresh()
		return
	if t == pending:
		_cancel_pending()
		_refresh()
		return
	marked.erase(t)
	if staged.size() >= rs.max_tiles:
		_msg(Lang.t("Máximo %d fichas por turno.") % rs.max_tiles, true)
		Sfx.play("error")
		return
	var chain := _current_chain()
	var sides := rs.allowed_sides()
	if chain.is_empty():
		_stage(t, sides[sides.size() - 1])
		return
	var fits_left := sides.has(Chain.Side.LEFT) and chain.can_place(t, Chain.Side.LEFT)
	var fits_right := sides.has(Chain.Side.RIGHT) and chain.can_place(t, Chain.Side.RIGHT)
	if not fits_left and not fits_right:
		if chain.fits_anywhere(t):
			_msg(Lang.t("%s: solo se puede jugar a la derecha.") % rs.capo.display_name, true)
		elif rs.face_down.has(t):
			_msg("Esa ficha no encaja (estaba boca abajo).", true)
		else:
			_msg(Lang.t("[%d|%d] no encaja: los extremos son %d y %d.") % [t.a, t.b, chain.left_end, chain.right_end], true)
		Sfx.play("error")
		view.shake()
		return
	if fits_left and fits_right and chain.left_end != chain.right_end:
		pending = t
		Sfx.play("pick", 1.2)
		_refresh()
		chain_view.show_end_choice(true)
		_msg("¿En qué extremo? Usá < / > o las teclas A / D." if Profile.show_help() else "¿En qué extremo?")
		return
	_stage(t, Chain.Side.LEFT if fits_left and not fits_right else Chain.Side.RIGHT)


func _stage(t: Tile, side: int) -> void:
	staged.append(Placement.new(t, side))
	_cancel_pending()
	Sfx.play("pick", 1.0 + staged.size() * 0.08)
	_refresh()
	if _preview and _preview.valid:
		_tip("jugada")
		if Profile.show_help():
			_msg(Lang.t("Enter para jugar - podés sumar hasta %d fichas") % rs.max_tiles)
		else:
			_msg("")
		UI.pop(lbl_jugada, 1.15)
		var v := chain_view.view_for(t)
		if v:
			Sfx.play("clack", 1.2, -6.0)


func _cancel_pending() -> void:
	pending = null
	chain_view.show_end_choice(false)


func _on_end_chosen(side: int) -> void:
	if pending != null and not busy:
		_stage(pending, side)


func _undo() -> void:
	if busy:
		return
	if pending != null:
		_cancel_pending()
	elif not staged.is_empty():
		staged.pop_back()
		Sfx.play("unpick")
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if _plays_overlay and event.keycode == KEY_ESCAPE:
		_plays_overlay.queue_free()
		get_viewport().set_input_as_handled()
		return
	if busy:
		return
	match event.keycode:
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_play()
		KEY_BACKSPACE:
			_undo()
		KEY_A, KEY_LEFT:
			_on_end_chosen(Chain.Side.LEFT)
		KEY_D, KEY_RIGHT:
			_on_end_chosen(Chain.Side.RIGHT)
		KEY_ESCAPE:
			if staged.is_empty() and marked.is_empty() and pending == null:
				return  # deja pasar el Esc para abrir el menú de pausa
			staged.clear()
			marked.clear()
			_cancel_pending()
			_refresh()
		_:
			return
	get_viewport().set_input_as_handled()


func _discard() -> void:
	if busy or marked.is_empty():
		return
	var n := marked.size()
	if rs.discard(marked.duplicate()):
		marked.clear()
		_cancel_pending()
		staged.clear()
		Sfx.play("shuffle")
		_refresh()
		_deal_in()
		_msg(Lang.t("Devolviste %d ficha%s al fondo del pozo.") % [n, "" if n == 1 else "s"])
		_idle = 0.0
		if talk and not talk.is_talking() and randf() < 0.3:
			talk.say_moment("azar")


func _pass() -> void:
	if busy:
		return
	rs.pass_turn()
	Sfx.play("debuff")
	_msg("Pasaste el turno.", true)
	_refresh()
	if not rs.is_lost():
		busy = true
		rs.capo_turn()
		await _capo_act()
		busy = false
		_refresh()
	_check_end()


## Usar una estampita sobre las fichas marcadas.
func _on_consumable(index: int, button: int) -> void:
	if busy or button != MOUSE_BUTTON_LEFT:
		return
	var targets: Array[Tile] = marked.duplicate()
	var id: String = run.consumables[index]
	var err := run.use_consumable(index, targets)
	if err != "":
		_msg(err, true)
		Sfx.play("error")
		return
	Sfx.play("estampita")
	Profile.on_estampita_used()
	for t in targets:
		var view: TileView = _hand_views.get(t)
		if view:
			Fx.burst(fx_layer, view.get_global_rect().get_center(), Pal.GOLD_LIGHT, 16)
	marked.assign(marked.filter(func(t): return rs.hand.has(t)))
	staged.clear()
	_cancel_pending()
	card_bar.refresh()
	_refresh()
	_deal_in()
	_msg(Lang.t("Usaste %s.") % Estampitas.display_name(id))


# ---------------------------------------------------------------- jugar y animar

func _play() -> void:
	if busy or staged.is_empty():
		return
	var placements := staged.duplicate()
	var hand_positions := {}
	for p in placements:
		var hv: TileView = _hand_views.get(p.tile)
		if hv:
			hand_positions[p.tile] = hv.global_position
	var score_before := rs.score
	_shown_score = score_before
	var result := run.play(placements)
	if not result.valid:
		_msg(result.error, true)
		Sfx.play("error")
		return
	# Récord personal: solo cuenta si ya había un récord anterior (no en la primera jugada de la vida)
	var old_best := int(Profile.stats.get("best_play", 0))
	var record := old_best > 0 and result.total > old_best
	Profile.on_play(result, rs)
	Tips.close(get_tree())
	staged.clear()
	marked.assign(marked.filter(func(t): return rs.hand.has(t)))
	_cancel_pending()
	busy = true
	_refresh()
	# Las fichas viajan de la mano a la mesa
	for i in placements.size():
		var v := chain_view.view_for(placements[i].tile)
		if v and hand_positions.has(placements[i].tile):
			var from: Vector2 = hand_positions[placements[i].tile]
			if v.horizontal:
				from += Vector2(-10, 10)
			v.fly_from(from, 0.22, i * 0.07)
			get_tree().create_timer(Settings.t(0.2 + i * 0.07)).timeout.connect(func():
				Sfx.play("clack", 1.0 - i * 0.04)
				Fx.burst(fx_layer, v.get_global_rect().get_center(), Pal.IVORY, 6, 40))
	await _wait(0.3 + placements.size() * 0.07)
	await _animate(result, placements, score_before)
	if record:
		_record(result.total)
	_shown_score = -1
	busy = false
	_refresh()
	_deal_in()
	_idle = 0.0
	if talk and not rs.is_won():
		_react(result)
	if not rs.is_won() and not rs.is_lost():
		busy = true
		rs.capo_turn()
		await _capo_act()
		busy = false
		_refresh()
	_check_end()
	if not rs.is_won() and not rs.is_lost():
		_tip("objetivo")


func _step_position(step: Dictionary, result: PlayResult, placements: Array[Placement], i: int) -> Vector2:
	var tile_idx: int = step["tile"]
	var card_pos := card_bar.flash(step["source"])
	if tile_idx >= 0 and tile_idx < placements.size():
		var view := chain_view.view_for(placements[tile_idx].tile)
		if view:
			if step["kind"] != "debuff":
				view.blink()
			return view.get_global_rect().get_center() + Vector2(0, -22)
	if step["source"] == Scoring.NAMES[result.jugada] and i < 2:
		return (chips_box if step["kind"] == "chips" else mult_box).get_global_rect().get_center() + Vector2(0, -18)
	if card_pos != Vector2.ZERO:
		return card_pos + Vector2(0, 26)
	return lbl_jugada.get_global_rect().get_center() + Vector2(0, -12)


func _animate(result: PlayResult, placements: Array[Placement], score_before: int) -> void:
	lbl_score.text = UI.format_number(score_before)
	var level: int = run.levels.get(result.jugada, 1)
	lbl_jugada.text = Scoring.NAMES[result.jugada] + (Lang.t(" nv.%d") % level if level > 1 else "")
	lbl_jugada.add_theme_color_override("font_color", Pal.GOLD_LIGHT)
	UI.pop(lbl_jugada, 1.3)
	lbl_chips.text = "0"
	lbl_mult.text = "0"
	await _wait(0.2)

	var delay := 0.32
	var pitch := 1.0
	for i in result.steps.size():
		var step: Dictionary = result.steps[i]
		var pos := _step_position(step, result, placements, i)
		match step["kind"]:
			"chips":
				lbl_chips.text = UI.format_number(int(step["chips"]))
				UI.pop(chips_box, 1.15)
				Fx.float_text(fx_layer, "+%d" % int(step["amount"]), pos, Pal.CHIPS_LIGHT)
				Sfx.play("chips", pitch)
			"mult":
				lbl_mult.text = UI.fmt_mult(step["mult"])
				UI.pop(mult_box, 1.15)
				Fx.float_text(fx_layer, Lang.t("+%s Mult") % UI.fmt_mult(step["amount"]), pos, Pal.MULT_LIGHT)
				Sfx.play("mult", pitch)
			"xmult":
				lbl_mult.text = UI.fmt_mult(step["mult"])
				UI.pop(mult_box, 1.4, 0.3)
				Fx.float_text(fx_layer, Lang.t("x%s Mult") % UI.fmt_mult(step["amount"]), pos, Pal.MULT_LIGHT, UI.BIG)
				Fx.burst(fx_layer, mult_box.get_global_rect().get_center(), Pal.MULT_LIGHT, 14)
				Fx.shake(2.0, 0.15)
				Sfx.play("xmult", 0.9 + (pitch - 1.0) * 0.5)
			"money":
				Fx.float_text(fx_layer, "+$%d" % int(step["amount"]), pos, Pal.GOLD)
				Fx.burst(fx_layer, pos, Pal.GOLD, 8, 50)
				Sfx.play("money", pitch)
			"retrigger":
				Fx.float_text(fx_layer, "¡Otra vez!", pos, Pal.ORANGE)
				Sfx.play("pick", pitch * 1.3)
			"debuff":
				Fx.float_text(fx_layer, "Anulada", pos, Pal.GRAY_LIGHT)
				var tile_idx: int = step["tile"]
				if tile_idx >= 0 and tile_idx < placements.size():
					var view := chain_view.view_for(placements[tile_idx].tile)
					if view:
						view.set_debuffed(true)
						view.shake()
				Sfx.play("debuff")
		await _wait(delay)
		delay = maxf(0.11, delay * 0.9)
		pitch = minf(pitch * 1.045, 2.2)

	# Total de la jugada
	var center := chain_view.get_global_rect().get_center() + Vector2(0, -38)
	var crossed := score_before < rs.target and rs.score >= rs.target
	Fx.float_text(fx_layer, UI.format_number(result.total), center, Pal.GOLD_LIGHT, UI.BIG, 24)
	Sfx.play("total", 1.0)
	var tw := create_tween()
	tw.tween_method(func(v: float):
		_shown_score = int(v)
		lbl_score.text = UI.format_number(int(v))
		score_bar.value = minf(v, rs.target), float(score_before), float(rs.score), Settings.t(0.55)) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await tw.finished
	UI.pop(lbl_score, 1.3)
	if crossed:
		await _boom()
	await _wait(0.35)


## El momento en que una jugada supera el objetivo.
## Cartel de récord personal (la mejor jugada de todas tus partidas).
func _record(total: int) -> void:
	Sfx.play("money", 1.3)
	var pos := chain_view.get_global_rect().get_center() + Vector2(0, -44)
	var l := UI.label(Lang.t("¡NUEVO RÉCORD! %s") % UI.format_number(total), UI.BIG, Pal.GOLD_LIGHT,
			HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Pal.MULT_DARK)
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(l)
	l.reset_size()
	l.global_position = (pos - l.size / 2.0).round()
	l.pivot_offset = l.size / 2.0
	UI.pop(l, 1.5, 0.3)
	var tw := l.create_tween()
	tw.tween_interval(Settings.t(1.3))
	tw.tween_property(l, "modulate:a", 0.0, Settings.t(0.4))
	tw.tween_callback(l.queue_free)
	Fx.burst(fx_layer, pos, Pal.GOLD_LIGHT, 20, 110)


func _boom() -> void:
	Sfx.play("boom")
	Fx.shake(6.0, 0.45)
	var center := chain_view.get_global_rect().get_center()
	for c in [Pal.GOLD, Pal.GOLD_LIGHT, Pal.MULT_LIGHT, Pal.NEON_PINK]:
		Fx.burst(fx_layer, center + Vector2(randf_range(-60, 60), randf_range(-20, 20)), c, 24, 140)
	var flash := ColorRect.new()
	flash.color = Color(1, 0.95, 0.8, 0.5)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(flash)
	create_tween().tween_property(flash, "color:a", 0.0, Settings.t(0.35)).finished.connect(flash.queue_free)
	var l := UI.label("¡BOOM!", UI.BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Pal.MULT_DARK)
	l.add_theme_constant_override("outline_size", 6)
	fx_layer.add_child(l)
	l.reset_size()
	l.pivot_offset = l.size / 2.0
	l.position = (center - l.size / 2.0).round()
	l.scale = Vector2(4, 4)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2(2, 2), Settings.t(0.25)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(Settings.t(0.6))
	tw.tween_property(l, "modulate:a", 0.0, Settings.t(0.3))
	tw.tween_callback(l.queue_free)
	await _wait(0.9)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(Settings.t(seconds)).timeout


func _check_end() -> void:
	if rs.is_won():
		busy = true
		_refresh()
		_msg(Lang.t("¡Le ganaste a %s!") % run.rival_name())
		Sfx.play("win")
		await _wait(0.6)
		# Ganarle de una (con la primera jugada) tiene su propio comentario
		await _last_words("de_una" if rs.jugadas_played.size() == 1 and randf() < 0.7 else "gana")
		round_finished.emit(true)
	elif rs.is_lost():
		busy = true
		_refresh()
		_msg("Te quedaste sin turnos.", true)
		Sfx.play("lose")
		await _wait(1.2)
		await _last_words("pierde")
		round_finished.emit(false)


# ---------------------------------------------------------------- el Capo habla y mete mano

## Comentario del Capo después de una jugada: fuerte, cuando su regla muerde, o uno suelto.
func _react(result: PlayResult) -> void:
	var big := result.total >= rs.target * 0.4
	var bitten := false
	for step in result.steps:
		if step["kind"] == "debuff":
			bitten = true
	# Capos cuya regla pega en cada jugada aunque no anule fichas
	if rs.capo.id in ["la_heladera", "el_cobrador", "el_borracho", "el_doctor", "la_sombra", "el_sordo", "el_mozo"]:
		bitten = bitten or randf() < 0.4
	if big:
		talk.say_moment("grande")
	elif bitten and randf() < 0.75:
		talk.say_moment("habilidad")
	elif randf() < 0.45:
		talk.say_moment("jugada")


## Últimas palabras al terminar la ronda: espera a que el Capo termine (o a que hagas clic).
func _last_words(moment: String) -> void:
	if talk == null or not talk.say_moment(moment):
		return
	var limit := 10.0
	while talk.is_talking() and limit > 0.0:
		await get_tree().process_frame
		limit -= get_process_delta_time()


## Anima lo que el Capo hizo con las manos al empezar el turno (ver Capo.act).
func _capo_act() -> void:
	var a := rs.capo_action
	if a.is_empty():
		return
	rs.capo_action = {}
	var tiles: Array = a.get("tiles", [])
	var from_capo := talk.get_global_rect().position + Vector2(24, 24) if talk else Vector2(RIGHT_X + 30, TABLE_Y + 30)
	if talk:
		talk.say_moment("habilidad")
	Sfx.play("capo", 1.5, -10.0)
	await _wait(0.4)
	match a["kind"]:
		"steal", "swap":
			# Las fichas se van volando al pozo y llegan otras
			var to := pozo_view.get_global_rect().get_center()
			var i := 0
			for t in tiles:
				var hv: TileView = _hand_views.get(t)
				if hv:
					_ghost(hv.face.texture, hv.global_position, to, i * 0.08)
					hv.visible = false
					i += 1
			Sfx.play("shuffle", 1.2)
			await _wait(0.4)
			_refresh()
			_deal_in()
		"flip":
			_refresh()
			var i := 0
			for t in tiles:
				var hv: TileView = _hand_views.get(t)
				if hv:
					hv.set_face_down(false)
					hv.flip_to(true, 0.1 + i * 0.14)
					i += 1
			Fx.burst(fx_layer, hand_layer.get_global_rect().get_center(), Pal.NEON_PURPLE, 14, 70)
		"lock":
			_refresh()
			var i := 0
			for t in tiles:
				var hv: TileView = _hand_views.get(t)
				if hv:
					hv.set_locked(false)
					get_tree().create_timer(Settings.t(i * 0.15)).timeout.connect(func():
						if is_instance_valid(hv):
							hv.set_locked(true, true)
							Sfx.play("clack", 0.55))
					i += 1
		"brick":
			_refresh()
			var v := chain_view.view_for(tiles[0])
			if v:
				v.fly_from(from_capo, 0.3)
				get_tree().create_timer(Settings.t(0.28)).timeout.connect(func():
					Sfx.play("clack", 0.8)
					Fx.burst(fx_layer, v.get_global_rect().get_center(), Pal.ORANGE, 8, 50))
		"sweep":
			var v := chain_view.view_for(tiles[0])
			if v:
				var from := v.global_position
				var side_x := RIGHT_X - 30.0 if int(a.get("side", 0)) == Chain.Side.LEFT else UI.W + 20.0
				_ghost(v.face.texture, from, Vector2(side_x, from.y - 24), 0.0)
			Sfx.play("shuffle", 0.8)
			_refresh()
	await _wait(0.5)


## Copia de una ficha que se va volando de un lugar a otro y desaparece.
func _ghost(tex: Texture2D, from: Vector2, to: Vector2, delay: float) -> void:
	var g := TextureRect.new()
	g.texture = tex
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(g)
	g.global_position = from
	g.pivot_offset = tex.get_size() / 2.0
	var tw := g.create_tween().set_parallel(true)
	tw.tween_property(g, "global_position", to - tex.get_size() / 2.0, Settings.t(0.38)).set_delay(Settings.t(delay)) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(g, "rotation", randf_range(-1.2, 1.2), Settings.t(0.38)).set_delay(Settings.t(delay))
	tw.tween_property(g, "modulate:a", 0.0, Settings.t(0.2)).set_delay(Settings.t(delay + 0.22))
	tw.chain().tween_callback(g.queue_free)


## Charla suelta mientras pensás (y la ficha que estás arrastrando sigue al puntero).
func _process(delta: float) -> void:
	if _drag_ghost:
		_drag_ghost.global_position = (get_global_mouse_position() - _drag_offset).round()
		_update_drop_hint()
	if talk == null or busy or talk.is_talking() or _plays_overlay:
		return
	_idle += delta
	if _idle >= _idle_next:
		_idle = 0.0
		_idle_next = randf_range(14.0, 24.0)
		talk.say_moment("azar")


# ---------------------------------------------------------------- arrastrar fichas

var _drag_ghost: TextureRect
var _drag_hint: ColorRect
var _drag_offset := Vector2.ZERO


func _on_drag_start(view: TileView) -> void:
	if busy or rs.locked.has(view.tile):
		return
	_cancel_pending()
	_idle = 0.0
	_drag_offset = get_global_mouse_position() - view.global_position
	_drag_hint = ColorRect.new()
	_drag_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drag_hint.visible = false
	fx_layer.add_child(_drag_hint)
	_drag_ghost = TextureRect.new()
	_drag_ghost.texture = view.face.texture
	_drag_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drag_ghost.pivot_offset = view.face.texture.get_size() / 2.0
	_drag_ghost.rotation = 0.06
	fx_layer.add_child(_drag_ghost)
	_drag_ghost.global_position = view.global_position
	view.modulate.a = 0.3
	Sfx.play("pick", 1.15)


## Lado de la mesa donde caería la ficha (-1 si el puntero no está sobre la mesa).
func _drop_side(global_pos: Vector2) -> int:
	if not chain_view.get_global_rect().grow(8).has_point(global_pos):
		return -1
	var chain := _current_chain()
	if chain.is_empty():
		return Chain.Side.RIGHT
	var a := chain_view.view_for(chain.tiles[0])
	var b := chain_view.view_for(chain.tiles.back())
	var mid := chain_view.get_global_rect().get_center().x
	if a and b:
		mid = (a.get_global_rect().get_center().x + b.get_global_rect().get_center().x) / 2.0
	return Chain.Side.LEFT if global_pos.x < mid else Chain.Side.RIGHT


func _drop_fits(t: Tile, side: int) -> bool:
	var chain := _current_chain()
	return chain.is_empty() or (rs.allowed_sides().has(side) and chain.can_place(t, side))


## Resalta la mitad de la mesa donde caería: verde si encaja, rojo si no.
func _update_drop_hint() -> void:
	var side := _drop_side(get_global_mouse_position())
	_drag_hint.visible = side >= 0
	if side < 0:
		return
	var r := chain_view.get_global_rect()
	var mid := r.get_center().x
	var chain := _current_chain()
	if not chain.is_empty():
		var a := chain_view.view_for(chain.tiles[0])
		var b := chain_view.view_for(chain.tiles.back())
		if a and b:
			mid = (a.get_global_rect().get_center().x + b.get_global_rect().get_center().x) / 2.0
	var ghost_tile: Tile = null
	for v in _hand_views.values():
		if v.is_dragging():
			ghost_tile = v.tile
	var fits := ghost_tile != null and _drop_fits(ghost_tile, side)
	if chain.is_empty():
		_drag_hint.global_position = r.position
		_drag_hint.size = r.size
	elif side == Chain.Side.LEFT:
		_drag_hint.global_position = r.position
		_drag_hint.size = Vector2(mid - r.position.x, r.size.y)
	else:
		_drag_hint.global_position = Vector2(mid, r.position.y)
		_drag_hint.size = Vector2(r.end.x - mid, r.size.y)
	_drag_hint.color = Color(Pal.FELT_GLOW, 0.22) if fits else Color(Pal.MULT, 0.16)


func _on_drag_end(view: TileView, global_pos: Vector2) -> void:
	if _drag_ghost == null:
		return
	_drag_ghost.queue_free()
	_drag_ghost = null
	_drag_hint.queue_free()
	_drag_hint = null
	view.modulate.a = 1.0
	if busy:
		return
	var t := view.tile
	var side := _drop_side(global_pos)
	var idx := _staged_index(t)
	if side < 0:
		# Soltada fuera de la mesa: si estaba elegida, vuelve a la mano
		if idx >= 0:
			staged.resize(idx)
			Sfx.play("unpick")
			_refresh()
		return
	if idx >= 0:
		return
	marked.erase(t)
	if staged.size() >= rs.max_tiles:
		_msg(Lang.t("Máximo %d fichas por turno.") % rs.max_tiles, true)
		Sfx.play("error")
		_refresh()
		return
	var sides := rs.allowed_sides()
	if _current_chain().is_empty():
		_stage(t, sides[sides.size() - 1])
	elif _drop_fits(t, side):
		_stage(t, side)
	elif _drop_fits(t, 1 - side):
		_stage(t, 1 - side)
	else:
		_on_tile_clicked(view, MOUSE_BUTTON_LEFT)  # mismo aviso que con un clic
