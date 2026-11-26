"""Builds dungeon_walkthrough/index.html with the ?full=1 mode.

Always starts from the untouched copy of the page (ORIG) and applies the same edits, so it can be run again
after full_block.js is changed.  Usage: python patch_full.py <path to the untouched index.html>
"""
import io, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
ORIG = sys.argv[1]
OUT = os.path.join(ROOT, 'dungeon_walkthrough', 'index.html')
START = os.path.join(ROOT, 'start_screens', 'index.html')

src = io.open(ORIG, encoding='utf-8').read()
block = io.open(os.path.join(HERE, 'full_block.js'), encoding='utf-8').read()
ss = io.open(START, encoding='utf-8').read().split('\n')


def grab(first, last, starts):
    """lines first..last (1-based) of the start screens page; the first line must start as expected"""
    assert ss[first - 1].startswith(starts), (first, ss[first - 1][:60])
    return '\n'.join('  ' + l for l in ss[first - 1:last])


ported = '\n'.join([
    grab(25, 26, 'function rr('), grab(32, 41, 'function cube('), grab(42, 49, 'function karma('), grab(50, 50, 'function star('),
    grab(54, 54, 'function lum('), grab(55, 58, 'function lamp('), grab(59, 59, 'function lampRow('), grab(101, 125, 'function jelly('),
    grab(159, 159, 'function floorLine('), grab(160, 173, 'function rockScene('), grab(174, 181, 'function stickyScene('),
])
assert '/*PORTED*/' in block
ported = ported.replace("function cube(x, y, s, col = '#ffb81f',", "function cube(x, y, s, col = KID,")   # the child's cube is Sky in the full run
assert "col = KID" in ported or "col = '#6fb8ff'" in ported
block = block.replace('/*PORTED*/', '// copied from start_screens/index.html\n' + ported.lstrip())


def rep(old, new, count=1):
    global src
    assert src.count(old) == count, (old[:70], src.count(old))
    src = src.replace(old, new)


# 1. a fixed picture size while recording the full run
rep("function resize() { renderer.setSize(innerWidth, innerHeight); camera.aspect = innerWidth / Math.max(1, innerHeight); camera.updateProjectionMatrix(); }",
    "const FIXED = (() => { const q = new URLSearchParams(location.search); return q.has('full') && (q.has('auto') || q.has('rec') || q.has('noauto')); })();   // recording the full run: a fixed 960x540 picture, whatever the window does\n"
    "const VW = () => (FIXED ? 960 : innerWidth), VH = () => (FIXED ? 540 : innerHeight);\n"
    "function resize() { renderer.setSize(VW(), VH()); camera.aspect = VW() / Math.max(1, VH()); camera.updateProjectionMatrix(); }")
# 2. the flags
rep("const RICH = new URLSearchParams(location.search).has('rich');",
    "const FULL = new URLSearchParams(location.search).has('full');   // ?full = the whole run in the close camera and the rich look\n"
    "const RICH = FULL || new URLSearchParams(location.search).has('rich');")
rep("const CAM = HAND || new URLSearchParams(location.search).has('cam') || new URLSearchParams(location.search).has('title');",
    "const CAM = FULL || HAND || new URLSearchParams(location.search).has('cam') || new URLSearchParams(location.search).has('title');")
# 3. the full run has its own guard against things between the camera and the cube
rep("if (CAM && !TITLE && wallMesh) {       // never let a wall", "if (CAM && !TITLE && wallMesh && !FULL) {       // never let a wall")
# 4. the block and the script switch
rep("const script = () => (TITLE ? runTitle()", block + "\nconst script = () => (FULL ? runFull() : TITLE ? runTitle()")
# 5. the glow pass follows the fixed size
rep("composer = new EffectComposer(renderer, new THREE.WebGLRenderTarget(innerWidth, innerHeight, {", "composer = new EffectComposer(renderer, new THREE.WebGLRenderTarget(VW(), VH(), {")
rep("new UnrealBloomPass(new THREE.Vector2(innerWidth, innerHeight), 0.22, 0.6, 1.0)", "new UnrealBloomPass(new THREE.Vector2(VW(), VH()), 0.22, 0.6, 1.0)")
rep("addEventListener('resize', () => composer.setSize(innerWidth, innerHeight));", "addEventListener('resize', () => composer.setSize(VW(), VH()));")
# 6. a dry run steps the clock without drawing
rep("  if (composer) composer.render(); else renderer.render(scene, camera);\n}", "  if (noDraw) return;\n  if (composer) composer.render(); else renderer.render(scene, camera);\n}")
# 7. the overlay
rep("  if (hud.black > 0) { g.fillStyle = `rgba(8,10,20,${hud.black})`; g.fillRect(0, 0, w, h); }",
    "  if (FULL) UI.draw(g, w, h);\n  if (hud.black > 0) { g.fillStyle = FULL ? `rgba(0,0,0,${hud.black})` : `rgba(8,10,20,${hud.black})`; g.fillRect(0, 0, w, h); }")
# 8. recording: own port, five digit names and no low frame cap for the full run, marks with frame numbers
rep("const post = (name, c) => fetch(`http://127.0.0.1:8766/${name}.jpg`, { method: 'POST', mode: 'no-cors', body: c.toDataURL('image/jpeg', 0.88) });",
    "const PORT = Q.get('port') || '8766';\n"
    "const send = async (path, body) => { for (let k = 0; ; k++) { try { return await fetch(`http://127.0.0.1:${PORT}/${path}`, { method: 'POST', mode: 'no-cors', body }); } catch (e) { if (!FULL || k > 20) throw e; await new Promise((r) => setTimeout(r, 300)); } } };\n"
    "const post = (name, c) => send(`${name}.jpg`, c.toDataURL('image/jpeg', 0.88));")
rep("  while (tail < 0.5 && n < 6000) {\n    step(1 / fps); if (done) tail += 1 / fps;",
    "  while (tail < 0.5 && n < (FULL ? 40000 : 6000)) {\n    window.__frame = n; step(1 / fps); if (done) tail += 1 / fps;")
rep("    await post(`walk_${String(n).padStart(4, '0')}`, c); n++;\n  }\n  return { frames: n, err, marks: window.__marks };",
    "    await post(FULL ? `run_${String(n).padStart(5, '0')}` : `walk_${String(n).padStart(4, '0')}`, c); n++;\n  }\n"
    "  if (FULL) await send('run_result.json', 'data:application/json;base64,' + btoa(unescape(encodeURIComponent(JSON.stringify({ frames: n, err, marks: window.__marks, final: window.__final })))));\n"
    "  return { frames: n, err, marks: window.__marks };")
# 9. stills from the full run: the clock runs without drawing between the wanted moments
rep("  while (!done && left.length && t < 400) {\n    step(1 / 20); t += 1 / 20; await Promise.resolve();\n"
    "    if (t >= left[0]) { g.drawImage(renderer.domElement, 0, 0, w, h); overlay(g, w, h); await post(`${window.__pfx || 'probe'}_${String(Math.round(left.shift())).padStart(3, '0')}`, c); }",
    "  const mc = new MessageChannel(), tick = () => new Promise((r) => { mc.port1.onmessage = r; mc.port2.postMessage(0); });\n"
    "  while (!done && left.length && t < (FULL ? 3000 : 400)) {\n    noDraw = FULL && t + 1 / 20 < left[0]; step(1 / 20); t += 1 / 20; await (FULL ? tick() : Promise.resolve());\n"
    "    if (t >= left[0]) { g.drawImage(renderer.domElement, 0, 0, w, h); overlay(g, w, h); await post(`${window.__pfx || 'probe'}_${FULL ? String(Math.round(left.shift() * 10)).padStart(5, '0') : String(Math.round(left.shift())).padStart(3, '0')}`, c); }")
# 10. the map: in the full run a dot room's light dims in stages, one for each of its moves the child holds
rep("const c = P(a, DOT.u, DOT.v); g.fillStyle = '#3ecf6e'; g.beginPath(); g.arc(mx(c.x), my(c.z), DOT.r * S, 0, 7); g.fill();",
    "const c = P(a, DOT.u, DOT.v); if (FULL) dotLight(g, a, mx(c.x), my(c.z), DOT.r * S); else { g.fillStyle = '#3ecf6e'; g.beginPath(); g.arc(mx(c.x), my(c.z), DOT.r * S, 0, 7); g.fill(); }")
rep("g.save(); g.translate(mx(q.x), my(q.z)); g.rotate(Math.atan2(Math.cos(r), Math.sin(r)) + Math.PI / 2);",
    "g.save(); g.translate(mx(q.x), my(q.z)); g.rotate(Math.atan2(Math.cos(r), Math.sin(r)) + Math.PI / 2); if (FULL && hud.title.endsWith('Quiz Room')) g.scale(0.6, 0.6);   // smaller inside a dot room, so the room's light stays in view")
# 11. the child's cube is Sky in the full run (the 3D cube and the map marker)
rep("const player = makeCube('#ffb81f', false);", "const player = makeCube(FULL ? '#6fb8ff' : '#ffb81f', false);")
rep("g.closePath(); g.fillStyle = '#ffd23f'; g.fill(); g.lineWidth = 2; g.strokeStyle = '#10131f'; g.stroke(); g.restore();", "g.closePath(); g.fillStyle = FULL ? '#6fb8ff' : '#ffd23f'; g.fill(); g.lineWidth = 2; g.strokeStyle = '#10131f'; g.stroke(); g.restore();")
rep("else if (!Q.has('rec')) { const clock", "else if (!Q.has('rec') && !Q.has('noauto')) { const clock")

io.open(OUT, 'w', encoding='utf-8', newline='\n').write(src)
print('written', OUT, len(src))
