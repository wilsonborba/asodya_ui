"""Business orchestration service for Logo Studio."""

from __future__ import annotations

import datetime
from typing import Any

from core import logger
from core.config import DEFAULT_APPS, PALETTE
from dal.asset_exporter import AssetExporter
from dal.local_store import LocalLogoStore
from domain.models import LogoRecipe, sanitize_slug
from domain.svg_engine import render_svg


class StudioService:
    def __init__(self, store: LocalLogoStore, exporter: AssetExporter) -> None:
        self.store = store
        self.exporter = exporter
        self._ensure_seeded()

    def _default_candidates(self, app_def: dict[str, Any]) -> list[dict[str, Any]]:
        now = datetime.datetime.now(datetime.timezone.utc).astimezone().isoformat(timespec="seconds")
        brand = app_def["bg2"] if app_def["bg1"] == "#0D0F14" else app_def["bg1"]
        sym_part_b = "#0D0F14" if app_def["bg1"] == "#65E800" else "#FFFFFF"
        presets = [
            LogoRecipe(
                shape="squircle", bgCut="solid", bg1=app_def["bg1"], bg2=app_def["bg2"],
                letterOn=True, letter=app_def["letter"], letterStyle="geo_blocks", letterPos="center",
                letterScale=100, lFg=app_def["fg"], lAcc=app_def["acc"], symOn=False, symbol=app_def["symbol"],
            ),
            LogoRecipe(
                shape="squircle", bgCut="solid", bg1="#0D0F14", bg2=brand,
                letterOn=False, letter=app_def["letter"], symOn=True, symbol=app_def["symbol"],
                symPos="center", symScale=100, sPartA=brand, sPartB=sym_part_b,
            ),
            LogoRecipe(
                shape="straight_l", bgCut="stripe_l", bg1="#0D0F14", bg2=brand,
                letterOn=True, letter=app_def["code2"], letterStyle="geo_blocks", letterPos="bl",
                letterScale=76, lFg="#FFFFFF", lAcc=app_def["acc"], symOn=True, symbol=app_def["symbol"],
                symPos="tr", symScale=36, sPartA=brand, sPartB="#FFFFFF",
            ),
        ]
        return [
            {
                "id": f"{app_def['id']}_seed_{idx + 1}",
                "cfg": rec.to_dict(),
                "svg": render_svg(rec),
                "created_at": now,
            }
            for idx, rec in enumerate(presets)
        ]

    def _ensure_seeded(self) -> None:
        state = self.store.load_state()
        apps = state.get("apps") or {}
        changed = False
        for app_def in DEFAULT_APPS:
            if app_def["id"] not in apps:
                apps[app_def["id"]] = {
                    "name": app_def["name"],
                    "selected_id": None,
                    "candidates": self._default_candidates(app_def),
                }
                changed = True
        if changed:
            state["apps"] = apps
            self.save_full_state(state)
            logger.info("studio_service", f"Seeded {len(apps)} default apps into SQL, JSON, and SQLite.")

    def get_state(self) -> dict[str, Any]:
        state = self.store.load_state()
        return {
            "updated_at": state.get("updated_at"),
            "palette": PALETTE,
            "outputs": {
                "sql": str(self.store.sql_export_path),
                "json": str(self.store.json_export_path),
                "assets_dir": str(self.exporter.assets_dir),
            },
            "apps": state.get("apps") or {},
        }

    def save_full_state(self, raw_payload: dict[str, Any]) -> dict[str, Any]:
        raw_apps = raw_payload.get("apps") or {}
        defaults_by_id = {d["id"]: d for d in DEFAULT_APPS}
        clean_apps: dict[str, Any] = {}
        exported_assets: dict[str, dict[str, str]] = {}

        for raw_slug, raw_entry in raw_apps.items():
            slug = sanitize_slug(raw_slug)
            if not slug or not isinstance(raw_entry, dict):
                continue
            fb = defaults_by_id.get(slug, {})
            name = str(raw_entry.get("name") or fb.get("name") or slug.capitalize()).strip()[:40]
            clean_cands: list[dict[str, Any]] = []
            valid_ids: set[str] = set()
            for cand in raw_entry.get("candidates") or []:
                if not isinstance(cand, dict) or not cand.get("id"):
                    continue
                cid = str(cand["id"])
                recipe = LogoRecipe.from_dict(cand.get("cfg"), fb)
                svg = render_svg(recipe)
                clean_cands.append(
                    {
                        "id": cid,
                        "cfg": recipe.to_dict(),
                        "svg": svg,
                        "created_at": str(cand.get("created_at") or ""),
                    }
                )
                valid_ids.add(cid)

            sel_id = raw_entry.get("selected_id")
            if sel_id not in valid_ids:
                sel_id = None

            clean_apps[slug] = {
                "name": name,
                "selected_id": sel_id,
                "candidates": clean_cands,
            }

            if sel_id:
                winner = next((c for c in clean_cands if c["id"] == sel_id), None)
                if winner:
                    exported_assets[slug] = self.exporter.export_official(slug, winner["svg"])
            else:
                self.exporter.remove_official(slug)

        saved = self.store.save_state({"apps": clean_apps}, exported_assets)
        logger.info(
            "studio_service",
            f"Saved {len(clean_apps)} apps ({len(exported_assets)} official exported to SQL, JSON, SVG/PNG).",
        )
        return {
            "updated_at": saved.get("updated_at"),
            "exported_assets": exported_assets,
            "outputs": {
                "sql": str(self.store.sql_export_path),
                "json": str(self.store.json_export_path),
                "assets_dir": str(self.exporter.assets_dir),
            },
            "apps": saved.get("apps") or {},
        }
