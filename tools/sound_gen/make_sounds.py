"""Makes every music and sound file of Karma Dungeon from simple waves.

TECHNICAL_DESIGN.md 5.2: made by our own code, ahead of time; no downloaded or
recorded sounds, no account. File names exactly as in docs/SOUND_DRAFT.md sections 2,
3, 4 (karma tunes) and 5, plus puzzle_lane_green.ogg (DEC-102). No speech
(DEC-075). Gentle for young children: soft attacks, nothing harsh (SOUND_DRAFT 1).

The made-up instruments only hint at bansuri, santoor, tabla, tanpura and temple
bells; they will not sound like the real ones (DEC-037 accepts computer-made sound).

Needs numpy and ffmpeg (D:/Software/ffmpeg/bin/ffmpeg.exe, or FFMPEG in the
environment). Run: python tools/sound_gen/make_sounds.py
"""
import os, subprocess, sys, tempfile, wave
import numpy as np

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, 'game', 'assets', 'audio')
FFMPEG = os.environ.get('FFMPEG', r'D:\Software\ffmpeg\bin\ffmpeg.exe')
rng = np.random.default_rng(20261205)

# Bhupali, a gentle five-note scale (Sa Re Ga Pa Dha), around D.
SA = 293.66
SCALE = [0, 2, 4, 7, 9]


class Snd(np.ndarray):
    """A sound: adding two sounds of different lengths pads the shorter with silence."""
    def __add__(self, other):
        if isinstance(other, np.ndarray) and other.ndim == 1 and len(other) != len(self):
            n = max(len(self), len(other))
            a = np.zeros(n); a[:len(self)] = self
            b = np.zeros(n); b[:len(other)] = other
            return (a + b).view(Snd)
        return np.ndarray.__add__(self, other)
    __radd__ = __add__


def snd(x):
    return np.asarray(x, dtype=float).view(Snd)


def note(deg, octave=0):
    """Frequency of a scale degree (0 = Sa), any whole number, with octaves."""
    o, d = divmod(deg, 5)
    return SA * 2 ** ((SCALE[d] + 12 * (o + octave)) / 12)


def t_of(sec):
    return np.arange(int(sec * SR)) / SR


def env(n, a=0.01, r=0.2, sustain=1.0):
    e = np.ones(n) * sustain
    na, nr = max(1, int(a * SR)), max(1, int(r * SR))
    na = min(na, n)
    e[:na] = np.linspace(0, sustain, na)
    if nr < n:
        e[-nr:] *= np.linspace(1, 0, nr)
    return e


def pluck(freq, sec, bright=0.5):
    """Santoor-like plucked string (Karplus-Strong)."""
    n = int(sec * SR)
    p = max(2, int(SR / freq))
    buf = rng.uniform(-1, 1, p) * 0.5
    out = np.zeros(n)
    decay = 0.996
    for i in range(n):
        out[i] = buf[i % p]
        buf[i % p] = decay * (bright * buf[i % p] + (1 - bright) * 0.5 * (buf[i % p] + buf[(i + 1) % p]))
    return snd(out * env(n, 0.002, 0.05))


def flute(freq, sec, vib=5.0):
    """Breathy bansuri-like tone: sine with soft vibrato and a little breath."""
    t = t_of(sec)
    f = freq * (1 + 0.006 * np.sin(2 * np.pi * vib * t) * np.clip(t / 0.3, 0, 1))
    ph = 2 * np.pi * np.cumsum(f) / SR
    s = np.sin(ph) + 0.18 * np.sin(2 * ph) + 0.05 * np.sin(3 * ph)
    breath = rng.normal(0, 1, len(t))
    breath = np.convolve(breath, np.ones(30) / 30, mode='same') * 0.12
    return snd((s + breath) * env(len(t), 0.06, min(0.25, sec / 3)))


def bell(freq, sec):
    """Small temple bell: inharmonic partials, each fading."""
    t = t_of(sec)
    s = np.zeros(len(t))
    for ratio, amp, dec in [(1, 1, 1.2), (2.76, 0.5, 2.2), (5.4, 0.25, 3.5), (8.93, 0.12, 5)]:
        s += amp * np.sin(2 * np.pi * freq * ratio * t) * np.exp(-dec * t)
    return snd(s * env(len(t), 0.003, 0.05))


def drum(freq, sec=0.35, bend=0.6):
    """Soft tabla-like hand drum: a pitched thump that bends down."""
    t = t_of(sec)
    f = freq * (1 + bend * np.exp(-25 * t))
    ph = 2 * np.pi * np.cumsum(f) / SR
    s = np.sin(ph) * np.exp(-9 * t)
    click = rng.normal(0, 1, len(t)) * np.exp(-120 * t) * 0.15
    return snd((s + click) * env(len(t), 0.002, 0.05))


def drone(freq, sec):
    """Tanpura-like drone: a few slowly beating harmonics."""
    t = t_of(sec)
    s = np.zeros(len(t))
    for h, amp in [(1, 1), (2, 0.6), (3, 0.35), (4, 0.2), (1.5, 0.35)]:
        s += amp * np.sin(2 * np.pi * freq * h * t + 0.3 * np.sin(2 * np.pi * 0.13 * h * t))
    return snd(s * 0.25)


def noise(sec, smooth=40):
    n = rng.normal(0, 1, int(sec * SR))
    return snd(np.convolve(n, np.ones(smooth) / smooth, mode='same'))


def mix_at(track, part, at):
    i = int(at * SR)
    j = min(len(track), i + len(part))
    if j > i:
        track[i:j] += part[:j - i]
    return snd(track)


def normal(x, peak=0.8):
    m = np.max(np.abs(x)) or 1
    return x / m * peak


def save(path, x, peak=0.8):
    x = normal(x, peak)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        w = os.path.join(tmp, 'a.wav')
        with wave.open(w, 'wb') as f:
            f.setnchannels(1)
            f.setsampwidth(2)
            f.setframerate(SR)
            f.writeframes((np.clip(x, -1, 1) * 32767).astype('<i2').tobytes())
        subprocess.run([FFMPEG, '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '3', path], check=True)


# ---------------------------------------------------------------- music

def melody(degrees, beat, voice, octave=0, hold=0.9):
    """degrees: scale steps (None = rest). Returns the line."""
    sec = len(degrees) * beat
    track = np.zeros(int(sec * SR) + SR)
    for k, d in enumerate(degrees):
        if d is None:
            continue
        track = mix_at(track, voice(note(d, octave), beat * hold), k * beat)
    return snd(track[:int(sec * SR)])


def loopable(x, fade=0.05):
    """Ends match the start so the loop has no click."""
    n = int(fade * SR)
    x[:n] *= np.linspace(0, 1, n)
    x[-n:] *= np.linspace(1, 0, n)
    return x


TUNE = [0, 2, 3, 4, 3, 2, 1, 0, 2, 1, 0, -1, 0, None, 1, 2, 3, None, 4, 3, 2, 1, 2, None, 0, 1, 2, 3, 2, 1, 0, None]


def music_track(name, lead, beat=0.5, with_drum=False, drone_on=True, bells=False, octave=0, tune=TUNE):
    sec = len(tune) * beat
    x = np.zeros(int(sec * SR))
    if drone_on:
        x += drone(SA / 2, sec) * 0.5
    x += melody(tune, beat, lead, octave) * 0.9
    if with_drum:
        for k in range(len(tune)):
            if k % 4 == 0:
                x = mix_at(x, drum(SA / 2) * 0.7, k * beat)
            elif k % 2 == 0:
                x = mix_at(x, drum(SA * 0.75, 0.2, 0.3) * 0.35, k * beat)
    if bells:
        for k in range(0, len(tune), 8):
            x = mix_at(x, bell(note(4, 1), 2.0) * 0.25, k * beat)
    save(os.path.join(OUT, 'music', name), loopable(x[:int(sec * SR)]), 0.6)


def make_music():
    music_track('music_title.ogg', flute, beat=0.6, bells=True)
    music_track('music_hall.ogg', lambda f, s: bell(f, s * 2) * 0.6, beat=0.8, bells=True,
                tune=[0, None, 2, None, 4, None, 3, None, 2, None, 0, None, 1, None, 2, None])
    # The four arm tracks: one tune, four lead sounds (SOUND_DRAFT 2, note).
    music_track('music_arm_north.ogg', flute, beat=0.55)
    music_track('music_arm_east.ogg', lambda f, s: pluck(f, s * 1.5, 0.4), beat=0.45)
    music_track('music_arm_south.ogg', lambda f, s: pluck(f / 2, s * 1.5, 0.6), beat=0.6, with_drum=True)
    music_track('music_arm_west.ogg', lambda f, s: flute(f * 2, s, 7), beat=0.45)
    music_track('music_quiz.ogg', lambda f, s: bell(f, s * 3) * 0.5, beat=1.0, drone_on=True,
                tune=[0, None, 2, None, 1, None, 3, None, 2, None, 4, None, 3, None, 0, None])
    music_track('music_puzzle.ogg', lambda f, s: pluck(f, s * 1.2, 0.5), beat=0.5, with_drum=True)
    music_track('music_combat.ogg', lambda f, s: pluck(f, s, 0.45), beat=0.3, with_drum=True,
                tune=[0, 2, 4, 2, 3, 1, 2, 0, 4, 3, 2, 1, 2, 3, 4, None] * 2)
    # The Kevalgyan layer: bright santoor-like shimmer, the same length as the arm tune.
    lay = np.zeros(int(len(TUNE) * 0.55 * SR))
    for k in range(0, len(TUNE) * 2):
        lay = mix_at(lay, pluck(note([4, 5, 7, 9][k % 4], 1), 0.6, 0.3) * 0.5, k * 0.275)
    save(os.path.join(OUT, 'music', 'music_kevalgyan.ogg'), loopable(lay), 0.45)
    end = np.zeros(int(24 * SR))
    end += drone(SA / 2, 24) * 0.4 * np.linspace(1, 0.3, int(24 * SR))
    end = mix_at(end, melody([0, 1, 2, 3, 4, 5, 6, 7, 9, None, 7, None, 9], 1.2, flute), 0)
    for k in range(6):
        end = mix_at(end, bell(note(5 + k, 0), 3.0) * 0.3, 12 + k * 1.6)
    save(os.path.join(OUT, 'music', 'music_ending.ogg'), end, 0.6)
    music_track('music_result.ogg', lambda f, s: pluck(f, s, 0.5), beat=0.35, bells=True,
                tune=[0, 2, 4, 5, 4, 2, 4, 5, 7, None, 5, None])


# ---------------------------------------------------------------- sounds

def chirp(f0, f1, sec, voice='sine'):
    t = t_of(sec)
    f = np.geomspace(f0, f1, len(t))
    ph = 2 * np.pi * np.cumsum(f) / SR
    s = np.sin(ph) if voice == 'sine' else np.sign(np.sin(ph)) * 0.3 + np.sin(ph) * 0.7
    return snd(s * env(len(t), 0.01, sec * 0.4))


def chord(degs, sec, voice=bell, octave=0, gap=0.0):
    x = np.zeros(int((sec + gap * len(degs)) * SR) + 10)
    for k, d in enumerate(degs):
        x = mix_at(x, voice(note(d, octave), sec), k * gap)
    return snd(x)


def sfx(name, x, peak=0.7):
    save(os.path.join(OUT, 'sfx', name), x, peak)


def make_sfx():
    # Menus and screens
    sfx('ui_move.ogg', pluck(note(4, 1), 0.12, 0.3), 0.35)
    sfx('ui_confirm.ogg', chord([0, 2], 0.3, pluck, 1, 0.06), 0.5)
    sfx('ui_back.ogg', chord([2, 0], 0.3, pluck, 1, 0.06), 0.45)
    sfx('ui_type.ogg', drum(900, 0.06, 0.1), 0.3)
    sfx('ui_error.ogg', chirp(400, 300, 0.25), 0.35)
    sfx('ui_countdown.ogg', bell(note(3, 1), 0.3), 0.4)
    # Walking
    sfx('step_stone.ogg', drum(180, 0.12, 0.2) + noise(0.12, 8) * np.exp(-40 * t_of(0.12)) * 0.4, 0.3)
    sfx('step_wood.ogg', drum(260, 0.15, 0.3) * 1.0, 0.35)
    sfx('step_run.ogg', drum(200, 0.08, 0.2), 0.3)
    sfx('door_pass.ogg', noise(0.5, 60) * env(int(0.5 * SR), 0.2, 0.25), 0.3)
    sfx('prompt_show.ogg', bell(note(4, 1), 0.5), 0.3)
    sfx('view_change.ogg', noise(0.6, 80) * env(int(0.6 * SR), 0.25, 0.3) + chirp(300, 600, 0.6) * 0.3, 0.3)
    sfx('save_done.ogg', chord([2, 4], 0.4, bell, 1, 0.08), 0.25)
    # Rope bridges
    sfx('bridge_creak.ogg', chirp(140, 120, 0.5, 'square') * 0.5 + noise(0.5, 5) * 0.1, 0.35)
    sfx('bridge_wind_warn.ogg', noise(0.5, 120) * env(int(0.5 * SR), 0.4, 0.1), 0.25)
    sfx('bridge_wind.ogg', noise(0.8, 90) * env(int(0.8 * SR), 0.1, 0.5), 0.35)
    sfx('bridge_flip.ogg', chirp(500, 250, 0.4) + chirp(700, 350, 0.4) * 0.5, 0.45)
    sfx('bridge_fall.ogg', chirp(900, 200, 0.8), 0.4)
    sfx('bridge_respawn.ogg', chirp(300, 900, 0.25) + pluck(note(2, 1), 0.3) * 0.5, 0.45)
    sfx('bridge_bonus.ogg', chord([0, 2, 4], 0.6, bell, 1, 0.08), 0.45)
    # Quiz
    sfx('quiz_open.ogg', chord([0, 4], 0.6, bell, 0, 0.12), 0.35)
    sfx('quiz_right.ogg', chord([0, 2, 4, 5], 0.5, pluck, 1, 0.07), 0.5)
    sfx('quiz_neutral.ogg', pluck(note(2, 0), 0.4), 0.4)
    sfx('quiz_wrong.ogg', chirp(330, 220, 0.35) * 0.6 + drum(160, 0.3) * 0.4, 0.4)
    sfx('move_won.ogg', chord([0, 2, 4, 7], 0.6, bell, 1, 0.09), 0.45)
    sfx('move_lost.ogg', chord([4, 2, 0], 0.35, pluck, 0, 0.1), 0.4)
    # Puzzles
    sfx('puzzle_bump.ogg', drum(220, 0.2, 0.4), 0.45)
    sfx('puzzle_block.ogg', drum(140, 0.18, 0.2), 0.4)
    sfx('puzzle_hint.ogg', chord([4, 5], 0.5, bell, 1, 0.1), 0.3)
    sfx('puzzle_reset.ogg', chirp(500, 300, 0.3) + pluck(note(0, 0), 0.4) * 0.4, 0.4)
    sfx('puzzle_solved.ogg', chord([0, 2, 4, 5, 7], 0.7, bell, 1, 0.08), 0.5)
    sfx('puzzle_lever.ogg', drum(300, 0.2, 0.1) + pluck(note(3, 0), 0.4) * 0.5, 0.45)
    sfx('puzzle_sweet_roll.ogg', noise(0.5, 20) * env(int(0.5 * SR), 0.1, 0.2) * 0.6, 0.25)
    sfx('puzzle_button.ogg', pluck(note(4, 1), 0.3) + drum(400, 0.1, 0.1) * 0.3, 0.45)
    sfx('puzzle_gate.ogg', drum(120, 0.45, 0.3), 0.45)
    sfx('puzzle_pad_fill.ogg', chirp(300, 600, 1.5) * 0.5 + flute(note(0, 1), 1.5) * 0.4, 0.3)
    sfx('puzzle_lane_green.ogg', bell(note(4, 1), 0.8) * 0.8, 0.3)
    # Fights: one sound for each of the 14 moves
    sfx('move_push.ogg', noise(0.35, 30) * env(int(0.35 * SR), 0.15, 0.1) * 0.5 + drum(200, 0.2) * 0.6, 0.5)
    sfx('move_dash.ogg', chirp(300, 1200, 0.18) * 0.5 + drum(260, 0.15) * 0.6, 0.5)
    sfx('move_stomp.ogg', chirp(200, 600, 0.3) * 0.4 + mix_at(np.zeros(int(0.8 * SR)), drum(100, 0.5, 1.2), 0.3), 0.55)
    sfx('move_cover.ogg', noise(0.6, 100) * env(int(0.6 * SR), 0.05, 0.4) + pluck(note(1, 0), 0.4) * 0.3, 0.4)
    sfx('move_sticky.ogg', chirp(150, 400, 0.4) * 0.5 + drum(300, 0.25, 1.5) * 0.4, 0.45)
    sfx('move_hot_and_cold.ogg', np.concatenate([noise(0.5, 6) * env(int(0.5 * SR), 0.05, 0.1) * 0.5, chord([5, 7], 0.5, bell, 1, 0.05)]), 0.45)
    sfx('move_big_press.ogg', chirp(120, 60, 0.7) * 0.7 + drum(80, 0.6, 0.5) * 0.4, 0.55)
    sfx('move_jelly.ogg', chirp(200, 400, 0.5) * np.sin(2 * np.pi * 9 * t_of(0.5)) * 0.8, 0.45)
    sfx('move_hop_away.ogg', chirp(300, 900, 0.3), 0.4)
    sfx('move_heal.ogg', chord([0, 2, 4], 0.9, flute, 1, 0.12), 0.4)
    sfx('move_rock.ogg', drum(90, 0.4, 0.1) + noise(0.4, 4) * np.exp(-10 * t_of(0.4)) * 0.2, 0.5)
    sfx('move_anchor.ogg', bell(110, 1.0) * 0.8 + drum(70, 0.5, 0.2) * 0.4, 0.5)
    sfx('move_fog.ogg', noise(1.0, 150) * env(int(1.0 * SR), 0.3, 0.5), 0.35)
    sfx('move_shape_shift.ogg', chirp(250, 700, 0.25) + chirp(700, 250, 0.25)[::-1] * 0.5, 0.4)
    sfx('fight_start.ogg', chord([0, 4, 7], 0.6, pluck, 0, 0.1) + drum(150, 0.4) * 0.5, 0.5)
    sfx('fight_pick.ogg', pluck(note(2, 1), 0.2), 0.35)
    sfx('fight_reveal.ogg', chord([0, 4], 0.4, bell, 1, 0.05), 0.4)
    sfx('fight_hit.ogg', drum(240, 0.25, 0.5) + noise(0.25, 10) * np.exp(-20 * t_of(0.25)) * 0.3, 0.45)
    sfx('fight_blocked.ogg', bell(note(2, 1), 0.4) * 0.6 + drum(500, 0.1, 0.1) * 0.3, 0.4)
    sfx('fight_guna_glow.ogg', chord([4, 5, 7], 0.6, bell, 1, 0.05), 0.35)
    sfx('fight_energy_low.ogg', pluck(note(0, 0), 0.25) * 0.6, 0.3)
    sfx('fight_win.ogg', chord([0, 2, 4, 7, 9], 0.8, pluck, 1, 0.1), 0.5)
    sfx('fight_lose.ogg', chord([4, 2, 1, 0], 0.5, flute, 0, 0.18), 0.35)
    sfx('fight_tie.ogg', chord([2, 2], 0.4, pluck, 0, 0.2), 0.4)
    sfx('karma_pop.ogg', noise(0.7, 25) * env(int(0.7 * SR), 0.01, 0.6) * 0.5 + chirp(600, 1200, 0.4) * 0.3, 0.4)
    sfx('guna_freed.ogg', chord([4, 5, 7, 9], 0.9, bell, 1, 0.1), 0.45)
    sfx('lamp_light.ogg', chord([0, 4], 1.0, bell, 1, 0.15), 0.4)
    for k in range(8):
        # A short cheeky sound for each karma: a little two-note "boing" of its own.
        a, b = [(0, 3), (1, 4), (4, 0), (2, 5), (0, -1), (3, 1), (5, 2), (-1, 2)][k]
        sfx('karma_voice_%d.ogg' % (k + 1), chirp(note(a, 0), note(b, 0), 0.2) + chirp(note(b, 0), note(a, 0), 0.2)[::-1] * 0.6, 0.4)
        # Each karma's short tune (karma_tune_N, SOUND_DRAFT 4).
        motifs = [[0, 2, 1, 0], [2, 1, 2, 4], [4, 3, 2, 3], [0, 4, 2, 0], [1, 0, 1, 3], [3, 2, 0, 1], [2, 4, 5, 4], [0, 1, 3, 2]]
        sfx('karma_tune_%d.ogg' % (k + 1), melody(motifs[k] + [None], 0.32, lambda f, s: pluck(f, s * 2, 0.45)) + drone(SA / 2, 1.6) * 0.2, 0.45)
        # The same tune when the karma's lamp lights: slower and brighter (REQ-SND-09,
        # DEC-102): a slower beat, an octave up, on bells. File name Claude's (DEC-116).
        sfx('karma_tune_%d_lit.ogg' % (k + 1), melody(motifs[k] + [None, None], 0.5, lambda f, s: bell(f, s * 2.5), 1) + drone(SA, 3.0) * 0.12, 0.45)
    # Score, Kevalgyan and the ending
    sfx('points.ogg', chord([4, 7], 0.25, bell, 1, 0.05), 0.35)
    sfx('kevalgyan.ogg', chord([0, 2, 4, 5, 7, 9, 10], 1.2, bell, 1, 0.1), 0.5)
    sfx('ending_merge.ogg', chirp(200, 800, 1.6) * 0.4 + chord([0, 4], 1.6, flute, 1, 0.3) * 0.4, 0.4)
    sfx('ending_shine.ogg', chord([5, 7, 9, 10], 1.5, bell, 1, 0.05), 0.45)
    sfx('ending_shell.ogg', np.concatenate([np.zeros(10)] + [bell(note(10 + k, 0) * 1.5, 0.3) * 0.4 for k in range(5)]), 0.4)
    sfx('ending_rise.ogg', chirp(300, 1200, 2.5) * 0.3 + flute(note(5, 0), 2.5) * 0.4, 0.4)
    sfx('ending_moksha.ogg', bell(note(0, 0), 5.0), 0.5)
    sfx('result_best.ogg', chord([0, 2, 4, 7, 9, 10], 0.7, pluck, 1, 0.08), 0.5)
    # The six of SOUND_DRAFT 5 (DEC-102)
    sfx('move_new_show.ogg', chord([0, 4, 7], 0.6, bell, 1, 0.06), 0.4)
    sfx('prefight_open.ogg', chord([0, 2], 0.4, pluck, 0, 0.08), 0.4)
    sfx('ui_hold.ogg', chirp(200, 800, 20.0) * 0.25, 0.25)
    sfx('map_open.ogg', noise(0.35, 30) * env(int(0.35 * SR), 0.05, 0.2) * 0.6, 0.3)
    sfx('goal_step.ogg', bell(note(2, 1), 0.6), 0.35)
    sfx('fame_entry.ogg', chord([0, 4, 7, 9], 0.6, bell, 1, 0.08), 0.45)


if __name__ == '__main__':
    if not os.path.exists(FFMPEG):
        sys.exit('ffmpeg not found: ' + FFMPEG)
    make_music()
    make_sfx()
    n = sum(len(fs) for _, _, fs in os.walk(OUT))
    print('%d files written under %s' % (n, OUT))
