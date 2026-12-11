extends SceneTree
## Simulador de balance v0: un bot "codicioso" juega muchas runs sin interfaz.
## Uso: Godot_console.exe --headless --path . --script res://tools/simulate.gd -- [runs] [semilla_base]
##
## Estrategia del bot:
##  - Turno: prueba todas las jugadas legales y elige la de mayor puntaje inmediato.
##  - Sin jugadas legales: descarta las fichas que no encajan (o pasa si no le quedan descartes).
##  - Estampitas: al empezar la ronda las usa sobre las mejores fichas de la mano.
##  - Tienda: compra amuletos (los más raros primero), sobres y tizas de las jugadas que más usa,
##    y estampitas si tiene lugar, guardando $5 para el interés.

var _losses := {}       # "mesa-rival" -> cantidad
var _wins := 0
var _turn_scores := {}  # mesa -> [suma, cantidad]
var _amuleto_wins := {} # id -> [runs con el amuleto, victorias]
var _capo_losses := {}  # id -> derrotas contra ese Capo
var _capo_faced := {}   # id -> veces enfrentado
var _jugada_count := {} # jugada -> veces jugada (por run, para elegir tizas)
var _pactos := {}       # id -> veces firmado


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var runs := int(args[0]) if args.size() > 0 else 200
	var base_seed: String = args[1] if args.size() > 1 else "SIM"
	var juego: String = args[2] if args.size() > 2 else "clasico"
	var apuesta: int = int(args[3]) if args.size() > 3 else 1
	var t0 := Time.get_ticks_msec()
	var mesas_reached: Array[int] = []
	for i in runs:
		var run := RunState.create("%s-%d" % [base_seed, i], juego, apuesta)
		_play_run(run)
		mesas_reached.append(run.mesa)
	_report(runs, mesas_reached, Time.get_ticks_msec() - t0)
	quit()


func _play_run(run: RunState) -> void:
	_jugada_count = {}
	while not run.is_over:
		var rs := run.start_round()
		if rs.capo:
			_capo_faced[rs.capo.id] = _capo_faced.get(rs.capo.id, 0) + 1
		_use_consumables(run, rs)
		while not rs.is_won() and not rs.is_lost():
			_bot_turn(run, rs)
		if rs.is_lost() and run.try_revive():
			continue
		if rs.is_lost():
			run.fail()
			var key := "%d-%d" % [run.mesa, run.rival]
			_losses[key] = _losses.get(key, 0) + 1
			if rs.capo:
				_capo_losses[rs.capo.id] = _capo_losses.get(rs.capo.id, 0) + 1
			break
		var was_capo := run.is_capo_round()
		run.cash_out()
		if was_capo and not run.is_over:
			for id in Pactos.offer(run, 2):
				if id in ["riesgo", "sangre", "saber", "reloj", "mano", "hueco", "brazo", "pozo"]:
					Pactos.sign(id, run)
					_pactos[id] = _pactos.get(id, 0) + 1
					break
		if not run.is_over:
			_bot_shop(run)
	if run.is_victory:
		_wins += 1
	for am in run.amuletos:
		var entry: Array = _amuleto_wins.get(am.id, [0, 0, 0])
		entry[0] += 1
		entry[1] += int(run.is_victory)
		entry[2] += run.mesa
		_amuleto_wins[am.id] = entry


func _bot_turn(run: RunState, rs: RoundState) -> void:
	var best: Array[Placement] = []
	var best_total := -1
	for m in rs.legal_moves():
		var typed: Array[Placement] = []
		typed.assign(m)
		var r := rs.preview(typed)
		if r.valid and r.total > best_total:
			best_total = r.total
			best = typed
	if best.is_empty():
		var dead: Array[Tile] = []
		var free_tiles := rs.playable_hand()
		for t in free_tiles:
			if not rs.can_play_tile(t) and dead.size() < RoundState.MAX_DISCARD:
				dead.append(t)
		if dead.is_empty() and not free_tiles.is_empty():
			dead.append(free_tiles[0])
		# Si no se puede descartar (sin descartes, o todo con candado), pasa
		if rs.discards_left <= 0 or dead.is_empty() or not rs.discard(dead):
			rs.pass_turn()
		return
	var result := run.play(best)
	_jugada_count[result.jugada] = _jugada_count.get(result.jugada, 0) + 1
	var entry: Array = _turn_scores.get(run.mesa, [0, 0])
	entry[0] += result.total
	entry[1] += 1
	_turn_scores[run.mesa] = entry


## Usa las estampitas al empezar la ronda, sobre las fichas de más puntos de la mano.
func _use_consumables(run: RunState, rs: RoundState) -> void:
	var i := run.consumables.size() - 1
	while i >= 0:
		var id: String = run.consumables[i]
		var sorted := rs.hand.duplicate()
		sorted.sort_custom(func(a: Tile, b: Tile): return a.pips() > b.pips())
		var plain: Array = sorted.filter(func(t: Tile): return t.enhancement == Tile.Enhancement.NONE)
		var targets: Array[Tile] = []
		var n: int = Estampitas.DEFS[id]["max"]
		match id:
			"tijera":
				sorted.reverse()
				for k in mini(n, sorted.size()):
					targets.append(sorted[k])
			"fortuna":
				pass
			_:
				var pool: Array = plain if not plain.is_empty() else sorted
				for k in mini(n, pool.size()):
					targets.append(pool[k])
		run.use_consumable(i, targets)
		i -= 1


func _bot_shop(run: RunState) -> void:
	var shop := Shop.new(run)
	for pass_n in 2:
		var order := range(shop.offers.size())
		order.sort_custom(func(a, b): return _offer_value(run, shop.offers[a]) > _offer_value(run, shop.offers[b]))
		for i in order:
			var o: Dictionary = shop.offers[i]
			if shop.why_not(i) != "" or _offer_value(run, o) <= 0:
				continue
			var keep := 0 if o["kind"] == "amuleto" else 5
			if run.money - o["price"] < keep:
				continue
			var choices := shop.buy(i)
			if not choices.is_empty():
				choices.sort_custom(func(a, b): return _choice_value(a) > _choice_value(b))
				shop.take_choice(choices[0])
		if pass_n == 0 and run.money >= shop.reroll_cost + 8 and run.can_add_amuleto():
			shop.reroll()


func _offer_value(run: RunState, o: Dictionary) -> float:
	match o["kind"]:
		"amuleto":
			return 10.0 + o["amuleto"].rarity * 5.0 if run.can_add_amuleto() else 0.0
		"tiza":
			return 4.0 + _jugada_count.get(o["jugada"], 0)
		"estampita":
			return 3.0 if run.can_add_consumable() else 0.0
		"sobre":
			return 5.0
	return 0.0


func _choice_value(c: Dictionary) -> float:
	match c["kind"]:
		"tile":
			return c["tile"].pips() + (10 if c["tile"].enhancement != Tile.Enhancement.NONE else 0)
		"tiza":
			return _jugada_count.get(c["jugada"], 0)
	return 1.0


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
		row += "   | objetivo base %6d - promedio por turno %7.0f" % [target, avg]
		print(row)
	print("\nCapos (derrotas / veces enfrentado):")
	for id in _capo_faced:
		print("  %-14s %4d / %4d  (%.0f%%)" % [id, _capo_losses.get(id, 0), _capo_faced[id],
				100.0 * _capo_losses.get(id, 0) / _capo_faced[id]])
	print("\nPactos firmados: ", _pactos)
	print("\nAmuletos (runs que lo tenían al final - mesa promedio - % de victorias), de peor a mejor:")
	var ids: Array = _amuleto_wins.keys()
	ids.sort_custom(func(a, b): return float(_amuleto_wins[a][2]) / _amuleto_wins[a][0] < float(_amuleto_wins[b][2]) / _amuleto_wins[b][0])
	for id in ids:
		var e: Array = _amuleto_wins[id]
		print("  %-20s %4d runs  mesa %.2f  %5.1f%%" % [id, e[0], float(e[2]) / e[0], 100.0 * e[1] / e[0]])
