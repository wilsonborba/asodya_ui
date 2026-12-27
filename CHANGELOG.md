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
