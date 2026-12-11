extends Capo
## Antes de cada turno da vuelta 2 fichas de tu mano: quedan boca abajo.


func _init() -> void:
	id = "el_ilusionista"
	display_name = "El Ilusionista"
	description = "Antes de cada turno da vuelta 2 fichas de tu mano: no ves sus números hasta jugarlas."


func act(rs: RoundState) -> Dictionary:
	var up: Array = rs.hand.filter(func(t): return not rs.face_down.has(t))
	if up.is_empty():
		return {}
	RunRng.shuffle(up, rs.rng)
	var flipped: Array[Tile] = []
	for i in mini(2, up.size()):
		flipped.append(up[i])
		rs.face_down.append(up[i])
	return {"kind": "flip", "tiles": flipped}
