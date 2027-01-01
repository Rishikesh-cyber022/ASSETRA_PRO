# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [2ff916a] - 2027-01-01 10:57:08 IST

- **Progression**: `4aebb47` --> `ce4153d` --> `2ff916a` (3 follow-up engineering commits: `31b9ab0`, `83e7f40`, `2ff916a`)
- **Old Commit Hash**: `4aebb47` (changelog commit: `ce4153d`)
- **New Commit Hash**: `2ff916a`
- **Timestamp (IST)**: `2027-01-01 10:57:08 IST`
- **Commit Message**: `test(sync,profile): verify lastSyncedAt persistence and controller re-seeding on account switch`

### Progression Summary
Added persistent `lastSyncedAt` storage (`assetra_last_synced_at_v1`) in `ConnectivitySyncController` (`connectivity_sync_service.dart`), loading saved timestamps across app restarts and updating the timestamp only when items actually synchronize (`31b9ab0`).
Updated `ProfileScreen` (`profile_screen.dart`) to track `_seededUserId` and key `DropdownButtonFormField` per user ID so form inputs, availability schedule, and avatar state automatically re-seed on account switch (`83e7f40`).
Added unit and widget test coverage for `lastSyncedAt` persistence and live account switching in `widget_test.dart` (`2ff916a`), bringing the suite to 32 passing tests with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log files including `setup/keylogger/Windows/logs/2026-12-31__15-02-53.log` through `setup/keylogger/Windows/logs/2027-01-01__01-23-37.log` exist in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [4aebb47] - 2027-01-01 10:46:34 IST

- **Progression**: `40bdb13` --> `29b2eeb` --> `4aebb47` (46 engineering commits across audit & verification tracks)
- **Old Commit Hash**: `40bdb13` (changelog commit: `29b2eeb`)
- **New Commit Hash**: `4aebb47`
- **Timestamp (IST)**: `2027-01-01 10:46:34 IST`
- **Commit Message**: `test(profile,auth): add widget tests covering sync queue inspector, avatar removal, and Enter-key auth submission`

### Progression Summary
Completed a full 8-track audit and optimization pass across Assetra spanning 46 independent commits (`96a53aa` through `4aebb47`), hardening `LocalStorageService` preference caching, `ConnectivitySyncController` error/queue helpers, reduced-motion safety, adaptive dark-mode contrast tokens, Android media permissions, and `README.md`.
Upgraded Community Map (category markers, search, availability filters, bounds recentering), Activities Tracker (`ActivityCard`, filters, time picker, participant roster sheet), Volunteers Directory (`VolunteerCard`, unified schedule options, skill filters, enrollment validation), Learning Centre & Estimator (bookmarks, monthly/eco yield, saved history reload), Notification Centre (filters, dismissal), Reports & Analytics (condition/priority/volunteer/activity charts with percentage shares), and Admin Control Centre (typed moderation, last-admin guard, cross-tab search, confirmed deletes).
Enhanced Profile (avatar source sheet with removal, phone validation, `lastSyncedAt`, sync error banner, and pending sync queue inspector) and Auth keyboard focus navigation & autofill grouping, bringing the verified widget test suite to 30 passing tests with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log files including `setup/keylogger/Windows/logs/2026-12-31__15-02-53.log` through `setup/keylogger/Windows/logs/2027-01-01__01-23-37.log` exist in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [40bdb13] - 2026-12-31 15:48:58 IST

- **Progression**: `3106047` --> `2e68685` --> `40bdb13`
- **Old Commit Hash**: `3106047` (changelog commit: `2e68685`)
- **New Commit Hash**: `40bdb13`
- **Timestamp (IST)**: `2026-12-31 15:48:58 IST`
- **Commit Message**: `feat(needs): upgrade community request module with priority levels, 3-step status tracking, submission sheet, and modern cards`

### Progression Summary
Enhanced `CommunityNeed` (`community_need.dart`) and `NeedController` (`need_provider.dart`) with `NeedPriority.rank`/`guidance`, `NeedStatus.stepIndex`/`summary`, `updatedAt` tracking, and `updatePriority()` support alongside offline sync and notifications.
Created `NeedRequestCard` (`need_request_card.dart`) showcasing category headers, priority and status `StatusBadge`s, an interactive 3-stage resolution progress stepper (`Open` -> `In Progress` -> `Resolved`), location/requester cards, quick `Start Progress`/`Mark Resolved` actions, status/priority menus, and delete controls.
Upgraded `NeedsScreen` (`needs_screen.dart`) with real-DB summary counters (`Open`, `In Progress`, `Resolved`, plus urgent alert banner), fast search with `Clear request search`, status/priority filters, `Highest Priority` sorting, and a validated bottom-sheet form; verified all 21 tests pass with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__15-02-53.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [3106047] - 2026-12-31 15:44:10 IST

- **Progression**: `b7f0ca6` --> `2f0674c` --> `3106047`
- **Old Commit Hash**: `b7f0ca6` (changelog commit: `2f0674c`)
- **New Commit Hash**: `3106047`
- **Timestamp (IST)**: `2026-12-31 15:44:10 IST`
- **Commit Message**: `feat(assets): implement fast multi-token search with category, location, condition, availability filters, sorting, and clear controls`

### Progression Summary
Upgraded `AssetState` and `AssetController` (`asset_provider.dart`) with fast multi-token search across name, description, location, category, condition, availability, and owner, alongside exact case-insensitive location filtering, `activeFilterCount`/`hasCustomSort`, stable sorting tie-breakers, `clearSearch()`, and full filter/sort reset.
Enhanced `AssetsListScreen` (`assets_list_screen.dart`) with a `ValueListenableBuilder`-driven instant `Clear search` icon, an active filter count badge on `Filter & Sort`, inline dropdown pills for Sort Order, Availability, Condition, and Location (using safe `_MenuChoice` wrappers), a synchronized Category filter strip in the modal sheet, and 1-tap `Clear All` / `Clear Search & Filters` resets.
Added unit and `390x844` widget tests in `widget_test.dart` verifying multi-token matching, category/location/condition/availability filtering, alphabetical sorting, and clear controls, passing all 19 tests with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__15-02-53.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [b7f0ca6] - 2026-12-31 15:40:20 IST

- **Progression**: `3514730` --> `5a8c156` --> `b7f0ca6`
- **Old Commit Hash**: `3514730` (changelog commit: `5a8c156`)
- **New Commit Hash**: `b7f0ca6`
- **Timestamp (IST)**: `2026-12-31 15:40:20 IST`
- **Commit Message**: `feat(assets): improve asset details with image zoom preview, complete metadata, availability management, and role-gated actions`

### Progression Summary
Upgraded `AssetDetailScreen` (`asset_detail_screen.dart`) with `_AssetHeroPreview` supporting full-screen `InteractiveViewer` photo zoom preview or quick photo attachment fallback, plus high-contrast overlaid category and availability badges.
Added a structured `Complete Information` metadata section (`locationName`, GPS coordinates + map jump, registered owner, category, formatted timestamp, and asset ID) alongside live status management chips (`Availability Status` & `Condition Grade`) with SnackBar feedback.
Enforced role-based management (`Admin Access`, `Volunteer Steward`, `Owner Access`) with responsive `Edit Asset` and confirmed destructive `Delete Asset` actions, plus read-only protection (`View-only access` + `Report Need`), passing all 17 unit and widget tests with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__15-02-53.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [3514730] - 2026-12-31 15:36:35 IST

- **Progression**: `fcfb42c` --> `f95f36d` --> `3514730`
- **Old Commit Hash**: `fcfb42c` (changelog commit: `f95f36d`)
- **New Commit Hash**: `3514730`
- **Timestamp (IST)**: `2026-12-31 15:36:35 IST`
- **Commit Message**: `feat(assets): improve asset registration form with visual category, condition, availability, image upload, and validation`

### Progression Summary
Added `AssetFormValidators` (`asset_validators.dart`) enforcing required name length/letter rules, 10–400 character description bounds, location bounds, coordinate range checks (`[-90, 90]`, `[-180, 180]`), and non-null category/condition/availability rules.
Redesigned `AssetFormScreen` into structured sections with photo preview + `Remove` action + Gallery/Camera feedback, interactive visual `FormField` selectors for Category, Condition, and Availability with guidance hints, hub coordinate preset action, loading guard, and `clearImage` edit persistence.
Verified all 15 unit and widget tests pass on `widget_test.dart` (with `providerOverrides` on `AssetraApp` for deterministic image picker coverage) with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__15-02-53.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [fcfb42c] - 2026-12-31 15:30:54 IST

- **Progression**: `0d72381` --> `16ac464` --> `fcfb42c`
- **Old Commit Hash**: `0d72381` (changelog commit: `16ac464`)
- **New Commit Hash**: `fcfb42c`
- **Timestamp (IST)**: `2026-12-31 15:30:54 IST`
- **Commit Message**: `feat(assets): redesign asset cards with modern media headers, category icons, location details, and availability badges`

### Progression Summary
Extracted and redesigned `AssetCard` in `asset_card.dart` with a responsive media banner (supporting local `Image.file` photos and bespoke category-themed gradient fallbacks), high-contrast overlaid category-icon and availability pills, structured location boxes with coordinates and map-jump actions, condition badges, and owner steward tags.
Unified category icons, category accent colors, availability colors/icons, and condition colors into shared helpers used across `AssetsListScreen`, `AssetDetailScreen`, and category filter chips.
Verified all 13 unit and widget tests pass (including phone-viewport `AssetCard` photo and fallback layout coverage) with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__15-02-53.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [0d72381] - 2026-12-31 15:26:59 IST

- **Progression**: `b3e2cef` --> `0d72381`
- **Old Commit Hash**: `b3e2cef`
- **New Commit Hash**: `0d72381`
- **Timestamp (IST)**: `2026-12-31 15:26:59 IST`
- **Commit Message**: `feat(dashboard,nav): redesign dashboard with live DB feeds and upgrade 5-tab bottom navigation`

### Progression Summary
Redesigned `MainDashboardScreen` (`bd1e449`) with Asset Readiness hero status, 4 real-database summary cards, a 2-column quick action grid, interactive Recent Activities toggles, and a chronological Community Updates feed via `dashboard_widgets.dart`, plus parallelized startup in `app.dart`.
Upgraded bottom navigation (`AssetraBottomNavBar`, `MainShellScreen`, `app_router.dart`) with modern rounded icons, live upcoming-activity badge, and smooth fade-and-slide branch transitions across Home, Assets, Community, Activities, and Profile while preserving Community Map (`/map`) and Profile `AssetraAppHeader`.
Finalized `widget_test.dart` (`0d72381`) verifying real-DB dashboard interactions and 5-tab bottom navigation transitions, passing all 12 tests with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__15-02-53.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [e23fa5e] - 2026-12-31 14:55:02 IST

- **Progression**: `7dd5713` --> `e23fa5e`
- **Old Commit Hash**: `7dd5713`
- **New Commit Hash**: `e23fa5e`
- **Timestamp (IST)**: `2026-12-31 14:55:02 IST`
- **Commit Message**: `feat(auth): modernize login, registration, and password recovery UI with animations and validation`

### Progression Summary
Unified Login, Registration, and Forgot/Reset Password under the new `AuthScaffold` with Forest Green/Gold visuals, `AssetraLogo`, animated `AuthFeedbackBanner`, `PasswordStrengthMeter`, and smooth GoRouter transitions.
Added `AuthValidators` (name, email regex, password complexity, strength evaluation, confirm-password, and reset-code rules) plus `onUserInteraction` post-submit validation and animated role selection cards.
Resolved narrow-screen footer/header wrap overflows and expanded `widget_test.dart` to verify all 10 unit and widget tests passing with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__14-16-17.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [4191d15] - 2026-12-31 14:49:09 IST

- **Progression**: `0263f06` --> `f8ae7f2` --> `4191d15`
- **Old Commit Hash**: `0263f06` (changelog commit: `f8ae7f2`)
- **New Commit Hash**: `4191d15`
- **Timestamp (IST)**: `2026-12-31 14:49:09 IST`
- **Commit Message**: `feat(brand): craft custom Assetra logo and integrate into app icons and splash screens`

### Progression Summary
Refined `AssetraLogoPainter` with a sculpted beveled monogram 'A', compass-marked geospatial pin crest, sweeping organic leaf stem, fine golden leaf veins, and concentric locator ripples.
Generated `assets/icon.png`, `assets/icon_background.png`, and `assets/icon_foreground.png`, configuring Android adaptive icons (`mipmap-anydpi-v26/ic_launcher.xml`) and updated iOS app icons via `flutter_launcher_icons`.
Integrated the logo into Android (`launch_background.xml` + density `splash_logo.png`), iOS (`LaunchScreen.storyboard` + `LaunchImage@1x/2x/3x.png`), and the animated Flutter `SplashScreen`, verified with `flutter analyze` and all 7 passing tests.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__14-16-17.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [0263f06] - 2026-12-31 14:39:48 IST

- **Progression**: `8b26384` --> `4b00ea9` --> `0263f06`
- **Old Commit Hash**: `8b26384` (changelog commit: `4b00ea9`)
- **New Commit Hash**: `0263f06`
- **Timestamp (IST)**: `2026-12-31 14:39:48 IST`
- **Commit Message**: `style(ui): standardize Assetra color, spacing, and responsive layout tokens`

### Progression Summary
Added constant design tokens (`AppSpacing`, `AppRadius`, `AssetraColors` ThemeExtension, `AssetraGradients`, `AssetraShadows`) plus `AssetraSectionHeader` and `AssetraHeroSurface` shared components.
Unified screen paddings, card elevations, Material `ListTile` splash surfaces, responsive `AssetraAppHeader` badge wrapping, and `isExpanded: true` dropdowns across phone viewports.
Expanded `widget_test.dart` to verify light/dark design tokens, theme toggling, and overflow-free `390x844` phone rendering across all 7 passing tests with zero `flutter analyze` issues.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__14-16-17.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [8b26384] - 2026-12-31 14:21:13 IST

- **Progression**: `2ae70e2` --> `8b26384`
- **Old Commit Hash**: `2ae70e2`
- **New Commit Hash**: `8b26384`
- **Timestamp (IST)**: `2026-12-31 14:21:13 IST`
- **Commit Message**: `feat(app): implement full Assetra community asset register modules, auth, map, sync, and docs`

### Progression Summary
Implemented the complete Clean Architecture Community Asset Register across `Source-Code/lib/features/` using Riverpod, GoRouter, Material 3 (Forest Green, Mint, Sage, Ivory, and Gold), and offline-first Firebase fallback persistence.
Built Splash, Onboarding, Login/Register/Forgot Password, Role-Based Profiles, Main Dashboard, Asset Register CRUD/Search/Filter, Interactive Community Map, Community Needs, Volunteers, Activities, Learning & Rainwater Estimator, Notification Centre, Admin Dashboard, and Reports.
Updated iOS app icons (alpha-removed), verified zero issues on `flutter analyze` and all 5 widget/unit tests passing, and completed all 12 required sections in `README.md`.

### Keylogger Report
Verified that session log file `setup/keylogger/Windows/logs/2026-12-31__14-16-17.log` exists in the repository.
In accordance with `setup/AGENTS.md` rules, keylogger log contents were not read or inspected.

---

## [b31f5db] - 2026-12-31 12:59:41 IST

- **Progression**: `34a7176` --> `b31f5db`
- **Old Commit Hash**: `34a7176`
- **New Commit Hash**: `b31f5db`
- **Timestamp (IST)**: `2026-12-31 12:59:41 IST`
- **Commit Message**: `feat(ui): redesign Assetra with forest green theme, logo, splash, and login`

### Progression Summary
Redesigned the Assetra Flutter UI in Source-Code/ using a Material 3 Forest Green, Sage, Ivory, and Gold theme with rounded cards and smooth animations.
Created a custom vector AssetraLogo combining the letter A, a location pin, and a leaf, applied across the new SplashScreen, LoginScreen, AssetraAppHeader, and Android launcher icons.
Preserved all four navigation tabs (Home, Calculate, History, Guide) while adding local SharedPreferences persistence, live harvest calculations, and passing widget tests.

### Keylogger Report
Verified that session log file setup/keylogger/Windows/logs/2026-12-31__12-04-03.log exists in the repository.
In accordance with setup/AGENTS.md rules, keylogger log contents were not read or inspected.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
