#!/usr/bin/env python3
"""Entrypoint for the standalone Logo Studio server inside asodya_ui/scripts/logo_studio."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

STUDIO_DIR = Path(__file__).resolve().parent
if str(STUDIO_DIR) not in sys.path:
    sys.path.insert(0, str(STUDIO_DIR))

from core.config import load_config
from dal.asset_exporter import AssetExporter
from dal.local_store import LocalLogoStore
from domain.studio_service import StudioService
from presentation.http_server import run_server


def main() -> None:
    parser = argparse.ArgumentParser(description="Start standalone Logo Studio server.")
    parser.add_argument("--host", default=None, help="Bind host (default: 192.168.1.103; forbids 0.0.0.0 and wg0).")
    parser.add_argument("--port", type=int, default=None, help="Bind port (default: 8780).")
    args = parser.parse_args()

    config = load_config(host=args.host, port=args.port)
    store = LocalLogoStore(config.sqlite_path, config.sql_export_path, config.json_export_path)
    exporter = AssetExporter(config.assets_dir)
    service = StudioService(store, exporter)
    run_server(config, service)


if __name__ == "__main__":
    main()
