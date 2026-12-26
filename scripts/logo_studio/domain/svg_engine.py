"""Deterministic zero-AI geometric SVG generator (100% parity with web preview)."""

from __future__ import annotations

import re
from xml.sax.saxutils import escape as xml_escape

from domain.models import LogoRecipe, split_graphemes

FONT_STACK = "'Noto Sans Thai', 'Noto Looped Thai', 'Loma', 'Ubuntu', 'Inter', system-ui, sans-serif"
THAI_RE = re.compile(r"[\u0E00-\u0E7F]")

LETTER_POS_MAP = {
    "center": (128, 128),
    "bl": (94, 168),
    "bottom": (128, 178),
    "left": (88, 128),
    "top": (128, 82),
}

SYM_POS_MAP = {
    "center": (128, 128),
    "tr": (184, 72),
    "tl": (72, 72),
    "top": (128, 78),
    "br": (184, 184),
    "bl": (72, 184),
    "right": (176, 128),
    "left": (80, 128),
    "bottom": (128, 180),
}


def geo_glyph_60(ch: str, fg: str, acc: str, show_bar: bool = False) -> str:
    u = ch.upper() if len(ch) == 1 and "a" <= ch <= "z" else ch
    t = 14
    glyphs = {
        "A": f'<polygon points="30,0 60,84 45,84 30,38 15,84 0,84" fill="{fg}"/><polygon points="15,52 47,38 51,50 19,64" fill="{acc}"/>',
        "B": f'<rect x="4" y="0" width="{t}" height="84" rx="2" fill="{fg}"/><path d="M18 0 H40 A20 20 0 0 1 40 40 H18 V27 H36 A7 7 0 0 0 36 13 H18 Z" fill="{fg}"/><path d="M18 42 H44 A21 21 0 0 1 44 84 H18 V70 H40 A7 7 0 0 0 40 56 H18 Z" fill="{acc}"/>',
        "C": f'<path d="M56 22 L42 6 H18 L4 22 V62 L18 78 H42 L56 62 L45 52 L37 62 H23 L18 56 V28 L23 22 H37 L45 32 Z" fill="{fg}"/><rect x="34" y="36" width="22" height="12" rx="2" fill="{acc}"/>',
        "D": f'<rect x="4" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><path d="M18 2 H38 L56 20 V64 L38 82 H18 V68 H33 L42 59 V25 L33 16 H18 Z" fill="{fg}"/><rect x="24" y="36" width="18" height="12" rx="2" fill="{acc}"/>',
        "E": f'<rect x="6" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><rect x="20" y="2" width="36" height="{t}" rx="2" fill="{fg}"/><rect x="20" y="35" width="30" height="{t}" rx="2" fill="{acc}"/><rect x="20" y="68" width="36" height="{t}" rx="2" fill="{fg}"/>',
        "F": f'<rect x="6" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><rect x="20" y="2" width="36" height="{t}" rx="2" fill="{fg}"/><rect x="20" y="35" width="30" height="{t}" rx="2" fill="{acc}"/>',
        "G": f'<path d="M56 22 L42 6 H18 L4 22 V62 L18 78 H44 L56 64 V38 H32 V51 H42 V59 L37 64 H23 L18 58 V26 L23 20 H37 L45 29 Z" fill="{fg}"/><rect x="32" y="38" width="24" height="13" rx="2" fill="{acc}"/>',
        "H": f'<rect x="4" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><rect x="42" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><rect x="18" y="35" width="24" height="{t}" rx="2" fill="{acc}"/>',
        "I": f'<rect x="10" y="2" width="40" height="{t}" rx="2" fill="{acc}"/><rect x="23" y="16" width="{t}" height="52" rx="2" fill="{fg}"/><rect x="10" y="68" width="40" height="{t}" rx="2" fill="{fg}"/>',
        "J": f'<rect x="14" y="2" width="38" height="{t}" rx="2" fill="{acc}"/><path d="M36 16 H50 V62 L34 80 H14 L4 68 L14 58 L20 66 H30 L36 58 Z" fill="{fg}"/>',
        "K": f'<rect x="4" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><polygon points="40,2 56,2 24,42 18,36" fill="{acc}"/><polygon points="18,42 32,42 56,82 40,82" fill="{fg}"/>',
        "L": f'<rect x="8" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><rect x="22" y="68" width="34" height="{t}" rx="2" fill="{acc}"/>',
        "M": f'<rect x="2" y="2" width="13" height="80" rx="2" fill="{fg}"/><rect x="45" y="2" width="13" height="80" rx="2" fill="{fg}"/><polygon points="15,2 30,36 45,2 45,24 30,56 15,24" fill="{acc}"/>',
        "N": f'<rect x="4" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><polygon points="16,2 44,54 44,82 16,30" fill="{acc}"/><rect x="42" y="2" width="{t}" height="80" rx="2" fill="{fg}"/>',
        "O": f'<path d="M18 4 H42 L56 18 V66 L42 80 H18 L4 66 V18 Z M18 18 V66 H42 V18 Z" fill="{fg}" fill-rule="evenodd"/><rect x="42" y="18" width="14" height="48" rx="2" fill="{acc}"/>',
        "P": f'<rect x="6" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><path d="M20 2 H44 L56 14 V38 L44 50 H20 V36 H40 V16 H20 Z" fill="{fg}"/><rect x="28" y="58" width="28" height="14" rx="2" fill="{acc}"/>',
        "Q": f'<path d="M18 4 H42 L56 18 V62 L42 76 H18 L4 62 V18 Z M18 18 V62 H42 V18 Z" fill="{fg}" fill-rule="evenodd"/><polygon points="34,54 46,54 58,82 44,82" fill="{acc}"/>',
        "R": f'<rect x="6" y="2" width="{t}" height="80" rx="2" fill="{fg}"/><path d="M20 2 H44 L56 14 V38 L44 50 H20 V36 H40 V16 H20 Z" fill="{fg}"/><polygon points="28,50 44,50 58,82 42,82" fill="{acc}"/>',
        "S": f'<path d="M54 6 H16 L4 18 V36 L16 48 H42 V64 H6 V78 H44 L56 66 V46 L44 34 H18 V20 H54 Z" fill="{fg}"/><rect x="38" y="6" width="16" height="14" rx="2" fill="{acc}"/>',
        "T": f'<path d="M2 14 H34 L54 2 L60 14 L38 28 H2 Z" fill="{fg}"/><rect x="23" y="24" width="{t}" height="58" rx="2" fill="{fg}"/><path d="M34 14 L54 2 L60 14 L38 28 Z" fill="{acc}"/>',
        "U": f'<path d="M6 18 H20 V56 A10 10 0 0 0 40 56 V18 H54 V58 A24 24 0 0 1 6 58 Z" fill="{fg}"/><circle cx="30" cy="10" r="9" fill="{acc}"/>',
        "V": f'<polygon points="2,2 18,2 30,56 42,2 58,2 38,82 22,82" fill="{fg}"/><polygon points="30,56 42,2 58,2 38,82" fill="{acc}"/>',
        "W": f'<polygon points="0,2 14,2 21,54 30,22 39,54 46,2 60,2 48,82 36,82 30,52 24,82 12,82" fill="{fg}"/><polygon points="30,22 39,54 30,52 21,54" fill="{acc}"/>',
        "X": f'<polygon points="4,2 20,2 56,82 40,82" fill="{fg}"/><polygon points="40,2 56,2 20,82 4,82" fill="{acc}"/>',
        "Y": f'<polygon points="4,2 20,2 30,36 40,2 56,2 37,50 37,82 23,82 23,50" fill="{fg}"/><polygon points="30,36 40,2 56,2 37,50" fill="{acc}"/>',
        "Z": f'<rect x="4" y="2" width="52" height="{t}" rx="2" fill="{fg}"/><polygon points="40,16 56,16 20,68 4,68" fill="{acc}"/><rect x="4" y="68" width="52" height="{t}" rx="2" fill="{fg}"/>',
        "-": f'<rect x="6" y="34" width="32" height="16" rx="3" fill="{fg}"/><rect x="38" y="34" width="16" height="16" rx="3" fill="{acc}"/>',
        "_": f'<rect x="4" y="66" width="36" height="14" rx="3" fill="{fg}"/><rect x="40" y="66" width="16" height="14" rx="3" fill="{acc}"/>',
        "+": f'<rect x="23" y="14" width="14" height="56" rx="3" fill="{fg}"/><rect x="2" y="35" width="56" height="14" rx="3" fill="{acc}"/>',
        "/": f'<polygon points="38,4 54,4 22,80 6,80" fill="{fg}"/><polygon points="38,4 54,4 42,32 26,32" fill="{acc}"/>',
        "\\": f'<polygon points="6,4 22,4 54,80 38,80" fill="{fg}"/><polygon points="34,52 46,52 54,80 38,80" fill="{acc}"/>',
        ".": f'<rect x="20" y="60" width="20" height="20" rx="5" fill="{acc}"/>',
        ":": f'<rect x="21" y="18" width="18" height="18" rx="4" fill="{fg}"/><rect x="21" y="54" width="18" height="18" rx="4" fill="{acc}"/>',
        "=": f'<rect x="6" y="22" width="48" height="14" rx="3" fill="{fg}"/><rect x="6" y="50" width="48" height="14" rx="3" fill="{acc}"/>',
        "!": f'<rect x="22" y="4" width="16" height="48" rx="3" fill="{fg}"/><rect x="22" y="62" width="16" height="18" rx="4" fill="{acc}"/>',
        "#": f'<rect x="14" y="6" width="11" height="72" rx="2" fill="{fg}"/><rect x="36" y="6" width="11" height="72" rx="2" fill="{fg}"/><rect x="4" y="22" width="52" height="11" rx="2" fill="{acc}"/><rect x="4" y="50" width="52" height="11" rx="2" fill="{acc}"/>',
        "<": f'<path d="M46 12 L14 42 L46 72" fill="none" stroke="{fg}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/><rect x="36" y="36" width="14" height="12" rx="2" fill="{acc}"/>',
        ">": f'<path d="M14 12 L46 42 L14 72" fill="none" stroke="{fg}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/><rect x="10" y="36" width="14" height="12" rx="2" fill="{acc}"/>',
        "*": f'<rect x="24" y="12" width="12" height="60" rx="3" fill="{fg}"/><rect x="24" y="12" width="12" height="60" rx="3" transform="rotate(60 30 42)" fill="{acc}"/><rect x="24" y="12" width="12" height="60" rx="3" transform="rotate(-60 30 42)" fill="{fg}"/>',
    }
    if u in glyphs:
        return glyphs[u]
    is_thai = bool(THAI_RE.search(u))
    fs = 66 if is_thai else 74
    ty = (58 if is_thai else 64) if show_bar else (64 if is_thai else 68)
    bar = f'<rect x="8" y="72" width="44" height="10" rx="2" fill="{acc}"/>' if show_bar else ""
    return (
        f'<text x="30" y="{ty}" text-anchor="middle" fill="{fg}" '
        f'font-family="{FONT_STACK}" font-size="{fs}" font-weight="800">{xml_escape(u)}</text>'
        f"{bar}"
    )


def render_symbol_parts(sym: str, part_a: str, part_b: str) -> str:
    m = {
        "check": f'<path d="M-64 6 L-20 50 L66 -44" fill="none" stroke="{part_a}" stroke-width="28" stroke-linecap="round" stroke-linejoin="round"/><path d="M32 -8 L66 -44" fill="none" stroke="{part_b}" stroke-width="28" stroke-linecap="round"/>',
        "checklist": f'<path d="M-70 -44 L-50 -24 L-18 -58" fill="none" stroke="{part_b}" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/><rect x="-2" y="-50" width="72" height="20" rx="10" fill="{part_a}"/><rect x="-70" y="-4" width="140" height="20" rx="10" fill="{part_a}"/><rect x="-70" y="38" width="104" height="20" rx="10" fill="{part_b}"/>',
        "page": f'<path d="M-44 -70 H20 L60 -30 V64 A12 12 0 0 1 48 76 H-44 A12 12 0 0 1 -56 64 V-58 A12 12 0 0 1 -44 -70 Z" fill="{part_a}"/><path d="M20 -70 L60 -30 H28 A8 8 0 0 1 20 -38 Z" fill="{part_b}"/>',
        "book": f'<path d="M-72 -56 H-16 A16 16 0 0 1 0 -40 V64 A16 16 0 0 0 -16 48 H-72 Z" fill="{part_a}"/><path d="M72 -56 H16 A16 16 0 0 0 0 -40 V64 A16 16 0 0 1 16 48 H72 Z" fill="{part_b}"/>',
        "pen": f'<polygon points="36,-72 72,-36 -18,54 -64,64 -54,18" fill="{part_a}"/><polygon points="18,-54 54,-18 72,-36 36,-72" fill="{part_b}"/><polygon points="-54,18 -18,54 -64,64" fill="{part_b}"/>',
        "calendar": f'<rect x="-66" y="-54" width="132" height="122" rx="18" fill="{part_a}"/><path d="M-66 -36 A18 18 0 0 1 -48 -54 H48 A18 18 0 0 1 66 -36 V-16 H-66 Z" fill="{part_b}"/><rect x="-38" y="-74" width="18" height="34" rx="9" fill="{part_b}"/><rect x="20" y="-74" width="18" height="34" rx="9" fill="{part_b}"/>',
        "clock": f'<circle cx="0" cy="0" r="68" fill="none" stroke="{part_a}" stroke-width="20"/><path d="M0 -38 V4 L32 22" fill="none" stroke="{part_b}" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>',
        "folder": f'<path d="M-70 -56 H-14 L4 -36 H70 V58 A14 14 0 0 1 56 72 H-56 A14 14 0 0 1 -70 58 Z" fill="{part_a}"/><path d="M-70 -56 H-14 L4 -36 H-70 Z" fill="{part_b}"/>',
        "kanban": f'<rect x="-70" y="-66" width="38" height="132" rx="10" fill="{part_a}"/><rect x="-19" y="-66" width="38" height="86" rx="10" fill="{part_b}"/><rect x="32" y="-66" width="38" height="112" rx="10" fill="{part_a}"/>',
        "briefcase": f'<path d="M-28 -44 V-60 A12 12 0 0 1 -16 -72 H16 A12 12 0 0 1 28 -60 V-44" fill="none" stroke="{part_b}" stroke-width="16"/><rect x="-72" y="-44" width="144" height="108" rx="18" fill="{part_a}"/><rect x="-72" y="-4" width="144" height="22" fill="{part_b}"/>',
        "inbox": f'<path d="M-70 0 H-32 L-18 22 H18 L32 0 H70 V52 A16 16 0 0 1 54 68 H-54 A16 16 0 0 1 -70 52 Z" fill="{part_a}"/><path d="M0 -72 V-8 M-28 -34 L0 -6 L28 -34" fill="none" stroke="{part_b}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>',
        "flag": f'<rect x="-56" y="-74" width="18" height="148" rx="9" fill="{part_b}"/><polygon points="-38,-70 66,-44 -38,-8" fill="{part_a}"/>',
        "spark": f'<path d="M0 -78 C10 -26 26 -10 78 0 C26 10 10 26 0 78 C-10 26 -26 10 -78 0 C-26 -10 -10 -26 0 -78 Z" fill="{part_a}"/><polygon points="0,-24 24,0 0,24 -24,0" fill="{part_b}"/>',
        "bars": f'<rect x="-64" y="10" width="34" height="60" rx="9" fill="{part_a}"/><rect x="-17" y="-28" width="34" height="98" rx="9" fill="{part_a}"/><rect x="30" y="-68" width="34" height="138" rx="9" fill="{part_b}"/>',
        "pie": f'<path d="M-8 8 V-64 A72 72 0 1 0 64 8 Z" fill="{part_a}"/><path d="M12 -12 H78 A66 66 0 0 0 12 -78 Z" fill="{part_b}"/>',
        "linechart": f'<path d="M-68 48 L-24 2 L14 26 L64 -42" fill="none" stroke="{part_a}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/><circle cx="64" cy="-42" r="20" fill="{part_b}"/>',
        "brain": f'<path d="M-8 -68 C-46 -68 -68 -40 -68 -4 C-68 34 -44 68 -8 68 Z" fill="{part_a}"/><path d="M8 -68 C46 -68 68 -40 68 -4 C68 34 44 68 8 68 Z" fill="{part_b}"/>',
        "orbit": f'<ellipse cx="0" cy="0" rx="74" ry="28" transform="rotate(35)" fill="none" stroke="{part_a}" stroke-width="14"/><ellipse cx="0" cy="0" rx="74" ry="28" transform="rotate(-35)" fill="none" stroke="{part_a}" stroke-width="14"/><circle cx="0" cy="0" r="22" fill="{part_b}"/>',
        "database": f'<ellipse cx="0" cy="-48" rx="60" ry="22" fill="{part_b}"/><path d="M-60 -14 V10 A60 22 0 0 0 60 10 V-14 A60 22 0 0 1 -60 -14 Z" fill="{part_a}"/><path d="M-60 28 V52 A60 22 0 0 0 60 52 V28 A60 22 0 0 1 -60 28 Z" fill="{part_a}"/>',
        "pulse": f'<path d="M-76 0 H-42 L-22 -56 L10 56 L36 -22 L52 0 H76" fill="none" stroke="{part_a}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/><circle cx="-22" cy="-56" r="14" fill="{part_b}"/>',
        "funnel": f'<polygon points="-72,-66 72,-66 20,2 -20,2" fill="{part_a}"/><polygon points="-20,12 20,12 20,70 -20,52" fill="{part_b}"/>',
        "radar": f'<circle cx="0" cy="0" r="68" fill="none" stroke="{part_a}" stroke-width="14"/><circle cx="0" cy="0" r="34" fill="none" stroke="{part_a}" stroke-width="12"/><path d="M0 0 L52 -46 A68 68 0 0 1 68 0 Z" fill="{part_b}"/>',
        "gauge": f'<path d="M-68 30 A68 68 0 1 1 68 30" fill="none" stroke="{part_a}" stroke-width="22" stroke-linecap="round"/><path d="M0 24 L40 -26" stroke="{part_b}" stroke-width="18" stroke-linecap="round"/><circle cx="0" cy="24" r="16" fill="{part_b}"/>',
        "network": f'<path d="M-46 38 L0 -46 L46 38 Z" fill="none" stroke="{part_a}" stroke-width="16"/><circle cx="0" cy="-46" r="22" fill="{part_b}"/><circle cx="-46" cy="38" r="20" fill="{part_a}"/><circle cx="46" cy="38" r="20" fill="{part_a}"/>',
        "shield": f'<path d="M0 -76 L66 -52 V4 C66 44 36 68 0 82 C-36 68 -66 44 -66 4 V-52 Z" fill="{part_a}"/><path d="M-32 2 L-10 26 L36 -22" fill="none" stroke="{part_b}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>',
        "lock": f'<path d="M-36 -14 V-38 A36 36 0 0 1 36 -38 V-14" fill="none" stroke="{part_b}" stroke-width="22" stroke-linecap="round"/><rect x="-58" y="-18" width="116" height="86" rx="20" fill="{part_a}"/><circle cx="0" cy="24" r="14" fill="{part_b}"/>',
        "key": f'<circle cx="-36" cy="0" r="34" fill="none" stroke="{part_a}" stroke-width="20"/><rect x="-4" y="-10" width="76" height="20" rx="8" fill="{part_b}"/><rect x="44" y="10" width="18" height="24" rx="4" fill="{part_b}"/>',
        "bolt": f'<polygon points="14,-80 -58,10 -4,10 -16,80 58,-10 4,-10" fill="{part_a}"/><polygon points="14,-80 4,-10 58,-10" fill="{part_b}"/>',
        "code": f'<path d="M-30 -42 L-72 0 L-30 42" fill="none" stroke="{part_a}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/><path d="M30 -42 L72 0 L30 42" fill="none" stroke="{part_b}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/>',
        "terminal": f'<path d="M-64 -42 L-18 0 L-64 42" fill="none" stroke="{part_a}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/><rect x="4" y="22" width="66" height="22" rx="8" fill="{part_b}"/>',
        "cpu": f'<rect x="-42" y="-42" width="84" height="84" rx="14" fill="{part_a}"/><rect x="-18" y="-18" width="36" height="36" rx="6" fill="{part_b}"/><rect x="-24" y="-72" width="16" height="24" rx="4" fill="{part_b}"/><rect x="8" y="-72" width="16" height="24" rx="4" fill="{part_b}"/><rect x="-24" y="48" width="16" height="24" rx="4" fill="{part_b}"/><rect x="8" y="48" width="16" height="24" rx="4" fill="{part_b}"/><rect x="-72" y="-24" width="24" height="16" rx="4" fill="{part_a}"/><rect x="48" y="8" width="24" height="16" rx="4" fill="{part_a}"/>',
        "cloud": f'<path d="M-44 52 H48 A36 36 0 0 0 54 -19 A48 48 0 0 0 -38 -32 A40 40 0 0 0 -44 52 Z" fill="{part_a}"/><rect x="-42" y="28" width="84" height="16" rx="8" fill="{part_b}"/>',
        "server": f'<rect x="-68" y="-64" width="136" height="52" rx="14" fill="{part_a}"/><rect x="-68" y="12" width="136" height="52" rx="14" fill="{part_a}"/><circle cx="38" cy="-38" r="10" fill="{part_b}"/><circle cx="38" cy="38" r="10" fill="{part_b}"/><rect x="-46" y="-44" width="54" height="12" rx="6" fill="{part_b}"/>',
        "rocket": f'<path d="M0 -78 C32 -48 40 -10 34 30 H-34 C-40 -10 -32 -48 0 -78 Z" fill="{part_a}"/><polygon points="-34,6 -66,46 -34,38" fill="{part_b}"/><polygon points="34,6 66,46 34,38" fill="{part_b}"/><circle cx="0" cy="-16" r="15" fill="{part_b}"/><polygon points="-16,38 16,38 0,76" fill="{part_b}"/>',
        "bot": f'<rect x="-64" y="-36" width="128" height="92" rx="22" fill="{part_a}"/><rect x="-44" y="-12" width="88" height="28" rx="12" fill="{part_b}"/><rect x="-8" y="-68" width="16" height="32" rx="8" fill="{part_b}"/><circle cx="0" cy="-70" r="12" fill="{part_b}"/>',
        "gear": f'<circle cx="0" cy="0" r="46" fill="none" stroke="{part_a}" stroke-width="24" stroke-dasharray="22 14"/><circle cx="0" cy="0" r="24" fill="{part_b}"/>',
        "beams": f'<polygon points="-14,-80 14,-80 7,-22 -7,-22" fill="{part_a}"/><polygon points="-78,-26 -69,-52 -19,-18 -25,-4" fill="{part_b}"/><polygon points="78,-26 69,-52 19,-18 25,-4" fill="{part_b}"/><polygon points="54,68 32,82 7,26 21,18" fill="{part_a}"/><polygon points="-54,68 -32,82 -7,26 -21,18" fill="{part_a}"/><circle cx="0" cy="0" r="14" fill="{part_b}"/>',
        "prism": f'<polygon points="0,-78 68,40 -68,40" fill="{part_a}"/><polygon points="0,-78 68,40 0,10" fill="{part_b}"/>',
        "layers": f'<rect x="-70" y="-66" width="102" height="102" rx="22" fill="{part_b}"/><rect x="-32" y="-32" width="102" height="102" rx="22" fill="{part_a}"/>',
        "cube": f'<polygon points="0,-76 66,-38 0,0 -66,-38" fill="{part_b}"/><polygon points="-66,-38 0,0 0,76 -66,38" fill="{part_a}"/><polygon points="66,-38 0,0 0,76 66,38" fill="{part_a}" opacity="0.72"/>',
        "hex": f'<polygon points="0,-76 66,-38 66,38 0,76 -66,38 -66,-38" fill="{part_a}"/><polygon points="0,-36 32,-18 32,18 0,36 -32,18 -32,-18" fill="{part_b}"/>',
        "diamond": f'<polygon points="-44,-66 44,-66 74,-18 0,74 -74,-18" fill="{part_a}"/><polygon points="-44,-66 44,-66 74,-18 -74,-18" fill="{part_b}"/>',
        "ring": f'<path d="M0 -68 A68 68 0 1 1 -68 0" fill="none" stroke="{part_a}" stroke-width="24" stroke-linecap="round"/><path d="M-68 0 A68 68 0 0 1 0 -68" fill="none" stroke="{part_b}" stroke-width="24" stroke-linecap="round"/>',
        "chevron": f'<path d="M-54 -56 L2 0 L-54 56" fill="none" stroke="{part_a}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/><path d="M-4 -56 L52 0 L-4 56" fill="none" stroke="{part_b}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>',
        "hourglass": f'<polygon points="-58,-72 58,-72 0,0" fill="{part_a}"/><polygon points="0,0 58,72 -58,72" fill="{part_b}"/>',
        "infinity": f'<rect x="-74" y="-36" width="76" height="72" rx="36" fill="none" stroke="{part_a}" stroke-width="20"/><rect x="-2" y="-36" width="76" height="72" rx="36" fill="none" stroke="{part_b}" stroke-width="20"/>',
        "slash": f'<polygon points="-42,72 -12,72 34,-72 4,-72" fill="{part_a}"/><polygon points="4,72 34,72 78,-72 48,-72" fill="{part_b}"/>',
        "cross": f'<rect x="-20" y="-72" width="40" height="144" rx="10" fill="{part_a}"/><rect x="-72" y="-20" width="144" height="40" rx="10" fill="{part_b}"/>',
        "bubble": f'<path d="M-66 -56 A16 16 0 0 1 -50 -72 H50 A16 16 0 0 1 66 -56 V18 A16 16 0 0 1 50 34 H-16 L-54 70 V34 H-50 A16 16 0 0 1 -66 18 Z" fill="{part_a}"/><rect x="-36" y="-30" width="72" height="22" rx="11" fill="{part_b}"/>',
        "user": f'<circle cx="0" cy="-36" r="34" fill="{part_a}"/><path d="M-60 68 C-60 28 -34 10 0 10 C34 10 60 28 60 68 Z" fill="{part_b}"/>',
        "users": f'<circle cx="-28" cy="-34" r="28" fill="{part_a}"/><path d="M-74 64 C-74 28 -54 12 -28 12 C-2 12 18 28 18 64 Z" fill="{part_a}"/><circle cx="34" cy="-24" r="22" fill="{part_b}"/><path d="M10 64 C10 34 24 22 44 22 C64 22 76 34 76 64 Z" fill="{part_b}"/>',
        "grid": f'<rect x="-66" y="-66" width="58" height="58" rx="14" fill="{part_b}"/><rect x="8" y="-66" width="58" height="58" rx="14" fill="{part_a}"/><rect x="-66" y="8" width="58" height="58" rx="14" fill="{part_a}"/><rect x="8" y="8" width="58" height="58" rx="14" fill="{part_a}"/>',
        "target": f'<circle cx="0" cy="0" r="68" fill="none" stroke="{part_a}" stroke-width="20"/><circle cx="0" cy="0" r="30" fill="{part_b}"/>',
        "play": f'<polygon points="-40,-60 64,0 -40,60" fill="{part_a}"/><polygon points="-40,-60 12,-30 -40,0" fill="{part_b}"/>',
        "compass": f'<circle cx="0" cy="0" r="68" fill="none" stroke="{part_a}" stroke-width="16"/><polygon points="0,-48 18,0 0,48 -18,0" fill="{part_b}"/>',
        "bell": f'<path d="M0 -68 C-34 -68 -52 -42 -52 -6 V26 L-68 44 H68 L52 26 V-6 C52 -42 34 -68 0 -68 Z" fill="{part_a}"/><circle cx="0" cy="60" r="16" fill="{part_b}"/>',
        "eye": f'<path d="M-78 0 C-52 -48 52 -48 78 0 C52 48 -52 48 -78 0 Z" fill="{part_a}"/><circle cx="0" cy="0" r="26" fill="{part_b}"/>',
        "search": f'<circle cx="-14" cy="-14" r="46" fill="none" stroke="{part_a}" stroke-width="20"/><path d="M22 22 L66 66" stroke="{part_b}" stroke-width="24" stroke-linecap="round"/>',
        "tag": f'<path d="M-66 -66 H2 L70 2 L2 70 L-66 2 Z" fill="{part_a}"/><circle cx="-30" cy="-30" r="16" fill="{part_b}"/>',
        "pin": f'<path d="M0 -74 C36 -74 60 -48 60 -16 C60 22 0 76 0 76 C0 76 -60 22 -60 -16 C-60 -48 -36 -74 0 -74 Z" fill="{part_a}"/><circle cx="0" cy="-18" r="22" fill="{part_b}"/>',
        "star": f'<polygon points="0,-76 22,-24 78,-20 36,16 48,70 0,40 -48,70 -36,16 -78,-20 -22,-24" fill="{part_a}"/><circle cx="0" cy="0" r="22" fill="{part_b}"/>',
        "arc": f'<path d="M-66 20 A68 68 0 0 1 66 20" fill="none" stroke="{part_a}" stroke-width="24" stroke-linecap="round"/><path d="M-38 46 A42 42 0 0 1 38 46" fill="none" stroke="{part_b}" stroke-width="22" stroke-linecap="round"/>',
        "wave": f'<path d="M-74 -14 Q-38 -64 0 -14 T74 -14" fill="none" stroke="{part_a}" stroke-width="22" stroke-linecap="round"/><path d="M-74 30 Q-38 -20 0 30 T74 30" fill="none" stroke="{part_b}" stroke-width="22" stroke-linecap="round"/>',
        "split_circle": f'<path d="M-10 -70 A70 70 0 0 0 -10 70 Z" fill="{part_a}"/><path d="M10 -70 A70 70 0 0 1 10 70 Z" fill="{part_b}"/>',
        "quad": f'<path d="M-68 -68 H-6 V-6 H-68 Z M6 6 H68 V68 H6 Z" fill="{part_a}"/><path d="M6 -68 H68 V-6 H6 Z M-68 6 H-6 V68 H-68 Z" fill="{part_b}"/>',
        "corners": f'<path d="M-68 -24 V-68 H-24 M24 -68 H68 V-24" fill="none" stroke="{part_a}" stroke-width="20" stroke-linecap="round"/><path d="M-68 24 V68 H-24 M24 68 H68 V24" fill="none" stroke="{part_b}" stroke-width="20" stroke-linecap="round"/>',
        "bridge": f'<path d="M-72 56 V-12 A72 72 0 0 1 72 -12 V56 H40 V-12 A40 40 0 0 0 -40 -12 V56 Z" fill="{part_a}"/><rect x="-72" y="-58" width="144" height="22" rx="8" fill="{part_b}"/>',
        "gate": f'<path d="M-66 68 V-50 A20 20 0 0 1 -46 -70 H46 A20 20 0 0 1 66 -50 V68 H36 V-40 H-36 V68 Z" fill="{part_a}"/><rect x="-16" y="-12" width="32" height="80" rx="8" fill="{part_b}"/>',
        "arrow_ne": f'<path d="M-46 -56 H56 V46" fill="none" stroke="{part_a}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/><path d="M-56 56 L50 -50" stroke="{part_b}" stroke-width="24" stroke-linecap="round"/>',
        "loop": f'<path d="M-54 -14 A56 56 0 0 1 48 -36" fill="none" stroke="{part_a}" stroke-width="22" stroke-linecap="round"/><polygon points="24,-54 68,-44 50,-4" fill="{part_a}"/><path d="M54 14 A56 56 0 0 1 -48 36" fill="none" stroke="{part_b}" stroke-width="22" stroke-linecap="round"/><polygon points="-24,54 -68,44 -50,4" fill="{part_b}"/>',
        "steps": f'<rect x="-68" y="28" width="44" height="40" rx="8" fill="{part_a}"/><rect x="-22" y="-16" width="44" height="84" rx="8" fill="{part_a}"/><rect x="24" y="-64" width="44" height="132" rx="8" fill="{part_b}"/>',
        "crown": f'<polygon points="-70,54 -70,-42 -26,4 0,-56 26,4 70,-42 70,54" fill="{part_a}"/><rect x="-70" y="34" width="140" height="24" rx="8" fill="{part_b}"/>',
    }
    return m.get(sym, m["check"])


def render_svg(cfg: LogoRecipe) -> str:
    if cfg.shape == "circle":
        shape_markup = '<circle cx="128" cy="128" r="120"/>'
    elif cfg.shape == "asym":
        shape_markup = '<path d="M8 8 H192 A56 56 0 0 1 248 64 V192 A56 56 0 0 1 192 248 H64 A56 56 0 0 1 8 192 Z"/>'
    elif cfg.shape == "straight_l":
        shape_markup = '<path d="M8 8 H192 A56 56 0 0 1 248 64 V192 A56 56 0 0 1 192 248 H8 Z"/>'
    else:
        r = 36 if cfg.shape == "rounded" else 56
        shape_markup = f'<rect x="8" y="8" width="240" height="240" rx="{r}" ry="{r}"/>'

    c = cfg.bg2
    bg_cut = ""
    if c and cfg.bgCut != "solid":
        cuts = {
            "diag": f'<polygon points="256,0 256,256 0,256" fill="{c}" opacity="0.92"/>',
            "diag_alt": f'<polygon points="0,0 256,0 0,256" fill="{c}" opacity="0.92"/>',
            "corner_tr": f'<polygon points="132,0 256,0 256,124" fill="{c}"/>',
            "corner_bl": f'<polygon points="0,132 0,256 124,256" fill="{c}"/>',
            "stripe_l": f'<rect x="0" y="0" width="34" height="256" fill="{c}"/>',
            "stripe_b": f'<rect x="0" y="218" width="256" height="38" fill="{c}"/>',
            "split_v": f'<rect x="128" y="0" width="128" height="256" fill="{c}"/>',
            "frame": f'<rect x="26" y="26" width="204" height="204" rx="40" fill="none" stroke="{c}" stroke-width="14"/>',
            "ring": f'<circle cx="128" cy="128" r="90" fill="none" stroke="{c}" stroke-width="14" opacity="0.88"/>',
        }
        bg_cut = cuts.get(cfg.bgCut, "")

    letters_layer = ""
    units = split_graphemes(cfg.letter, 3) if cfg.letterOn else []
    if units:
        cx, cy = LETTER_POS_MAP.get(cfg.letterPos, (128, 128))
        base_sc = cfg.letterScale / 100.0
        txt = "".join(units)
        has_thai = bool(THAI_RE.search(txt))
        n = len(units)
        if cfg.letterStyle == "clean_bar":
            fs = (108 if n == 1 else (84 if n == 2 else 64)) if has_thai else (130 if n == 1 else (96 if n == 2 else 72))
            bw = 84 if n == 1 else (122 if n == 2 else 146)
            ls = "0" if has_thai else "-2"
            ty = round(fs * (0.28 if cfg.letterBar else 0.34))
            bar = f'<rect x="{-bw / 2}" y="{round(fs * 0.44)}" width="{bw}" height="14" rx="3" fill="{cfg.lAcc}"/>' if cfg.letterBar else ""
            letters_layer = (
                f'<g transform="translate({cx} {cy}) scale({base_sc:.2f})">'
                f'<text x="0" y="{ty}" text-anchor="middle" fill="{cfg.lFg}" '
                f'font-family="{FONT_STACK}" font-size="{fs}" '
                f'font-weight="800" letter-spacing="{ls}">{xml_escape(txt)}</text>'
                f"{bar}</g>"
            )
        else:
            gap = 10
            total_w = n * 60 + (n - 1) * gap
            fit = 1.62 if n == 1 else (1.15 if n == 2 else 0.84)
            sc = base_sc * fit
            parts = []
            for idx, ch in enumerate(units):
                x = -total_w / 2.0 + idx * (60 + gap)
                parts.append(f'<g transform="translate({x:.1f} -42)">{geo_glyph_60(ch, cfg.lFg, cfg.lAcc, cfg.letterBar)}</g>')
            letters_layer = f'<g transform="translate({cx} {cy}) scale({sc:.3f})">{"".join(parts)}</g>'

    sym_layer = ""
    if cfg.symOn:
        cx, cy = SYM_POS_MAP.get(cfg.symPos, (128, 128))
        sc = cfg.symScale / 100.0
        sym_layer = (
            f'<g transform="translate({cx} {cy}) rotate({cfg.symRot}) scale({sc:.2f})">'
            f'{render_symbol_parts(cfg.symbol, cfg.sPartA, cfg.sPartB)}</g>'
        )

    fg_layers = f"{letters_layer}{sym_layer}" if cfg.stackOrder == "icon_top" else f"{sym_layer}{letters_layer}"
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256">'
        f'<defs><clipPath id="cp">{shape_markup}</clipPath></defs>'
        '<g clip-path="url(#cp)">'
        f'<rect x="0" y="0" width="256" height="256" fill="{cfg.bg1}"/>'
        f"{bg_cut}{fg_layers}</g></svg>"
    )
