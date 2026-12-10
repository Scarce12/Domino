extends Amuleto
## Las fichas de Fuego también dan x1.3 Mult.


func _init() -> void:
	id = "el_mago"
	display_name = "El Mago"
	description = "Las fichas de Fuego también dan x1.3 Mult."
	price = 8
	rarity = 2


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.enhancement == Tile.Enhancement.FIRE:
		result.times_mult(display_name, 1.3)
