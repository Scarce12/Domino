extends Capo


func _init() -> void:
	id = "el_borracho"
	display_name = "El Borracho"
	description = "Después de cada jugada, tu ficha más alta vuelve al pozo."

func on_played(_result: PlayResult, rs: RoundState) -> void:
	var best: Tile = null
	for t in rs.hand:
		if best == null or t.pips() > best.pips():
			best = t
	if best:
		rs.hand.erase(best)
		var back: Array[Tile] = [best]
		rs.pozo.put_bottom(back)
