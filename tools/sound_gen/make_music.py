"""Makes Karma Dungeon's music from code, a second, richer version (owner, 2026-12-23:
"Computer made", answering "better computer-made music, real instruments, or both").

Still made by our own code, ahead of time: no downloaded or recorded sounds, so the
files carry no one else's licence (TECHNICAL_DESIGN.md 5.2; DEC-037). What is new
against tools/sound_gen/make_sounds.py (Claude's proposal, not approved; the owner
listens to samples first, TECHNICAL_DESIGN.md 5.2):

- Fuller made-up instruments: a bansuri that glides between notes, a hammered santoor
  with two strings a hair apart, a tanpura that is plucked in its cycle and shimmers,
  temple bells. They still only hint at the real ones.
- Longer pieces (Sound plan: 60 to 120 seconds) so a child does not hear the same few
  seconds again and again.
- Room sound mixed into the file, in stereo, because bus effects do not work on the
  web (TECHNICAL_DESIGN.md 5.1). Loops are made in a circle: whatever rings past the
  end comes back in at the start, so there is no gap or click.
- One shared key and scale: Raag Bhupali (Sa Re Ga Pa Dha) with Sa on D, as today.
  The Kevalgyan layer uses only Sa, Re, Pa and Dha and has no beat, so it fits on top
  of every dungeon track (SOUND_DRAFT 2: "Layer added to every track after
  Kevalgyan").

The tunes are Claude's own, written as notes in this file. No tune was taken from any
song or bhajan.

Needs numpy and ffmpeg (FFMPEG in the environment, else D:/Software/ffmpeg/bin/ffmpeg.exe,
else ffmpeg on the PATH).
Run:  python tools/sound_gen/make_music.py --samples OUT_DIR   (the sample set only)
"""
import argparse, os, shutil, subprocess, sys, tempfile, wave
import numpy as np

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, 'game', 'assets', 'audio')
rng = np.random.default_rng(20261223)

SA = 293.66                     # Sa on D, as in make_sounds.py
BHUPALI = [0, 2, 4, 7, 9]       # Sa Re Ga Pa Dha
SWARA = {'S': 0, 'R': 1, 'G': 2, 'P': 3, 'D': 4}


def ffmpeg_path():
    p = os.environ.get('FFMPEG', r'D:\Software\ffmpeg\bin\ffmpeg.exe')
    return p if os.path.exists(p) else (shutil.which('ffmpeg') or p)


def freq(deg, octave=0, scale=BHUPALI):
    o, d = divmod(deg, len(scale))
    return SA * 2 ** ((scale[d] + 12 * (o + octave)) / 12)


def parse(text):
    """'S:1 R:1 G:2 -:1 D.:1 S\':2' -> [(degree or None, beats)]. '.' = octave down,
    "'" = octave up. Bar lines '|' are ignored."""
    out = []
    for tok in text.replace('|', ' ').split():
        name, beats = tok.split(':')
        beats = float(beats)
        if name == '-':
            out.append((None, beats))
            continue
        deg = SWARA[name[0]] + 5 * (name.count("'") - name.count('.'))
        out.append((deg, beats))
    return out


def secs(n):
    return np.arange(int(n * SR)) / SR


def smooth(x, k):
    return np.convolve(x, np.ones(k) / k, mode='same') if k > 1 else x


# ---------------------------------------------------------------- instruments

def santoor(f, ring=2.2, vel=1.0, bright=1.0):
    """Hammered santoor: two strings a hair apart, slightly stretched partials, each
    fading faster the higher it is, and a soft wooden hammer tap."""
    t = secs(ring)
    x = np.zeros(len(t))
    for k in range(1, 9):
        fk = f * k * (1 + 0.0004 * k * k)
        if fk > 12000:
            break
        amp = (1.0 / k ** 1.3) * (bright if k > 2 else 1.0)
        dec = 1.6 + 0.9 * k
        for det in (-1.6, 1.6):          # cents
            ph = rng.uniform(0, 2 * np.pi)
            x += amp * np.sin(2 * np.pi * fk * 2 ** (det / 1200) * t + ph) * np.exp(-dec * t)
    tap = smooth(rng.normal(0, 1, len(t)), 6) * np.exp(-t / 0.004) * 0.25
    x = (x + tap) * np.minimum(1, t / 0.002)
    x[-200:] *= np.linspace(1, 0, 200)
    return x * vel * 0.25


def bell(f, ring=3.0, vel=1.0):
    """Small temple bell: inharmonic partials, a slow beat between two of them."""
    t = secs(ring)
    x = np.zeros(len(t))
    for ratio, amp, dec in [(1, 1, 0.9), (1.003, 0.6, 0.9), (2.76, 0.45, 1.8),
                            (5.40, 0.22, 3.0), (8.93, 0.10, 4.5)]:
        x += amp * np.sin(2 * np.pi * f * ratio * t + rng.uniform(0, 6.28)) * np.exp(-dec * t)
    x *= np.minimum(1, t / 0.003)
    x[-200:] *= np.linspace(1, 0, 200)
    return x * vel * 0.22


def bansuri_phrase(notes, beat, octave=0, vel=1.0, glide=0.07):
    """One breath of bansuri: the notes are joined, gliding from one to the next
    (meend), with vibrato that grows on long notes and a little breath. A rest ends
    the breath; the next note starts a new one. Returns the line from time 0."""
    total = sum(b for _, b in notes) * beat
    n = int((total + 0.6) * SR)
    fr = np.zeros(n)
    amp = np.zeros(n)
    pos = 0
    prev_f = None
    for deg, beats in notes:
        m = int(beats * beat * SR)
        if deg is None:
            prev_f = None
            pos += m
            continue
        f = freq(deg, octave)
        seg = np.full(m, f)
        g = min(int(glide * SR), m // 3)
        if prev_f is not None and g > 0:
            seg[:g] = prev_f * (f / prev_f) ** (np.linspace(0, 1, g) ** 0.6)
        tt = np.arange(m) / SR
        depth = 0.005 * np.clip((tt - 0.25) / 0.4, 0, 1)
        seg *= 1 + depth * np.sin(2 * np.pi * 5.2 * tt)
        fr[pos:pos + m] = seg
        a = np.ones(m)
        if prev_f is None:                       # a fresh breath
            a *= np.minimum(1, tt / 0.07)
        a *= 0.92 + 0.08 * np.minimum(1, tt / 0.15)  # a soft tongue at each note
        amp[pos:pos + m] = a
        prev_f = f
        pos += m
    # rests and the very end let the tone die away rather than stop
    edge = amp > 0
    rel = int(0.14 * SR)
    for i in np.where(edge[:-1] & ~edge[1:])[0]:
        j = min(n, i + 1 + rel)
        amp[i + 1:j] = amp[i] * np.linspace(1, 0, j - i - 1)
        fr[i + 1:j] = fr[i]
    fr[fr == 0] = SA
    ph = 2 * np.pi * np.cumsum(fr) / SR
    tone = np.sin(ph) + 0.22 * np.sin(2 * ph) + 0.06 * np.sin(3 * ph) + 0.02 * np.sin(4 * ph)
    breath = smooth(rng.normal(0, 1, n), 12) - smooth(rng.normal(0, 1, n), 60)
    breath *= 0.10 * (0.6 + 0.4 * np.sin(ph * 2) ** 2)
    a = smooth(amp, int(0.01 * SR))
    return (tone + breath) * a * vel * 0.32


def tanpura(total, cycle=4.4, vel=1.0):
    """Tanpura: four strings plucked in turn (low Pa, Sa, Sa, low Sa), each ringing
    long, with the buzzing shimmer moving up through the harmonics. Made in a circle
    of length `total`, so it loops."""
    n = int(total * SR)
    x = np.zeros(n)
    ring = 5.5
    t = secs(ring)
    strings = [freq(3, -1), freq(0), freq(0), freq(0, -1)]
    k_pl = 0
    at = 0.0
    while at < total - 0.01:
        f = strings[k_pl % 4]
        p = np.zeros(len(t))
        for h in range(1, 18):
            if f * h > 9000:
                break
            sweep = 2 + 7 * (1 - np.exp(-t / 1.6))       # the shimmer climbs
            shimmer = 0.35 + 0.65 * np.exp(-((h - sweep) / 2.2) ** 2)
            p += (1 / h ** 0.75) * shimmer * np.sin(2 * np.pi * f * h * t + rng.uniform(0, 6.28))
        p *= np.exp(-t / 2.6) * np.minimum(1, t / 0.01)
        i = int(at * SR)
        idx = (np.arange(len(p)) + i) % n          # wraps round: a seamless loop
        np.add.at(x, idx, p)
        k_pl += 1
        at += cycle / 4
    return x * vel * 0.05


def room(n, seconds=2.2, seed=0):
    """A stereo room: a decaying noise echo, darker as it fades."""
    r = np.random.default_rng(seed)
    t = secs(seconds)
    out = []
    for ch in range(2):
        ir = r.normal(0, 1, len(t)) * np.exp(-6.9 * t / seconds)
        # darker over time: blend toward a smoothed copy
        dark = smooth(ir, 9)
        mix = np.clip(t / seconds * 1.5, 0, 1)
        ir = ir * (1 - mix) + dark * mix
        ir[:int(0.018 * SR)] = 0                     # first echo after 18 ms
        out.append(ir / np.sqrt(np.sum(ir ** 2)))
    return out


def reverb_loop(left, right, wet=0.25, seconds=2.2):
    """Adds room sound in a circle (the tail wraps to the start), for loops."""
    n = len(left)
    irs = room(n, seconds)
    res = []
    for sig, ir in zip((left, right), irs):
        h = np.zeros(n)
        h[:min(n, len(ir))] = ir[:n]
        w = np.real(np.fft.ifft(np.fft.fft(sig) * np.fft.fft(h)))
        res.append(sig * (1 - wet * 0.5) + w * wet)
    return res


def reverb_once(left, right, wet=0.25, seconds=2.2):
    """Room sound for a piece that plays once: the tail is added at the end."""
    irs = room(len(left), seconds)
    res = []
    for sig, ir in zip((left, right), irs):
        m = len(sig) + len(ir)
        size = 1 << (m - 1).bit_length()
        w = np.real(np.fft.ifft(np.fft.fft(sig, size) * np.fft.fft(ir, size)))[:m]
        s = np.zeros(m)
        s[:len(sig)] = sig
        res.append(s * (1 - wet * 0.5) + w * wet)
    return res


# ---------------------------------------------------------------- mixing

class Track:
    """A stereo track. `loop=True` folds anything past the end back to the start."""

    def __init__(self, seconds, loop=True):
        self.n = int(round(seconds * SR))
        self.loop = loop
        size = self.n if loop else self.n + 8 * SR
        self.L = np.zeros(size)
        self.R = np.zeros(size)

    def add(self, part, at, pan=0.0, gain=1.0):
        """pan -1 left .. +1 right (equal power)."""
        a = (pan + 1) * np.pi / 4
        gl, gr = np.cos(a) * gain, np.sin(a) * gain
        i = int(round(at * SR))
        if self.loop:
            idx = (np.arange(len(part)) + i) % self.n
            np.add.at(self.L, idx, part * gl)
            np.add.at(self.R, idx, part * gr)
        else:
            j = min(len(self.L), i + len(part))
            self.L[i:j] += part[:j - i] * gl
            self.R[i:j] += part[:j - i] * gr

    def melody(self, notes, beat, at, voice, octave=0, pan=0.0, gain=1.0, **kw):
        """A plucked or struck line: one `voice(freq)` per note."""
        t = at
        for deg, beats in notes:
            if deg is not None:
                self.add(voice(freq(deg, octave), **kw), t, pan, gain)
            t += beats * beat
        return t

    def finish(self, wet=0.25, room_s=2.2):
        if self.loop:
            L, R = reverb_loop(self.L, self.R, wet, room_s)
        else:
            end = np.max(np.nonzero(np.abs(self.L) + np.abs(self.R) > 1e-5)[0]) + 1
            L, R = reverb_once(self.L[:end], self.R[:end], wet, room_s)
            fade = int(0.5 * SR)
            L[-fade:] *= np.linspace(1, 0, fade)
            R[-fade:] *= np.linspace(1, 0, fade)
        return np.stack([L, R])


def loudness(x):
    """Root-mean-square level in dB of the louder half of the track (a simple stand-in
    for a loudness meter; enough to keep the pieces level with each other)."""
    blocks = x.mean(axis=0)[: len(x[0]) // 4410 * 4410].reshape(-1, 4410)
    r = np.sqrt((blocks ** 2).mean(axis=1))
    r = np.sort(r)[len(r) // 2:]
    return 20 * np.log10(np.sqrt((r ** 2).mean()) + 1e-12)


def level(x, target_db, peak=0.89):
    """Brings the piece to the target level, then keeps its peaks under `peak`."""
    g = 10 ** ((target_db - loudness(x)) / 20)
    x = x * g
    m = np.max(np.abs(x))
    if m > peak:
        x = x * (peak / m)
    return x


def write(path, x, quality=2):
    """x: (2, n) float. Writes .ogg (Vorbis) or .mp3 by the file's ending."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        w = os.path.join(tmp, 'a.wav')
        with wave.open(w, 'wb') as f:
            f.setnchannels(2)
            f.setsampwidth(2)
            f.setframerate(SR)
            pcm = (np.clip(x.T, -1, 1) * 32767).astype('<i2')
            f.writeframes(pcm.tobytes())
        if path.endswith('.mp3'):
            codec = ['-c:a', 'libmp3lame', '-q:a', '4']
        else:
            codec = ['-c:a', 'libvorbis', '-q:a', str(quality)]
        subprocess.run([ffmpeg_path(), '-y', '-loglevel', 'error', '-i', w] + codec + [path],
                       check=True)


# ---------------------------------------------------------------- the pieces

# Title (also the profile and mode screens): warm, welcoming, slow (Sound §2).
# About 72 beats a minute, 24 bars of 4 beats. Bansuri sings the theme, santoor
# answers higher, then both together. Claude's own tune in Raag Bhupali.
TITLE_A = parse("S:1 R:1 G:2 | R:1 G:1 P:2 | G:1 P:1 D:1 P:1 | G:3 -:1 |"
                "G:1 P:1 D:1 S':1 | D:1 P:1 G:2 | R:1 G:1 R:1 S:1 | D.:1 S:3")
TITLE_B = parse("P:1 D:1 S':2 | R':1 S':1 D:2 | P:1 D:1 S':1 R':1 | G':3 -:1 |"
                "R':1 S':1 D:1 P:1 | G:1 P:1 D:2 | P:1 G:1 R:1 G:1 | S:4")
TITLE_HOLD = parse("-:4 | -:2 G:2 | P:4 | -:4 | -:4 | -:2 R:2 | G:4 | -:4")


def piece_title():
    beat = 60 / 72
    bar = 4 * beat
    tr = Track(24 * bar)
    tr.add(tanpura(tr.n / SR, cycle=2 * bar), 0, 0.0, 1.0)
    tr.add(bell(freq(0, 1), 4.0), 0.0, -0.3, 0.9)
    # bars 1-8: bansuri theme over soft santoor on the bar
    tr.add(bansuri_phrase(TITLE_A, beat), 0, 0.1)
    for b in range(8):
        tr.add(santoor(freq(0, -1), 2.5, 0.6), b * bar, -0.4)
        tr.add(santoor(freq(3, -1), 2.0, 0.4), b * bar + 2 * beat, -0.4)
    # bars 9-16: santoor sings the answer, bansuri holds long notes under it
    tr.melody(TITLE_B, beat, 8 * bar, santoor, pan=-0.25, gain=1.1)
    tr.add(bansuri_phrase(TITLE_HOLD, beat, vel=0.55), 8 * bar, 0.3)
    # bars 17-24: the theme again, santoor doubling an octave up, gently
    tr.add(bansuri_phrase(TITLE_A, beat), 16 * bar, 0.1)
    tr.melody(TITLE_A, beat, 16 * bar, santoor, octave=1, pan=-0.35, gain=0.45)
    for b in range(16, 24):
        tr.add(santoor(freq(0, -1), 2.5, 0.5), b * bar, -0.4)
    return level(tr.finish(0.28), -20)


def piece_hall():
    """Central Hall: calm and safe, tanpura drone with soft bells (Sound §2). No beat.
    96 seconds; bells now and then; two slow bansuri phrases."""
    tr = Track(96.0)
    tr.add(tanpura(96.0, cycle=4.8), 0, 0.0, 1.2)
    t = 1.5
    r = np.random.default_rng(7)
    choices = [freq(0, 1), freq(2, 1), freq(3, 1), freq(4, 1), freq(0, 2)]
    while t < 94:
        tr.add(bell(choices[r.integers(len(choices))], 4.0, 0.5), t, r.uniform(-0.6, 0.6))
        t += r.uniform(5.5, 9.5)
    slow = 1.1
    tr.add(bansuri_phrase(parse("S:3 R:1 G:4 | -:2 P:2 G:2 R:2 | S:6"), slow, vel=0.6), 20, 0.2)
    tr.add(bansuri_phrase(parse("G:2 P:2 D:4 | P:2 G:2 R:2 G:2 | S:6"), slow, vel=0.6), 60, 0.2)
    return level(tr.finish(0.35, 2.8), -24)


def piece_kevalgyan():
    """The Kevalgyan layer: bright, shimmering santoor (Sound §2), only Sa Re Pa Dha,
    high, no beat, so it sits over every dungeon track. 60 seconds."""
    tr = Track(60.0)
    r = np.random.default_rng(11)
    notes = [0, 1, 3, 4]        # Sa Re Pa Dha (degrees in Bhupali)
    t = 0.3
    while t < 59.5:
        run = r.integers(3, 7)
        up = r.random() < 0.6
        seq = sorted(r.choice(notes, run)) if up else sorted(r.choice(notes, run))[::-1]
        octv = 2 if r.random() < 0.7 else 1
        for k, d in enumerate(seq):
            tr.add(santoor(freq(int(d), octv), 1.8, 0.55, bright=1.3),
                   t + k * r.uniform(0.09, 0.14), r.uniform(-0.8, 0.8))
        t += r.uniform(1.6, 3.4)
    return level(tr.finish(0.45, 2.6), -30)


# Karma tune 1, Jnanavaraniya (North Arm; its lead is the bansuri). A few seconds,
# played when the cube enters its room (REQ-SND-09).
KARMA_1 = parse("G:0.5 R:0.5 S:0.5 R:0.5 G:1 P:1.5")


def piece_karma_1():
    beat = 0.42
    tr = Track(4.0, loop=False)
    tr.add(tanpura(2.0, cycle=2.0, vel=0.6)[: int(2.0 * SR)], 0, 0.0)
    tr.add(bansuri_phrase(KARMA_1, beat), 0.1, 0.1)
    return level(tr.finish(0.25), -21)


def piece_karma_1_lit():
    """The same tune when its lamp lights: slower and brighter (REQ-SND-09): a slower
    beat, an octave up, on bells and santoor."""
    beat = 0.62
    tr = Track(6.0, loop=False)
    tr.melody(KARMA_1, beat, 0.05, bell, octave=1, pan=-0.2, ring=3.0)
    tr.melody(KARMA_1, beat, 0.05, santoor, octave=1, pan=0.25, gain=0.6)
    return level(tr.finish(0.35, 2.6), -22)


SAMPLES = {
    'music_title': piece_title,
    'music_hall': piece_hall,
    'music_kevalgyan': piece_kevalgyan,
    'karma_tune_1': piece_karma_1,
    'karma_tune_1_lit': piece_karma_1_lit,
}


def make_samples(out_dir):
    made = {}
    for name, fn in SAMPLES.items():
        x = fn()
        made[name] = x
        write(os.path.join(out_dir, name + '.ogg'), x)
        write(os.path.join(out_dir, 'listen-mp3', name + '.mp3'), x)
    # Listening aid only, not a game file: the hall with the Kevalgyan layer on top,
    # as a run past Kevalgyan plays them (two times round the hall's loop).
    hall = np.tile(made['music_hall'], 2)
    lay = np.tile(made['music_kevalgyan'], int(np.ceil(hall.shape[1] / made['music_kevalgyan'].shape[1])))
    both = hall + lay[:, :hall.shape[1]]
    both = both * min(1.0, 0.89 / np.max(np.abs(both)))
    write(os.path.join(out_dir, 'listen-mp3', 'demo_hall_with_kevalgyan_layer.mp3'), both)
    return made


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--samples', metavar='OUT_DIR', help='make the sample set into OUT_DIR')
    a = ap.parse_args()
    if not os.path.exists(ffmpeg_path()):
        sys.exit('ffmpeg not found')
    if not a.samples:
        sys.exit('Only the sample set is made for now (TECHNICAL_DESIGN.md 5.2: samples '
                 'first). Run with --samples OUT_DIR.')
    for name, x in make_samples(a.samples).items():
        print('%-18s %5.1f s  level %5.1f dB  peak %.2f' % (
            name, x.shape[1] / SR, loudness(x), np.max(np.abs(x))))
