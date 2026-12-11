extends Capo
## Antes de cada turno pone una ficha suya en una punta de la mesa.


func _init() -> void:
	id = "el_albanil"
	display_name = "El Albañil"
	description = "Antes de cada turno pone una ficha suya en una punta de la mesa (y cambia el número que hay que seguir)."


func act(rs: RoundState) -> Dictionary:
	var sides := rs.allowed_sides()
	var side: int = sides[rs.rng.randi_range(0, sides.size() - 1)]
	var top := 6
	for t in rs.hand:
		top = maxi(top, maxi(t.a, t.b))
	var t: Tile
	if rs.chain.is_empty():
		t = Tile.new(rs.rng.randi_range(0, top), rs.rng.randi_range(0, top))
	else:
		t = Tile.new(rs.chain.end_value(side), rs.rng.randi_range(0, top))
	rs.chain.place(t, side)
	return {"kind": "brick", "tiles": [t], "side": side}
