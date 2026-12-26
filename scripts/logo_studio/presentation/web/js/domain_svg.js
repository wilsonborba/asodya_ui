/* Domain Layer: Zero-AI Pure Mathematical SVG Engine (26 Geo Glyphs + 72 Two-Part Icons) */

window.LogoDomain = (function () {
  const PALETTE = [
    { hex: "#0D0F14", label: "Obsidian" },
    { hex: "#1B1F2C", label: "Deep Slate" },
    { hex: "#8C52FF", label: "Purple" },
    { hex: "#0EA5E9", label: "Sky Cyan" },
    { hex: "#22D3EE", label: "Bright Cyan" },
    { hex: "#65E800", label: "Lime" },
    { hex: "#FFFFFF", label: "White" },
  ];

  const SYMBOLS = [
    // Work (12)
    { id: "check", label: "Check", cat: "work" },
    { id: "checklist", label: "Todo", cat: "work" },
    { id: "page", label: "Page", cat: "work" },
    { id: "book", label: "Book", cat: "work" },
    { id: "pen", label: "Stylus", cat: "work" },
    { id: "calendar", label: "Calendar", cat: "work" },
    { id: "clock", label: "Clock", cat: "work" },
    { id: "folder", label: "Folder", cat: "work" },
    { id: "kanban", label: "Kanban", cat: "work" },
    { id: "briefcase", label: "Case", cat: "work" },
    { id: "inbox", label: "Inbox", cat: "work" },
    { id: "flag", label: "Flag", cat: "work" },
    // Data (12)
    { id: "spark", label: "Spark", cat: "data" },
    { id: "bars", label: "3-Bars", cat: "data" },
    { id: "pie", label: "Pie", cat: "data" },
    { id: "linechart", label: "Trend", cat: "data" },
    { id: "brain", label: "Neural", cat: "data" },
    { id: "orbit", label: "Orbit", cat: "data" },
    { id: "database", label: "Database", cat: "data" },
    { id: "pulse", label: "Pulse", cat: "data" },
    { id: "funnel", label: "Funnel", cat: "data" },
    { id: "radar", label: "Radar", cat: "data" },
    { id: "gauge", label: "Gauge", cat: "data" },
    { id: "network", label: "Nodes", cat: "data" },
    // Cyber (12)
    { id: "shield", label: "Shield", cat: "cyber" },
    { id: "lock", label: "Lock", cat: "cyber" },
    { id: "key", label: "Key", cat: "cyber" },
    { id: "bolt", label: "Bolt", cat: "cyber" },
    { id: "code", label: "Code", cat: "cyber" },
    { id: "terminal", label: "Terminal", cat: "cyber" },
    { id: "cpu", label: "Chip", cat: "cyber" },
    { id: "cloud", label: "Cloud", cat: "cyber" },
    { id: "server", label: "Server", cat: "cyber" },
    { id: "rocket", label: "Rocket", cat: "cyber" },
    { id: "bot", label: "CyberBot", cat: "cyber" },
    { id: "gear", label: "Gear", cat: "cyber" },
    // Geo (12)
    { id: "beams", label: "5-Beams", cat: "geo" },
    { id: "prism", label: "Prism", cat: "geo" },
    { id: "layers", label: "Parallax", cat: "geo" },
    { id: "cube", label: "IsoCube", cat: "geo" },
    { id: "hex", label: "HexCut", cat: "geo" },
    { id: "diamond", label: "Gem", cat: "geo" },
    { id: "ring", label: "SplitRing", cat: "geo" },
    { id: "chevron", label: "Chevrons", cat: "geo" },
    { id: "hourglass", label: "Hourglass", cat: "geo" },
    { id: "infinity", label: "TwinLoop", cat: "geo" },
    { id: "slash", label: "Slashes", cat: "geo" },
    { id: "cross", label: "PlusCut", cat: "geo" },
    // UI (12)
    { id: "bubble", label: "Support", cat: "ui" },
    { id: "user", label: "Profile", cat: "ui" },
    { id: "users", label: "Team", cat: "ui" },
    { id: "grid", label: "Admin", cat: "ui" },
    { id: "target", label: "Goal", cat: "ui" },
    { id: "play", label: "Play", cat: "ui" },
    { id: "compass", label: "Compass", cat: "ui" },
    { id: "bell", label: "Alert", cat: "ui" },
    { id: "eye", label: "Vision", cat: "ui" },
    { id: "search", label: "Search", cat: "ui" },
    { id: "tag", label: "Tag", cat: "ui" },
    { id: "pin", label: "Pin", cat: "ui" },
    // Cuts (12)
    { id: "star", label: "Star", cat: "cut" },
    { id: "arc", label: "DualArc", cat: "cut" },
    { id: "wave", label: "Wave", cat: "cut" },
    { id: "split_circle", label: "HalfDisc", cat: "cut" },
    { id: "quad", label: "QuadCut", cat: "cut" },
    { id: "corners", label: "Brackets", cat: "cut" },
    { id: "bridge", label: "Bridge", cat: "cut" },
    { id: "gate", label: "Portal", cat: "cut" },
    { id: "arrow_ne", label: "Launch", cat: "cut" },
    { id: "loop", label: "Cycle", cat: "cut" },
    { id: "steps", label: "Steps", cat: "cut" },
    { id: "crown", label: "Crown", cat: "cut" },
  ];

  const DEFAULT_APPS = [
    { id: "tasks", name: "Tasks", letter: "T", code2: "TS", symbol: "check", bg1: "#8C52FF", bg2: "#22D3EE", fg: "#FFFFFF", acc: "#22D3EE" },
    { id: "annotations", name: "Annotations", letter: "A", code2: "AN", symbol: "page", bg1: "#0EA5E9", bg2: "#8C52FF", fg: "#FFFFFF", acc: "#8C52FF" },
    { id: "certifications", name: "Certifications", letter: "C", code2: "CE", symbol: "shield", bg1: "#65E800", bg2: "#0D0F14", fg: "#0D0F14", acc: "#22D3EE" },
    { id: "cortex", name: "Cortex", letter: "X", code2: "CX", symbol: "spark", bg1: "#0D0F14", bg2: "#8C52FF", fg: "#FFFFFF", acc: "#22D3EE" },
    { id: "reports", name: "Reports", letter: "R", code2: "RP", symbol: "bars", bg1: "#0D0F14", bg2: "#65E800", fg: "#65E800", acc: "#8C52FF" },
    { id: "parallax", name: "Parallax", letter: "P", code2: "PX", symbol: "layers", bg1: "#0D0F14", bg2: "#0EA5E9", fg: "#22D3EE", acc: "#65E800" },
    { id: "oryzelo", name: "Oryzelo", letter: "O", code2: "OZ", symbol: "wave", bg1: "#1B1F2C", bg2: "#65E800", fg: "#FFFFFF", acc: "#8C52FF" },
  ];

  const FONT_STACK = "'Noto Sans Thai', 'Noto Looped Thai', 'Loma', 'Ubuntu', 'Inter', system-ui, sans-serif";

  function escapeXml(str) {
    return String(str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&apos;");
  }

  function splitGraphemes(raw, maxCount = 3) {
    const clean = String(raw || "").replace(/[\u0000-\u001F\u007F]/g, "");
    if (!clean) return [];
    let units = [];
    if (typeof Intl !== "undefined" && Intl.Segmenter) {
      const seg = new Intl.Segmenter("th", { granularity: "grapheme" });
      for (const item of seg.segment(clean)) {
        units.push(item.segment);
      }
    } else {
      const re = /[^\u0300-\u036F\u0E31\u0E34-\u0E3A\u0E47-\u0E4E][\u0300-\u036F\u0E31\u0E34-\u0E3A\u0E47-\u0E4E]*/g;
      units = clean.match(re) || [];
    }
    return units.slice(0, maxCount);
  }

  function clampText(raw, maxCount = 3) {
    return splitGraphemes(raw, maxCount).join("");
  }

  function geoGlyph60(ch, fg, acc, showBar = false) {
    const u = ch.length === 1 && /[a-z]/.test(ch) ? ch.toUpperCase() : ch;
    const t = 14;
    const g = {
      A: `<polygon points="30,0 60,84 45,84 30,38 15,84 0,84" fill="${fg}"/><polygon points="15,52 47,38 51,50 19,64" fill="${acc}"/>`,
      B: `<rect x="4" y="0" width="${t}" height="84" rx="2" fill="${fg}"/><path d="M18 0 H40 A20 20 0 0 1 40 40 H18 V27 H36 A7 7 0 0 0 36 13 H18 Z" fill="${fg}"/><path d="M18 42 H44 A21 21 0 0 1 44 84 H18 V70 H40 A7 7 0 0 0 40 56 H18 Z" fill="${acc}"/>`,
      C: `<path d="M56 22 L42 6 H18 L4 22 V62 L18 78 H42 L56 62 L45 52 L37 62 H23 L18 56 V28 L23 22 H37 L45 32 Z" fill="${fg}"/><rect x="34" y="36" width="22" height="12" rx="2" fill="${acc}"/>`,
      D: `<rect x="4" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><path d="M18 2 H38 L56 20 V64 L38 82 H18 V68 H33 L42 59 V25 L33 16 H18 Z" fill="${fg}"/><rect x="24" y="36" width="18" height="12" rx="2" fill="${acc}"/>`,
      E: `<rect x="6" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><rect x="20" y="2" width="36" height="${t}" rx="2" fill="${fg}"/><rect x="20" y="35" width="30" height="${t}" rx="2" fill="${acc}"/><rect x="20" y="68" width="36" height="${t}" rx="2" fill="${fg}"/>`,
      F: `<rect x="6" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><rect x="20" y="2" width="36" height="${t}" rx="2" fill="${fg}"/><rect x="20" y="35" width="30" height="${t}" rx="2" fill="${acc}"/>`,
      G: `<path d="M56 22 L42 6 H18 L4 22 V62 L18 78 H44 L56 64 V38 H32 V51 H42 V59 L37 64 H23 L18 58 V26 L23 20 H37 L45 29 Z" fill="${fg}"/><rect x="32" y="38" width="24" height="13" rx="2" fill="${acc}"/>`,
      H: `<rect x="4" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><rect x="42" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><rect x="18" y="35" width="24" height="${t}" rx="2" fill="${acc}"/>`,
      I: `<rect x="10" y="2" width="40" height="${t}" rx="2" fill="${acc}"/><rect x="23" y="16" width="${t}" height="52" rx="2" fill="${fg}"/><rect x="10" y="68" width="40" height="${t}" rx="2" fill="${fg}"/>`,
      J: `<rect x="14" y="2" width="38" height="${t}" rx="2" fill="${acc}"/><path d="M36 16 H50 V62 L34 80 H14 L4 68 L14 58 L20 66 H30 L36 58 Z" fill="${fg}"/>`,
      K: `<rect x="4" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><polygon points="40,2 56,2 24,42 18,36" fill="${acc}"/><polygon points="18,42 32,42 56,82 40,82" fill="${fg}"/>`,
      L: `<rect x="8" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><rect x="22" y="68" width="34" height="${t}" rx="2" fill="${acc}"/>`,
      M: `<rect x="2" y="2" width="13" height="80" rx="2" fill="${fg}"/><rect x="45" y="2" width="13" height="80" rx="2" fill="${fg}"/><polygon points="15,2 30,36 45,2 45,24 30,56 15,24" fill="${acc}"/>`,
      N: `<rect x="4" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><polygon points="16,2 44,54 44,82 16,30" fill="${acc}"/><rect x="42" y="2" width="${t}" height="80" rx="2" fill="${fg}"/>`,
      O: `<path d="M18 4 H42 L56 18 V66 L42 80 H18 L4 66 V18 Z M18 18 V66 H42 V18 Z" fill="${fg}" fill-rule="evenodd"/><rect x="42" y="18" width="14" height="48" rx="2" fill="${acc}"/>`,
      P: `<rect x="6" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><path d="M20 2 H44 L56 14 V38 L44 50 H20 V36 H40 V16 H20 Z" fill="${fg}"/><rect x="28" y="58" width="28" height="14" rx="2" fill="${acc}"/>`,
      Q: `<path d="M18 4 H42 L56 18 V62 L42 76 H18 L4 62 V18 Z M18 18 V62 H42 V18 Z" fill="${fg}" fill-rule="evenodd"/><polygon points="34,54 46,54 58,82 44,82" fill="${acc}"/>`,
      R: `<rect x="6" y="2" width="${t}" height="80" rx="2" fill="${fg}"/><path d="M20 2 H44 L56 14 V38 L44 50 H20 V36 H40 V16 H20 Z" fill="${fg}"/><polygon points="28,50 44,50 58,82 42,82" fill="${acc}"/>`,
      S: `<path d="M54 6 H16 L4 18 V36 L16 48 H42 V64 H6 V78 H44 L56 66 V46 L44 34 H18 V20 H54 Z" fill="${fg}"/><rect x="38" y="6" width="16" height="14" rx="2" fill="${acc}"/>`,
      T: `<path d="M2 14 H34 L54 2 L60 14 L38 28 H2 Z" fill="${fg}"/><rect x="23" y="24" width="${t}" height="58" rx="2" fill="${fg}"/><path d="M34 14 L54 2 L60 14 L38 28 Z" fill="${acc}"/>`,
      U: `<path d="M6 18 H20 V56 A10 10 0 0 0 40 56 V18 H54 V58 A24 24 0 0 1 6 58 Z" fill="${fg}"/><circle cx="30" cy="10" r="9" fill="${acc}"/>`,
      V: `<polygon points="2,2 18,2 30,56 42,2 58,2 38,82 22,82" fill="${fg}"/><polygon points="30,56 42,2 58,2 38,82" fill="${acc}"/>`,
      W: `<polygon points="0,2 14,2 21,54 30,22 39,54 46,2 60,2 48,82 36,82 30,52 24,82 12,82" fill="${fg}"/><polygon points="30,22 39,54 30,52 21,54" fill="${acc}"/>`,
      X: `<polygon points="4,2 20,2 56,82 40,82" fill="${fg}"/><polygon points="40,2 56,2 20,82 4,82" fill="${acc}"/>`,
      Y: `<polygon points="4,2 20,2 30,36 40,2 56,2 37,50 37,82 23,82 23,50" fill="${fg}"/><polygon points="30,36 40,2 56,2 37,50" fill="${acc}"/>`,
      Z: `<rect x="4" y="2" width="52" height="${t}" rx="2" fill="${fg}"/><polygon points="40,16 56,16 20,68 4,68" fill="${acc}"/><rect x="4" y="68" width="52" height="${t}" rx="2" fill="${fg}"/>`,
      "-": `<rect x="6" y="34" width="32" height="16" rx="3" fill="${fg}"/><rect x="38" y="34" width="16" height="16" rx="3" fill="${acc}"/>`,
      "_": `<rect x="4" y="66" width="36" height="14" rx="3" fill="${fg}"/><rect x="40" y="66" width="16" height="14" rx="3" fill="${acc}"/>`,
      "+": `<rect x="23" y="14" width="14" height="56" rx="3" fill="${fg}"/><rect x="2" y="35" width="56" height="14" rx="3" fill="${acc}"/>`,
      "/": `<polygon points="38,4 54,4 22,80 6,80" fill="${fg}"/><polygon points="38,4 54,4 42,32 26,32" fill="${acc}"/>`,
      "\\": `<polygon points="6,4 22,4 54,80 38,80" fill="${fg}"/><polygon points="34,52 46,52 54,80 38,80" fill="${acc}"/>`,
      ".": `<rect x="20" y="60" width="20" height="20" rx="5" fill="${acc}"/>`,
      ":": `<rect x="21" y="18" width="18" height="18" rx="4" fill="${fg}"/><rect x="21" y="54" width="18" height="18" rx="4" fill="${acc}"/>`,
      "=": `<rect x="6" y="22" width="48" height="14" rx="3" fill="${fg}"/><rect x="6" y="50" width="48" height="14" rx="3" fill="${acc}"/>`,
      "!": `<rect x="22" y="4" width="16" height="48" rx="3" fill="${fg}"/><rect x="22" y="62" width="16" height="18" rx="4" fill="${acc}"/>`,
      "#": `<rect x="14" y="6" width="11" height="72" rx="2" fill="${fg}"/><rect x="36" y="6" width="11" height="72" rx="2" fill="${fg}"/><rect x="4" y="22" width="52" height="11" rx="2" fill="${acc}"/><rect x="4" y="50" width="52" height="11" rx="2" fill="${acc}"/>`,
      "<": `<path d="M46 12 L14 42 L46 72" fill="none" stroke="${fg}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/><rect x="36" y="36" width="14" height="12" rx="2" fill="${acc}"/>`,
      ">": `<path d="M14 12 L46 42 L14 72" fill="none" stroke="${fg}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/><rect x="10" y="36" width="14" height="12" rx="2" fill="${acc}"/>`,
      "*": `<rect x="24" y="12" width="12" height="60" rx="3" fill="${fg}"/><rect x="24" y="12" width="12" height="60" rx="3" transform="rotate(60 30 42)" fill="${acc}"/><rect x="24" y="12" width="12" height="60" rx="3" transform="rotate(-60 30 42)" fill="${fg}"/>`,
    };
    if (g[u]) return g[u];
    const isThai = /[\u0E00-\u0E7F]/.test(u);
    const fs = isThai ? 66 : 74;
    const ty = showBar ? (isThai ? 58 : 64) : (isThai ? 64 : 68);
    const bar = showBar ? `<rect x="8" y="72" width="44" height="10" rx="2" fill="${acc}"/>` : "";
    return `<text x="30" y="${ty}" text-anchor="middle" fill="${fg}" font-family="${FONT_STACK}" font-size="${fs}" font-weight="800">${escapeXml(u)}</text>${bar}`;
  }

  function renderSymbolParts(sym, partA, partB) {
    const m = {
      check: `<path d="M-64 6 L-20 50 L66 -44" fill="none" stroke="${partA}" stroke-width="28" stroke-linecap="round" stroke-linejoin="round"/><path d="M32 -8 L66 -44" fill="none" stroke="${partB}" stroke-width="28" stroke-linecap="round"/>`,
      checklist: `<path d="M-70 -44 L-50 -24 L-18 -58" fill="none" stroke="${partB}" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/><rect x="-2" y="-50" width="72" height="20" rx="10" fill="${partA}"/><rect x="-70" y="-4" width="140" height="20" rx="10" fill="${partA}"/><rect x="-70" y="38" width="104" height="20" rx="10" fill="${partB}"/>`,
      page: `<path d="M-44 -70 H20 L60 -30 V64 A12 12 0 0 1 48 76 H-44 A12 12 0 0 1 -56 64 V-58 A12 12 0 0 1 -44 -70 Z" fill="${partA}"/><path d="M20 -70 L60 -30 H28 A8 8 0 0 1 20 -38 Z" fill="${partB}"/>`,
      book: `<path d="M-72 -56 H-16 A16 16 0 0 1 0 -40 V64 A16 16 0 0 0 -16 48 H-72 Z" fill="${partA}"/><path d="M72 -56 H16 A16 16 0 0 0 0 -40 V64 A16 16 0 0 1 16 48 H72 Z" fill="${partB}"/>`,
      pen: `<polygon points="36,-72 72,-36 -18,54 -64,64 -54,18" fill="${partA}"/><polygon points="18,-54 54,-18 72,-36 36,-72" fill="${partB}"/><polygon points="-54,18 -18,54 -64,64" fill="${partB}"/>`,
      calendar: `<rect x="-66" y="-54" width="132" height="122" rx="18" fill="${partA}"/><path d="M-66 -36 A18 18 0 0 1 -48 -54 H48 A18 18 0 0 1 66 -36 V-16 H-66 Z" fill="${partB}"/><rect x="-38" y="-74" width="18" height="34" rx="9" fill="${partB}"/><rect x="20" y="-74" width="18" height="34" rx="9" fill="${partB}"/>`,
      clock: `<circle cx="0" cy="0" r="68" fill="none" stroke="${partA}" stroke-width="20"/><path d="M0 -38 V4 L32 22" fill="none" stroke="${partB}" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>`,
      folder: `<path d="M-70 -56 H-14 L4 -36 H70 V58 A14 14 0 0 1 56 72 H-56 A14 14 0 0 1 -70 58 Z" fill="${partA}"/><path d="M-70 -56 H-14 L4 -36 H-70 Z" fill="${partB}"/>`,
      kanban: `<rect x="-70" y="-66" width="38" height="132" rx="10" fill="${partA}"/><rect x="-19" y="-66" width="38" height="86" rx="10" fill="${partB}"/><rect x="32" y="-66" width="38" height="112" rx="10" fill="${partA}"/>`,
      briefcase: `<path d="M-28 -44 V-60 A12 12 0 0 1 -16 -72 H16 A12 12 0 0 1 28 -60 V-44" fill="none" stroke="${partB}" stroke-width="16"/><rect x="-72" y="-44" width="144" height="108" rx="18" fill="${partA}"/><rect x="-72" y="-4" width="144" height="22" fill="${partB}"/>`,
      inbox: `<path d="M-70 0 H-32 L-18 22 H18 L32 0 H70 V52 A16 16 0 0 1 54 68 H-54 A16 16 0 0 1 -70 52 Z" fill="${partA}"/><path d="M0 -72 V-8 M-28 -34 L0 -6 L28 -34" fill="none" stroke="${partB}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>`,
      flag: `<rect x="-56" y="-74" width="18" height="148" rx="9" fill="${partB}"/><polygon points="-38,-70 66,-44 -38,-8" fill="${partA}"/>`,
      spark: `<path d="M0 -78 C10 -26 26 -10 78 0 C26 10 10 26 0 78 C-10 26 -26 10 -78 0 C-26 -10 -10 -26 0 -78 Z" fill="${partA}"/><polygon points="0,-24 24,0 0,24 -24,0" fill="${partB}"/>`,
      bars: `<rect x="-64" y="10" width="34" height="60" rx="9" fill="${partA}"/><rect x="-17" y="-28" width="34" height="98" rx="9" fill="${partA}"/><rect x="30" y="-68" width="34" height="138" rx="9" fill="${partB}"/>`,
      pie: `<path d="M-8 8 V-64 A72 72 0 1 0 64 8 Z" fill="${partA}"/><path d="M12 -12 H78 A66 66 0 0 0 12 -78 Z" fill="${partB}"/>`,
      linechart: `<path d="M-68 48 L-24 2 L14 26 L64 -42" fill="none" stroke="${partA}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/><circle cx="64" cy="-42" r="20" fill="${partB}"/>`,
      brain: `<path d="M-8 -68 C-46 -68 -68 -40 -68 -4 C-68 34 -44 68 -8 68 Z" fill="${partA}"/><path d="M8 -68 C46 -68 68 -40 68 -4 C68 34 44 68 8 68 Z" fill="${partB}"/>`,
      orbit: `<ellipse cx="0" cy="0" rx="74" ry="28" transform="rotate(35)" fill="none" stroke="${partA}" stroke-width="14"/><ellipse cx="0" cy="0" rx="74" ry="28" transform="rotate(-35)" fill="none" stroke="${partA}" stroke-width="14"/><circle cx="0" cy="0" r="22" fill="${partB}"/>`,
      database: `<ellipse cx="0" cy="-48" rx="60" ry="22" fill="${partB}"/><path d="M-60 -14 V10 A60 22 0 0 0 60 10 V-14 A60 22 0 0 1 -60 -14 Z" fill="${partA}"/><path d="M-60 28 V52 A60 22 0 0 0 60 52 V28 A60 22 0 0 1 -60 28 Z" fill="${partA}"/>`,
      pulse: `<path d="M-76 0 H-42 L-22 -56 L10 56 L36 -22 L52 0 H76" fill="none" stroke="${partA}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/><circle cx="-22" cy="-56" r="14" fill="${partB}"/>`,
      funnel: `<polygon points="-72,-66 72,-66 20,2 -20,2" fill="${partA}"/><polygon points="-20,12 20,12 20,70 -20,52" fill="${partB}"/>`,
      radar: `<circle cx="0" cy="0" r="68" fill="none" stroke="${partA}" stroke-width="14"/><circle cx="0" cy="0" r="34" fill="none" stroke="${partA}" stroke-width="12"/><path d="M0 0 L52 -46 A68 68 0 0 1 68 0 Z" fill="${partB}"/>`,
      gauge: `<path d="M-68 30 A68 68 0 1 1 68 30" fill="none" stroke="${partA}" stroke-width="22" stroke-linecap="round"/><path d="M0 24 L40 -26" stroke="${partB}" stroke-width="18" stroke-linecap="round"/><circle cx="0" cy="24" r="16" fill="${partB}"/>`,
      network: `<path d="M-46 38 L0 -46 L46 38 Z" fill="none" stroke="${partA}" stroke-width="16"/><circle cx="0" cy="-46" r="22" fill="${partB}"/><circle cx="-46" cy="38" r="20" fill="${partA}"/><circle cx="46" cy="38" r="20" fill="${partA}"/>`,
      shield: `<path d="M0 -76 L66 -52 V4 C66 44 36 68 0 82 C-36 68 -66 44 -66 4 V-52 Z" fill="${partA}"/><path d="M-32 2 L-10 26 L36 -22" fill="none" stroke="${partB}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>`,
      lock: `<path d="M-36 -14 V-38 A36 36 0 0 1 36 -38 V-14" fill="none" stroke="${partB}" stroke-width="22" stroke-linecap="round"/><rect x="-58" y="-18" width="116" height="86" rx="20" fill="${partA}"/><circle cx="0" cy="24" r="14" fill="${partB}"/>`,
      key: `<circle cx="-36" cy="0" r="34" fill="none" stroke="${partA}" stroke-width="20"/><rect x="-4" y="-10" width="76" height="20" rx="8" fill="${partB}"/><rect x="44" y="10" width="18" height="24" rx="4" fill="${partB}"/>`,
      bolt: `<polygon points="14,-80 -58,10 -4,10 -16,80 58,-10 4,-10" fill="${partA}"/><polygon points="14,-80 4,-10 58,-10" fill="${partB}"/>`,
      code: `<path d="M-30 -42 L-72 0 L-30 42" fill="none" stroke="${partA}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/><path d="M30 -42 L72 0 L30 42" fill="none" stroke="${partB}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/>`,
      terminal: `<path d="M-64 -42 L-18 0 L-64 42" fill="none" stroke="${partA}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/><rect x="4" y="22" width="66" height="22" rx="8" fill="${partB}"/>`,
      cpu: `<rect x="-42" y="-42" width="84" height="84" rx="14" fill="${partA}"/><rect x="-18" y="-18" width="36" height="36" rx="6" fill="${partB}"/><rect x="-24" y="-72" width="16" height="24" rx="4" fill="${partB}"/><rect x="8" y="-72" width="16" height="24" rx="4" fill="${partB}"/><rect x="-24" y="48" width="16" height="24" rx="4" fill="${partB}"/><rect x="8" y="48" width="16" height="24" rx="4" fill="${partB}"/><rect x="-72" y="-24" width="24" height="16" rx="4" fill="${partA}"/><rect x="48" y="8" width="24" height="16" rx="4" fill="${partA}"/>`,
      cloud: `<path d="M-44 52 H48 A36 36 0 0 0 54 -19 A48 48 0 0 0 -38 -32 A40 40 0 0 0 -44 52 Z" fill="${partA}"/><rect x="-42" y="28" width="84" height="16" rx="8" fill="${partB}"/>`,
      server: `<rect x="-68" y="-64" width="136" height="52" rx="14" fill="${partA}"/><rect x="-68" y="12" width="136" height="52" rx="14" fill="${partA}"/><circle cx="38" cy="-38" r="10" fill="${partB}"/><circle cx="38" cy="38" r="10" fill="${partB}"/><rect x="-46" y="-44" width="54" height="12" rx="6" fill="${partB}"/>`,
      rocket: `<path d="M0 -78 C32 -48 40 -10 34 30 H-34 C-40 -10 -32 -48 0 -78 Z" fill="${partA}"/><polygon points="-34,6 -66,46 -34,38" fill="${partB}"/><polygon points="34,6 66,46 34,38" fill="${partB}"/><circle cx="0" cy="-16" r="15" fill="${partB}"/><polygon points="-16,38 16,38 0,76" fill="${partB}"/>`,
      bot: `<rect x="-64" y="-36" width="128" height="92" rx="22" fill="${partA}"/><rect x="-44" y="-12" width="88" height="28" rx="12" fill="${partB}"/><rect x="-8" y="-68" width="16" height="32" rx="8" fill="${partB}"/><circle cx="0" cy="-70" r="12" fill="${partB}"/>`,
      gear: `<circle cx="0" cy="0" r="46" fill="none" stroke="${partA}" stroke-width="24" stroke-dasharray="22 14"/><circle cx="0" cy="0" r="24" fill="${partB}"/>`,
      beams: `<polygon points="-14,-80 14,-80 7,-22 -7,-22" fill="${partA}"/><polygon points="-78,-26 -69,-52 -19,-18 -25,-4" fill="${partB}"/><polygon points="78,-26 69,-52 19,-18 25,-4" fill="${partB}"/><polygon points="54,68 32,82 7,26 21,18" fill="${partA}"/><polygon points="-54,68 -32,82 -7,26 -21,18" fill="${partA}"/><circle cx="0" cy="0" r="14" fill="${partB}"/>`,
      prism: `<polygon points="0,-78 68,40 -68,40" fill="${partA}"/><polygon points="0,-78 68,40 0,10" fill="${partB}"/>`,
      layers: `<rect x="-70" y="-66" width="102" height="102" rx="22" fill="${partB}"/><rect x="-32" y="-32" width="102" height="102" rx="22" fill="${partA}"/>`,
      cube: `<polygon points="0,-76 66,-38 0,0 -66,-38" fill="${partB}"/><polygon points="-66,-38 0,0 0,76 -66,38" fill="${partA}"/><polygon points="66,-38 0,0 0,76 66,38" fill="${partA}" opacity="0.72"/>`,
      hex: `<polygon points="0,-76 66,-38 66,38 0,76 -66,38 -66,-38" fill="${partA}"/><polygon points="0,-36 32,-18 32,18 0,36 -32,18 -32,-18" fill="${partB}"/>`,
      diamond: `<polygon points="-44,-66 44,-66 74,-18 0,74 -74,-18" fill="${partA}"/><polygon points="-44,-66 44,-66 74,-18 -74,-18" fill="${partB}"/>`,
      ring: `<path d="M0 -68 A68 68 0 1 1 -68 0" fill="none" stroke="${partA}" stroke-width="24" stroke-linecap="round"/><path d="M-68 0 A68 68 0 0 1 0 -68" fill="none" stroke="${partB}" stroke-width="24" stroke-linecap="round"/>`,
      chevron: `<path d="M-54 -56 L2 0 L-54 56" fill="none" stroke="${partA}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/><path d="M-4 -56 L52 0 L-4 56" fill="none" stroke="${partB}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>`,
      hourglass: `<polygon points="-58,-72 58,-72 0,0" fill="${partA}"/><polygon points="0,0 58,72 -58,72" fill="${partB}"/>`,
      infinity: `<rect x="-74" y="-36" width="76" height="72" rx="36" fill="none" stroke="${partA}" stroke-width="20"/><rect x="-2" y="-36" width="76" height="72" rx="36" fill="none" stroke="${partB}" stroke-width="20"/>`,
      slash: `<polygon points="-42,72 -12,72 34,-72 4,-72" fill="${partA}"/><polygon points="4,72 34,72 78,-72 48,-72" fill="${partB}"/>`,
      cross: `<rect x="-20" y="-72" width="40" height="144" rx="10" fill="${partA}"/><rect x="-72" y="-20" width="144" height="40" rx="10" fill="${partB}"/>`,
      bubble: `<path d="M-66 -56 A16 16 0 0 1 -50 -72 H50 A16 16 0 0 1 66 -56 V18 A16 16 0 0 1 50 34 H-16 L-54 70 V34 H-50 A16 16 0 0 1 -66 18 Z" fill="${partA}"/><rect x="-36" y="-30" width="72" height="22" rx="11" fill="${partB}"/>`,
      user: `<circle cx="0" cy="-36" r="34" fill="${partA}"/><path d="M-60 68 C-60 28 -34 10 0 10 C34 10 60 28 60 68 Z" fill="${partB}"/>`,
      users: `<circle cx="-28" cy="-34" r="28" fill="${partA}"/><path d="M-74 64 C-74 28 -54 12 -28 12 C-2 12 18 28 18 64 Z" fill="${partA}"/><circle cx="34" cy="-24" r="22" fill="${partB}"/><path d="M10 64 C10 34 24 22 44 22 C64 22 76 34 76 64 Z" fill="${partB}"/>`,
      grid: `<rect x="-66" y="-66" width="58" height="58" rx="14" fill="${partB}"/><rect x="8" y="-66" width="58" height="58" rx="14" fill="${partA}"/><rect x="-66" y="8" width="58" height="58" rx="14" fill="${partA}"/><rect x="8" y="8" width="58" height="58" rx="14" fill="${partA}"/>`,
      target: `<circle cx="0" cy="0" r="68" fill="none" stroke="${partA}" stroke-width="20"/><circle cx="0" cy="0" r="30" fill="${partB}"/>`,
      play: `<polygon points="-40,-60 64,0 -40,60" fill="${partA}"/><polygon points="-40,-60 12,-30 -40,0" fill="${partB}"/>`,
      compass: `<circle cx="0" cy="0" r="68" fill="none" stroke="${partA}" stroke-width="16"/><polygon points="0,-48 18,0 0,48 -18,0" fill="${partB}"/>`,
      bell: `<path d="M0 -68 C-34 -68 -52 -42 -52 -6 V26 L-68 44 H68 L52 26 V-6 C52 -42 34 -68 0 -68 Z" fill="${partA}"/><circle cx="0" cy="60" r="16" fill="${partB}"/>`,
      eye: `<path d="M-78 0 C-52 -48 52 -48 78 0 C52 48 -52 48 -78 0 Z" fill="${partA}"/><circle cx="0" cy="0" r="26" fill="${partB}"/>`,
      search: `<circle cx="-14" cy="-14" r="46" fill="none" stroke="${partA}" stroke-width="20"/><path d="M22 22 L66 66" stroke="${partB}" stroke-width="24" stroke-linecap="round"/>`,
      tag: `<path d="M-66 -66 H2 L70 2 L2 70 L-66 2 Z" fill="${partA}"/><circle cx="-30" cy="-30" r="16" fill="${partB}"/>`,
      pin: `<path d="M0 -74 C36 -74 60 -48 60 -16 C60 22 0 76 0 76 C0 76 -60 22 -60 -16 C-60 -48 -36 -74 0 -74 Z" fill="${partA}"/><circle cx="0" cy="-18" r="22" fill="${partB}"/>`,
      star: `<polygon points="0,-76 22,-24 78,-20 36,16 48,70 0,40 -48,70 -36,16 -78,-20 -22,-24" fill="${partA}"/><circle cx="0" cy="0" r="22" fill="${partB}"/>`,
      arc: `<path d="M-66 20 A68 68 0 0 1 66 20" fill="none" stroke="${partA}" stroke-width="24" stroke-linecap="round"/><path d="M-38 46 A42 42 0 0 1 38 46" fill="none" stroke="${partB}" stroke-width="22" stroke-linecap="round"/>`,
      wave: `<path d="M-74 -14 Q-38 -64 0 -14 T74 -14" fill="none" stroke="${partA}" stroke-width="22" stroke-linecap="round"/><path d="M-74 30 Q-38 -20 0 30 T74 30" fill="none" stroke="${partB}" stroke-width="22" stroke-linecap="round"/>`,
      split_circle: `<path d="M-10 -70 A70 70 0 0 0 -10 70 Z" fill="${partA}"/><path d="M10 -70 A70 70 0 0 1 10 70 Z" fill="${partB}"/>`,
      quad: `<path d="M-68 -68 H-6 V-6 H-68 Z M6 6 H68 V68 H6 Z" fill="${partA}"/><path d="M6 -68 H68 V-6 H6 Z M-68 6 H-6 V68 H-68 Z" fill="${partB}"/>`,
      corners: `<path d="M-68 -24 V-68 H-24 M24 -68 H68 V-24" fill="none" stroke="${partA}" stroke-width="20" stroke-linecap="round"/><path d="M-68 24 V68 H-24 M24 68 H68 V24" fill="none" stroke="${partB}" stroke-width="20" stroke-linecap="round"/>`,
      bridge: `<path d="M-72 56 V-12 A72 72 0 0 1 72 -12 V56 H40 V-12 A40 40 0 0 0 -40 -12 V56 Z" fill="${partA}"/><rect x="-72" y="-58" width="144" height="22" rx="8" fill="${partB}"/>`,
      gate: `<path d="M-66 68 V-50 A20 20 0 0 1 -46 -70 H46 A20 20 0 0 1 66 -50 V68 H36 V-40 H-36 V68 Z" fill="${partA}"/><rect x="-16" y="-12" width="32" height="80" rx="8" fill="${partB}"/>`,
      arrow_ne: `<path d="M-46 -56 H56 V46" fill="none" stroke="${partA}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/><path d="M-56 56 L50 -50" stroke="${partB}" stroke-width="24" stroke-linecap="round"/>`,
      loop: `<path d="M-54 -14 A56 56 0 0 1 48 -36" fill="none" stroke="${partA}" stroke-width="22" stroke-linecap="round"/><polygon points="24,-54 68,-44 50,-4" fill="${partA}"/><path d="M54 14 A56 56 0 0 1 -48 36" fill="none" stroke="${partB}" stroke-width="22" stroke-linecap="round"/><polygon points="-24,54 -68,44 -50,4" fill="${partB}"/>`,
      steps: `<rect x="-68" y="28" width="44" height="40" rx="8" fill="${partA}"/><rect x="-22" y="-16" width="44" height="84" rx="8" fill="${partA}"/><rect x="24" y="-64" width="44" height="132" rx="8" fill="${partB}"/>`,
      crown: `<polygon points="-70,54 -70,-42 -26,4 0,-56 26,4 70,-42 70,54" fill="${partA}"/><rect x="-70" y="34" width="140" height="24" rx="8" fill="${partB}"/>`,
    };
    return m[sym] || m.check;
  }

  function renderLettersLayer(cfg) {
    if (!cfg.letterOn) return "";
    const units = splitGraphemes(cfg.letter, 3);
    if (!units.length) return "";
    const txt = units.join("");
    const posMap = { center: [128, 128], bl: [94, 168], bottom: [128, 178], left: [88, 128], top: [128, 82] };
    const [cx, cy] = posMap[cfg.letterPos] || [128, 128];
    const baseScale = (cfg.letterScale || 100) / 100;
    const hasThai = /[\u0E00-\u0E7F]/.test(txt);
    if (cfg.letterStyle === "clean_bar") {
      const n = units.length;
      const fs = hasThai
        ? (n === 1 ? 108 : n === 2 ? 84 : 64)
        : (n === 1 ? 130 : n === 2 ? 96 : 72);
      const bw = n === 1 ? 84 : n === 2 ? 122 : 146;
      const ls = hasThai ? "0" : "-2";
      const ty = cfg.letterBar ? Math.round(fs * 0.28) : Math.round(fs * 0.34);
      const bar = cfg.letterBar ? `<rect x="${-bw / 2}" y="${Math.round(fs * 0.44)}" width="${bw}" height="14" rx="3" fill="${cfg.lAcc}"/>` : "";
      return `<g transform="translate(${cx} ${cy}) scale(${baseScale.toFixed(2)})"><text x="0" y="${ty}" text-anchor="middle" fill="${cfg.lFg}" font-family="${FONT_STACK}" font-size="${fs}" font-weight="800" letter-spacing="${ls}">${escapeXml(txt)}</text>${bar}</g>`;
    }
    const gap = 10;
    const totalW = units.length * 60 + (units.length - 1) * gap;
    const fit = units.length === 1 ? 1.62 : units.length === 2 ? 1.15 : 0.84;
    const sc = baseScale * fit;
    const chars = units.map((ch, idx) => {
      const x = -totalW / 2 + idx * (60 + gap);
      return `<g transform="translate(${x.toFixed(1)} -42)">${geoGlyph60(ch, cfg.lFg, cfg.lAcc, !!cfg.letterBar)}</g>`;
    }).join("");
    return `<g transform="translate(${cx} ${cy}) scale(${sc.toFixed(3)})">${chars}</g>`;
  }

  function renderSymbolLayer(cfg) {
    if (!cfg.symOn) return "";
    const posMap = { center: [128, 128], tr: [184, 72], tl: [72, 72], top: [128, 78], br: [184, 184], bl: [72, 184], right: [176, 128], left: [80, 128], bottom: [128, 180] };
    const [cx, cy] = posMap[cfg.symPos] || [128, 128];
    const sc = (cfg.symScale || 100) / 100;
    const rot = cfg.symRot || 0;
    return `<g transform="translate(${cx} ${cy}) rotate(${rot}) scale(${sc.toFixed(2)})">${renderSymbolParts(cfg.symbol, cfg.sPartA, cfg.sPartB)}</g>`;
  }

  function containerPath(shape) {
    if (shape === "circle") return `<circle cx="128" cy="128" r="120"/>`;
    if (shape === "asym") return `<path d="M8 8 H192 A56 56 0 0 1 248 64 V192 A56 56 0 0 1 192 248 H64 A56 56 0 0 1 8 192 Z"/>`;
    if (shape === "straight_l") return `<path d="M8 8 H192 A56 56 0 0 1 248 64 V192 A56 56 0 0 1 192 248 H8 Z"/>`;
    const r = shape === "rounded" ? 36 : 56;
    return `<rect x="8" y="8" width="240" height="240" rx="${r}" ry="${r}"/>`;
  }

  function renderBgCut(cfg) {
    const c = cfg.bg2;
    if (!c || cfg.bgCut === "solid") return "";
    if (cfg.bgCut === "diag") return `<polygon points="256,0 256,256 0,256" fill="${c}" opacity="0.92"/>`;
    if (cfg.bgCut === "diag_alt") return `<polygon points="0,0 256,0 0,256" fill="${c}" opacity="0.92"/>`;
    if (cfg.bgCut === "corner_tr") return `<polygon points="132,0 256,0 256,124" fill="${c}"/>`;
    if (cfg.bgCut === "corner_bl") return `<polygon points="0,132 0,256 124,256" fill="${c}"/>`;
    if (cfg.bgCut === "stripe_l") return `<rect x="0" y="0" width="34" height="256" fill="${c}"/>`;
    if (cfg.bgCut === "stripe_b") return `<rect x="0" y="218" width="256" height="38" fill="${c}"/>`;
    if (cfg.bgCut === "split_v") return `<rect x="128" y="0" width="128" height="256" fill="${c}"/>`;
    if (cfg.bgCut === "frame") return `<rect x="26" y="26" width="204" height="204" rx="40" fill="none" stroke="${c}" stroke-width="14"/>`;
    if (cfg.bgCut === "ring") return `<circle cx="128" cy="128" r="90" fill="none" stroke="${c}" stroke-width="14" opacity="0.88"/>`;
    return "";
  }

  function buildSvg(cfg) {
    const fgLayers = cfg.stackOrder === "icon_top"
      ? `${renderLettersLayer(cfg)}${renderSymbolLayer(cfg)}`
      : `${renderSymbolLayer(cfg)}${renderLettersLayer(cfg)}`;
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256"><defs><clipPath id="cp">${containerPath(cfg.shape || "squircle")}</clipPath></defs><g clip-path="url(#cp)"><rect x="0" y="0" width="256" height="256" fill="${cfg.bg1}"/>${renderBgCut(cfg)}${fgLayers}</g></svg>`;
  }

  function svgDataUrl(svg) {
    return "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg);
  }

  function normalizeCfg(raw, fallbackApp) {
    const a = fallbackApp || DEFAULT_APPS[0];
    if (raw && typeof raw.letterOn === "boolean") return { stackOrder: "letters_top", letterBar: false, ...raw };
    return {
      shape: "squircle", bgCut: "solid", bg1: a.bg1, bg2: a.bg2,
      letterOn: true, letter: a.letter, letterStyle: "geo_blocks", letterBar: false, letterPos: "center",
      letterScale: 100, lFg: a.fg, lAcc: a.acc,
      symOn: false, symbol: a.symbol, symPos: "center", symScale: 100, symRot: 0,
      sPartA: a.fg, sPartB: a.acc, stackOrder: "letters_top",
    };
  }

  function describeCfg(cfg) {
    return [
      cfg.bgCut !== "solid" ? `cut:${cfg.bgCut}` : "solid",
      cfg.letterOn && cfg.letter ? `txt:${cfg.letter}` : null,
      cfg.symOn ? `ico:${cfg.symbol}` : null,
    ].filter(Boolean).join(" | ") || "empty";
  }

  return { PALETTE, SYMBOLS, DEFAULT_APPS, splitGraphemes, clampText, renderSymbolParts, buildSvg, svgDataUrl, normalizeCfg, describeCfg };
})();
