# Rail Rush Validation

## Outcome

Page 7 now ports the approved standalone `Rail Rush.html` concept into Flutter. The compatible route remains `/games/puzzle-jalur`, opens on a five-checkpoint dashboard, and enters a 4×4 rotation puzzle with a 60-second Rush timer.

## Implemented interaction

- Five deterministic campaign routes run from the west edge of cell 0 to the east edge of cell 15: Jakarta, Cirebon, Tegal, Purwokerto, and Yogyakarta.
- Track tiles rotate clockwise in 90-degree steps. Reciprocal BFS validation rejects one-way connections and highlights the broken frontier.
- Initial boards use deterministic attempt seeds, contain at least three wrong solution tiles, and never begin solved. Daily Rail uses a UTC-date seed.
- Each level provides three non-destructive hints, combo feedback, a countdown warning below ten seconds, retry, keyboard input, and lifecycle pause/resume.
- Performance combines move efficiency, remaining time, combo, and hint penalties into 1–3 stars and a 30/50/80 level score.
- Level 5 unlocks Rail Pathfinder and grants the existing +50 Poin Jelajah exactly once.

## Dashboard and retention

- The dashboard shows five checkpoints, 0/15 stars, best score, clean-win mission, Daily Rail, streak, effects state, and badge state.
- `shared_preferences` stores versioned `railRush.v1` progress locally. Missing, unavailable, or malformed storage falls back to safe defaults.
- Stored data includes completion, best stars/moves/scores, attempts, clean wins, badge, effects, Daily Rail result, streak, and last-played level.

## Visual direction

- Gameplay follows the standalone HTML hierarchy: purple shell, light objective banner, timer, train-to-station strip, colorful rounded tiles, glass metrics, and blue run CTA.
- Track geometry, labels, effects, marker train, result surfaces, and controls remain native Flutter. The existing station panorama and local audio cues are reused.
- Reduced motion skips the long train traversal while preserving the final result.

## Automated coverage

- Domain: mask rotation, neighbor boundaries, all five reciprocal routes, 500 seeded boards, broken frontier, hint limits, score tiers, and daily seed.
- Widget/state: three target viewports, timer start, hint limits, solved Level 1, unlock progression, Daily Rail, best-result idempotency, Level 5 reward, and streak idempotency.
- Integration: Jelajah Stage route and back-navigation contract remain unchanged.

## Known limitations

- Progress is device-local and is not synchronized with an account or backend.
- The scene train and board train remain compact native illustrations rather than a final approved raster locomotive.
