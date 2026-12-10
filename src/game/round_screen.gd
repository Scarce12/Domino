class_name RoundScreen
extends Control
## Pantalla de una ronda: elegir fichas, ver la jugada, jugar con puntaje animado, descartar.
##
## Controles:
##   Clic izquierdo en una ficha: elegirla para jugar (otra vez: quitarla, junto con las siguientes)
##   Clic derecho: marcarla para descartar
##   Enter/Espacio: jugar · Retroceso: quitar la última · A/D o ◀/▶: elegir extremo · Esc: limpiar

signal round_finished(won: bool)

const RIGHT_X := 164.0
const RIGHT_W := 470.0

var run: RunState
var rs: RoundState
var staged: Array[Placement] = []
var marked: Array[Tile] = []
var pending: Tile = null
var busy := false

var _preview: PlayResult
var chain_view: ChainView
var hand_box: HBoxContainer
var amuleto_bar: AmuletoBar
var fx_layer: Control
var lbl_mesa: Label
var lbl_rival: Label
var lbl_target: Label
var lbl_score: Label
var lbl_jugada: Label
var lbl_chips: Label
var lbl_mult: Label
var lbl_turns: Label
var lbl_discards: Label
var lbl_money: Label
var lbl_pozo: Label
var lbl_msg: Label
var btn_play: Button
var btn_discard: Button
var btn_undo: Button
var btn_pass: Button


func setup(p_run: RunState) -> RoundScreen:
	run = p_run
	return self


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	rs = run.start_round()
	_build()
	_refresh()
	_msg("Clic: elegir ficha para jugar · Clic derecho: marcar para descartar")


# ---------------------------------------------------------------- construcción

func _build() -> void:
	var side := UI.panel(UI.PANEL, 8)
	side.position = Vector2(6, 6)
	side.size = Vector2(150, 348)
	add_child(side)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	side.add_child(v)

	lbl_mesa = UI.label("", 8, UI.MUTED)
	v.add_child(lbl_mesa)
	lbl_rival = UI.label("", 12, UI.ACCENT)
	v.add_child(lbl_rival)
	v.add_child(UI.label("Objetivo", 8, UI.MUTED))
	lbl_target = UI.label("", 16, UI.TEXT)
	v.add_child(lbl_target)
	v.add_child(HSeparator.new())
	v.add_child(UI.label("Puntaje de la ronda", 8, UI.MUTED))
	lbl_score = UI.label("", 16, UI.TEXT)
	v.add_child(lbl_score)
	v.add_child(HSeparator.new())
	lbl_jugada = UI.label("", 12, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(lbl_jugada)

	var calc := HBoxContainer.new()
	calc.add_theme_constant_override("separation", 3)
	calc.alignment = BoxContainer.ALIGNMENT_CENTER
	var chips_panel := UI.panel(UI.CHIPS, 3)
	chips_panel.custom_minimum_size = Vector2(58, 24)
	lbl_chips = UI.label("0", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	chips_panel.add_child(lbl_chips)
	var mult_panel := UI.panel(UI.MULT, 3)
	mult_panel.custom_minimum_size = Vector2(58, 24)
	lbl_mult = UI.label("0", 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	mult_panel.add_child(lbl_mult)
	calc.add_child(chips_panel)
	calc.add_child(UI.label("×", 12, UI.MULT))
	calc.add_child(mult_panel)
	v.add_child(calc)
	v.add_child(HSeparator.new())

	var counters := HBoxContainer.new()
	counters.add_theme_constant_override("separation", 4)
	lbl_turns = _counter(counters, "Turnos", UI.CHIPS)
	lbl_discards = _counter(counters, "Descartes", UI.MULT)
	v.add_child(counters)
	lbl_money = UI.label("", 14, UI.MONEY, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(lbl_money)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	v.add_child(UI.label("Semilla: %s" % run.seed_text, 8, UI.MUTED))

	amuleto_bar = AmuletoBar.new().setup(run)
	amuleto_bar.position = Vector2(RIGHT_X + 12, 8)
	add_child(amuleto_bar)

	lbl_msg = UI.label("", 8, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	lbl_msg.position = Vector2(RIGHT_X, 50)
	lbl_msg.size = Vector2(RIGHT_W, 12)
	add_child(lbl_msg)

	var table := Panel.new()
	table.add_theme_stylebox_override("panel", UI.box(UI.FELT_DARK, 6))
	table.position = Vector2(RIGHT_X, 66)
	table.size = Vector2(RIGHT_W, 150)
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(table)
	chain_view = ChainView.new()
	chain_view.position = table.position
	chain_view.size = table.size
	chain_view.end_chosen.connect(_on_end_chosen)
	add_child(chain_view)

	lbl_pozo = UI.label("", 8, UI.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	lbl_pozo.position = Vector2(RIGHT_X, 222)
	lbl_pozo.size = Vector2(RIGHT_W - 4, 12)
	add_child(lbl_pozo)

	hand_box = HBoxContainer.new()
	hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_box.add_theme_constant_override("separation", 6)
	hand_box.position = Vector2(RIGHT_X, 246)
	hand_box.size = Vector2(RIGHT_W, 46)
	add_child(hand_box)

	var hint := UI.label("Clic: jugar · Clic derecho: descartar · Enter: confirmar · Retroceso: deshacer",
			8, UI.MUTED.darkened(0.2), HORIZONTAL_ALIGNMENT_CENTER)
	hint.position = Vector2(RIGHT_X, 298)
	hint.size = Vector2(RIGHT_W, 12)
	add_child(hint)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	buttons.position = Vector2(RIGHT_X, 318)
	buttons.size = Vector2(RIGHT_W, 26)
	add_child(buttons)
	btn_undo = UI.button("Deshacer", UI.GRAY)
	btn_undo.pressed.connect(_undo)
	btn_play = UI.button("Jugar", UI.CHIPS)
	btn_play.pressed.connect(_play)
	btn_discard = UI.button("Descartar", UI.MULT)
	btn_discard.pressed.connect(_discard)
	btn_pass = UI.button("Pasar", UI.ORANGE)
	btn_pass.pressed.connect(_pass)
	for b in [btn_undo, btn_play, btn_discard, btn_pass]:
		b.custom_minimum_size = Vector2(80, 0)
		buttons.add_child(b)

	fx_layer = Control.new()
	fx_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx_layer)


func _counter(parent: Container, title: String, color: Color) -> Label:
	var p := UI.panel(UI.PANEL_LIGHT, 3)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.add_child(UI.label(title, 8, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var l := UI.label("", 14, color.lightened(0.3), HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(l)
	p.add_child(v)
	parent.add_child(p)
	return l


# ---------------------------------------------------------------- estado → pantalla

func _refresh() -> void:
	var info := run.rival_info()
	lbl_mesa.text = "Mesa %d / %d" % [run.mesa, RunState.MESAS]
	lbl_rival.text = info["name"]
	lbl_target.text = UI.format_number(rs.target)
	lbl_score.text = UI.format_number(rs.score)
	lbl_turns.text = str(rs.turns_left)
	lbl_discards.text = str(rs.discards_left)
	lbl_money.text = UI.money_text(run.money)
	lbl_pozo.text = "Pozo: %d fichas" % rs.pozo.size()

	_preview = null
	if staged.is_empty():
		lbl_jugada.text = "Elegí fichas"
		lbl_chips.text = "0"
		lbl_mult.text = "0"
		chain_view.show_chain(rs.chain)
	else:
		_preview = rs.preview(staged)
		var j := _preview.jugada
		var level: int = run.levels.get(j, 1)
		var base: Array = Scoring.BASE[j]
		lbl_jugada.text = Scoring.NAMES[j] + ("  nv.%d" % level if level > 1 else "")
		lbl_chips.text = str(base[0] + base[2] * (level - 1))
		lbl_mult.text = str(base[1] + base[3] * (level - 1))
		chain_view.show_chain(_preview.chain_after, staged.map(func(p): return p.tile))

	_refresh_hand()
	btn_play.disabled = busy or staged.is_empty()
	btn_undo.disabled = busy or (staged.is_empty() and pending == null)
	btn_discard.text = "Descartar (%d)" % rs.discards_left
	btn_discard.disabled = busy or marked.is_empty() or rs.discards_left <= 0
	btn_pass.visible = not busy and staged.is_empty() and not rs.has_legal_play()


func _refresh_hand() -> void:
	for c in hand_box.get_children():
		c.queue_free()
	var sorted := rs.hand.duplicate()
	sorted.sort_custom(func(x: Tile, y: Tile): return x.a < y.a or (x.a == y.a and x.b < y.b))
	for t in sorted:
		var view := TileView.new().setup(t, false, -1, not busy)
		var idx := _staged_index(t)
		if idx >= 0:
			view.state = TileView.State.STAGED
			view.order = idx + 1
		elif t == pending:
			view.state = TileView.State.STAGED
		elif marked.has(t):
			view.state = TileView.State.MARKED
		view.clicked.connect(_on_tile_clicked)
		hand_box.add_child(view)


func _msg(text: String, warn: bool = false) -> void:
	lbl_msg.text = text
	lbl_msg.add_theme_color_override("font_color", UI.MULT.lightened(0.3) if warn else UI.MUTED)
	if warn:
		UI.pop(lbl_msg, 1.1)


# ---------------------------------------------------------------- interacción

func _staged_index(t: Tile) -> int:
	for i in staged.size():
		if staged[i].tile == t:
			return i
	return -1


func _current_chain() -> Chain:
	if _preview != null and _preview.valid:
		return _preview.chain_after
	return rs.chain


func _on_tile_clicked(view: TileView, button: int) -> void:
	if busy:
		return
	var t := view.tile
	if button == MOUSE_BUTTON_RIGHT:
		if _staged_index(t) >= 0:
			return
		if marked.has(t):
			marked.erase(t)
		elif marked.size() >= RoundState.MAX_DISCARD:
			_msg("Podés descartar hasta %d fichas a la vez." % RoundState.MAX_DISCARD, true)
			return
		else:
			marked.append(t)
		_cancel_pending()
		_refresh()
		return
	if button != MOUSE_BUTTON_LEFT:
		return

	var idx := _staged_index(t)
	if idx >= 0:
		staged.resize(idx)
		_cancel_pending()
		_refresh()
		return
	if t == pending:
		_cancel_pending()
		_refresh()
		return
	marked.erase(t)
	if staged.size() >= Scoring.MAX_TILES_PER_PLAY:
		_msg("Máximo %d fichas por turno." % Scoring.MAX_TILES_PER_PLAY, true)
		return
	var chain := _current_chain()
	if chain.is_empty():
		_stage(t, Chain.Side.RIGHT)
		return
	var fits_left := chain.can_place(t, Chain.Side.LEFT)
	var fits_right := chain.can_place(t, Chain.Side.RIGHT)
	if not fits_left and not fits_right:
		_msg("%s no encaja: los extremos son %d y %d." % [t, chain.left_end, chain.right_end], true)
		_shake(view)
		return
	if fits_left and fits_right and chain.left_end != chain.right_end:
		pending = t
		_refresh()
		chain_view.show_end_choice(true)
		_msg("¿En qué extremo? Usá ◀ / ▶ o las teclas A / D.")
		return
	_stage(t, Chain.Side.LEFT if fits_left and not fits_right else Chain.Side.RIGHT)


func _stage(t: Tile, side: int) -> void:
	staged.append(Placement.new(t, side))
	_cancel_pending()
	_refresh()
	_msg("Enter para jugar · Seguí eligiendo (máx. %d) · Clic en una ficha elegida para quitarla" %
			Scoring.MAX_TILES_PER_PLAY)
	UI.pop(lbl_jugada, 1.15)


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
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if busy or not (event is InputEventKey) or not event.pressed or event.echo:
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
			staged.clear()
			marked.clear()
			_cancel_pending()
			_refresh()
		_:
			return
	get_viewport().set_input_as_handled()


func _shake(view: Control) -> void:
	var x := view.position.x
	var tw := view.create_tween()
	for dx in [3, -3, 2, -2, 0]:
		tw.tween_property(view, "position:x", x + dx, 0.03)


func _discard() -> void:
	if busy or marked.is_empty():
		return
	var n := marked.size()
	if rs.discard(marked.duplicate()):
		marked.clear()
		_refresh()
		_msg("Descartaste %d ficha%s." % [n, "" if n == 1 else "s"])


func _pass() -> void:
	if busy:
		return
	rs.pass_turn()
	_msg("Pasaste el turno.", true)
	_refresh()
	_check_end()


# ---------------------------------------------------------------- jugar y animar

func _play() -> void:
	if busy or staged.is_empty():
		return
	var placements := staged.duplicate()
	var result := run.play(placements)
	if not result.valid:
		_msg(result.error, true)
		return
	staged.clear()
	marked.assign(marked.filter(func(t): return rs.hand.has(t)))
	_cancel_pending()
	busy = true
	_refresh()
	await _animate(result, placements)
	busy = false
	_refresh()
	_check_end()


func _animate(result: PlayResult, placements: Array[Placement]) -> void:
	var old_score := rs.score - result.total
	lbl_score.text = UI.format_number(old_score)
	var level: int = run.levels.get(result.jugada, 1)
	lbl_jugada.text = Scoring.NAMES[result.jugada] + ("  nv.%d" % level if level > 1 else "")
	UI.pop(lbl_jugada, 1.3)
	lbl_chips.text = "0"
	lbl_mult.text = "0"
	await _wait(0.25)

	var delay := 0.3
	for i in result.steps.size():
		var step: Dictionary = result.steps[i]
		var tile_idx: int = step["tile"]
		var pos: Vector2
		if tile_idx >= 0:
			var view := chain_view.view_for(placements[tile_idx].tile)
			if view:
				view.blink()
				pos = view.get_global_transform() * Vector2(view.size.x / 2.0, -6)
		elif step["source"] == Scoring.NAMES[result.jugada] and i < 2:
			pos = (lbl_chips if step["kind"] == "chips" else lbl_mult).get_global_rect().get_center() \
					+ Vector2(0, -16)
		else:
			amuleto_bar.flash(step["source"])
			pos = amuleto_bar.get_global_rect().get_center() + Vector2(0, 22)

		match step["kind"]:
			"chips":
				lbl_chips.text = UI.format_number(int(step["chips"]))
				UI.pop(lbl_chips)
				UI.float_text(fx_layer, "+%d" % int(step["amount"]), pos, UI.CHIPS.lightened(0.4))
			"mult":
				lbl_mult.text = _fmt_mult(step["mult"])
				UI.pop(lbl_mult)
				UI.float_text(fx_layer, "+%s Mult" % _fmt_mult(step["amount"]), pos, UI.MULT.lightened(0.3))
			"xmult":
				lbl_mult.text = _fmt_mult(step["mult"])
				UI.pop(lbl_mult, 1.5)
				UI.float_text(fx_layer, "×%s Mult" % _fmt_mult(step["amount"]), pos, UI.MULT.lightened(0.3), 12)
			"money":
				UI.float_text(fx_layer, "+$%d" % int(step["amount"]), pos, UI.MONEY)
		await _wait(delay)
		delay = maxf(0.12, delay * 0.88)

	var center := chain_view.get_global_rect().get_center() + Vector2(0, -50)
	UI.float_text(fx_layer, UI.format_number(result.total), center, UI.ACCENT, 20)
	var tw := create_tween()
	tw.tween_method(func(v: float): lbl_score.text = UI.format_number(int(v)),
			float(old_score), float(rs.score), 0.5)
	await tw.finished
	UI.pop(lbl_score, 1.3)
	await _wait(0.35)


func _fmt_mult(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return UI.format_number(int(roundf(value)))
	return "%.1f" % value


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _check_end() -> void:
	if rs.is_won():
		busy = true
		_msg("¡Llegaste al objetivo!")
		await _wait(0.5)
		round_finished.emit(true)
	elif rs.is_lost():
		busy = true
		_msg("Te quedaste sin turnos.", true)
		await _wait(0.8)
		round_finished.emit(false)
