"""Configuration and network-isolation rules for Logo Studio."""

from __future__ import annotations

import ipaddress
import os
from dataclasses import dataclass
from pathlib import Path

STUDIO_DIR = Path(__file__).resolve().parent.parent
SCRIPTS_DIR = STUDIO_DIR.parent
REPO_ROOT = SCRIPTS_DIR.parent

DATA_DIR = STUDIO_DIR / "dal" / "data"
SQLITE_PATH = DATA_DIR / "logos.db"
SQL_EXPORT_PATH = DATA_DIR / "logos.sql"
JSON_EXPORT_PATH = DATA_DIR / "logos.json"

WEB_DIR = STUDIO_DIR / "presentation" / "web"
ASSETS_DIR = STUDIO_DIR / "presentation" / "assets" / "logos"
HUB_MARK_PATH = STUDIO_DIR / "presentation" / "assets" / "hub_mark.png"

FORBIDDEN_HOSTS = {"0.0.0.0", "::", "10.8.0.22"}

PALETTE = [
    {"hex": "#0D0F14", "label": "Obsidian"},
    {"hex": "#1B1F2C", "label": "Deep Slate"},
    {"hex": "#8C52FF", "label": "Purple"},
    {"hex": "#0EA5E9", "label": "Sky Cyan"},
    {"hex": "#22D3EE", "label": "Bright Cyan"},
    {"hex": "#65E800", "label": "Lime"},
    {"hex": "#FFFFFF", "label": "White"},
]

DEFAULT_APPS = [
    {"id": "tasks", "name": "Tasks", "letter": "T", "code2": "TS", "symbol": "check", "bg1": "#8C52FF", "bg2": "#22D3EE", "fg": "#FFFFFF", "acc": "#22D3EE"},
    {"id": "annotations", "name": "Annotations", "letter": "A", "code2": "AN", "symbol": "page", "bg1": "#0EA5E9", "bg2": "#8C52FF", "fg": "#FFFFFF", "acc": "#8C52FF"},
    {"id": "certifications", "name": "Certifications", "letter": "C", "code2": "CE", "symbol": "shield", "bg1": "#65E800", "bg2": "#0D0F14", "fg": "#0D0F14", "acc": "#22D3EE"},
    {"id": "cortex", "name": "Cortex", "letter": "X", "code2": "CX", "symbol": "spark", "bg1": "#0D0F14", "bg2": "#8C52FF", "fg": "#FFFFFF", "acc": "#22D3EE"},
    {"id": "reports", "name": "Reports", "letter": "R", "code2": "RP", "symbol": "bars", "bg1": "#0D0F14", "bg2": "#65E800", "fg": "#65E800", "acc": "#8C52FF"},
    {"id": "parallax", "name": "Parallax", "letter": "P", "code2": "PX", "symbol": "layers", "bg1": "#0D0F14", "bg2": "#0EA5E9", "fg": "#22D3EE", "acc": "#65E800"},
    {"id": "oryzelo", "name": "Oryzelo", "letter": "O", "code2": "OZ", "symbol": "wave", "bg1": "#1B1F2C", "bg2": "#65E800", "fg": "#FFFFFF", "acc": "#8C52FF"},
]


@dataclass(frozen=True)
class ServerConfig:
    host: str
    port: int
    data_dir: Path = DATA_DIR
    sqlite_path: Path = SQLITE_PATH
    sql_export_path: Path = SQL_EXPORT_PATH
    json_export_path: Path = JSON_EXPORT_PATH
    assets_dir: Path = ASSETS_DIR
    web_dir: Path = WEB_DIR


def validate_host(host: str) -> str:
    clean = host.strip()
    if clean in FORBIDDEN_HOSTS:
        raise ValueError(
            f"Refusing to bind Logo Studio to forbidden address '{clean}'. "
            "Use 127.0.0.1 or a private LAN IP such as 192.168.1.103."
        )
    try:
        ip = ipaddress.ip_address(clean)
        if ip in ipaddress.ip_network("10.8.0.0/24"):
            raise ValueError(f"Refusing to bind Logo Studio to work WireGuard subnet '{clean}'.")
    except ValueError as err:
        if "Refusing" in str(err):
            raise
    return clean


def load_config(host: str | None = None, port: int | None = None) -> ServerConfig:
    resolved_host = validate_host(host or os.environ.get("LOGO_STUDIO_HOST", "192.168.1.103"))
    resolved_port = int(port or os.environ.get("LOGO_STUDIO_PORT", "8780"))
    return ServerConfig(host=resolved_host, port=resolved_port)
