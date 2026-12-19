#!/usr/bin/env python3
"""Pack-opening sound effects for the in-world pack show (src/PackShow.lua).

Every sound here is synthesised from scratch (sine/saw oscillators, plucked strings, filtered
noise): no samples, nothing downloaded. Writes OGG Vorbis, 44.1 kHz mono, to assets/audio/pack/.

    python3 tools/make_pack_sounds.py            # make the sounds (and print the level check)
    python3 tools/make_pack_sounds.py --check    # levels, lengths and a waveform/spectrogram sheet

Needs: pip install numpy scipy soundfile matplotlib

Loudness: every file is set to the same short-term level (the loudest 300 ms window), stepped up
only a little from reveal_1 to legend (LEVEL_DB), so the cues get bigger by getting RICHER (more
notes, bells, shimmer, cymbal), not just louder. Peaks are kept at or under -1 dBFS.
"""
import os
import sys

import numpy as np
import soundfile as sf
from scipy.ndimage import minimum_filter1d, uniform_filter1d
from scipy.signal import butter, fftconvolve, sosfilt

SR = 44100
OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "pack"))
rng = np.random.default_rng(1982)

# short-term level (dBFS RMS of the loudest 300 ms) for each file
LEVEL_DB = {
    "pack_shake": -18.0, "pack_tear": -16.0, "shiny_sparkle": -20.0, "drumroll": -18.0,
    "reveal_1": -17.0, "reveal_2": -16.5, "reveal_3": -16.0, "reveal_4": -15.5, "reveal_5": -15.0,
    "legend": -14.5,
}
PEAK_DB = -1.0


# ---------------------------------------------------------------- building blocks
def t_axis(sec):
    return np.arange(int(SR * sec)) / SR


def note(name):
    """'C5' -> Hz"""
    names = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    semis = names[name[0]]
    rest = name[1:]
    if rest.startswith("#"):
        semis += 1
        rest = rest[1:]
    return 440.0 * 2 ** ((semis + (int(rest) - 4) * 12) / 12)


def env_ad(n, attack, decay_tau):
    t = np.arange(n) / SR
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    return a * np.exp(-np.maximum(t - attack, 0) / decay_tau)


def fade_out(x, sec):
    n = min(len(x), int(SR * sec))
    x[-n:] *= np.linspace(1, 0, n) ** 2
    return x


def place(buf, x, at):
    i = int(SR * at)
    j = min(len(buf), i + len(x))
    if j > i:
        buf[i:j] += x[: j - i]


def bp(x, lo, hi, order=2):
    return sosfilt(butter(order, [lo, hi], btype="band", fs=SR, output="sos"), x)


def lp(x, f, order=2):
    return sosfilt(butter(order, f, btype="low", fs=SR, output="sos"), x)


def hp(x, f, order=2):
    return sosfilt(butter(order, f, btype="high", fs=SR, output="sos"), x)


def noise(sec):
    return rng.standard_normal(int(SR * sec))


def bell(freq, sec, decay=0.6, bright=1.0):
    """a soft glockenspiel-ish bell: a few slightly inharmonic partials, the high ones die first"""
    t = t_axis(sec)
    out = np.zeros_like(t)
    for ratio, amp, d in ((1.0, 1.0, 1.0), (2.0, 0.45 * bright, 0.55), (3.01, 0.22 * bright, 0.35),
                          (4.17, 0.12 * bright, 0.22), (5.43, 0.06 * bright, 0.15)):
        if freq * ratio < SR / 2.2:
            out += amp * np.sin(2 * np.pi * freq * ratio * t) * np.exp(-t / (decay * d))
    return out * np.clip(t / 0.003, 0, 1)


def pluck(freq, sec, damp=0.996):
    """Karplus-Strong plucked string (soft, round)"""
    n = int(SR * sec)
    period = int(SR / freq)
    buf = lp(rng.uniform(-1, 1, period), 3000, 1)
    out = np.zeros(n)
    for i in range(n):
        k = i % period
        v = buf[k]
        out[i] = v
        buf[k] = damp * 0.5 * (v + buf[(k + 1) % period])
    return out


def brass(freq, sec, attack=0.04, release=0.25, bright=0.7):
    """a friendly brass-ish note: additive saw whose brightness swells in with the attack"""
    t = t_axis(sec)
    f = freq * (1 + 0.004 * np.sin(2 * np.pi * 5.2 * t) * np.clip((t - 0.15) / 0.2, 0, 1))
    phase = 2 * np.pi * np.cumsum(f) / SR
    swell = np.clip(t / attack, 0, 1)
    out = np.sin(phase)
    for k in range(2, 14):
        if freq * k > SR / 2.5:
            break
        out += (1 / k) * np.clip(swell * bright * 1.6 - (k - 1) * 0.09, 0, 1) * np.sin(k * phase)
    return out * swell * np.clip((sec - t) / release, 0, 1)


def choir(freq, sec, attack=0.25):
    """an 'aah' pad: three detuned saws through vowel formants"""
    t = t_axis(sec)
    src = np.zeros_like(t)
    for det in (-0.006, 0.0, 0.007):
        src += 2 * ((freq * (1 + det) * t) % 1.0) - 1
    out = 0.9 * bp(src, 600, 850) + 0.6 * bp(src, 1050, 1350) + 0.25 * bp(src, 2400, 2900)
    return out * np.clip(t / attack, 0, 1) * np.clip((sec - t) / 0.4, 0, 1)


def whoosh(sec, f0, f1, q=1.6):
    """band-passed noise whose centre sweeps f0 -> f1 (done in short overlapping chunks)"""
    x = noise(sec)
    out = np.zeros_like(x)
    hop = 1024
    win = np.hanning(2 * hop)
    last = max(1, len(x) - 2 * hop)
    for i in range(0, len(x) - 2 * hop, hop):
        fc = f0 * (f1 / f0) ** (i / last)
        out[i: i + 2 * hop] += bp(x[i: i + 2 * hop], fc / q, min(fc * q, SR / 2.2)) * win
    return out * np.sin(np.pi * np.linspace(0, 1, len(out))) ** 1.5


PENTA = [note(n) for n in ("C6", "D6", "E6", "G6", "A6", "C7", "D7", "E7", "G7", "A7", "C8")]


def sparkles(sec, count, lo=2400, hi=6200, decay=0.09, seed=0):
    """little glittery 'tings' scattered in time (pentatonic, so they always sound happy)"""
    r = np.random.default_rng(seed)
    out = np.zeros(int(SR * sec))
    choices = [f for f in PENTA if lo <= f <= hi]
    for _ in range(count):
        f = r.choice(choices)
        at = r.uniform(0, max(0.01, sec - 0.25))
        g = np.sin(2 * np.pi * f * t_axis(0.25)) * env_ad(int(SR * 0.25), 0.002, decay) * r.uniform(0.35, 1)
        place(out, g, at)
    return out


def cymbal_swell(sec, peak_at):
    """a soft brushed-cymbal swell (high-passed noise) rising to peak_at, then ringing off"""
    x = hp(noise(sec), 5000) + 0.4 * bp(noise(sec), 3000, 8000)
    t = t_axis(sec)
    e = np.where(t < peak_at, (t / peak_at) ** 2.2, np.exp(-(t - peak_at) / 0.5))
    return x * e


def snare(sec=0.12, tone=190):
    t = t_axis(sec)
    return 0.5 * np.sin(2 * np.pi * tone * t) * np.exp(-t / 0.03) + bp(noise(sec), 1500, 7000) * np.exp(-t / 0.045)


def roll(sec, start_rate=14, end_rate=26):
    """a drum roll that gets faster and louder"""
    out = np.zeros(int(SR * sec) + SR // 4)
    at = 0.0
    while at < sec:
        frac = at / sec
        level = 0.25 + 0.75 * frac ** 1.4
        place(out, snare(0.1, 185 + rng.uniform(-10, 10)) * level * rng.uniform(0.85, 1.0), at)
        at += 1.0 / (start_rate + (end_rate - start_rate) * frac)
    return out[: int(SR * sec)]


def boom(sec=0.8, f0=110, f1=55):
    """a soft timpani-ish low boom"""
    t = t_axis(sec)
    f = f1 + (f0 - f1) * np.exp(-t / 0.05)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * env_ad(len(t), 0.004, 0.28)


def room(x, size=0.6, mix=0.18):
    """a small bright room: convolve with decaying noise"""
    n = int(SR * size)
    ir = lp(noise(n / SR) * np.exp(-np.arange(n) / (SR * size / 5)), 7000)
    ir /= np.sqrt(np.sum(ir ** 2))
    return (1 - mix) * x + mix * 0.5 * fftconvolve(x, ir)[: len(x)]


# ---------------------------------------------------------------- the sounds
def pack_shake():
    """foil crinkle getting busier over a soft rumble (the pack shaking before it tears)"""
    sec = 1.0
    out = np.zeros(int(SR * sec))
    at = 0.0
    while at < sec - 0.05:
        frac = at / sec
        g = hp(noise(0.03), 2500) * env_ad(int(SR * 0.03), 0.002, 0.008) * (0.3 + 0.7 * frac)
        place(out, g * rng.uniform(0.5, 1), at)
        at += rng.uniform(0.012, 0.045) * (1.2 - 0.7 * frac)
    t = t_axis(sec)
    out += lp(noise(sec), 180) * 4 * (0.5 + 0.5 * np.sin(2 * np.pi * 9 * t)) * (t / sec) ** 1.5
    return room(fade_out(out, 0.08), 0.3, 0.1)


def pack_tear():
    """a quick rip sweeping up, a soft pop and a few sparkles"""
    sec = 0.8
    out = np.zeros(int(SR * sec))
    rip = whoosh(0.26, 1200, 4200, 1.8)
    crackle = lp((rng.uniform(0, 1, len(rip)) > 0.55).astype(float), 900, 1) * 2
    place(out, rip * (0.5 + crackle), 0.0)
    t = t_axis(0.25)
    f = 130 + 520 * np.exp(-t / 0.02)
    place(out, 1.6 * np.sin(2 * np.pi * np.cumsum(f) / SR) * env_ad(len(t), 0.001, 0.05), 0.24)
    place(out, 0.6 * hp(noise(0.01), 2000) * np.linspace(1, 0, int(SR * 0.01)), 0.24)
    place(out, 0.25 * sparkles(0.5, 5, seed=3), 0.28)
    return room(fade_out(out, 0.1), 0.4, 0.15)


def reveal_1():
    """duplicate / 1-star: one soft pluck and a little air"""
    out = np.zeros(int(SR * 0.7))
    place(out, 0.6 * whoosh(0.3, 500, 1400, 2.0), 0.0)
    place(out, pluck(note("G4"), 0.58, 0.994), 0.12)
    return room(fade_out(out, 0.15), 0.4, 0.15)


def reveal_2():
    """2-star / new: a bright two-note chime going up"""
    out = np.zeros(int(SR * 1.0))
    place(out, 0.4 * whoosh(0.3, 600, 2200, 2.0), 0.0)
    place(out, bell(note("E5"), 0.8, 0.45), 0.1)
    place(out, bell(note("C6"), 0.78, 0.5), 0.22)
    place(out, 0.5 * pluck(note("C5"), 0.6), 0.22)
    return room(fade_out(out, 0.2), 0.5, 0.18)


def reveal_3():
    """3-star: a quick strummed major chord with a sprinkle of sparkle"""
    out = np.zeros(int(SR * 1.35))
    place(out, 0.45 * whoosh(0.35, 500, 3000, 2.0), 0.0)
    for i, n in enumerate(("C5", "E5", "G5", "C6")):
        place(out, 0.8 * bell(note(n), 1.1, 0.6), 0.12 + i * 0.035)
        place(out, 0.35 * pluck(note(n) / 2, 1.0), 0.12 + i * 0.035)
    place(out, 0.3 * sparkles(0.9, 8, seed=31), 0.2)
    return room(fade_out(out, 0.3), 0.6, 0.2)


def reveal_4():
    """4-star / shiny: a rising arpeggio into a shimmering chord"""
    out = np.zeros(int(SR * 1.8))
    place(out, 0.5 * whoosh(0.45, 400, 5000, 1.8), 0.0)
    for i, n in enumerate(("C5", "E5", "G5", "C6", "E6")):
        place(out, 0.75 * bell(note(n), 1.2, 0.55), 0.08 + i * 0.07)
        place(out, 0.3 * pluck(note(n) / 2, 0.8), 0.08 + i * 0.07)
    t = t_axis(1.2)
    shim = sum(np.sin(2 * np.pi * note(n) * t) for n in ("G6", "C7", "E7")) / 3
    shim *= (0.6 + 0.4 * np.sin(2 * np.pi * 7 * t)) * env_ad(len(t), 0.15, 0.45)
    place(out, 0.35 * shim, 0.45)
    place(out, 0.35 * sparkles(1.2, 16, seed=41), 0.4)
    return room(fade_out(out, 0.35), 0.7, 0.22)


def reveal_5():
    """5-star / Team of the Week: da-da-DAAA fanfare, bells, a low boom and a cymbal swell"""
    out = np.zeros(int(SR * 2.6))
    place(out, 0.35 * cymbal_swell(1.6, 0.42), 0.0)
    place(out, 0.4 * whoosh(0.45, 300, 4000, 1.8), 0.0)
    place(out, 0.45 * brass(note("G4"), 0.13, 0.02, 0.05), 0.08)
    place(out, 0.45 * brass(note("G4"), 0.13, 0.02, 0.05), 0.24)
    for n in ("C4", "E4", "G4", "C5"):
        place(out, 0.32 * brass(note(n), 1.5, 0.05, 0.6, 0.8), 0.42)
    place(out, 0.9 * boom(0.9, 100, 50), 0.42)
    for i, n in enumerate(("C6", "E6", "G6", "C7")):
        place(out, 0.4 * bell(note(n), 1.6, 0.7), 0.42 + i * 0.05)
    place(out, 0.3 * sparkles(1.8, 22, seed=51), 0.5)
    return room(fade_out(out, 0.5), 0.9, 0.25)


def legend():
    """LEGEND: a drum-roll pickup into a big bright fanfare (C - F - C) with a choir pad, bells, sparkle"""
    out = np.zeros(int(SR * 2.5))
    hit = 0.4
    place(out, 0.55 * roll(hit, 18, 30), 0.0)
    place(out, 0.4 * cymbal_swell(2.0, hit + 0.02), 0.0)
    place(out, 1.0 * boom(1.0, 110, 48), hit)
    place(out, 0.5 * snare(0.2, 200), hit)
    for n in ("C4", "E4", "G4", "C5"):
        place(out, 0.28 * brass(note(n), 0.45, 0.03, 0.15, 0.9), hit)
    for n in ("F4", "A4", "C5", "F5"):
        place(out, 0.26 * brass(note(n), 0.3, 0.03, 0.12, 0.9), hit + 0.45)
    for n in ("C4", "E4", "G4", "C5", "E5"):
        place(out, 0.26 * brass(note(n), 1.25, 0.04, 0.7, 1.0), hit + 0.72)
    for n in ("C4", "G4", "C5", "E5"):
        place(out, 0.22 * choir(note(n), 1.95, 0.35), hit + 0.05)
    for i, n in enumerate(("C6", "E6", "G6", "C7", "E7")):
        place(out, 0.35 * bell(note(n), 1.3, 0.7), hit + 0.72 + i * 0.045)
    place(out, 0.35 * sparkles(1.9, 34, seed=61), hit + 0.1)
    return room(fade_out(out, 0.5), 1.0, 0.28)


def shiny_sparkle():
    """a glittery layer for shiny cards (played on top of the card's own cue)"""
    sec = 1.2
    t = t_axis(sec)
    out = 0.8 * sparkles(sec, 28, 1800, 6400, 0.11, seed=71)
    out += 0.15 * np.sin(2 * np.pi * np.cumsum(2000 + 2500 * (t / sec)) / SR) * env_ad(len(t), 0.05, 0.25)
    return room(fade_out(out, 0.3), 0.6, 0.3)


def drumroll():
    """a soft snare roll that builds, for the wait before a 4-star-or-better last card"""
    sec = 1.1
    out = roll(sec, 16, 28) + 0.15 * cymbal_swell(sec, sec)
    return fade_out(out, 0.04)


SOUNDS = {
    "pack_shake": pack_shake, "pack_tear": pack_tear,
    "reveal_1": reveal_1, "reveal_2": reveal_2, "reveal_3": reveal_3, "reveal_4": reveal_4, "reveal_5": reveal_5,
    "legend": legend, "shiny_sparkle": shiny_sparkle, "drumroll": drumroll,
}


# ---------------------------------------------------------------- levels
def short_term_db(x, win=0.3):
    n = int(SR * win)
    if len(x) <= n:
        return 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-12)
    c = np.cumsum(np.concatenate([[0], x.astype(np.float64) ** 2]))
    return 20 * np.log10(np.sqrt((c[n:] - c[:-n]) / n).max() + 1e-12)


def peak_db(x):
    return 20 * np.log10(np.max(np.abs(x)) + 1e-12)


def limit(x, ceiling_db):
    """a gentle peak limiter: a smoothed gain curve that only pulls the loudest moments down"""
    ceil = 10 ** (ceiling_db / 20)
    need = np.minimum(1.0, ceil / (np.abs(x) + 1e-12))
    w = int(SR * 0.005)
    g = uniform_filter1d(minimum_filter1d(need, 4 * w + 1), 2 * w + 1)
    return x * np.minimum(g, need)


def master(name, x):
    x = hp(x - np.mean(x), 35)
    x *= 10 ** ((LEVEL_DB[name] - short_term_db(x)) / 20)
    x = limit(x, PEAK_DB - 0.3)
    n = int(SR * 0.003)
    x[:n] *= np.linspace(0, 1, n)
    x[-n:] *= np.linspace(1, 0, n)
    return x.astype(np.float32)


def make():
    os.makedirs(OUT, exist_ok=True)
    for name, fn in SOUNDS.items():
        sf.write(os.path.join(OUT, name + ".ogg"), master(name, fn()), SR, format="OGG", subtype="VORBIS")
    print("wrote", len(SOUNDS), "files to", OUT)


def check(sheet=True):
    rows, bad = [], 0
    for name in SOUNDS:
        path = os.path.join(OUT, name + ".ogg")
        x, sr = sf.read(path, dtype="float32")
        dur = len(x) / sr
        pk, st = peak_db(x), short_term_db(x)
        clipped = int(np.sum(np.abs(x) >= 0.999))
        size = os.path.getsize(path)
        good = sr == 44100 and x.ndim == 1 and dur <= 3.0 and pk <= -0.5 and clipped == 0 and size < 200_000
        bad += 0 if good else 1
        rows.append((name, dur, pk, st, x, sr))
        print(f"{name:14s} {dur:5.2f} s  peak {pk:6.2f} dBFS  loudest 300ms {st:6.2f} dBFS  {size / 1024:5.1f} KB  "
              f"{sr} Hz {'mono' if x.ndim == 1 else 'STEREO'}  {'OK' if good else 'PROBLEM'}")
    print(f"{len(rows) - bad} of {len(rows)} OK (44.1 kHz mono, <= 3 s, peak <= -0.5 dBFS after Vorbis, no clipping, < 200 KB)")
    if sheet:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
        fig, axes = plt.subplots(len(rows), 2, figsize=(12, 1.3 * len(rows)), gridspec_kw={"width_ratios": [3, 2]})
        for (name, dur, pk, st, x, sr), (a, b) in zip(rows, axes):
            a.plot(np.arange(len(x)) / sr, x, lw=0.4, color="#2a6fdb")
            a.set_xlim(0, 3.0)
            a.set_ylim(-1, 1)
            for s in (1, -1):
                a.axhline(s * 10 ** (-1 / 20), color="#d33", lw=0.5)
            a.set_ylabel(name, rotation=0, ha="right", va="center", fontsize=8)
            a.set_yticks([])
            a.text(2.98, 0.6, f"{dur:.2f}s  peak {pk:.1f}  loudest {st:.1f} dBFS", ha="right", fontsize=7)
            b.specgram(x, NFFT=1024, Fs=sr, noverlap=768, cmap="magma", vmin=-120)
            b.set_ylim(0, 10000)
            b.set_xlim(0, 3.0)
            b.set_yticks([])
            if a is not axes[-1][0]:
                a.set_xticks([])
                b.set_xticks([])
        fig.suptitle("Pack opening sounds: waveform (red = -1 dBFS) and spectrogram (0-10 kHz), seconds", fontsize=10)
        fig.tight_layout()
        out = os.path.join(OUT, "pack_sounds_sheet.png")
        fig.savefig(out, dpi=80)
        print("sheet:", out)
    return bad


if __name__ == "__main__":
    if "--check" in sys.argv:
        sys.exit(1 if check("--no-sheet" not in sys.argv) else 0)
    make()
    sys.exit(1 if check(False) else 0)
