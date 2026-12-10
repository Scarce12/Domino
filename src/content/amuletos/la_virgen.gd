extends Amuleto
## Al empezar cada ronda, 3 fichas de tu mano sin mejora se vuelven de Cristal.


func _init() -> void:
	id = "la_virgen"
	display_name = "La Virgen del Bar"
	description = "Al empezar cada ronda, 3 fichas de tu mano sin mejora se vuelven de Cristal."
	price = 11
	rarity = 3


func on_round_start(rs: RoundState) -> void:
	var n := 0
	for t in rs.hand:
		if n < 3 and t.enhancement == Tile.Enhancement.NONE:
			t.enhancement = Tile.Enhancement.GLASS
			n += 1
