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
	"el_uno": preload("res://src/content/amuletos/el_uno.gd"),
	"tres_reyes": preload("res://src/content/amuletos/tres_reyes.gd"),
	"cuatro_vientos": preload("res://src/content/amuletos/cuatro_vientos.gd"),
	"la_escoba": preload("res://src/content/amuletos/la_escoba.gd"),
	"medialuna": preload("res://src/content/amuletos/medialuna.gd"),
	"cortado": preload("res://src/content/amuletos/cortado.gd"),
	"cenicero": preload("res://src/content/amuletos/cenicero.gd"),
	"farol": preload("res://src/content/amuletos/farol.gd"),
	"la_radio": preload("res://src/content/amuletos/la_radio.gd"),
	"luna_sola": preload("res://src/content/amuletos/luna_sola.gd"),
	"mosqueteros": preload("res://src/content/amuletos/mosqueteros.gd"),
	"la_chancha": preload("res://src/content/amuletos/la_chancha.gd"),
	"propina": preload("res://src/content/amuletos/propina.gd"),
	"termo": preload("res://src/content/amuletos/termo.gd"),
	"media_hora": preload("res://src/content/amuletos/media_hora.gd"),
	"contrabandista": preload("res://src/content/amuletos/contrabandista.gd"),
	"bandoneon": preload("res://src/content/amuletos/bandoneon.gd"),
	"reloj_de_bolsillo": preload("res://src/content/amuletos/reloj_de_bolsillo.gd"),
	"los_gemelos": preload("res://src/content/amuletos/los_gemelos.gd"),
	"el_diario": preload("res://src/content/amuletos/el_diario.gd"),
	"el_sereno": preload("res://src/content/amuletos/el_sereno.gd"),
	"pajarito": preload("res://src/content/amuletos/pajarito.gd"),
	"paraguas": preload("res://src/content/amuletos/paraguas.gd"),
	"abanico": preload("res://src/content/amuletos/abanico.gd"),
	"la_pava": preload("res://src/content/amuletos/la_pava.gd"),
	"el_joyero": preload("res://src/content/amuletos/el_joyero.gd"),
	"la_cantera": preload("res://src/content/amuletos/la_cantera.gd"),
	"prestamista": preload("res://src/content/amuletos/prestamista.gd"),
	"partitura": preload("res://src/content/amuletos/partitura.gd"),
	"la_yapa": preload("res://src/content/amuletos/la_yapa.gd"),
	"la_ola": preload("res://src/content/amuletos/la_ola.gd"),
	"el_puente": preload("res://src/content/amuletos/el_puente.gd"),
	"telescopio": preload("res://src/content/amuletos/telescopio.gd"),
	"bola_de_nieve": preload("res://src/content/amuletos/bola_de_nieve.gd"),
	"gato_negro": preload("res://src/content/amuletos/gato_negro.gd"),
	"sombrero_de_copa": preload("res://src/content/amuletos/sombrero_de_copa.gd"),
	"rey_de_la_mesa": preload("res://src/content/amuletos/rey_de_la_mesa.gd"),
	"reloj_de_arena": preload("res://src/content/amuletos/reloj_de_arena.gd"),
	"fenix": preload("res://src/content/amuletos/fenix.gd"),
	"alquimista": preload("res://src/content/amuletos/alquimista.gd"),
	"la_picada": preload("res://src/content/amuletos/la_picada.gd"),
	"fernet": preload("res://src/content/amuletos/fernet.gd"),
	"el_cero": preload("res://src/content/amuletos/el_cero.gd"),
	"dos_por_dos": preload("res://src/content/amuletos/dos_por_dos.gd"),
	"el_impar": preload("res://src/content/amuletos/el_impar.gd"),
	"el_par": preload("res://src/content/amuletos/el_par.gd"),
	"la_birome": preload("res://src/content/amuletos/la_birome.gd"),
	"el_sifon": preload("res://src/content/amuletos/el_sifon.gd"),
	"la_grandota": preload("res://src/content/amuletos/la_grandota.gd"),
	"la_chiquita": preload("res://src/content/amuletos/la_chiquita.gd"),
	"el_madrugador": preload("res://src/content/amuletos/el_madrugador.gd"),
	"el_trasnochado": preload("res://src/content/amuletos/el_trasnochado.gd"),
	"la_libreta": preload("res://src/content/amuletos/la_libreta.gd"),
	"la_propina": preload("res://src/content/amuletos/la_propina.gd"),
	"el_espejito": preload("res://src/content/amuletos/el_espejito.gd"),
	"el_siete": preload("res://src/content/amuletos/el_siete.gd"),
	"la_balanza": preload("res://src/content/amuletos/la_balanza.gd"),
	"el_arquitecto": preload("res://src/content/amuletos/el_arquitecto.gd"),
	"el_cartero": preload("res://src/content/amuletos/el_cartero.gd"),
	"el_recaudador": preload("res://src/content/amuletos/el_recaudador.gd"),
	"el_equilibrista": preload("res://src/content/amuletos/el_equilibrista.gd"),
	"la_brujula": preload("res://src/content/amuletos/la_brujula.gd"),
	"el_carpintero": preload("res://src/content/amuletos/el_carpintero.gd"),
	"cartas_marcadas": preload("res://src/content/amuletos/cartas_marcadas.gd"),
	"las_mellizas": preload("res://src/content/amuletos/las_mellizas.gd"),
	"el_metronomo": preload("res://src/content/amuletos/el_metronomo.gd"),
	"el_pulpo": preload("res://src/content/amuletos/el_pulpo.gd"),
	"el_buzo": preload("res://src/content/amuletos/el_buzo.gd"),
	"el_cazador": preload("res://src/content/amuletos/el_cazador.gd"),
	"el_relojero": preload("res://src/content/amuletos/el_relojero.gd"),
	"el_sastre": preload("res://src/content/amuletos/el_sastre.gd"),
	"el_herrero": preload("res://src/content/amuletos/el_herrero.gd"),
	"la_vidente": preload("res://src/content/amuletos/la_vidente.gd"),
	"el_domador": preload("res://src/content/amuletos/el_domador.gd"),
	"a_todo_o_nada": preload("res://src/content/amuletos/a_todo_o_nada.gd"),
	"el_mago": preload("res://src/content/amuletos/el_mago.gd"),
	"el_rey_de_copas": preload("res://src/content/amuletos/el_rey_de_copas.gd"),
	"la_reina_de_espadas": preload("res://src/content/amuletos/la_reina_de_espadas.gd"),
	"el_diablo": preload("res://src/content/amuletos/el_diablo.gd"),
	"la_virgen": preload("res://src/content/amuletos/la_virgen.gd"),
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
	"el_cura": preload("res://src/content/capos/el_cura.gd"),
	"la_bruja": preload("res://src/content/capos/la_bruja.gd"),
	"el_borracho": preload("res://src/content/capos/el_borracho.gd"),
	"el_comisario": preload("res://src/content/capos/el_comisario.gd"),
	"la_duquesa": preload("res://src/content/capos/la_duquesa.gd"),
	"el_mozo": preload("res://src/content/capos/el_mozo.gd"),
	"el_patron": preload("res://src/content/capos/el_patron.gd"),
	"el_gringo": preload("res://src/content/capos/el_gringo.gd"),
	"la_monja": preload("res://src/content/capos/la_monja.gd"),
	"el_zurdo": preload("res://src/content/capos/el_zurdo.gd"),
	"el_apurado": preload("res://src/content/capos/el_apurado.gd"),
	"el_sordo": preload("res://src/content/capos/el_sordo.gd"),
	"el_ciego": preload("res://src/content/capos/el_ciego.gd"),
	"la_gitana": preload("res://src/content/capos/la_gitana.gd"),
	"el_viejo": preload("res://src/content/capos/el_viejo.gd"),
	"el_payador": preload("res://src/content/capos/el_payador.gd"),
	"la_heladera": preload("res://src/content/capos/la_heladera.gd"),
	"el_doctor": preload("res://src/content/capos/el_doctor.gd"),
	"el_contrabandista": preload("res://src/content/capos/el_contrabandista.gd"),
	# Capos que meten mano en tus fichas o en la mesa
	"el_carterista": preload("res://src/content/capos/el_carterista.gd"),
	"el_barajador": preload("res://src/content/capos/el_barajador.gd"),
	"el_ilusionista": preload("res://src/content/capos/el_ilusionista.gd"),
	"el_escribano": preload("res://src/content/capos/el_escribano.gd"),
	"el_albanil": preload("res://src/content/capos/el_albanil.gd"),
	"el_barrendero": preload("res://src/content/capos/el_barrendero.gd"),
}

static var _rarity_cache: Dictionary = {}


## Amuletos que todavía no aparecen en la tienda (se desbloquean con logros). Lo llena Profile.
static var locked: Array = []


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
