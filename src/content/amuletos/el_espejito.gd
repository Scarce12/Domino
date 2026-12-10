extends Amuleto
## +20 Fichas por cada ficha doble jugada.


func _init() -> void:
	id = "el_espejito"
	display_name = "El Espejito"
	description = "+20 Fichas por cada ficha doble jugada."
	price = 4
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.is_double():
		result.add_chips(display_name, 20)
