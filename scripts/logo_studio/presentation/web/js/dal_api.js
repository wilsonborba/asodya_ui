/* DAL Layer: HTTP client for Logo Studio REST API (Rule 28 Option 2 envelope) */

window.LogoApi = (function () {
  async function loadState() {
    const resp = await fetch("/api/v1/logos", { cache: "no-store" });
    if (!resp.ok) throw new Error(`HTTP ${resp.status}`);
    const env = await resp.json();
    return env.data || { apps: {} };
  }

  async function saveState(payload) {
    const resp = await fetch("/api/v1/logos", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
    });
    if (!resp.ok) throw new Error(`HTTP ${resp.status}`);
    const env = await resp.json();
    return env.data || {};
  }

  return { loadState, saveState };
})();
