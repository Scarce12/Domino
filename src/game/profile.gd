extends Node
## Autoload "Profile": progreso entre runs (estadísticas, desbloqueos, apuestas y logros).
## Se guarda en user://profile.json. Si el juego corre con GodotSteam, los logros también van a Steam.

signal achievement_unlocked(id: String)

const PATH := "user://profile.json"

var stats := {"runs": 0, "wins": 0, "best_play": 0, "mesas_beaten": 0, "estampitas": 0, "max_money": 0,
		"rounds_won": 0}
## Juego -> apuesta más alta ganada con ese juego.
var won_apuesta := {}
var capos_beaten: Array = []
var achievements: Array = []
## Juegos que ya se anunciaron como desbloqueados.
var announced: Array = ["clasico"]
var tips_seen: Array = []
## Solo para herramientas (capturas): fuerza los consejos durante esta sesión. No se guarda.
var tips_forced := false
## Estadísticas en el momento en que se pidió volver a ver los consejos: las ayudas vuelven
## a aparecer y se apagan solas otra vez después de jugar un poco.
var help_base := {}
var last_juego := "clasico"
var last_apuesta := 1
## Para que las herramientas puedan jugar sin tocar el perfil real.
var read_only := false
## Run con semilla elegida en curso: no cuenta para estadísticas, desbloqueos ni logros.
var suspended := false


func _ready() -> void:
	load_profile()
	refresh_locks()


## Recalcula qué amuletos siguen bloqueados.
func refresh_locks() -> void:
	Catalog.locked = Logros.locked_amuletos(achievements)


func load_profile() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(data) != TYPE_DICTIONARY:
		return
	for k in data.get("stats", {}):
		stats[k] = int(data["stats"][k])
	for k in data.get("won_apuesta", {}):
		won_apuesta[k] = int(data["won_apuesta"][k])
	capos_beaten = data.get("capos_beaten", [])
	achievements = data.get("achievements", [])
	announced = data.get("announced", announced)
	tips_seen = data.get("tips_seen", tips_seen)
	# (Los perfiles viejos guardaban "tips_forced", que dejaba las ayudas prendidas para siempre: se ignora.)
	help_base = data.get("help_base", {})
	last_juego = str(data.get("last_juego", "clasico"))
	last_apuesta = int(data.get("last_apuesta", 1))


## Las ayudas fijas de la pantalla (mesa vacía, controles) se muestran solo al principio:
## hasta 25 jugadas o 4 rondas ganadas (contadas desde que se pidió volver a ver los consejos).
func show_help() -> bool:
	return tips_forced or (_since("plays") < 25 and _since("rounds_won") < 4)


## Cuánto creció una estadística desde que se reiniciaron las ayudas.
func _since(stat: String) -> int:
	return int(stats.get(stat, 0)) - int(help_base.get(stat, 0))


## Vuelve a mostrar consejos y ayudas, que se apagan solos otra vez al jugar un poco.
func reset_help() -> void:
	tips_seen.clear()
	help_base = {"plays": int(stats.get("plays", 0)), "rounds_won": int(stats.get("rounds_won", 0)),
			"runs": int(stats.get("runs", 0))}


func save_profile() -> void:
	if read_only:
		return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"stats": stats, "won_apuesta": won_apuesta, "capos_beaten": capos_beaten,
				"achievements": achievements, "announced": announced, "tips_seen": tips_seen, "help_base": help_base, "last_juego": last_juego,
				"last_apuesta": last_apuesta}, "\t"))


# ---------------------------------------------------------------- desbloqueos

func is_juego_unlocked(id: String) -> bool:
	match id:
		"bar":
			return stats["mesas_beaten"] >= 2
		"dorado":
			return stats["max_money"] >= 25
		"santero":
			return stats["estampitas"] >= 10
		"pesado":
			return stats["mesas_beaten"] >= 4
		"nueve":
			return stats["wins"] >= 1
	return true


## Apuesta más alta que se puede elegir con un juego.
func max_apuesta(juego: String) -> int:
	return mini(int(won_apuesta.get(juego, 0)) + 1, Apuestas.MAX)


## Devuelve los juegos que se desbloquearon y todavía no se anunciaron (y los marca).
func take_new_unlocks() -> Array[String]:
	var out: Array[String] = []
	for id in Juegos.ids():
		if is_juego_unlocked(id) and not announced.has(id):
			announced.append(id)
			out.append(id)
	if not out.is_empty():
		if Juegos.ids().all(is_juego_unlocked):
			unlock("todos_juegos")
		save_profile()
	return out


# ---------------------------------------------------------------- registro

## Después de cada jugada.
func on_play(result: PlayResult, rs: RoundState) -> void:
	if suspended:
		return
	if not result.valid:
		return
	stats["best_play"] = maxi(stats["best_play"], result.total)
	stats["plays"] = int(stats.get("plays", 0)) + 1
	if result.jugada == Scoring.Jugada.CAPICUA_REAL:
		unlock("capicua_real")
	for pair in [[1000, "mil"], [100000, "cien_mil"], [1000000, "millon"]]:
		if result.total >= pair[0]:
			unlock(pair[1])
	if rs.is_won() and rs.jugadas_played.size() == 1:
		unlock("primer_turno")
	_check_play(result, rs)


## Logros por jugadas puntuales.
func _check_play(result: PlayResult, rs: RoundState) -> void:
	var ps: Array = result.ctx.get("placements", [])
	var n := ps.size()
	var doubles := 0
	var enhanced := 0
	var glass := 0
	var sides := {}
	for p in ps:
		doubles += int(p.tile.is_double())
		enhanced += int(p.tile.enhancement != Tile.Enhancement.NONE)
		glass += int(p.tile.enhancement == Tile.Enhancement.GLASS)
		sides[p.side] = true
	if result.jugada == Scoring.Jugada.ESCALERA and n >= 4:
		unlock("escalera_larga")
	if doubles >= 3:
		unlock("tres_dobles")
	if result.jugada == Scoring.Jugada.PALO and n >= 4:
		unlock("palo_cuatro")
	if result.jugada == Scoring.Jugada.CAPICUA or result.jugada == Scoring.Jugada.CAPICUA_REAL:
		stats["capicuas"] = int(stats.get("capicuas", 0)) + 1
		if stats["capicuas"] >= 10:
			unlock("capicua_10")
		var c: Chain = result.chain_after
		if c and c.left_end == 0 and c.right_end == 0:
			unlock("capicua_blanca")
	if result.jugada == Scoring.Jugada.CAPICUA_REAL:
		stats["reales"] = int(stats.get("reales", 0)) + 1
		if stats["reales"] >= 3:
			unlock("real_x3")
	if n == 1 and result.total >= 1000:
		unlock("suelta_mil")
	if result.total >= 10000:
		unlock("diez_mil")
	if result.mult >= 100:
		unlock("mult_100")
	if result.chips >= 1000:
		unlock("chips_1000")
	if enhanced >= 3:
		unlock("tres_mejoras")
	if glass >= 3:
		unlock("tres_cristal")
	if result.chain_after and result.chain_after.size() >= 15:
		unlock("mesa_larga")
	if n >= 3 and sides.size() >= 2:
		unlock("dos_extremos")
	var kinds := {}
	for j in rs.jugadas_played:
		kinds[j] = true
	if kinds.size() >= 5:
		unlock("cinco_tipos")


## Al ganar una ronda (antes del cobro).
func on_round_won(run: RunState, rs: RoundState) -> void:
	if suspended:
		return
	stats["rounds_won"] += 1
	if stats["rounds_won"] >= 100:
		unlock("cien_rondas")
	if rs.turns_left == 0:
		unlock("ultimo_suspiro")
	if run.mesa >= 3 and run.amuletos.filter(func(a): return not a.hidden).is_empty():
		unlock("sin_amuletos")
	if rs.capo:
		if run.money <= 0:
			unlock("sin_plata")
		if rs.jugadas_played.size() == 1:
			unlock("ganar_rapido")
		if rs.discards_used == 0:
			unlock("sin_descartar")
		if not capos_beaten.has(rs.capo.id):
			capos_beaten.append(rs.capo.id)
			if capos_beaten.size() >= Catalog.capo_ids().size():
				unlock("todos_capos")
		if run.mesa == 1:
			unlock("primera_mesa")
	check_run(run)


## Estado de la run (plata, amuletos, pactos). Se puede llamar en cualquier momento.
func check_run(run: RunState) -> void:
	if suspended:
		return
	stats["max_money"] = maxi(stats["max_money"], maxi(run.money, run.max_money))
	stats["mesas_beaten"] = maxi(stats["mesas_beaten"], 8 if run.is_victory else run.mesa - 1)
	if run.endless:
		stats["endless_best"] = maxi(int(stats.get("endless_best", 0)), run.mesa - 1)
		if run.mesa > 10:
			unlock("infinito_10")
		if run.mesa > 12:
			unlock("infinito_12")
	if run.mesa >= 5:
		unlock("mitad")
	if run.money >= 50:
		unlock("rico")
	if run.amuletos.size() >= 5:
		unlock("cinco_amuletos")
	if run.amuletos.any(func(a): return a.rarity >= 3):
		unlock("legendario")
	if run.pactos.size() >= 3:
		unlock("tres_pactos")
	if run.pactos.size() >= 5:
		unlock("pactos_5")
	if run.money >= 100:
		unlock("rico_100")
	if run.collection.size() >= 40:
		unlock("coleccion_40")
	if run.collection.size() <= 15:
		unlock("pozo_flaco")
	save_profile()


func on_estampita_used() -> void:
	if suspended:
		return
	stats["estampitas"] += 1
	if stats["estampitas"] >= 25:
		unlock("devoto")
	if stats["estampitas"] >= 100:
		unlock("devoto_100")


## Al terminar la run (victoria o derrota).
func on_run_end(run: RunState) -> void:
	if suspended:
		return
	stats["best_play"] = maxi(stats["best_play"], run.best_play)
	if run.endless:
		# La victoria ya se contó al ganar la mesa 8: el infinito solo guarda hasta dónde llegaste
		stats["endless_best"] = maxi(int(stats.get("endless_best", 0)), run.mesa - 1)
		check_run(run)
		return
	stats["runs"] += 1
	if run.is_victory:
		stats["wins"] += 1
		won_apuesta[run.juego] = maxi(int(won_apuesta.get(run.juego, 0)), run.apuesta)
		unlock("ganar")
		if run.apuesta >= 5:
			unlock("ganar_5")
		if run.apuesta >= 8:
			unlock("ganar_8")
		if run.juego == "nueve":
			unlock("nueve")
		if stats["wins"] >= 3:
			unlock("ganar_3")
		if won_apuesta.size() >= 3:
			unlock("tres_juegos")
	if stats["runs"] >= 20:
		unlock("veinte_runs")
	check_run(run)


# ---------------------------------------------------------------- logros

func has_achievement(id: String) -> bool:
	return achievements.has(id)


func unlock(id: String) -> void:
	if suspended:
		return
	if achievements.has(id) or not Logros.DEFS.has(id):
		return
	achievements.append(id)
	refresh_locks()
	save_profile()
	_steam_unlock(id)
	achievement_unlocked.emit(id)


## Puente opcional con Steam (GodotSteam). Sin el plugin no hace nada.
func _steam_unlock(id: String) -> void:
	if not Engine.has_singleton("Steam"):
		return
	var steam := Engine.get_singleton("Steam")
	steam.call("setAchievement", id)
	steam.call("storeStats")
