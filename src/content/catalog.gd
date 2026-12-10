class_name Catalog
extends RefCounted
## Lista explícita de todo el contenido (los directorios no se pueden listar de forma fiable en un juego exportado).

const AMULETOS := {
	"ficha_de_la_suerte": preload("res://src/content/amuletos/ficha_de_la_suerte.gd"),
	"el_contador": preload("res://src/content/amuletos/el_contador.gd"),
	"mate_cocido": preload("res://src/content/amuletos/mate_cocido.gd"),
	"la_blanca": preload("res://src/content/amuletos/la_blanca.gd"),
	"cinco_de_oro": preload("res://src/content/amuletos/cinco_de_oro.gd"),
	"plata_dulce": preload("res://src/content/amuletos/plata_dulce.gd"),
	"vino_tinto": preload("res://src/content/amuletos/vino_tinto.gd"),
	"dos_gotas": preload("res://src/content/amuletos/dos_gotas.gd"),
	"trebol": preload("res://src/content/amuletos/trebol.gd"),
	"seis_pesado": preload("res://src/content/amuletos/seis_pesado.gd"),
	"tirador": preload("res://src/content/amuletos/tirador.gd"),
	"pozo_profundo": preload("res://src/content/amuletos/pozo_profundo.gd"),
	"abuela_rosa": preload("res://src/content/amuletos/abuela_rosa.gd"),
	"la_ultima_copa": preload("res://src/content/amuletos/la_ultima_copa.gd"),
	"billetera_flaca": preload("res://src/content/amuletos/billetera_flaca.gd"),
	"manos_rapidas": preload("res://src/content/amuletos/manos_rapidas.gd"),
	"bolsillo": preload("res://src/content/amuletos/bolsillo.gd"),
	"coleccionista": preload("res://src/content/amuletos/coleccionista.gd"),
	"hormiga": preload("res://src/content/amuletos/hormiga.gd"),
	"ahorrista": preload("res://src/content/amuletos/ahorrista.gd"),
	"el_baston": preload("res://src/content/amuletos/el_baston.gd"),
	"el_escalador": preload("res://src/content/amuletos/el_escalador.gd"),
	"el_espejo": preload("res://src/content/amuletos/el_espejo.gd"),
	"doble_o_nada": preload("res://src/content/amuletos/doble_o_nada.gd"),
	"martillo": preload("res://src/content/amuletos/martillo.gd"),
	"eco": preload("res://src/content/amuletos/eco.gd"),
	"racha_caliente": preload("res://src/content/amuletos/racha_caliente.gd"),
	"interes_compuesto": preload("res://src/content/amuletos/interes_compuesto.gd"),
	"domino_de_oro": preload("res://src/content/amuletos/domino_de_oro.gd"),
	"la_banca": preload("res://src/content/amuletos/la_banca.gd"),
}

const CAPOS := {
	"el_mudo": preload("res://src/content/capos/el_mudo.gd"),
	"la_viuda": preload("res://src/content/capos/la_viuda.gd"),
	"el_manco": preload("res://src/content/capos/el_manco.gd"),
	"el_tuerto": preload("res://src/content/capos/el_tuerto.gd"),
	"el_avaro": preload("res://src/content/capos/el_avaro.gd"),
	"el_tahur": preload("res://src/content/capos/el_tahur.gd"),
	"la_sombra": preload("res://src/content/capos/la_sombra.gd"),
	"el_cobrador": preload("res://src/content/capos/el_cobrador.gd"),
	"el_rencoroso": preload("res://src/content/capos/el_rencoroso.gd"),
}

static var _rarity_cache: Dictionary = {}


static func amuleto_ids() -> Array:
	return AMULETOS.keys()


static func create_amuleto(id: String) -> Amuleto:
	return AMULETOS[id].new()


static func amuleto_rarity(id: String) -> int:
	if not _rarity_cache.has(id):
		_rarity_cache[id] = create_amuleto(id).rarity
	return _rarity_cache[id]


static func capo_ids() -> Array:
	return CAPOS.keys()


static func create_capo(id: String) -> Capo:
	return CAPOS[id].new()
