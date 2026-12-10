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
	"capicua_real": {"name": "Capicúa Real", "desc": "Hacé una Capicúa Real."},
	"mil": {"name": "Mil", "desc": "Hacé 1.000 puntos en una jugada."},
	"cien_mil": {"name": "Cien mil", "desc": "Hacé 100.000 puntos en una jugada."},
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
}
