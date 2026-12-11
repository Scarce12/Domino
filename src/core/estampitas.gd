class_name Estampitas
extends RefCounted
## Estampitas: consumibles que se usan durante una ronda sobre las fichas marcadas de la mano.
## Los cambios son PERMANENTES: las fichas de la mano son las mismas de tu colección.

const MAX_PIP := 9

## min/max = cuántas fichas marcadas necesita (0 = no usa fichas).
const DEFS := {
	"oro": {"name": "Estampita del Oro", "desc": "Hasta 2 fichas marcadas se vuelven Doradas (+$3 al jugarlas).", "min": 1, "max": 2, "price": 4},
	"cristal": {"name": "Estampita del Cristal", "desc": "1 ficha marcada se vuelve de Cristal (x1.5 Mult).", "min": 1, "max": 1, "price": 4},
	"fuego": {"name": "Estampita del Fuego", "desc": "Hasta 2 fichas marcadas se vuelven de Fuego (+4 Mult).", "min": 1, "max": 2, "price": 4},
	"piedra": {"name": "Estampita de la Piedra", "desc": "Hasta 2 fichas marcadas se vuelven de Piedra (+30 Fichas).", "min": 1, "max": 2, "price": 3},
	"gemelo": {"name": "Estampita del Gemelo", "desc": "Copia 1 ficha marcada y la suma a tu colección (y a tu mano).", "min": 1, "max": 1, "price": 4},
	"tijera": {"name": "Estampita de la Tijera", "desc": "Destruye hasta 2 fichas marcadas: tu pozo queda más afinado.", "min": 1, "max": 2, "price": 3},
	"suma": {"name": "Estampita de la Suma", "desc": "Suma +1 a las dos mitades de hasta 2 fichas marcadas (máx. 9).", "min": 1, "max": 2, "price": 4},
	"espejo": {"name": "Estampita del Espejo", "desc": "1 ficha marcada se vuelve doble de su número mayor.", "min": 1, "max": 1, "price": 4},
	"fortuna": {"name": "Estampita de la Fortuna", "desc": "Duplica tu dinero (máximo +$20).", "min": 0, "max": 0, "price": 4},
	"resta": {"name": "Estampita de la Resta", "desc": "Resta 1 a las dos mitades de hasta 2 fichas marcadas (mín. 0).", "min": 1, "max": 2, "price": 3},
	"trueque": {"name": "Estampita del Trueque", "desc": "Marcá 2 fichas: la primera se vuelve una copia de la segunda.", "min": 2, "max": 2, "price": 4},
	"doble": {"name": "Estampita del Doble", "desc": "1 ficha marcada se vuelve doble de su número menor.", "min": 1, "max": 1, "price": 3},
	"santo": {"name": "Estampita del Santo", "desc": "Suma 2 fichas al azar con mejora a tu colección (y a tu mano).", "min": 0, "max": 0, "price": 5},
	"caridad": {"name": "Estampita de la Caridad", "desc": "+$3 por cada amuleto que tengas (máximo +$15).", "min": 0, "max": 0, "price": 4},
	"maestro": {"name": "Estampita del Maestro", "desc": "Sube 1 nivel la última jugada que hiciste en esta ronda.", "min": 0, "max": 0, "price": 4, "round": true},
	"tiempo": {"name": "Estampita del Tiempo", "desc": "+1 turno en esta ronda.", "min": 0, "max": 0, "price": 5, "round": true},
	"viento": {"name": "Estampita del Viento", "desc": "+2 descartes en esta ronda.", "min": 0, "max": 0, "price": 3, "round": true},
	"rayo": {"name": "Estampita del Rayo", "desc": "Hasta 3 fichas marcadas vuelven al pozo y robás otras (no gasta descarte).", "min": 1, "max": 3, "price": 3, "round": true},
	"fe": {"name": "Estampita de la Fe", "desc": "Tu próxima jugada en esta ronda vale x2 Mult.", "min": 0, "max": 0, "price": 4, "round": true},
	"diablo": {"name": "Estampita del Diablo", "desc": "Destruye 1 ficha marcada y te da $6.", "min": 1, "max": 1, "price": 3},
	"estrella": {"name": "Estampita de la Estrella", "desc": "Hasta 3 fichas marcadas ganan una mejora al azar.", "min": 1, "max": 3, "price": 5},
	"rueda": {"name": "Estampita de la Rueda", "desc": "Las mitades de hasta 2 fichas marcadas cambian a números al azar.", "min": 1, "max": 2, "price": 3},
	"torre": {"name": "Estampita de la Torre", "desc": "Destruye hasta 3 fichas marcadas y te da $2 por cada una.", "min": 1, "max": 3, "price": 4},
	"ermitano": {"name": "Estampita del Ermitaño", "desc": "+$1 por cada 3 fichas de tu colección (máximo +$12).", "min": 0, "max": 0, "price": 4},
	"templanza": {"name": "Estampita de la Templanza", "desc": "Hasta 3 fichas marcadas pierden su mejora y te dan $3 cada una.", "min": 1, "max": 3, "price": 2},
	"mundo": {"name": "Estampita del Mundo", "desc": "Sube 1 nivel todas las jugadas.", "min": 0, "max": 0, "price": 8},
	"sol": {"name": "Estampita del Sol", "desc": "Sube 1 nivel Suelta, Pareja y Doble.", "min": 0, "max": 0, "price": 4},
	"luna": {"name": "Estampita de la Luna", "desc": "Sube 1 nivel Palo, Escalera y Capicúa.", "min": 0, "max": 0, "price": 5},
	"carro": {"name": "Estampita del Carro", "desc": "Podés jugar 1 ficha más por turno en esta ronda.", "min": 0, "max": 0, "price": 4, "round": true},
	"juicio": {"name": "Estampita del Juicio", "desc": "Robás 2 fichas del pozo a tu mano.", "min": 0, "max": 0, "price": 3, "round": true},
	"colmena": {"name": "Estampita de la Colmena", "desc": "Copia hasta 2 fichas marcadas (sin su mejora) a tu colección y tu mano.", "min": 1, "max": 2, "price": 5},
	"dado": {"name": "Estampita del Dado", "desc": "1 ficha marcada se vuelve una ficha al azar con mejora.", "min": 1, "max": 1, "price": 3},
}


static func ids() -> Array:
	return DEFS.keys()


static func display_name(id: String) -> String:
	return DEFS[id]["name"]


static func description(id: String) -> String:
	return DEFS[id]["desc"]


static func price(id: String) -> int:
	return DEFS[id]["price"]


## Devuelve "" si se puede usar con esas fichas, o el motivo.
static func why_not(id: String, targets: Array[Tile]) -> String:
	var d: Dictionary = DEFS[id]
	if targets.size() < d["min"]:
		return Lang.t("Marcá %d ficha%s primero (clic derecho, o mantenela apretada en el celular).") % [d["min"], "" if d["min"] == 1 else "s"]
	if targets.size() > d["max"]:
		if d["max"] == 0:
			return ""
		if d["max"] == 1:
			return Lang.t("Esta estampita acepta 1 sola ficha marcada.")
		return Lang.t("Esta estampita acepta hasta %d fichas marcadas.") % d["max"]
	return ""


## Aplica la estampita. `rs` puede ser null si no hay ronda (las que usan fichas lo necesitan).
static func apply(id: String, run: RunState, rs: RoundState, targets: Array[Tile]) -> String:
	var err := why_not(id, targets)
	if err != "":
		return err
	if DEFS[id].get("round", false) and rs == null:
		return "Esta estampita se usa durante una ronda."
	if DEFS[id]["max"] == 0:
		targets = []
	match id:
		"oro":
			for t in targets:
				t.enhancement = Tile.Enhancement.GOLD
		"cristal":
			for t in targets:
				t.enhancement = Tile.Enhancement.GLASS
		"fuego":
			for t in targets:
				t.enhancement = Tile.Enhancement.FIRE
		"piedra":
			for t in targets:
				t.enhancement = Tile.Enhancement.STONE
		"gemelo":
			var copy := Tile.new(targets[0].a, targets[0].b, targets[0].enhancement)
			run.collection.append(copy)
			if rs:
				rs.hand.append(copy)
		"tijera":
			for t in targets:
				run.collection.erase(t)
				if rs:
					rs.hand.erase(t)
		"suma":
			for t in targets:
				t.a = mini(t.a + 1, MAX_PIP)
				t.b = mini(t.b + 1, MAX_PIP)
		"espejo":
			var hi := maxi(targets[0].a, targets[0].b)
			targets[0].a = hi
			targets[0].b = hi
		"fortuna":
			run.money += mini(run.money, 20)
		"resta":
			for t in targets:
				t.a = maxi(t.a - 1, 0)
				t.b = maxi(t.b - 1, 0)
		"trueque":
			targets[0].a = targets[1].a
			targets[0].b = targets[1].b
			targets[0].enhancement = targets[1].enhancement
		"doble":
			var lo := mini(targets[0].a, targets[0].b)
			targets[0].a = lo
			targets[0].b = lo
		"santo":
			var rng := run.rng.stream("estampitas")
			for i in 2:
				var a := rng.randi_range(0, 6)
				var b := rng.randi_range(0, 6)
				var t := Tile.new(mini(a, b), maxi(a, b), rng.randi_range(1, Tile.Enhancement.size() - 1))
				run.collection.append(t)
				if rs:
					rs.hand.append(t)
		"caridad":
			run.money += mini(3 * run.amuletos.size(), 15)
		"maestro":
			if rs.jugadas_played.is_empty():
				return "Jugá al menos una vez en esta ronda primero."
			var j: int = rs.jugadas_played.back()
			run.levels[j] = run.levels.get(j, 1) + 1
		"tiempo":
			rs.turns_left += 1
		"viento":
			rs.discards_left += 2
		"rayo":
			for t in targets:
				rs.hand.erase(t)
			rs.pozo.put_bottom(targets)
			rs.refill_hand()
		"fe":
			rs.bonus_xmult *= 2.0
		"diablo":
			run.collection.erase(targets[0])
			if rs:
				rs.hand.erase(targets[0])
			run.money += 6
		"estrella":
			var rng := run.rng.stream("estampitas")
			for t in targets:
				t.enhancement = rng.randi_range(1, Tile.Enhancement.size() - 1)
		"rueda":
			var rng := run.rng.stream("estampitas")
			for t in targets:
				t.a = rng.randi_range(0, 6)
				t.b = rng.randi_range(0, 6)
		"torre":
			for t in targets:
				run.collection.erase(t)
				if rs:
					rs.hand.erase(t)
			run.money += 2 * targets.size()
		"ermitano":
			run.money += mini(run.collection.size() / 3, 12)
		"templanza":
			for t in targets:
				if t.enhancement != Tile.Enhancement.NONE:
					t.enhancement = Tile.Enhancement.NONE
					run.money += 3
		"mundo":
			for j in Scoring.Jugada.values():
				run.levels[j] = run.levels.get(j, 1) + 1
		"sol":
			for j in [Scoring.Jugada.SUELTA, Scoring.Jugada.PAREJA, Scoring.Jugada.DOBLE]:
				run.levels[j] = run.levels.get(j, 1) + 1
		"luna":
			for j in [Scoring.Jugada.PALO, Scoring.Jugada.ESCALERA, Scoring.Jugada.CAPICUA]:
				run.levels[j] = run.levels.get(j, 1) + 1
		"carro":
			rs.max_tiles += 1
		"juicio":
			rs.hand.append_array(rs.pozo.draw(2))
		"colmena":
			for t in targets:
				var copy := Tile.new(t.a, t.b)
				run.collection.append(copy)
				if rs:
					rs.hand.append(copy)
		"dado":
			var rng := run.rng.stream("estampitas")
			var a := rng.randi_range(0, 6)
			var b := rng.randi_range(0, 6)
			targets[0].a = mini(a, b)
			targets[0].b = maxi(a, b)
			targets[0].enhancement = rng.randi_range(1, Tile.Enhancement.size() - 1)
	return ""
