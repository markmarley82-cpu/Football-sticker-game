"""Cut the match crowd sounds from free Pixabay recordings (Mark, 19 Dec 2026: "i want it to have a real football feel").

Mark asked for real football crowd recordings from Pixabay's free sound effects
(pixabay.com/sound-effects/search/football-crowd/). Pixabay's licence lets them be used in a game
without credit, but not passed on as standalone files, so the downloaded .mp3s and the clips made
here stay OUT of git (see .gitignore): only this script and the list of sources are kept.

Download (once): each SOURCES url into assets/audio/pixabay-src/p<n>.mp3, then run
    py -3 tools/make_crowd_from_pixabay.py
It writes assets/audio/match-pixabay/<key>.ogg (44.1 kHz mono): cut, faded, levelled; the crowd bed
loops without a click (the end is crossfaded into the start). Needs: pip install miniaudio numpy soundfile.
The pieces were picked from a loudness map of each recording (nobody has listened to them).
"""

import os
import miniaudio
import numpy as np
import soundfile as sf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "assets", "audio", "pixabay-src")
OUT = os.path.join(ROOT, "assets", "audio", "match-pixabay")
SR = 44100

# n: (title on Pixabay, page)
SOURCES = {
    131: ("Soccer Stadium game FCSP vs. Bochum", "https://pixabay.com/sound-effects/people-soccer-stadium-game-fcsp-vs-buchum-25743/"),
    120: ("soccer fans vocals field recording with zoom h2n", "https://pixabay.com/sound-effects/people-soccer-fans-vocals-field-recording-with-zoom-h2n-25401/"),
    63: ("football game in a big arena", "https://pixabay.com/sound-effects/city-football-game-in-a-big-arena-31575/"),
    13: ("Crowd Disappointment Reaction", "https://pixabay.com/sound-effects/people-crowd-disappointment-reaction-352718/"),
    34: ("Crowd Shocked Reaction", "https://pixabay.com/sound-effects/people-crowd-shocked-reaction-352766/"),
    61: ("Sound Effect - Crowd Applause and Cheering", "https://pixabay.com/sound-effects/people-sound-effect-crowd-applause-and-cheering-237756/"),
}

# Freesound (CC BY: credit in the game's AUDIO CREDITS and docs/AUDIO-SOURCES.md). Saved as
# assets/audio/freesound-src/<file>; the HQ preview mp3 is enough for the game.
FREESOUND = {
    "saints": ("saints_237677.mp3", "Football Crowd - When The Saints - Southampton Vs Hull at Saint Mary's Stadium",
               "Quistard", "CC BY 3.0", "https://freesound.org/people/Quistard/sounds/237677/"),
}

# key: source, start s, length s, fade-in s, fade-out s, target loudness (RMS dBFS), loop?
CLIPS = {
    "crowd_loop": (131, 80.0, 45.0, 0.0, 0.0, -21.0, True),      # St. Pauli terraces: singing, clapping, roars
    "crowd_chant": ("saints", 14.0, 24.0, 0.6, 3.0, -19.0, False),  # St Mary's singing When the Saints (Mark: the St. Pauli one "sounds foreign")
    "crowd_cheer": (63, 4.6, 5.0, 0.05, 1.5, -14.0, False),      # a big surge at 5.5 s, then it settles
    "crowd_groan": (13, 0.0, 3.0, 0.02, 0.6, -17.0, False),      # the whole "awww"
    "crowd_ooh": (34, 0.0, 2.2, 0.02, 0.5, -17.0, False),        # a gasp
    "crowd_applause": (61, 0.0, 5.5, 0.05, 1.5, -16.0, False),   # applause and cheering
}


def load(n):
    path = os.path.join(ROOT, "assets", "audio", "freesound-src", FREESOUND[n][0]) if n in FREESOUND else os.path.join(SRC, f"p{n}.mp3")
    s = miniaudio.decode_file(path, output_format=miniaudio.SampleFormat.FLOAT32,
                              nchannels=1, sample_rate=SR)
    return np.frombuffer(s.samples, dtype=np.float32).astype(np.float64)


def make(key):
    n, start, length, fin, fout, target, loop = CLIPS[key]
    a = load(n)
    i, cross = int(start * SR), int(2.0 * SR)
    if loop:
        # take the piece plus 2 s more, then fade that extra 2 s into the start: no click at the join
        x = a[i:i + int(length * SR) + cross].copy()
        tail, x = x[-cross:], x[:-cross]
        ramp = np.linspace(0, 1, cross)
        x[:cross] = x[:cross] * ramp + tail * (1 - ramp)
    else:
        x = a[i:i + int(length * SR)].copy()
        if fin > 0:
            x[:int(fin * SR)] *= np.linspace(0, 1, int(fin * SR))
        if fout > 0:
            x[-int(fout * SR):] *= np.linspace(1, 0, int(fout * SR)) ** 2
    rms = np.sqrt(np.mean(x ** 2))
    x *= 10 ** (target / 20) / max(rms, 1e-9)
    peak = np.max(np.abs(x))
    limit = 10 ** (-1 / 20)
    if peak > limit:  # keep peaks at or under -1 dBFS
        x *= limit / peak
    return x.astype(np.float32)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for key in CLIPS:
        x = make(key)
        path = os.path.join(OUT, key + ".ogg")
        # in chunks: libsndfile's ogg writer overflows the stack on one big write (Windows)
        with sf.SoundFile(path, "w", SR, 1, format="OGG", subtype="VORBIS") as f:
            for i in range(0, len(x), 8192):
                f.write(x[i:i + 8192])
        rms = 20 * np.log10(np.sqrt(np.mean(x.astype(np.float64) ** 2)) + 1e-9)
        peak = 20 * np.log10(np.max(np.abs(x)) + 1e-9)
        print(f"{key}: {len(x) / SR:.2f} s, RMS {rms:.1f} dB, peak {peak:.1f} dB, {os.path.getsize(path) // 1024} KB")
