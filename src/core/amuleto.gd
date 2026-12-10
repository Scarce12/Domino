class_name Amuleto
extends RefCounted
## Clase base de los amuletos (modificadores permanentes).
## Cada amuleto concreto vive en src/content/amuletos/ y redefine solo los ganchos que usa.
##
## `ctx` contiene: "chain_before" (Chain), "placements" (Array[Placement]), "jugada" (Scoring.Jugada),
## y lo que agregue RoundState: "turns_left", "is_last_turn", "money", "pozo_size", "discards_left",
## "discards_used", "turn_number" (jugadas ya hechas en la ronda), "hand_left" (fichas que quedan en la mano
## después de jugar), "collection_size", "amuleto_count", "distinct_jugadas" (tipos distintos ya jugados).
##
## IMPORTANTE: on_tile_scored / on_play_scored también se llaman en la vista previa, así que no deben
## modificar `state`. Los amuletos que crecen usan on_played (solo jugadas reales).

enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }

var id: String = ""
var display_name: String = ""
var description: String = ""
var price: int = 5
var rarity: int = Rarity.COMMON
## Estado persistente (amuletos que crecen). Se guarda con la partida.
var state: Dictionary = {}
## Efecto oculto (Pactos, Juegos, Apuestas): no se muestra ni ocupa lugar.
var hidden: bool = false


## Descripción para mostrar (los amuletos con estado la redefinen para mostrar su valor actual).
func describe() -> String:
	return Lang.t(description)


## Al empezar cada ronda: puede cambiar turnos, descartes, tamaño de mano o fichas por turno.
func modify_round(_rs: RoundState) -> void:
	pass


## Cuántas veces EXTRA puntúa la ficha número `index` de la jugada.
func tile_repetitions(_tile: Tile, _index: int, _ctx: Dictionary) -> int:
	return 0


## Se llama después de sumar los puntos de cada ficha jugada (y su mejora).
func on_tile_scored(_result: PlayResult, _tile: Tile, _ctx: Dictionary) -> void:
	pass


## Se llama una vez por turno, después de puntuar todas las fichas.
func on_play_scored(_result: PlayResult, _ctx: Dictionary) -> void:
	pass


## Solo en jugadas confirmadas (nunca en la vista previa). Para amuletos que crecen.
func on_played(_result: PlayResult, _ctx: Dictionary) -> void:
	pass


## Líneas extra de dinero al cobrar una ronda ganada: [{ "label": String, "amount": int }].
func cash_out_lines(_rs: RoundState) -> Array[Dictionary]:
	return []


## Aumento del tope de interés.
func interest_cap_bonus() -> int:
	return 0


## Al empezar la ronda, con la mano ya repartida (puede cambiar fichas de la mano).
func on_round_start(_rs: RoundState) -> void:
	pass


## Al descartar fichas (solo en descartes reales).
func on_discard(_tiles: Array[Tile], _rs: RoundState) -> void:
	pass


## Plata extra al venderlo (La Chancha).
func sell_bonus() -> int:
	return 0


## Descuento en los precios de la tienda.
func price_discount() -> int:
	return 0


## Si es true, el Capo no puede anular fichas.
func prevents_debuff() -> bool:
	return false
