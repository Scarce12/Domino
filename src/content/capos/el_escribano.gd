extends Capo
## Antes de cada turno le pone candado a 2 fichas de tu mano.


func _init() -> void:
	id = "el_escribano"
	display_name = "El Escribano"
	description = "Antes de cada turno le pone candado a 2 fichas de tu mano: ese turno no se pueden jugar ni descartar."


func act(rs: RoundState) -> Dictionary:
	if rs.hand.size() < 3:
		return {}
	var pool := rs.hand.duplicate()
	RunRng.shuffle(pool, rs.rng)
	for i in 2:
		rs.locked.append(pool[i])
	return {"kind": "lock", "tiles": rs.locked.duplicate()}
