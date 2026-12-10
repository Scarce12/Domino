extends SceneTree
## Simulador de balance v0: un bot "codicioso" juega muchas runs sin interfaz.
## Uso: Godot_console.exe --headless --path . --script res://tools/simulate.gd -- [runs] [semilla_base]
##
## Estrategia del bot:
##  - Turno: prueba todas las jugadas legales y elige la de mayor puntaje inmediato.
##  - Sin jugadas legales: descarta las fichas que no encajan (o pasa si no le quedan descartes).
##  - Tienda: compra amuletos si puede; con lo que sobra (guardando $5) compra tizas.

var _losses := {}       # "mesa-rival" -> cantidad
var _wins := 0
var _turn_scores := {}  # mesa -> [suma, cantidad]
var _amuleto_wins := {} # id -> [runs con el amuleto, victorias]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var runs := int(args[0]) if args.size() > 0 else 200
	var base_seed: String = args[1] if args.size() > 1 else "SIM"
	var t0 := Time.get_ticks_msec()
	var mesas_reached: Array[int] = []
	for i in runs:
		var run := RunState.new("%s-%d" % [base_seed, i])
		_play_run(run)
		mesas_reached.append(run.mesa)
	_report(runs, mesas_reached, Time.get_ticks_msec() - t0)
	quit()


func _play_run(run: RunState) -> void:
	while not run.is_over:
		var rs := run.start_round()
		while not rs.is_won() and not rs.is_lost():
			_bot_turn(run, rs)
		if rs.is_lost():
			run.fail()
			var key := "%d-%d" % [run.mesa, run.rival]
			_losses[key] = _losses.get(key, 0) + 1
			break
		run.cash_out()
		if not run.is_over:
			_bot_shop(run)
	if run.is_victory:
		_wins += 1
	for am in run.amuletos:
		var entry: Array = _amuleto_wins.get(am.id, [0, 0])
		entry[0] += 1
		entry[1] += int(run.is_victory)
		_amuleto_wins[am.id] = entry


func _bot_turn(run: RunState, rs: RoundState) -> void:
	var moves := rs.legal_moves()
	if moves.is_empty():
		var dead: Array[Tile] = []
		for t in rs.hand:
			if not rs.chain.fits_anywhere(t) and dead.size() < RoundState.MAX_DISCARD:
				dead.append(t)
		if rs.discards_left > 0 and not dead.is_empty():
			rs.discard(dead)
		else:
			rs.pass_turn()
		return
	var best: Array[Placement]
	var best_total := -1
	for m in moves:
		var typed: Array[Placement] = []
		typed.assign(m)
		var r := rs.preview(typed)
		if r.total > best_total:
			best_total = r.total
			best = typed
	var result := run.play(best)
	var entry: Array = _turn_scores.get(run.mesa, [0, 0])
	entry[0] += result.total
	entry[1] += 1
	_turn_scores[run.mesa] = entry


func _bot_shop(run: RunState) -> void:
	var shop := Shop.new(run)
	for i in shop.offers.size():
		if shop.offers[i]["kind"] == "amuleto" and shop.why_not(i) == "":
			shop.buy(i)
	for i in shop.offers.size():
		if shop.offers[i]["kind"] == "tiza" and run.money - shop.offers[i]["price"] >= 5:
			shop.buy(i)


func _report(runs: int, mesas: Array[int], ms: int) -> void:
	print("=== Simulación: %d runs en %.1f s ===" % [runs, ms / 1000.0])
	print("Victorias: %d (%.1f%%)" % [_wins, 100.0 * _wins / runs])
	mesas.sort()
	print("Mesa alcanzada: mediana %d" % mesas[runs / 2])
	print("\nDerrotas por mesa y rival:")
	for mesa in range(1, RunState.MESAS + 1):
		var row := "  Mesa %d:" % mesa
		for r in RunState.RIVALS.size():
			row += "  %-15s %4d" % [RunState.RIVALS[r]["name"], _losses.get("%d-%d" % [mesa, r], 0)]
		var target := int(RunState.BASE_TARGETS[mesa - 1])
		var avg := 0.0
		if _turn_scores.has(mesa):
			avg = float(_turn_scores[mesa][0]) / _turn_scores[mesa][1]
		row += "   | objetivo base %6d · promedio por turno %7.0f" % [target, avg]
		print(row)
	print("\nAmuletos (runs que lo tenían al final → % de victorias):")
	for id in _amuleto_wins:
		var e: Array = _amuleto_wins[id]
		print("  %-20s %4d runs  %5.1f%%" % [id, e[0], 100.0 * e[1] / e[0]])
