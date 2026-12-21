"""Mark's 21 Dec sounds (Pixabay downloads in his Downloads folder) cut and levelled for the game.
py tools/make_sounds_21dec.py <downloads folder> <out folder>   (needs miniaudio numpy soundfile)
Sources (Pixabay Content Licence): crowd-cheering-379666, cheering-lech-poznan-w-grodzie-przemysawa-23379,
entrainement-football-381795, football-crowd-3-69245, ireland-gaelic-football-match-1-17863, metal-whistle-6121."""
import os, sys, miniaudio, numpy as np, soundfile as sf
SR = 44100
src, out = sys.argv[1], sys.argv[2]
def load(name):
    d = miniaudio.decode_file(os.path.join(src, name), output_format=miniaudio.SampleFormat.FLOAT32, nchannels=1, sample_rate=SR)
    return np.frombuffer(d.samples, dtype=np.float32).copy()
def cut(a, t0, t1, fade=0.01):
    x = a[int(t0 * SR):int(t1 * SR)].copy(); f = int(fade * SR)
    if f: x[:f] *= np.linspace(0, 1, f); x[-f:] *= np.linspace(1, 0, f)
    return x
def rms_db(x): return 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-9)
def level(x, target_rms=None, peak=-1.0):
    if target_rms is not None: x = x * 10 ** ((target_rms - rms_db(x)) / 20)
    p = np.max(np.abs(x)); lim = 10 ** (peak / 20)
    return x * (lim / p) if (p > lim or target_rms is None) else x  # no target: bring the peak up to it too
def loop(a, t0, t1, xf=2.0):
    x = a[int(t0 * SR):int(t1 * SR)].copy(); n = int(xf * SR)
    head, body = x[:n], x[n:]
    body[-n:] = body[-n:] * np.linspace(1, 0, n) + head * np.linspace(0, 1, n)
    return body
gap = lambda s: np.zeros(int(s * SR), dtype=np.float32)
def save(name, x):
    # written in small blocks: libsndfile's Vorbis encoder can crash on one big write
    with sf.SoundFile(os.path.join(out, name + ".ogg"), "w", SR, 1, format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(x), 8192):
            f.write(x[i:i + 8192].astype(np.float32))
    print(name, f"{len(x) / SR:.2f}s rms {rms_db(x):.1f}dB peak {20 * np.log10(np.max(np.abs(x))):.1f}dB")
w = load("freesound_community-metal-whistle-6121.mp3")
b = lambda t0, t1: cut(w, t0 - 0.03, t1 + 0.05)
save("fcg_whistle_short", level(b(0.83, 1.31), peak=-3))
save("fcg_whistle_kickoff", level(b(12.78, 13.60), peak=-3))
save("fcg_whistle_half", level(np.concatenate([b(3.98, 4.59), gap(0.18), b(6.92, 7.44)]), peak=-3))
save("fcg_whistle_full", level(np.concatenate([b(0.83, 1.31), gap(0.15), b(9.54, 9.98), gap(0.15), b(12.78, 13.60)]), peak=-3))
c = load("u_xg7ssi08yr-crowd-cheering-379666.mp3")
save("fcg_goal_roar2", level(cut(c, 0.8, 12.0, fade=2.0), peak=-1))
save("fcg_crowd_poznan", level(loop(load("freesound_community-cheering-lech-poznan-w-grodzie-przemysawa-23379.mp3"), 5, 52), -20))
save("fcg_crowd_gaelic", level(loop(load("freesound_community-ireland-gaelic-football-match-1-17863.mp3"), 26, 88), -22))
save("fcg_crowd_murmur", level(loop(load("freesound_community-football-crowd-3-69245.mp3"), 0.5, 38.5), -26))
save("fcg_warmup", level(loop(load("ul300-entrainement-football-381795.mp3"), 0, 42), -24))
