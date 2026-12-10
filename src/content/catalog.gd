class_name Catalog
extends RefCounted
## Lista explícita de todo el contenido (los directorios no se pueden listar de forma fiable en un juego exportado).

const AMULETOS := {
	"ficha_de_la_suerte": preload("res://src/content/amuletos/ficha_de_la_suerte.gd"),
	"el_contador": preload("res://src/content/amuletos/el_contador.gd"),
	"abuela_rosa": preload("res://src/content/amuletos/abuela_rosa.gd"),
	"mate_cocido": preload("res://src/content/amuletos/mate_cocido.gd"),
	"el_escalador": preload("res://src/content/amuletos/el_escalador.gd"),
	"cinco_de_oro": preload("res://src/content/amuletos/cinco_de_oro.gd"),
	"billetera_flaca": preload("res://src/content/amuletos/billetera_flaca.gd"),
	"la_blanca": preload("res://src/content/amuletos/la_blanca.gd"),
	"el_espejo": preload("res://src/content/amuletos/el_espejo.gd"),
	"la_ultima_copa": preload("res://src/content/amuletos/la_ultima_copa.gd"),
	"plata_dulce": preload("res://src/content/amuletos/plata_dulce.gd"),
}


static func amuleto_ids() -> Array:
	return AMULETOS.keys()


static func create_amuleto(id: String) -> Amuleto:
	return AMULETOS[id].new()
