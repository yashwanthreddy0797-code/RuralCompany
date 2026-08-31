# RuralCompany

A premium, customer-facing **Regional Service Network** mobile app — a technology
platform for discovering and booking trusted local service professionals
(electricians, plumbers, AC/appliance repair, mechanics, carpenters, painters,
agriculture motor/pump technicians and more) across Tier‑1/2/3 cities, towns and
rural areas in India.

Built with **Flutter** so a single codebase targets **iOS and Android** (and
runs on the web, which is how the demo below was captured).

> This first iteration is intentionally **auth‑free**: you enter as a guest and
> can explore and complete the entire booking journey with realistic mock data
> and local (session/`localStorage`) state.

## Highlights

- **Complete booking journey**, end to end:
  Home → Category → Service → Problem (tags / text / photos / voice) → Location →
  Date & Time → Professionals → Professional profile → Review → Payment →
  Processing → Confirmed → Live tracking → In progress → Additional‑charge
  approval → Completed → Rating → Booking history → Rebook.
- **Trilingual UI** — English (default), **తెలుగు (Telugu)** and **हिन्दी (Hindi)**
  from a centralized translation system; switch language live from Home or
  Account. Architecture scales to more languages by adding one map.
- **Trust‑first UX** — verified badges, ratings, experience, transparent pricing,
  and explicit **approval before any additional parts/charges** (no hidden fees).
- **Rural‑friendly** — village/mandal/district addresses, landmarks, tier‑based
  availability messaging, large touch targets, and voice/AI‑assist entry points.
- **Design system** — restrained premium palette, Inter typography with Noto Sans
  fallbacks for Telugu/Devanagari, reusable components, subtle motion.
- **Mock “AI” assist** — “Tell us what happened” maps a free‑text problem to a
  suggested service.
- **Demo‑ready** — no backend required; a demo payment‑failure toggle, seeded
  history, and mock tracking make every scenario reachable.

## Tech stack

- **Flutter** (Dart), Material 3, mobile‑first responsive layout (target 390×844)
- **go_router** for navigation (bottom‑nav shell + full‑screen flow routes)
- **provider** for a single `AppStore` (`ChangeNotifier`) session state
- **google_fonts** (Inter + Noto Sans Telugu/Devanagari)
- **shared_preferences** for local persistence (language, location, addresses)

## Project structure

```
lib/
  main.dart            # bootstraps AppStore + runs the app
  app.dart             # MaterialApp.router + theme + provider
  theme/               # colors, spacing, typography, ThemeData
  i18n/                # AppLanguage + en/te/hi translation maps + lookup
  models/              # Service, Professional, Address, Booking, Review, ...
  data/                # mock_data.dart + repositories (the API seam)
  store/               # AppStore (state) + BookingDraft
  router/              # routes.dart + app_router.dart
  widgets/             # reusable UI primitives (buttons, cards, badges, ...)
  screens/             # ~30 screens across the flows
```

Future backend integration is isolated to `data/repositories.dart`
(`ServiceRepository`, `ProfessionalRepository`, `BookingRepository`,
`PaymentRepository`, `NotificationRepository`) — swap mock implementations for
API calls without touching the UI.

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.47+ (Dart 3.13+)

### Run

```bash
flutter pub get

# Mobile (recommended target)
flutter run                 # with an Android/iOS device or emulator attached

# Web (used for the demo)
flutter run -d chrome
```

### Build

```bash
flutter build apk           # Android
flutter build ios           # iOS (requires macOS + Xcode)
flutter build web           # Web
```

## Demo mode

Because there is no backend yet, the app runs fully on mock data:

- Payment is **simulated** (with an optional “simulate failure” toggle on the
  payment screen to exercise the error state).
- Tracking, “service in progress”, and the additional‑charge approval are
  advanced with on‑screen simulate buttons.
- Booking history is seeded so the Bookings tab and “Book again” work on first
  run.

## Cloud Agent environment

[`.cursor/environment.json`](.cursor/environment.json) bootstraps a Cursor Cloud
Agent VM via [`scripts/cloud-setup.sh`](scripts/cloud-setup.sh), which installs
the Flutter SDK, enables web, runs `flutter pub get`, and serves the app on port
`8080` (`flutter run -d web-server`).

## Not built yet (by design)

Authentication/OTP, real payments, real maps/GPS, push notifications, real‑time
worker tracking, real AI, and backend APIs are intentionally out of scope for
this iteration and are stubbed behind clean abstractions.
