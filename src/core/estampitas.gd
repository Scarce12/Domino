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
		return "Marcá %d ficha%s con clic derecho primero." % [d["min"], "" if d["min"] == 1 else "s"]
	if targets.size() > d["max"]:
		if d["max"] == 0:
			return ""
		return "Esta estampita acepta hasta %d ficha%s marcada%s." % [d["max"], "" if d["max"] == 1 else "s",
				"" if d["max"] == 1 else "s"]
	return ""


## Aplica la estampita. `rs` puede ser null si no hay ronda (las que usan fichas lo necesitan).
static func apply(id: String, run: RunState, rs: RoundState, targets: Array[Tile]) -> String:
	var err := why_not(id, targets)
	if err != "":
		return err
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
	return ""
