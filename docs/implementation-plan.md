# Jelajah Nusantara — Implementation Plan

## Current status

Phase 1 reference analysis is complete. No Flutter application or UI screen has been implemented in this phase. The workspace did not contain an existing Flutter project (`pubspec.yaml` was not present at the workspace root during inspection).

## Technical direction

- Flutter and Dart, frontend only.
- Material 3 as a behavioral base with a bespoke theme matching the references.
- Feature-first organization with centralized tokens, routes, mock data, and shared components.
- Deterministic in-memory state; no authentication, backend, database, operational railway API, or remote AI service.
- Start with Flutter SDK capabilities. Add only packages justified by a concrete need.

Proposed dependencies, subject to compatibility checks against the installed SDK in Phase 2:

- `go_router` for named/declarative routes.
- `flutter_riverpod` for shared demo state.
- `flame` for Train Runner and `audioplayers` for local game audio. The temporary `video_player` dependency was removed after both previews became playable.
- `flutter_svg` only for project-owned SVG artwork that materially improves fidelity.
- `google_fonts` only if an online/runtime dependency is avoided by bundling the selected font or if package behavior is validated for the demo environment. A bundled font is preferable for a reliable offline pitch.

## Proposed project structure

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    app_shell.dart
  core/
    theme/
      app_colors.dart
      app_gradients.dart
      app_spacing.dart
      app_radii.dart
      app_text_styles.dart
      app_theme.dart
    constants/
    extensions/
  data/
    models/
    mock/
      mock_customer.dart
      mock_journey.dart
      mock_achievements.dart
      mock_assistant.dart
  features/
    home/
    assistant/
    live_journey/
    jelajah/
    achievement/
    train_runner/
    puzzle_jalur/
  shared/
    state/
      demo_state.dart
    widgets/
      app_bottom_nav.dart
      landmark_header.dart
      status_pill.dart
      progress_card.dart
      reward_card.dart
      primary_gradient_button.dart
assets/
  images/
  vectors/
  video/
docs/
```

Folder names may be adjusted to match `flutter create` conventions, but concerns should remain separated.

## Milestones

### Phase 1 — Reference analysis (complete)

- [x] Inventory all reference images, text, and videos.
- [x] Identify pages 1–7.
- [x] Analyze pages 1–5 individually.
- [x] Extract shared palette and visual rules.
- [x] Identify reusable UI components.
- [x] Map navigation and shared demo state.
- [x] Verify both video mappings and inspect representative frames.
- [x] Document ambiguities and asset limitations.
- [x] Create the four requested planning documents.

### Phase 2 — Flutter foundation

1. [x] Confirm Flutter/Dart versions and target Android plus Web.
2. [x] Initialize the project at the workspace root without modifying `reference/`.
3. [x] Add only compatible, required dependencies.
4. [x] Create the feature-first folders and application entry point.
5. [x] Implement design tokens/theme and bundled offline typography.
6. [x] Define immutable mock models and seeded data sources.
7. [x] Implement the Riverpod session state and idempotent arrival transition.
8. [x] Configure named routes and the five-item shell navigation.
9. [x] Register asset folders and establish semantic asset naming.
10. [x] Add smoke/widget tests for startup, routes, and state transition.

**Exit criteria:** App starts on Home shell; theme, routing, mock data, and shared state compile; no finished screen fidelity is claimed yet.

**Phase 2 validation:** `flutter analyze --no-pub` reports no issues. Four Flutter tests pass. A Web debug bundle was generated in `build/web`. Android project files are generated, but an Android build was not attempted because the active Java 25 runtime is outside the generated Gradle 8.14 compatibility range (Java 17–24); configure a compatible JDK before Android build validation.

### Phase 3 — Screens 1–3

**Status:** Complete. See `docs/phase-3-validation.md` for interaction coverage and documented visual deviations.

#### Page 1 — Home

- Build header and Pay overlap.
- Build service, journey, exploration, utility, and promo sections.
- Wire assistant, live journey, and Jelajah entry points.
- Add stable feedback for out-of-scope actions.
- Compare against `1_Home.png` at target and alternate viewports.

#### Page 2 — Journey Assistant

- Build fixed header/navigation and scrollable conversation.
- Build assistant/user bubbles and train recommendation card.
- Implement predefined prompt matching and deterministic responses.
- Verify keyboard insets and composer visibility.
- Compare against `2_AI.png` at target and alternate viewports.

#### Page 3 — Live Journey

- Reconstruct the stylized map, metrics, progress card, and station timeline.
- Implement guide details and a local arrival-reminder toggle.
- Add an explicit demo-only Simulate Arrival action without disrupting hierarchy.
- Wire arrival state to page 5.
- Compare against `3_Live Journey.png` at target and alternate viewports.

**Exit criteria:** Pages 1–3 navigate without dead ends, render without overflow, and share one coherent journey state.

### Phase 4 — Screens 4–5

**Status:** Complete. See `docs/phase-4-validation.md` for interaction coverage, responsive checks, and accepted visual deviations.

#### Page 4 — Jelajah Nusantara

- Build segmented control, hero progress card, horizontal discovery rail, milestone list, and Yogyakarta Stage banner.
- Provide deterministic content/state for all four tabs while preserving the pictured Distance tab.
- Render pre-arrival (427 KM/locked) and post-arrival (942 KM/unlocked) variants.
- Compare against `4_Jelajah Nusantara.png` at target and alternate viewports.

#### Page 5 — Achievement Unlocked

- Build immersive gradient/background layers and medallion composition.
- Build contribution, next milestone, and reward cards.
- Add restrained entrance animations suitable for a pitch demo.
- Wire close and reward-detail behavior; ensure unlock state persists for the session.
- Compare against `5_Achievement Screen.png` at target and alternate viewports.

**Exit criteria:** Explicit arrival produces exactly one 515 KM update, unlocks the achievement and voucher, and the Jelajah hub reflects the updated state.

### Phase 5 — Screens 6–7 placeholders

**Status:** Complete. See `docs/phase-5-validation.md` for media verification, lifecycle coverage, and placeholder limitations.

1. Copy the verified videos into `assets/video/` and register them.
2. Create a shared lifecycle-safe video preview scaffold.
3. Add per-page title/back treatment plus play, pause, replay, loading, and error states.
4. Preserve 9:16 media framing across supported portrait sizes.
5. Pause on app lifecycle changes and dispose controllers.
6. Add a minimal game-preview choice from the unlocked Yogyakarta Stage, pending confirmation of the missing reference.

**Exit criteria:** Both local videos play reliably offline, can be replayed, and always allow return navigation. No playable-game claim is made.

### Phase 6 — Integration and QA

**Status:** Complete for the Web demo target. See `docs/phase-6-validation.md` for the full-flow checklist, visual comparison, media verification, validation results, and known limitations. Android build validation remains pending a Java 17–24 runtime.

- Exercise the full deterministic demo: Home → Live Journey → Simulate Arrival → Achievement → Reward/Jelajah → game preview.
- Exercise Home → Journey Assistant and all back paths.
- Run `dart format`, `flutter analyze`, and relevant Flutter tests.
- Build the selected demo target successfully.
- Test at 360 × 800 and 430 × 932 logical viewports.
- Check text scaling, safe areas, keyboard, scroll extents, clipped shadows, and image aspect ratios.
- Check asset loading and video playback from a clean app launch.
- Capture comparison screenshots for pages 1–5 and resolve material deviations.
- Update all page checklists and record any accepted visual limitations.

### Phase 7 — Playable Train Runner

**Status:** Complete and accepted for iterative improvement. See `docs/train-runner-validation.md`.

- [x] Add Flame and local audio support.
- [x] Replace only the Train Runner preview route with playable gameplay.
- [x] Implement jump, fast-fall, boost, collision, coins, score, tickets, pause, restart, and game-over.
- [x] Persist best-run state in the existing in-memory Riverpod session.
- [x] Generate and bundle the Yogyakarta panorama.
- [x] Extract the supplied video audio and add responsive local cues.
- [x] Validate both target viewports, analyzer, tests, and Web build.
- [x] Review Train Runner visual/game feel before beginning Puzzle Jalur.

### Phase 8 — Playable Rail Rush

**Status:** Complete. See `docs/puzzle-jalur-validation.md`.

- [x] Replace the Puzzle Jalur preview route with a playable 4 x 4 Flutter board.
- [x] Implement five deterministic rotation levels, reciprocal bitmask validation, BFS route ordering, Rush timer, limited hints, combo, invalid feedback, and train traversal.
- [x] Persist campaign/Daily progress locally and grant +50 Poin Jelajah only once after Level 5.
- [x] Generate the station strip; extract reference ambience and add responsive local cues.
- [x] Update the Stage, demo flow, and both target viewport tests.
- [x] Remove runtime preview MP4 copies and `video_player`, preserving `reference/`.

## Fidelity review method

For each of pages 1–5:

1. Render at a viewport matching the reference aspect as closely as practical.
2. Capture the screen with deterministic mock state.
3. Compare structure first: vertical section positions, card proportions, and major artwork.
4. Compare typography, spacing, radii, borders, shadows, and colors.
5. Verify touch states and transitions separately from the static comparison.
6. Repeat on the alternate viewport to catch overflow or overfitted dimensions.
7. Record remaining limitations before marking that page complete.

## Risks and decisions needed later

- **Artwork extraction:** Flattened source images make clean extraction uncertain. Prefer reconstruction until a specific decorative crop is proven clean.
- **Typography:** Exact family is unknown. Select through visual comparison and bundle it for offline reliability.
- **Game entry:** No game-selection screen is supplied. Confirm whether Yogyakarta Stage opens a selector, Train Runner directly, or another future design before finalizing Phase 5 navigation.
- **Rewards destination:** No My Rewards screen is supplied. Keep the local reward-details treatment intentionally small.
- **Localization:** Mixed English/Indonesian copy should be preserved for fidelity in the first prototype, but all copy should be centralized.
- **Demo date:** Static copy contains `Today` and `Jum, 18 Apr`; avoid binding it to the real system date unless the pitch script requires it.
- **Brand assets:** No official logo/icon source files are included; do not imply pixel-perfect brand reproduction where only raster references exist.

## Phase 1 validation record

- Confirmed 9 PNG reference files, 2 MP4 files, 2 text files, and 1 empty plan file.
- Confirmed image dimensions programmatically.
- Confirmed both videos are portrait 720 × 1280 H.264/AAC at 24 fps and approximately 10 seconds.
- Sampled three frames from each video to verify content-to-page mapping.
- No Flutter build/analyze/test was run because Phase 1 explicitly excludes implementation and no Flutter project exists yet.
