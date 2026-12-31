"""Тестовая радиостанция для CI: ICY-поток MP3/AAC с названием песни, в реальном времени."""
import http.server, os, socketserver, time
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'audio')
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): print(self.path, self.headers.get('User-Agent'), flush=True)
    def do_GET(self):
        f = {'/live.mp3': ('tone.mp3', 'audio/mpeg'), '/live.aac': ('tone.aac', 'audio/aacp')}.get(self.path)
        if not f: return self.send_error(404)
        data = open(os.path.join(D, f[0]), 'rb').read()
        icy = self.headers.get('Icy-MetaData') == '1'
        self.send_response(200); self.send_header('Content-Type', f[1])
        if icy: self.send_header('icy-metaint', '8000')
        self.end_headers(); self.log_message()
        pos, n, t0 = 0, 0, time.time()
        meta = "StreamTitle='YAi Test - Проверка';".encode(); meta += b'\0' * (-len(meta) % 16)
        try:
            while True:
                chunk = b''
                while len(chunk) < 8000:
                    take = data[pos:pos + 8000 - len(chunk)]; chunk += take; pos = (pos + len(take)) % len(data)
                self.wfile.write(chunk)
                if icy: self.wfile.write(bytes([len(meta) // 16]) + meta if n % 5 == 0 else b'\0')
                n += 1
                ahead = n * 8000 / 12000 - 4 - (time.time() - t0)  # 96 кбит/с, запас 4 с
                if ahead > 0: time.sleep(ahead)
        except (BrokenPipeError, ConnectionResetError): pass
class S(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    def server_bind(self): # без поиска имени машины: на macOS он может длиться минуту
        socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = self.server_address
S(('127.0.0.1', 8765), H).serve_forever()
