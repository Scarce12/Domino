class_name Juegos
extends RefCounted
## Juegos iniciales: con qué fichas y ventajas empieza la run. Se desbloquean jugando (ver Profile).

const DEFS := {
	"clasico": {"name": "Juego Clásico", "desc": "Las 28 fichas de siempre. Sin vueltas.",
			"color": "c9a86a", "unlock": ""},
	"bar": {"name": "Juego del Bar", "desc": "Empezás con el amuleto Café Cortado y +1 descarte por ronda.",
			"color": "8a4a2a", "unlock": "Ganale a la Mesa 2.", "mod": {"discards": 1}},
	"dorado": {"name": "Juego Dorado", "desc": "4 fichas Doradas al azar, pero empezás sin un peso.",
			"color": "e0b440", "unlock": "Juntá $25 en una run."},
	"santero": {"name": "Juego del Santero", "desc": "Empezás con 2 estampitas al azar y +1 lugar para estampitas.",
			"color": "5a7ac8", "unlock": "Usá 10 estampitas (en total).", "mod": {"consumable_slots": 1}},
	"pesado": {"name": "Juego Pesado", "desc": "Sin las fichas con blanco: 21 fichas. -1 descarte por ronda.",
			"color": "6a6a7a", "unlock": "Ganale a la Mesa 4.", "mod": {"discards": -1}},
	"nueve": {"name": "Juego Doble Nueve", "desc": "Fichas del 0 al 9: 55 fichas. Objetivos +40%.",
			"color": "8a3a8a", "unlock": "Ganá una run.", "mod": {"target": 1.4}},
}


static func ids() -> Array:
	return DEFS.keys()


static func modifier(id: String) -> RunModifier:
	return RunModifier.new(DEFS[id]["name"], DEFS[id].get("mod", {}))


## Aplica los cambios iniciales del juego elegido a una run recién creada.
static func setup(id: String, run: RunState) -> void:
	var rng := run.rng.stream("inicio")
	match id:
		"bar":
			run.amuletos.append(Catalog.create_amuleto("cortado"))
		"dorado":
			var pool := run.collection.duplicate()
			RunRng.shuffle(pool, rng)
			for i in 4:
				pool[i].enhancement = Tile.Enhancement.GOLD
			run.money = 0
		"santero":
			var ids: Array = Estampitas.DEFS.keys()
			for i in 2:
				run.consumables.append(ids[rng.randi_range(0, ids.size() - 1)])
		"pesado":
			run.collection = run.collection.filter(func(t): return not t.has(0))
		"nueve":
			run.collection = Pozo.standard_set(9)
