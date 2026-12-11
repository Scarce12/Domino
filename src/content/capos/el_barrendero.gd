extends Capo
## Antes de cada turno barre la ficha de una punta de la mesa.


func _init() -> void:
	id = "el_barrendero"
	display_name = "El Barrendero"
	description = "Antes de cada turno barre de la mesa la ficha de una punta."


func act(rs: RoundState) -> Dictionary:
	if rs.chain.size() < 2:
		return {}
	var sides := rs.allowed_sides()
	var side: int = sides[rs.rng.randi_range(0, sides.size() - 1)]
	var t := rs.chain.remove_end(side)
	return {"kind": "sweep", "tiles": [t], "side": side}
