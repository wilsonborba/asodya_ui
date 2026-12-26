"""SQLite + SQL dump + JSON persistence layer for Logo Studio."""

from __future__ import annotations

import datetime
import json
import sqlite3
from pathlib import Path
from typing import Any

SCHEMA_SQL = """
CREATE TABLE IF NOT EXISTS apps (
    slug TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    selected_candidate_id TEXT,
    updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS logo_candidates (
    id TEXT PRIMARY KEY,
    app_slug TEXT NOT NULL,
    recipe_json TEXT NOT NULL,
    svg TEXT NOT NULL,
    created_at TEXT NOT NULL,
    FOREIGN KEY (app_slug) REFERENCES apps(slug) ON DELETE CASCADE
);
"""


def _sql_quote(value: str | None) -> str:
    if value is None:
        return "NULL"
    return "'" + value.replace("'", "''") + "'"


class LocalLogoStore:
    def __init__(self, sqlite_path: Path, sql_export_path: Path, json_export_path: Path) -> None:
        self.sqlite_path = sqlite_path
        self.sql_export_path = sql_export_path
        self.json_export_path = json_export_path
        self.sqlite_path.parent.mkdir(parents=True, exist_ok=True)
        self._init_db()

    def _connect(self) -> sqlite3.Connection:
        conn = sqlite3.connect(self.sqlite_path)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys = ON;")
        return conn

    def _init_db(self) -> None:
        with self._connect() as conn:
            conn.executescript(SCHEMA_SQL)

    def load_state(self) -> dict[str, Any]:
        with self._connect() as conn:
            app_rows = conn.execute("SELECT slug, name, selected_candidate_id, updated_at FROM apps ORDER BY rowid ASC").fetchall()
            cand_rows = conn.execute("SELECT id, app_slug, recipe_json, svg, created_at FROM logo_candidates ORDER BY rowid ASC").fetchall()

        apps: dict[str, Any] = {}
        latest_ts: str | None = None
        for r in app_rows:
            apps[r["slug"]] = {
                "name": r["name"],
                "selected_id": r["selected_candidate_id"],
                "candidates": [],
            }
            if r["updated_at"] and (latest_ts is None or r["updated_at"] > latest_ts):
                latest_ts = r["updated_at"]

        for c in cand_rows:
            slug = c["app_slug"]
            if slug not in apps:
                continue
            apps[slug]["candidates"].append(
                {
                    "id": c["id"],
                    "cfg": json.loads(c["recipe_json"]),
                    "svg": c["svg"],
                    "created_at": c["created_at"],
                }
            )
        return {"updated_at": latest_ts, "apps": apps}

    def save_state(self, state: dict[str, Any], exported_assets: dict[str, dict[str, str]]) -> dict[str, Any]:
        now = datetime.datetime.now(datetime.timezone.utc).astimezone().isoformat(timespec="seconds")
        state["updated_at"] = now
        apps = state.get("apps") or {}

        with self._connect() as conn:
            conn.execute("DELETE FROM logo_candidates;")
            conn.execute("DELETE FROM apps;")
            for slug, entry in apps.items():
                conn.execute(
                    "INSERT INTO apps (slug, name, selected_candidate_id, updated_at) VALUES (?, ?, ?, ?);",
                    (slug, entry.get("name", slug), entry.get("selected_id"), now),
                )
                for cand in entry.get("candidates") or []:
                    conn.execute(
                        "INSERT INTO logo_candidates (id, app_slug, recipe_json, svg, created_at) VALUES (?, ?, ?, ?, ?);",
                        (
                            cand["id"],
                            slug,
                            json.dumps(cand["cfg"], ensure_ascii=False, sort_keys=True),
                            cand["svg"],
                            cand.get("created_at") or now,
                        ),
                    )

        self._write_sql_dump(apps, now)
        self._write_json_export(state, exported_assets)
        return state

    def _write_sql_dump(self, apps: dict[str, Any], updated_at: str) -> None:
        lines = [
            "-- Logo Studio deterministic SQL export",
            f"-- Updated at: {updated_at}",
            "BEGIN TRANSACTION;",
            SCHEMA_SQL.strip(),
            "DELETE FROM logo_candidates;",
            "DELETE FROM apps;",
        ]
        for slug, entry in apps.items():
            lines.append(
                "INSERT INTO apps (slug, name, selected_candidate_id, updated_at) VALUES ("
                f"{_sql_quote(slug)}, {_sql_quote(entry.get('name', slug))}, "
                f"{_sql_quote(entry.get('selected_id'))}, {_sql_quote(updated_at)});"
            )
            for cand in entry.get("candidates") or []:
                cfg_s = json.dumps(cand["cfg"], ensure_ascii=False, sort_keys=True)
                lines.append(
                    "INSERT INTO logo_candidates (id, app_slug, recipe_json, svg, created_at) VALUES ("
                    f"{_sql_quote(cand['id'])}, {_sql_quote(slug)}, {_sql_quote(cfg_s)}, "
                    f"{_sql_quote(cand['svg'])}, {_sql_quote(cand.get('created_at') or updated_at)});"
                )
        lines.append("COMMIT;")
        tmp = self.sql_export_path.with_suffix(".sql.tmp")
        tmp.write_text("\n".join(lines) + "\n", encoding="utf-8")
        tmp.replace(self.sql_export_path)

    def _write_json_export(self, state: dict[str, Any], exported_assets: dict[str, dict[str, str]]) -> None:
        payload = {
            "updated_at": state.get("updated_at"),
            "exported_assets": exported_assets,
            "apps": state.get("apps") or {},
        }
        tmp = self.json_export_path.with_suffix(".json.tmp")
        tmp.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        tmp.replace(self.json_export_path)
