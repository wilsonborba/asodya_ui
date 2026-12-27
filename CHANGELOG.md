## [0.6.0] - 2026-12-27

### Features

- *(chrome)* Enforce `AS3.CHROME.MATRIX.01` across `AsodyaSpacing`, `AsodyaPublicShell`, `AsodyaPortalAuthGate`, and `AsodyaWorkspaceShell` (2-element `56px` mobile and tablet top bar with `288px`/`300px` right `endDrawer`, `64px` desktop public top bar, and `56px` minimal desktop workspace top bar with inline expandable bottom-left sidebar profile, theme, language, and sign-out controls)

### Security

- *(hygiene)* Replace LAN host literals, internal paths, and internal documentation references across tests, `scripts/logo_studio`, `logos.json`, and `README.md`

## [0.5.0] - 2026-12-27

### Features

- *(chrome)* Add zero-freedom `AsodyaThemeToggle` (44x44 Sun/Moon button and `.drawerRow`) and `AsodyaLanguageSelector` (`AsodyaLanguageOption`, L1 popover, and `.segmented` `EN | PT | TH` bar for mobile drawers) enforcing strict one-icon-one-job separation (`AS3.CHROME.CONTROLS.01`)
- *(auth)* Add `AsodyaPortalAuthGate` canonical no-auto-redirect auth-first portal gate for `profile`, `supports`, and `admin` with open `L0` canvas layout, optional borderless visual slot, inline checking state, danger alert banner, `accessDenied` state, and Rule 29 `AsodyaFooter` (`AS3.AUTH.GATE.01`)
- *(shells)* Wire `activeLanguageCode`, `languageOptions`, and `onSelectLanguage` into `AsodyaPublicShell` and `AsodyaWorkspaceShell` with deterministic desktop slot ordering and mobile `PREFERENCES` slide-drawer separation

## [0.4.0] - 2026-12-27

### Features

- *(logos)* Replace the 7 sub-app logos (`tasks`, `annotations`, `certifications`, `cortex`, `parallax`, `reports`, `oryzelo`) with deterministic `L1` Extruded Asodya Cube Mark pure-vector SVGs and `48`/`128`/`512` px PNG exports via `scripts/generate_subapp_logos.py`
- *(logos)* Add the 36-glyph global uniqueness registry (`lib/presentation/assets/logos/logo_registry.json`), archive all 28 generated logo assets to FSM album `asodya-ui-logos`, and set `AsodyaAppId.hasEmbeddedSvgText` to `false` while preserving `asodya_logo.png` for `asodya`, `profile`, `supports`, and `admin`

## [0.3.0] - 2026-12-27

### Features

- *(ui)* Add cardless open-canvas primitives `AsodyaCanvasSection` and `AsodyaHairlineRow` aligned with `AS3.LAWS.v1`
- *(ui)* Apply `AS3.LAWS.v1` accent-stripe scarcity in `AsodyaNativeOnboarding` and document stripe rules on `AsodyaCard`, `AsodyaMetricTile`, `AsodyaWorkspaceCard`, and `README.md`

### Bug Fixes

- *(ui)* Fix `AsodyaPublicShell` top bar horizontal overflow at 320px width and enforce 44x44px mobile touch targets

## [0.2.0] - 2026-12-27

### Features

- *(ui)* Extract Annotations workspace dashboard pattern (`AsodyaWorkspaceShell`, `AsodyaWorkspaceHeader`, `AsodyaWorkspaceSearchField`, `AsodyaMetricStrip`, `AsodyaMetricTile`, `AsodyaFilterBar`, `AsodyaWorkspaceCard`, `AsodyaSidebarStatusCard`, `AsodyaPaginationBar`, `AsodyaSidebarSection`)
- *(avatar)* Support versioned `avatarUrl` overrides and relative `/user/avatar/v1/{uuid}?v={ref}` resolution in `AsodyaUrls.resolveUserAvatarUri`, `AsodyaUserProfile`, and `AsodyaUserAvatar`

## [0.1.0] - 2026-12-26

### 🚀 Features

- *(cyber3d)* Add sculptural 3D icons, floating avatars, and AsodyaEmptyState
- *(icons)* Add compiled Spectrum 2 icon set and locked logo registry
- *(theme)* Add Asodya v3 theme tokens, asymmetric components, and version label
- *(shells)* Add public/workspace shells, user avatar, footer, and native onboarding with legal consent sync

### 🐛 Bug Fixes

- *(exports)* Unify theme, icons, logos, and cyber3d barrel exports
- *(shells)* Resolve DDD boundary, accessLevel avatar override, and review polish

### ⚙️ Miscellaneous Tasks

- Initialize asodya_ui package scaffold and standalone Logo Studio
- *(merge)* Integrate feature/main into feature/2-icons-logos-registry
- *(merge)* Integrate feature/main into feature/4-cyber3d-empty-state
- *(merge)* Promote feature/main into development for v0.1.0
