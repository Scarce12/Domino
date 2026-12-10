extends Amuleto
## +20 Fichas en cada turno.


func _init() -> void:
	id = "mate_cocido"
	display_name = "Mate Cocido"
	description = "+20 Fichas en cada turno."
	price = 4


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	result.add_chips(display_name, 20)
