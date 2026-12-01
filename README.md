# Crocky

Clothing & general store app — **UI and folder architecture only**.
Every product, order, user and address is local mock data; there is no backend,
no network client and no state-management package.

## Run

```bash
cd crocky
flutter pub get
flutter run
```

Checks:

```bash
flutter analyze   # 0 issues
flutter test      # validators, routing, layout at 360×740 and 320×600
```

## GitHub

Repository: <https://github.com/George838-arch/Graduation_project_instant> (branch `main`).

Push a new version (bumps `version: x.y.z+N`, runs analyze + tests, commits, pushes):

```powershell
powershell -ExecutionPolicy Bypass -File scripts/push.ps1
```

Useful switches:

| Switch | Effect |
| --- | --- |
| `-Message "Cart coupon fix"` | Custom commit message |
| `-SkipChecks` | Skip `flutter analyze` / `flutter test` |
| `-NoVersionBump` | Keep the current version |
| `-Branch develop` | Push to another branch |

First-time clone on a new machine:

```powershell
git clone https://github.com/George838-arch/Graduation_project_instant.git
cd Graduation_project_instant
flutter pub get
flutter run
```

## Architecture

```
lib/
├── app.dart                     # MaterialApp, route table, unknown-route fallback
├── main.dart                    # entry point + system UI style
├── core/
│   ├── config/api_config.dart   # empty backend contract (no secrets)
│   ├── routes/                  # AppRoutes constants + typed/validated RouteArgs
│   ├── theme/                   # colors, text styles, ThemeData
│   ├── utils/                   # validators, formatters
│   └── widgets/                 # shared widget kit
└── features/
    ├── splash/                  # 2s splash → onboarding
    ├── onboarding/              # 3 pages
    ├── auth/                    # login, signup, forgot password
    ├── home/                    # main shell + home tab
    ├── catalog/                 # categories, product list, details, search
    ├── cart/
    ├── checkout/                # checkout + order confirmation
    ├── orders/                  # list + details/timeline
    └── profile/                 # profile, edit, addresses, add address
```

Each feature follows `presentation/`, `data/mock_data.dart` and a `domain/`
placeholder. Screens are `StatefulWidget` + `setState`; navigation uses named
routes only (see `app.dart`).

## Design

- Dark theme: `#070707` canvas, light red `#FF6B6B`, orange `#FFA94D`.
- Bundled Roboto, `EdgeInsetsDirectional`, no hardcoded left/right.
- No real images: grey `Container` + `Icons.image_outlined` placeholders.
- Portrait layout, responsive at 320–390 dp wide.

See `SECURITY.md` for the security posture.
