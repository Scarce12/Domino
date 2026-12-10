extends Amuleto


func _init() -> void:
	id = "la_ola"
	display_name = "La Ola"
	description = "Las fichas de una Escalera puntúan dos veces."
	price = 8
	rarity = 2

func tile_repetitions(_tile: Tile, _index: int, ctx: Dictionary) -> int:
	return 1 if ctx["jugada"] == Scoring.Jugada.ESCALERA else 0
