extends Amuleto


func _init() -> void:
	id = "reloj_de_arena"
	display_name = "Reloj de Arena"
	description = "Las fichas puntúan una vez más por cada turno que ya jugaste en la ronda."
	price = 14
	rarity = 3

func tile_repetitions(_tile: Tile, _index: int, ctx: Dictionary) -> int:
	return int(ctx.get("turn_number", 0))
