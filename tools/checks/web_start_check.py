"""Start the web version in a real browser and check it reaches its first page.

Why: on 2026-12-05 the link showed only a grey screen in a fresh browser (owner:
"The game opens in chrome but not on Brave."). A script error at start stopped the
game before the title page, and no test caught it, because the tests run the code
outside a browser. This check opens a test (debug) web build in headless Chrome,
which prints script errors to the browser console, and fails on any script error or
if the page it expects never appears.

usage: python3 web_start_check.py BUILD_DIR BROWSER_EXE
It opens the plain link (expects the title page) and the link with ?dev (expects
the build-step pages). The game prints KD_START_OK only in test builds.
"""
import functools
import http.server
import os
import subprocess
import sys
import tempfile
import threading
import time

build_dir, browser = sys.argv[1], sys.argv[2]
PORT = 8799
WAIT = 60  # seconds a slow GitHub machine gets to reach the first page


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


server = http.server.ThreadingHTTPServer(("127.0.0.1", PORT), functools.partial(Quiet, directory=build_dir))
threading.Thread(target=server.serve_forever, daemon=True).start()


def run(query, expect):
    prof = tempfile.mkdtemp()  # a fresh browser with no saved game, like a new child
    cmd = [browser, "--headless=new", "--no-sandbox", "--no-first-run", f"--user-data-dir={prof}",
           "--enable-logging=stderr", "--v=0", "--use-angle=swiftshader", "--enable-unsafe-swiftshader",
           "--window-size=1280,720", f"http://127.0.0.1:{PORT}/index.html{query}"]
    proc = subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True, errors="replace")
    lines = []
    found = False
    end = time.time() + WAIT

    def read():
        for line in proc.stderr:
            lines.append(line.rstrip())

    threading.Thread(target=read, daemon=True).start()
    while time.time() < end:
        if any(expect in s for s in lines) or any("SCRIPT ERROR" in s for s in lines):
            time.sleep(2)  # let any following error lines arrive
            break
        time.sleep(0.5)
    proc.kill()
    console = [s for s in lines if "CONSOLE" in s]
    errors = [s for s in console if "SCRIPT ERROR" in s or "USER ERROR" in s or ":ERROR:CONSOLE" in s]
    found = any(expect in s for s in console)
    print(f"--- index.html{query}: {'reached ' + expect if found else 'did NOT reach ' + expect}")
    for s in console:
        print("   ", s[-220:])
    return found and not errors


ok = run("", "KD_START_OK title")
ok = run("?dev", "KD_START_OK hub") and ok
server.shutdown()
if not ok:
    print("FAIL: the web version did not start cleanly in a fresh browser.")
    sys.exit(1)
print("OK: the web version starts in a fresh browser, plain link and ?dev.")
