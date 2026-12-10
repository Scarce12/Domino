extends Amuleto
## Gana +2 Mult cada vez que jugás una Capicúa.


func _init() -> void:
	id = "coleccionista"
	display_name = "El Coleccionista"
	description = "Gana +2 Mult cada vez que jugás una Capicúa."
	price = 6
	rarity = 1


func describe() -> String:
	return Lang.t("%s (ahora: +%d Mult)") % [description, int(state.get("mult", 0))]


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var m := int(state.get("mult", 0))
	if m > 0:
		result.add_mult(display_name, m)


func on_played(result: PlayResult, _ctx: Dictionary) -> void:
	if result.jugada in [Scoring.Jugada.CAPICUA, Scoring.Jugada.CAPICUA_REAL]:
		state["mult"] = int(state.get("mult", 0)) + 2
