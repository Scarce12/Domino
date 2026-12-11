extends Capo
## Antes de cada turno te roba la ficha más alta de la mano (robás otra del pozo).


func _init() -> void:
	id = "el_carterista"
	display_name = "El Carterista"
	description = "Antes de cada turno te roba la ficha más alta de la mano (robás otra del pozo)."


func act(rs: RoundState) -> Dictionary:
	if rs.hand.is_empty() or rs.pozo.is_empty():
		return {}
	var best: Tile = rs.hand[0]
	for t in rs.hand:
		if t.pips() > best.pips():
			best = t
	rs.hand.erase(best)
	rs.face_down.erase(best)
	rs.pozo.put_bottom([best])
	rs.refill_hand()
	return {"kind": "steal", "tiles": [best]}
