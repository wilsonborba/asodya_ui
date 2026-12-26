"""Domain models and recipe validation for Logo Studio."""

from __future__ import annotations

import re
import unicodedata
from dataclasses import asdict, dataclass
from typing import Any

VALID_SHAPES = {"squircle", "asym", "straight_l", "rounded", "circle"}
VALID_BG_CUTS = {
    "solid",
    "diag",
    "diag_alt",
    "corner_tr",
    "corner_bl",
    "stripe_l",
    "stripe_b",
    "split_v",
    "frame",
    "ring",
}
VALID_LETTER_STYLES = {"geo_blocks", "clean_bar"}
VALID_LETTER_POS = {"center", "bl", "bottom", "left", "top"}
VALID_SYM_POS = {"center", "tr", "tl", "top", "br", "bl", "right", "left", "bottom"}
VALID_STACK = {"letters_top", "icon_top"}
HEX_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")


def _clean_hex(value: Any, fallback: str) -> str:
    s = str(value or "").strip()
    return s.upper() if HEX_RE.match(s) else fallback


def _clamp_int(value: Any, lo: int, hi: int, fallback: int) -> int:
    try:
        n = int(round(float(value)))
    except Exception:
        return fallback
    return max(lo, min(hi, n))


def sanitize_slug(raw: str) -> str:
    return re.sub(r"[^a-z0-9_-]", "", str(raw or "").strip().lower())


def split_graphemes(raw: Any, max_count: int = 3) -> list[str]:
    clean = re.sub(r"[\x00-\x1f\x7f]", "", str(raw or ""))
    clusters: list[str] = []
    for ch in clean:
        cat = unicodedata.category(ch)
        if clusters and cat in ("Mn", "Mc", "Me"):
            clusters[-1] += ch
        else:
            clusters.append(ch)
    return clusters[:max_count]


@dataclass
class LogoRecipe:
    shape: str = "squircle"
    bgCut: str = "solid"
    bg1: str = "#8C52FF"
    bg2: str = "#22D3EE"
    letterOn: bool = True
    letter: str = "T"
    letterStyle: str = "geo_blocks"
    letterBar: bool = False
    letterPos: str = "center"
    letterScale: int = 100
    lFg: str = "#FFFFFF"
    lAcc: str = "#22D3EE"
    symOn: bool = False
    symbol: str = "check"
    symPos: str = "center"
    symScale: int = 100
    symRot: int = 0
    sPartA: str = "#FFFFFF"
    sPartB: str = "#22D3EE"
    stackOrder: str = "letters_top"

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)

    @classmethod
    def from_dict(cls, raw: dict[str, Any] | None, fallback: dict[str, Any] | None = None) -> "LogoRecipe":
        fb = fallback or {}
        d = raw or {}
        letter_raw = str(d.get("letter", fb.get("letter", "A")) or "")
        letter_clean = "".join(split_graphemes(letter_raw, 3))
        return cls(
            shape=d.get("shape") if d.get("shape") in VALID_SHAPES else "squircle",
            bgCut=d.get("bgCut") if d.get("bgCut") in VALID_BG_CUTS else "solid",
            bg1=_clean_hex(d.get("bg1"), fb.get("bg1", "#8C52FF")),
            bg2=_clean_hex(d.get("bg2"), fb.get("bg2", "#22D3EE")),
            letterOn=bool(d.get("letterOn", True)),
            letter=letter_clean,
            letterStyle=d.get("letterStyle") if d.get("letterStyle") in VALID_LETTER_STYLES else "geo_blocks",
            letterBar=bool(d.get("letterBar", False)),
            letterPos=d.get("letterPos") if d.get("letterPos") in VALID_LETTER_POS else "center",
            letterScale=_clamp_int(d.get("letterScale"), 45, 120, 100),
            lFg=_clean_hex(d.get("lFg"), fb.get("fg", "#FFFFFF")),
            lAcc=_clean_hex(d.get("lAcc"), fb.get("acc", "#22D3EE")),
            symOn=bool(d.get("symOn", False)),
            symbol=str(d.get("symbol") or fb.get("symbol", "check")).strip().lower(),
            symPos=d.get("symPos") if d.get("symPos") in VALID_SYM_POS else "center",
            symScale=_clamp_int(d.get("symScale"), 30, 115, 100),
            symRot=_clamp_int(d.get("symRot"), -45, 45, 0),
            sPartA=_clean_hex(d.get("sPartA"), fb.get("fg", "#FFFFFF")),
            sPartB=_clean_hex(d.get("sPartB"), fb.get("acc", "#22D3EE")),
            stackOrder=d.get("stackOrder") if d.get("stackOrder") in VALID_STACK else "letters_top",
        )
