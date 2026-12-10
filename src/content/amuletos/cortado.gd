extends Amuleto


func _init() -> void:
	id = "cortado"
	display_name = "Café Cortado"
	description = "+15 Fichas y +2 Mult en cada turno."
	price = 5
	rarity = 0

func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	result.add_chips(display_name, 15)
	result.add_mult(display_name, 2)
