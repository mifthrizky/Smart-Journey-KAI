# Phase 3 — Screens 1–3 Validation

## Scope

Implemented and validated only:

1. Home
2. Journey Assistant
3. Live Journey

Pages 4–7 remain their Phase 2 placeholders. The arrival action may navigate to the existing page 5 placeholder, but page 5 was not designed or implemented in this phase.

## Page 1 — Home

### Implemented

- Layered purple greeting header with selected polished raster landmark scenery and working native utility controls.
- Overlapping Pay card with balance, Scan, Top Up, History, rail points, and Explorer level.
- Five service shortcuts with service-specific palette colors.
- Jakarta → Yogyakarta journey card and On Schedule state.
- Exploration progress derived from shared state.
- Utility shortcuts and a selected polished raster Jelajah train banner with native copy and interaction.
- Navigation to Live Journey, Journey Assistant, and the existing Jelajah placeholder.
- Deterministic feedback for intentionally out-of-scope controls.

### Validation

- Compact 360 × 800 widget test renders the full scroll hierarchy without overflow.
- The Home fidelity pass also verifies the 390 × 844 reference viewport and selected asset bundling.
- Open Live Journey action is exercised by test.
- Larger 430 × 932 integration test scrolls through the promotional banner without overflow.
- `flutter analyze` reports no diagnostics after implementation.

### Deviations

- Header landmarks and the promotional train use project-owned generated raster artwork selected from two reviewed candidates per asset. Native overlays preserve responsive text contrast.
- Material train/service icons approximate the bespoke reference icon set.
- Nunito remains the bundled offline typeface approximation.
- The screenshot’s exact shadow blur and gradient stop positions cannot be recovered from the flattened reference.

## Page 2 — Journey Assistant

### Implemented

- Compact solid KAI-blue header with native rail-line texture, online status, back, and overflow actions.
- Approved transparent Loko artwork with the orange-blue chest emblem, shown in a rounded-square assistant avatar.
- Reference conversation hierarchy with clean white assistant bubbles and solid-blue customer bubbles.
- Three train recommendations with the reference schedules, prices, route, and Taksaka bonus.
- Selectable recommendation rows with visible selection feedback.
- Replayable staged intro, typing indicator, suggestion chips, auto-scroll, and deterministic delayed local replies.
- Schedule, Railfood, and station responses use stable product guidance and direct users to Access by KAI for current operational data.
- Recommendation data is explicitly labeled as demo data and the CTA opens an informational sheet instead of implying a live booking result.
- Simulated microphone feedback and more-schedules response.
- Fixed composer that locks while Loko is replying, plus reset/replay/data actions in the overflow menu.

### Validation

- Compact 360 × 800 widget test validates the intro, typing state, response completion, and replay without duplicate messages.
- Tests reject the previous fabricated 14-minute/Platform 1 response and verify Access by KAI guidance instead.
- Pending replies are deterministically completed when the route is removed.
- Reduced-motion layouts at 390 × 844 and 430 × 932 render their final state without overflow and expose the data-information sheet.

### Deviations

- Loko is a generated prototype adaptation of the user-supplied visual reference, not a claim of an official KAI mascot asset.
- The exact chat bubble tail shapes are approximated with asymmetric rounded corners.
- Real microphone recording is intentionally excluded; the control explicitly behaves as a demo affordance.
- Schedules, fares, platforms, menu availability, and seat inventory remain local examples; current data must be checked in Access by KAI.
- Physical-device keyboard behavior still requires a manual device pass, although the layout uses resize-safe flex and text-entry widget tests pass.

## Page 3 — Live Journey

### Implemented

- Reference header, schedule status, update label, journey metrics, progress, and station timeline.
- Native stylized Java route map with traveled and remaining segments.
- Purwokerto next-stop card and Platform 1 information.
- Yogyakarta achievement teaser driven by pre/post-arrival state.
- Station guide bottom sheet with explicit mock-data disclosure.
- Persistent arrival-reminder toggle.
- Explicit pitch-demo arrival control wired to the idempotent shared state transition.

### Validation

- Compact 360 × 800 test verifies layout, reminder state, arrival interaction, 942 KM result, achievement unlock, and navigation to the existing achievement placeholder.
- Larger 430 × 932 integration test scrolls to the arrival control without overflow.
- Arrival remains idempotent through the existing shared-state unit test.

### Deviations

- The Java map and landscape are native vector-like paintings rather than exact extracted artwork.
- The conductor character is a native icon composition rather than the illustrated reference asset.
- An explicit “Simulate arrival in Yogyakarta” control is added below the reference content so the pitch flow is deterministic; it is labeled as simulated data.
- On viewports below 390 logical pixels, “Updated just now” contracts to “Just now” to preserve the status row.
- Speed, schedule, platform, and location are visibly presented as mock data and never imply a live operational feed.

## Commands

- `dart format lib test`
- `flutter analyze --no-pub`
- `flutter test --no-pub`

Final command results are recorded in the Phase 3 handoff after the full suite runs.
