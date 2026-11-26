"""Joins the recorded pieces into the full start-to-end gameplay video (2026-11-23).

Version 2 (2026-11-25): run4 (sky cube, quiz and puzzle fixes), side-view fights, one
puzzle way per visit, and the owner-chosen look C as a colour grade on the 3D pieces.

Pieces: title page video, start screens frames, goal screen frames, the full dungeon run
frames (close camera) with the puzzle and fight clips cut in at its marks, the Hall of
Fame frames, and the "coming back later" frames.
"""
import json, os, subprocess
import numpy as np
from PIL import Image, ImageDraw, ImageFont

FF = r'D:/Software/ffmpeg/bin/ffmpeg.exe'
P = r'D:/Jain_game_workspace/Karma Dungeon/prototypes'
S = r'C:/Users/rahi1/AppData/Local/Temp/claude/b65f6513233f542e/a4d0fdfe-2f3c-45f8-9516-fb8d075b3cad/scratchpad/final'
W = S + '/stitch'; os.makedirs(W, exist_ok=True)
B = ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', 46)
H = ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', 26)
T = ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf', 23)
ENC = ['-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '20', '-r', '20']
# look C from look_options_dull_fix.jpg: brightness 1.22, contrast 1.12, colour 1.4
LOOK_C = "lutrgb=r='clip(val*1.22,0,255)':g='clip(val*1.22,0,255)':b='clip(val*1.22,0,255)',eq=contrast=1.12:brightness=0.04:saturation=1.4"
# the puzzle clips were already recorded brighter; full look C washes them out, so a light lift only
PUZZLE_LOOK = "lutrgb=r='clip(val*1.08,0,255)':g='clip(val*1.08,0,255)':b='clip(val*1.08,0,255)',eq=contrast=1.06:saturation=1.15"


def card(name, kicker, title, lines, secs=4):
    im = Image.new('RGB', (960, 540), (16, 18, 34)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((18, 18, 942, 522), 18, outline=(201, 154, 60), width=3)
    d.text((60, 52), kicker, font=H, fill=(233, 196, 106)); d.text((60, 90), title, font=B, fill=(251, 236, 203))
    y = 180
    for ln in lines:
        d.text((64, y), ln, font=T, fill=(215, 220, 245)); y += 36
    p = f'{W}/{name}.png'; im.save(p); out = f'{W}/{name}.mp4'
    subprocess.run([FF, '-y', '-loglevel', 'error', '-loop', '1', '-framerate', '20', '-t', str(secs), '-i', p] + ENC + [out], check=True)
    return out


def frames(name, pattern, a, b, look=None):
    """frames a..b inclusive of a numbered JPEG series"""
    lst = f'{W}/{name}.txt'
    with open(lst, 'w') as f:
        for k in range(a, b + 1):
            x = pattern % k; assert os.path.exists(x), x
            f.write("file '%s'\nduration 0.05\n" % x)
    out = f'{W}/{name}.mp4'
    subprocess.run([FF, '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', lst, '-vf', 'fps=20' + (',' + look if look else '')] + ENC + [out], check=True)
    return out


def graded(clip, look):
    if not look: return clip
    out = f'{W}/g_' + os.path.basename(clip)
    subprocess.run([FF, '-y', '-loglevel', 'error', '-i', clip, '-vf', 'fps=20,scale=960:540,' + look, '-an'] + ENC + [out], check=True)
    return out


def dark(path):
    return np.asarray(Image.open(path).convert('L').resize((96, 54))).mean()


RUN = S + '/run/run4/frames/run_%05d.jpg'
marks = json.load(open(P + '/final_gameplay/run_marks.json'))
nrun = len([x for x in os.listdir(S + '/run/run4/frames') if x.startswith('run_') and x.endswith('.jpg')])
for m in marks:   # every cut must be black in this take too
    for k in (m['frame'], m['frame'] + 9, m['frame'] + 10, m['last_black_frame']):
        assert dark(RUN % k) < 3, (m['name'], k, dark(RUN % k))

seq = []
seq.append(card('c0', 'Karma Dungeon', 'The full game, start to end', [
    'One child, Mira, plays a whole kid mode run:', 'title page, start screens, the dungeon, every quiz, puzzle',
    'and fight, Kevalgyan, Moksha, the score and the Hall of Fame.', '', 'No sound yet. About 26 minutes.'], 6))
seq.append(P + '/start_screens/title_page_swastika_sample_v10.mp4')
seq.append(frames('s1', S + '/start1b/start_%04d.jpg', 0, 1800))
seq.append(frames('goal', S + '/start2b/start_%04d.jpg', 68, 466))
prev = 0
for m in marks:
    cut = m['frame'] + 9
    seq.append(frames('run_%05d' % prev, RUN, prev, cut, LOOK_C))
    kind, *tag = m['name'].split(':')
    if kind == 'puzzle':
        clip = P + '/puzzle_samples/videos/final/puzzle_room%s%s.mp4' % (tag[0], '_way' + tag[1] if len(tag) > 1 else '')
    else:
        clip = P + '/move_samples/videos/final_fights/%s.mp4' % tag[0]
    assert os.path.exists(clip), clip
    seq.append(graded(clip, PUZZLE_LOOK if kind == 'puzzle' else LOOK_C)); prev = cut + 1
seq.append(frames('run_%05d' % prev, RUN, prev, nrun - 1, LOOK_C))
seq.append(frames('fame', S + '/start2b/start_%04d.jpg', 1264, 1539))
seq.append(card('c1', 'Afterwards', 'Coming back another day', ['A child with a saved run picks their own card', 'and carries on from where they stopped.']))
seq.append(frames('later', S + '/start1b/start_%04d.jpg', 1866, 2592))

lst = W + '/all.txt'
with open(lst, 'w') as f:
    for x in seq:
        f.write("file '%s'\n" % x.replace('\\', '/'))
out = P + '/karma_dungeon_full_gameplay_v2.mp4'
subprocess.run([FF, '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', lst, '-vf', 'fps=20,scale=960:540',
                '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '22', '-preset', 'medium', '-an', out], check=True)
print('done', os.path.getsize(out) // 1024 // 1024, 'MB')
json.dump(seq, open(W + '/sequence.json', 'w'), indent=1)
