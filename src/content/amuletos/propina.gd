extends Amuleto


func _init() -> void:
	id = "propina"
	display_name = "La Propina"
	description = "+$1 en cada jugada que valga 150 puntos o más."
	price = 5
	rarity = 0

func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	if result.chips * result.mult >= 150.0:
		result.add_money(display_name, 1)
