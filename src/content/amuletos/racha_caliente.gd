extends Amuleto
## Gana x0.25 Mult cada vez que jugás 3 fichas o más.


func _init() -> void:
	id = "racha_caliente"
	display_name = "Racha Caliente"
	description = "Gana x0.25 Mult cada vez que jugás 3 fichas o más."
	price = 8
	rarity = 2


func describe() -> String:
	return Lang.t("%s (ahora: x%.2f Mult)") % [description, 1.0 + float(state.get("x", 0.0))]


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var x := float(state.get("x", 0.0))
	if x > 0.0:
		result.times_mult(display_name, 1.0 + x)


func on_played(_result: PlayResult, ctx: Dictionary) -> void:
	if (ctx["placements"] as Array).size() >= 3:
		state["x"] = float(state.get("x", 0.0)) + 0.25
