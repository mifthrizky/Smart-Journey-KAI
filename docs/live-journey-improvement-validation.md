# Live Journey and Achievement Fidelity Pass

## Implemented

- Replaced the coarse header, Java landmass, conductor avatar, achievement skyline, and painted medallion with the approved candidate B raster artwork.
- Matched the Jelajah shell with a clipped 30 px lower header radius and removed the former negative body overlap so the silhouette stays visible.
- Kept route segments, station labels, train marker, progress, achievement ribbon copy, cards, and controls native Flutter.
- Added a finite shimmer/pulse pass to the active route and train marker.
- Rebuilt Station Guide as a responsive premium bottom sheet with staggered content, station context, facilities, transfer guidance, local-data disclosure, and a shared reminder toggle.
- Changed the completed journey CTA to `Replay Achievement`; replay opens a fresh animation without applying the `+515 KM` reward again.
- Expanded achievement motion into staged medallion, particle, count-up, progress-fill, card, and CTA reveals with reduced-motion support.

## Reference comparison

- The page 3 hierarchy, route card, dark next-stop card, timeline, unlock teaser, and assistant actions remain aligned with the supplied reference.
- Generated artwork now provides the soft atmospheric depth absent from the previous geometric painters.
- The map is intentionally hybrid: its decorative base is raster, while the route and data remain native and testable.
- Achievement composition follows the page 5 background atmosphere, gold medallion hierarchy, contribution card, milestone, reward, and CTA order.

## Remaining deviations

- Generated landmarks and conductor details are stylistic approximations rather than official production brand assets.
- Station Guide has no dedicated supplied reference, so it extends the established page 3 visual system rather than claiming pixel parity.
- Journey values remain deterministic local mock data and are explicitly identified as non-live.

## Validation

- Viewports: 360 × 800, 390 × 844, and 430 × 932.
- Interactions: guide open/close, reminder synchronization, first arrival, reward persistence, replay, reward details, share acknowledgement, and close navigation.
- `flutter analyze --no-pub`: passed with no issues.
- `flutter test --no-pub --reporter expanded`: passed; the full suite plus the dedicated 390 × 844 fidelity coverage is green.
- `flutter build web --debug --no-pub --no-wasm-dry-run`: passed and produced `build/web`.
