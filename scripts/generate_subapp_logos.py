#!/usr/bin/env python3
"""Deterministic L1 Extruded Asodya Cube Mark sub-app logo generator.

Implements AS3.LOGO.DETERMINISTIC.v2 and AS3.ASSETS.FSM.01:
- Renders pure-vector 64x64 L1 cube SVGs with zero embedded text.
- Rasterizes 48px, 128px, and 512px PNG exports via /usr/bin/rsvg-convert.
- Enforces the 36-glyph global uniqueness registry and 3-color brand palette.
- Writes lib/presentation/assets/logos/logo_registry.json.
- Optionally uploads generated SVG and PNG assets to FSM (asodya-ui-logos).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import mimetypes
import subprocess
import sys
import urllib.error
import urllib.request
import uuid
import xml.etree.ElementTree as ET
from dataclasses import dataclass
from pathlib import Path

ALLOWED_ACCENTS = {
    "#7C3AED": "Electric Purple",
    "#22FF88": "Neon Green",
    "#22D3EE": "Electric Cyan",
}

PNG_SIZES = (48, 128, 512)
FSM_ALBUM = "asodya-ui-logos"
RSVG_CONVERT = Path("/usr/bin/rsvg-convert")


@dataclass(frozen=True)
class GlyphSpec:
    glyph_id: str
    description: str
    svg_markup: str


@dataclass(frozen=True)
class AssignedAppLogo:
    slug: str
    glyph_id: str
    accent_primary: str
    accent_secondary: str


GLYPH_REGISTRY: dict[str, GlyphSpec] = {
    # 7 Assigned Active App Glyphs
    "check_mark": GlyphSpec(
        glyph_id="check_mark",
        description="Bold geometric completion checkmark",
        svg_markup=(
            '<polyline points="19,33 28,42 45,22" fill="none" '
            'stroke="#FFFFFF" stroke-width="5" stroke-linecap="round" '
            'stroke-linejoin="round"/>'
        ),
    ),
    "folded_page": GlyphSpec(
        glyph_id="folded_page",
        description="Folded document page with two text lines",
        svg_markup=(
            '<path d="M20,17 L37,17 L44,24 L44,47 L20,47 Z" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4" stroke-linejoin="round"/>\n'
            '    <polyline points="36,17 36,25 44,25" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.2" stroke-linejoin="round"/>\n'
            '    <line x1="25" y1="32" x2="39" y2="32" stroke="#FFFFFF" '
            'stroke-width="3.4" stroke-linecap="round"/>\n'
            '    <line x1="25" y1="39" x2="35" y2="39" stroke="#FFFFFF" '
            'stroke-width="3.4" stroke-linecap="round"/>'
        ),
    ),
    "star_seal": GlyphSpec(
        glyph_id="star_seal",
        description="Crisp 5-point achievement star seal",
        svg_markup=(
            '<polygon points="32,17 35.8,26.7 46.3,27.4 38.2,34 '
            '40.8,44.1 32,38.5 23.2,44.1 25.8,34 17.7,27.4 28.2,26.7" '
            'fill="#FFFFFF"/>'
        ),
    ),
    "neural_hub": GlyphSpec(
        glyph_id="neural_hub",
        description="Central hub connected to 4 corner nodes",
        svg_markup=(
            '<line x1="21" y1="21" x2="43" y2="43" stroke="#FFFFFF" '
            'stroke-width="3.4" stroke-linecap="round"/>\n'
            '    <line x1="43" y1="21" x2="21" y2="43" stroke="#FFFFFF" '
            'stroke-width="3.4" stroke-linecap="round"/>\n'
            '    <circle cx="32" cy="32" r="5.5" fill="#FFFFFF"/>\n'
            '    <path d="M21,21 m-3.5,0 a3.5,3.5 0 1,0 7,0 a3.5,3.5 0 1,0 -7,0 '
            'M43,21 m-3.5,0 a3.5,3.5 0 1,0 7,0 a3.5,3.5 0 1,0 -7,0 '
            'M21,43 m-3.5,0 a3.5,3.5 0 1,0 7,0 a3.5,3.5 0 1,0 -7,0 '
            'M43,43 m-3.5,0 a3.5,3.5 0 1,0 7,0 a3.5,3.5 0 1,0 -7,0" '
            'fill="#FFFFFF"/>'
        ),
    ),
    "dual_portal": GlyphSpec(
        glyph_id="dual_portal",
        description="Overlapping wireframe and solid viewport frames",
        svg_markup=(
            '<rect x="18" y="18" width="20" height="20" rx="2" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4"/>\n'
            '    <rect x="26" y="26" width="20" height="20" rx="2" '
            'fill="#FFFFFF"/>'
        ),
    ),
    "bar_signal": GlyphSpec(
        glyph_id="bar_signal",
        description="Three ascending vertical analytics bars",
        svg_markup=(
            '<rect x="18" y="34" width="7" height="13" rx="1.5" '
            'fill="#FFFFFF"/>\n'
            '    <rect x="28.5" y="26" width="7" height="21" rx="1.5" '
            'fill="#FFFFFF"/>\n'
            '    <rect x="39" y="18" width="7" height="29" rx="1.5" '
            'fill="#FFFFFF"/>'
        ),
    ),
    "elo_diamond": GlyphSpec(
        glyph_id="elo_diamond",
        description="Precision ring framing a centered ranking diamond",
        svg_markup=(
            '<circle cx="32" cy="32" r="14" fill="none" stroke="#FFFFFF" '
            'stroke-width="3.6"/>\n'
            '    <polygon points="32,24 40,32 32,40 24,32" fill="#FFFFFF"/>'
        ),
    ),
    # 29 Unassigned Canonical Pool Glyphs
    "terminal_prompt": GlyphSpec(
        glyph_id="terminal_prompt",
        description="Crisp chevron plus horizontal cursor bar",
        svg_markup=(
            '<polyline points="19,24 28,32 19,40" fill="none" '
            'stroke="#FFFFFF" stroke-width="4" stroke-linecap="round" '
            'stroke-linejoin="round"/>\n'
            '    <line x1="31" y1="40" x2="45" y2="40" stroke="#FFFFFF" '
            'stroke-width="4" stroke-linecap="round"/>'
        ),
    ),
    "calendar_grid": GlyphSpec(
        glyph_id="calendar_grid",
        description="Minimal calendar frame with header bar and two date dots",
        svg_markup=(
            '<rect x="18" y="20" width="28" height="26" rx="2.5" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4"/>\n'
            '    <line x1="18" y1="28" x2="46" y2="28" stroke="#FFFFFF" '
            'stroke-width="3.4"/>\n'
            '    <path d="M26,17 L26,22 M38,17 L38,22" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4" stroke-linecap="round"/>\n'
            '    <circle cx="27" cy="36" r="2.6" fill="#FFFFFF"/>\n'
            '    <circle cx="37" cy="36" r="2.6" fill="#FFFFFF"/>'
        ),
    ),
    "clock_dial": GlyphSpec(
        glyph_id="clock_dial",
        description="Clean circle with 90-degree hands",
        svg_markup=(
            '<circle cx="32" cy="32" r="14" fill="none" stroke="#FFFFFF" '
            'stroke-width="3.6"/>\n'
            '    <polyline points="32,23 32,32 39,32" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.6" stroke-linecap="round" '
            'stroke-linejoin="round"/>'
        ),
    ),
    "shield_guard": GlyphSpec(
        glyph_id="shield_guard",
        description="Bold pentagonal security shield",
        svg_markup=(
            '<path d="M32,17 L45,22 L45,32 C45,40 39,45 32,47 '
            'C25,45 19,40 19,32 L19,22 Z" fill="none" stroke="#FFFFFF" '
            'stroke-width="3.6" stroke-linejoin="round"/>'
        ),
    ),
    "key_vault": GlyphSpec(
        glyph_id="key_vault",
        description="Geometric key ring and notched blade",
        svg_markup=(
            '<circle cx="25" cy="32" r="7" fill="none" stroke="#FFFFFF" '
            'stroke-width="3.6"/>\n'
            '    <path d="M32,32 L46,32 L46,38 M40,32 L40,37" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.6" stroke-linecap="round" '
            'stroke-linejoin="round"/>'
        ),
    ),
    "lock_body": GlyphSpec(
        glyph_id="lock_body",
        description="Solid padlock body with thick shackle arc",
        svg_markup=(
            '<path d="M24,30 L24,25 A8,8 0 0,1 40,25 L40,30" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.8" stroke-linecap="round"/>\n'
            '    <rect x="20" y="30" width="24" height="16" rx="2.5" '
            'fill="#FFFFFF"/>'
        ),
    ),
    "database_stack": GlyphSpec(
        glyph_id="database_stack",
        description="Three stacked horizontal cylindrical discs",
        svg_markup=(
            '<ellipse cx="32" cy="22" rx="13" ry="4.5" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4"/>\n'
            '    <path d="M19,22 L19,32 A13,4.5 0 0,0 45,32 L45,22" '
            'fill="none" stroke="#FFFFFF" stroke-width="3.4"/>\n'
            '    <path d="M19,32 L19,42 A13,4.5 0 0,0 45,42 L45,32" '
            'fill="none" stroke="#FFFFFF" stroke-width="3.4"/>'
        ),
    ),
    "cloud_sync": GlyphSpec(
        glyph_id="cloud_sync",
        description="Minimal geometric cloud silhouette",
        svg_markup=(
            '<path d="M23,43 L42,43 A6,6 0 0,0 43,31 '
            'A9.5,9.5 0 0,0 24.5,29 A7,7 0 0,0 23,43 Z" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.6" stroke-linejoin="round"/>'
        ),
    ),
    "message_bubble": GlyphSpec(
        glyph_id="message_bubble",
        description="Clean sharp-tail chat speech frame",
        svg_markup=(
            '<path d="M18,20 L46,20 L46,38 L31,38 L23,45 L23,38 L18,38 Z" '
            'fill="none" stroke="#FFFFFF" stroke-width="3.6" '
            'stroke-linejoin="round"/>'
        ),
    ),
    "mail_envelope": GlyphSpec(
        glyph_id="mail_envelope",
        description="Bold rectangle with crisp V flap",
        svg_markup=(
            '<rect x="18" y="22" width="28" height="20" rx="2" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4"/>\n'
            '    <polyline points="19,24 32,34 45,24" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4" stroke-linecap="round" '
            'stroke-linejoin="round"/>'
        ),
    ),
    "bell_alert": GlyphSpec(
        glyph_id="bell_alert",
        description="Minimal notification bell silhouette",
        svg_markup=(
            '<path d="M22,38 L42,38 L40,34 L40,28 A8,8 0 0,0 24,28 '
            'L24,34 Z" fill="none" stroke="#FFFFFF" stroke-width="3.4" '
            'stroke-linejoin="round"/>\n'
            '    <line x1="29" y1="43" x2="35" y2="43" stroke="#FFFFFF" '
            'stroke-width="3.8" stroke-linecap="round"/>'
        ),
    ),
    "compass_nav": GlyphSpec(
        glyph_id="compass_nav",
        description="Outer ring with diagonal needle diamond",
        svg_markup=(
            '<circle cx="32" cy="32" r="14" fill="none" stroke="#FFFFFF" '
            'stroke-width="3.4"/>\n'
            '    <polygon points="38,26 34,34 26,38 30,30" fill="#FFFFFF"/>'
        ),
    ),
    "camera_lens": GlyphSpec(
        glyph_id="camera_lens",
        description="Rounded body with bold circular aperture",
        svg_markup=(
            '<path d="M18,25 L24,25 L27,21 L37,21 L40,25 L46,25 '
            'L46,43 L18,43 Z" fill="none" stroke="#FFFFFF" stroke-width="3.4" '
            'stroke-linejoin="round"/>\n'
            '    <circle cx="32" cy="34" r="5" fill="none" stroke="#FFFFFF" '
            'stroke-width="3.4"/>'
        ),
    ),
    "play_triangle": GlyphSpec(
        glyph_id="play_triangle",
        description="Bold geometric right-pointing play triangle",
        svg_markup='<polygon points="24,19 45,32 24,45" fill="#FFFFFF"/>',
    ),
    "waveform_bars": GlyphSpec(
        glyph_id="waveform_bars",
        description="Five symmetrical vertical audio frequency bars",
        svg_markup=(
            '<line x1="18" y1="28" x2="18" y2="36" stroke="#FFFFFF" '
            'stroke-width="3.6" stroke-linecap="round"/>\n'
            '    <line x1="25" y1="23" x2="25" y2="41" stroke="#FFFFFF" '
            'stroke-width="3.6" stroke-linecap="round"/>\n'
            '    <line x1="32" y1="18" x2="32" y2="46" stroke="#FFFFFF" '
            'stroke-width="3.6" stroke-linecap="round"/>\n'
            '    <line x1="39" y1="23" x2="39" y2="41" stroke="#FFFFFF" '
            'stroke-width="3.6" stroke-linecap="round"/>\n'
            '    <line x1="46" y1="28" x2="46" y2="36" stroke="#FFFFFF" '
            'stroke-width="3.6" stroke-linecap="round"/>'
        ),
    ),
    "code_brackets": GlyphSpec(
        glyph_id="code_brackets",
        description="Paired angular brackets",
        svg_markup=(
            '<polyline points="27,22 18,32 27,42" fill="none" '
            'stroke="#FFFFFF" stroke-width="4" stroke-linecap="round" '
            'stroke-linejoin="round"/>\n'
            '    <polyline points="37,22 46,32 37,42" fill="none" '
            'stroke="#FFFFFF" stroke-width="4" stroke-linecap="round" '
            'stroke-linejoin="round"/>'
        ),
    ),
    "git_branch": GlyphSpec(
        glyph_id="git_branch",
        description="Trunk line splitting to an offset branch node",
        svg_markup=(
            '<line x1="24" y1="18" x2="24" y2="46" stroke="#FFFFFF" '
            'stroke-width="3.6" stroke-linecap="round"/>\n'
            '    <path d="M24,38 C24,31 40,33 40,26" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.6" stroke-linecap="round"/>\n'
            '    <circle cx="24" cy="21" r="3.5" fill="#FFFFFF"/>\n'
            '    <circle cx="24" cy="43" r="3.5" fill="#FFFFFF"/>\n'
            '    <circle cx="40" cy="23" r="3.5" fill="#FFFFFF"/>'
        ),
    ),
    "cube_layers": GlyphSpec(
        glyph_id="cube_layers",
        description="Stacked twin isometric layers",
        svg_markup=(
            '<polygon points="32,17 46,24 32,31 18,24" fill="#FFFFFF"/>\n'
            '    <polyline points="18,32 32,39 46,32" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.6" stroke-linecap="round" '
            'stroke-linejoin="round"/>\n'
            '    <polyline points="18,39 32,46 46,39" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.6" stroke-linecap="round" '
            'stroke-linejoin="round"/>'
        ),
    ),
    "bolt_flash": GlyphSpec(
        glyph_id="bolt_flash",
        description="Crisp angular lightning bolt",
        svg_markup=(
            '<polygon points="34,17 20,34 31,34 29,47 44,29 33,29" '
            'fill="#FFFFFF"/>'
        ),
    ),
    "wallet_card": GlyphSpec(
        glyph_id="wallet_card",
        description="Minimal card rectangle with chip notch",
        svg_markup=(
            '<rect x="18" y="22" width="28" height="20" rx="2.5" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4"/>\n'
            '    <line x1="18" y1="29" x2="46" y2="29" stroke="#FFFFFF" '
            'stroke-width="3.6"/>\n'
            '    <rect x="35" y="34" width="6" height="4" rx="1" '
            'fill="#FFFFFF"/>'
        ),
    ),
    "cart_bag": GlyphSpec(
        glyph_id="cart_bag",
        description="Geometric shopping tote with arched handle",
        svg_markup=(
            '<path d="M25,26 L25,23 A7,7 0 0,1 39,23 L39,26" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4" stroke-linecap="round"/>\n'
            '    <polygon points="20,26 44,26 46,45 18,45" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4" stroke-linejoin="round"/>'
        ),
    ),
    "book_open": GlyphSpec(
        glyph_id="book_open",
        description="Symmetrical open two-page book spread",
        svg_markup=(
            '<path d="M32,23 C28,20 22,20 18,22 L18,43 C22,41 28,41 32,44 '
            'C36,41 42,41 46,43 L46,22 C42,20 36,20 32,23 Z" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.4" stroke-linejoin="round"/>\n'
            '    <line x1="32" y1="23" x2="32" y2="44" stroke="#FFFFFF" '
            'stroke-width="3.2"/>'
        ),
    ),
    "flask_lab": GlyphSpec(
        glyph_id="flask_lab",
        description="Geometric conical laboratory flask",
        svg_markup=(
            '<line x1="26" y1="19" x2="38" y2="19" stroke="#FFFFFF" '
            'stroke-width="3.6" stroke-linecap="round"/>\n'
            '    <path d="M28,19 L28,28 L19,44 L45,44 L36,28 L36,19" '
            'fill="none" stroke="#FFFFFF" stroke-width="3.4" '
            'stroke-linejoin="round"/>'
        ),
    ),
    "pulse_health": GlyphSpec(
        glyph_id="pulse_health",
        description="Clean horizontal ECG heartbeat spike",
        svg_markup=(
            '<polyline points="17,32 24,32 28,21 34,43 38,32 47,32" '
            'fill="none" stroke="#FFFFFF" stroke-width="3.8" '
            'stroke-linecap="round" stroke-linejoin="round"/>'
        ),
    ),
    "globe_grid": GlyphSpec(
        glyph_id="globe_grid",
        description="Circle with meridian arc and equator line",
        svg_markup=(
            '<circle cx="32" cy="32" r="14" fill="none" stroke="#FFFFFF" '
            'stroke-width="3.4"/>\n'
            '    <ellipse cx="32" cy="32" rx="6.5" ry="14" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.2"/>\n'
            '    <line x1="18" y1="32" x2="46" y2="32" stroke="#FFFFFF" '
            'stroke-width="3.2"/>'
        ),
    ),
    "search_glass": GlyphSpec(
        glyph_id="search_glass",
        description="Bold magnifying circle with 45-degree handle",
        svg_markup=(
            '<circle cx="29" cy="29" r="10" fill="none" stroke="#FFFFFF" '
            'stroke-width="3.8"/>\n'
            '    <line x1="36.5" y1="36.5" x2="45" y2="45" stroke="#FFFFFF" '
            'stroke-width="4.2" stroke-linecap="round"/>'
        ),
    ),
    "sliders_tune": GlyphSpec(
        glyph_id="sliders_tune",
        description="Two horizontal tracks with opposing circular knobs",
        svg_markup=(
            '<line x1="18" y1="25" x2="46" y2="25" stroke="#FFFFFF" '
            'stroke-width="3.4" stroke-linecap="round"/>\n'
            '    <circle cx="27" cy="25" r="4" fill="#FFFFFF"/>\n'
            '    <line x1="18" y1="39" x2="46" y2="39" stroke="#FFFFFF" '
            'stroke-width="3.4" stroke-linecap="round"/>\n'
            '    <circle cx="37" cy="39" r="4" fill="#FFFFFF"/>'
        ),
    ),
    "cube_box": GlyphSpec(
        glyph_id="cube_box",
        description="Isometric package crate with center seam",
        svg_markup=(
            '<polygon points="32,17 45,24 45,40 32,47 19,40 19,24" '
            'fill="none" stroke="#FFFFFF" stroke-width="3.4" '
            'stroke-linejoin="round"/>\n'
            '    <polyline points="19,24 32,31 45,24" fill="none" '
            'stroke="#FFFFFF" stroke-width="3.2" stroke-linejoin="round"/>\n'
            '    <line x1="32" y1="31" x2="32" y2="47" stroke="#FFFFFF" '
            'stroke-width="3.2"/>'
        ),
    ),
    "rocket_launch": GlyphSpec(
        glyph_id="rocket_launch",
        description="Minimal upward geometric rocket silhouette",
        svg_markup=(
            '<path d="M32,17 C38,23 39,32 37,39 L27,39 '
            'C25,32 26,23 32,17 Z" fill="none" stroke="#FFFFFF" '
            'stroke-width="3.4" stroke-linejoin="round"/>\n'
            '    <path d="M27,33 L21,39 L27,39 M37,33 L43,39 L37,39" '
            'fill="none" stroke="#FFFFFF" stroke-width="3.2" '
            'stroke-linejoin="round"/>\n'
            '    <line x1="32" y1="43" x2="32" y2="47" stroke="#FFFFFF" '
            'stroke-width="3.6" stroke-linecap="round"/>'
        ),
    ),
}


ASSIGNED_APPS: tuple[AssignedAppLogo, ...] = (
    AssignedAppLogo("tasks", "check_mark", "#7C3AED", "#22FF88"),
    AssignedAppLogo("annotations", "folded_page", "#22D3EE", "#7C3AED"),
    AssignedAppLogo("certifications", "star_seal", "#22FF88", "#7C3AED"),
    AssignedAppLogo("cortex", "neural_hub", "#7C3AED", "#22D3EE"),
    AssignedAppLogo("parallax", "dual_portal", "#22D3EE", "#22FF88"),
    AssignedAppLogo("reports", "bar_signal", "#22FF88", "#22D3EE"),
    AssignedAppLogo("oryzelo", "elo_diamond", "#7C3AED", "#22FF88"),
)


def validate_registry() -> None:
    if len(GLYPH_REGISTRY) != 36:
        raise ValueError(
            f"Expected exactly 36 glyphs in GLYPH_REGISTRY, got {len(GLYPH_REGISTRY)}"
        )

    for glyph_id, spec in GLYPH_REGISTRY.items():
        if glyph_id != spec.glyph_id:
            raise ValueError(f"Mismatched glyph_id key: {glyph_id}")
        wrapped = (
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">'
            f"<g>{spec.svg_markup}</g></svg>"
        )
        if "<text" in wrapped.lower():
            raise ValueError(f"Glyph {glyph_id} must not contain <text> markup")
        root = ET.fromstring(wrapped)
        primitives = list(root[0])
        if not (1 <= len(primitives) <= 5):
            raise ValueError(
                f"Glyph {glyph_id} must have 1 to 5 primitives, got {len(primitives)}"
            )
        for elem in primitives:
            stroke = elem.attrib.get("stroke")
            fill = elem.attrib.get("fill")
            if stroke is not None and stroke != "#FFFFFF":
                raise ValueError(f"Glyph {glyph_id} invalid stroke color: {stroke}")
            if fill is not None and fill not in {"#FFFFFF", "none"}:
                raise ValueError(f"Glyph {glyph_id} invalid fill color: {fill}")
            sw = elem.attrib.get("stroke-width")
            if sw is not None and float(sw) < 3.2:
                raise ValueError(
                    f"Glyph {glyph_id} stroke-width {sw} must be >= 3.2"
                )

    assigned_glyphs: list[str] = []
    assigned_slugs: list[str] = []
    for entry in ASSIGNED_APPS:
        if entry.slug in assigned_slugs:
            raise ValueError(f"Duplicate app slug: {entry.slug}")
        assigned_slugs.append(entry.slug)
        if entry.glyph_id not in GLYPH_REGISTRY:
            raise ValueError(
                f"App {entry.slug} references unknown glyph_id: {entry.glyph_id}"
            )
        if entry.accent_primary not in ALLOWED_ACCENTS:
            raise ValueError(
                f"App {entry.slug} invalid accent_primary: {entry.accent_primary}"
            )
        if entry.accent_secondary not in ALLOWED_ACCENTS:
            raise ValueError(
                f"App {entry.slug} invalid accent_secondary: {entry.accent_secondary}"
            )
        if entry.accent_primary == entry.accent_secondary:
            raise ValueError(
                f"App {entry.slug} accent_primary and accent_secondary must differ"
            )
        assigned_glyphs.append(entry.glyph_id)

    if len(assigned_glyphs) != len(set(assigned_glyphs)):
        raise ValueError("Duplicate glyph_id detected across ASSIGNED_APPS")


def render_cube_svg(entry: AssignedAppLogo, size: int = 64) -> str:
    glyph = GLYPH_REGISTRY[entry.glyph_id]
    return (
        f'<svg width="{size}" height="{size}" viewBox="0 0 64 64" '
        'xmlns="http://www.w3.org/2000/svg">\n'
        f'  <polygon points="4,14 13,5 13,51 4,60" fill="{entry.accent_secondary}"/>\n'
        f'  <polygon points="4,60 13,51 59,51 50,60" fill="{entry.accent_primary}"/>\n'
        '  <rect x="13" y="5" width="46" height="46" fill="#171920"/>\n'
        '  <polyline points="13,5 13,51 59,51" fill="none" stroke="#FFFFFF" stroke-width="1.8"/>\n'
        '  <line x1="13" y1="51" x2="4" y2="60" stroke="#FFFFFF" stroke-width="1.8"/>\n'
        '  <g transform="translate(4,-4)">\n'
        f'    {glyph.svg_markup}\n'
        '  </g>\n'
        '</svg>\n'
    )


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def rasterize_svg(svg_path: Path, png_path: Path, px: int) -> None:
    if not RSVG_CONVERT.exists():
        raise FileNotFoundError(f"Missing required rasterizer: {RSVG_CONVERT}")
    subprocess.run(
        [
            str(RSVG_CONVERT),
            "-w",
            str(px),
            "-h",
            str(px),
            str(svg_path),
            "-o",
            str(png_path),
        ],
        check=True,
    )


def find_domain_api_env(repo_root: Path, explicit_env: Path | None) -> Path:
    if explicit_env is not None:
        return explicit_env
    for candidate_base in [repo_root, *repo_root.parents]:
        candidate = candidate_base / "domain" / "domain_api" / ".env"
        if candidate.is_file():
            return candidate
    raise FileNotFoundError(
        "Could not locate domain/domain_api/.env; pass --env-file explicitly."
    )


def parse_env_file(env_path: Path) -> dict[str, str]:
    values: dict[str, str] = {}
    for raw_line in env_path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, val = line.split("=", 1)
        key = key.strip()
        val = val.strip().strip('"').strip("'")
        values[key] = val
    return values


def upload_file_to_fsm(
    *,
    endpoint: str,
    app_name: str,
    app_key: str,
    album: str,
    file_path: Path,
) -> str:
    boundary = f"----asodya-{uuid.uuid4().hex}"
    content_type = mimetypes.guess_type(file_path.name)[0] or "application/octet-stream"
    if file_path.suffix == ".svg":
        content_type = "image/svg+xml"
    body_bytes = file_path.read_bytes()

    parts: list[bytes] = []
    for field_name, field_val in (("album", album), ("force", "false")):
        parts.append(
            (
                f"--{boundary}\r\n"
                f'Content-Disposition: form-data; name="{field_name}"\r\n\r\n'
                f"{field_val}\r\n"
            ).encode("utf-8")
        )
    parts.append(
        (
            f"--{boundary}\r\n"
            f'Content-Disposition: form-data; name="file"; filename="{file_path.name}"\r\n'
            f"Content-Type: {content_type}\r\n\r\n"
        ).encode("utf-8")
        + body_bytes
        + f"\r\n--{boundary}--\r\n".encode("utf-8")
    )
    payload = b"".join(parts)

    url = f"{endpoint.rstrip('/')}/{app_name}/media"
    req = urllib.request.Request(
        url,
        data=payload,
        method="POST",
        headers={
            "Authorization": f"Bearer {app_key}",
            "Content-Type": f"multipart/form-data; boundary={boundary}",
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            if resp.status not in (200, 201):
                raise RuntimeError(f"FSM upload failed for {file_path.name}: HTTP {resp.status}")
            data = json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        raise RuntimeError(
            f"FSM HTTP error for {file_path.name}: {exc.code}"
        ) from exc

    key = str(data.get("item", {}).get("key", ""))
    if not key:
        raise RuntimeError(f"FSM returned empty media key for {file_path.name}")
    return key


def build_registry_payload(
    *,
    generated_files: list[Path],
    fsm_keys: dict[str, str],
) -> dict[str, object]:
    assigned_glyph_ids = {entry.glyph_id for entry in ASSIGNED_APPS}
    unassigned_glyphs = [
        {
            "glyph_id": spec.glyph_id,
            "description": spec.description,
        }
        for spec in GLYPH_REGISTRY.values()
        if spec.glyph_id not in assigned_glyph_ids
    ]

    assigned_apps_list = []
    for entry in ASSIGNED_APPS:
        svg_name = f"{entry.slug}.svg"
        png_names = [f"{entry.slug}_{px}.png" for px in PNG_SIZES]
        app_files: dict[str, dict[str, object]] = {}
        for fname in [svg_name, *png_names]:
            fpath = next(p for p in generated_files if p.name == fname)
            file_info: dict[str, object] = {
                "sha256": sha256_file(fpath),
                "size_bytes": fpath.stat().st_size,
            }
            if fname in fsm_keys:
                file_info["fsm_key"] = fsm_keys[fname]
            app_files[fname] = file_info

        assigned_apps_list.append(
            {
                "slug": entry.slug,
                "glyph_id": entry.glyph_id,
                "accent_primary": entry.accent_primary,
                "accent_secondary": entry.accent_secondary,
                "svg": svg_name,
                "pngs": png_names,
                "files": app_files,
            }
        )

    return {
        "standard": "AS3.LOGO.DETERMINISTIC.v2",
        "fsm_album": FSM_ALBUM,
        "parent_portals_main_logo": "asodya_logo.png",
        "parent_portals": ["asodya", "profile", "supports", "admin"],
        "total_glyphs": len(GLYPH_REGISTRY),
        "assigned_count": len(ASSIGNED_APPS),
        "available_count": len(unassigned_glyphs),
        "assigned_apps": assigned_apps_list,
        "available_glyphs": unassigned_glyphs,
    }


def check_existing_outputs(logos_dir: Path) -> None:
    for entry in ASSIGNED_APPS:
        svg_path = logos_dir / f"{entry.slug}.svg"
        if not svg_path.is_file():
            raise FileNotFoundError(f"Missing SVG: {svg_path}")
        expected_svg = render_cube_svg(entry)
        actual_svg = svg_path.read_text(encoding="utf-8")
        if actual_svg != expected_svg:
            raise ValueError(f"Outdated SVG content in {svg_path}")
        if "<text" in actual_svg.lower():
            raise ValueError(f"Unexpected <text> element in {svg_path}")
        for px in PNG_SIZES:
            png_path = logos_dir / f"{entry.slug}_{px}.png"
            if not png_path.is_file() or png_path.stat().st_size == 0:
                raise FileNotFoundError(f"Missing or empty PNG: {png_path}")

    registry_path = logos_dir / "logo_registry.json"
    if not registry_path.is_file():
        raise FileNotFoundError(f"Missing registry file: {registry_path}")
    registry = json.loads(registry_path.read_text(encoding="utf-8"))
    if registry.get("total_glyphs") != 36:
        raise ValueError("logo_registry.json total_glyphs must equal 36")
    if registry.get("assigned_count") != len(ASSIGNED_APPS):
        raise ValueError("logo_registry.json assigned_count mismatch")
    if registry.get("available_count") != 36 - len(ASSIGNED_APPS):
        raise ValueError("logo_registry.json available_count mismatch")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Generate deterministic L1 Extruded Asodya Cube Mark logos."
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Validate registry invariants and verify committed SVG/PNG/JSON assets.",
    )
    parser.add_argument(
        "--upload-fsm",
        action="store_true",
        help="Archive all generated SVG and PNG files to FSM album asodya-ui-logos.",
    )
    parser.add_argument(
        "--env-file",
        type=Path,
        default=None,
        help="Optional path to domain_api .env file for FSM credentials.",
    )
    parser.add_argument(
        "--fsm-endpoint",
        type=str,
        default=None,
        help="Optional FSM media endpoint override (defaults to .env or http://127.0.0.1:8484).",
    )
    args = parser.parse_args(argv)

    validate_registry()

    repo_root = Path(__file__).resolve().parent.parent
    logos_dir = repo_root / "lib" / "presentation" / "assets" / "logos"
    if not logos_dir.is_dir():
        raise FileNotFoundError(f"Logo asset directory not found: {logos_dir}")

    if args.check:
        check_existing_outputs(logos_dir)
        print(
            f"CHECK OK: {len(GLYPH_REGISTRY)} unique glyphs, "
            f"{len(ASSIGNED_APPS)} apps, {len(ASSIGNED_APPS) * 4} logo assets."
        )
        return 0

    generated_files: list[Path] = []
    for entry in ASSIGNED_APPS:
        svg_path = logos_dir / f"{entry.slug}.svg"
        svg_path.write_text(render_cube_svg(entry), encoding="utf-8")
        generated_files.append(svg_path)
        for px in PNG_SIZES:
            png_path = logos_dir / f"{entry.slug}_{px}.png"
            rasterize_svg(svg_path, png_path, px)
            generated_files.append(png_path)

    fsm_keys: dict[str, str] = {}
    if args.upload_fsm:
        env_path = find_domain_api_env(repo_root, args.env_file)
        env_vals = parse_env_file(env_path)
        app_name = env_vals.get("FSM_APP_NAME", "domain_api")
        app_key = env_vals.get("FSM_APP_KEY", "")
        endpoint = (
            args.fsm_endpoint
            or env_vals.get("FSM_MEDIA_ENDPOINT")
            or "http://127.0.0.1:8484"
        )
        if not app_key:
            raise RuntimeError("FSM_APP_KEY is empty in domain_api .env")
        for fpath in generated_files:
            fsm_key = upload_file_to_fsm(
                endpoint=endpoint,
                app_name=app_name,
                app_key=app_key,
                album=FSM_ALBUM,
                file_path=fpath,
            )
            fsm_keys[fpath.name] = fsm_key
            print(f"FSM ARCHIVED: {fpath.name} -> key={fsm_key}")

    registry_path = logos_dir / "logo_registry.json"
    existing_fsm_keys: dict[str, str] = {}
    if not args.upload_fsm and registry_path.is_file():
        try:
            prev = json.loads(registry_path.read_text(encoding="utf-8"))
            for app_item in prev.get("assigned_apps", []):
                for fname, fmeta in app_item.get("files", {}).items():
                    if "fsm_key" in fmeta:
                        existing_fsm_keys[fname] = str(fmeta["fsm_key"])
        except Exception:
            existing_fsm_keys = {}

    payload = build_registry_payload(
        generated_files=generated_files,
        fsm_keys=fsm_keys if args.upload_fsm else existing_fsm_keys,
    )
    registry_path.write_text(
        json.dumps(payload, indent=2) + "\n",
        encoding="utf-8",
    )

    print(
        f"GENERATED {len(generated_files)} assets ({len(ASSIGNED_APPS)} SVGs + "
        f"{len(ASSIGNED_APPS) * len(PNG_SIZES)} PNGs), "
        f"registry={registry_path.name}, fsm_archived={len(fsm_keys)}."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
