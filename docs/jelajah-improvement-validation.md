# Jelajah Nusantara Fidelity Pass

## Implemented

- Replaced the geometric header and Stage painters with approved Home artwork, responsive crops, and native readability overlays.
- Added the selected concept-B badge family for First Tracks, Java Pathfinder, Island Voyager, and Nusantara Master.
- Added consistent West Java Explorer, Mudik Journey, and Hidden vignettes.
- Unified the badge used in the hero, milestone row, and milestone detail sheet. Locked badges use a native grayscale/opacity treatment and lock overlay.
- Added complete Cities, Events, and Hidden tab states with an animated finite transition.
- Rebuilt Explore, milestone, about, and playable Stage interactions with a shared premium bottom-sheet shell.
- Added game cards with existing Train Runner and Puzzle Jalur artwork and current session progress.
- Kept routes, Riverpod state, reward idempotency, and game progress unchanged.

## Reference comparison

- The page hierarchy, purple scenic header, pill selector, dark distance hero, horizontal Explore rail, grouped milestones, and Yogyakarta Stage follow `4_Jelajah Nusantara.png`.
- The pre-journey hero uses Java Pathfinder at `427 / 500 KM`; the post-journey hero advances to Island Voyager at `942 / 1000 KM`.
- Artwork supplies dimensional depth while text, progress, status chips, CTA controls, and accessibility semantics remain native Flutter.

## Motion and responsiveness

- Entrance, hero progress, badge reveal, and tab transitions are finite and settle normally in tests.
- Reduced motion uses zero-duration transitions and immediately displays final progress.
- Layout is covered at 360 × 800, 390 × 844, and 430 × 932. The Stage copy scales to one line at compact width to avoid overflow.

## Remaining deviations

- Generated badges and vignettes are stylistic interpretations of flattened reference art, not official production layers.
- Cities, Events, Hidden, and the game selector have no dedicated reference screens, so they extend the shared visual system rather than claim pixel parity.
- Event countdowns, discoveries, clues, and all progress remain deterministic local demo data.

## Asset generation

- Tool: built-in image generation.
- Selected style: concept B, polished 2D/2.5D enamel medallions with restrained gold, violet, blue, and green materials.
- Constraint: no embedded labels, UI, logos, or watermark; all product copy remains native Flutter.

## Validation

- Dedicated widget coverage checks concept-B asset mapping, all tabs, premium Explore sheet, active-journey game choices/navigation, and pre/post journey hero state.
- `flutter analyze --no-pub`: passed with no issues.
- `flutter test --no-pub --reporter expanded`: passed, 43 tests.
- `flutter build web --debug --no-pub --no-wasm-dry-run`: passed and produced `build/web`.
