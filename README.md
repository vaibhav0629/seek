# Seek

A Flutter and Firebase mobile application for discovering local sports clubs, organizing casual meets, managing RSVPs and payments, chatting with club members, and running tournaments.

---

## Features

- **Authentication & User Profiles**
  - Email/password registration and login via Firebase Auth.
  - Real-time password strength indicator and form validation.
  - Editable player profiles with city, phone number, skill level, and favorite sports.
- **Club Discovery & Management**
  - Browse public clubs with live search and sport/city filters.
  - **Near Me** GPS-based club discovery with adjustable search radius (5–100 km) powered by `geolocator`.
  - Create public or private clubs with optional GPS coordinates.
  - Role-based member management (Owner, Admin, Member) with promote and remove actions.
- **Real-Time Club Chat & Local Notifications**
  - Members-only real-time group chat per club.
  - Swipe-to-reply with quoted message previews and soft-delete moderation (author or club admin).
  - Native local notification banners (`flutter_local_notifications`) for new chat messages, replies, waitlist updates, and payment confirmations.
- **Meets & Transactional RSVPs**
  - Club admins can schedule meets with venue, date/time, player capacity, and optional registration fee (IDR).
  - Transactional RSVP system with automatic waitlist placement and automatic promotion when a confirmed player leaves.
  - Organizer check-in and payment status toggles.
- **Payments Tracking**
  - Dedicated organizer view per meet with a live collection progress card (`PaymentSummaryCard`).
  - Mark payments as paid with method selection (Cash, Bank transfer, E-wallet, Other), automatically synced with the participant's RSVP status.
  - Detailed modal receipt sheet for every payment record.
- **Competitions & Scoring**
  - Supports **Padel** and **Basketball** scoring.
  - Automatic **Round Robin** schedule generation (including doubles pairing for Padel) with live standings and match history.
  - **Single Elimination** tournament brackets with seeding, bye handling, automatic winner advancement, and champion tracking.

---

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Navigation:** GoRouter (`go_router`) with `StatefulShellRoute.indexedStack`
- **Backend:** Firebase Auth & Cloud Firestore
- **Device Services:** `geolocator` (GPS), `flutter_local_notifications` (local banners)

---

## Project Structure

The codebase follows a **feature-first clean architecture** (`data`, `domain`, `presentation`):

```text
lib/
├── app/
│   ├── router/          # GoRouter configuration & centralized AppRoutes
│   ├── shell/           # MainShell (4-tab bottom nav) & CreateScreen
│   ├── app.dart         # Root SeekApp widget & notification listener
│   └── theme.dart       # Dark Material 3 theme
├── core/
│   ├── config/          # AppConfig (kBypassAuth) & AppOptions
│   ├── mock/            # In-memory mock data & collection helpers
│   ├── utils/           # Currency formatting, Firestore parsers, validators
│   └── widgets/         # Shared UI components (PrimaryButton, EmptyState, etc.)
└── features/
    ├── auth/            # Welcome, Login, Register
    ├── chat/            # Real-time club chat, replies, soft-delete
    ├── clubs/           # Club list, detail, creation, Near Me GPS search
    ├── competitions/    # Club tournaments & registration
    ├── discover/        # Public club search & filtering
    ├── meets/           # Meet scheduling, RSVPs, waitlist, check-in
    ├── notifications/   # Firestore notification listener & local banners
    ├── payments/        # Payment summary, method picker, receipt sheet
    ├── profile/         # User profile & edit bottom sheet
    └── scoring/         # Round-robin, brackets, standings, score input
