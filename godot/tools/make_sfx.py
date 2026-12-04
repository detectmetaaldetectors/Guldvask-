# Maakt de geluidjes van de webversie (Web Audio) na als WAV-bestanden voor Godot.
# Draai: python3 godot/tools/make_sfx.py
import numpy as np, wave, os
SR = 44100
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sfx')
rng = np.random.default_rng(7)

def save(name, x):
    x = np.clip(x, -1, 1)
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32000).astype('<i2').tobytes())

def env_tone(freq, dur, kind='sine', vol=0.25):
    n = int(SR * (dur + 0.05)); t = np.arange(n) / SR
    ph = 2 * np.pi * freq * t
    if kind == 'sine': o = np.sin(ph)
    elif kind == 'triangle': o = 2 / np.pi * np.arcsin(np.sin(ph))
    else: o = 2 * ((freq * t) % 1) - 1
    a = np.minimum(1, t / 0.01)
    d = np.where(t < 0.01, 1, np.exp(np.log(0.001 / vol) * (t - 0.01) / max(0.01, dur - 0.01)))
    return o * vol * a * np.minimum(1, d / 1) * (t < dur + 0.05)

def mix(parts, total):
    out = np.zeros(int(SR * total))
    for start, sig in parts:
        s = int(SR * start); e = min(len(out), s + len(sig)); out[s:e] += sig[:e - s]
    return out

def brown(sec):
    w = rng.uniform(-1, 1, int(SR * sec)); out = np.zeros_like(w); last = 0.0
    for i, v in enumerate(w):
        last = (last + 0.04 * v) / 1.04; out[i] = last * 3.2
    return out

def biquad(x, kind, f0, q=0.707):
    w0 = 2 * np.pi * f0 / SR; al = np.sin(w0) / (2 * q); c = np.cos(w0)
    if kind == 'lp': b = [(1 - c) / 2, 1 - c, (1 - c) / 2]
    else: b = [al, 0, -al]  # bandpass
    a = [1 + al, -2 * c, 1 - al]
    b = [v / a[0] for v in b]; a = [1, a[1] / a[0], a[2] / a[0]]
    y = np.zeros_like(x); x1 = x2 = y1 = y2 = 0.0
    for i, v in enumerate(x):
        o = b[0] * v + b[1] * x1 + b[2] * x2 - a[1] * y1 - a[2] * y2
        x2, x1, y2, y1 = x1, v, y1, o; y[i] = o
    return y

save('plink_gold', mix([(0, env_tone(1400, .35, 'sine', .2)), (.02, env_tone(2637, .2, 'sine', .05))], .5))
save('plink_gem', env_tone(720, .25, 'triangle', .15))
save('plink_rare', mix([(i * .08, env_tone(f, .6, 'sine', .18)) for i, f in enumerate([784, 988, 1175, 1568])], 1.0))
save('coins', mix([(i * .06, env_tone(f, .25, 'triangle', .12)) for i, f in enumerate([1046, 1318, 1568, 2093])], .55))
save('chime', mix([(i * .12, env_tone(f, .9, 'sine', .12)) for i, f in enumerate([523, 659, 784, 1046])], 1.4))
# thud: sinus 180 -> 60 Hz
t = np.arange(int(SR * .25)) / SR
f = 180 * (60 / 180) ** np.minimum(1, t / .15); ph = 2 * np.pi * np.cumsum(f) / SR
save('thud', np.sin(ph) * .3 * np.exp(np.log(.001 / .3) * np.minimum(1, t / .2)))
# scoop: ruis door laagdoorlaat
n = brown(.5); n = biquad(n, 'lp', 1400); t = np.arange(len(n)) / SR
save('scoop', n * .5 * np.exp(np.log(.001 / .5) * np.minimum(1, t / .45)))
# purr: zaagtand 55 Hz met trilling van 24 Hz
t = np.arange(int(SR * 1.3)) / SR
saw = 2 * ((55 * t) % 1) - 1
g = np.clip(0.06 * (1 - t / 1.2), 0, None) + 0.08 * np.sin(2 * np.pi * 24 * t) * (t < 1.2) * np.clip(1 - t / 1.2, 0, 1)
save('purr', biquad(saw, 'lp', 300) * g * 2.5)
# water: lus van bandpass-ruis (volume regelt het spel)
n = biquad(brown(3), 'bp', 900, .7); n /= np.abs(n).max() + 1e-9
fade = int(SR * .05); n[:fade] *= np.linspace(0, 1, fade); n[-fade:] *= np.linspace(1, 0, fade)
save('water_loop', n * .6)
print('ok', sorted(os.listdir(OUT)))
