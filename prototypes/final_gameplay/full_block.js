// >>> FULL BLOCK (source: prototypes/final_gameplay/full_block.js, put in by patch_full.py; edit there)
// ---------- ?full: the whole run in the close camera and the rich look (for the final gameplay video) ----------
const FQ = new URLSearchParams(location.search);
const KID = '#6fb8ff';                            // the child's cube in the full run: Sky (owner, 2026-11-25; amber is no longer used for the child)
const BVIEW = FQ.get('bview') !== '0';            // bview=0: stay in the close camera on rope bridges (no bridge view)
let noDraw = false, guardOn = true, fullTitle = '', overK = 0, bridgeK = 0;
const MISTC = '#6a58c8', MISTO = 0.5;            // the colour and strength of the mist far below the bridges
// name: [group, energy shed, one line]. Wording follows COMBAT_DRAFT.md section 3 and the start screens.
const MOVES = {
  Push: ['Shedding', 2, 'Slides in and shoves. Sheds 2 energy.'],
  Dash: ['Shedding', 2, 'Quick zoom and bonk. Sheds 2 energy.'],
  Stomp: ['Shedding', 3, 'Hops high and lands with a boing. Sheds 3 energy.'],
  Cover: ['Shedding', 2, 'Throws a dim blanket over the karma. Sheds 2 energy.'],
  Sticky: ['Shedding', 2, 'Glues itself on and will not let go. Sheds 2 energy.'],
  'Hot and Cold': ['Shedding', 3, 'One touch, red hot then icy cold. Sheds 3 energy.'],
  'Big Press': ['Shedding', 3, 'Grows huge and leans down. Sheds 3 energy.'],
  Jelly: ['Shielding', 0, 'Goes wobbly and absorbs bumps.'],
  'Hop Away': ['Shielding', 0, 'Jumps clear.'],
  Heal: ['Shielding', 0, 'Rests and glows. Restores 3 energy.'],
  Rock: ['Shielding', 0, 'Turns to solid stone. Shoves and bonks cannot move it.'],
  Anchor: ['Shielding', 0, 'Turns to heavy rusty iron. Too heavy to move.'],
  Fog: ['Shielding', 0, 'Hides in a puff of mist.'],
  'Shape-Shift': ['Shielding', 0, 'Flattens or stretches out of the way.'],
};
// the four moves taken into each fight (BRIEF_SHARED.md), and sample combat seconds for each fight (they add up to 412 = 6:52)
const FIGHT4 = { F1: ['Push', 'Big Press', 'Jelly', 'Anchor'], F2: ['Push', 'Big Press', 'Jelly', 'Anchor'], F3a: ['Push', 'Big Press', 'Jelly', 'Rock'], F3b: ['Big Press', 'Push', 'Fog', 'Heal'],
  F4: ['Hot and Cold', 'Stomp', 'Fog', 'Heal'], F5: ['Hot and Cold', 'Cover', 'Rock', 'Hop Away'], F6: ['Stomp', 'Big Press', 'Anchor', 'Heal'], F7: ['Sticky', 'Hot and Cold', 'Shape-Shift', 'Jelly'], F8: ['Dash', 'Sticky', 'Shape-Shift', 'Rock'] };
const FTIME = { F1: 41, F2: 33, F3a: 39, F3b: 38, F4: 40, F5: 39, F6: 32, F7: 41, F8: 36 };   // the real combat clocks of the recorded fight clips (fight_log.json), 339 s in all
// kid mode questions from PUZZLE_QUIZ_DRAFT.md section 4. ch: right for the arm's first karma, right for its second, no effect, wrong. order: where each sits on screen.
const QUIZ = [
  { q: 'A cloud hides the sun. What does this show about karma?', ch: ['Karma hides what the soul knows.', 'Karma hides what the soul sees.', 'Clouds bring rain.', 'Karma destroys the soul\'s light forever.'], order: [0, 1, 2, 3], teach: 'Karma covers the qualities of the soul. It never destroys them.' },
  { q: 'A cube finds a plate of sweets. What does this show about karma?', ch: ['Karma makes the cube want the sweets so much that it forgets what is right.', 'Karma makes the cube feel happy now and sad later.', 'Sweets have sugar.', 'Sweets are the cube\'s true happiness.'], order: [2, 0, 3, 1], teach: 'Real happiness is the soul\'s own. It is not found in things.' },
  { q: 'A cube is on a train ride. It wants to run and play, but it has to stay in its seat. What does this show about karma?', ch: ['Karma stops the cube from doing what it wants to do.', 'Karma keeps the soul in one body for a set time.', 'Trains run on tracks.', 'Karma keeps the cube on the train forever.'], order: [1, 3, 0, 2], teach: 'No karma lasts forever. Every karma ends.' },
  { q: 'In a class, every cube looks different. Each cube also comes from a different family. What does this show about karma?', ch: ['Karma gives each body its shape, like a painter.', 'Karma gives each cube its family, high or low, like a potter making big and small pots.', 'A class has a teacher.', 'A big cube has a better soul.'], order: [3, 2, 1, 0], teach: 'All souls are equal. Only the karma differs.' },
];

// ---- the 2D parts, in the look of the start screens (several helpers are copied from start_screens/index.html) ----
const UI = (() => {
  let g = null;
  const F = (px, wt = 600) => `${wt} ${px}px "Segoe UI", Verdana, sans-serif`;
  const cl = (v) => Math.max(0, Math.min(1, v)), hit = (p, a, b) => cl((p - a) / (b - a));
  /*PORTED*/
  function button(text, x, y, w, h, focused, press = 0, font = F(22, 700)) {
    const k = focused ? 1 + 0.04 * press : 1, bw = w * k, bh = h * k, bx = x + (w - bw) / 2, by = y + (h - bh) / 2;
    rr(bx, by, bw, bh, 14, focused ? '#f3e3c0' : '#2a2f55', focused ? '#ffd23f' : '#4d477a', focused ? 5 : 2); txt(text, x + w / 2, y + h / 2 + 1, font, focused ? '#3a2408' : '#d7dcf5');
  }
  function wrap(s, font, maxW) { g.font = font; const out = []; let line = ''; for (const wd of s.split(' ')) { const t = line ? line + ' ' + wd : wd; if (g.measureText(t).width > maxW && line) { out.push(line); line = wd; } else line = t; } if (line) out.push(line); return out; }
  function pill(text, cx, y, font, fg, bg) { g.font = font; const tw = g.measureText(text).width, bh = parseInt(font.split(' ')[1]) + 18; g.fillStyle = bg; g.beginPath(); g.roundRect(cx - tw / 2 - 16, y, tw + 32, bh, bh / 2); g.fill(); g.fillStyle = fg; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(text, cx, y + bh / 2 + 1); g.textAlign = 'left'; }
  function dustFall(x, y, q, col = '#27468f') {   // a karma never winces: dark bits of its own colour fall off it like dust
    if (q <= 0 || q >= 1) return;
    for (let k = 0; k < 8; k++) { const dx = ((k * 37) % 23 - 11) * 1.7, s = 3 + (k % 3); g.globalAlpha = 1 - q; g.fillStyle = col; g.fillRect(x + dx + (k % 2 ? 5 : -5) * q, y - 6 + q * q * 44 + (k % 4) * 6 * q, s, s); }
    g.globalAlpha = 1;
  }
  // one small scene for each of the 14 moves: the child's cube on the left, a plain karma cube on the right. p runs 0 to 1.
  function scene(name, x, y, w, h, sz, p, col = KID) {
    if (name === 'Rock') return rockScene(x, y, w, h, sz, p, col);
    if (name === 'Sticky') { stickyScene(x, y, w, h, sz, p, col); dustFall(x + w - sz * 0.75, y + h - sz * 0.5, hit(p, 0.45, 0.85)); return; }
    const fy = y + h, cx = x + sz * 0.9, kx = x + w - sz * 0.75, gap = kx - cx - sz - 2, ky = fy - sz / 2, k = sz / 42;
    floorLine(x, w, fy);
    let ux = cx, uy = fy - sz * 0.42, kxx = kx, khop = 0, ksy = 1, calm = false, usx = 1, usy = 1;
    const knock = (a, b) => Math.sin(Math.PI * hit(p, a, b)) * 14 * k;
    const draw = () => { karma(kxx, ky + khop, sz, ksy); cube(ux, uy, sz, col, calm, usx, usy); };
    if (name === 'Push') { ux += Math.sin(Math.PI * hit(p, 0.12, 0.8)) * gap; kxx += knock(0.42, 0.85); draw(); dustFall(kxx, ky, hit(p, 0.45, 0.9)); }
    else if (name === 'Dash') {
      const f = hit(p, 0.3, 0.4), b = hit(p, 0.5, 0.9); ux += (f - b) * gap; kxx += knock(0.4, 0.8);
      if (f > 0 && f < 1) { g.strokeStyle = 'rgba(255,233,168,.8)'; g.lineWidth = 3; for (let q = 0; q < 3; q++) { g.beginPath(); g.moveTo(ux - 30 * k, uy - 10 * k + q * 10 * k); g.lineTo(ux - 58 * k, uy - 10 * k + q * 10 * k); g.stroke(); } }
      draw(); dustFall(kxx, ky, hit(p, 0.42, 0.85));
    } else if (name === 'Stomp') {
      const t = hit(p, 0.12, 0.55), b = hit(p, 0.72, 0.98); ux += (t - b) * (kx - cx); uy += -Math.sin(Math.PI * t) * sz * 1.05 - (t - b) * (sz * 0.72); ksy = 1 - 0.38 * Math.sin(Math.PI * hit(p, 0.53, 0.8)); if (t >= 1 && b <= 0) uy += (1 - ksy) * sz * 0.7;
      draw(); dustFall(kxx, ky, hit(p, 0.55, 0.92));
    } else if (name === 'Jelly') {
      const T = 2.8, a = hit(p, 0.22, 0.45), c = hit(p, 0.45, 0.53), r = hit(p, 0.53, 0.82), j = hit(p, 0.03, 0.18) - hit(p, 0.9, 0.99), touch = ux + sz + 2; let hop = 0;
      if (p < 0.45) kxx = kx - a * a * (kx - touch); else if (p < 0.53) kxx = touch - Math.sin(Math.PI * c) * 0.3 * sz; else { const e = 1 - (1 - r) * (1 - r); kxx = touch + e * (kx - touch); hop = -Math.sin(Math.PI * r) * 30 * k; }
      const t = Math.max(0, (p - 0.45) * T), on = p > 0.45 ? 1 : 0, t2 = Math.max(0, t - 0.08 * T);
      const dent = p < 0.53 ? Math.sin(Math.PI * c) * 0.38 : -0.14 * Math.exp(-3.5 * t2) * Math.sin(15 * t2);
      const shear = on * -0.34 * Math.exp(-1.7 * t) * Math.sin(10 * t) + j * 0.04 * Math.sin(now * 4.3), sq = on * 0.22 * Math.exp(-2.3 * t) * Math.sin(14 * t) + j * 0.05 * Math.sin(now * 5.5);
      jelly(ux, uy, sz, col, j, dent, shear, sq, on * 0.07 * Math.exp(-2 * t) + j * 0.015);
      karma(kxx, ky + hop, sz, 1 - 0.15 * Math.sin(Math.PI * c));
    } else if (name === 'Hop Away') {
      kxx -= Math.sin(Math.PI * hit(p, 0.12, 0.7)) * gap; const t = hit(p, 0.2, 0.78); uy -= Math.sin(Math.PI * t) * sz * 1.4; ux -= Math.sin(Math.PI * t) * sz * 0.5; draw();
    } else if (name === 'Heal') {
      calm = true; draw(); g.fillStyle = '#5fd6a0';
      for (let q = 0; q < 3; q++) { const e = (p * 2 + q / 3) % 1, px = ux - 22 * k + q * 22 * k, py = uy - 22 * k - e * 40 * k; g.globalAlpha = 1 - e; g.fillRect(px - 2 * k, py - 7 * k, 4 * k, 14 * k); g.fillRect(px - 7 * k, py - 2 * k, 14 * k, 4 * k); } g.globalAlpha = 1;
      const n = 2 + Math.min(3, Math.floor(p * 4.5)); for (let q = 0; q < 6; q++) rr(x + w / 2 - 63 * k + q * 21 * k, y + 2, 17 * k, 9 * k, 3, q < n ? '#5fd6a0' : '#2a2f55');
    } else if (name === 'Anchor') {                // the cube turns to rusty iron with rust spots and patches; the karma shoves and cannot move it
      const r = hit(p, 0.05, 0.2) - hit(p, 0.9, 0.99), a = hit(p, 0.22, 0.4), e = hit(p, 0.74, 0.92), touchK = cx + sz + 2, pushing = p > 0.4 && p < 0.74;
      kxx = p < 0.74 ? kx - a * a * (kx - touchK) : touchK + (1 - (1 - e) * (1 - e)) * (kx - touchK); if (pushing) kxx += Math.sin(now * 34) * 1.5 * k;
      uy += 2 * k * r; karma(kxx, ky, sz, 1); cube(ux, uy, sz, col);
      if (r > 0) { g.save(); g.globalAlpha = r; cube(ux, uy, sz, '#7c4a36', true);
        for (const [dx, dy, rx, ry, c] of [[-0.3, -0.24, 0.12, 0.08, '#c8742e'], [0.26, -0.27, 0.1, 0.07, '#5a2f1c'], [0.32, 0.2, 0.11, 0.1, '#c8742e'], [-0.33, 0.24, 0.1, 0.08, '#5a2f1c'], [0.02, 0.32, 0.09, 0.05, '#d98a3a'], [-0.04, -0.33, 0.08, 0.04, '#d98a3a'], [0.4, -0.04, 0.05, 0.07, '#5a2f1c']]) { g.fillStyle = c; g.globalAlpha = r * 0.8; g.beginPath(); g.ellipse(ux + dx * sz, uy + dy * sz, rx * sz, ry * sz, dx * 2, 0, 7); g.fill(); }
        g.restore();
        g.strokeStyle = `rgba(233,196,106,${0.8 * r})`; g.lineWidth = 2 * k; for (const s of [-1, 1]) { g.beginPath(); g.moveTo(ux + s * sz * 0.58, fy + 5 * k); g.lineTo(ux + s * sz * 0.74, fy + 11 * k); g.stroke(); } }
      if (pushing) { g.strokeStyle = 'rgba(215,220,245,.8)'; g.lineWidth = 2.5 * k; for (let q = 0; q < 3; q++) { const o = ((now * 50 + q * 9) % 16) * k; g.beginPath(); g.moveTo(kxx + sz * 0.62 + o, ky - sz * 0.25 + q * sz * 0.22); g.lineTo(kxx + sz * 0.8 + o, ky - sz * 0.25 + q * sz * 0.22); g.stroke(); } }
    } else if (name === 'Fog') {                   // the cube hides in a puff of mist; the karma rushes in and cannot find it
      const m = hit(p, 0.06, 0.24) - hit(p, 0.86, 0.99), a = hit(p, 0.32, 0.5), b = hit(p, 0.62, 0.84);
      kxx = kx - (a - b) * (kx - cx - sz * 0.25);
      g.save(); g.globalAlpha = 1 - 0.85 * m; cube(ux, uy, sz, col); g.restore(); karma(kxx, ky, sz, 1);
      for (let q = 0; q < 8; q++) { const an = q * 0.785 + now * 0.5, rx = sz * (0.62 + 0.12 * Math.sin(now * 1.3 + q)); g.fillStyle = `rgba(222,228,246,${0.5 * m})`; g.beginPath(); g.arc(cx + Math.cos(an) * rx * 0.9, uy + Math.sin(an) * rx * 0.55, sz * (0.34 + 0.05 * (q % 3)), 0, 7); g.fill(); }
      g.fillStyle = `rgba(222,228,246,${0.42 * m})`; g.beginPath(); g.ellipse(cx, uy, sz * 0.8, sz * 0.6, 0, 0, 7); g.fill();
      if (a >= 1 && b < 0.5) txt('?', kxx + sz * 0.1, ky - sz * 0.85, F(Math.round(sz * 0.55), 800), '#fbeccb');
    } else if (name === 'Cover') {                 // a dim blanket is thrown over the karma; it stumbles about and bumps the wall
      const t = hit(p, 0.14, 0.42), on = hit(p, 0.42, 0.5) - hit(p, 0.86, 0.98), lean = Math.sin(Math.PI * hit(p, 0.08, 0.3)), wx = x + w - 3;
      rr(wx - 4 * k, fy - sz * 1.5, 7 * k, sz * 1.5, 2, '#4d477a');
      const st = on > 0.9 ? hit(p, 0.5, 0.86) : 0, wob = st > 0 ? Math.sin(st * 9.5) * sz * 0.2 * (1 - st * 0.4) : 0; kxx += wob;
      ux += lean * sz * 0.15; draw();
      const cloth = (cxx, cyy, ww, hh, al) => { g.save(); g.globalAlpha = al; g.fillStyle = '#39405e'; g.strokeStyle = 'rgba(15,18,35,.7)'; g.lineWidth = 2; g.beginPath(); g.moveTo(cxx - ww / 2, cyy + hh / 2); g.lineTo(cxx - ww / 2, cyy - hh / 4); g.quadraticCurveTo(cxx - ww / 2, cyy - hh / 2, cxx - ww / 4, cyy - hh / 2); g.lineTo(cxx + ww / 4, cyy - hh / 2); g.quadraticCurveTo(cxx + ww / 2, cyy - hh / 2, cxx + ww / 2, cyy - hh / 4); g.lineTo(cxx + ww / 2, cyy + hh / 2);
        for (let q = 0; q < 4; q++) g.quadraticCurveTo(cxx + ww / 2 - (q + 0.5) * ww / 4, cyy + hh / 2 + (q % 2 ? -1 : 1) * hh * 0.12, cxx + ww / 2 - (q + 1) * ww / 4, cyy + hh / 2); g.closePath(); g.fill(); g.stroke();
        g.strokeStyle = 'rgba(160,170,210,.35)'; for (const s of [-0.22, 0.05, 0.28]) { g.beginPath(); g.moveTo(cxx + s * ww, cyy - hh * 0.4); g.lineTo(cxx + s * ww * 1.1, cyy + hh * 0.4); g.stroke(); } g.restore(); };
      if (t > 0 && t < 1) cloth(lerp(cx + sz * 0.3, kx, t), lerp(uy - sz * 0.5, ky - sz * 0.6, t) - Math.sin(Math.PI * t) * sz * 0.9, sz * (0.5 + 0.6 * t), sz * (0.3 + 0.4 * t), 1);
      if (on > 0) cloth(kxx, ky - sz * 0.12, sz * 1.16, sz * 0.86, on);
      if (wob > sz * 0.12) { g.save(); g.globalAlpha = 0.9; star(wx - 8 * k, ky - sz * 0.3, sz * 0.16, '#fff3c0'); g.restore(); }
      dustFall(kxx, ky + sz * 0.2, hit(p, 0.52, 0.9));
    } else if (name === 'Hot and Cold') {          // works by touch: flames rise, then the karma freezes and the ice cracks
      const a = hit(p, 0.1, 0.28), b = hit(p, 0.82, 0.96), hot = hit(p, 0.28, 0.34) - hit(p, 0.5, 0.56), cold = hit(p, 0.52, 0.58) - hit(p, 0.82, 0.9);
      ux += (a * a * (3 - 2 * a) - b) * gap; draw();
      if (hot > 0) { g.save(); g.globalAlpha = 0.5 * hot; rr(kxx - sz / 2, ky - sz / 2, sz, sz, sz * 0.18, '#ff5a1e'); g.globalAlpha = hot;
        for (let q = 0; q < 5; q++) { const e = (now * 1.6 + q * 0.21) % 1, fx = kxx - sz * 0.4 + q * sz * 0.2, fyy = ky - sz * 0.5 - e * sz * 0.5, fs = sz * 0.13 * (1 - e * 0.6); g.fillStyle = q % 2 ? '#ffd23f' : '#ff7a2a'; g.beginPath(); g.moveTo(fx, fyy - fs * 1.6); g.quadraticCurveTo(fx + fs, fyy, fx, fyy + fs); g.quadraticCurveTo(fx - fs, fyy, fx, fyy - fs * 1.6); g.fill(); } g.restore(); }
      if (cold > 0) { g.save(); g.globalAlpha = 0.6 * cold; rr(kxx - sz / 2 - 2, ky - sz / 2 - 2, sz + 4, sz + 4, sz * 0.18, '#9fdcff', '#e8f8ff', 3); g.globalAlpha = cold; g.strokeStyle = '#ffffff'; g.lineWidth = Math.max(1.5, sz / 30);
        const cr = hit(p, 0.66, 0.8); if (cr > 0) { g.beginPath(); g.moveTo(kxx - sz * 0.1, ky - sz * 0.5); g.lineTo(kxx + sz * 0.05, ky - sz * 0.2); g.lineTo(kxx - sz * 0.12, ky + sz * 0.05); g.lineTo(kxx + sz * 0.08, ky + sz * 0.1 + sz * 0.3 * cr); g.moveTo(kxx + sz * 0.05, ky - sz * 0.2); g.lineTo(kxx + sz * 0.32, ky - sz * 0.08); g.stroke(); } g.restore(); }
      dustFall(kxx, ky, hit(p, 0.36, 0.56)); dustFall(kxx, ky, hit(p, 0.7, 0.92));
    } else if (name === 'Big Press') {             // the cube grows huge and leans down on the karma
      const t = hit(p, 0.1, 0.38), b = hit(p, 0.82, 0.97), big = t * t * (3 - 2 * t) - b, press = Math.sin(Math.PI * hit(p, 0.42, 0.8)), s2 = sz * (1 + 0.75 * big);
      ksy = 1 - 0.4 * press; karma(kxx, ky, sz, ksy);
      g.save(); g.translate(cx + big * gap * 0.45, fy); g.rotate(0.42 * press); cube(0, -s2 * 0.42, s2, col); g.restore();
      dustFall(kxx, ky, hit(p, 0.5, 0.9));
    } else if (name === 'Shape-Shift') {           // the karma jumps at the cube; the cube goes flat and slips out of the way
      const t = hit(p, 0.18, 0.5), b = hit(p, 0.64, 0.9), f = hit(p, 0.22, 0.4) - hit(p, 0.8, 0.95);
      kxx = kx - (t - b) * (kx - cx); khop = -(Math.sin(Math.PI * t) + Math.sin(Math.PI * b)) * sz * 1.1;
      ux = cx + f * gap * 0.74; usx = 1 + 0.8 * f; usy = 1 - 0.7 * f; draw();
    } else draw();
  }
  // "New move!": the name, Shedding or Shielding, one line, and the cube doing the move once (the look of the start screens' new move screen)
  function moveCard(w, h, nm) {
    const t = now - nm.t0, pop = Math.min(1, t * 3), mv = MOVES[nm.name], p = cl((t - 0.35) / 2.5);
    g.fillStyle = 'rgba(8,10,22,.76)'; g.fillRect(0, 0, w, h); rr(w / 2 - 292, 14, 584, 474, 22, 'rgba(18,21,44,.97)', '#4d477a', 2);
    if (!nm.lost) for (let k = 0; k < 10; k++) { const an = k * 0.63 + now * 0.4, d = 250 + 20 * Math.sin(now * 2 + k); g.save(); g.globalAlpha = 0.5; star(w / 2 + Math.cos(an) * d, 250 + Math.sin(an) * d * 0.5, 7 + (k % 3) * 3); g.restore(); }
    g.save(); g.translate(w / 2, 54); g.scale(pop, pop); txt(nm.lost ? 'Move lost' : 'New move!', 0, 0, F(44, 800), nm.lost ? '#ff9c8f' : '#ffe9a8'); g.restore();
    rr(w / 2 - 250, 92, 500, 250, 18, '#171b3a', nm.lost ? '#ff7b6b' : '#ffd23f', 3);
    g.save(); g.beginPath(); g.rect(w / 2 - 247, 95, 494, 244); g.clip();
    if (nm.lost) { const k = cl((t - 0.5) / 1.4); g.globalAlpha = 1 - 0.72 * k; scene(nm.name, w / 2 - 220, 110, 440, 190, 84, 0); g.globalAlpha = 1;   // the move fades and is crossed out
      g.strokeStyle = '#ff7b6b'; g.lineWidth = 12; g.lineCap = 'round'; const a1 = cl(k * 2), a2 = cl(k * 2 - 1); g.beginPath(); g.moveTo(w / 2 - 70, 150); g.lineTo(w / 2 - 70 + 140 * a1, 150 + 130 * a1); if (a2 > 0) { g.moveTo(w / 2 + 70, 150); g.lineTo(w / 2 + 70 - 140 * a2, 150 + 130 * a2); } if (k > 0) g.stroke(); }
    else scene(nm.name, w / 2 - 220, 110, 440, 190, 84, p);
    g.restore();
    g.font = F(30, 800); const tw = g.measureText(nm.name).width, pw = 96, x0 = w / 2 - (tw + 14 + pw) / 2, shed = mv[0] === 'Shedding';
    txt(nm.name, x0, 368, F(30, 800), '#fbeccb', 'left'); rr(x0 + tw + 14, 353, pw, 30, 15, shed ? '#ff8f6b' : '#7fd0ff'); txt(mv[0], x0 + tw + 14 + pw / 2, 369, F(15, 800), '#10131f');
    txt(nm.lost ? nm.teach : mv[2], w / 2, 402, F(17), '#d7dcf5'); txt(nm.lost ? `Taken from your moves. Moves held: ${nm.held} of 14` : `Added to your moves. Moves held: ${nm.held} of 14`, w / 2, 426, F(14, 700), nm.lost ? '#ff9c8f' : '#b9a2ff');
    button('Carry on', w / 2 - 110, 441, 220, 40, true, nm.press);
  }
  // the quiz panel (the approved hand-off look): one question, four choices
  function quizPanel(w, h, q) {
    g.fillStyle = 'rgba(10,12,24,.62)'; g.fillRect(0, 0, w, h);
    const X = w / 2 - 400, Y = 40, W = 800, H = 428; rr(X, Y, W, H, 18, '#f3e3c0', '#6b3d16', 6);
    const ql = wrap(q.text, F(23, 700), W - 80); ql.forEach((l, i) => txt(l, w / 2, Y + 70 + (i - (ql.length - 1) / 2) * 30, F(23, 700), '#3a2408'));
    const cols = ['#ff6b8b', '#ffd23f', '#3ecfb2', '#8fa8ff'];
    q.ch.forEach((t, i) => { const bx = X + 24 + (i % 2) * 382, by = Y + 134 + Math.floor(i / 2) * 100, bw = 370, bh = 88, st = q.state[i], k = i === q.focus ? q.press * 3 : 0;
      rr(bx - k, by - k, bw + 2 * k, bh + 2 * k, 12, cols[i]);
      if (st === 'wrong' || st === 'done' || st === 'none') rr(bx, by, bw, bh, 12, 'rgba(243,227,192,.6)');
      if (i === q.focus) rr(bx - k, by - k, bw + 2 * k, bh + 2 * k, 12, null, '#10131f', 6);
      else if (st === 'right' || st === 'done') rr(bx, by, bw, bh, 12, null, '#1f6b3a', st === 'done' ? 3 : 5); else if (st === 'wrong') rr(bx, by, bw, bh, 12, null, '#a02020', 5); else if (st === 'none') rr(bx, by, bw, bh, 12, null, '#6b6b6b', 4);
      const ls = wrap(t, F(17, 700), bw - 70); ls.forEach((l, n) => txt(l, bx + bw / 2 - (st ? 12 : 0), by + bh / 2 + 1 + (n - (ls.length - 1) / 2) * 21, F(17, 700), '#10131f'));
      if (st && st !== 'none') { g.beginPath(); g.arc(bx + bw - 22, by + 22, 14, 0, 7); g.fillStyle = st === 'wrong' ? '#a02020' : '#1f6b3a'; g.fill(); txt(st === 'wrong' ? '✕' : '✓', bx + bw - 22, by + 23, F(17, 800), '#ffffff'); }
      if (st === 'done') { rr(bx + 12, by - 10, 136, 20, 10, '#1f6b3a'); txt('Done: ' + q.doneMove[i], bx + 80, by + 1, F(11, 800), '#ffffff'); } });
    if (q.result) { txt(q.result, w / 2, Y + H - 64, F(20, 800), q.bad ? '#a02020' : q.plain ? '#6b3d16' : '#1f6b3a'); if (q.sub) txt(q.sub, w / 2, Y + H - 34, F(16, 700), '#6b3d16'); }
    else txt('Arrows or mouse to choose.  Enter or click to answer.  Esc: leave', w / 2, Y + H - 48, F(18, 700), '#6b3d16');
  }
  // "Fight: choose 4 moves" (the look of the start screens' pre-fight screen), as a pop-up over the dungeon
  function prefight(w, h, pf) {
    g.fillStyle = 'rgba(8,10,22,.8)'; g.fillRect(0, 0, w, h);
    const gr = g.createLinearGradient(0, 14, 0, 476); gr.addColorStop(0, '#171b3a'); gr.addColorStop(1, '#0d1020'); rr(14, 12, 932, 466, 20, gr, '#4d477a', 2);
    txt('Fight: ' + pf.karma, w / 2, 44, F(32, 800), '#ffe9a8'); txt('Choose 4 moves. At least one must be a shedding move.', w / 2, 78, F(17), '#d7dcf5');
    const n = pf.inv.length, cols = n > 8 ? 5 : 4, cw = cols === 5 ? 116 : 140, ch = n > 8 ? 56 : 74, px = cols === 5 ? 123 : 152, py = n > 8 ? 64 : 86;
    pf.inv.forEach((nm, i) => { const m = MOVES[nm], x = 36 + (i % cols) * px, y = 100 + Math.floor(i / cols) * py, f = pf.focus === i, on = pf.tray.includes(nm), k = f ? pf.press * 3 : 0, col = m[0] === 'Shedding' ? '#ff8f6b' : '#7fd0ff';
      rr(x - k, y - k, cw + 2 * k, ch + 2 * k, 12, on ? '#f3e3c0' : '#23284c', f ? '#ffd23f' : on ? col : '#4d477a', f ? 5 : on ? 3 : 2);
      txt(nm, x + cw / 2, y + ch * 0.4, F(cols === 5 ? (nm.length > 9 ? 14 : 16) : 19, 800), on ? '#3a2408' : '#fbeccb'); txt(m[0] === 'Shedding' ? 'Shedding, sheds ' + m[1] : 'Shielding', x + cw / 2, y + ch * 0.74, F(cols === 5 ? 11 : 12, 700), on ? '#6b3d16' : col);
      if (pf.fresh.includes(nm)) txt('New', x + 17, y + 11, F(10, 800), on ? '#6b3d16' : '#ffd23f');
      if (on) { g.fillStyle = col; g.beginPath(); g.arc(x + cw - 14, y + 14, 9, 0, 7); g.fill(); txt('✓', x + cw - 14, y + 15, F(12, 800), '#10131f'); } });
    { const nm = pf.inv[pf.focus] || pf.look, X = 668, Y = 100, W = 256, H = 172; rr(X, Y, W, H, 14, '#171b3a', '#4d477a', 2);
      if (nm) { txt('Preview: ' + nm, X + W / 2, Y + 20, F(16, 800), '#ffe9a8'); g.save(); g.beginPath(); g.rect(X + 2, Y + 32, W - 4, H - 76); g.clip(); scene(nm, X + 14, Y + 40, W - 28, 82, 40, ((now - pf.pv) % 2.6) / 2.6); g.restore();
        txt(MOVES[nm][2].split('. ')[0].replace(/\.$/, ''), X + W / 2, Y + H - 34, F(12, 600), '#d7dcf5'); txt(MOVES[nm][0], X + W / 2, Y + H - 16, F(12), '#8f96c0'); } }
    txt('Your moves for this fight', 36, 306, F(17, 800), '#ffe9a8', 'left'); if (pf.same) { rr(268, 294, 170, 24, 12, '#2a2f55'); txt('Same as your last fight', 353, 306, F(12, 700), '#b9a2ff'); }
    pf.tray.forEach((nm, i) => { const x = 36 + i * 152, y = 324; if (!nm) { g.setLineDash([6, 5]); rr(x, y, 140, 56, 12, null, '#8f96c0', 2); g.setLineDash([]); txt('Empty', x + 70, y + 28, F(15, 700), '#8f96c0'); return; }
      const col = MOVES[nm][0] === 'Shedding' ? '#ff8f6b' : '#7fd0ff'; rr(x, y, 140, 56, 12, col); txt(nm, x + 70, y + 29, F(nm.length > 10 ? 17 : 19, 800), '#10131f'); });
    button('Fight!', 668, 302, 160, 60, pf.focus === -2, pf.press, F(26, 800));
    { const left = Math.max(0, pf.tEnd - now), cx = 884, cy = 332, r = 27, low = left <= 5;
      g.beginPath(); g.arc(cx, cy, r + 7, 0, 7); g.fillStyle = '#171b3a'; g.fill(); g.lineWidth = 2; g.strokeStyle = '#4d477a'; g.stroke();
      g.lineWidth = 7; g.strokeStyle = '#2a2f55'; g.beginPath(); g.arc(cx, cy, r, 0, 7); g.stroke();
      g.strokeStyle = low ? '#ff7b6b' : '#ffd23f'; g.beginPath(); g.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * left / 20); g.stroke(); txt(String(Math.ceil(left)), cx, cy + 1, F(24, 800), low ? '#ff7b6b' : '#fbeccb'); }
    txt('If time runs out, the moves in the row above are used.', 36, 404, F(13), '#8f96c0', 'left');
  }
  // the score screen (the look of the start screens' "Moksha!" screen)
  function endScreen(w, h, e) {
    const gr = g.createLinearGradient(0, 0, 0, h); gr.addColorStop(0, '#171b3a'); gr.addColorStop(1, '#0d1020'); g.fillStyle = gr; g.fillRect(0, 0, w, h);
    g.save(); g.translate(w / 2, h / 2 - 10); g.globalAlpha = 0.07; g.strokeStyle = '#e9c46a'; g.lineWidth = 26; g.lineCap = 'butt';
    for (let k = 0; k < 4; k++) { g.rotate(Math.PI / 2); g.beginPath(); g.moveTo(0, 0); g.lineTo(0, -190); g.lineTo(190, -190); g.stroke(); } g.restore();
    txt('Moksha!', w / 2, 52, F(34, 800), '#ffe9a8'); txt(e.name + ' freed all eight Gunas.', w / 2, 90, F(18), '#d7dcf5');
    rr(36, 104, 400, 318, 18, '#171b3a', '#4d477a', 2);
    g.save(); g.shadowColor = '#ffe9a8'; g.shadowBlur = 26; g.strokeStyle = '#e9c46a'; g.lineWidth = 7; g.beginPath(); g.arc(236, 150, 30, 0.15 * Math.PI, 0.85 * Math.PI); g.stroke();
    g.fillStyle = '#e9c46a'; for (const dx of [-16, 0, 16]) { g.beginPath(); g.arc(236 + dx, 197, 5, 0, 7); g.fill(); } g.restore();
    g.save(); g.shadowColor = '#fff3c0'; g.shadowBlur = 30; cube(236, 262 + Math.sin(now * 2) * 5, 74, KID, true); g.restore();
    rr(76, 322, 320, 32, 16, '#15182e'); lampRow(236, 338, 10, 38, [0, 1, 2, 3, 4, 5, 6, 7]);
    txt('Kid mode run complete', 236, 378, F(16, 800), '#fbeccb'); txt('Kevalgyan reached', 236, 402, F(14, 700), '#ffd23f');
    rr(460, 104, 464, 318, 18, '#23284c', '#4d477a', 2); txt('Score', 484, 130, F(18, 800), '#ffe9a8', 'left');
    let total = 0; e.rows.forEach(([a, b, v], i) => { const q = cl(e.count * 8 - i), y = 160 + i * 27; if (q <= 0) return; g.globalAlpha = Math.min(1, q * 3);
      txt(a, 484, y, F(16), '#d7dcf5', 'left'); txt(b, 760, y, F(13), '#8f96c0', 'right'); const sh = Math.round(v * q); total += sh; txt(String(sh), 900, y, F(17, 800), '#fbeccb', 'right'); g.globalAlpha = 1; });
    g.fillStyle = '#4d477a'; g.fillRect(484, 352, 416, 2); txt('Total', 484, 374, F(20, 800), '#ffe9a8', 'left'); txt(total.toLocaleString('en'), 900, 374, F(26, 800), '#ffe9a8', 'right');
    txt('Combat time ' + e.time, 484, 402, F(14, 700), '#b9a2ff', 'left');
    if (e.count >= 1) { const b = 1 + 0.05 * Math.sin(now * 6); g.save(); g.translate(820, 132); g.rotate(-0.06); g.scale(b, b); rr(-86, -16, 172, 32, 16, '#ffd23f'); txt('New best score!', 0, 1, F(16, 800), '#3a2408'); g.restore(); }
    button('Hall of Fame', 460, 436, 222, 48, e.focus === 0, e.press); button('Title page', 702, 436, 222, 48, e.focus === 1, e.press);
  }
  function meter(w, k) {                           // the lean bar of the bridge view, as in the approved hand-off
    const x = w - 362, y = 10, bw = 350;
    g.fillStyle = 'rgba(16,20,36,.86)'; g.beginPath(); g.roundRect(x, y, bw, 74, 10); g.fill();
    g.font = F(16); g.fillStyle = '#fbeccb'; g.textAlign = 'left'; g.textBaseline = 'middle'; g.fillText('Kid mode: how far the bridge leans', x + 12, y + 20);
    g.fillStyle = '#2b3154'; g.fillRect(x + 12, y + 38, bw - 24, 16);
    g.fillStyle = k < 0.5 ? '#3ecfb2' : k < 0.8 ? '#ffd23f' : '#ff5d5d'; g.fillRect(x + 12, y + 38, (bw - 24) * k, 16);
    g.fillStyle = '#ff5d5d'; g.fillRect(x + bw - 14, y + 34, 3, 24);
    g.font = F(12); g.fillStyle = '#d7dcf5'; g.textAlign = 'right'; g.fillText('flips here', x + bw - 12, y + 65); g.textAlign = 'left'; g.fillText('Falls: 0', x + 12, y + 65);
  }
  const off = document.createElement('canvas'); off.width = 960; off.height = 540; const og = off.getContext('2d');
  const layer = (G, w, h, a, fn) => { if (a <= 0.004) return; og.setTransform(1, 0, 0, 1, 0, 0); og.clearRect(0, 0, 960, 540); og.globalAlpha = 1; g = og; fn(); g = G; G.save(); G.globalAlpha = Math.min(1, a); G.drawImage(off, 0, 0, w, h); G.restore(); };
  function draw(G, w, h) {
    g = G;
    if (hud.meter !== null) meter(w, hud.meter);
    if (hud.prompt) pill(hud.prompt, w / 2, h - 132, F(22, 700), '#10131f', 'rgba(255,210,63,.96)');
    if (hud.flash) { g.save(); g.globalAlpha = hud.flash.a; g.fillStyle = 'rgba(255,240,200,.35)'; g.fillRect(0, 0, w, h); g.font = F(96, 800); g.textAlign = 'center'; g.textBaseline = 'middle'; g.lineWidth = 10; g.strokeStyle = '#6b1d1d'; g.strokeText(hud.flash.text, w / 2, h / 2); g.fillStyle = '#ffd23f'; g.fillText(hud.flash.text, w / 2, h / 2); g.restore(); }
    if (hud.fquiz) layer(G, w, h, hud.fquiz.a, () => quizPanel(960, 540, hud.fquiz));
    if (hud.pre) layer(G, w, h, hud.pre.a, () => prefight(960, 540, hud.pre));
    if (hud.newmove) layer(G, w, h, hud.newmove.a, () => moveCard(960, 540, hud.newmove));
    if (hud.end) layer(G, w, h, hud.end.a, () => endScreen(960, 540, hud.end));
  }
  function sheet(G, p) { g = G; g.fillStyle = '#0d1020'; g.fillRect(0, 0, 1500, 600); Object.keys(MOVES).forEach((nm, i) => { const x = 10 + (i % 5) * 298, y = 10 + Math.floor(i / 5) * 196; rr(x, y, 288, 186, 12, '#171b3a', '#4d477a', 2); txt(nm, x + 144, y + 18, F(16, 800), '#ffe9a8'); scene(nm, x + 16, y + 40, 256, 120, 52, p); }); }
  return { draw, sheet };
})();

// ---- the script helpers ----
const inv = ['Push', 'Jelly'], fresh = [], tally = { karma: 0, quiz: 0, puzzle: 0, b10: 0, b15: 0 }, quizDone = {};
let lastFour = ['Push', 'Jelly'], keval = false;
const fPress = async (o) => { await tween(0.22, (p) => { o.press = Math.sin(Math.PI * p); }); o.press = 0; };
function fScore(n, why, size = 0.17) {
  hud.score += n; const big = size > 0.3, s = label(`+${n} ${why}`, size, '#2b1a00', 'rgba(255,226,120,.96)'), y0 = player.root.position.y + (big ? 2.4 : 1.7);
  s.position.copy(player.root.position); s.position.y = y0; scene.add(s);
  tween(1.6, (p) => { s.position.y = y0 + (big ? 2.2 : 1.1) * p; s.material.opacity = 1 - p * p * p; }).then(() => scene.remove(s));
}
const roomOf = (name) => ARMS.findIndex((a) => a.quiz.includes(name) || a.puzzle.includes(name));
let mapPulse = null, dimSaid = false;
async function newMove(name) {                    // a move the child did not hold: the "New move!" card
  inv.push(name); fresh.push(name); hud.moves = inv.length;
  const nm = hud.newmove = { name, a: 0, t0: now, held: inv.length, press: 0 };
  await tween(0.25, (q) => { nm.a = q; }); await wait(2.75); await fPress(nm); await tween(0.2, (q) => { nm.a = 1 - q; }); hud.newmove = null;
  mapPulse = { ai: roomOf(name), t0: now };
  if (!dimSaid) { dimSaid = true; say('The map dims this room a little for each move won here.'); await wait(3.6); }
}
async function lostMove(name, teach) {            // a wrong quiz choice: the "Move lost" card
  inv.splice(inv.indexOf(name), 1); hud.moves = inv.length;
  const nm = hud.newmove = { name, lost: true, teach, a: 0, t0: now, held: inv.length, press: 0 };
  await tween(0.25, (q) => { nm.a = q; }); await wait(3.4); await fPress(nm); await tween(0.2, (q) => { nm.a = 1 - q; }); hud.newmove = null;
  mapPulse = { ai: roomOf(name), t0: now };
}
// The light of a dot room on the map: one part for each move the room gives. A part goes dim when the child holds that move.
// With every move held the room is as dim as a cleared karma room.
function dotLight(g, a, x, y, r) {
  const mv = [...a.quiz, ...a.puzzle], n = mv.length, won = mv.filter((m) => inv.includes(m)).length, R = r * 1.3;
  if (won < n) { g.fillStyle = `rgba(62,207,110,${0.3 * (1 - won / n)})`; g.beginPath(); g.arc(x, y, R + 5, 0, 7); g.fill(); }
  g.fillStyle = '#10241a'; g.beginPath(); g.arc(x, y, R, 0, 7); g.fill();
  for (let k = 0; k < n; k++) { const a0 = -Math.PI / 2 + k * 2 * Math.PI / n, a1 = a0 + 2 * Math.PI / n; g.fillStyle = k < won ? 'rgba(62,207,110,.2)' : '#3ee67a'; g.beginPath(); g.moveTo(x, y); g.arc(x, y, R, a0, a1); g.closePath(); g.fill(); }
  g.strokeStyle = '#10241a'; g.lineWidth = 2.4; for (let k = 0; k < n; k++) { const a0 = -Math.PI / 2 + k * 2 * Math.PI / n; g.beginPath(); g.moveTo(x, y); g.lineTo(x + Math.cos(a0) * R, y + Math.sin(a0) * R); g.stroke(); }
  if (mapPulse && ARMS[mapPulse.ai] === a) { const q = (now - mapPulse.t0) / 1.6; if (q < 1) { for (const d of [0, 0.35]) { const e = q - d; if (e > 0 && e < 0.65) { g.strokeStyle = `rgba(255,233,168,${1 - e / 0.65})`; g.lineWidth = 3; g.beginPath(); g.arc(x, y, R + 4 + e * 26, 0, 7); g.stroke(); } } } }
}
// Leaving the dungeon for a fight or a puzzle: fade to black and note the moment, so the other clip can be cut in there.
async function fCut(name) {
  let f0 = -1; await tween(0.5, (q) => { hud.black = q; if (q > 0.995 && f0 < 0) f0 = window.__frame ?? -1; }); hud.black = 1; hud.caption = ''; hud.prompt = '';
  await wait(0.4); window.__marks.push({ name, t: +now.toFixed(2), frame: f0 }); await wait(0.4);
}
async function fBack() { await tween(0.6, (q) => { hud.black = 1 - q; }); hud.black = 0; }
const walkView = async (pause = 0.8) => { setMode('walk'); camYaw = player.root.rotation.y; follow = BEHIND; await wait(pause); };
const setFov = (f1, dur) => { const f0 = camera.fov; return tween(dur, (q) => { camera.fov = lerp(f0, f1, ease(q)); camera.updateProjectionMatrix(); }); };
// A rope bridge: the view changes by itself (the approved bridge view: off to one side, looking down, with the lean bar).
async function fBridge(b, back = false) {
  const first = !b.scored, A = back ? b.p1 : b.p0, B = back ? b.p0 : b.p1, a = ARMS[b.ai], j = a.br.indexOf(b);
  player.root.rotation.y = Math.atan2(B.x - A.x, B.z - A.z);
  const cross = (speed) => tween(b.len / speed, (p) => { player.root.position.lerpVectors(A, B, p); player.root.position.y = -b.SAG * Math.sin(Math.PI * p) + 0.05 + 0.1 * Math.abs(Math.sin(now * 12)); });
  const bonus = (size) => { if (!first) return; b.scored = true; const n = keval ? 15 : 10; tally[keval ? 'b15' : 'b10']++; fScore(n, 'bridge bonus', size); };
  if (!BVIEW) { b.want = 0.17; await cross(3.2); player.root.position.copy(B); b.want = 0.03; bonus(0.17); return; }
  const mid = A.clone().lerp(B, 0.5), dir = B.clone().sub(A).normalize(), perp = V(-dir.z, 0, dir.x);
  const sidePt = j === 0 ? mid.clone().multiplyScalar(2) : P(a, UC0 - 4, j === 1 ? BV[0] - 12 : BV[1] + 12);
  if (perp.dot(sidePt.clone().sub(mid)) < 0) perp.negate();
  const lift = ['dot' + b.ai, j === 0 ? a.next.idCorr : a.idC[j - 1]];   // the roofs at both ends lift, so the cube is seen all the way
  setMode('bridge'); hud.meter = 0; lift.forEach((k) => fadeRoof(k, 0, 0.25)); await wait(0.3);
  const backOff = (back ? 1 : 0) === b.dotEnd ? 8.5 : b.len / 2 - 0.5, walled = (back ? 0 : 1) !== b.dotEnd;   // walled: the far end is a walled room, not the open dot room
  setFov(36, 1.0);
  { const p1 = mid.clone().addScaledVector(dir, -backOff).addScaledVector(perp, 13.5).add(V(0, 7.2, 0)), l1 = mid.clone().addScaledVector(dir, 0.6).add(V(0, -0.6, 0)), p0 = camNow.pos.clone(), l0 = camNow.look.clone();
    follow = null; tween(1.0, (q) => { const lc = player.root.position.clone().add(V(0, 0.7, 0)); camNow.pos.lerpVectors(p0, p1, q * q * q); camNow.pos.y = lerp(p0.y, p1.y, 1 - (1 - q) ** 3); camNow.look.copy(l0).lerp(lc, Math.min(1, q * 3)).lerp(l1, ease(Math.max(0, (q - 0.35) / 0.65))); }); }   // the camera swings out to the side while the cube is already walking, with the cube kept in view
  const tick = () => { if (hud.meter !== null) hud.meter = Math.min(1, b.A / 0.8); }; tickers.push(tick); b.want = 0.068;
  let switched = false; const speed = first ? 2.2 : 3.0;
  const toWalk = () => { switched = true; hud.meter = null; setFov(58, 0.6); lift.forEach((k) => fadeRoof(k, 1, 0.6)); setMode('walk'); camYaw = player.root.rotation.y; follow = BEHIND; };
  await tween(b.len / speed, (p) => { player.root.position.lerpVectors(A, B, p); player.root.position.y = -b.SAG * Math.sin(Math.PI * p) + 0.05 + 0.1 * Math.abs(Math.sin(now * 12)); if (walled && p > 0.8 && !switched) toWalk(); });   // at a walled end the walking view comes back just before the door, so the wall never hides the cube
  player.root.position.copy(B); b.want = 0.03; tickers.splice(tickers.indexOf(tick), 1); bonus(switched ? 0.17 : 0.32);
  if (!switched) { await wait(first ? 0.9 : 0.3); toWalk(); }
  await wait(0.8);
}
function fGuna(i, from) {                          // a freed Guna, in its karma's colour, follows the child
  const col = KARMA_COL[i], dark = new THREE.Color(col).getHSL({}).l < 0.2;
  const m = new THREE.Mesh(new THREE.SphereGeometry(0.12, 16, 12), new THREE.MeshBasicMaterial({ color: col, toneMapped: false }));
  const h = halo(dark ? '#cfd4ff' : col, 0.62); h.material.opacity = 0.45; m.add(h);
  m.add(new THREE.Mesh(new THREE.SphereGeometry(0.145, 16, 12), new THREE.MeshBasicMaterial({ color: '#e6e9ff', side: THREE.BackSide })));
  m.position.copy(from); scene.add(m); const o = { m, i, k: 0, r: 0.8 }; orbs.push(o); tween(1.2, (p) => { o.k = ease(p); }); return o;
}
// One opening of the quiz = one answer. step: 0 or 1 = the right choice for the arm's first or second karma, 'w' = the wrong choice, 'n' = the choice with no effect.
// The quiz shows right or wrong for a moment and closes. What the answer did is then shown in the room.
const puzDone = {};
async function fQuizVisit(a, step, o = {}) {
  const ai = ARMS.indexOf(a), Q = QUIZ[ai];
  if (o.pre) say(o.pre);
  await walk([P(a, DOT.u, DOT.v + 0.9)], 4); faceTo(player, P(a, DOT.u, DOT.v + 3));
  hud.prompt = 'Press Enter to start the quiz'; await wait(1.8); hud.prompt = '';
  // a right choice is marked as done while the child holds its move
  setMode('quiz'); const q = hud.fquiz = { a: 0, text: Q.q, ch: Q.order.map((i) => Q.ch[i]), focus: -1, press: 0, state: Q.order.map((i) => (i < 2 && inv.includes(a.quiz[i]) ? 'done' : '')), doneMove: Q.order.map((i) => a.quiz[i] || ''), result: '', sub: '', bad: false, plain: false };
  camTo(P(a, DOT.u, DOT.v - 0.4, 2.3), P(a, DOT.u, DOT.v + 3, 1.5), 0.6); await tween(0.5, (p) => { q.a = p; });
  if (o.open) say(o.open); await wait(o.read || 1.8);
  if (o.open2) { say(o.open2); await wait(4.2); }
  const di = Q.order.indexOf(step === 'w' ? 3 : step === 'n' ? 2 : step);
  if (o.pick) say(o.pick);
  for (const f of [(di + 2) % 4, (di + 1) % 4, di]) { q.focus = f; await wait(0.5); }
  await wait(0.5); await fPress(q); q.focus = -1;
  let mv = null, pts = false;
  if (step === 'w') { q.state[di] = 'wrong'; q.bad = true; q.result = 'Wrong.'; q.sub = 'This choice takes away a move.'; }
  else if (step === 'n') { q.state[di] = 'none'; q.plain = true; q.result = 'Nothing happens.'; q.sub = 'This choice is neither right nor wrong.'; }
  else { mv = a.quiz[step]; q.state[di] = 'right'; q.result = `Right! This is ${a.pair[step]} karma.`; const key = ai + '_' + step;
    if (!quizDone[key]) { quizDone[key] = true; pts = true; tally.quiz++; q.sub = '+25 points'; } else q.sub = 'Points for an answer are given only once.'; }
  await wait(2.2);
  await tween(0.35, (p) => { q.a = 1 - p; }); hud.fquiz = null; await walkView(0.5);   // the quiz closes after this one answer
  if (o.closed) say(o.closed);
  if (pts) fScore(25, 'quiz answer');
  await wait(o.closedWait || 1.3);
  if (mv && !inv.includes(mv)) await newMove(mv);
  else if (step === 'w') await lostMove(o.lose, Q.teach);
  if (o.after) { say(o.after); await wait(o.afterWait || 3.2); }
  await walk([P(a, DOT.u - 0.6, DOT.v - 0.1)], 3.5);   // the child steps away from the board
}
// One visit to the puzzle = one way solved. The puzzle's own world is cut in at the mark. gives: the moves that way gives.
async function fPuzzleVisit(a, mark, gives, o = {}) {
  const ai = ARMS.indexOf(a);
  if (o.pre) say(o.pre);
  await walk([P(a, DOT.u - 0.2, DOT.v - 0.6)], 3.5); faceTo(player, P(a, DOT.u - 0.2, DOT.v - 1.9));
  hud.prompt = 'Press Enter to start the puzzle'; await wait(2.0); hud.prompt = '';
  await fCut(mark);
  say(o.after); await fBack(); if (!puzDone[ai]) { puzDone[ai] = true; tally.puzzle++; fScore(50, 'puzzle solved'); } await wait(o.wait || 3.4);
  for (const mv of gives) if (!inv.includes(mv)) await newMove(mv);
  await walk([P(a, DOT.u + 0.5, DOT.v + 0.1)], 3.5);   // the child steps away from the puzzle
}
// Room 3 (the South-West Quiz Room): used by the whole run and by the short sample
async function roomThree(a3) {
  await fQuizVisit(a3, 0, { open: 'One question with four choices. The child picks one.', read: 4.8, closed: 'After one answer the quiz closes. A right answer gives a move.' });
  await fQuizVisit(a3, 'w', { pre: 'To answer again, the child walks back to the board and opens the quiz again.', open: 'The right choice already answered is marked as done.', read: 3.4, pick: 'This time the child picks the wrong choice.',
    closed: 'A wrong choice takes away one move, picked at random.', lose: 'Hot and Cold', after: 'Here it was Hot and Cold, just won. On the map that part of the room is lit again.', afterWait: 4.4 });
  await fQuizVisit(a3, 1, { pre: 'The child may try as often as they like.', open: 'The first right choice is open again, because its move was lost.', read: 3.6 });
  await fQuizVisit(a3, 0, { pre: 'Once more to the board, to win Hot and Cold back.', closed: 'Hot and Cold is won back.' });
  await fPuzzleVisit(a3, 'puzzle:3', ['Stomp'], { pre: 'Mira holds 10 moves. Now the puzzle of this room.', after: 'Puzzle solved. The puzzle closes and the cube is back in the room.' });
}
// The short sample (?full=1&sample=room3): only Room 3, starting as the child arrives there holding 8 moves
async function runSample3() {
  const [a1, a2, a3] = ARMS; showLabels = false; camera.fov = 58; camera.updateProjectionMatrix(); orbY = 1.75;
  inv.push('Anchor', 'Big Press', 'Fog', 'Rock', 'Hop Away', 'Heal'); hud.moves = 8; lastFour = FIGHT4.F3b.slice();
  for (const i of [0, 1, 2]) { karmas[i].alive = false; karmas[i].root.visible = false; lightLamp(i); }
  hud.gunas = 3; hud.score = 560; hud.clock = FTIME.F1 + FTIME.F2 + FTIME.F3a + FTIME.F3b;
  Object.assign(quizDone, { '0_0': true, '0_1': true, '1_0': true, '1_1': true }); puzDone[0] = puzDone[1] = true; Object.assign(tally, { karma: 3, quiz: 4, puzzle: 2, b10: 6 });
  for (const b of [...a1.br, a2.br[0], a2.br[1], a3.br[0]]) b.scored = true;
  const st = P(a3, DOT.u - 3.3, DOT.v); player.root.position.copy(st); faceTo(player, P(a3, DOT.u, DOT.v)); camYaw = player.root.rotation.y; follow = BEHIND;
  camNow.pos.copy(st).add(V(0, 2.95, 0)).addScaledVector(P(a3, 1, 0), -4.5); camNow.look.copy(P(a3, DOT.u, DOT.v, 1)); camApply(); hud.black = 1;
  for (const i of [0, 1, 2]) fGuna(i, st.clone().add(V(0, 1.6, 0)));
  say('The South-West Quiz Room. Mira arrives holding 8 moves.'); await wait(0.6); await fBack(); await walk([P(a3, DOT.u - 1.4, DOT.v)], 3.5); await wait(2.4);
  await roomThree(a3);
  say('Room 3 is done. Mira holds 11 moves, and the light of this room on the map is fully dim.'); await wait(3.8);
  say(''); await tween(0.6, (q) => { hud.black = q; }); hud.black = 1; await wait(0.5);
}
// the pop-up before a fight when more than 4 moves are held
async function fPrefight(name, id, says = []) {
  const want = FIGHT4[id], order = [...inv.filter((m) => MOVES[m][0] === 'Shedding'), ...inv.filter((m) => MOVES[m][0] !== 'Shedding')];
  const pf = hud.pre = { a: 0, karma: name, inv: order, tray: [...lastFour], focus: -1, look: lastFour[0], press: 0, tEnd: now + 20.3, pv: now, fresh: [...fresh], same: true };
  await tween(0.3, (q) => { pf.a = q; });
  say(says[0] || `Before the fight, ${want.slice(0, 3).join(', ')} and ${want[3]} are chosen.`); await wait(says[0] ? 4.4 : 1.6);
  if (says[1]) { say(says[1]); await wait(3.8); }
  const out = pf.tray.filter((m) => !want.includes(m)), inn = want.filter((m) => !pf.tray.includes(m));
  for (let i = 0; i < out.length; i++) {
    pf.focus = order.indexOf(out[i]); pf.pv = now; if (says[2] && i === 0) { say(says[2]); await wait(1.6); }
    await wait(0.55); await fPress(pf); const slot = pf.tray.indexOf(out[i]); pf.tray[slot] = null; pf.same = false; await wait(0.3);
    pf.focus = order.indexOf(inn[i]); pf.pv = now; if (says[3] && i === 0) { say(says[3]); await wait(1.8); }
    await wait(1.05); await fPress(pf); pf.tray[slot] = inn[i]; await wait(0.3);
  }
  pf.look = order[Math.max(0, pf.focus)]; pf.focus = -2; if (says[4]) { say(says[4]); await wait(2.2); }
  await wait(0.8); await fPress(pf); await wait(0.15);
  lastFour = pf.tray.slice(); fresh.length = 0;
  await tween(0.25, (q) => { pf.a = 1 - q; }); hud.pre = null;
}
// walking into a combat room, and the camera that watches from a corner of the room
async function fEnter(a, k, entry) {
  if (entry === 'bridge') { await walk([P(a, DOT.u + 0.8, DOT.v + (k ? 0.4 : -0.4)), a.br[k + 1].p0], 5.5); await fBridge(a.br[k + 1]); await walk([P(a, UC0 + 1.5, BV[k]), spot(a, k)], 4.5); }
  else await walk([P(a, UC1 + 1.5, CV[k]), P(a, UC1, CV[k]), P(a, UC1 - 1, CV[k]), spot(a, k)], 5.5);
  const kc = a['k' + k]; faceTo(player, kc.root.position); faceTo(kc, player.root.position); kc.busy = true; kc.root.position.y = 0; squash(kc, 1);
  await camTo(P(a, UC1 - 0.5, CV[k] + (k ? -2.85 : 2.85), 3.05), P(a, RU - 0.6, CV[k] + (k ? 0.5 : -0.5), 0.6), 0.9);
}
// one fight: Enter, the pop-up if more than 4 moves are held, "Fight!", the cut, and the room afterwards
async function fRound(a, k, id, o = {}) {
  const kc = a['k' + k], gi2 = ARMS.indexOf(a) * 2 + k, name = a.pair[k];
  if (o.intro) { say(o.intro); await wait(o.introWait || 3.6); }
  hud.prompt = `Press Enter to fight ${name}`; await wait(2.2); hud.prompt = '';
  if (inv.length > 4) await fPrefight(name, id, o.pre); else { lastFour = FIGHT4[id].slice(); fresh.length = 0; if (o.noPop) { say(o.noPop); await wait(3.8); } }
  hud.flash = { text: 'Fight!', a: 0 }; tween(0.9, (q) => { hud.flash.a = Math.sin(Math.PI * q); }).then(() => { hud.flash = null; });
  await wait(0.45); await fCut('fight:' + id); hud.clock += FTIME[id];
  if (o.lose) { say(o.lose); player.faceMat.map = player.faces.ouch; await fBack(); await wait(1.6); player.faceMat.map = player.faces.open; await wait(2.6); return; }
  kc.alive = false; kc.root.visible = false; fGuna(gi2, kc.home.clone().add(V(0, 1, 0))); hud.gunas++; lightLamp(gi2); tally.karma++;
  const tag = label(`Guna freed: ${a.guna[k]}`, 0.2, '#10131f', GUNA_COL[gi2]); tag.position.copy(kc.home).add(V(0, 2.3, 0)); scene.add(tag);
  say(o.after); await fBack(); fScore(100, 'karma defeated'); await wait(o.afterWait || 4.2); scene.remove(tag);
}
async function fToDot(a, o = {}) {                 // from the hall along the next arm's passage and over the bridge to the dot room
  await walk([P(a.next, 5, 0), P(a.next, DOT.v, 0), a.br[0].p0], 6.5);
  if (o.bridgeSay) { say(o.bridgeSay); await wait(1.2); }
  await fBridge(a.br[0]);
  if (o.roomSay) say(o.roomSay);
  await walk([P(a, DOT.u - 1.4, DOT.v)], 4.5); if (o.roomWait) await wait(o.roomWait);
}
const fBentEnd = (a) => walk([P(a, UC1 - 1, CV[0]), P(a, UC1 + 1.5, CV[0])], 5.5);
async function fToHall(a, k, o = {}) {             // from combat room k: its bridge, the dot room, the first bridge, the next arm's passage, the hall
  await walk([P(a, UC0 + 1.5, BV[k]), a.br[k + 1].p1], 5.5); await fBridge(a.br[k + 1], true);
  if (o.midSay) say(o.midSay);
  await walk([P(a, DOT.u + 0.6, DOT.v), P(a, DOT.u - 1.6, DOT.v), a.br[0].p1], 5.5); await fBridge(a.br[0], true);
  if (o.hallSay) say(o.hallSay);
  await walk([P(a, 0, DOT.v), P(a.next, 5.6, 0), V(0, 0, 0)], 7);
}
const turnBy = (d, dur) => { const r0 = player.root.rotation.y; return tween(dur, (p) => { player.root.rotation.y = r0 + d * ease(p); }); };

async function runFull() {
  if (FQ.get('sample') === 'room3') return runSample3();
  const [a1, a2, a3, a4] = ARMS; showLabels = false; camera.fov = 58; camera.updateProjectionMatrix();
  player.root.position.set(0, 0, 0); player.root.rotation.y = Math.PI; camYaw = Math.PI; follow = BEHIND;
  camNow.pos.set(0, 2.95, 4.4); camNow.look.set(0, 1.3, -4); camApply(); hud.black = 1; hud.moves = 2; orbY = 1.75;

  // ---- 1. the Central Hall ----
  say('The run begins in the Central Hall. Mira holds two moves, Push and Jelly.'); await wait(0.5); await fBack(); await wait(3.8);
  say('Two lamps stand beside each door, one for each karma of that arm.'); await turnBy(-Math.PI / 2, 2.4); await wait(1.6);
  say('Each lamp has the colour of its karma and wears the same headgear.'); await turnBy(-Math.PI / 2, 2.4); await wait(1.8);
  say('Every door is open from the start. The child chooses where to go.'); await turnBy(-Math.PI / 2, 2.4); await wait(1.6);
  say('Kid mode: a gold star marks the four karmas to defeat first.'); await turnBy(-Math.PI / 2, 2.4); await wait(3.2);

  // ---- 2. Room 1, then Jnanavaraniya and Darshanavaraniya ----
  say('First the North-East Quiz Room. The way is along the East Arm.');
  await fToDot(a1, { bridgeSay: 'A rope bridge. The view changes by itself, and the bridge sways as the cube walks.', roomSay: 'The first safe crossing of each bridge gives a bonus.', roomWait: 2.8 });
  say('This room teaches the two karmas of the North Arm, Jnanavaraniya and Darshanavaraniya.'); await wait(3.8);
  await fQuizVisit(a1, 0, { open: 'One question with four choices. Two are right, one for each karma of this arm.', read: 4.6, open2: 'One choice does nothing. One is wrong and takes away a move.', pick: 'The child picks one choice.',
    closed: 'After one answer the quiz closes. A right answer gives a move.' });
  await fQuizVisit(a1, 1, { pre: 'To answer again, the child walks back to the board and opens the quiz again.', open: 'The right choice already answered is marked as done.', read: 3.4 });
  await fPuzzleVisit(a1, 'puzzle:1:1', ['Push'], { pre: 'Mira now holds 4 moves. Next, the puzzle in the same room.', after: 'Solved by moving the crates. It gives Push, which Mira already holds. The other way gives Push too.', wait: 5.2 });
  say('Two more bridges lead from here to the two combat rooms of the North Arm.');
  await fEnter(a1, 0, 'bridge');
  await fRound(a1, 0, 'F1', { intro: 'The Jnanavaraniya Room. The sign shows the karma and its signature move.', noPop: 'Mira holds 4 moves, so there is nothing to choose. The cube takes all four.',
    after: 'Jnanavaraniya is defeated. Its Guna, Anant Gyan, is freed and follows the cube.' });
  await walkView(0.3); say('Out by the other door and round the bent end of the North Arm.'); await fBentEnd(a1);
  await fEnter(a1, 1);
  await fRound(a1, 1, 'F2', { intro: 'The Darshanavaraniya Room, entered from the bent end of the arm.', introWait: 3.2, after: 'Darshanavaraniya is defeated. Two Gunas now follow the cube.' });
  await walkView(0.3); say('Back over the bridges to the Central Hall.');
  await fToHall(a1, 1, { midSay: 'A bridge gives its bonus only once. A second crossing gives none.', hallSay: 'On the map, the two red dots of the North Arm have faded.' });
  player.root.rotation.y = Math.PI; say('The two lamps of the North Arm are lit, in the colours of the two karmas defeated.'); await wait(4.4);

  // ---- 3. Room 2, then Mohaniya (lost, then won) ----
  say('Next the South-East Quiz Room, along the South Arm.');
  await fToDot(a2, { roomSay: 'This room teaches Mohaniya and Vedaniya, the karmas of the East Arm.' });
  await fQuizVisit(a2, 0, { open: 'The question comes from a child\'s own life. In kid mode no choice names a karma.', read: 5.2 });
  await fQuizVisit(a2, 'n', { pre: 'Back to the board for another answer.', pick: 'This time the child picks the choice that is neither right nor wrong.', closed: 'Nothing is won and nothing is lost. The quiz just closes.', closedWait: 3.4 });
  await fQuizVisit(a2, 1, { pre: 'And once more, for the other right answer.' });
  await fPuzzleVisit(a2, 'puzzle:2:1', ['Hop Away'], { pre: 'Mira holds 6 moves. Now the puzzle of this room.', after: 'One visit, one way solved. Crossing the lanes gives Hop Away.' });
  await fPuzzleVisit(a2, 'puzzle:2:2', ['Heal'], { pre: 'The child may enter the puzzle again and solve it the other way.', after: 'Solved the other way, with the buttons. It gives Heal. Points for a puzzle are given once.', wait: 4.2 });
  say('Mira holds 8 moves. Over the bridge to Mohaniya.');
  await fEnter(a2, 0, 'bridge');
  await fRound(a2, 0, 'F3a', { intro: 'The Mohaniya Room. Its signature move is Sticky.', introWait: 3.0,
    pre: ['More than 4 moves are held, so the child chooses 4. The last 4 used are already chosen.', 'The box on the right plays the highlighted move. "New" marks a move won since the last fight.', 'Pressing a chosen move takes it out.', 'Pressing another move puts it in the empty place.', 'Then Fight. The ring counts down 20 seconds.'],
    lose: 'Lost. In kid mode nothing is taken. In standard mode a lost fight costs one move.' });
  say('Mira steps back, chooses other moves and tries again.');
  await walk([P(a2, UC0 + 1.3, BV[0])], 3.5); await wait(0.5); await walk([spot(a2, 0)], 3.5); faceTo(player, a2.k0.root.position);
  await fRound(a2, 0, 'F3b', { after: 'Won on the second try. Samyaktva is freed. Three Gunas follow the cube.' });
  say('Kevalgyan comes only if the first four karmas defeated are the four with a star. Vedaniya must wait.'); await wait(5);
  await walkView(0.3); say('Three of the four are done. Back to the hall, and on to Antaraya in the South Arm.');
  await fToHall(a2, 0);

  // ---- 4. Room 3, then Antaraya, Kevalgyan and Ayu ----
  say('The South-West Quiz Room, along the West Arm.');
  await fToDot(a3, { roomSay: 'This room teaches Antaraya and Ayu, the karmas of the South Arm.' });
  await roomThree(a3);
  say('Mira holds 11 moves. Over the bridge to Antaraya, the last karma with a star.');
  await fEnter(a3, 0, 'bridge');
  await fRound(a3, 0, 'F4', { intro: 'The Antaraya Room. Its signature move is Rock.', introWait: 3.0, after: 'Antaraya is the fourth karma defeated, and all four are the right ones.' });
  { // Kevalgyan, the midpoint
    const pp = player.root.position.clone(); pp.y = 0; fullTitle = 'Kevalgyan';
    const cp = P(a3, RU + 1.9, CV[0] - 2.5, 2.7); faceTo(player, cp);
    await camTo(cp, pp.clone().add(V(0, 1.0, 0)), 1.4);
    say('The four ghati karmas are gone: Jnanavaraniya, Darshanavaraniya, Mohaniya and Antaraya.'); await wait(4);
    hud.banner = ['Kevalgyan', 'Perfect knowledge']; player.faceMat.map = player.faces.calm; keval = true;
    say('This is Kevalgyan. It comes only when these four are the first four defeated.'); fScore(200, 'Kevalgyan');
    for (const d of [0, 0.7, 1.4]) wait(d).then(() => {
      const ring = new THREE.Mesh(new THREE.RingGeometry(0.9, 1.12, 48), new THREE.MeshBasicMaterial({ color: '#ffe9a8', transparent: true, side: THREE.DoubleSide, depthWrite: false }));
      ring.rotation.x = -Math.PI / 2; ring.position.set(pp.x, 0.07, pp.z); scene.add(ring);
      tween(2.2, (p) => { ring.scale.setScalar(1 + 3 * p); ring.material.opacity = 1 - p; }).then(() => scene.remove(ring));
    });
    burst(pp.clone().add(V(0, 1.4, 0)), 18, ['#fff6d0', '#ffd23f'], 3);
    await tween(3.4, (p) => { glowOn = GLOW * ease(p) * (1 + 0.8 * Math.sin(Math.PI * p)); player.root.position.y = 0.6 * Math.sin(Math.PI * p); playerGlow.scale.setScalar(3 + 3 * Math.sin(Math.PI * p)); });
    glowOn = GLOW; player.root.position.y = 0; playerGlow.scale.setScalar(3.2);
    await wait(3.2);
    say('The cube keeps glowing to the end. After Kevalgyan each bridge bonus is 15 points, not 10.'); await wait(4.6);
    say('Four karmas remain: Ayu, Vedaniya, Nama and Gotra.'); await wait(3.2);
    hud.banner = null; player.faceMat.map = player.faces.open; fullTitle = ''; faceTo(player, a3.k0.home);
    await camTo(P(a3, UC1 - 0.5, CV[0] + 2.85, 3.05), P(a3, RU - 0.6, CV[0] - 0.5, 0.6), 1.0); }
  await walkView(0.3); say('Out by the other door and round the bent end to Ayu.'); await fBentEnd(a3);
  await fEnter(a3, 1);
  await fRound(a3, 1, 'F5', { intro: 'The Ayu Room. Its signature move is Anchor.', introWait: 3.0, after: 'Ayu is defeated. Five Gunas follow the cube.' });
  await walkView(0.3); say('The glowing cube goes back to the hall, then along the East Arm to Vedaniya.');
  await fToHall(a3, 1);

  // ---- 5. Vedaniya ----
  say('The East Arm. Vedaniya waits round its bent end.');
  await walk([P(a2, 5, 0), P(a2, UC1 + 1.5, 0)], 7);
  await fEnter(a2, 1);
  await fRound(a2, 1, 'F6', { intro: 'The Vedaniya Room. Its signature move is Hot and Cold.', introWait: 3.0, after: 'Vedaniya is defeated. Six Gunas follow the cube.' });
  await walkView(0.3); say('Back to the hall by the bridges. One room is left to visit.');
  await fToHall(a2, 1);

  // ---- 6. Room 4, then Nama and Gotra ----
  say('The North-West Quiz Room, along the North Arm.');
  await fToDot(a4, { roomSay: 'This room teaches Nama and Gotra, the karmas of the West Arm.' });
  await fQuizVisit(a4, 0, { open: 'The last question.', read: 6.2 });
  await fQuizVisit(a4, 1, { pre: 'Back to the board for the other right answer.' });
  await fPuzzleVisit(a4, 'puzzle:4', ['Dash', 'Jelly'], { pre: 'Mira holds 13 moves. Now the last puzzle.', after: 'One solve of this puzzle gives Dash and Jelly. Mira already holds Jelly, so only Dash is new.', wait: 4.6 });
  say('Mira now holds all 14 moves. Over the bridge to Nama.');
  await fEnter(a4, 0, 'bridge');
  await fRound(a4, 0, 'F7', { intro: 'The Nama Room. Its signature move is Shape-Shift.', introWait: 3.0, after: 'Nama is defeated. Seven Gunas follow the cube.' });
  await walkView(0.3); say('Round the bent end of the West Arm to the last karma, Gotra.'); await fBentEnd(a4);
  await fEnter(a4, 1);
  await fRound(a4, 1, 'F8', { intro: 'The Gotra Room. Its signature move is Big Press.', introWait: 3.0, after: 'All eight karmas are defeated. All eight Gunas are free. The combat clock stops.', afterWait: 5 });
  await walkView(0.3); say('The child returns to the Central Hall.');
  await fToHall(a4, 1);

  // ---- 7. the ending: no final boss ----
  say('All eight lamps are lit.'); player.root.rotation.y = Math.PI; await wait(1.2); await turnBy(-Math.PI * 2, 6.5);
  follow = null; guardOn = false; faceTo(player, V(0, 0, 10)); await camTo(V(0, 3.15, 4.55), V(0, 1.25, 0), 1.4); player.faceMat.map = player.faces.calm;
  say('There is no final boss. The eight Gunas circle the cube.');
  await tween(3.2, (p) => { orbSpin = lerp(1.4, 5, ease(p)); for (const o of orbs) o.r = lerp(0.8, 1.8, Math.sin(Math.PI * p)); });
  say('The Gunas merge into the cube. They were always its own.');
  await tween(2.4, (p) => { for (const o of orbs) o.r = lerp(0.8, 0, ease(p)); orbY = lerp(1.75, 0.8, ease(p)); });
  for (const o of orbs) scene.remove(o.m); orbs.length = 0;
  const white = new THREE.Color('#fff7dc'), base = player.mat.color.clone();
  say('The cube shines bright.');
  await tween(2.2, (p) => { player.mat.color.copy(base).lerp(white, p); glowOn = GLOW * (1 + 1.2 * p); playerGlow.scale.setScalar(3.2 + 3 * p); squash(player, 1 + 0.05 * Math.sin(p * 40)); });
  say('The outer shell breaks apart and the soul is released.');
  const soul = new THREE.Mesh(new THREE.SphereGeometry(0.5, 20, 16), new THREE.MeshBasicMaterial({ color: '#fffbe6' })); const sh = halo('#fff1c0', 5); soul.add(sh);
  soul.position.set(0, 0.8, 0); scene.add(soul); player.root.visible = false; glowOn = 0;
  for (let i = 0; i < 34; i++) {
    const s = 0.18 + rnd() * 0.3, m = new THREE.Mesh(new THREE.BoxGeometry(s, s, 0.08), new THREE.MeshStandardMaterial({ color: '#3f86c9' }));
    const dir = V(rnd() - 0.5, rnd() * 0.9, rnd() - 0.5).normalize(); m.position.set(0, 0.8, 0).addScaledVector(dir, 0.6); scene.add(m);
    bits.push({ m, v: dir.multiplyScalar(3 + rnd() * 2.5), life: 5, keep: true });
  }
  await wait(2.6);
  say('The soul rises out of the hall, to Siddhashila.'); fullTitle = 'Moksha';
  for (const k of Object.keys(roofs)) fadeRoof(k, false, 0.7);
  { const hemi = scene.children.find((o) => o.isHemisphereLight), h0 = hemi.intensity, s0 = sun.intensity; sidGlow.visible = true; sidGlow.material.opacity = 0;   // the full view is lit a little more, so the dungeon and Siddhashila are not lost in the dark
    wait(1).then(() => tween(3, (q) => { hemi.intensity = lerp(h0, 1.7, q); sun.intensity = lerp(s0, 2.6, q); sidGlow.material.opacity = 0.7 * q; overK = q; })); }
  tween(0.6, (q) => { hud.mapA = 1 - q; });
  wait(0.75).then(() => { setFov(36, 3); camTo(OVER.pos, OVER.look, 5); });
  await tween(3.2, (p) => { soul.position.y = lerp(0.8, 16, ease(p)); sh.scale.setScalar(5 + 2 * p); });
  const s0 = soul.position.clone();
  await tween(3.4, (p) => { soul.position.lerpVectors(s0, SIDDHA, ease(p)); soul.position.y += 6 * Math.sin(Math.PI * p); });
  tween(1.5, (p) => { goldMat.emissiveIntensity = 0.15 + 0.7 * p; sh.scale.setScalar(7 + 8 * p); });
  say('Moksha. All eight karmas are gone, and the soul rests at Siddhashila.'); fScoreQuiet(300); await wait(4.6);
  // the score screen
  const secs = Math.round(hud.clock), mm = Math.floor(secs / 60), ss = String(secs % 60).padStart(2, '0'), bonusT = Math.max(0, 600 - secs);
  const brLabel = [tally.b10 ? `${tally.b10} × 10` : '', tally.b15 ? `${tally.b15} × 15` : ''].filter(Boolean).join(', ');
  const e = hud.end = { a: 0, count: 0, focus: 0, press: 0, name: 'Mira', time: `${mm}:${ss}`, rows: [['Karmas defeated', `${tally.karma} × 100`, tally.karma * 100], ['Quiz answers', `${tally.quiz} × 25`, tally.quiz * 25], ['Puzzles solved', `${tally.puzzle} × 50`, tally.puzzle * 50],
    ['Bridges, first try', brLabel, tally.b10 * 10 + tally.b15 * 15], ['Kevalgyan', '', 200], ['Moksha', '', 300], ['Time bonus', `600 − ${secs} seconds`, bonusT]] };
  hud.score += bonusT; window.__final = { score: hud.score, rows: e.rows, secs, inv: [...inv] };
  say(''); await tween(0.6, (q) => { e.a = q; }); await wait(1.2);
  say('The score counts up line by line, then the total.'); await tween(4.6, (p) => { e.count = p; }); e.count = 1;
  say('The latest and the best score are saved to the profile.'); await wait(4.2);
  say(''); await wait(0.8); await fPress(e); await tween(0.6, (q) => { hud.black = q; }); hud.black = 1; await wait(0.5);
}
const fScoreQuiet = (n) => { hud.score += n; };
const GLOW = 0.62;                                // the Kevalgyan glow is kept softer in the close camera

if (FULL) {
  hud.newmove = null; hud.pre = null; hud.fquiz = null; hud.end = null; player.mat.emissive.set('#9fd0ff');   // the glow of the cube itself keeps its Sky colour window.__ui = UI;
  // a sign over each karma cube: its name and signature move, shown while the child is in that room
  karmas.forEach((kc, i) => { const a = ARMS[i >> 1], k = i & 1, sg = label(`${a.pair[k]}\nSignature move: ${a.sig[k]}`, 0.2); sg.position.copy(kc.home).add(V(0, 2.45, 0)); scene.add(sg);
    tickers.push(() => { const q = player.root.position; sg.visible = kc.alive && grid[gi(q.x, q.z)] === a.idC[k] && sg.position.distanceTo(camera.position) > 3.0; }); });
  tickers.push(() => { if (fullTitle) hud.title = fullTitle; for (const o of orbs) o.m.visible = !hud.fquiz && camera.position.distanceTo(o.m.position) > 1.7; });   // a Guna right in front of the camera is hidden
  // nothing may come between the camera and the cube: walls, the pillars and quiz boards of the dot rooms, and the hall lamps
  const blockers = [wallMesh];
  scene.traverse((o) => { const gp = o.isMesh && o.geometry && o.geometry.parameters; if (gp && (gp.height === 3.55 || (gp.width === 2.6 && gp.height === 1.7))) blockers.push(o); });
  for (const l of lamps) { const m = new THREE.Mesh(new THREE.CylinderGeometry(0.7, 0.7, 3.4, 10), new THREE.MeshBasicMaterial({ visible: false })); m.position.set(l.bulb.position.x, 1.7, l.bulb.position.z); scene.add(m); blockers.push(m); }
  
  let gk = 1; const gFrom = V(0, 0, 0), gDir = V(0, 0, 0);
  tickers.push((dt) => {
    if (!guardOn || !player.root.visible || hud.mode === 'bridge') { gk = 1; return; }
    gFrom.copy(player.root.position); gFrom.y += 1.3; gDir.copy(camNow.pos).sub(gFrom); const len = gDir.length(); if (len < 1) return; gDir.multiplyScalar(1 / len);
    camRay.set(gFrom, gDir); camRay.far = len; const h = camRay.intersectObjects(blockers, false)[0];
    const want = h ? Math.max(0.8, h.distance - 0.4) / len : 1;
    gk = want < gk ? want : Math.min(want, gk + dt * 2.5);
    if (gk < 0.999) { camera.position.copy(gFrom).addScaledVector(gDir, len * gk); camera.lookAt(camNow.look); }
  });
  // the open gap under the bridges is not left black: a soft mist far below, faint far lights, and a dim glow at the horizon
  const mistTex = wrapT(tex(makeCanvas(512, 512, (g, w, h) => { for (let k = 0; k < 46; k++) { const x = rnd() * w, y = rnd() * h, r = 30 + rnd() * 80;
    for (const [ox, oy] of [[0, 0], [w, 0], [-w, 0], [0, h], [0, -h]]) { const gr = g.createRadialGradient(x + ox, y + oy, 0, x + ox, y + oy, r); gr.addColorStop(0, 'rgba(255,255,255,.2)'); gr.addColorStop(1, 'rgba(255,255,255,0)'); g.fillStyle = gr; g.fillRect(x + ox - r, y + oy - r, 2 * r, 2 * r); } } })));
  mistTex.repeat.set(5, 5);
  const mist = new THREE.Mesh(new THREE.PlaneGeometry(320, 320), new THREE.MeshBasicMaterial({ map: mistTex, color: MISTC, transparent: true, opacity: MISTO, depthWrite: false, blending: THREE.AdditiveBlending, fog: false }));
  mist.rotation.x = -Math.PI / 2; mist.position.y = -4.6; scene.add(mist); tickers.push(() => { mistTex.offset.set(now * 0.003, now * 0.002); bridgeK += ((hud.mode === 'bridge' ? 1 : 0) - bridgeK) * 0.08; mist.material.opacity = MISTO * (Math.max(0.3 + 0.9 * overK, Math.min(1, 1 - (camera.position.y - 10) / 45)) + 0.7 * bridgeK); });
  const nearFloor = (x, z) => { if (Math.abs(x) > HALF - 3 || Math.abs(z) > HALF - 3) return false; for (const dx of [-1.5, 0, 1.5]) for (const dz of [-1.5, 0, 1.5]) if (okFloor[gi(x + dx, z + dz)]) return true; return false; };
  const FN = 240, fp = new Float32Array(FN * 3), fc = new Float32Array(FN * 3), c = new THREE.Color(); let n = 0;
  while (n < FN) { const x = (rnd() - 0.5) * 150, z = (rnd() - 0.5) * 150; if (nearFloor(x, z)) continue; fp.set([x, -4 + rnd() * 3.2, z], n * 3); c.set(['#ffd9a0', '#b4d8ff', '#ffb0cf', '#a8f0cf'][n % 4]); fc.set([c.r, c.g, c.b], n * 3); n++; }
  const fgeo = new THREE.BufferGeometry(); fgeo.setAttribute('position', new THREE.BufferAttribute(fp, 3)); fgeo.setAttribute('color', new THREE.BufferAttribute(fc, 3));
  const far = new THREE.Points(fgeo, new THREE.PointsMaterial({ map: glowTex, vertexColors: true, size: 0.9, transparent: true, opacity: 0.5, depthWrite: false, blending: THREE.AdditiveBlending, sizeAttenuation: true, fog: false })); far.frustumCulled = false; scene.add(far);
  const hz = new THREE.Mesh(new THREE.CylinderGeometry(170, 170, 70, 48, 1, true), new THREE.MeshBasicMaterial({ map: tex(makeCanvas(8, 256, (g, w, h) => { const gr = g.createLinearGradient(0, 0, 0, h); gr.addColorStop(0, 'rgba(255,255,255,0)'); gr.addColorStop(0.55, 'rgba(255,255,255,.5)'); gr.addColorStop(0.8, 'rgba(255,255,255,1)'); gr.addColorStop(1, 'rgba(255,255,255,.6)'); g.fillStyle = gr; g.fillRect(0, 0, w, h); })), color: '#2c2466', transparent: true, depthWrite: false, side: THREE.BackSide, fog: false }));
  hz.position.y = 20; scene.add(hz);
  // a warm lantern light outside the door at the walled end of each bridge, so the wall there is not dark (one light, moved to the door nearest the cube)
  const doorSpots = []; const lm = new THREE.MeshStandardMaterial({ color: '#ffd9a0', emissive: '#ffc070', emissiveIntensity: 1.1 });
  for (const a of ARMS) for (const [b, end] of [[a.br[0], 0], [a.br[1], 1], [a.br[2], 1]]) { const d0 = end ? b.p1 : b.p0, d1 = end ? b.p0 : b.p1, out = d1.clone().sub(d0).normalize(), side = V(-out.z, 0, out.x);
    doorSpots.push(d0.clone().addScaledVector(out, 1.5).add(V(0, 2.5, 0)));
    for (const sgn of [-1, 1]) { const ball = new THREE.Mesh(new THREE.SphereGeometry(0.17, 14, 10), lm); ball.position.copy(d0).addScaledVector(out, 0.32).addScaledVector(side, sgn * 1.45).add(V(0, 2.35, 0)); scene.add(ball); const hl = halo('#ffc98a', 1.5); hl.material.opacity = 0.5; hl.position.copy(ball.position); scene.add(hl); } }
  const doorLight = new THREE.PointLight(0xffd9a8, 0, 11, 1.2); scene.add(doorLight);
  tickers.push(() => { const q = player.root.position; let best = null, bd = 1e9; for (const sp of doorSpots) { const d = Math.hypot(sp.x - q.x, sp.z - q.z); if (d < bd) { bd = d; best = sp; } } doorLight.position.copy(best); doorLight.intensity = 34 * Math.max(0, Math.min(1, 1 - (bd - 3.5) / 5)); });
}
// run the whole script fast without drawing, and log every change of the words and numbers on screen (for checking before a long recording)
window.__dry = async (maxT = 3000, occEvery = 3) => {
  renderer.setAnimationLoop(null); noDraw = true;
  const mc = new MessageChannel(), tick = () => new Promise((r) => { mc.port1.onmessage = r; mc.port2.postMessage(0); });
  let done = false, err = null, t = 0, last = '', off = 0, n = 0; const log = [], occ = [], ray = new THREE.Raycaster(), solid = [];
  script().then(() => { done = true; }, (e) => { done = true; err = String(e && e.stack || e); });
  scene.updateMatrixWorld(true);
  const mine = new Set(); player.root.traverse((o) => mine.add(o));
  scene.traverse((o) => { if (o.isMesh && !mine.has(o)) solid.push(o); });
  while (!done && t < maxT) {
    step(1 / 20); t += 1 / 20; n++; await tick();
    const q = hud.fquiz, key = [hud.title, hud.caption, hud.moves, hud.gunas, hud.score, Math.round(hud.clock), hud.mode, hud.prompt, q ? q.result + ' / ' + q.sub : '', hud.newmove ? hud.newmove.name : '', hud.pre ? hud.pre.karma + ':' + hud.pre.tray.join(',') : '', hud.banner ? hud.banner[0] : '', hud.end ? 'end' : '', hud.black >= 1 ? 'BLACK' : ''].join(' | ');
    if (key !== last) { last = key; log.push(t.toFixed(2) + ' | ' + key); }
    const p = player.root.position; if (player.root.visible && !okFloor[gi(p.x, p.z)]) off++;
    if (n % occEvery === 0 && player.root.visible && !(hud.black > 0.5) && !hud.fquiz && !hud.pre && !hud.newmove && !hud.end) {   // is anything solid between the camera and the cube?
      scene.updateMatrixWorld(true); const to = p.clone().add(V(0, 0.75, 0)), d = to.clone().sub(camera.position), len = d.length(); ray.set(camera.position, d.normalize()); ray.far = len - 0.75; ray.near = 0.05;
      const h = ray.intersectObjects(solid, false).find((x) => x.object.visible && x.object.material && !Array.isArray(x.object.material) && x.object.material.visible !== false && !(x.object.material.transparent && (x.object.material.opacity < 0.6 || x.object.material.blending === THREE.AdditiveBlending)) && x.object.parent && x.object.parent.visible !== false);
      if (h) { const gp = h.object.geometry.parameters || {}; occ.push([+t.toFixed(2), hud.title, hud.mode, h.object.geometry.type, +(gp.width || gp.radiusTop || gp.radius || 0).toFixed(2), +(gp.height || 0).toFixed(2), +h.distance.toFixed(1), +len.toFixed(1)]); }
    }
  }
  noDraw = false;
  return { seconds: +t.toFixed(2), err, offFloor: off, marks: window.__marks, final: window.__final, occ, log };
};
// <<< FULL BLOCK
