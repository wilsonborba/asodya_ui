"""Exports official logos as SVG and multi-size PNG images into presentation/assets/logos/."""

from __future__ import annotations

import shutil
import subprocess
from pathlib import Path

from core import logger

PNG_SIZES = (512, 128, 48)


class AssetExporter:
    def __init__(self, assets_dir: Path) -> None:
        self.assets_dir = assets_dir
        self.rsvg = shutil.which("rsvg-convert")

    def export_official(self, app_slug: str, svg_text: str) -> dict[str, str]:
        self.assets_dir.mkdir(parents=True, exist_ok=True)
        svg_path = self.assets_dir / f"{app_slug}.svg"
        svg_path.write_text(svg_text, encoding="utf-8")
        exported: dict[str, str] = {"svg": str(svg_path)}

        if self.rsvg:
            for sz in PNG_SIZES:
                png_path = self.assets_dir / f"{app_slug}_{sz}.png"
                proc = subprocess.run(
                    [self.rsvg, "-w", str(sz), "-h", str(sz), str(svg_path), "-o", str(png_path)],
                    capture_output=True,
                    timeout=15,
                )
                if proc.returncode == 0 and png_path.exists():
                    exported[f"png_{sz}"] = str(png_path)
                else:
                    logger.warning("asset_exporter", f"rsvg-convert failed for {app_slug}_{sz}: {proc.stderr.decode('utf-8', 'ignore')}")
        return exported

    def remove_official(self, app_slug: str) -> None:
        for suffix in (".svg", "_512.png", "_128.png", "_48.png"):
            p = self.assets_dir / f"{app_slug}{suffix}"
            if p.exists():
                p.unlink()
