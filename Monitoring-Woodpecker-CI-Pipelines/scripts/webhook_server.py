#!/usr/bin/env python3
import http.server
import socketserver
import json
from datetime import datetime

LOG_PATH = "/scripts/webhook.log"

class WebhookHandler(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        content_length = int(self.headers.get('Content-Length', 0))
        post_data = self.rfile.read(content_length)

        try:
            data = json.loads(post_data.decode('utf-8')) if post_data else {}
        except json.JSONDecodeError:
            data = {"raw": post_data.decode('utf-8', errors='replace')}

        timestamp = datetime.now().isoformat()
        log_entry = {
            "timestamp": timestamp,
            "path": self.path,
            "data": data
        }

        with open(LOG_PATH, 'a') as f:
            f.write(json.dumps(log_entry) + '\n')

        print(f"[{timestamp}] Webhook received: {self.path}")
        print(f"Data: {json.dumps(data, indent=2)}")

        self.send_response(200)
        self.send_header('Content-type', 'application/json')
        self.end_headers()
        self.wfile.write(json.dumps({"status": "received"}).encode())

    def do_GET(self):
        if self.path == '/health':
            self.send_response(200)
            self.send_header('Content-type', 'text/plain')
            self.end_headers()
            self.wfile.write(b'OK')
        else:
            self.send_response(404)
            self.end_headers()

    def log_message(self, format, *args):
        pass

if __name__ == "__main__":
    PORT = 8080
    with socketserver.TCPServer(("", PORT), WebhookHandler) as httpd:
        print(f"Webhook server running on port {PORT}")
        httpd.serve_forever()
