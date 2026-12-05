"""The security check of TECHNICAL_DESIGN.md 7.6, the parts a script can do.

1. Nothing secret in the repository: no tracked file looks like a key, password,
   token or signing file, and no such file name appears anywhere in git history.
2. The game talks to no one: every place the game code reaches outside itself
   (HTTP requests, opening addresses, browser script) is listed for a person to read.
3. Saves are read as plain data: no script or resource is ever loaded from user://.
4. Only what is needed is shipped: the test add-on, tests and builder's tools are left
   out of every export preset.
Items 5 to 8 (licences on the page, the GitHub account, shared computer, https) are
for a person. Exit code 0 means nothing failed. Run: python tools/checks/security_check.py
"""
import io, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
fails, notes = [], []


def git(*a):
    return subprocess.run(['git', '-C', ROOT] + list(a), capture_output=True, text=True).stdout


# 1. secrets
bad_names = re.compile(r'(\.pem|\.p12|\.pfx|\.keystore|\.jks|id_rsa|export_credentials\.cfg|\.env)$', re.I)
for f in git('ls-files').splitlines():
    if bad_names.search(f):
        fails.append('tracked file looks secret: ' + f)
for f in set(git('log', '--all', '--name-only', '--pretty=format:').splitlines()):
    if f and bad_names.search(f):
        fails.append('a secret-looking file is in git history: ' + f)
secret_text = re.compile(r'(api[_-]?key|secret[_-]?key|password\s*=|BEGIN (RSA|OPENSSH|PRIVATE) KEY|ghp_[A-Za-z0-9]{20,}|github_pat_)', re.I)
for f in git('ls-files').splitlines():
    if f.startswith(('docs/', 'prototypes/')) or not f.endswith(('.gd', '.cfg', '.json', '.yml', '.py', '.sh', '.godot', '.md', '.txt', '.tscn')):
        continue
    try:
        text = io.open(os.path.join(ROOT, f), encoding='utf-8').read()
    except Exception:
        continue
    for m in secret_text.finditer(text):
        line = text[:m.start()].count('\n') + 1
        if 'security_check.py' not in f:
            fails.append('secret-looking text in %s line %d' % (f, line))

# 2. reaching out
outward = re.compile(r'(HTTPRequest|HTTPClient|StreamPeerTCP|PacketPeerUDP|WebSocket|OS\.shell_open|JavaScriptBridge\.eval|fetch\(|XMLHttpRequest)')
for dp, _, fs in os.walk(os.path.join(ROOT, 'game')):
    if 'addons' in dp or '.godot' in dp:
        continue
    for fn in fs:
        if fn.endswith('.gd'):
            p = os.path.join(dp, fn)
            for i, l in enumerate(io.open(p, encoding='utf-8').read().splitlines(), 1):
                if outward.search(l):
                    notes.append('%s:%d  %s' % (os.path.relpath(p, ROOT), i, l.strip()))

# 3. saves are plain data
for dp, _, fs in os.walk(os.path.join(ROOT, 'game')):
    if 'addons' in dp or '.godot' in dp or 'tests' in dp:
        continue
    for fn in fs:
        if fn.endswith('.gd'):
            text = io.open(os.path.join(dp, fn), encoding='utf-8').read()
            if re.search(r'(load|ResourceLoader\.load)\(\s*"user://', text):
                fails.append('a resource is loaded from user:// in ' + fn)

# 4. shipped
presets = io.open(os.path.join(ROOT, 'game', 'export_presets.cfg'), encoding='utf-8').read()
for block in re.findall(r'exclude_filter="([^"]*)"', presets):
    for need in ('addons/gut/*', 'tests/*', 'dev/*'):
        if need not in block:
            fails.append('an export preset does not leave out ' + need)

print('Places where the game reaches outside itself (read each):')
for n in notes:
    print('  ' + n)
for f in fails:
    print('FAIL: ' + f)
print('%d failures.' % len(fails))
sys.exit(1 if fails else 0)
