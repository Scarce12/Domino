extends Amuleto
## Las fichas de Piedra también dan x1.5 Mult.


func _init() -> void:
	id = "el_herrero"
	display_name = "El Herrero"
	description = "Las fichas de Piedra también dan x1.5 Mult."
	price = 8
	rarity = 2


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.enhancement == Tile.Enhancement.STONE:
		result.times_mult(display_name, 1.5)
