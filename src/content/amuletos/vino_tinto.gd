extends Amuleto
## +4 Mult en cada turno.


func _init() -> void:
	id = "vino_tinto"
	display_name = "Vino Tinto"
	description = "+4 Mult en cada turno."
	price = 4
	rarity = 0


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	result.add_mult(display_name, 4)
