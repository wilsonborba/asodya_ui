"""Structured RFC 3339 logger for Logo Studio."""

from __future__ import annotations

import datetime
import sys


def _log(level: str, module: str, message: str) -> None:
    ts = datetime.datetime.now(datetime.timezone.utc).astimezone().isoformat(timespec="seconds")
    stream = sys.stderr if level in ("WARNING", "ERROR") else sys.stdout
    print(f"{ts} {level} logo_studio {module} {message}", file=stream, flush=True)


def info(module: str, message: str) -> None:
    _log("INFO", module, message)


def warning(module: str, message: str) -> None:
    _log("WARNING", module, message)


def error(module: str, message: str) -> None:
    _log("ERROR", module, message)
