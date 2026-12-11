extends Capo
## Antes de cada turno te cambia 2 fichas de la mano por otras del pozo.


func _init() -> void:
	id = "el_barajador"
	display_name = "El Barajador"
	description = "Antes de cada turno te cambia 2 fichas de la mano por otras del pozo."


func act(rs: RoundState) -> Dictionary:
	if rs.hand.is_empty() or rs.pozo.is_empty():
		return {}
	var pool := rs.hand.duplicate()
	RunRng.shuffle(pool, rs.rng)
	var taken: Array[Tile] = []
	for i in mini(2, pool.size()):
		taken.append(pool[i])
	for t in taken:
		rs.hand.erase(t)
		rs.face_down.erase(t)
	# Las tuyas van al fondo: las que robás son otras
	var fresh := rs.pozo.draw(taken.size())
	rs.pozo.put_bottom(taken)
	rs.hand.append_array(fresh)
	return {"kind": "swap", "tiles": taken}
