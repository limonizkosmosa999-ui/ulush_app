# Architecture Overview

Ulush is structured as a feature-oriented Flutter application with a clear separation between UI, state, models, and mock data.

## Core principles

- UI widgets stay focused on presentation.
- Business state is managed in dedicated logic classes.
- Shared styling and spacing are centralized in `core/constants` and `core/theme`.
- The app is intentionally backend-free and uses mock repositories / models so the screens remain functional without a live API.

## Main layers

- `lib/main.dart` — bootstraps the app and registers global providers.
- `lib/core/` — theme, colors, sizes, text styles, and shared constants.
- `lib/data/` — mock data used to simulate content and orders.
- `lib/models/` — immutable DTO-like classes.
- `lib/logic/` — state containers using `flutter_bloc`.
- `lib/layout/` — root shell that opens the campaign-focused home screen.
- `lib/screens/` — feature pages and local widgets.
- `lib/shared/` — reusable UI components.

## State management split

### Cubit

- `NotificationsCubit` manages unread/read notifications and aggregations for notification sections.
- `ImpactCubit` and `GlobalFeedCubit` manage screen-level state for the impact and feed areas.

Campaign category selection and donation amount selection are local to `HomeScreen` and `FundraiserDetailScreen`.

This split keeps cross-screen state in the correct place while avoiding duplicated logic inside widgets.
