# -*- coding: utf-8 -*-
"""Arma assets/i18n/neutro.csv: el texto del juego (que está en español rioplatense, con voseo)
pasado a un español neutro (tuteo, sin lunfardo). Lo usa la opción de idioma "Español (neutro)".

Uso: python tools/neutro_build.py        (lo corre también tools/i18n_build.py)
     python tools/neutro_build.py --show (muestra cada texto cambiado, para revisarlo)

Cubre los textos de tools/i18n_build.py (la interfaz) y las frases de los Capos
(data/capo_frases.gd). Solo se guardan los que cambian: el resto se ve igual en los dos.
Si aparece un voseo nuevo, se agrega abajo en PALABRAS (o en FRASES si depende del contexto).
"""
import csv
import importlib.util
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Reemplazos que dependen del contexto (se aplican primero, tal cual, distinguiendo mayúsculas)
FRASES = [
    ("Al infierno con vos", "Al infierno contigo"),
    ("Me acuerdo de vos", "Me acuerdo de ti"),
    ("Te maldigo a vos", "Te maldigo a ti"),
    ("Mala señal para vos", "Mala señal para ti"),
    ("Me robaste vos a mí", "Me robaste tú a mí"),
    ("Tomate tu tiempo", "Tómate tu tiempo"),
    ("No te alcanza la plata", "No te alcanza el dinero"),
    ("El tiempo es plata", "El tiempo es dinero"),
    ("tiene más plata", "tiene más dinero"),
    ("Y más plata", "Y más dinero"),
    ("pero la plata también", "pero el dinero también"),
    ("Más riesgo, más plata", "Más riesgo, más dinero"),
    ("¿Querés que te cebe un mate mientras?", "¿Quieres que te sirva un café mientras?"),
    ("Very bueno el mate. Muy hot.", "Very bueno el café. Muy hot."),
    ("¡Dale-dale-dale!", "¡Vamos-vamos-vamos!"),
    ("Dale, contalas", "Vamos, cuéntalas"),
    ("No seas angurriento", "No seas glotón"),
    ("me da fiaca", "me da pereza"),
    ("Amateur, pero con onda", "Amateur, pero con estilo"),
    ("me fue bárbaro", "me fue genial"),
    ("muy 'bárbaro'", "muy 'genial'"),
    ("Seguí, seguí.", "Sigue, sigue."),
    ("Seguí con esta run", "Sigue con esta run"),
    ("Mantené apretadas", "Mantén apretadas"),
    ("Mantené apretada", "Mantén apretada"),
    ("Mantené:", "Mantén:"),
    ("el colectivo", "el autobús"),
]

# Palabra suelta -> neutro (se respeta si venía en Mayúscula inicial o TODO MAYÚSCULAS)
PALABRAS = {
    # imperativos con voseo
    "agregalo": "agrégalo", "apretá": "aprieta", "apurate": "apúrate", "armá": "arma",
    "buscá": "busca", "cerrá": "cierra", "confesate": "confiésate", "conseguí": "consigue",
    "contalas": "cuéntalas", "contame": "cuéntame", "contá": "cuenta", "desbloqueá": "desbloquea",
    "descartalas": "descártalas", "elegí": "elige", "esperá": "espera", "firmá": "firma",
    "ganá": "gana", "hablá": "habla", "hacé": "haz", "jugá": "juega", "juntá": "junta",
    "levantá": "levanta", "llegá": "llega", "mantenela": "mantenla", "mantenete": "mantente",
    "mantené": "mantén", "marcá": "marca", "mezclá": "mezcla", "mirá": "mira", "pará": "para",
    "pasá": "pasa", "pensalo": "piénsalo", "pensá": "piensa", "practicá": "practica",
    "revisá": "revisa", "rezá": "reza", "sentate": "siéntate", "tené": "ten", "tocá": "toca",
    "tomá": "toma", "usala": "úsala", "usá": "usa", "vendela": "véndela", "vendé": "vende",
    "volvé": "vuelve", "devolveme": "devuélveme", "ganale": "gánale",
    # presente con voseo
    "alcanzás": "alcanzas", "conocés": "conoces", "decís": "dices", "descartás": "descartas",
    "empezás": "empiezas", "escuchás": "escuchas", "firmás": "firmas", "ganás": "ganas",
    "gustás": "gustas", "hacés": "haces", "jugás": "juegas", "pagás": "pagas", "pasás": "pasas",
    "pensás": "piensas", "perdés": "pierdes", "podés": "puedes", "quedás": "quedas",
    "querés": "quieres", "recordás": "recuerdas", "repetís": "repites", "robás": "robas",
    "sabés": "sabes", "tenés": "tienes", "tirás": "tiras", "volvés": "vuelves", "sos": "eres",
    "vos": "tú",
    # lunfardo / regionalismos
    "pibe": "chico", "nomás": "nada más", "acá": "aquí",
}


def _match_case(src: str, dst: str) -> str:
    if src.isupper() and len(src) > 1:
        return dst.upper()
    if src[0].isupper():
        return dst[0].upper() + dst[1:]
    return dst


_WORD = re.compile(r"[A-Za-zÁÉÍÓÚáéíóúÑñÜü]+")


def neutro(text: str) -> str:
    for a, b in FRASES:
        text = text.replace(a, b)
    return _WORD.sub(lambda m: _match_case(m.group(0), PALABRAS[m.group(0).lower()])
                     if m.group(0).lower() in PALABRAS else m.group(0), text)


def textos() -> list:
    spec = importlib.util.spec_from_file_location("i18n_build", os.path.join(ROOT, "tools", "i18n_build.py"))
    ib = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(ib)
    out = list(ib.T.keys())
    s = open(os.path.join(ROOT, "data", "capo_frases.gd"), encoding="utf-8").read()
    for m in re.finditer(r'\[\s*"((?:[^"\\]|\\.)*)",\s*"', s):
        out.append(m.group(1).replace('\\"', '"').replace("\\n", "\n"))
    return out


def main():
    changed = {}
    for t in textos():
        n = neutro(t)
        if n != t:
            changed[t] = n
    if "--show" in sys.argv:
        for a, b in changed.items():
            print("-", a)
            print("+", b)
    out = os.path.join(ROOT, "assets", "i18n", "neutro.csv")
    with open(out, "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["keys", "es"])
        for a, b in changed.items():
            w.writerow([a, b])
    print("neutro.csv:", len(changed), "textos cambiados")


if __name__ == "__main__":
    main()
