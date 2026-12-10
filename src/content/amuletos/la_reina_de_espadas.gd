extends Amuleto
## x1.5 Mult por cada ficha doble jugada.


func _init() -> void:
	id = "la_reina_de_espadas"
	display_name = "La Reina de Espadas"
	description = "x1.5 Mult por cada ficha doble jugada."
	price = 11
	rarity = 3


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.is_double():
		result.times_mult(display_name, 1.5)
