"""Capture the real Flutter web UI at phone size using local Chrome.

Run after `flutter build web --release`. Requires google-chrome and websocket-client.
"""

import base64
import functools
import http.server
import json
from pathlib import Path
import subprocess
import tempfile
import threading
import time
import urllib.request

import websocket


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "play-store/assets/phone-screenshots"


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *_args):
        pass


def command(ws, name, params=None):
    command.counter += 1
    ident = command.counter
    ws.send(json.dumps({"id": ident, "method": name, "params": params or {}}))
    while True:
        result = json.loads(ws.recv())
        if result.get("id") == ident:
            if "error" in result:
                raise RuntimeError(result["error"])
            return result.get("result", {})


command.counter = 0


def capture(ws, name):
    image = command(ws, "Page.captureScreenshot", {"format": "png", "fromSurface": True})
    (OUTPUT / name).write_bytes(base64.b64decode(image["data"]))


def tap(ws, x):
    for kind in ("mousePressed", "mouseReleased"):
        command(ws, "Input.dispatchMouseEvent", {
            "type": kind, "x": x, "y": 1835,
            "button": "left", "buttons": 1 if kind == "mousePressed" else 0,
            "clickCount": 1,
        })


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    handler = functools.partial(QuietHandler, directory=str(ROOT / "build/web"))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    with tempfile.TemporaryDirectory(prefix="deeppeep-chrome-") as profile:
        chrome = subprocess.Popen([
            "google-chrome", "--headless=new", "--no-sandbox",
            "--disable-dev-shm-usage", "--disable-gpu",
            "--remote-allow-origins=*", "--remote-debugging-port=0",
            f"--user-data-dir={profile}", "about:blank",
        ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            active_port = Path(profile) / "DevToolsActivePort"
            for _ in range(100):
                if active_port.exists():
                    break
                time.sleep(0.1)
            else:
                raise RuntimeError("Chrome DevTools did not start")
            port = active_port.read_text().splitlines()[0]
            tabs = json.load(urllib.request.urlopen(f"http://127.0.0.1:{port}/json"))
            tab = next(item for item in tabs if item["type"] == "page")
            ws = websocket.create_connection(tab["webSocketDebuggerUrl"], timeout=30)
            try:
                command(ws, "Page.enable")
                command(ws, "Emulation.setDeviceMetricsOverride", {
                    "width": 432, "height": 768, "deviceScaleFactor": 2.5,
                    "mobile": True,
                })
                command(ws, "Page.navigate", {
                    "url": f"http://127.0.0.1:{server.server_port}/",
                })
                time.sleep(8)
                capture(ws, "01-home.png")
                for x, filename in [
                    (420, "02-truth-or-dare.png"),
                    (670, "03-never-have-i-ever.png"),
                    (945, "04-this-or-that.png"),
                ]:
                    tap(ws, x)
                    time.sleep(2)
                    capture(ws, filename)
            finally:
                ws.close()
        finally:
            chrome.terminate()
            chrome.wait(timeout=10)
            server.shutdown()


if __name__ == "__main__":
    main()
