#!/usr/bin/env python3
"""Match sounds for the match screen (src/MatchSounds.lua): crowd, whistles, ball, card, choice, coin.

Every sound here is synthesised from scratch (sine/saw oscillators, formant-filtered "voices",
filtered noise): no samples, nothing downloaded. Writes OGG Vorbis, 44.1 kHz mono, to
assets/audio/match/.

    python3 tools/make_match_sounds.py            # make the sounds (and print the level check)
    python3 tools/make_match_sounds.py --check    # levels, lengths, loop seam and a waveform/spectrogram sheet

Needs: pip install numpy scipy soundfile matplotlib

Loudness: every file is set to a short-term level (the loudest 300 ms window, LEVEL_DB); the crowd bed
sits well under the one-shots, the whistles a bit under the crowd cues (they're piercing), and the
little UI sounds (choice, coin) under those. Peaks at or under -1 dBFS. crowd_loop.ogg is built
"round" (circular filtering, modulation periods that divide its length) so its end runs straight
into its start: it loops with no click and no crossfade.
"""
import os
import sys

import numpy as np
import soundfile as sf
from scipy.ndimage import minimum_filter1d, uniform_filter1d
from scipy.signal import butter, fftconvolve, sosfilt

SR = 44100
OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "match"))
rng = np.random.default_rng(2026)

LEVEL_DB = {
    "crowd_loop": -26.0,
    "crowd_cheer": -16.0, "crowd_ooh": -18.0, "crowd_groan": -18.5, "crowd_applause": -18.0,
    "whistle_short": -20.0, "whistle_kickoff": -20.0, "whistle_half": -20.0, "whistle_full": -20.0,
    "kick": -17.0, "net": -19.0, "post": -19.0, "card": -18.0, "choice": -22.0, "coin": -21.0,
}
LENGTH = {  # (shortest, longest) seconds allowed by --check
    "crowd_loop": (6.0, 10.0), "crowd_cheer": (3.0, 4.0), "crowd_ooh": (1.4, 1.6), "crowd_groan": (1.4, 1.6),
    "crowd_applause": (2.0, 3.0),
}
SHORT_MAX = 2.0  # everything else
PEAK_DB = -1.0
LOOP_SEC = 8.0


# ---------------------------------------------------------------- building blocks
def t_axis(sec):
    return np.arange(int(SR * sec)) / SR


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
    return rng.standard_normal(int(round(SR * sec)))


def room(x, size=0.6, mix=0.18):
    """a small bright room: convolve with decaying noise"""
    n = int(SR * size)
    ir = lp(rng.standard_normal(n) * np.exp(-np.arange(n) / (SR * size / 5)), 7000)
    ir /= np.sqrt(np.sum(ir ** 2))
    return (1 - mix) * x + mix * 0.5 * fftconvolve(x, ir)[: len(x)]


def stadium(x, size=1.4, mix=0.3):
    """a big open-air space: a longer, darker tail"""
    n = int(SR * size)
    ir = lp(rng.standard_normal(n) * np.exp(-np.arange(n) / (SR * size / 4)), 4500)
    ir /= np.sqrt(np.sum(ir ** 2))
    return (1 - mix) * x + mix * 0.5 * fftconvolve(x, ir)[: len(x)]


VOWELS = {  # formant centres (Hz) and relative gains: a crowd's "aah", "ooh", "aww", "eh"
    "ah": ((750, 1.0), (1200, 0.55), (2600, 0.18)),
    "oo": ((330, 1.0), (850, 0.35), (2400, 0.06)),
    "aw": ((570, 1.0), (880, 0.6), (2500, 0.1)),
    "eh": ((560, 1.0), (1750, 0.5), (2550, 0.2)),
}


def formants(src, vowel, width=1.35):
    out = np.zeros_like(src)
    for fc, g in VOWELS[vowel]:
        out += g * bp(src, fc / width, fc * width)
    return out


def voices(sec, n, f_lo, f_hi, glide, vowel, seed, attack=0.12, jitter=0.08):
    """a crowd of n singing/shouting voices: saws at scattered pitches that each follow the pitch curve
    glide(t) (a multiplier), start a little apart, and wobble; through vowel formants"""
    r = np.random.default_rng(seed)
    t = t_axis(sec)
    src = np.zeros_like(t)
    g = glide(t)
    for _ in range(n):
        f0 = r.uniform(f_lo, f_hi)
        start = r.uniform(0, jitter)
        vib = 1 + 0.012 * np.sin(2 * np.pi * r.uniform(4, 7) * t + r.uniform(0, 6.3))
        f = f0 * g * vib
        ph = np.cumsum(f) / SR + r.uniform(0, 1)
        saw = 2 * (ph % 1.0) - 1
        on = np.clip((t - start) / attack, 0, 1)
        src += saw * on * r.uniform(0.5, 1.0)
    return formants(src, vowel) / np.sqrt(n)


def murmur(sec, lo=250, hi=2600):
    """crowd hubbub: band noise with a soft voice-like spectral tilt and fast random flutter"""
    x = bp(noise(sec), lo, hi)
    flutter = lp(rng.standard_normal(len(x)), 12)
    flutter = 1 + 0.6 * flutter / (np.std(flutter) + 1e-9)
    return x * np.clip(flutter, 0.2, 2.0)


def clap():
    """one hand clap: a short band-passed noise burst"""
    sec = 0.05
    c = rng.uniform(900, 2200)
    return bp(noise(sec), c / 1.8, c * 1.8) * env_ad(int(SR * sec), 0.0008, rng.uniform(0.006, 0.012))


def claps(sec, rate, shape):
    """lots of people clapping: rate claps a second at the start, scaled over time by shape(t)"""
    out = np.zeros(int(SR * sec) + SR // 10)
    at = 0.0
    while at < sec:
        k = shape(at)
        if k > 0.01 and rng.uniform() < k:
            place(out, clap() * rng.uniform(0.4, 1.0), at)
        at += rng.exponential(1.0 / rate)
    return out[: int(SR * sec)]


def pea_whistle(sec, f0=2900, attack=0.025, release=0.06, seed=0):
    """a referee's pea whistle: a bright tone whose pitch rattles fast (the pea), plus breath"""
    r = np.random.default_rng(seed)
    t = t_axis(sec)
    trill = r.uniform(28, 36)
    rattle = 0.035 * np.sin(2 * np.pi * trill * t) + 0.012 * np.sin(2 * np.pi * trill * 2.03 * t)
    bend = 1 + 0.03 * np.exp(-t / 0.05)  # a little "chirp" at the start of the blow
    f = f0 * (1 + rattle) * bend
    ph = 2 * np.pi * np.cumsum(f) / SR
    tone = np.sin(ph) + 0.18 * np.sin(2 * ph) + 0.05 * np.sin(3 * ph)
    tone *= 1 + 0.25 * np.sin(2 * np.pi * trill * t)  # the pea also chops the level
    breath = bp(rng.standard_normal(len(t)), 2000, 6000) * 0.12
    env = np.clip(t / attack, 0, 1) * np.clip((sec - t) / release, 0, 1)
    return lp((tone + breath) * env, 6500)


def bell(freq, sec, decay=0.6, bright=1.0):
    t = t_axis(sec)
    out = np.zeros_like(t)
    for ratio, amp, d in ((1.0, 1.0, 1.0), (2.0, 0.45 * bright, 0.55), (3.01, 0.22 * bright, 0.35),
                          (4.17, 0.12 * bright, 0.22)):
        if freq * ratio < SR / 2.2:
            out += amp * np.sin(2 * np.pi * freq * ratio * t) * np.exp(-t / (decay * d))
    return out * np.clip(t / 0.003, 0, 1)


def metal(freq, sec, partials, decay):
    """struck metal: inharmonic partials, the high ones dying first"""
    t = t_axis(sec)
    out = np.zeros_like(t)
    for ratio, amp, d in partials:
        if freq * ratio < SR / 2.2:
            out += amp * np.sin(2 * np.pi * freq * ratio * t + rng.uniform(0, 6.3)) * np.exp(-t / (decay * d))
    return out * np.clip(t / 0.0015, 0, 1)


def brass(freq, sec, attack=0.03, release=0.1, bright=0.8):
    t = t_axis(sec)
    phase = 2 * np.pi * freq * t
    swell = np.clip(t / attack, 0, 1)
    out = np.sin(phase)
    for k in range(2, 12):
        if freq * k > SR / 2.5:
            break
        out += (1 / k) * np.clip(swell * bright * 1.6 - (k - 1) * 0.1, 0, 1) * np.sin(k * phase)
    return out * swell * np.clip((sec - t) / release, 0, 1)


def thump(sec, f0, f1, tau, decay):
    t = t_axis(sec)
    f = f1 + (f0 - f1) * np.exp(-t / tau)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * env_ad(len(t), 0.001, decay)


# ---------------------------------------------------------------- circular helpers (for the loop)
def circ_filter(x, lo, hi):
    """band filter done in the frequency domain: the result wraps round with no seam"""
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    gain = 1 / np.sqrt(1 + (lo / np.maximum(f, 1e-3)) ** 4) / np.sqrt(1 + (f / hi) ** 4)
    return np.fft.irfft(X * gain, len(x))


def circ_place(buf, x, at):
    i = int(SR * at) % len(buf)
    idx = (i + np.arange(len(x))) % len(buf)
    np.add.at(buf, idx, x)


def circ_room(x, size=1.2, mix=0.3):
    n = int(SR * size)
    ir = lp(rng.standard_normal(n) * np.exp(-np.arange(n) / (SR * size / 4)), 4000)
    ir /= np.sqrt(np.sum(ir ** 2))
    pad = np.zeros(len(x))
    pad[:n] = ir
    wet = np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(pad), len(x))
    return (1 - mix) * x + mix * 0.5 * wet


# ---------------------------------------------------------------- the sounds
def crowd_loop():
    """the crowd bed under the match: a murmuring hubbub with slow swells and, now and then, a soft
    far-off "oh-oh-oh" chant. 8 s, built round so it loops seamlessly."""
    n = int(SR * LOOP_SEC)
    t = np.arange(n) / SR
    # hubbub: two bands of noise, each breathing slowly (periods that divide 8 s)
    low = circ_filter(rng.standard_normal(n), 180, 900)
    mid = circ_filter(rng.standard_normal(n), 600, 2600)
    flutter = circ_filter(rng.standard_normal(n), 0.5, 9)
    flutter = 1 + 0.45 * flutter / np.std(flutter)
    swell = 1 + 0.18 * np.sin(2 * np.pi * t / LOOP_SEC * 2 + 0.7) + 0.1 * np.sin(2 * np.pi * t / LOOP_SEC * 3 + 2.1)
    out = (1.0 * low + 0.55 * mid) * np.clip(flutter, 0.3, 2) * swell
    # lots of distant voices talking: formant blips scattered round the loop
    r = np.random.default_rng(7)
    for _ in range(140):
        sec = r.uniform(0.15, 0.45)
        v = voices(sec, 1, 110, 260, lambda tt: 1 + 0.08 * np.sin(np.pi * tt / sec), r.choice(list(VOWELS)),
                   int(r.integers(1 << 30)), attack=0.03)
        v *= np.sin(np.pi * np.linspace(0, 1, len(v))) ** 2 * r.uniform(0.05, 0.16)
        circ_place(out, v, r.uniform(0, LOOP_SEC))
    # a soft chant twice round the loop: "oh - oh - oh-oh" from a few hundred voices far away
    for start in (0.9, 4.9):
        for k, (dt, length) in enumerate(((0.0, 0.42), (0.55, 0.42), (1.1, 0.25), (1.4, 0.7))):
            sec = length + 0.25
            pitch = (1.0, 1.0, 1.12, 1.0)[k]
            ch = voices(sec, 24, 150 * pitch, 175 * pitch, lambda tt: np.ones_like(tt), "oo", 100 + k, attack=0.08)
            ch *= np.sin(np.pi * np.clip(np.linspace(0, 1, len(ch)) * 1.15, 0, 1)) ** 1.5
            circ_place(out, 0.45 * ch, start + dt)
    out = circ_room(out, 1.4, 0.35)
    return out


def crowd_cheer():
    """a goal: the roar goes up, holds, and settles with clapping and a few whoops"""
    sec = 3.6
    t = t_axis(sec)
    env = np.clip(t / 0.18, 0, 1) ** 1.5 * np.where(t < 1.4, 1.0, np.exp(-(t - 1.4) / 1.1))
    rise = lambda tt: 1 + 0.18 * np.clip(tt / 0.35, 0, 1) - 0.08 * np.clip((tt - 1.2) / 2, 0, 1)
    out = 0.9 * voices(sec, 60, 140, 320, rise, "ah", 11) * env
    out += 0.5 * voices(sec, 30, 260, 520, rise, "eh", 12) * env
    out += 0.7 * murmur(sec, 300, 3500) * env
    # whoops: a few higher voices sliding up
    r = np.random.default_rng(13)
    for _ in range(7):
        w = 0.35
        f0 = r.uniform(380, 620)
        wv = voices(w, 1, f0, f0 * 1.01, lambda tt: 1 + 0.5 * tt / w, "oo", int(r.integers(1 << 30)), attack=0.02)
        wv *= np.sin(np.pi * np.linspace(0, 1, len(wv)))
        place(out, 0.25 * wv, r.uniform(0.3, 1.8))
    out += 0.9 * claps(sec, 260, lambda a: np.clip((a - 0.6) / 0.6, 0, 1) * np.clip((sec - a) / 1.2, 0, 1))
    return fade_out(stadium(out, 1.4, 0.3), 0.5)


def crowd_ooh():
    """a near miss or a big save: "ooooh!" that rises then falls away"""
    sec = 1.5
    t = t_axis(sec)
    env = np.clip(t / 0.12, 0, 1) * np.where(t < 0.55, 1.0, np.exp(-(t - 0.55) / 0.35))
    glide = lambda tt: 1 + 0.22 * np.sin(np.pi * np.clip(tt / 1.0, 0, 1)) - 0.1 * np.clip((tt - 0.6) / 0.8, 0, 1)
    out = voices(sec, 50, 150, 300, glide, "oo", 21) * env
    out += 0.35 * murmur(sec, 250, 1800) * env
    return fade_out(stadium(out, 1.2, 0.28), 0.25)


def crowd_groan():
    """they score, or a sitter missed: "awwww" sliding down"""
    sec = 1.5
    t = t_axis(sec)
    env = np.clip(t / 0.1, 0, 1) * np.where(t < 0.45, 1.0, np.exp(-(t - 0.45) / 0.4))
    fall = lambda tt: 1.08 - 0.3 * np.clip(tt / 1.3, 0, 1)
    out = voices(sec, 50, 120, 240, fall, "aw", 31) * env
    out += 0.3 * murmur(sec, 200, 1500) * env
    return fade_out(stadium(out, 1.2, 0.28), 0.25)


def crowd_applause():
    """warm applause (Man of the Match, full time): claps swell in and patter out"""
    sec = 2.6
    t = t_axis(sec)
    out = claps(sec, 420, lambda a: np.clip(a / 0.25, 0, 1) * np.clip((sec - a) / 1.1, 0, 1))
    out += 0.25 * murmur(sec, 300, 2500) * np.clip(t / 0.3, 0, 1) * np.clip((sec - t) / 1.2, 0, 1)
    return fade_out(stadium(out, 1.0, 0.22), 0.3)


def whistle_short():
    """a foul or a booking: one quick peep"""
    out = np.zeros(int(SR * 0.6))
    place(out, pea_whistle(0.32, 2950, seed=1), 0.0)
    return room(fade_out(out, 0.1), 0.6, 0.18)


def whistle_kickoff():
    """kick off: one good long blast"""
    out = np.zeros(int(SR * 1.2))
    place(out, pea_whistle(0.85, 2900, seed=2), 0.0)
    return room(fade_out(out, 0.15), 0.6, 0.18)


def whistle_half():
    """half time: two blasts, short then long"""
    out = np.zeros(int(SR * 1.5))
    place(out, pea_whistle(0.3, 2900, seed=3), 0.0)
    place(out, pea_whistle(0.75, 2880, seed=4), 0.45)
    return room(fade_out(out, 0.12), 0.6, 0.18)


def whistle_full():
    """full time: three blasts, the last one long"""
    out = np.zeros(int(SR * 1.95))
    place(out, pea_whistle(0.28, 2900, seed=5), 0.0)
    place(out, pea_whistle(0.28, 2900, seed=6), 0.4)
    place(out, pea_whistle(0.9, 2870, seed=7), 0.8)
    return room(fade_out(out, 0.12), 0.6, 0.18)


def kick():
    """the ball struck: a round low thud with a leathery slap on top"""
    out = np.zeros(int(SR * 0.4))
    place(out, thump(0.35, 190, 70, 0.018, 0.06), 0.0)
    place(out, 0.5 * bp(noise(0.03), 900, 3500) * env_ad(int(SR * 0.03), 0.0005, 0.005), 0.0)
    place(out, 0.25 * thump(0.2, 420, 260, 0.01, 0.025), 0.0)
    return room(fade_out(out, 0.1), 0.3, 0.1)


def net():
    """the ball in the net: a soft thud and a swishing rustle of netting"""
    sec = 0.9
    out = np.zeros(int(SR * sec))
    place(out, 0.6 * thump(0.25, 140, 60, 0.02, 0.05), 0.0)
    x = noise(0.75)
    sw = np.zeros_like(x)
    hop = 1024
    win = np.hanning(2 * hop)
    for i in range(0, len(x) - 2 * hop, hop):
        fc = 4200 * (1400 / 4200) ** (i / len(x))
        sw[i: i + 2 * hop] += bp(x[i: i + 2 * hop], fc / 1.7, min(fc * 1.7, SR / 2.2)) * win
    rustle = 1 + 1.5 * (lp(rng.uniform(0, 1, len(sw)), 60, 1) > 0.5)
    sw *= rustle * env_ad(len(sw), 0.015, 0.22)
    place(out, 1.2 * sw, 0.01)
    return room(fade_out(out, 0.15), 0.4, 0.12)


def post():
    """off the post: a dull hollow "dunk" (Mark, 25 Dec: the old one went "ping"). A ball is soft and heavy, so it's nearly all low knock;
    the pipe hums for a moment under it and stops"""
    sec = 0.6
    out = np.zeros(int(SR * sec))
    place(out, 1.0 * thump(0.22, 210, 120, 0.02, 0.05), 0.0)
    place(out, 0.5 * metal(236, 0.45, ((1.0, 1.0, 1.0), (1.52, 0.5, 0.7), (2.31, 0.22, 0.45)), 0.11), 0.0)
    place(out, 0.35 * bp(noise(0.03), 300, 1400) * np.linspace(1, 0, int(SR * 0.03)) ** 2, 0.0)
    return room(fade_out(out, 0.2), 0.35, 0.1)


def card():
    """a yellow/red card pops up: a quick cheeky "dun-DUN" stab (not scary)"""
    out = np.zeros(int(SR * 0.75))
    for n in (392.0, 493.9):  # G4 + B4
        place(out, 0.4 * brass(n, 0.12, 0.012, 0.04, 0.9), 0.0)
    for n in (349.2, 440.0, 523.3):  # F4 A4 C5: a step down, a bit "uh-oh"
        place(out, 0.35 * brass(n, 0.42, 0.015, 0.2, 0.9), 0.14)
    place(out, 0.3 * bell(1046.5, 0.5, 0.25), 0.14)
    return room(fade_out(out, 0.15), 0.4, 0.15)


def choice():
    """a choice card appears: a soft round pop with a little sparkle"""
    out = np.zeros(int(SR * 0.35))
    place(out, thump(0.2, 900, 420, 0.025, 0.05), 0.0)
    place(out, 0.25 * bell(1568.0, 0.3, 0.12), 0.03)
    return room(fade_out(out, 0.08), 0.3, 0.1)


COIN_LAND = 0.85  # seconds into coin.ogg where the coin lands (MatchSounds.COIN_LAND)


def coin():
    """the coin toss: a bright flick "ting", a faint spinning shimmer, then it lands: clink-clink-rattle"""
    sec = 1.3
    out = np.zeros(int(SR * sec))
    partials = ((1.0, 1.0, 1.0), (2.41, 0.5, 0.6), (3.93, 0.3, 0.4), (5.6, 0.15, 0.25))
    place(out, 0.8 * metal(2350, 0.8, partials, 0.35), 0.0)
    t = t_axis(0.7)
    shimmer = np.sin(2 * np.pi * 4700 * t) * (0.5 + 0.5 * np.sin(2 * np.pi * 14 * t)) * env_ad(len(t), 0.05, 0.25)
    place(out, 0.06 * shimmer, 0.05)
    for k, (dt, g) in enumerate(((0.0, 0.7), (0.11, 0.4), (0.19, 0.25), (0.24, 0.15))):
        place(out, g * metal(1900 + 90 * k, 0.4, partials, 0.12), COIN_LAND + dt)
        place(out, g * 0.4 * bp(noise(0.01), 2000, 7000) * np.linspace(1, 0, int(SR * 0.01)), COIN_LAND + dt)
    return room(fade_out(out, 0.15), 0.4, 0.12)


SOUNDS = {
    "crowd_loop": crowd_loop, "crowd_cheer": crowd_cheer, "crowd_ooh": crowd_ooh, "crowd_groan": crowd_groan,
    "crowd_applause": crowd_applause,
    "whistle_short": whistle_short, "whistle_kickoff": whistle_kickoff, "whistle_half": whistle_half,
    "whistle_full": whistle_full,
    "kick": kick, "net": net, "post": post, "card": card, "choice": choice, "coin": coin,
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
    ceil = 10 ** (ceiling_db / 20)
    need = np.minimum(1.0, ceil / (np.abs(x) + 1e-12))
    w = int(SR * 0.005)
    g = uniform_filter1d(minimum_filter1d(need, 4 * w + 1, mode="wrap"), 2 * w + 1, mode="wrap")
    return x * np.minimum(g, need)


def master(name, x):
    loop = name == "crowd_loop"
    if loop:
        x = circ_filter(x - np.mean(x), 35, 16000)  # stays round
    else:
        x = hp(x - np.mean(x), 35)
    x *= 10 ** ((LEVEL_DB[name] - short_term_db(x)) / 20)
    x = limit(x, PEAK_DB - 0.3)
    if not loop:
        n = int(SR * 0.003)
        x[:n] *= np.linspace(0, 1, n)
        x[-n:] *= np.linspace(1, 0, n)
    return x.astype(np.float32)


def make():
    os.makedirs(OUT, exist_ok=True)
    for name, fn in SOUNDS.items():
        sf.write(os.path.join(OUT, name + ".ogg"), master(name, fn()), SR, format="OGG", subtype="VORBIS")
    print("wrote", len(SOUNDS), "files to", OUT)


def seam(x):
    """how big the jump from the last sample to the first is, against the loop's typical step (1 = typical)"""
    steps = np.abs(np.diff(x))
    return float(abs(x[0] - x[-1]) / (np.percentile(steps, 99) + 1e-12))


def check(sheet=True):
    rows, bad = [], 0
    for name in SOUNDS:
        path = os.path.join(OUT, name + ".ogg")
        x, sr = sf.read(path, dtype="float32")
        dur = len(x) / sr
        pk, st = peak_db(x), short_term_db(x)
        clipped = int(np.sum(np.abs(x) >= 0.999))
        size = os.path.getsize(path)
        lo, hi = LENGTH.get(name, (0.1, SHORT_MAX))
        good = sr == 44100 and x.ndim == 1 and lo <= dur <= hi and pk <= -0.5 and clipped == 0 and size < 250_000
        good = good and abs(st - LEVEL_DB[name]) <= 1.5
        extra = ""
        if name == "crowd_loop":
            s = seam(x)
            # the 200 ms across the join (last 100 ms + first 100 ms) should be as loud as the loop usually is
            n = int(sr * 0.1)
            join = np.concatenate([x[-n:], x[:n]])
            wins = [x[i:i + 2 * n] for i in range(0, len(x) - 2 * n, n)]
            usual = np.median([np.sqrt(np.mean(w ** 2)) for w in wins])
            edge = 20 * np.log10(np.sqrt(np.mean(join ** 2)) / usual)
            extra = f"  seam {s:.2f} (<= 1 = no click)  join {edge:+.1f} dB v usual"
            good = good and s <= 1.0 and abs(edge) <= 3
        bad += 0 if good else 1
        rows.append((name, dur, pk, st, x, sr))
        print(f"{name:16s} {dur:5.2f} s  peak {pk:6.2f} dBFS  loudest 300ms {st:6.2f} dBFS  {size / 1024:5.1f} KB  "
              f"{sr} Hz {'mono' if x.ndim == 1 else 'STEREO'}{extra}  {'OK' if good else 'PROBLEM'}")
    print(f"{len(rows) - bad} of {len(rows)} OK (44.1 kHz mono, length in range, level within 1.5 dB of its target, "
          f"peak <= -0.5 dBFS after Vorbis, no clipping, < 250 KB, the loop's seam clean)")
    if sheet:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
        span = 8.0
        fig, axes = plt.subplots(len(rows), 2, figsize=(13, 1.25 * len(rows)), gridspec_kw={"width_ratios": [3, 2]})
        for (name, dur, pk, st, x, sr), (a, b) in zip(rows, axes):
            a.plot(np.arange(len(x)) / sr, x, lw=0.3, color="#2a6fdb")
            a.set_xlim(0, span)
            a.set_ylim(-1, 1)
            for s in (1, -1):
                a.axhline(s * 10 ** (-1 / 20), color="#d33", lw=0.5)
            a.set_ylabel(name, rotation=0, ha="right", va="center", fontsize=8)
            a.set_yticks([])
            a.text(span - 0.02, 0.6, f"{dur:.2f}s  peak {pk:.1f}  loudest {st:.1f} dBFS", ha="right", fontsize=7)
            b.specgram(x, NFFT=1024, Fs=sr, noverlap=768, cmap="magma", vmin=-120)
            b.set_ylim(0, 10000)
            b.set_xlim(0, span)
            b.set_yticks([])
            if a is not axes[-1][0]:
                a.set_xticks([])
                b.set_xticks([])
        fig.suptitle("Match sounds: waveform (red = -1 dBFS) and spectrogram (0-10 kHz), seconds", fontsize=10)
        fig.tight_layout()
        out = os.path.join(OUT, "match_sounds_sheet.png")
        fig.savefig(out, dpi=70)
        print("sheet:", out)
    return bad


if __name__ == "__main__":
    if "--check" in sys.argv:
        sys.exit(1 if check("--no-sheet" not in sys.argv) else 0)
    make()
    sys.exit(1 if check(False) else 0)
