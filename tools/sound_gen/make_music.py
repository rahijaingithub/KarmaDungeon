"""Makes the twelve music files of Karma Dungeon (docs/SOUND_DRAFT.md section 2).

Everything is worked out here, no recordings (DEC-037). One tune in Bhupali, a gentle
five-note scale round D, on instruments built from their own overtones: tanpura drone,
bansuri, santoor, a low plucked string, water bowls, tabla and temple bells, in one room.

A loop is written on a ring: a note or an echo that runs past the end carries on at the
start, so it goes round with no gap and no dip (sound check, 2026-12-26).

Run: python tools/sound_gen/make_music.py [name ...]      Needs numpy, scipy and ffmpeg.
"""
import os, re, subprocess, sys, tempfile
from concurrent.futures import ProcessPoolExecutor
from functools import lru_cache
import numpy as np
from scipy.io import wavfile
from scipy.ndimage import gaussian_filter1d
from scipy.signal import butter, sosfilt

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, 'game', 'assets', 'audio', 'music')
FFMPEG = os.environ.get('FFMPEG', r'D:\Software\ffmpeg\bin\ffmpeg.exe')
SA = 293.66
SCALE = [0, 2, 4, 7, 9]
_ = None

# The game's tune (the first half as approved with the first music) and its answer.
A = [0, 2, 3, 4, 3, 2, 1, 0, 2, 1, 0, -1, 0, _, 1, 2, 3, _, 4, 3, 2, 1, 2, _, 0, 1, 2, 3, 2, 1, 0, _]
B = [4, _, 5, 4, 3, 2, 3, _, 2, _, 3, 2, 1, 0, 1, _, 2, 3, 4, 5, 7, 5, 4, 3, 2, 1, 2, _, 0, _, _, _]
# Soft chords from the same five notes, one for each eight steps.
HOME, SIX, FIVE, TWO = [-5, 0, 2, 3], [-6, -1, 0, 2], [-7, -2, 1, 3], [-4, 1, 3, 4]
CHORDS = [HOME, SIX, FIVE, HOME, SIX, TWO, FIVE, HOME]


def hz(deg, octave=0):
    o, d = divmod(deg, 5)
    return SA * 2 ** ((SCALE[d] + 12 * (o + octave)) / 12)


def tt(sec):
    return np.arange(int(sec * SR)) / SR


def band(x, lo, hi):
    return sosfilt(butter(2, [lo, hi], 'band', fs=SR, output='sos'), x)


def tail(x, sec=0.02):
    n = min(len(x), int(sec * SR))
    x[-n:] *= np.linspace(1, 0, n)
    return x


# ------------------------------------------------------------- instruments

def santoor(rng, f, sec=2.6, vel=0.7, ring=1.0, dark=1.0):
    """A hammered string: two strings a hair apart, high overtones fading first."""
    t = tt(sec)
    x = np.zeros(len(t))
    for cents, g in ((-2.0, 0.55), (1.8, 0.45)):
        ff = f * 2 ** (cents / 1200)
        for n in range(1, 26):
            fn = ff * n * np.sqrt(1 + 1.2e-4 * n * n)
            if fn > 11000:
                break
            amp = abs(np.sin(np.pi * n * 0.13)) / n ** 0.9 * np.exp(-n * (0.05 + 0.20 * (1 - vel)) * dark)
            x += g * amp * np.exp(-t * (1.0 + 0.42 * n) * (f / 440) ** 0.45 / ring) * np.sin(2 * np.pi * fn * t + rng.uniform(0, 6.28))
    hit = band(rng.normal(0, 1, len(t)), 1500, 5000) * np.exp(-t * 260) * 0.10 * vel
    x = (x + hit) * np.minimum(1, t / 0.0015)
    return tail(x * vel * 1.9, 0.1)


def low_string(rng, f, sec=2.4, vel=0.8):
    """A low plucked string with a soft slide into its note."""
    t = tt(sec)
    ph = 2 * np.pi * np.cumsum(f * 2 ** (-0.35 / 12 * np.exp(-t * 22))) / SR
    x = np.zeros(len(t))
    for n in range(1, 22):
        if f * n > 6000:
            break
        amp = abs(np.sin(np.pi * n * 0.19)) / n ** 0.75 * np.exp(-n * 0.10)
        x += amp * np.exp(-t * (0.9 + 0.30 * n)) * np.sin(ph * n + n * n * 0.7)
    return tail(x * vel * np.minimum(1, t / 0.003), 0.1)


def bowl(rng, f, sec=1.6, vel=0.7):
    """A china bowl of water: the note wobbles as the water rocks."""
    t = tt(sec)
    ph = 2 * np.pi * np.cumsum(f * (1 + 0.012 * np.sin(2 * np.pi * 6.0 * t) * np.exp(-t * 2.2))) / SR
    x = np.sin(ph) * np.exp(-t * 3.4) + 0.22 * np.sin(2.76 * ph) * np.exp(-t * 9) + 0.07 * np.sin(5.4 * ph) * np.exp(-t * 20)
    return tail(x * vel * np.minimum(1, t / 0.002), 0.1)


def bell(rng, f, sec=4.5, vel=0.6):
    t = tt(sec)
    x = np.zeros(len(t))
    for r, a, d in ((0.5, 0.25, 0.7), (1, 1, 0.9), (2.0, 0.42, 1.5), (3.01, 0.22, 2.4), (4.17, 0.10, 3.8), (5.43, 0.05, 5.5)):
        if f * r < 9000:
            x += a * np.exp(-d * t) * (np.sin(2 * np.pi * f * r * t) + 0.5 * np.sin(2 * np.pi * f * r * 1.0011 * t))
    return tail(x * vel * np.minimum(1, t / 0.004), 0.4)


def tabla(rng, kind, vel=0.6):
    if kind == 'ge':                       # the big drum: a soft round bend
        t = tt(0.7)
        f = 78 * (1 + 0.42 * np.exp(-((t - 0.05) / 0.09) ** 2))
        x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 6.0) * 1.3
        x += band(rng.normal(0, 1, len(t)), 120, 700) * np.exp(-t * 60) * 0.30
    else:                                  # the small drum, tuned to Sa
        t = tt(0.55)
        x = np.zeros(len(t))
        for n, a in ((1, 0.35), (2, 1.0), (3, 0.55), (4, 0.18)):
            x += a * np.sin(2 * np.pi * SA * n * 0.5 * t) * np.exp(-t * ((6 if kind == 'tin' else 13) + 3 * n))
        x += band(rng.normal(0, 1, len(t)), 900, 3800) * np.exp(-t * 170) * 0.25
        x *= 0.6
    return tail(x * vel * 1.45 * np.minimum(1, t / 0.002), 0.05)


def tick(rng, vel=0.3):
    """Tiny finger cymbals."""
    t = tt(0.7)
    x = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, a, d in ((3150, 1, 6), (4730, .6, 9), (6890, .3, 14)))
    return tail(x * vel * 0.4 * np.minimum(1, t / 0.002), 0.05)


def bansuri(rng, line, sec, breath=0.05, bright=1.0):
    """One breath line: [(frequency, start, length, loudness)]. Neighbouring notes slide."""
    n = int(sec * SR)
    t = np.arange(n) / SR
    pitch = np.full(n, np.log2(line[0][0]))
    amp = np.zeros(n)
    since = np.zeros(n)
    for k, (f, at, long, v) in enumerate(line):
        i, j = int(at * SR), min(n, int((at + long) * SR))
        pitch[i:] = np.log2(f)
        m = j - i
        if m <= 0:
            continue
        u = np.arange(m) / SR
        # Joined notes keep the breath, with a soft dip; a new breath starts from nothing.
        amp[i:j] = v * (0.82 + 0.18 * np.sin(np.pi * np.arange(m) / m)) * (1 - 0.42 * np.exp(-u / 0.045))
        since[i:j] = u
    amp = gaussian_filter1d(amp, 0.028 * SR)
    pitch = gaussian_filter1d(pitch, 0.017 * SR)
    drift = gaussian_filter1d(rng.normal(0, 1, n // 441 + 2), 12)
    drift = np.interp(np.arange(n), np.arange(len(drift)) * 441, drift / (np.abs(drift).max() + 1e-9))
    wave = np.sin(2 * np.pi * np.cumsum(4.9 + 0.35 * drift) / SR)
    deep = np.clip((since - 0.28) / 0.5, 0, 1)
    f = 2 ** (pitch + (0.10 * wave * deep + 0.03 * drift) / 12)
    ph = 2 * np.pi * np.cumsum(f) / SR
    a = amp * (1 + 0.10 * wave * deep)
    x = a * np.sin(ph) + bright * (0.30 * a ** 1.4 * np.sin(2 * ph + 0.4) + 0.13 * a ** 1.8 * np.sin(3 * ph + 1.1) + 0.04 * a ** 2 * np.sin(4 * ph))
    air = band(rng.normal(0, 1, n), 1100, 5200) * (0.35 + 0.65 * (0.5 + 0.5 * np.sin(ph)))
    return x + air * amp * breath


@lru_cache(maxsize=None)
def tanpura_string(f, sec=5.5):
    """The drone string: its overtones light up one after another, from high to low."""
    t = tt(sec)
    x = np.zeros(len(t))
    at = np.log(15 * np.exp(-t * 0.75) + 2.2)
    for n in range(1, 34):
        if f * n > 6000:
            break
        light = 0.22 + np.exp(-((np.log(n) - at) ** 2) / 0.22)
        x += light / n ** 0.55 * np.exp(-t * (0.42 + 0.012 * n)) * np.sin(2 * np.pi * f * n * t + n * n * 0.37)
    return tail(x * 0.36 * np.minimum(1, t / 0.02), 0.8)


# ------------------------------------------------------------- one piece of music

class Piece:
    def __init__(self, name, sec, ring=True, seed=1):
        self.name, self.ring, self.sec = name, ring, sec
        self.n = int(round(sec * SR))
        self.dry = np.zeros((self.n, 2))
        self.wet = np.zeros((self.n, 2))
        self.rng = np.random.default_rng(seed)

    def put(self, x, at, gain=1.0, pan=0.0, room=0.3):
        """pan -1 left to 1 right; room: how much of it goes into the echo."""
        a = (pan + 1) * np.pi / 4
        lr = np.outer(x * gain, (np.cos(a) * 1.414, np.sin(a) * 1.414))
        i = int(round(at * SR))
        if self.ring:
            i %= self.n
            while len(lr):
                m = min(len(lr), self.n - i)
                self.dry[i:i + m] += lr[:m]
                self.wet[i:i + m] += lr[:m] * room
                lr, i = lr[m:], 0
        elif i < self.n:
            i = max(0, i)
            m = min(len(lr), self.n - i)
            self.dry[i:i + m] += lr[:m]
            self.wet[i:i + m] += lr[:m] * room

    def human(self, w=0.006):
        return self.rng.normal(0, w)

    def tanpura(self, gain=0.10, every=1.15, room=0.35, stop=None):
        """Pa, Sa, Sa, low Sa, over and over, spread left to right."""
        end = self.sec if stop is None else stop
        turns = max(1, round(end / (every * 4)))
        gap = end / (turns * 4)
        for k in range(turns * 4):
            s = k % 4
            f = (hz(3, -2), hz(0, -1), hz(0, -1) * 1.0009, hz(0, -2))[s]
            self.put(tanpura_string(f), k * gap, gain * (1, 0.9, 0.9, 1.15)[s], (-0.5, -0.15, 0.2, 0.5)[s], room)

    def pad(self, chords, each, gain=0.05, room=0.5, octave=0):
        """A soft reed box: chords that swell and melt into the next one."""
        for k, c in enumerate(chords):
            long = each * 1.55
            t = tt(long)
            e = np.sin(np.pi * np.clip(t / long, 0, 1)) ** 1.3
            for i, d in enumerate(c):
                f = hz(d, octave)
                for side in (-1, 1):
                    ff = f * (1 + side * 0.0011)
                    x = sum(np.sin(2 * np.pi * ff * h * t + self.rng.uniform(0, 6.28)) * g for h, g in ((1, 1), (2, .34), (3, .16), (4, .06)))
                    self.put(x * e, k * each - each * 0.28, 0.5 * gain * (0.9 if i == 0 else 0.6), side * 0.5, room)

    def flute(self, steps, beat, gain=0.30, octave=0, pan=0.0, room=0.45, breath=0.05, at=0.0, bright=1.0):
        """A rest after a note lets it sound on; two in a row are a breath."""
        line, k = [], 0
        while k < len(steps):
            if steps[k] is None:
                k += 1
                continue
            held = 1
            while k + held < len(steps) and steps[k + held] is None and held < 3:
                held += 1
            loud = 0.80 + (0.12 if k % 8 == 0 else 0.0) + 0.04 * min(steps[k], 5) / 5
            last = k + held >= len(steps) or held > 1
            line.append((hz(steps[k], octave), 0.15 + k * beat, held * beat * (0.90 if last else 1.0), loud))
            k += held
        if line:
            x = bansuri(self.rng, line, len(steps) * beat + 0.6, breath, bright)
            self.put(x, at - 0.15, gain, pan, room)

    def strike(self, voice, steps, beat, gain=0.3, octave=0, pan=0.0, room=0.35, at=0.0, swing=0.0, wide=0.25, **kw):
        for k, d in enumerate(steps):
            if d is None:
                continue
            v = np.clip(0.62 + (0.16 if k % 4 == 0 else 0.0) + (0.08 if k % 8 == 0 else 0.0) + self.rng.normal(0, 0.05), 0.35, 0.95)
            late = swing * beat if k % 2 else 0.0
            self.put(voice(self.rng, hz(d, octave), vel=v, **kw), at + k * beat + late + self.human(), gain, pan + wide * np.sin(d * 1.3), room)

    def drums(self, pattern, steps, beat, gain=0.3, room=0.18, swing=0.0, at=0.0):
        """pattern: one letter a step. G big drum, n and t small drum, . rest, * both."""
        for k in range(steps):
            p = pattern[k % len(pattern)]
            late = (swing * beat if k % 2 else 0.0) + self.human(0.004)
            v = 0.62 + (0.14 if k % 8 == 0 else 0.0) + self.rng.normal(0, 0.05)
            if p in 'G*':
                self.put(tabla(self.rng, 'ge', v), at + k * beat + late, gain, -0.18, room)
            if p in 'n*':
                self.put(tabla(self.rng, 'na', v), at + k * beat + late, gain * 0.8, 0.2, room)
            if p == 't':
                self.put(tabla(self.rng, 'tin', v * 0.8), at + k * beat + late, gain * 0.7, 0.2, room)

    def save(self, loud, room_sec=2.2, room_gain=1.0, quality=2):
        """One stone room for all; then every piece is set to its own loudness."""
        t = tt(room_sec * 1.15)
        r = np.random.default_rng(77)
        ir = (r.normal(0, 1, (len(t), 2)) + 0.6 * r.normal(0, 1, (len(t), 1))) * np.exp(-6.9 * t / room_sec)[:, None]
        soft = sosfilt(butter(1, 2600, 'low', fs=SR, output='sos'), ir, axis=0)
        late = np.clip(t / 0.7, 0, 1)[:, None]
        ir = ir * (1 - late) * 0.5 + soft * (0.5 + late)
        ir = sosfilt(butter(2, 190, 'high', fs=SR, output='sos'), ir, axis=0)
        ir *= np.clip((t - 0.012) / 0.03, 0, 1)[:, None]
        ir /= np.sqrt((ir ** 2).sum(0))
        n = self.n if self.ring else self.n + len(ir)
        k = np.zeros((n, 2))
        for a in range(0, len(ir), n):
            k[:len(ir[a:a + n])] += ir[a:a + n]
        w = np.fft.irfft(np.fft.rfft(self.wet, n, axis=0) * np.fft.rfft(k, axis=0), n, axis=0)[:self.n]
        x = self.dry + w * room_gain
        # Rumble out, a little of the very top off: soft on small speakers.
        F = np.fft.rfftfreq(self.n, 1 / SR)
        g = 1 / np.sqrt(1 + (38 / np.maximum(F, 1)) ** 4) / np.sqrt(1 + (F / 12500) ** 4)
        g *= 1 + 0.75 * F ** 2 / (F ** 2 + 1900.0 ** 2)
        x = np.fft.irfft(np.fft.rfft(x, axis=0) * g[:, None], self.n, axis=0)
        if not self.ring:
            m = int(1.5 * SR)
            x[-m:] *= (np.cos(np.linspace(0, np.pi, m)) * 0.5 + 0.5)[:, None]
        x /= np.abs(x).max()
        with tempfile.TemporaryDirectory() as tmp:
            w = os.path.join(tmp, 'a.wav')
            gain = 0.5
            for _turn in range(3):
                y = x * gain
                y = np.where(np.abs(y) > 0.6, np.sign(y) * (0.6 + 0.25 * np.tanh((np.abs(y) - 0.6) / 0.25)), y)
                wavfile.write(w, SR, (y * 32767).astype('<i2'))
                e = subprocess.run([FFMPEG, '-hide_banner', '-nostats', '-i', w, '-af', 'ebur128', '-f', 'null', '-'], capture_output=True, text=True).stderr
                now = float(re.findall(r'I:\s+(-?[\d.]+)', e)[-1])
                gain *= 10 ** ((loud - now) / 20)
            os.makedirs(OUT, exist_ok=True)
            subprocess.run([FFMPEG, '-y', '-loglevel', 'error', '-i', w, '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', str(quality), os.path.join(OUT, 'music_%s.ogg' % self.name)], check=True)
        return self.name


# ------------------------------------------------------------- the twelve

def arps(p, beat, gain, chords=CHORDS, order=(0, 1, 2, 3, 2, 1, 2, 3), each=8, octave=0, every=1, room=0.5):
    """Quiet broken chords under the tune."""
    for k, c in enumerate(chords):
        for i in range(0, each, every):
            d = c[order[i % len(order)]]
            p.put(santoor(p.rng, hz(d, octave), 2.4, 0.42, 1.2, 1.4), (k * each + i) * beat + p.human(), gain, 0.55 * np.sin(k * 8 + i * 1.9), room)


def title():                    # warm, welcoming, slow
    b = 0.60
    p = Piece('title', 64 * b, seed=11)
    p.tanpura(0.075)
    p.pad(CHORDS, 8 * b, 0.050)
    arps(p, b, 0.10, every=2, order=(0, 0, 1, 1, 2, 2, 3, 3))
    p.flute(A + B, b, 0.30, room=0.55)
    p.strike(santoor, [_, _, _, _, 4, _, 5, _] * 8, b, 0.10, octave=1, pan=0.4, room=0.8)
    for k in (0, 32):
        p.put(bell(p.rng, hz(0, 1), 5), k * b, 0.09, -0.35, 0.8)
    return p.save(-19.5, 2.6)


def hall():                     # calm and safe: drone and soft bells
    b = 0.80
    tune = [0, _, _, 2, _, _, 4, _, 3, _, _, 2, _, _, 1, _, 2, _, _, 4, _, _, 5, _, 4, _, 3, _, 2, _, _, _,
            _, _, _, _, 0, _, 1, _, 2, _, _, _, 1, _, 0, _]
    p = Piece('hall', 48 * b, seed=12)
    p.tanpura(0.115)
    p.pad([HOME, SIX, FIVE, HOME, SIX, HOME], 8 * b, 0.055)
    p.strike(bell, tune[:32], b, 0.15, room=0.8, wide=0.4)
    p.strike(santoor, [_] * 32 + tune[32:], b, 0.15, room=0.7)
    p.flute([_] * 32 + [_, _, 2, _, 3, _, 4, _, _, 3, 2, _, 0, _, _, _], b, 0.14, octave=-1, pan=0.3, room=0.9)
    return p.save(-21.5, 3.0)


def north():                    # curious, a little misty
    b = 0.55
    p = Piece('arm_north', 64 * b, seed=13)
    p.tanpura(0.080)
    p.pad(CHORDS, 8 * b, 0.045, 0.8)
    p.flute(A + B, b, 0.27, room=0.95, breath=0.10)
    drops = [_, _, _, 7, _, _, 5, _, _, _, 8, _, _, 7, _, _] * 4
    p.strike(santoor, drops, b, 0.09, room=1.1, wide=0.7)
    p.strike(santoor, drops, b, 0.045, room=1.2, wide=-0.7, at=b * 0.75)
    return p.save(-20.5, 3.2)


def east():                     # playful, slightly wobbly
    b = 0.42
    p = Piece('arm_east', 64 * b, seed=14)
    p.tanpura(0.045)
    p.pad(CHORDS, 8 * b, 0.030)
    p.strike(bowl, A + B, b, 0.30, room=0.35, swing=0.22, wide=0.35)
    p.strike(low_string, sum([[c[0], _, _, _, c[0] + 5, _, _, _] for c in CHORDS], []), b, 0.20, room=0.2, wide=0.0)
    p.strike(santoor, sum([[_, _, c[2], _, _, _, c[3], _] for c in CHORDS], []), b, 0.10, room=0.4, swing=0.22, pan=0.35)
    p.drums('G..nt.n.', 64, b, 0.26, swing=0.22)
    return p.save(-20.0, 1.6)


def south():                    # steady, heavy footed
    b = 0.58
    p = Piece('arm_south', 64 * b, seed=15)
    p.tanpura(0.075)
    p.pad(CHORDS, 8 * b, 0.045, octave=-1)
    p.strike(low_string, A + B, b, 0.30, octave=-1, room=0.35)
    p.strike(santoor, sum([[_, _, _, _, c[2], _, c[3], _] for c in CHORDS], []), b, 0.10, room=0.5, pan=0.4)
    p.drums('G...G.t.', 64, b, 0.36)
    for k in range(4, 64, 8):
        p.put(tick(p.rng, 0.25), k * b, 0.10, 0.5, 0.5)
    return p.save(-20.0, 2.0)


def west():                     # light, changing shape
    b = 0.45
    tune = A + B
    p = Piece('arm_west', 64 * b, seed=16)
    p.tanpura(0.050)
    p.pad(CHORDS, 8 * b, 0.040)
    for k in range(0, 64, 16):      # the tune goes from the flute to the strings and back
        p.flute(tune[k:k + 8], b, 0.25, octave=1, pan=-0.3, room=0.6, at=k * b, bright=0.6)
        p.strike(santoor, tune[k + 8:k + 16], b, 0.24, octave=1, pan=0.3, room=0.5, at=(k + 8) * b)
        p.strike(bowl, tune[k + 8:k + 16], b, 0.08, octave=0, pan=-0.2, room=0.5, at=(k + 8) * b)
    arps(p, b, 0.085)
    p.drums('..n...t.', 64, b, 0.13)
    return p.save(-20.5, 2.0)


def quiz():                     # quiet thinking music, no beat
    p = Piece('quiz', 36.0, seed=17)
    p.tanpura(0.085, 1.5)
    p.pad([HOME, TWO, SIX, FIVE, SIX, HOME], 6.0, 0.060, 0.8)
    at = 0.4
    for d, long in ((0, 2.3), (2, 1.6), (3, 3.1), (4, 2.0), (2, 1.5), (1, 3.4), (2, 1.8), (4, 1.6), (5, 3.3), (4, 2.1), (3, 1.7), (2, 2.8), (1, 1.6), (2, 1.9), (0, 4.0)):
        p.put(bell(p.rng, hz(d), 5, 0.55), at, 0.13, 0.4 * np.sin(d * 2.1), 0.9)
        at += long
    return p.save(-23.0, 3.0)


def puzzle():                   # light and patient, soft tabla
    b = 0.50
    p = Piece('puzzle', 64 * b, seed=18)
    p.tanpura(0.055)
    p.pad(CHORDS, 8 * b, 0.040)
    p.strike(santoor, A + B, b, 0.27, room=0.35)
    p.strike(low_string, sum([[c[0], _, _, _, _, _, _, _] for c in CHORDS], []), b, 0.18, room=0.25, wide=0.0)
    p.drums('G...n.t.', 64, b, 0.18)
    p.flute([_] * 32 + [_, _, _, _, 5, _, 4, _, _, _, _, _, 3, _, 4, _, _, _, _, _, _, _, 5, _, 4, _, _, _, 2, _, _, _], b, 0.12, pan=-0.35, room=0.9)
    return p.save(-21.5, 1.9)


def combat():                   # lively and bouncy, never tense
    b = 0.25
    r1 = [0, 2, 4, 2, 3, 1, 2, 0, 4, 3, 2, 1, 2, 3, 4, _]
    r2 = [5, 4, 3, 4, 5, 7, 5, 4, 3, 2, 3, 4, 2, 1, 0, _]
    r3 = [2, _, 2, 3, 4, _, 4, 5, 4, 3, 2, 3, 1, _, 2, _]
    p = Piece('combat', 128 * b, seed=19)
    p.tanpura(0.035)
    ch = [HOME, SIX, FIVE, HOME, TWO, FIVE, SIX, HOME]
    p.pad(ch, 16 * b, 0.030)
    p.strike(santoor, r1 + r2 + r1 + r3 + [_] * 32 + r1 + r2, b, 0.27, room=0.25, sec=1.6)
    p.flute([2, _, 4, _, 5, _, 4, 3, 2, _, 3, _, 4, _, _, _, 5, _, 7, _, 5, 4, 3, _, 4, _, 2, 1, 0, _, _, _], b, 0.36, at=64 * b, room=0.4)
    p.strike(santoor, sum([[c[1], c[2], c[3], c[2]] * 4 for c in ch[4:6]], []), b, 0.13, at=64 * b, room=0.3, pan=0.35, sec=1.2)
    p.strike(low_string, sum([[c[0], _, _, c[0], _, _, c[0] + 5, _] * 2 for c in ch], []), b, 0.23, room=0.12, wide=0.0, sec=1.2)
    p.drums('G.ntn.G.', 128, b, 0.30)
    for k in range(4, 128, 8):
        p.put(tick(p.rng, 0.3), k * b, 0.09, 0.5, 0.3)
    return p.save(-19.0, 1.3)


def kevalgyan():                # the bright layer: rolls in no beat, so it fits every track
    p = Piece('kevalgyan', 27.0, seed=20)
    at = 0.3
    for run in ([5, 7, 8, 9, 10], [10, 9, 7, 5], [7, 8, 10, 12], [9, 10, 12, 14], [12, 10, 9, 7, 5], [5, 7, 9, 10, 12]):
        for i, d in enumerate(run):
            for turn in range(3):       # each note is struck a few times, softer and softer
                p.put(santoor(p.rng, hz(d), 2.2, 0.55 - 0.13 * turn, 1.3), at + i * 0.21 + turn * 0.085 + p.human(), 0.12, 0.7 * np.sin(d * 1.7), 1.0)
        p.put(bell(p.rng, hz(run[-1] % 5 + 5, 0), 4, 0.4), at + 1.6, 0.05, -0.4, 1.0)
        at += 4.5
    return p.save(-26.0, 3.0)


def ending():
    """Rising, peaceful, then still. Its turns fall where the ending's own do
    (modes/ending_view.gd): the Gunas merge at 10.8 s, the cube shines at 13.2, the soul
    is free at 15.4 and rises at 18.0, and rests at Siddhashila at 24.6."""
    p = Piece('ending', 38.0, ring=False, seed=21)
    p.tanpura(0.085, stop=33.0)
    p.pad([HOME, SIX, FIVE, HOME, SIX], 3.6, 0.055, 0.8)
    p.flute([0, _, 1, 2, _, _, 1, 0, 2, _, 3, 4], 0.9, 0.22, room=0.8)
    for k in range(38):         # the strings gather as the Gunas merge and the cube shines
        u = k / 37
        d = [0, 2, 3, 5][k % 4] + 5 * int(u * 1.99)
        p.put(santoor(p.rng, hz(d), 2.4, 0.35 + 0.30 * u, 1.2), 10.8 + 4.4 * u ** 0.92, 0.07 + 0.09 * u, 0.6 * np.sin(k * 1.3), 0.7)
    for i, d in enumerate((0, 3, 5, 7, 10)):    # the soul is free
        p.put(bell(p.rng, hz(d), 6, 0.55), 15.4 + i * 0.09, 0.13, 0.5 * np.sin(i * 2.2), 0.9)
    p.pad([HOME], 5.0, 0.0)
    for at, c, long in ((15.4, HOME, 3.4), (18.0, SIX, 3.2), (20.6, TWO, 3.0), (22.8, FIVE, 2.6)):
        t = tt(long * 1.6)
        for d in c:
            x = sum(np.sin(2 * np.pi * hz(d) * h * t) * g for h, g in ((1, 1), (2, .34), (3, .14)))
            p.put(x * np.sin(np.pi * t / t[-1]) ** 1.2, at - 0.3, 0.050, 0.4 * np.sin(d), 0.7)
    p.flute([0, 1, 2, 3, 4, 5, 7, 8, 9], 0.733, 0.25, at=18.0, room=0.8)        # up the scale
    for k in range(18):
        p.put(santoor(p.rng, hz([0, 2, 3, 5, 7, 8][k % 6] + 5 * (k // 9)), 2.2, 0.45), 18.0 + k * 0.36, 0.10, 0.6 * np.sin(k), 0.7)
    p.flute([10, _, _], 1.7, 0.21, at=24.6, room=1.0, bright=0.5)               # home, and still
    t = tt(13.0)
    for d in HOME + [5]:
        x = sum(np.sin(2 * np.pi * hz(d) * h * t) * g for h, g in ((1, 1), (2, .3), (3, .1)))
        p.put(x * np.clip(t / 1.2, 0, 1) * np.exp(-t * 0.22), 24.4, 0.055, 0.4 * np.sin(d), 0.8)
    for i, (at, d) in enumerate(((24.6, 5), (27.2, 8), (29.6, 7), (32.2, 5))):
        p.put(bell(p.rng, hz(d), 6, 0.5), at, 0.13 - 0.018 * i, (-0.3, 0.35, -0.2, 0.0)[i], 1.0)
    return p.save(-19.5, 3.4)


def result():                   # short and happy
    b = 0.32
    tune = [0, 2, 4, 5, 4, 2, 4, 5, 7, _, 5, _, 4, _, _, _, 2, 3, 4, 3, 2, 1, 2, 3, 4, _, 3, 2, 0, _, _, _]
    ans = [5, _, 4, 3, 4, _, 2, _, 3, _, 2, 1, 2, _, 0, _, 0, 2, 4, 5, 7, 5, 4, 2, 3, 4, 2, 1, 0, _, _, _]
    ch = [HOME, SIX, FIVE, HOME, SIX, TWO, FIVE, HOME]
    p = Piece('result', 64 * b, seed=22)
    p.tanpura(0.040)
    p.pad(ch, 8 * b, 0.038)
    p.strike(santoor, tune + ans, b, 0.27, room=0.35)
    p.flute([_] * 32 + ans, b, 0.26, pan=-0.25, room=0.5)
    p.strike(low_string, sum([[c[0], _, _, _, c[0] + 5, _, _, _] for c in ch], []), b, 0.19, room=0.2, wide=0.0)
    p.drums('G..nG.n.', 64, b, 0.22)
    p.put(bell(p.rng, hz(5), 4), 0, 0.10, 0.3, 0.8)
    return p.save(-20.0, 1.8)


ALL = [title, hall, north, east, south, west, quiz, puzzle, combat, kevalgyan, ending, result]


def make_music(names=()):
    todo = [f for f in ALL if not names or f.__name__ in names]
    with ProcessPoolExecutor(max_workers=max(2, min(10, (os.cpu_count() or 4) - 2))) as ex:
        for f in [ex.submit(f) for f in todo]:
            print('music', f.result())


if __name__ == '__main__':
    make_music(sys.argv[1:])
