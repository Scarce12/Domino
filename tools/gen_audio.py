"""Genera todos los efectos de sonido y la música de Dominoom por síntesis (sin samples externos).

Uso:  python tools/gen_audio.py
Salida: assets/sfx/*.wav y assets/music/*.wav (16 bits). Todo es original y libre de licencias.
Después de cambiar la música, pasarla a Ogg (es lo que usa el juego):
  ffmpeg -i X_loop.wav -c:a libvorbis -q:a 5 X_loop.ogg
"""
import os
import wave

import numpy as np

SR = 44100
ROOT = os.path.join(os.path.dirname(__file__), "..")
SFX_DIR = os.path.join(ROOT, "assets", "sfx")
MUSIC_DIR = os.path.join(ROOT, "assets", "music")
rng = np.random.default_rng(1977)


# ------------------------------------------------------------------ utilidades

def t_axis(dur, sr=SR):
    return np.arange(int(dur * sr)) / sr


def env(n, attack=0.002, decay=0.1, sr=SR):
    t = np.arange(n) / sr
    a = np.clip(t / max(attack, 1e-5), 0, 1)
    return a * np.exp(-t / max(decay, 1e-5))


def sine(freq, dur, phase=0.0, sr=SR):
    t = t_axis(dur, sr)
    f = np.broadcast_to(freq, t.shape) if np.ndim(freq) else np.full(t.shape, freq)
    return np.sin(2 * np.pi * np.cumsum(f) / sr + phase)


def noise(dur, sr=SR):
    return rng.uniform(-1, 1, int(dur * sr))


def lowpass(x, cutoff, sr=SR):
    a = np.exp(-2 * np.pi * cutoff / sr)
    y = np.zeros_like(x)
    acc = 0.0
    for i in range(len(x)):
        acc = (1 - a) * x[i] + a * acc
        y[i] = acc
    return y


def lowpass_fast(x, cutoff, sr=SR):
    """Filtro de un polo vectorizado con scipy-free: usa lfilter casero por bloques."""
    a = np.exp(-2 * np.pi * cutoff / sr)
    # y[n] = (1-a) x[n] + a y[n-1]  -> resolvemos con exponenciales por bloques
    y = np.empty_like(x)
    acc = 0.0
    block = 4096
    powers = a ** np.arange(1, block + 1)
    for s in range(0, len(x), block):
        seg = x[s:s + block] * (1 - a)
        n = len(seg)
        # convolución causal con kernel a^k (truncado al bloque) + arrastre del bloque anterior
        conv = np.convolve(seg, a ** np.arange(n))[:n]
        y[s:s + n] = conv + acc * powers[:n]
        acc = y[s + n - 1]
    return y


def highpass(x, cutoff, sr=SR):
    return x - lowpass_fast(x, cutoff, sr)


def bandpass(x, lo, hi, sr=SR):
    return lowpass_fast(highpass(x, lo, sr), hi, sr)


def reverb(x, size=0.6, mix=0.25, sr=SR):
    n = int(size * sr)
    ir = rng.normal(0, 1, n) * np.exp(-np.arange(n) / (n / 5))
    ir = lowpass_fast(ir, 5000, sr)
    ir /= np.abs(ir).sum() / 12
    wet = np.convolve(x, ir)
    dry = np.concatenate([x, np.zeros(len(wet) - len(x))])
    return dry * (1 - mix) + wet * mix


def normalize(x, peak=0.9):
    m = np.max(np.abs(x))
    return x if m == 0 else x / m * peak


def fade_tail(x, ms=8):
    n = min(len(x), int(SR * ms / 1000))
    x = x.copy()
    x[-n:] *= np.linspace(1, 0, n)
    return x


def write(path, x, sr=SR, stereo=None):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if stereo is not None:
        data = np.stack([x, stereo], axis=1)
        ch = 2
    else:
        data = x
        ch = 1
    pcm = (np.clip(data, -1, 1) * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(ch)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(pcm.tobytes())


def sfx(name, x, peak=0.85):
    write(os.path.join(SFX_DIR, name + ".wav"), fade_tail(normalize(x, peak)))


def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[: len(p)] += p
    return out


# ------------------------------------------------------------------ efectos

def clack(seed_shift=0.0, body=1.0):
    """Ficha de dominó contra la mesa: chasquido + resonancias del material + golpe sordo."""
    dur = 0.12
    n = int(dur * SR)
    click = highpass(noise(dur), 2500) * env(n, 0.0003, 0.004)
    res = sum(sine(f * (1 + seed_shift), dur) * env(n, 0.0005, d) * g
              for f, d, g in [(1850, 0.03, 0.6), (2950, 0.02, 0.45), (4200, 0.012, 0.3), (980, 0.04, 0.35)])
    thump = sine(np.linspace(190, 120, n), dur) * env(n, 0.001, 0.025) * 0.7 * body
    return click * 0.9 + res + thump


def blip(freq, dur=0.09):
    n = int(dur * SR)
    t = t_axis(dur)
    f = freq * (1 + 0.15 * np.exp(-t / 0.01))
    x = sine(f, dur) + 0.35 * sine(f * 2, dur) + 0.15 * sine(f * 3, dur)
    return x * env(n, 0.001, 0.04)


def bell(freq, dur=0.6, decay=0.25):
    n = int(dur * SR)
    x = sum(sine(freq * r, dur) * g * env(n, 0.001, decay / (1 + i * 0.7))
            for i, (r, g) in enumerate([(1, 1.0), (2.76, 0.4), (5.4, 0.2), (8.93, 0.1)]))
    return x


def marimba(freq, dur=0.5):
    n = int(dur * SR)
    return (sine(freq, dur) + 0.3 * sine(freq * 4, dur) * env(n, 0.001, 0.03)) * env(n, 0.002, 0.18)


def make_sfx():
    for i, shift in enumerate([0.0, 0.04, -0.05]):
        sfx("clack%d" % (i + 1), clack(shift))
    sfx("pick", mix(blip(1100, 0.05) * 0.6, clack(0.2, 0.2)[: int(0.05 * SR)] * 0.3), 0.6)
    sfx("unpick", blip(800, 0.05), 0.5)
    sfx("hover", highpass(noise(0.012), 3000) * env(int(0.012 * SR), 0.0002, 0.002), 0.3)
    sfx("button", mix(clack(0.3, 0.4) * 0.6, blip(600, 0.04) * 0.4), 0.7)
    sfx("chips", blip(660, 0.11), 0.75)
    n = int(0.16 * SR)
    sfx("mult", (sine(np.linspace(420, 300, n), 0.16) + 0.5 * sine(np.linspace(840, 600, n), 0.16))
        * env(n, 0.001, 0.06) + lowpass_fast(noise(0.16), 1500) * env(n, 0.0005, 0.01) * 0.6, 0.8)
    stab = sum(sine(f, 0.5) for f in [220, 277.2, 329.6, 440, 554.4]) * env(int(0.5 * SR), 0.002, 0.12)
    whoosh = bandpass(noise(0.5), 400, 3000) * env(int(0.5 * SR), 0.05, 0.08)
    sfx("xmult", reverb(stab + whoosh * 1.5, 0.5, 0.25), 0.9)
    sfx("money", reverb(mix(bell(1318.5, 0.4, 0.12), np.concatenate([np.zeros(int(0.06 * SR)),
        bell(1760, 0.5, 0.2)])), 0.4, 0.2), 0.7)
    # BOOM: barrido grave + ruido + campanazo brillante
    n = int(1.2 * SR)
    t = t_axis(1.2)
    sweep = sine(110 * np.exp(-t * 2.5) + 38, 1.2) * env(n, 0.002, 0.35)
    burst = lowpass_fast(noise(1.2), 900) * env(n, 0.001, 0.12) * 1.2
    shine = bell(1046.5, 1.2, 0.5) * 0.35 + bell(1568, 1.2, 0.4) * 0.25
    sfx("boom", reverb(sweep * 1.4 + burst + shine, 1.0, 0.3), 0.95)
    sfx("total", reverb(mix(bell(784, 0.6, 0.2) * 0.6, blip(1568, 0.15) * 0.4), 0.5, 0.25), 0.75)
    # Jingles
    win = np.zeros(int(1.6 * SR))
    for i, f in enumerate([523.3, 659.3, 784.0, 1046.5, 1318.5]):
        s = int(i * 0.09 * SR)
        m = marimba(f, 0.9)
        win[s:s + len(m)] += m[: len(win) - s]
    sfx("win", reverb(win, 0.8, 0.3), 0.85)
    lose = np.zeros(int(2.0 * SR))
    for i, f in enumerate([392.0, 311.1, 261.6, 196.0]):
        s = int(i * 0.28 * SR)
        m = (sine(f, 0.9) + 0.4 * sine(f * 2.01, 0.9)) * env(int(0.9 * SR), 0.01, 0.35)
        lose[s:s + len(m)] += m[: len(lose) - s]
    sfx("lose", reverb(lowpass_fast(lose, 1800), 1.0, 0.35), 0.8)
    n = int(0.15 * SR)
    sfx("error", (np.sign(sine(110, 0.15)) * 0.5 + sine(55, 0.15)) * env(n, 0.002, 0.08) * 0.6, 0.55)
    reg = mix(bell(2093, 0.7, 0.25), np.concatenate([np.zeros(int(0.08 * SR)), bell(2637, 0.7, 0.3)]),
              highpass(noise(0.06), 1500) * env(int(0.06 * SR), 0.0005, 0.01) * 0.8)
    sfx("buy", reverb(reg, 0.5, 0.2), 0.7)
    shuffle = np.zeros(int(0.45 * SR))
    for i in range(7):
        s = int((i * 0.05 + rng.uniform(0, 0.015)) * SR)
        c = clack(rng.uniform(-0.1, 0.1), 0.3) * rng.uniform(0.3, 0.6)
        shuffle[s:s + len(c)] += c[: len(shuffle) - s]
    sfx("shuffle", shuffle, 0.6)
    n = int(0.09 * SR)
    sfx("deal", mix(bandpass(noise(0.09), 800, 5000) * env(n, 0.01, 0.025) * 0.5, clack(0.1, 0.3) * 0.4), 0.45)
    n = int(0.3 * SR)
    sfx("debuff", sine(np.linspace(220, 90, n), 0.3) * env(n, 0.002, 0.1) + lowpass_fast(noise(0.3), 400) * env(n, 0.001, 0.05), 0.7)
    n = int(0.5 * SR)
    tear = bandpass(noise(0.5), 1500, 7000) * env(n, 0.01, 0.12) * (0.6 + 0.4 * (rng.uniform(0, 1, n) > 0.7))
    sparkle = mix(*[np.concatenate([np.zeros(int(k * 0.05 * SR)), bell(1568 * 2 ** (k / 6), 0.5, 0.12)])
                    for k in range(5)])
    sfx("pack", reverb(mix(tear, sparkle * 0.4), 0.6, 0.3), 0.75)
    magic = mix(*[np.concatenate([np.zeros(int(k * 0.06 * SR)), bell(880 * 2 ** (k * 4 / 12), 0.9, 0.3)])
                  for k in range(6)])
    sfx("estampita", reverb(magic, 1.2, 0.45), 0.7)
    boss = sum(sine(f, 1.6) for f in [55, 82.4, 116.5]) * env(int(1.6 * SR), 0.15, 0.6)
    sfx("capo", reverb(lowpass_fast(boss + 0.3 * np.sign(sine(110, 1.6)) * env(int(1.6 * SR), 0.1, 0.3), 700), 1.2, 0.4), 0.85)


# ------------------------------------------------------------------ música: jazz de bar lo-fi

BPM = 84
BEAT = 60 / BPM
MSR = 32000


def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def ep_note(freq, dur, vel=0.5):
    """Piano eléctrico por FM (timbre tipo 'tine')."""
    n = int(dur * MSR)
    t = np.arange(n) / MSR
    index = 1.6 * np.exp(-t / 0.35) + 0.25
    mod = np.sin(2 * np.pi * freq * t) * index
    car = np.sin(2 * np.pi * freq * t + mod)
    bell_part = np.sin(2 * np.pi * freq * 7.1 * t) * np.exp(-t / 0.02) * 0.15
    e = np.clip(t / 0.004, 0, 1) * np.exp(-t / 1.1)
    return (car + bell_part) * e * vel


def bass_note(freq, dur, vel=0.8):
    n = int(dur * MSR)
    t = np.arange(n) / MSR
    x = np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(4 * np.pi * freq * t) + 0.1 * np.sin(6 * np.pi * freq * t)
    e = np.clip(t / 0.006, 0, 1) * np.exp(-t / 0.45)
    return np.tanh(x * 1.2) * e * vel


def place(buf, x, start):
    s = int(start * MSR)
    if s >= len(buf):
        return
    end = min(len(buf), s + len(x))
    buf[s:end] += x[: end - s]


def make_music():
    # Progresión en Mi menor (ii-V-i con color de bar): 2 tiempos... 1 acorde por compás.
    chords = [
        ("Am9", [57, 60, 64, 67, 71], 45), ("D9", [54, 57, 60, 64, 66], 50),
        ("Gmaj9", [55, 59, 62, 66, 69], 43), ("Cmaj9", [52, 55, 59, 62, 64], 48),
        ("F#m7b5", [54, 57, 60, 64, 66], 42), ("B7b9", [51, 54, 57, 60, 63], 47),
        ("Em9", [55, 59, 62, 64, 66], 40), ("E7#9", [56, 59, 62, 67, 68], 40),
    ]
    bars = 16
    total = bars * 4 * BEAT
    n = int(total * MSR)
    keys = np.zeros(n + MSR * 3)
    bass = np.zeros_like(keys)
    drums = np.zeros_like(keys)
    swing = BEAT * (2 / 3)
    lrng = np.random.default_rng(42)

    for bar in range(bars):
        name, voicing, root = chords[bar % len(chords)]
        t0 = bar * 4 * BEAT
        # Piano: comping sincopado
        hits = [(0.0, 1.4, 0.45), (1.0 + 2 / 3, 0.6, 0.3), (3.0 + 2 / 3, 0.5, 0.25)] if bar % 2 == 0 else \
               [(0.0 + 2 / 3, 1.0, 0.4), (2.0, 1.2, 0.38), (3.0 + 2 / 3, 0.4, 0.22)]
        for beat, length, vel in hits:
            for k, note in enumerate(voicing):
                strum = k * 0.012
                place(keys, ep_note(midi(note), length * BEAT + 0.6, vel * (0.85 if k else 1.0)),
                      t0 + beat * BEAT + strum)
        # Melodía suelta de piano cada 4 compases
        if bar % 4 == 3:
            for j, (b, nn) in enumerate([(0.0, voicing[-1] + 12), (0.66, voicing[-2] + 12), (1.33, voicing[-3] + 12)]):
                place(keys, ep_note(midi(nn), 0.5, 0.25), t0 + (2 + b) * BEAT)
        # Bajo caminante: fundamental, quinta, octava/tercera, aproximación cromática al siguiente
        next_root = chords[(bar + 1) % len(chords)][2]
        walk = [root, root + 7, root + 12 if bar % 2 else root + 3 + (1 if "maj" in name or name.startswith("D") else 0),
                next_root + (1 if lrng.random() < 0.5 else -1)]
        for b, nn in enumerate(walk):
            place(bass, bass_note(midi(nn), BEAT * 1.1, 0.75 if b == 0 else 0.6), t0 + b * BEAT)
        # Batería con escobillas
        for b in range(4):
            beat_t = t0 + b * BEAT
            # ride swing: tiempo y contratiempo atrasado
            for off, vel in [(0.0, 0.25), (swing, 0.15)]:
                rd = int(0.25 * MSR)
                ride = rng.uniform(-1, 1, rd)
                ride = (ride - lowpass_fast(ride, 6000, MSR)) * np.exp(-np.arange(rd) / MSR / 0.07) * vel
                place(drums, ride, beat_t + off)
            if b in (1, 3):
                bd = int(0.35 * MSR)
                brush = bandpass(rng.uniform(-1, 1, bd), 800, 5000, MSR) * \
                    (np.clip(np.arange(bd) / MSR / 0.03, 0, 1) * np.exp(-np.arange(bd) / MSR / 0.12)) * 0.5
                place(drums, brush, beat_t)
            if b in (0, 2):
                kd = int(0.3 * MSR)
                tt = np.arange(kd) / MSR
                kick = np.sin(2 * np.pi * np.cumsum(55 + 60 * np.exp(-tt / 0.03)) / MSR) * np.exp(-tt / 0.12) * 0.55
                place(drums, kick, beat_t)

    keys = lowpass_fast(keys, 3200, MSR)
    mixed = keys * 0.32 + bass * 0.42 + drums * 0.55
    # Hacer el loop sin costura: la cola que sobra se suma al principio
    tail = mixed[n:]
    mixed = mixed[:n].copy()
    mixed[: len(tail)] += tail
    # Crujido de vinilo y siseo
    hiss = lowpass_fast(rng.uniform(-1, 1, n), 4000, MSR) * 0.012
    crackle = np.zeros(n)
    idx = rng.integers(0, n, n // 2500)
    crackle[idx] = rng.uniform(-0.25, 0.25, len(idx))
    mixed = mixed + hiss + lowpass_fast(crackle, 6000, MSR)
    mixed = np.tanh(mixed * 1.3) * 0.8
    # Estéreo leve: piano un poco corrido a la izquierda, ride a la derecha
    left = mixed + keys[:n] * 0.04 - drums[:n] * 0.03
    right = mixed - keys[:n] * 0.04 + drums[:n] * 0.03
    peak = max(np.max(np.abs(left)), np.max(np.abs(right)))
    write(os.path.join(MUSIC_DIR, "bar_loop.wav"), left / peak * 0.8, MSR, right / peak * 0.8)
    print("música: %.1f s" % total)


# ------------------------------------------------------------------ más temas

def reed_note(freq, dur, vel=0.4):
    """Bandoneón: dos lengüetas apenas desafinadas, armónicos pares e impares, vibrato lento."""
    n = int(dur * MSR)
    t = np.arange(n) / MSR
    vib = 1 + 0.004 * np.sin(2 * np.pi * 5.2 * t) * np.clip(t / 0.3, 0, 1)
    x = np.zeros(n)
    for detune in (1.0, 1.0035):
        ph = 2 * np.pi * freq * detune * np.cumsum(vib) / MSR
        for k in range(1, 9):
            x += np.sin(k * ph) * (1.0 / k) * (0.6 if k % 2 == 0 else 1.0)
    e = np.clip(t / 0.05, 0, 1) * np.clip((dur - t) / 0.08, 0, 1)
    return lowpass_fast(x * e * vel * 0.35, 3800, MSR)


def pad_note(freq, dur, vel=0.3):
    n = int(dur * MSR)
    t = np.arange(n) / MSR
    x = sum(np.sin(2 * np.pi * freq * d * t) for d in (0.997, 1.0, 1.004)) / 3
    x += 0.3 * np.sin(4 * np.pi * freq * t)
    e = np.clip(t / 0.6, 0, 1) * np.clip((dur - t) / 0.8, 0, 1)
    return x * e * vel


def brush(dur=0.35, vel=0.5, lo=800, hi=5000):
    bd = int(dur * MSR)
    tt = np.arange(bd) / MSR
    return bandpass(rng.uniform(-1, 1, bd), lo, hi, MSR) * np.clip(tt / 0.03, 0, 1) * np.exp(-tt / 0.12) * vel


def hat(vel=0.2, decay=0.04):
    rd = int(0.2 * MSR)
    x = rng.uniform(-1, 1, rd)
    return (x - lowpass_fast(x, 7000, MSR)) * np.exp(-np.arange(rd) / MSR / decay) * vel


def kick(vel=0.55):
    kd = int(0.3 * MSR)
    tt = np.arange(kd) / MSR
    return np.sin(2 * np.pi * np.cumsum(55 + 60 * np.exp(-tt / 0.03)) / MSR) * np.exp(-tt / 0.12) * vel


def rim(vel=0.3):
    d = int(0.08 * MSR)
    tt = np.arange(d) / MSR
    return (np.sin(2 * np.pi * 1700 * tt) * 0.6 + bandpass(rng.uniform(-1, 1, d), 2000, 6000, MSR)) * \
        np.exp(-tt / 0.012) * vel


def finish_loop(name, layers, n, total, vinyl=True, width=0.04):
    """Mezcla las capas, cierra el loop sin costura y guarda en estéreo."""
    mixed = sum(buf * gain for buf, gain, _ in layers)
    tail = mixed[n:]
    mixed = mixed[:n].copy()
    mixed[: len(tail)] += tail
    pan = np.zeros(n)
    for buf, gain, side in layers:
        if side:
            body = buf[:n].copy()
            body[: len(buf) - n] += buf[n:]
            pan += body * gain * side
    if vinyl:
        hiss = lowpass_fast(rng.uniform(-1, 1, n), 4000, MSR) * 0.01
        crackle = np.zeros(n)
        idx = rng.integers(0, n, n // 3000)
        crackle[idx] = rng.uniform(-0.2, 0.2, len(idx))
        mixed = mixed + hiss + lowpass_fast(crackle, 6000, MSR)
    mixed = np.tanh(mixed * 1.25) * 0.8
    left = mixed + pan * width * 10
    right = mixed - pan * width * 10
    peak = max(np.max(np.abs(left)), np.max(np.abs(right)))
    write(os.path.join(MUSIC_DIR, name + ".wav"), left / peak * 0.8, MSR, right / peak * 0.8)
    print("%s: %.1f s" % (name, total))


def make_menu():
    """Menú: piano lento y soñador, colchón suave, casi sin batería."""
    bpm = 68
    beat = 60 / bpm
    chords = [([53, 57, 60, 64], 41), ([52, 55, 59, 62], 40), ([50, 53, 57, 60, 64], 38), ([48, 52, 55, 59, 62], 36),
              ([46, 50, 53, 57], 34), ([45, 48, 52, 55, 59], 33), ([50, 53, 57, 60], 38), ([43, 47, 50, 53, 57], 31)]
    bars = 16
    total = bars * 4 * beat
    n = int(total * MSR)
    keys, pad, bass, drums = (np.zeros(n + MSR * 4) for _ in range(4))
    r = np.random.default_rng(7)
    for bar in range(bars):
        voicing, root = chords[bar % len(chords)]
        t0 = bar * 4 * beat
        for k, note in enumerate(voicing):
            place(keys, ep_note(midi(note), 3.5 * beat, 0.32 * (0.8 if k else 1.0)), t0 + k * 0.05)
            place(pad, pad_note(midi(note - 12 if k == 0 else note), 4.2 * beat, 0.18), t0)
        # arpegio alto, suelto
        arp = [voicing[i % len(voicing)] + 12 for i in (1, 2, 3, 2, 4, 3)]
        for j, nn in enumerate(arp):
            if r.random() < 0.75:
                place(keys, ep_note(midi(nn), 1.0, 0.16), t0 + (1.0 + j * 0.5) * beat)
        place(bass, bass_note(midi(root), 2.5 * beat, 0.55), t0)
        place(bass, bass_note(midi(root + 7), 1.5 * beat, 0.4), t0 + 2.5 * beat)
        for b in (1, 3):
            place(drums, brush(0.5, 0.18, 600, 3500), t0 + b * beat)
    keys = lowpass_fast(keys, 2800, MSR)
    finish_loop("menu_loop", [(keys, 0.34, 1), (pad, 0.25, -1), (bass, 0.38, 0), (drums, 0.35, 0)], n, total)


def make_shop():
    """Tienda: bossa nova liviana (corcheas parejas), guitarra de piano eléctrico y rim."""
    bpm = 104
    beat = 60 / bpm
    chords = [([50, 53, 57, 60, 64], 38), ([53, 55, 59, 64], 43), ([52, 55, 59, 62], 36), ([49, 55, 58, 61], 45),
              ([50, 53, 57, 60, 64], 38), ([53, 55, 59, 64], 43), ([48, 52, 55, 59, 62], 36), ([47, 50, 53, 57], 35)]
    bars = 16
    total = bars * 4 * beat
    n = int(total * MSR)
    keys, bass, drums, lead = (np.zeros(n + MSR * 4) for _ in range(4))
    comp = [0, 3, 6, 10, 13]  # corcheas en 2 compases (patrón de bossa)
    r = np.random.default_rng(11)
    for bar in range(0, bars, 2):
        for half in range(2):
            voicing, root = chords[(bar + half) % len(chords)]
            t0 = (bar + half) * 4 * beat
            # bajo: 1 y 2-y, 3 y 4-y (fundamental y quinta)
            for b, nn, v in [(0, root, 0.7), (1.5, root + 7, 0.5), (2, root + 7, 0.55), (3.5, root, 0.5)]:
                place(bass, bass_note(midi(nn), 0.9 * beat, v), t0 + b * beat)
            place(drums, kick(0.35), t0)
            place(drums, kick(0.25), t0 + 2 * beat)
            for e in range(8):
                place(drums, hat(0.12 if e % 2 else 0.07, 0.03), t0 + e * beat / 2)
        voicing_a, _ = chords[bar % len(chords)]
        voicing_b, _ = chords[(bar + 1) % len(chords)]
        t0 = bar * 4 * beat
        for e in comp:
            v = voicing_a if e < 8 else voicing_b
            for k, note in enumerate(v[1:]):
                place(keys, ep_note(midi(note), 0.45 * beat + 0.2, 0.3), t0 + e * beat / 2 + k * 0.008)
            place(drums, rim(0.22), t0 + e * beat / 2)
        # melodía corta cada 4 compases
        if bar % 4 == 2:
            scale = [62, 64, 65, 67, 69, 71, 72, 74]
            pos = 4
            for j in range(7):
                pos = int(np.clip(pos + r.integers(-2, 3), 0, len(scale) - 1))
                place(lead, ep_note(midi(scale[pos] + 12), 0.6, 0.2), t0 + (4 + j * 0.5 + (0.25 if j % 3 == 2 else 0)) * beat)
    keys = lowpass_fast(keys, 3500, MSR)
    finish_loop("shop_loop", [(keys, 0.3, 1), (lead, 0.25, -1), (bass, 0.42, 0), (drums, 0.5, 0)], n, total,
                width=0.03)


def make_capo():
    """Capo: tango oscuro. Bajo y acordes marcato en los cuatro tiempos, bandoneón al frente."""
    bpm = 108
    beat = 60 / bpm
    chords = [([57, 60, 64], 45, [69, 72, 76, 74, 72, 71]), ([57, 60, 64], 43, [72, 71, 69, 68, 69, 71]),
              ([53, 57, 60, 62], 50, [74, 72, 70, 69, 70, 72]), ([52, 56, 59, 62], 40, [71, 68, 64, 65, 68, 71]),
              ([57, 60, 64], 45, [76, 74, 72, 74, 76, 77]), ([53, 57, 60, 63], 41, [77, 76, 74, 72, 74, 75]),
              ([52, 56, 59, 62, 65], 40, [76, 74, 71, 68, 71, 74]), ([57, 60, 64], 45, [72, 71, 69, 69, 69, 69])]
    bars = 16
    total = bars * 4 * beat
    n = int(total * MSR)
    keys, bass, drums, lead = (np.zeros(n + MSR * 4) for _ in range(4))
    for bar in range(bars):
        voicing, root, mel = chords[bar % len(chords)]
        t0 = bar * 4 * beat
        for b in range(4):
            acc = 1.0 if b in (0, 2) else 0.65
            for k, note in enumerate(voicing):
                place(keys, ep_note(midi(note), 0.22 * beat, 0.42 * acc), t0 + b * beat + k * 0.004)
            if not (b == 3 and bar % 2 == 1):
                place(bass, bass_note(midi(root - 12 if b % 2 == 0 else root - 5), 0.35 * beat, 0.85 * acc), t0 + b * beat)
        if bar % 2 == 1:  # arrastre: corrida cromática hacia el compás siguiente
            nxt = chords[(bar + 1) % len(chords)][1] - 12
            for j, nn in enumerate([nxt - 3, nxt - 2, nxt - 1]):
                place(bass, bass_note(midi(nn), 0.3 * beat, 0.6 + j * 0.1), t0 + (3 + j / 3) * beat)
        place(drums, kick(0.5), t0)
        place(drums, brush(0.25, 0.25, 1500, 6000), t0 + 2 * beat)
        if bar >= 4:  # el bandoneón entra después de 4 compases
            rhythm = [(0, 0.9), (1, 0.45), (1.5, 0.45), (2, 0.9), (3, 0.45), (3.5, 0.45)] if bar % 2 == 0 else \
                     [(0, 1.4), (1.5, 0.45), (2, 0.9), (3, 0.9), (3.5, 0.0), (3.75, 0.0)]
            for (b, length), nn in zip(rhythm, mel):
                if length > 0:
                    place(lead, reed_note(midi(nn), length * beat, 0.45), t0 + b * beat)
    keys = lowpass_fast(keys, 2600, MSR)
    finish_loop("capo_loop", [(keys, 0.3, -1), (lead, 0.42, 1), (bass, 0.45, 0), (drums, 0.45, 0)], n, total,
                vinyl=True, width=0.025)


if __name__ == "__main__":
    import sys
    only = sys.argv[1] if len(sys.argv) > 1 else "all"
    if only in ("all", "sfx"):
        make_sfx()
        print("efectos listos")
    if only in ("all", "music"):
        make_music()
        make_menu()
        make_shop()
        make_capo()
