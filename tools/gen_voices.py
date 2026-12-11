"""Genera los "ruiditos" de voz de los Capos (balbuceo sin palabras) por síntesis de formantes.

Uso:  python tools/gen_voices.py
Salida: assets/sfx/voz_<timbre>_<vocal>.wav  (timbres: voz, zumbido, susurro; vocales: a e i o u m)
El tono de cada Capo se elige en el juego con pitch_scale (ver src/game/capo_talk.gd).
"""
import os
import wave

import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sfx")
rng = np.random.default_rng(7)

# Formantes aproximados (F1, F2, F3) de cada vocal
VOWELS = {
    "a": (800, 1250, 2600),
    "e": (480, 1900, 2600),
    "i": (300, 2250, 3000),
    "o": (500, 880, 2500),
    "u": (330, 760, 2400),
    "m": (260, 1100, 2300),
}


def resonator(x, freq, bw):
    """Filtro resonante de 2 polos (un formante)."""
    r = np.exp(-np.pi * bw / SR)
    c = 2 * r * np.cos(2 * np.pi * freq / SR)
    y = np.zeros_like(x)
    y1 = y2 = 0.0
    g = 1 - r
    for i in range(len(x)):
        v = g * x[i] + c * y1 - r * r * y2
        y[i] = v
        y2, y1 = y1, v
    return y


def source(kind, f0, n):
    t = np.arange(n) / SR
    vib = 1 + 0.03 * np.sin(2 * np.pi * 7 * t)
    # leve caída de tono, como una sílaba hablada
    f = f0 * vib * (1.06 - 0.12 * t / t[-1])
    phase = np.cumsum(f) / SR
    if kind == "voz":
        return 2 * (phase % 1.0) - 1  # diente de sierra
    if kind == "zumbido":
        sq = np.sign(np.sin(2 * np.pi * phase))
        return sq * 0.7 + 0.3 * np.sin(2 * np.pi * phase * 0.5)
    return rng.uniform(-1, 1, n)  # susurro


def syllable(kind, vowel):
    dur = 0.085 if kind != "susurro" else 0.075
    n = int(dur * SR)
    x = source(kind, 190.0, n)
    f1, f2, f3 = VOWELS[vowel]
    if vowel == "m":
        y = resonator(x, f1, 80) * 1.0 + resonator(x, f2, 200) * 0.15
    else:
        y = resonator(x, f1, 90) + resonator(x, f2, 120) * 0.6 + resonator(x, f3, 180) * 0.25
    t = np.arange(n) / SR
    env = np.clip(t / 0.008, 0, 1) * np.clip((dur - t) / 0.03, 0, 1)
    y = y * env
    if kind == "zumbido":
        # vibración de motor de heladera
        y = y * (0.75 + 0.25 * np.sign(np.sin(2 * np.pi * 50 * t)))
    y = y / (np.max(np.abs(y)) + 1e-9) * 0.8
    return y


def write(path, x):
    pcm = (np.clip(x, -1, 1) * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())


def main():
    os.makedirs(OUT, exist_ok=True)
    for kind in ["voz", "zumbido", "susurro"]:
        for v in VOWELS:
            write(os.path.join(OUT, "voz_%s_%s.wav" % (kind, v)), syllable(kind, v))
    print("voces listas")


if __name__ == "__main__":
    main()
