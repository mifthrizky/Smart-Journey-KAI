# Jelajah Nusantara — Implementation Plan

## Current status

The Flutter pitching prototype is feature-complete for the final hardening milestone. Home, Tiket Saya, contextual Journey Assistant, Live Journey, Achievement, Rewards Wallet, Jelajah, Account, Rail Adventure, and Rail Rush are implemented with local persistence and deterministic demo data.

## Technical direction

- Flutter and Dart, frontend only.
- Material 3 as a behavioral base with a bespoke theme matching the references.
- Feature-first organization with centralized tokens, routes, mock data, and shared components.
- Deterministic Riverpod state persisted locally with Shared Preferences; no authentication, backend, operational railway API, payment, or remote AI service.
- Start with Flutter SDK capabilities. Add only packages justified by a concrete need.

Proposed dependencies, subject to compatibility checks against the installed SDK in Phase 2:

- `go_router` for named/declarative routes.
- `flutter_riverpod` for shared demo state.
- `flame` for Train Runner and `audioplayers` for local game audio. The temporary `video_player` dependency was removed after both previews became playable.
- `flutter_svg` only for project-owned SVG artwork that materially improves fidelity.
- `google_fonts` only if an online/runtime dependency is avoided by bundling the selected font or if package behavior is validated for the demo environment. A bundled font is preferable for a reliable offline pitch.

## Final hardening — version 1.0.0+1

- [x] Context-aware bottom navigation for Journey Assistant.
- [x] Tiket → Live Journey/RailFood uses push navigation and preserves the back stack.
- [x] Jelajah secondary categories use independent horizontal filter chips.
- [x] Branded unknown-route page with Home recovery action.
- [x] Account exposes a confirmed, awaited, idempotent demo reset.
- [x] Android identity changed to `com.mifthrizky.jelajahnusantara` with portrait orientation, adaptive icon, Android 12 splash, and secret-free signing configuration.
- [x] Runtime raster assets migrated to registered WebP files; legacy PNG sources are not bundled.
- [x] GitHub Pages workflow validates, tests, builds, packages, and deploys Web from `main`.
- [ ] Signed APK/AAB and device installation require the release keystore environment variables and a connected Android 12+ device.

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

### Phase 5 — Historical recorded-reference validation (retired)

**Status:** Retired after Rail Adventure and Rail Rush became playable. See `docs/phase-5-validation.md` only as historical media-validation evidence; no video placeholder is registered at runtime.

1. Copy the verified videos into `assets/video/` and register them.
2. Create a shared lifecycle-safe video preview scaffold.
3. Add per-page title/back treatment plus play, pause, replay, loading, and error states.
4. Preserve 9:16 media framing across supported portrait sizes.
5. Pause on app lifecycle changes and dispose controllers.
6. Add a minimal game-preview choice from the unlocked Yogyakarta Stage, pending confirmation of the missing reference.

**Exit criteria:** Both local videos play reliably offline, can be replayed, and always allow return navigation. No playable-game claim is made.

### Phase 6 — Integration and QA

**Status:** Superseded by final hardening. Web release is validated; Android packaging requires command-line tools plus release signing credentials.

- Exercise the full deterministic demo: Home → Tiket → Live Journey → Arrival → Achievement → Wallet/Jelajah → playable games.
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
- [x] Persist campaign/Daily progress locally and grant +50 Poin Rail only once after Level 5.
- [x] Generate the station strip; extract reference ambience and add responsive local cues.
- [x] Update the Stage, demo flow, and both target viewport tests.
- [x] Remove runtime preview MP4 copies and `video_player`, preserving `reference/`.

### Phase 9 — Customer lifecycle engagement

**Status:** Complete. See `docs/lifecycle-engagement-validation.md`.

- [x] Add a contextual floating Loko launcher and source-aware Assistant suggestions.
- [x] Replace the Home assistant shortcut with `Aktivitas Hari Ini`.
- [x] Add a persistent, always-visible back action to Tiket Saya.
- [x] Split Jelajah into deep-linkable Hari Ini, Eksplorasi, and Koleksi sections.
- [x] Add a seven-day Paspor Harian, streak rules, lifecycle-aware missions, and idempotent day-3/day-7 Poin Rail rewards.
- [x] Replace the Account placeholder with a functional lifecycle center.
- [x] Extract Smart Journey preferences into a shared Tiket/Account sheet.
- [x] Upgrade the product snapshot to schema version 3 while retaining the existing storage key and version-2 compatibility.
- [x] Extend local pitch evidence with Loko, ticket, daily, Account, and referral events.

### Phase 12 — Exploration game maturity

**Status:** Implementation and automated validation complete; final manual release-mode playtest remains.

- [x] Replace the Yogyakarta Stage selector with an inline `Game Perjalanan` hub.
- [x] Add direct game navigation, state summaries, and consistent Coin/Stars/Poin Rail terminology.
- [x] Add Rail Adventure route progress and three persistent, idempotent city missions.
- [x] Migrate the product snapshot to schema version 4 with `bestTickets` → best coins compatibility.
- [x] Implement a true 1.4-second city-scene crossfade without resetting gameplay or audio.
- [x] Approve and integrate Rail Adventure concept A track/barrier production assets.
- [x] Implement Rail Rush first-run tutorial, route analysis, connector feedback, and refined track painter.
- [x] Approve and integrate Rail Rush storyboard A as five city scenes and one miniature locomotive.
- [x] Complete full-suite and Web release-build validation.
- [ ] Complete manual release-mode playtest in the target browser/device.

### Phase 13 — Branded loading experience

**Status:** Complete for the Web demo target. Final analyzer, test-suite, and Web release-build results are recorded in the handoff.

- [x] Start Flutter immediately and restore local product state inside a non-blocking bootstrap gate.
- [x] Add an adaptive rail-journey loading page with a full 1.4-second recording timeline and reduced-motion fallback.
- [x] Warm only the Home header and Loko companion before entering the app.
- [x] Add matching pre-Flutter Web and Android launch surfaces without introducing a loading route.
- [x] Replace the Daily Mission spinner and Rail Adventure blank loading surface with contextual loaders.
- [x] Generate and optimize the transparent loading train asset.
- [x] Enlarge startup into the Cinematic Departure composition with a hero-scale train, dimensional track, subtle landscape depth, and a decode-safe native fallback.
- [x] Make the Web boot shell fluid at both `393x852` and the `1080x2340` portrait recording canvas so the HTML-to-Flutter handoff keeps a consistent visual scale.
- [x] Complete full-suite and Web release-build validation.

### Phase 14 — Game runtime optimization

**Status:** Implementation complete; automated and release-build validation recorded in the final handoff.

- [x] Isolate Rail Rush timer, journey train, board train, and shake animations so the complete game tree is not rebuilt every frame.
- [x] Cache the Rail Rush train path metric and add repaint boundaries around static board tiles and scene artwork.
- [x] Add decode-size hints for Rail Rush scenes and its miniature locomotive.
- [x] Keep the Rail Adventure `GameWidget` stable and update HUD/control surfaces through a snapshot notifier.
- [x] Load only the active Rail Adventure skin and current/prefetched city themes, releasing completed transition assets safely.
- [x] Downsize phone-runtime sprites while retaining full-resolution PNG sources under `reference/source-assets`.
- [x] Prewarm repetitive coin/rotation cues through bounded audio pools and cap transient runner effects.
- [x] Add a runtime sprite decode-budget test and rerun both games' domain/widget suites.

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
