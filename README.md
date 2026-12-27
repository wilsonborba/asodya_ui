# asodya_ui

Shared Flutter UI/UX design system package for Asodya applications (Web, Android, iOS, Tablet, Linux, macOS).

## Architecture (DDD)

- `lib/core/`: Theme tokens (`85/10/5` palette, typography, spacing, radius, version formatting).
- `lib/dal/`: Local consent storage interface and remote legal/avatar HTTP adapters.
- `lib/domain/`: Design system models, app catalog registry, legal consent sync logic.
- `lib/presentation/`: Reusable components, responsive public and workspace shells (`AsodyaWorkspaceShell`, `AsodyaWorkspaceHeader`, `AsodyaWorkspaceSearchField`, `AsodyaMetricStrip`, `AsodyaFilterBar`, `AsodyaWorkspaceCard`, `AsodyaSidebarStatusCard`, `AsodyaPaginationBar`), native onboarding, compiled Adobe Spectrum 2 icons, and assets (`lib/presentation/assets/`).
- `scripts/`: Deterministic `L1` sub-app logo generator (`python3 scripts/generate_subapp_logos.py`) exporting `AS3.LOGO.DETERMINISTIC.v2` SVG, PNG (`48`, `128`, `512` px), and `logo_registry.json`, plus standalone `Logo Studio` server (`bash scripts/start_logo_studio.sh`).

## Zero-Freedom Top-Bar Controls and Portal Auth Gate (`AS3.CHROME.CONTROLS.01`, `AS3.AUTH.GATE.01`)

- **Separate Top-Bar Controls**: Use `AsodyaThemeToggle` strictly for Light/Dark switching (Sun/Moon icon, `44x44` hit target, `.drawerRow` for mobile drawers) and `AsodyaLanguageSelector` strictly for language selection (`Globe + ISO + chevronDown` opening a bordered `L1` popover on desktop, `.segmented` `EN | PT | TH` pill bar inside mobile drawers). Never combine Language and Theme into one icon or gear menu.
- **No-Auto-Redirect Portal Gate**: Use `AsodyaPortalAuthGate` on auth-first portals (`profile`, `supports`, `admin`). It renders a minimal top bar, open `L0` canvas split (`maxWidth: 960px`, borderless optional visual), calm error/access-denied states, inline session-checking state on the Sign In CTA, and Rule 29 `AsodyaFooter`.

## Canonical Laws and Cardless Primitives (`AS3.LAWS.v1`)

`asodya_ui` enforces `AS3.LAWS.v1` (Hippocampus `9a9a1a81e255429dbc57e910fdeb4ccf`):

- **Open Canvas First (`UXG.01`, `UXG.02`, `UXA.02`)**: Use `AsodyaCanvasSection` to group settings, forms, and open-canvas sections directly on the L0 canvas with optional `1px` top dividers, semantic headers, and a `640px` readable lead measure.
- **Hairline Lists (`UXL.02`, `UXG.01`)**: Use `AsodyaHairlineRow` for calm `1px` hairline-divided rows (`minHeight >= 52px`) instead of stacking bordered cards.
- **Accent-Stripe Scarcity (`UXL.03`)**: `accentEdge` on `AsodyaCard`, `AsodyaMetricTile`, and `AsodyaWorkspaceCard` defaults to `null`. Reserve colored `0px`-corner stripes strictly for active navigation or selection (`AsodyaHairlineRow(selected: true)`), or critical warning or danger alerts. Never add decorative stripes to static cards, step counters, or unchecked consent tiles.

## Deterministic Sub-App Logos (`AS3.LOGO.DETERMINISTIC.v2`)

- **Parent Portals (`asodya`, `profile`, `supports`, `admin`)**: Strictly use the locked original `lib/presentation/assets/logos/asodya_logo.png`.
- **7 Sub-Apps (`tasks`, `annotations`, `certifications`, `cortex`, `parallax`, `reports`, `oryzelo`)**: Generated deterministically by `scripts/generate_subapp_logos.py` using the `L1` Extruded Asodya Cube Mark SVG formula (pure vector, zero `<text>` elements) and rasterized to `48px`, `128px`, and `512px` PNGs via `rsvg-convert`.
- **36-Glyph Uniqueness Registry**: `lib/presentation/assets/logos/logo_registry.json` tracks all `36` pure-vector glyphs (`7` assigned, `29` unassigned) and fails validation on any glyph collision or out-of-palette color.
- **FSM Archive (`AS3.ASSETS.FSM.01`)**: Run `python3 scripts/generate_subapp_logos.py --upload-fsm` to archive all generated SVGs and PNGs to FSM album `asodya-ui-logos`. Verify integrity locally with `python3 scripts/generate_subapp_logos.py --check`.

## Annotations Dashboard Pattern

`asodya_ui` provides the internal workspace pattern extracted from `annotations` web (`MyNotesPage`):

- **Shell (`AsodyaWorkspaceShell`)**: Opt into `proportionalSidebar: true` for `(width * 0.185).clamp(220.0, 280.0)` desktop width, `288px` drawer, and `60px` desktop / `64px` mobile bar heights; `useEndDrawer: true` for right-side `endDrawer` with left brand lockup and `44x44` bordered menu button on `< 1024px`; `sidebarSections` (`AsodyaSidebarSection`) for grouped navigation with active `0px`-corner left accent stripes; top-bar search (`AsodyaWorkspaceSearchField`), `primaryAction`, `sidebarStatusCard`, and Rule 29 `AsodyaVersionLabel`.
- **Content Primitives**: `AsodyaWorkspaceHeader`, `AsodyaMetricStrip` + `AsodyaMetricTile`, `AsodyaFilterBar` + `AsodyaFilterOption`, `AsodyaWorkspaceCard`, `AsodyaSidebarStatusCard`, `AsodyaPaginationBar`, and cache-busted `AsodyaUserAvatar(avatarUrl: ...)` resolving relative `/user/avatar/v1/{uuid}?v={ref}` URLs via `AsodyaUrls.resolveUserAvatarUri`.

| Portal / App | Shell & Sidebar | Header, Metrics & Filter | Card / List & Pagination | Status & Avatar |
| --- | --- | --- | --- | --- |
| `profile` | `proportionalSidebar`, `useEndDrawer`, `AsodyaSidebarSection` (`Account`, `Security`, `Sessions`, `Consents`) | `AsodyaWorkspaceHeader`, `AsodyaMetricStrip` | `AsodyaWorkspaceCard` | `AsodyaSidebarStatusCard`, `AsodyaUserAvatar(avatarUrl: ...)` |
| `admin` | `proportionalSidebar`, `useEndDrawer`, `searchHint`, `AsodyaSidebarSection` (`Overview`, `Users`, `Services`, `Audit`) | `AsodyaWorkspaceHeader`, `AsodyaMetricStrip`, `AsodyaFilterBar` | `AsodyaWorkspaceCard` (with `details`), `AsodyaPaginationBar` | `AsodyaSidebarStatusCard` |
| `supports` | `proportionalSidebar`, `useEndDrawer`, `primaryAction`, `searchHint` | `AsodyaWorkspaceHeader`, `AsodyaMetricStrip`, `AsodyaFilterBar` | `AsodyaWorkspaceCard`, `AsodyaPaginationBar` | `AsodyaSidebarStatusCard` |
| `tasks` | `proportionalSidebar`, `useEndDrawer`, `primaryAction`, `searchHint` | `AsodyaWorkspaceHeader`, `AsodyaMetricStrip`, `AsodyaFilterBar` | `AsodyaWorkspaceCard`, `AsodyaPaginationBar` | `AsodyaSidebarStatusCard` |

## Usage

Run checks:

```bash
flutter pub get
flutter analyze
flutter test
```

Start standalone Logo Studio locally:

```bash
bash scripts/start_logo_studio.sh
```

## License

Apache License 2.0. See `LICENSE` and `LICENSES/`.
