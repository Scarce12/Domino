extends Amuleto
## Podés jugar 1 ficha más por turno.


func _init() -> void:
	id = "manos_rapidas"
	display_name = "Manos Rápidas"
	description = "Podés jugar 1 ficha más por turno."
	price = 7
	rarity = 1


func modify_round(rs: RoundState) -> void:
	rs.max_tiles += 1
