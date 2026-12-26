"""HTTP presentation layer for standalone Logo Studio (Rule 28 Option 2 envelope)."""

from __future__ import annotations

import http.server
import json
import mimetypes
from pathlib import Path
from typing import Any
from urllib.parse import urlparse

from core import logger
from core.config import ServerConfig
from domain.studio_service import StudioService


def make_handler(config: ServerConfig, service: StudioService) -> type[http.server.BaseHTTPRequestHandler]:
    web_root = config.web_dir.resolve()
    assets_root = config.assets_dir.parent.resolve()

    class LogoStudioHandler(http.server.BaseHTTPRequestHandler):
        protocol_version = "HTTP/1.1"

        def log_message(self, fmt: str, *args: Any) -> None:
            logger.info("http_server", f"{self.address_string()} {fmt % args}")

        def _send_envelope(self, status: int, code: str, text: str, data: Any = None) -> None:
            payload = {"message": {"code": code, "text": text}, "data": data}
            raw = json.dumps(payload, ensure_ascii=False).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(raw)))
            self.send_header("Cache-Control", "no-store")
            self.send_header("Connection", "close")
            self.end_headers()
            self.wfile.write(raw)

        def _send_file(self, path: Path, allowed_root: Path) -> None:
            resolved = path.resolve()
            if not resolved.is_file() or (allowed_root != resolved and allowed_root not in resolved.parents):
                self._send_envelope(404, "NOT_FOUND", "Requested file was not found.")
                return
            data = resolved.read_bytes()
            ctype, _ = mimetypes.guess_type(str(resolved))
            if not ctype:
                ctype = "application/octet-stream"
            if ctype.startswith("text/") or ctype in ("application/javascript", "application/json", "image/svg+xml"):
                ctype = f"{ctype}; charset=utf-8"
            self.send_response(200)
            self.send_header("Content-Type", ctype)
            self.send_header("Content-Length", str(len(data)))
            self.send_header("Cache-Control", "no-store")
            self.send_header("Connection", "close")
            self.end_headers()
            self.wfile.write(data)

        def do_GET(self) -> None:
            path = urlparse(self.path).path
            if path in ("/", "/index.html", "/logo-studio"):
                self._send_file(web_root / "index.html", web_root)
                return
            if path == "/api/v1/health":
                self._send_envelope(200, "OK", "Logo Studio server is healthy.", {"status": "ok"})
                return
            if path == "/api/v1/logos":
                self._send_envelope(200, "OK", "Loaded Logo Studio state.", service.get_state())
                return
            if path.startswith("/assets/"):
                rel = path[len("/assets/"):].lstrip("/")
                self._send_file(assets_root / rel, assets_root)
                return
            rel = path.lstrip("/")
            self._send_file(web_root / rel, web_root)

        def do_POST(self) -> None:
            path = urlparse(self.path).path
            if path != "/api/v1/logos":
                self._send_envelope(404, "NOT_FOUND", "Endpoint not found.")
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
                raw = self.rfile.read(length)
                payload = json.loads(raw.decode("utf-8"))
                saved = service.save_full_state(payload)
                self._send_envelope(200, "SAVED", "Saved logos to SQL, JSON, and image assets.", saved)
            except Exception as err:
                logger.error("http_server", f"POST /api/v1/logos failed: {err}")
                self._send_envelope(400, "INVALID_PAYLOAD", f"Failed to save logos: {err}")

    return LogoStudioHandler


def run_server(config: ServerConfig, service: StudioService) -> None:
    handler_cls = make_handler(config, service)
    server = http.server.ThreadingHTTPServer((config.host, config.port), handler_cls)
    logger.info("http_server", f"Logo Studio listening on http://{config.host}:{config.port}/")
    logger.info("http_server", f"SQL={config.sql_export_path} JSON={config.json_export_path} ASSETS={config.assets_dir}")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        logger.info("http_server", "Logo Studio stopped by user.")
    finally:
        server.server_close()
