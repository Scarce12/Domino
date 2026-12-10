class_name Scoring
extends RefCounted
## Detección de jugadas y cálculo de puntaje. Funciones puras: no modifican el estado recibido.

enum Jugada { SUELTA, PAREJA, DOBLE, TRIO, PALO, ESCALERA, DOBLE_DOBLE, CAPICUA, CAPICUA_REAL }

const NAMES := {
	Jugada.SUELTA: "Suelta",
	Jugada.PAREJA: "Pareja",
	Jugada.DOBLE: "Doble",
	Jugada.TRIO: "Trío",
	Jugada.PALO: "Palo",
	Jugada.ESCALERA: "Escalera",
	Jugada.DOBLE_DOBLE: "Doble Doble",
	Jugada.CAPICUA: "Capicúa",
	Jugada.CAPICUA_REAL: "Capicúa Real",
}

const RULES := {
	Jugada.SUELTA: "1 ficha.",
	Jugada.PAREJA: "2 fichas.",
	Jugada.DOBLE: "Al menos una ficha doble.",
	Jugada.TRIO: "3 fichas o más.",
	Jugada.PALO: "3+ fichas que comparten un número.",
	Jugada.ESCALERA: "3+ fichas del mismo lado con números seguidos (2-3-4-5).",
	Jugada.DOBLE_DOBLE: "Al menos 2 fichas dobles.",
	Jugada.CAPICUA: "Al terminar, los dos extremos de la mesa muestran el mismo número.",
	Jugada.CAPICUA_REAL: "Capicúa cerrada con una ficha doble.",
}

## [fichas base, mult base, +fichas por nivel, +mult por nivel]. Valores iniciales, a balancear.
const BASE := {
	Jugada.SUELTA: [10, 1, 10, 1],
	Jugada.PAREJA: [20, 2, 15, 1],
	Jugada.DOBLE: [30, 3, 20, 2],
	Jugada.TRIO: [35, 3, 20, 2],
	Jugada.PALO: [40, 4, 25, 2],
	Jugada.ESCALERA: [50, 4, 30, 3],
	Jugada.DOBLE_DOBLE: [60, 5, 30, 3],
	Jugada.CAPICUA: [80, 6, 35, 3],
	Jugada.CAPICUA_REAL: [100, 8, 40, 4],
}

const MAX_TILES_PER_PLAY := 3


static func base_values(jugada: int, level: int) -> Vector2i:
	var base: Array = BASE[jugada]
	return Vector2i(base[0] + base[2] * (level - 1), base[1] + base[3] * (level - 1))


## Evalúa un turno sin modificar `chain`. `levels`: Jugada -> nivel (por defecto 1).
static func evaluate(chain: Chain, placements: Array[Placement], levels: Dictionary = {},
		amuletos: Array[Amuleto] = [], extra: Dictionary = {},
		max_tiles: int = MAX_TILES_PER_PLAY, capo: Capo = null) -> PlayResult:
	if placements.is_empty():
		return PlayResult.invalid("Elegí al menos una ficha.")
	if placements.size() > max_tiles:
		return PlayResult.invalid(Lang.t("Máximo %d fichas por turno.") % max_tiles)

	var seen: Array[Tile] = []
	var after := chain.clone()
	var paths: Array = []  # por ficha: [valor_de_conexión, nuevo_extremo]
	for p in placements:
		if seen.has(p.tile):
			return PlayResult.invalid("La misma ficha no se puede jugar dos veces.")
		seen.append(p.tile)
		var path := after.place(p.tile, p.side)
		if path.is_empty():
			return PlayResult.invalid(Lang.t("%s no encaja en ese extremo.") % p.tile)
		paths.append(path)

	var jugada := detect(after, placements, paths)
	var result := PlayResult.new()
	result.valid = true
	result.jugada = jugada
	result.chain_after = after

	var ctx := extra.duplicate()
	ctx.merge({"chain_before": chain, "placements": placements, "jugada": jugada}, true)
	result.ctx = ctx
	var base := base_values(jugada, levels.get(jugada, 1))
	var label: String = NAMES[jugada]
	result.add_chips(label, base.x)
	result.add_mult(label, base.y)
	if capo:
		capo.modify_base(result)

	var shielded := false
	for am in amuletos:
		shielded = shielded or am.prevents_debuff()
	var chip_factor := capo.tile_chip_factor() if capo else 1.0
	var enhancements_on := not (capo and capo.blocks_enhancements())
	for i in placements.size():
		var tile := placements[i].tile
		result.current_tile = i
		if capo and capo.is_debuffed(tile) and not shielded:
			result.mark(capo.display_name, "debuff")
			continue
		var reps := 1
		for am in amuletos:
			reps += am.tile_repetitions(tile, i, ctx)
		for r in reps:
			if r > 0:
				result.mark("¡Otra vez!", "retrigger")
			result.add_chips(str(tile), tile.pips() * chip_factor)
			if enhancements_on:
				_apply_enhancement(result, tile)
			for am in amuletos:
				am.on_tile_scored(result, tile, ctx)
	result.current_tile = -1

	for am in amuletos:
		am.on_play_scored(result, ctx)
	var bonus := float(extra.get("bonus_xmult", 1.0))
	if bonus != 1.0:
		result.times_mult("Estampita de la Fe", bonus)

	result.total = int(floor(result.chips * result.mult))
	return result


## Determina la jugada de mayor rango. `after` es la cadena ya con las fichas colocadas.
static func detect(after: Chain, placements: Array[Placement], paths: Array) -> Jugada:
	var n := placements.size()
	var doubles := 0
	for p in placements:
		if p.tile.is_double():
			doubles += 1

	if after.size() >= 2 and after.left_end == after.right_end:
		if placements.back().tile.is_double():
			return Jugada.CAPICUA_REAL
		return Jugada.CAPICUA
	if doubles >= 2:
		return Jugada.DOBLE_DOBLE
	if n >= 3 and _is_escalera(placements, paths):
		return Jugada.ESCALERA
	if n >= 3 and _shared_value(placements) >= 0:
		return Jugada.PALO
	if n >= 3:
		return Jugada.TRIO
	if doubles >= 1:
		return Jugada.DOBLE
	if n == 2:
		return Jugada.PAREJA
	return Jugada.SUELTA


## Todas las fichas del mismo lado y valores consecutivos a lo largo del recorrido (2-3-4-5 o al revés).
static func _is_escalera(placements: Array[Placement], paths: Array) -> bool:
	var side := placements[0].side
	for p in placements:
		if p.side != side:
			return false
	var values: Array[int] = [paths[0][0], paths[0][1]]
	for i in range(1, paths.size()):
		values.append(paths[i][1])
	var step := values[1] - values[0]
	if absi(step) != 1:
		return false
	for i in range(2, values.size()):
		if values[i] - values[i - 1] != step:
			return false
	return true


## Devuelve un número que comparten todas las fichas, o -1 si no hay.
static func _shared_value(placements: Array[Placement]) -> int:
	var first := placements[0].tile
	for candidate in [first.a, first.b]:
		var all_have := true
		for p in placements:
			if not p.tile.has(candidate):
				all_have = false
				break
		if all_have:
			return candidate
	return -1


static func _apply_enhancement(result: PlayResult, tile: Tile) -> void:
	match tile.enhancement:
		Tile.Enhancement.GOLD:
			result.add_money("Dorada", 3)
		Tile.Enhancement.GLASS:
			result.times_mult("Cristal", 1.5)
		Tile.Enhancement.FIRE:
			result.add_mult("Fuego", 4)
		Tile.Enhancement.STONE:
			result.add_chips("Piedra", 30)
