extends Amuleto
## +2 Mult por cada mitad en blanco.


func _init() -> void:
	id = "el_cero"
	display_name = "El Cero"
	description = "+2 Mult por cada mitad en blanco."
	price = 4
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	var n := int(tile.a == 0) + int(tile.b == 0)
	if n > 0:
		result.add_mult(display_name, 2 * n)
