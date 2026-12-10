extends Amuleto


func _init() -> void:
	id = "gato_negro"
	display_name = "El Gato Negro"
	description = "x2 Mult, pero perdés $1 en cada jugada."
	price = 8
	rarity = 2

func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	result.times_mult(display_name, 2.0)
	result.add_money(display_name, -1)
