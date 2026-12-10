extends Control
## Flujo del juego: título → ronda → cobro → tienda → ronda … → victoria o derrota.

var run: RunState
var _screen: Control
var _overlay: Control


func _ready() -> void:
	theme = UI.make_theme()
	var bg := ColorRect.new()
	bg.color = UI.FELT
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_show_title()


func _set_screen(node: Control) -> void:
	_close_overlay()
	if _screen:
		_screen.queue_free()
	_screen = node
	add_child(node)


# ---------------------------------------------------------------- título

func _show_title() -> void:
	var screen := Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 10)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(v)

	var title := UI.label("DOMINOOM", 40, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_outline_color", UI.MULT.darkened(0.3))
	title.add_theme_constant_override("outline_size", 6)
	v.add_child(title)
	v.add_child(UI.label("Prototipo · Fase 1", 10, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER))

	var seed_row := HBoxContainer.new()
	seed_row.alignment = BoxContainer.ALIGNMENT_CENTER
	seed_row.add_theme_constant_override("separation", 6)
	seed_row.add_child(UI.label("Semilla (opcional):", 8, UI.MUTED))
	var seed_input := LineEdit.new()
	seed_input.placeholder_text = "al azar"
	seed_input.custom_minimum_size = Vector2(110, 0)
	seed_input.add_theme_font_size_override("font_size", 10)
	seed_row.add_child(seed_input)
	v.add_child(seed_row)

	var play := UI.button("Nueva partida", UI.CHIPS)
	play.custom_minimum_size = Vector2(160, 28)
	play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play.pressed.connect(func():
		var s := seed_input.text.strip_edges().to_upper()
		_start_run(s if s != "" else RunState.random_seed()))
	v.add_child(play)
	seed_input.text_submitted.connect(func(_t): play.pressed.emit())

	var help := UI.label(
			"Encadená fichas de dominó para armar jugadas. Puntaje = Fichas × Mult.\n" +
			"Llegá al objetivo de cada rival antes de quedarte sin turnos.",
			8, UI.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(help)
	_set_screen(screen)
	UI.pop(title, 1.4)


func _start_run(seed_text: String) -> void:
	run = RunState.new(seed_text)
	_show_round()


# ---------------------------------------------------------------- flujo

func _show_round() -> void:
	var s := RoundScreen.new().setup(run)
	s.round_finished.connect(_on_round_finished)
	_set_screen(s)


func _on_round_finished(won: bool) -> void:
	if not won:
		run.fail()
		_show_end()
		return
	var defeated: String = run.rival_info()["name"]
	var lines := run.cash_out()
	var rows: Array = []
	var total := 0
	for line in lines:
		rows.append([line["label"], UI.money_text(line["amount"])])
		total += line["amount"]
	rows.append(["Total", UI.money_text(total)])
	var next_text := "Ver resultado" if run.is_victory else "Ir a la tienda"
	_modal("¡Le ganaste a %s!" % defeated, rows, next_text, func():
		if run.is_victory:
			_show_end()
		else:
			_show_shop())


func _show_shop() -> void:
	var s := ShopScreen.new().setup(run)
	s.done.connect(_show_round)
	_set_screen(s)


func _show_end() -> void:
	var title := "¡GANASTE LA RUN!" if run.is_victory else "Perdiste en la mesa %d" % run.mesa
	var rows: Array = [
		["Rival", run.rival_info()["name"] if not run.is_victory else "Todos"],
		["Rondas ganadas", str(run.rounds_won)],
		["Mejor jugada", UI.format_number(run.best_play)],
		["Amuletos", str(run.amuletos.size())],
		["Semilla", run.seed_text],
	]
	var seed_text := run.seed_text
	_modal(title, rows, "Nueva partida", func(): _start_run(RunState.random_seed()),
			"Repetir semilla", func(): _start_run(seed_text))


# ---------------------------------------------------------------- ventanas

func _modal(title: String, rows: Array, button_text: String, on_press: Callable,
		alt_text: String = "", on_alt: Callable = Callable()) -> void:
	_close_overlay()
	_overlay = ColorRect.new()
	(_overlay as ColorRect).color = Color(0, 0, 0, 0.55)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	var p := UI.panel(UI.PANEL, 12, UI.ACCENT.darkened(0.2))
	p.custom_minimum_size = Vector2(260, 0)
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	v.add_child(UI.label(title, 14, UI.ACCENT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(HSeparator.new())
	for row in rows:
		var h := HBoxContainer.new()
		var l := UI.label(row[0], 10, UI.TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label(row[1], 10, UI.MONEY if row[1].begins_with("$") else UI.TEXT))
		v.add_child(h)
	v.add_child(HSeparator.new())
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	v.add_child(buttons)
	var b := UI.button(button_text, UI.ORANGE)
	b.pressed.connect(on_press)
	buttons.add_child(b)
	if alt_text != "":
		var alt := UI.button(alt_text, UI.GRAY)
		alt.pressed.connect(on_alt)
		buttons.add_child(alt)
	UI.pop(p, 1.15)


func _close_overlay() -> void:
	if _overlay:
		_overlay.queue_free()
		_overlay = null
