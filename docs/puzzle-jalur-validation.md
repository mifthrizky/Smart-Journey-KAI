# Rail Rush Validation

## Outcome

Page 7 now ports the approved standalone `Rail Rush.html` concept into Flutter. The compatible route remains `/games/puzzle-jalur`, opens on a five-checkpoint dashboard, and enters a 4×4 rotation puzzle with a 60-second Rush timer.

## Implemented interaction

- Five deterministic campaign routes run from the west edge of cell 0 to the east edge of cell 15: Jakarta, Cirebon, Tegal, Purwokerto, and Yogyakarta.
- Track tiles rotate clockwise in 90-degree steps. Reciprocal BFS validation rejects one-way connections and highlights the broken frontier.
- Route analysis now exposes reachable tiles, unmatched edges, and the final path. Open connectors are visible on every tile: cobalt when connected and red when broken.
- Initial boards use deterministic attempt seeds, contain at least three wrong solution tiles, and never begin solved. Daily Rail uses a UTC-date seed.
- Level 1 includes an interactive first-run tutorial. The timer stays stopped while the highlighted tile and connector rules are explained, then starts on the player's next independent input.
- Each level provides three non-destructive hints with direction and quarter-turn count, combo feedback, a countdown warning below ten seconds, retry, keyboard input, and lifecycle pause/resume.
- CTA copy reflects state: `PERIKSA JALUR`, `JALANKAN KERETA`, or `KERETA BERJALAN`.
- Performance combines move efficiency, remaining time, combo, and hint penalties into 1–3 stars and a 30/50/80 level score.
- Level 5 unlocks Rail Pathfinder and grants +50 Poin Rail exactly once.

## Dashboard and retention

- The dashboard shows a three-step `Cara bermain`, five checkpoints, 0/15 stars, best score, clean-win mission, Daily Rail, streak, effects state, and badge state.
- `shared_preferences` stores versioned `railRush.v2` progress locally and reads `railRush.v1` as a migration fallback. Missing, unavailable, or malformed storage falls back to safe defaults.
- Stored data includes completion, best stars/moves/scores, attempts, clean wins, badge, effects, Daily Rail result, streak, last-played level, and first-run tutorial status.

## Visual direction

- Gameplay follows the standalone HTML hierarchy: purple shell, light objective banner, timer, train-to-station strip, colorful rounded tiles, glass metrics, and blue run CTA.
- Five approved-A panorama strips give Jakarta, Cirebon, Tegal, Purwokerto, and Yogyakarta distinct visual identities. One transparent miniature locomotive is reused on the dashboard, journey strip, board route, and result flow.
- Tile colors remain recognizable but are less saturated. Ballast, sleepers—including curved sleepers—two rail edges, connector markers, labels, effects, result surfaces, and controls remain native Flutter.
- Results show a city stamp, stars, best moves, and next-level action without creating another currency.
- Reduced motion skips the long train traversal while preserving the final result.

## Automated coverage

- Domain: mask rotation, neighbor boundaries, all five reciprocal routes, 500 seeded boards, reachable/broken route analysis, hint limits, score tiers, daily seed, and schema-v1 migration defaults.
- Widget/state: three target viewports, tutorial timer gate, independent timer start, hint guidance, CTA states, solved Level 1, unlock progression, Daily Rail, best-result idempotency, Level 5 reward, and streak idempotency.
- Integration: the inline Jelajah game hub route and back-navigation contract remain unchanged.

## Known limitations

- Progress is device-local and is not synchronized with an account or backend.
- City imagery is a stylized interpretation for the pitching prototype and does not claim geographically exact railway sightlines.
