# asodya_ui

Shared Flutter UI/UX design system package for Asodya applications (Web, Android, iOS, Tablet, Linux, macOS).

## Architecture (DDD)

- `lib/core/`: Theme tokens (`85/10/5` palette, typography, spacing, radius, version formatting).
- `lib/dal/`: Local consent storage interface and remote legal/avatar HTTP adapters.
- `lib/domain/`: Design system models, app catalog registry, legal consent sync logic.
- `lib/presentation/`: Reusable components, responsive public and workspace shells (`AsodyaWorkspaceShell`, `AsodyaWorkspaceHeader`, `AsodyaWorkspaceSearchField`, `AsodyaMetricStrip`, `AsodyaFilterBar`, `AsodyaWorkspaceCard`, `AsodyaSidebarStatusCard`, `AsodyaPaginationBar`), native onboarding, compiled Adobe Spectrum 2 icons, and assets (`lib/presentation/assets/`).
- `docs/dashboard_pattern.md`: Canonical Annotations-derived workspace dashboard specification and component mapping for `profile`, `admin`, `supports`, and `tasks`.
- `scripts/`: Standalone DDD `Logo Studio` server (`bash scripts/start_logo_studio.sh`) exporting deterministic `logos.sql`, `logos.json`, SVG, and PNG icons.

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
