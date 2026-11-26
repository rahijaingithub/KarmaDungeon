"""Frame receiver for recording the prototypes.

Usage: python shot_server.py <output folder> [port]

A prototype page POSTs each frame as a JPEG data URL to http://127.0.0.1:<port>/<name>.jpg
and this script writes it into the output folder. Default port 8766.
"""
import base64, os, sys
from http.server import BaseHTTPRequestHandler, HTTPServer

OUT = sys.argv[1]
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8766
os.makedirs(OUT, exist_ok=True)


class H(BaseHTTPRequestHandler):
    def do_POST(self):
        data = self.rfile.read(int(self.headers['Content-Length'])).decode()
        name = self.path.strip('/').replace('/', '_').replace('\\', '_').replace('..', '')
        with open(os.path.join(OUT, name), 'wb') as f:
            f.write(base64.b64decode(data.split(',', 1)[1]))
        self.send_response(200); self.send_header('Access-Control-Allow-Origin', '*'); self.end_headers()

    def log_message(self, *a):
        pass


HTTPServer(('127.0.0.1', PORT), H).serve_forever()
