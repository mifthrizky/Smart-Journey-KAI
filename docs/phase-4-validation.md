# Phase 4 — Screens 4–5 Validation

## Scope

Implemented and validated only:

1. Jelajah Nusantara
2. Achievement Unlocked

The Stage selector is available during the active journey and remains available after arrival. Later game phases replaced the original standalone placeholders without changing this access rule.

## Page 4 — Jelajah Nusantara

### Implemented

- Reused approved polished landmark header artwork with a Jelajah-specific responsive crop, readability overlay, compass identity, subtitle, and active navigation state.
- Four-part Distance, Cities, Events, and Hidden selector backed by shared local state.
- Reference-aligned distance hero with medallion progress, current/target distance, reward, and journey contribution.
- Horizontal Explore More rail with dedicated West Java Explorer, Mudik Journey, and Hidden vignettes.
- Cohesive concept-B dimensional badge family across the hero, milestone list, and detail sheets, including native desaturation and lock overlays.
- Pre-arrival `427 / 500 KM` state and post-arrival `942 / 1000 KM` state.
- Yogyakarta Stage game selector is available during the active journey and remains replayable after arrival.
- Premium detail sheets for exploration cards, milestones, Stage state, and header information.
- Full Cities, Events, and Hidden tab content with deterministic local mock state.
- Finite entrance, progress, tab-switch, and badge motion with reduced-motion support.

### Validation

- Compact 360 × 800 widget coverage verifies category selection and active-journey Stage access.
- Larger 430 × 932 coverage verifies the post-arrival distance and unlocked preview choices.
- The complete vertical hierarchy scrolls without RenderFlex overflow at both reference viewport classes.

### Reference comparison and deviations

- Section order, dominant proportions, dark progress hero, horizontal discovery rail, milestone grouping, and Stage banner match the supplied reference hierarchy.
- Badge and regional artwork use approved generated concept-B assets; labels, status, progress, controls, and lock treatment remain native Flutter.
- The post-arrival hero advances to Island Voyager so the hub reflects shared state; the supplied page 4 image depicts only the pre-arrival state.
- Non-Distance tabs extend the page 4 design system with deterministic mock content because no selected-state references were supplied.
- The Stage uses a custom game-selection sheet because the references do not provide a selector screen.

## Page 5 — Achievement Unlocked

### Implemented

- Full-screen purple celebration scene without the shared bottom navigation.
- Journey Completed label, route metadata, achievement heading, and approved dimensional Yogyakarta Explorer medallion artwork with native ribbon copy.
- `+515 KM` contribution card and `942 / 1,000 KM` Island Voyager progress card.
- Free Meal Voucher unlocked card.
- Working close action returning to the updated Jelajah hub.
- Local reward details and deterministic share acknowledgement.
- Staged cinematic entrance with deterministic particles, medallion reveal, KM count-up, milestone fill, reduced-motion support, and short-device scrolling.

### Validation

- Compact 360 × 800 coverage verifies achievement content, scrolling, and reward details.
- Larger 430 × 932 coverage verifies close navigation and persistence of the `942 KM` state.
- The existing Live Journey test now verifies that Simulate Arrival opens the implemented achievement screen.
- The shared-state test continues to verify that the 515 KM contribution is applied exactly once.

### Reference comparison and deviations

- The immersive color treatment, centered hierarchy, card order, gold accent system, reward CTA, share action, and closing tagline follow the supplied reference.
- The medallion and background scene use approved candidate B generated artwork based on the flattened reference; all copy and interactive UI remain native Flutter.
- The generated details are close stylistic interpretations, not original production layers or official brand assets.
- Share remains a local acknowledgement because platform sharing was not approved for this frontend-only prototype.
- Reward details use a small bottom sheet because no separate My Rewards reference was supplied.

## Validation commands

- `dart format lib test`
- `flutter analyze --no-pub`
- `flutter test --no-pub --reporter expanded`
- `flutter build web --debug --no-pub`

Final results are recorded in the Phase 4 handoff.
