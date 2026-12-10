extends Amuleto
## Gana +4 Fichas cada turno que jugás.


func _init() -> void:
	id = "hormiga"
	display_name = "La Hormiga"
	description = "Gana +4 Fichas cada turno que jugás."
	price = 6
	rarity = 1


func describe() -> String:
	return Lang.t("%s (ahora: +%d Fichas)") % [description, int(state.get("chips", 0))]


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var c := int(state.get("chips", 0))
	if c > 0:
		result.add_chips(display_name, c)


func on_played(_result: PlayResult, _ctx: Dictionary) -> void:
	state["chips"] = int(state.get("chips", 0)) + 4
