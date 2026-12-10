extends Amuleto


func _init() -> void:
	id = "sombrero_de_copa"
	display_name = "Sombrero de Copa"
	description = "Al empezar cada ronda, 2 fichas de tu mano sin mejora ganan una mejora al azar."
	price = 8
	rarity = 2

func on_round_start(rs: RoundState) -> void:
	var n := 0
	for t in rs.hand:
		if t.enhancement == Tile.Enhancement.NONE and n < 2:
			t.enhancement = [Tile.Enhancement.GOLD, Tile.Enhancement.GLASS, Tile.Enhancement.FIRE,
					Tile.Enhancement.STONE][(t.a * 7 + t.b + n) % 4]
			n += 1
