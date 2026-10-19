# Phase 6 — Integration and QA

## Outcome

Phase 6 is complete for the selected Web demo target. The deterministic pitch flow, shell navigation, arrival transition, achievement state, journey-time Stage access, and both game routes were exercised together.

No production navigation or layout defect remained after the integration pass. A full-flow test was added to prevent regressions across the previously isolated milestones.

## Final demo flow checklist

- [x] Launch on Home and confirm the dashboard renders.
- [x] Open Journey Assistant from Home; seeded conversation, suggestions, deterministic responses, composer, and return navigation remain available.
- [x] Open Live Journey from Home.
- [x] Scroll through the live route and use `Simulate arrival in Yogyakarta`.
- [x] Confirm the journey completes exactly once and distance changes from 427 KM to 942 KM.
- [x] Confirm Achievement Unlocked opens and can be closed.
- [x] Confirm Yogyakarta Stage is playable during the active journey and remains available after achievement completion.
- [x] Open the Stage choice sheet.
- [x] Open Train Runner, confirm the local asset mapping, controls, lifecycle pause, replay state, and return navigation.
- [x] Open Puzzle Jalur, confirm the local asset mapping and return navigation.
- [x] Confirm both screens are labelled as recorded previews, not interactive games.
- [x] Confirm shared completion state survives both preview routes.
- [x] Confirm shell destinations and all supplied back/close actions avoid dead ends.

## Pages 1–5 reference review

The implemented screens were reviewed against the five individual PNG references, with responsive tests covering 360 × 800 and 430 × 932 logical viewports.

| Page | Result | Accepted deviations |
| --- | --- | --- |
| 1 — Home | Section order, header/Pay overlap, journey emphasis, service grid, cards, and bottom navigation retain the reference hierarchy. | Landmark, train, and badge artwork use native Flutter approximations; Material icons replace bespoke source icons. |
| 2 — Journey Assistant | Header, conversation rhythm, recommendation cards, prompt chips, and fixed composer are consistent with the reference. | Exact bubble wrapping varies slightly with platform font metrics; Nunito is the bundled approximation. |
| 3 — Live Journey | Map-first hierarchy, metrics, progress card, timeline, guide treatment, and arrival action remain coherent and overflow-free. | Map geography and conductor artwork are code-drawn approximations; the explicit simulation control is a demo addition. |
| 4 — Jelajah Nusantara | Segmented control, progress hero, discovery rail, milestone panel, and Stage banner follow the reference structure in both state variants. | Regional artwork and badges are code-drawn; non-Distance tab selected states and the Stage choice sheet have no supplied reference. |
| 5 — Achievement Unlocked | Immersive purple/gold treatment, medallion hierarchy, progress/reward cards, actions, and close path align with the reference intent. | Metallic texture, atmospheric lighting, and illustrated train are approximated; reward details use a local bottom sheet because no destination reference exists. |

No RenderFlex overflow or uncaught Flutter exception was observed in the automated reference-viewport coverage.

## Pages 6–7 media validation

- Both original MP4 mappings remain exact local copies:
  - Train Runner: 3,448,782 bytes.
  - Puzzle Jalur: 3,103,671 bytes.
- A Chrome media probe loaded the freshly served Web assets, decoded both clips at 720 × 1280, reported 10.0-second duration, and observed each advancing to 0.2 seconds while playing.
- Widget coverage verifies `video_player` asset selection, loading, play, replay, completion, lifecycle pause, disposal/back behavior, and the persistent non-interactive disclaimer.
- The media probe validates Web decoding independently of the fake platform used by widget tests; it does not turn either preview into a playable game.

## Validation record

- `dart format test/demo_flow_test.dart` — clean.
- `flutter analyze --no-pub` — no issues.
- `flutter test --no-pub --reporter expanded` — 18 tests passed.
- `flutter build web --debug --no-pub` — succeeded; Wasm dry run also succeeded.
- Built asset verification — both MP4 files are present under `build/web/assets/assets/video/` with their source byte sizes.

The new `test/demo_flow_test.dart` covers Home → Live Journey → Simulate Arrival → Achievement → Jelajah → Train Runner → Jelajah → Puzzle Jalur → Jelajah through visible controls and shared local state.

## Known limitations

- This remains a frontend-only, deterministic pitching prototype. There is no backend, live railway data, authentication, persistence across app restarts, or remote assistant service.
- Pages 6–7 are recorded local video previews with playback controls, not interactive games.
- Several illustrations and brand-specific icons are native Flutter approximations because the supplied references are flattened raster composites.
- Exact typeface identification, source artwork, metallic textures, and some platform-dependent font wrapping cannot be reproduced from the provided assets alone.
- The inferred Stage selector and local reward-detail sheet have no supplied reference screen.
- Web is the verified demo target. Android build validation remains blocked by the machine's active Java 25 runtime; the generated Gradle 8.14 setup supports Java 17–24, so a compatible JDK must be selected before producing an Android build.
