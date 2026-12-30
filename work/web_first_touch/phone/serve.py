# serve.py [port]: this folder for a phone on the same network, and what the page sends back into results.txt.
import http.server, os, sys, time
here = os.path.dirname(os.path.abspath(__file__))
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k): super().__init__(*a, directory=os.path.join(here, 'www'), **k)
    def end_headers(self): self.send_header('Cache-Control', 'no-store'); super().end_headers()
    def do_POST(self):
        if self.path != '/result': return self.send_error(404)
        n = min(int(self.headers.get('Content-Length', 0)), 20000); body = self.rfile.read(n).decode('utf-8', 'replace')
        with open(os.path.join(here, 'results.txt'), 'a') as f: f.write(time.strftime('%F %T') + '\n' + body + '\n\n')
        self.send_response(204); self.end_headers()
http.server.ThreadingHTTPServer(('0.0.0.0', int(sys.argv[1]) if len(sys.argv) > 1 else 9371), H).serve_forever()
