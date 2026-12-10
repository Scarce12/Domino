extends Amuleto
## +3 Mult por cada mitad con un 5.


func _init() -> void:
	id = "cinco_de_oro"
	display_name = "Cinco de Oro"
	description = "+3 Mult por cada mitad con un 5."
	price = 5
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	var fives := int(tile.a == 5) + int(tile.b == 5)
	if fives > 0:
		result.add_mult(display_name, 3 * fives)
