#!/usr/bin/env python3
import http.server
import socketserver
import os
import signal
import sys

os.chdir('/home/user/flutter_app/build/web')

class CORSHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('X-Frame-Options', 'ALLOWALL')
        self.send_header('Content-Security-Policy', 'frame-ancestors *')
        super().end_headers()
    
    def log_message(self, format, *args):
        pass  # Suppress logging for stability

PORT = 5060
socketserver.TCPServer.allow_reuse_address = True

with socketserver.TCPServer(('0.0.0.0', PORT), CORSHandler) as httpd:
    print(f'Server running on port {PORT}', flush=True)
    httpd.serve_forever()
