# Namma Kelsa 🔨

> **"Namma Kelsa"** means *"Our Work"* in Kannada — a labour marketplace connecting daily-wage skilled workers with customers in Bangalore and beyond.

---

## Purpose

Namma Kelsa is a Flutter Android app that solves a real problem: finding trusted, nearby skilled workers (plumbers, electricians, carpenters, painters, etc.) quickly and transparently. Workers get a platform to showcase their skills and manage bookings. Customers get verified, rated workers at their doorstep.

---

## Screenshots & Demo

The app runs fully in **Demo Mode** — no backend credentials needed. Just build and run.

| Login | Worker Home | Customer Search |
|-------|-------------|-----------------|
| Gradient hero + glassmorphism card | Live stats, availability toggle | Skill chips + location search |

| Search Results | Worker Detail | Booking Detail |
|----------------|---------------|----------------|
| Rated worker cards | Full profile + booking form | Status timeline + cancel/rate |

---

## Features

### For Workers
- **Availability Toggle** — go online/offline with a single switch; customers see you in real time
- **Booking Management** — Accept, Decline, Start, and Finish jobs from a grouped bookings list
- **Profile Editor** — set skills (multi-select), hourly rate, bio, city, and profile photo
- **Live Stats** — pending requests, accepted jobs, and star rating on the home screen

### For Customers
- **Skill-Based Search** — pick a skill category (Plumber, Electrician, Carpenter, Painter, Cleaner, Mason, Welder, Gardener) and find workers within 50 km
- **Worker Detail** — full profile with bio, stats, skill chips, reviews, and an inline booking form
- **Booking Tracking** — real-time status updates (Pending → Accepted → In Progress → Completed)
- **Ratings & Reviews** — 1–5 star rating with optional review text, visible on worker profiles

### Shared
- **Role-Based Navigation** — separate bottom-nav shells for Worker and Customer with badge counts
- **Booking Detail** — status banner, job info, worker phone (revealed only when Accepted), cancel button, rating prompt
- **Push Notifications** — FCM integration for booking status changes (gracefully skipped in demo mode)

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.22+ (Android) |
| State Management | Riverpod 2.5 (`StateNotifierProvider`, `FutureProvider.family`) |
| Navigation | GoRouter 14 with `StatefulShellRoute.indexedStack` |
| Backend | Supabase (Auth, PostgreSQL, PostGIS, Realtime, Storage) |
| Push Notifications | Firebase Cloud Messaging (FCM) |
| Location | Geolocator |
| Data Models | Freezed + json_serializable |
| Local DB | sqflite (unread badge fallback) |
| Typography | Google Fonts — Inter |

---

## Design System

### Theme — Cyber Yellow & Black

The app uses a premium **dark theme** built around amber-gold and deep carbon:

| Token | Value | Usage |
|-------|-------|-------|
| `primary` | `#FFD000` Rich Amber-Gold | Buttons, active icons, highlights |
| `surface` | `#13161E` Deep Carbon | Screen backgrounds |
| `card` | `#0F1117` Darker Carbon | Cards, input fills |
| `onSurface` | `#F5F0E0` Warm White | Primary text |
| `outline` | `#4A4030` Warm Grey | Borders, secondary text |
| `error` | `#FF5252` | Error states |

### Animated Background — Floating Orbs

Every screen sits on top of a **`FloatingOrbsBackground`** — a `CustomPainter` that renders 5 radial-gradient orbs drifting in sinusoidal paths on an 18-second loop. The orbs use amber-gold and deep-brown tones at low opacity, creating a subtle depth effect without distracting from content.

```
Orb 1 — Gold  (#FFD000, 22% opacity) — top-left drift
Orb 2 — Amber (#FF8F00, 18% opacity) — top-right drift
Orb 3 — Gold  (#FFAB00, 15% opacity) — centre-bottom drift
Orb 4 — Dark  (#4A3800, 45% opacity) — bottom-left drift
Orb 5 — Dark  (#1E1A00, 70% opacity) — bottom-right drift
```

### Glassmorphism Navigation Bar

Both Worker and Customer shells use a **frosted-glass bottom navigation bar**:
- `BackdropFilter` with `sigmaX/Y = 25` blur
- `#080A0F` at 75% opacity background
- `extendBody: true` so screen content scrolls underneath
- Active icon/label in `#FFD000`, inactive in `#888070`

### Login Screen

Animated entry with:
- `FadeTransition` (800ms ease-out) on first load
- Gradient hero panel (primary → tertiary) with app icon
- Rounded bottom sheet card for the form

---

## Architecture

```
lib/
├── core/
│   ├── constants.dart          # App-wide constants
│   ├── demo_mode.dart          # Demo data + mutable state store
│   ├── exceptions.dart         # Sealed AppException hierarchy
│   ├── extensions.dart         # BookingStatus transitions, string utils
│   ├── validators.dart         # Pure validation functions
│   └── widgets/
│       ├── floating_orbs_background.dart  # Animated orb background
│       ├── delayed_loading_overlay.dart   # 300ms threshold spinner
│       ├── error_banner.dart              # Dismissible error display
│       └── realtime_status_banner.dart    # Realtime drop indicator
├── models/                     # Freezed data models + enums
├── services/                   # Supabase/Firebase service layer
├── providers/                  # Riverpod providers (demo-aware)
├── router/
│   ├── app_router.dart         # GoRouter with role-based guards
│   ├── worker_shell.dart       # Worker bottom-nav + glass bar
│   └── customer_shell.dart     # Customer bottom-nav + glass bar
└── features/
    ├── auth/                   # Login + Register screens
    ├── worker/                 # Worker home, bookings, profile edit
    ├── customer/               # Search, results, worker detail, bookings
    ├── booking/                # Booking detail, status badge, rating card
    └── profile/                # Shared profile screen + photo picker
```

### State Flow

```
Demo Mode (kDemoMode = true)
       │
       ▼
Providers short-circuit → demo_mode.dart in-memory store
       │
       ├── workerBookingsProvider(id)  → demoWorkerBookings (live getter)
       ├── customerBookingsProvider(id)→ demoCustomerBookings (live getter)
       ├── workerProfileProvider(id)   → demoWorkerProfiles list
       ├── searchResultsProvider       → demoSearchResults (skill-filtered)
       ├── bookingActionNotifier       → updateDemoBookingStatus() mutates store
       └── ratingNotifier              → addDemoRating() persists in session
```

Booking status changes (Accept/Decline/Start/Finish/Cancel) persist in `_demoBookingStatusOverrides` for the session, so the UI reflects real state transitions without a backend.

---

## Demo Mode

The app ships with `kDemoMode = true` in `lib/core/demo_mode.dart`. This means:

- **No Supabase credentials needed** — providers return mock data
- **No Firebase needed** — init errors are caught and logged
- **Full flow works** — login → search → book → accept → start → finish → rate
- **State persists in session** — booking status changes survive navigation

### Demo Accounts

| Role | Entry Point |
|------|-------------|
| Worker | Tap **"Enter as Worker"** on login |
| Customer | Tap **"Enter as Customer"** on login |

### Demo Data

**Workers:** Ravi Kumar (Plumber, ₹250/hr, ⭐4.8), Suresh Reddy (Plumber+Electrician, ₹300/hr, ⭐4.9), Manjunath B (Plumber+Mason, ₹200/hr, ⭐4.5), Venkatesh Rao (Electrician, ₹280/hr, ⭐4.7), Lakshmi Devi (Painter, ₹180/hr, ⭐4.6)

**Bookings (Worker view):** 1 Pending + 1 Accepted

**Bookings (Customer view):** 1 Pending + 1 Completed (with rating prompt)

---

## Running the App

### Prerequisites

- Flutter 3.22+
- Android SDK (minSdk 21)
- A connected Android device or emulator

### Quick Start (Demo Mode)

```bash
# Clone
git clone https://github.com/spoorthimuthuraj03-commits/Namma-Kelsa.git
cd Namma-Kelsa

# Install dependencies
flutter pub get

# Run (demo mode — no credentials needed)
flutter run
```

### With Real Backend

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Then set `kDemoMode = false` in `lib/core/demo_mode.dart`.

---

## Database Schema (Supabase)

| Table | Purpose |
|-------|---------|
| `profiles` | User role + basic info (linked to Supabase Auth) |
| `worker_profiles` | Skills, rate, city, PostGIS location, availability |
| `bookings` | Job requests with status lifecycle |
| `ratings` | 1–5 star reviews per completed booking |
| `fcm_tokens` | FCM push tokens per user |

**PostGIS RPC:** `search_workers_nearby(p_skill, p_lat, p_lng, p_radius_m, p_limit)` — uses `ST_DWithin` + `ST_Distance` to return workers ordered by distance.

**Triggers:**
- `after_rating_insert` → recalculates `worker_profiles.average_rating`
- `after_booking_completed` → increments `worker_profiles.completed_bookings_count`

---

## Booking Status Lifecycle

```
pending ──► accepted ──► in_progress ──► completed
   │            │
   └────────────┴──► cancelled
```

Transitions are validated in `BookingStatus.isValidTransitionTo()` (see `lib/core/extensions.dart`).

---

## Skill Categories

Plumber · Electrician · Carpenter · Painter · Cleaner · Mason · Welder · Gardener

---

## Project Status

| Area | Status |
|------|--------|
| UI / Screens | ✅ Complete |
| Demo Mode | ✅ Fully functional |
| Data Models | ✅ Complete (Freezed) |
| Service Layer | ✅ Implemented |
| Riverpod Providers | ✅ Demo-aware |
| Routing | ✅ Role-based GoRouter |
| Realtime (Supabase) | ✅ Service ready |
| Push Notifications | ✅ FCM service ready |
| Property-Based Tests | 🔄 In progress |

---

## License

MIT — see [LICENSE](LICENSE)

---

*Built with Flutter · Powered by Supabase · Designed for Bangalore's workforce*
