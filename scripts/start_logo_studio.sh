#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST="${LOGO_STUDIO_HOST:-192.168.1.103}"
PORT="${LOGO_STUDIO_PORT:-8780}"

exec python3 "${SCRIPT_DIR}/logo_studio/main.py" --host "${HOST}" --port "${PORT}" "$@"
