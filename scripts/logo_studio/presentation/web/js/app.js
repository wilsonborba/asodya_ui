/* Presentation Controller: Zero-Scroll Responsive Logo Studio */

(function () {
  const { PALETTE, SYMBOLS, DEFAULT_APPS, clampText, renderSymbolParts, buildSvg, svgDataUrl, normalizeCfg, describeCfg } = window.LogoDomain;

  const state = {
    activeAppId: "tasks",
    activeTab: "bg",
    symCat: "all",
    symQuery: "",
    data: { updated_at: null, apps: {} },
    form: normalizeCfg(null, DEFAULT_APPS[0]),
  };

  function defaultForApp(appId) {
    return DEFAULT_APPS.find((a) => a.id === appId) || {
      id: appId,
      name: appId,
      letter: appId[0].toUpperCase(),
      code2: appId.slice(0, 2).toUpperCase(),
      symbol: "spark",
      bg1: "#8C52FF",
      bg2: "#22D3EE",
      fg: "#FFFFFF",
      acc: "#22D3EE",
    };
  }

  let saveTimer = null;
  function scheduleSave() {
    const el = document.getElementById("syncLabel");
    el.textContent = "Saving...";
    el.classList.remove("ok");
    if (saveTimer) clearTimeout(saveTimer);
    saveTimer = setTimeout(async () => {
      try {
        await window.LogoApi.saveState({ apps: state.data.apps });
        el.textContent = `Saved ${new Date().toTimeString().slice(0, 8)}`;
        el.classList.add("ok");
      } catch (_) {
        el.textContent = "Save failed";
      }
    }, 180);
  }

  function setTab(tabName) {
    state.activeTab = tabName;
    document.querySelectorAll("#inspectorTabs .tab-btn").forEach((b) => {
      b.classList.toggle("active", b.dataset.tab === tabName);
    });
    document.querySelectorAll(".tab-panel").forEach((p) => {
      p.classList.toggle("active", p.id === `panel-${tabName}`);
    });
  }

  function loadApp(appId) {
    state.activeAppId = appId;
    const entry = state.data.apps[appId];
    const ref = (entry.candidates || []).find((c) => c.id === entry.selected_id) || (entry.candidates || [])[0];
    state.form = normalizeCfg(ref ? ref.cfg : null, defaultForApp(appId));
    renderAll();
  }

  function renderApps() {
    const entries = Object.entries(state.data.apps);
    const desktopList = document.getElementById("desktopAppList");
    const compactStrip = document.getElementById("compactAppStrip");

    desktopList.innerHTML = entries.map(([id, entry]) => {
      const picked = (entry.candidates || []).find((c) => c.id === entry.selected_id);
      const fallback = (entry.candidates || [])[0];
      const svg = (picked || fallback)?.svg || buildSvg(normalizeCfg(null, defaultForApp(id)));
      return `<button type="button" class="app-row ${id === state.activeAppId ? "active" : ""} ${picked ? "has-pick" : ""}" data-app="${id}">
        <img src="${svgDataUrl(svg)}" alt="${entry.name}" />
        <span class="app-row-name">${entry.name}</span>
        <span class="app-row-meta">${picked ? "Official" : `${(entry.candidates || []).length}`}</span>
      </button>`;
    }).join("");

    compactStrip.innerHTML = entries.map(([id, entry]) => {
      const picked = (entry.candidates || []).find((c) => c.id === entry.selected_id);
      const fallback = (entry.candidates || [])[0];
      const svg = (picked || fallback)?.svg || buildSvg(normalizeCfg(null, defaultForApp(id)));
      return `<button type="button" class="app-pill ${id === state.activeAppId ? "active" : ""} ${picked ? "has-pick" : ""}" data-app="${id}">
        <img src="${svgDataUrl(svg)}" alt="${entry.name}" />
        <span>${entry.name}</span>
      </button>`;
    }).join("");

    document.querySelectorAll("[data-app]").forEach((btn) => {
      btn.addEventListener("click", () => loadApp(btn.dataset.app));
    });
  }

  function renderSwatches(hostId, currentHex, onPick) {
    const host = document.getElementById(hostId);
    host.innerHTML = PALETTE.map((p) =>
      `<button type="button" class="swatch ${String(currentHex || "").toUpperCase() === p.hex.toUpperCase() ? "active" : ""}" style="background:${p.hex}" title="${p.label} (${p.hex})" data-hex="${p.hex}"></button>`
    ).join("");
    host.querySelectorAll("[data-hex]").forEach((b) => {
      b.addEventListener("click", () => { onPick(b.dataset.hex); renderPreviewAndControls(); });
    });
  }

  function renderPreviewAndControls() {
    const entry = state.data.apps[state.activeAppId];
    const f = state.form;

    document.getElementById("topAppBadge").textContent = entry.name;
    document.getElementById("canvasAppTitle").textContent = entry.name;
    document.getElementById("canvasRecipeSummary").textContent = describeCfg(f);

    document.querySelectorAll("#shapeSeg button").forEach((b) => b.classList.toggle("active", b.dataset.shape === f.shape));
    document.querySelectorAll("#bgCutSeg button").forEach((b) => b.classList.toggle("active", b.dataset.bgcut === f.bgCut));
    document.querySelectorAll("#letterOnSeg button").forEach((b) => b.classList.toggle("active", (b.dataset.lon === "1") === !!f.letterOn));
    document.querySelectorAll("#letterStyleSeg button").forEach((b) => b.classList.toggle("active", b.dataset.lstyle === f.letterStyle));
    document.querySelectorAll("#letterBarSeg button").forEach((b) => b.classList.toggle("active", (b.dataset.lbar === "1") === !!f.letterBar));
    document.querySelectorAll("#letterPosSeg button").forEach((b) => b.classList.toggle("active", b.dataset.lpos === f.letterPos));
    document.querySelectorAll("#symOnSeg button").forEach((b) => b.classList.toggle("active", (b.dataset.son === "1") === !!f.symOn));
    document.querySelectorAll("#symPosSeg button").forEach((b) => b.classList.toggle("active", b.dataset.spos === f.symPos));
    document.querySelectorAll("#stackOrderSeg button").forEach((b) => b.classList.toggle("active", b.dataset.stack === (f.stackOrder || "letters_top")));

    const lInput = document.getElementById("letterInput");
    if (lInput.value !== f.letter) lInput.value = f.letter;
    document.getElementById("letterScale").value = f.letterScale;
    document.getElementById("letterScaleVal").textContent = `${f.letterScale}%`;
    document.getElementById("symScale").value = f.symScale;
    document.getElementById("symScaleVal").textContent = `${f.symScale}%`;
    document.getElementById("symRot").value = f.symRot;
    document.getElementById("symRotVal").textContent = `${f.symRot} deg`;

    renderSwatches("bg1Swatches", f.bg1, (hex) => { f.bg1 = hex; });
    renderSwatches("bg2Swatches", f.bg2, (hex) => { f.bg2 = hex; });
    renderSwatches("lFgSwatches", f.lFg, (hex) => { f.lFg = hex; });
    renderSwatches("lAccSwatches", f.lAcc, (hex) => { f.lAcc = hex; });
    renderSwatches("sPartASwatches", f.sPartA, (hex) => { f.sPartA = hex; });
    renderSwatches("sPartBSwatches", f.sPartB, (hex) => { f.sPartB = hex; });

    const symGrid = document.getElementById("symbolGrid");
    const q = (state.symQuery || "").trim().toLowerCase();
    const visible = SYMBOLS.filter((s) =>
      (state.symCat === "all" || s.cat === state.symCat) &&
      (!q || s.label.toLowerCase().includes(q) || s.id.toLowerCase().includes(q) || s.cat.includes(q))
    );
    document.querySelectorAll("#symCatSeg button").forEach((b) => b.classList.toggle("active", b.dataset.cat === state.symCat));
    symGrid.innerHTML = visible.map((s) => {
      const thumb = `<svg viewBox="-90 -90 180 180" aria-hidden="true">${renderSymbolParts(s.id, "#F7F8FA", "#22D3EE")}</svg>`;
      return `<button type="button" class="sym-btn ${f.symbol === s.id ? "active" : ""}" data-sym="${s.id}" title="${s.label}">${thumb}<span>${s.label}</span></button>`;
    }).join("") || `<div style="grid-column:1/-1;color:var(--muted);padding:10px;text-align:center">No icons match "${q}"</div>`;
    symGrid.querySelectorAll("[data-sym]").forEach((b) => {
      b.addEventListener("click", () => { f.symbol = b.dataset.sym; f.symOn = true; renderPreviewAndControls(); });
    });

    const url = svgDataUrl(buildSvg(f));
    const sizes = [120, 48, 24].map((sz) => `<img src="${url}" width="${sz}" height="${sz}" alt="${sz}px" style="display:block"/>`).join("");
    document.getElementById("liveDark").innerHTML = sizes;
    document.getElementById("liveLight").innerHTML = sizes;
  }

  function renderCandidatesInto(hostId) {
    const entry = state.data.apps[state.activeAppId];
    const cands = entry.candidates || [];
    const host = document.getElementById(hostId);
    if (!cands.length) {
      host.innerHTML = `<div style="color:var(--muted);font-size:11.5px;padding:8px">No saved drafts yet.</div>`;
      return;
    }
    host.innerHTML = cands.map((c) => {
      const isSel = entry.selected_id === c.id;
      const url = svgDataUrl(c.svg);
      return `<article class="cand-item ${isSel ? "selected" : ""}">
        <div class="cand-top">
          <img src="${url}" alt="Draft" />
          <div class="cand-info">
            <div class="cand-tags">${describeCfg(c.cfg)}</div>
          </div>
        </div>
        <div class="cand-btns">
          <button type="button" class="btn btn-sm ${isSel ? "btn-lime" : "btn-primary"}" data-sel="${c.id}">${isSel ? "Official" : "Select"}</button>
          <button type="button" class="btn btn-sm" data-edit="${c.id}">Edit</button>
          <button type="button" class="btn btn-sm btn-danger" data-del="${c.id}">Del</button>
        </div>
      </article>`;
    }).join("");

    host.querySelectorAll("[data-sel]").forEach((btn) => {
      btn.addEventListener("click", () => {
        entry.selected_id = entry.selected_id === btn.dataset.sel ? null : btn.dataset.sel;
        scheduleSave();
        renderApps();
        renderCandidates();
      });
    });
    host.querySelectorAll("[data-edit]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const c = cands.find((x) => x.id === btn.dataset.edit);
        if (c) {
          state.form = normalizeCfg(c.cfg, defaultForApp(state.activeAppId));
          renderPreviewAndControls();
          if (state.activeTab === "saved") setTab("bg");
        }
      });
    });
    host.querySelectorAll("[data-del]").forEach((btn) => {
      btn.addEventListener("click", () => {
        entry.candidates = entry.candidates.filter((c) => c.id !== btn.dataset.del);
        if (entry.selected_id === btn.dataset.del) entry.selected_id = null;
        scheduleSave();
        renderApps();
        renderCandidates();
      });
    });
  }

  function renderCandidates() {
    const count = (state.data.apps[state.activeAppId].candidates || []).length;
    document.getElementById("desktopCandCount").textContent = String(count);
    document.getElementById("tabletCandCount").textContent = String(count);
    document.getElementById("mobileCandCount").textContent = String(count);
    renderCandidatesInto("desktopCandList");
    renderCandidatesInto("tabletCandList");
    renderCandidatesInto("mobileCandList");
  }

  function renderAll() {
    renderApps();
    renderPreviewAndControls();
    renderCandidates();
  }

  function saveCandidate(selectNow) {
    const entry = state.data.apps[state.activeAppId];
    const cfg = { ...state.form };
    const id = `${state.activeAppId}_${Date.now()}_${Math.random().toString(36).slice(2, 6)}`;
    entry.candidates.unshift({ id, cfg, svg: buildSvg(cfg), created_at: new Date().toISOString() });
    if (selectNow) entry.selected_id = id;
    scheduleSave();
    renderAll();
  }

  function clearUnselected() {
    const entry = state.data.apps[state.activeAppId];
    entry.candidates = entry.candidates.filter((c) => c.id === entry.selected_id);
    scheduleSave();
    renderAll();
  }

  function applyPreset(name) {
    const a = defaultForApp(state.activeAppId);
    const f = state.form;
    const brand = a.bg1 === "#0D0F14" ? a.bg2 : a.bg1;
    if (name === "letter_only") {
      Object.assign(f, { shape: "squircle", bgCut: "solid", bg1: a.bg1, bg2: a.bg2, letterOn: true, letter: a.letter, letterStyle: "geo_blocks", letterPos: "center", letterScale: 100, lFg: a.fg, lAcc: a.acc, symOn: false, stackOrder: "letters_top" });
    } else if (name === "symbol_only") {
      Object.assign(f, { shape: "squircle", bgCut: "solid", bg1: "#0D0F14", bg2: brand, letterOn: false, symOn: true, symbol: a.symbol, symPos: "center", symScale: 100, symRot: 0, sPartA: brand, sPartB: "#FFFFFF", stackOrder: "letters_top" });
    } else if (name === "mix_corner") {
      Object.assign(f, { shape: "asym", bgCut: "corner_tr", bg1: "#0D0F14", bg2: brand, letterOn: true, letter: a.code2, letterStyle: "geo_blocks", letterPos: "bl", letterScale: 78, lFg: "#FFFFFF", lAcc: a.acc, symOn: true, symbol: a.symbol, symPos: "tr", symScale: 38, symRot: 0, sPartA: "#FFFFFF", sPartB: "#0D0F14", stackOrder: "letters_top" });
    } else if (name === "mix_stack") {
      Object.assign(f, { shape: "squircle", bgCut: "solid", bg1: "#0D0F14", bg2: brand, letterOn: true, letter: a.code2, letterStyle: "clean_bar", letterPos: "bottom", letterScale: 62, lFg: "#FFFFFF", lAcc: brand, symOn: true, symbol: a.symbol, symPos: "top", symScale: 52, symRot: 0, sPartA: brand, sPartB: "#FFFFFF", stackOrder: "letters_top" });
    } else if (name === "diag_cut") {
      Object.assign(f, { shape: "squircle", bgCut: "diag", bg1: "#0D0F14", bg2: brand, letterOn: true, letter: a.letter, letterStyle: "geo_blocks", letterPos: "center", letterScale: 96, lFg: "#FFFFFF", lAcc: a.acc, symOn: false, stackOrder: "letters_top" });
    } else if (name === "stripe_cut") {
      Object.assign(f, { shape: "straight_l", bgCut: "stripe_l", bg1: "#0D0F14", bg2: brand, letterOn: true, letter: a.code2, letterStyle: "geo_blocks", letterPos: "bl", letterScale: 76, lFg: "#FFFFFF", lAcc: a.acc, symOn: true, symbol: a.symbol, symPos: "tr", symScale: 36, symRot: 0, sPartA: brand, sPartB: "#FFFFFF", stackOrder: "letters_top" });
    }
    renderPreviewAndControls();
  }

  function copyJsonRecipe(triggerBtn) {
    const json = JSON.stringify(state.form, null, 2);
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(json).catch(() => {});
    } else {
      const ta = document.createElement("textarea");
      ta.value = json;
      ta.style.position = "fixed";
      ta.style.opacity = "0";
      document.body.appendChild(ta);
      ta.select();
      try { document.execCommand("copy"); } catch (_) {}
      document.body.removeChild(ta);
    }
    const prev = triggerBtn.textContent;
    triggerBtn.textContent = "Copied";
    setTimeout(() => { triggerBtn.textContent = prev; }, 1000);
  }

  function downloadSvg() {
    const blob = new Blob([buildSvg(state.form)], { type: "image/svg+xml" });
    const a = document.createElement("a");
    a.href = URL.createObjectURL(blob);
    a.download = `${state.activeAppId}.svg`;
    a.click();
  }

  function addCustomApp(rawName) {
    const raw = String(rawName || "").trim();
    const slug = raw.toLowerCase().replace(/[^a-z0-9_-]/g, "");
    if (!slug) return;
    if (!state.data.apps[slug]) {
      const label = raw[0].toUpperCase() + raw.slice(1);
      state.data.apps[slug] = { name: label, selected_id: null, candidates: [] };
      scheduleSave();
    }
    loadApp(slug);
  }

  // Event bindings
  document.querySelectorAll("#inspectorTabs .tab-btn").forEach((b) => b.addEventListener("click", () => setTab(b.dataset.tab)));
  document.querySelectorAll("[data-preset]").forEach((b) => b.addEventListener("click", () => applyPreset(b.dataset.preset)));
  document.querySelectorAll("#shapeSeg button").forEach((b) => b.addEventListener("click", () => { state.form.shape = b.dataset.shape; renderPreviewAndControls(); }));
  document.querySelectorAll("#bgCutSeg button").forEach((b) => b.addEventListener("click", () => { state.form.bgCut = b.dataset.bgcut; renderPreviewAndControls(); }));
  document.querySelectorAll("#letterOnSeg button").forEach((b) => b.addEventListener("click", () => { state.form.letterOn = b.dataset.lon === "1"; renderPreviewAndControls(); }));
  document.querySelectorAll("#letterStyleSeg button").forEach((b) => b.addEventListener("click", () => { state.form.letterStyle = b.dataset.lstyle; renderPreviewAndControls(); }));
  document.querySelectorAll("#letterBarSeg button").forEach((b) => b.addEventListener("click", () => { state.form.letterBar = b.dataset.lbar === "1"; renderPreviewAndControls(); }));
  document.querySelectorAll("#letterPosSeg button").forEach((b) => b.addEventListener("click", () => { state.form.letterPos = b.dataset.lpos; renderPreviewAndControls(); }));
  document.querySelectorAll("#symOnSeg button").forEach((b) => b.addEventListener("click", () => { state.form.symOn = b.dataset.son === "1"; renderPreviewAndControls(); }));
  document.querySelectorAll("#symPosSeg button").forEach((b) => b.addEventListener("click", () => { state.form.symPos = b.dataset.spos; renderPreviewAndControls(); }));
  document.querySelectorAll("#stackOrderSeg button").forEach((b) => b.addEventListener("click", () => { state.form.stackOrder = b.dataset.stack; renderPreviewAndControls(); }));
  document.querySelectorAll("#symCatSeg button").forEach((b) => b.addEventListener("click", () => { state.symCat = b.dataset.cat; renderPreviewAndControls(); }));
  document.querySelectorAll("#mobileBgToggle button").forEach((b) => {
    b.addEventListener("click", () => {
      document.querySelectorAll("#mobileBgToggle button").forEach((x) => x.classList.toggle("active", x === b));
      document.getElementById("stageWrap").dataset.mobileStage = b.dataset.stage;
    });
  });

  let letterComposing = false;
  const letterInputEl = document.getElementById("letterInput");
  function syncLetterInput(val) {
    state.form.letter = clampText(val, 3);
    state.form.letterOn = state.form.letter.length > 0;
    renderPreviewAndControls();
  }
  letterInputEl.addEventListener("compositionstart", () => { letterComposing = true; });
  letterInputEl.addEventListener("compositionend", (e) => {
    letterComposing = false;
    syncLetterInput(e.target.value);
  });
  letterInputEl.addEventListener("input", (e) => {
    if (letterComposing) return;
    syncLetterInput(e.target.value);
  });
  document.getElementById("letterScale").addEventListener("input", (e) => { state.form.letterScale = Number(e.target.value); renderPreviewAndControls(); });
  document.getElementById("symScale").addEventListener("input", (e) => { state.form.symScale = Number(e.target.value); renderPreviewAndControls(); });
  document.getElementById("symRot").addEventListener("input", (e) => { state.form.symRot = Number(e.target.value); renderPreviewAndControls(); });
  document.getElementById("symSearchInput").addEventListener("input", (e) => { state.symQuery = e.target.value; renderPreviewAndControls(); });

  document.getElementById("swapBgBtn").addEventListener("click", () => { const t = state.form.bg1; state.form.bg1 = state.form.bg2; state.form.bg2 = t; renderPreviewAndControls(); });
  document.getElementById("swapLetterBtn").addEventListener("click", () => { const t = state.form.lFg; state.form.lFg = state.form.lAcc; state.form.lAcc = t; renderPreviewAndControls(); });
  document.getElementById("swapSymBtn").addEventListener("click", () => { const t = state.form.sPartA; state.form.sPartA = state.form.sPartB; state.form.sPartB = t; renderPreviewAndControls(); });

  document.getElementById("topSaveDraftBtn").addEventListener("click", () => saveCandidate(false));
  document.getElementById("topSetOfficialBtn").addEventListener("click", () => saveCandidate(true));
  document.getElementById("desktopClearBtn").addEventListener("click", clearUnselected);
  document.getElementById("tabletClearBtn").addEventListener("click", clearUnselected);
  document.getElementById("mobileClearBtn").addEventListener("click", clearUnselected);

  document.getElementById("copyRecipeBtn").addEventListener("click", (e) => copyJsonRecipe(e.currentTarget));
  document.getElementById("mobileCopyBtn").addEventListener("click", (e) => copyJsonRecipe(e.currentTarget));
  document.getElementById("downloadSvgBtn").addEventListener("click", downloadSvg);
  document.getElementById("mobileSvgBtn").addEventListener("click", downloadSvg);

  document.getElementById("shuffleBtn").addEventListener("click", () => {
    const pick = (arr) => arr[Math.floor(Math.random() * arr.length)];
    const f = state.form;
    const bgs = ["#0D0F14", "#1B1F2C", "#8C52FF", "#0EA5E9", "#65E800", "#FFFFFF"];
    f.bgCut = pick(["solid", "diag", "diag_alt", "corner_tr", "corner_bl", "stripe_l", "stripe_b", "frame", "ring"]);
    f.bg1 = pick(bgs);
    f.bg2 = pick(bgs.filter((c) => c !== f.bg1));
    f.lFg = (f.bg1 === "#65E800" || f.bg1 === "#FFFFFF") ? "#0D0F14" : "#FFFFFF";
    f.lAcc = pick(["#22D3EE", "#8C52FF", "#65E800"].filter((c) => c !== f.bg1));
    f.sPartA = f.bg1 === "#0D0F14" ? pick(["#8C52FF", "#22D3EE", "#65E800", "#FFFFFF"]) : f.lFg;
    f.sPartB = f.lAcc;
    renderPreviewAndControls();
  });

  document.getElementById("desktopAddAppToggle").addEventListener("click", () => {
    document.getElementById("desktopAddAppRow").classList.toggle("hidden");
    document.getElementById("newAppInput").focus();
  });
  document.getElementById("addAppConfirmBtn").addEventListener("click", () => {
    const inp = document.getElementById("newAppInput");
    addCustomApp(inp.value);
    inp.value = "";
    document.getElementById("desktopAddAppRow").classList.add("hidden");
  });

  const modal = document.getElementById("addAppModal");
  document.getElementById("compactAddAppBtn").addEventListener("click", () => {
    modal.classList.remove("hidden");
    document.getElementById("modalAppInput").focus();
  });
  document.getElementById("closeModalBtn").addEventListener("click", () => modal.classList.add("hidden"));
  document.getElementById("modalAppSaveBtn").addEventListener("click", () => {
    const inp = document.getElementById("modalAppInput");
    addCustomApp(inp.value);
    inp.value = "";
    modal.classList.add("hidden");
  });

  async function init() {
    try {
      const loaded = await window.LogoApi.loadState();
      if (loaded && loaded.apps && Object.keys(loaded.apps).length > 0) {
        state.data = loaded;
      }
    } catch (_) {}
    const firstId = state.data.apps.tasks ? "tasks" : Object.keys(state.data.apps)[0];
    if (firstId) loadApp(firstId);
  }
  init();
})();
