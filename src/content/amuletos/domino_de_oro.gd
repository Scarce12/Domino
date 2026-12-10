extends Amuleto
## x3 Mult en cada turno.


func _init() -> void:
	id = "domino_de_oro"
	display_name = "El Dominó de Oro"
	description = "x3 Mult en cada turno."
	price = 12
	rarity = 3


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	result.times_mult(display_name, 3.0)
