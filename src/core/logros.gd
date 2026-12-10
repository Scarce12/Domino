class_name Logros
extends RefCounted
## Logros del juego. Los ids son los mismos que se cargan en Steamworks.

const DEFS := {
	"primera_mesa": {"name": "Primera mano", "desc": "Ganale a la Mesa 1."},
	"mitad": {"name": "Mitad de camino", "desc": "Llegá a la Mesa 5."},
	"ganar": {"name": "Rey del bar", "desc": "Ganá una run."},
	"ganar_5": {"name": "Apostador", "desc": "Ganá una run en la Mesa Negra (apuesta 5) o más."},
	"ganar_8": {"name": "Mesa Dorada", "desc": "Ganá una run en la apuesta 8."},
	"nueve": {"name": "Doble Nueve", "desc": "Ganá una run con el Juego Doble Nueve."},
	"capicua_real": {"name": "Capicúa Real", "desc": "Hacé una Capicúa Real.", "amuleto": "el_domador"},
	"mil": {"name": "Mil", "desc": "Hacé 1.000 puntos en una jugada."},
	"cien_mil": {"name": "Cien mil", "desc": "Hacé 100.000 puntos en una jugada.", "amuleto": "el_rey_de_copas"},
	"millon": {"name": "El millón", "desc": "Hacé 1.000.000 de puntos en una jugada."},
	"primer_turno": {"name": "De una", "desc": "Ganá una ronda en el primer turno."},
	"sin_descartar": {"name": "Pulso firme", "desc": "Ganale a un Capo sin descartar."},
	"rico": {"name": "Bolsillo lleno", "desc": "Tené $50 o más."},
	"cinco_amuletos": {"name": "Mesa llena", "desc": "Tené 5 amuletos a la vez."},
	"legendario": {"name": "Cosa de leyenda", "desc": "Conseguí un amuleto legendario."},
	"tres_pactos": {"name": "Firmado y sellado", "desc": "Firmá 3 pactos en una misma run."},
	"fenix": {"name": "De las cenizas", "desc": "Que La Fénix te salve de perder."},
	"devoto": {"name": "Devoto", "desc": "Usá 25 estampitas (en total)."},
	"todos_capos": {"name": "Conocés a todos", "desc": "Ganale a todos los Capos (en total)."},
	"todos_juegos": {"name": "Coleccionista de cajas", "desc": "Desbloqueá todos los juegos iniciales."},
	"escalera_larga": {"name": "Escalera real", "desc": "Hacé una Escalera de 4 fichas o más.", "amuleto": "el_cazador"},
	"tres_dobles": {"name": "Doble de doble", "desc": "Jugá 3 fichas dobles en un mismo turno.", "amuleto": "la_reina_de_espadas"},
	"palo_cuatro": {"name": "Palo grueso", "desc": "Hacé un Palo de 4 fichas o más.", "amuleto": "el_recaudador"},
	"capicua_blanca": {"name": "Capicúa en blanco", "desc": "Cerrá una Capicúa con los dos extremos en blanco.", "amuleto": "el_cero"},
	"suelta_mil": {"name": "Una sola basta", "desc": "Hacé 1.000 puntos jugando una sola ficha.", "amuleto": "la_picada"},
	"diez_mil": {"name": "Diez mil", "desc": "Hacé 10.000 puntos en una jugada.", "amuleto": "la_grandota"},
	"mult_100": {"name": "Cien de Mult", "desc": "Llegá a 100 Mult en una jugada.", "amuleto": "el_diablo"},
	"chips_1000": {"name": "Mil Fichas", "desc": "Llegá a 1.000 Fichas en una jugada.", "amuleto": "el_buzo"},
	"tres_mejoras": {"name": "Vidriera", "desc": "Jugá 3 fichas con mejora en un mismo turno.", "amuleto": "el_mago"},
	"tres_cristal": {"name": "Cristalería", "desc": "Jugá 3 fichas de Cristal en un mismo turno.", "amuleto": "el_sastre"},
	"mesa_larga": {"name": "Mesa larga", "desc": "Que la mesa llegue a 15 fichas.", "amuleto": "el_arquitecto"},
	"dos_extremos": {"name": "Ambidiestro", "desc": "Jugá 3 fichas usando los dos extremos en un mismo turno.", "amuleto": "la_balanza"},
	"cinco_tipos": {"name": "Repertorio", "desc": "Hacé 5 tipos de jugada distintos en una misma ronda.", "amuleto": "el_cartero"},
	"ultimo_suspiro": {"name": "Último suspiro", "desc": "Ganá una ronda en el último turno.", "amuleto": "el_trasnochado"},
	"real_x3": {"name": "Realeza", "desc": "Hacé 3 Capicúas Reales (en total).", "amuleto": "las_mellizas"},
	"capicua_10": {"name": "Capicuero", "desc": "Hacé 10 Capicúas (en total).", "amuleto": "fernet"},
	"sin_plata": {"name": "Pato", "desc": "Ganale a un Capo sin un peso en el bolsillo.", "amuleto": "a_todo_o_nada"},
	"sin_amuletos": {"name": "A pelo", "desc": "Ganale a una ronda de la Mesa 3 o más sin amuletos.", "amuleto": "el_madrugador"},
	"ganar_rapido": {"name": "Express", "desc": "Ganale a un Capo en el primer turno.", "amuleto": "el_carpintero"},
	"cien_rondas": {"name": "Parroquiano fiel", "desc": "Ganá 100 rondas (en total).", "amuleto": "la_vidente"},
	"rico_100": {"name": "Millonario de barrio", "desc": "Tené $100 o más.", "amuleto": "la_propina"},
	"coleccion_40": {"name": "Pozo gordo", "desc": "Tené 40 fichas o más en tu colección.", "amuleto": "el_metronomo"},
	"pozo_flaco": {"name": "Pozo flaco", "desc": "Tené 15 fichas o menos en tu colección.", "amuleto": "la_chiquita"},
	"pactos_5": {"name": "Alma vendida", "desc": "Firmá 5 pactos en una misma run.", "amuleto": "el_equilibrista"},
	"veinte_runs": {"name": "Habitué", "desc": "Jugá 20 runs.", "amuleto": "el_pulpo"},
	"ganar_3": {"name": "Tricampeón", "desc": "Ganá 3 runs.", "amuleto": "el_relojero"},
	"tres_juegos": {"name": "Trotamundos", "desc": "Ganá con 3 juegos iniciales distintos.", "amuleto": "la_libreta"},
	"devoto_100": {"name": "Santito", "desc": "Usá 100 estampitas (en total).", "amuleto": "la_virgen"},
	"infinito_10": {"name": "Más allá", "desc": "Llegá a la Mesa 11 en el modo infinito.", "amuleto": "el_herrero"},
	"infinito_12": {"name": "Sin techo", "desc": "Llegá a la Mesa 13 en el modo infinito."},
}


## Amuleto que se desbloquea con un logro ("" si ninguno).
static func amuleto_of(id: String) -> String:
	return DEFS.get(id, {}).get("amuleto", "")


## Logro que desbloquea un amuleto ("" si está libre desde el principio).
static func lock_of(amuleto_id: String) -> String:
	for id in DEFS:
		if DEFS[id].get("amuleto", "") == amuleto_id:
			return id
	return ""


## Amuletos bloqueados dados los logros que se tienen.
static func locked_amuletos(have: Array) -> Array:
	var out: Array = []
	for id in DEFS:
		var am: String = DEFS[id].get("amuleto", "")
		if am != "" and not have.has(id):
			out.append(am)
	return out
