extends Amuleto
## +3 Mult por cada amuleto que tengas.


func _init() -> void:
	id = "el_pulpo"
	display_name = "El Pulpo"
	description = "+3 Mult por cada amuleto que tengas."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	result.add_mult(display_name, 3 * int(ctx.get("amuleto_count", 1)))
