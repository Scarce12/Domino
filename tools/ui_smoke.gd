extends SceneTree
## Prueba de humo de la interfaz: un bot juega runs completas a través de las pantallas reales
## (animaciones, capos, estampitas, sobres, tienda) a velocidad alta, para detectar errores en ejecución.
## Uso: Godot_console.exe --path . --script res://tools/ui_smoke.gd -- [runs] [semilla]

var _main
var _errors := 0


func _initialize() -> void:
	_run.call_deferred()


func _wait(s: float) -> void:
	await create_timer(s).timeout


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var runs := int(args[0]) if args.size() > 0 else 2
	var base: String = args[1] if args.size() > 1 else "SMOKE"
	var settings = root.get_node("Settings")
	settings.game_speed = 12.0
	settings.screen_shake = true
	root.get_node("Profile").read_only = true
	_main = load("res://src/game/main.tscn").instantiate()
	root.add_child(_main)
	await _wait(0.3)
	for r in runs:
		var juegos: Array = Juegos.ids()
		_main._start_run("%s%d" % [base, r], juegos[r % juegos.size()], 1 + r % 3)
		var steps := 0
		while steps < 900:
			steps += 1
			await _wait(0.05)
			if await _step():
				break
		print("run %d: mesa %d, victoria=%s, pasos=%d" % [r, _main.run.mesa, _main.run.is_victory, steps])
	print("smoke ok")
	quit()


## Un paso del bot. Devuelve true cuando la run terminó.
func _step() -> bool:
	var screen = _main._screen
	var overlay = _main._overlay
	if overlay and is_instance_valid(overlay):
		for c in overlay.find_children("*", "Button", true, false):
			if c.text == "Firmar" and randf() < 0.5:
				c.pressed.emit()
				return false
		var buttons = overlay.find_child("Buttons", true, false)
		if buttons:
			var b: Button = buttons.get_child(0)
			if _main.run.is_over and b.text == "Nueva partida":
				return true
			if not b.disabled:
				b.pressed.emit()
		return false
	if _is(screen, "round_screen.gd"):
		var s = screen
		if s.busy:
			return false
		var rs: RoundState = s.rs
		if rs.is_won() or rs.is_lost():
			return false
		# usar una estampita a veces
		if not _main.run.consumables.is_empty() and randf() < 0.3:
			s.marked.assign([rs.hand[0]])
			s._on_consumable(0, MOUSE_BUTTON_LEFT)
			s.marked.clear()
			return false
		var best: Array[Placement] = []
		var best_total := -1
		for m in rs.legal_moves():
			var typed: Array[Placement] = []
			typed.assign(m)
			var res := rs.preview(typed)
			if res.valid and res.total > best_total:
				best_total = res.total
				best = typed
		if best.is_empty():
			if rs.discards_left > 0:
				s.marked.assign([rs.hand[0]])
				s._discard()
			else:
				s._pass()
			return false
		s.staged = best
		s._refresh()
		s._play()
		return false
	if _is(screen, "shop_screen.gd"):
		var sh = screen
		if sh._overlay:
			var choices: Array = sh._overlay.find_children("*", "Button", true, false)
			for c in choices:
				if c.text == "Elegir":
					c.pressed.emit()
					break
			if sh._overlay:
				sh._close_overlay()
			return false
		for i in sh.shop.offers.size():
			if sh.shop.why_not(i) == "":
				sh._on_buy(i)
				return false
		sh.done.emit()
		return false
	return false


func _is(node, script_file: String) -> bool:
	return node != null and is_instance_valid(node) and node.get_script() != null \
			and node.get_script().resource_path.ends_with(script_file)
