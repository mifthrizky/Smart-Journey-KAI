# Rail Adventure — v3 Validation

## Outcome

Rail Adventure is a playable Flame vertical slice with a garage-first flow, five session-persistent skins, a local coin wallet, contextual Down control, stable audio session, forgiving collision, three score-driven travel scenes, and three persistent city missions. The compatible route remains `/games/train-runner`; Rail Rush and unrelated screens were not changed during this code milestone.

## v3 acceptance notes

- A new run and restart begin at score/coins `0`.
- Opening sequence teaches jump, coins, duck, then boost.
- Ground Down ducks; airborne Down fast-drops. Overhead obstacles validate ducking.
- Boost uses a circular control, eased entry/exit, subtle trails, and one-time obstacle break rewards.
- Route entry opens the garage; Pelopor is free while the other skins require a Jelajah KM threshold and coin payment.
- Score thresholds select Jakarta (0), Cirebon (4,000), and Yogyakarta (8,000+) with a true 1.4-second eased crossfade and short city label.
- Lobby and HUD expose a native `Jakarta → Cirebon → Yogyakarta` route bar plus one active mission objective.
- Jakarta Explorer, Cirebon Navigator, and Yogyakarta Express award `+5`, `+10`, and `+15` game coins exactly once. Successful overhead ducks and Boost destruction are counted per run.
- The start action is enabled only when the previewed skin is both owned and equipped; previewing a locked or unequipped skin cannot silently start with another character.
- Ground and overhead barriers share the same blue-metal and orange-white material language. The overhead version now uses a dedicated transparent gantry sprite, so it no longer embeds a complete ground barrier inside a second frame.
- Best score, best coin run, wallet balance, owned skins, selected skin, and completed mission IDs persist locally. Legacy `bestTickets` snapshots remain readable as best coins.

## Gameplay model

- Every new run and restart starts at `0` score and `0` coins.
- Score is `floor(distance) + coins × 100 + boosted obstacles × 50`.
- Normal speed starts at `180`, grows gradually to `230`, and boost multiplies the current speed by `1.55` for 2.5 seconds with a 6-second cooldown.
- The compact train uses a `56 × 30` hitbox inside its approximately `84 × 46` visual. Obstacles use a `30 × 34` hitbox inside their `46 × 42` visual.
- Jump uses velocity `590`, gravity `1500`, 100 ms takeoff grace, and a 120 ms landing input buffer.
- Obstacles become resolved after collision, passing, or boosted destruction, so the same obstacle cannot score or collide twice.
- The opening sequence is distance-driven and repeatable: safe intro, short barrier, coin arc, duck signal, boost barrier, then seeded patterns with minimum spacing.
- Pause, lifecycle pause, restart, exit, touch input, Web keyboard input, mute, best result, and session persistence remain supported.

## Visual direction

The selected candidate B is split into four production assets under `assets/images/games/train_runner/v2/`: a calm far panorama, transparent low midground, transparent train, and transparent railway barrier. Track, coins, HUD, collision, and effects remain code-native.

The scene uses readable far panorama, transparent midground, and quiet rail foreground layers. Gold is reserved for coins; electric blue is reserved for boost and active feedback.

Boost feedback uses a small forward shift, four tapered trails, a thin rim, faster sleepers, and restrained blue track streaks. It does not use camera shake, full-screen flashes, or large explosions. Coin sparkle and landing dust are intentionally brief.

## Asset prompts

- Far panorama: calm polished 2D Yogyakarta blue hour, approximately 3:1, sparse moon and stars, layered cool-blue mountains, low dark city silhouette, and one Tugu at center-right; no gameplay objects, UI, text, logo, or watermark.
- Midground: sparse low dark-blue trees and rooftops in the same art direction, transparent upper canvas, no landmarks or gameplay objects.
- Train: compact right-facing white modern commuter train, blue windows, restrained orange and blue stripes, transparent background, no text or operator logo.
- Barrier: compact orange-white railway barrier with blue legs, transparent background, clean silhouette and no text.

The v4 foreground pass uses user-selected concept A. Its bright polished 2D material family was separated into a scrolling ballast texture, ground barrier, and matching overhead barrier under `assets/images/games/train_runner/v4/`; sleepers and steel rails remain native so foreground speed stays deterministic.

## Automated validation

- World tests cover zero-state restart, early jump, takeoff grace, late collision, landing input buffer, fast fall, score composition, boost duration/cooldown, obstacle destruction, scripted spawn order, and pause.
- Widget tests cover 360 × 800, 390 × 844, and 430 × 932, touch/keyboard input, pause/mute/lifecycle, collision, persisted best result, restart, store flow, and zero score/coin state.
- `flutter analyze --no-pub`: no issues.
- `flutter test --no-pub --reporter expanded`: 48 tests passed.
- `flutter build web --debug --no-pub --no-wasm-dry-run`: successful.
- The final Web asset manifest contains all four `train_runner/v2` production images.

## Known deviations

- The generated scenery and sprites follow the reference mood rather than reproducing the supplied video frame pixel-for-pixel.
- Best score, coin wallet, purchases, and equipped skin persist only for the current app session, as required by the frontend-only prototype.
- Background music uses the user-supplied `green_hills_arrival_web.mp3`. Its project copy starts directly at a valid MPEG audio frame because the supplied file contained a malformed leading C2PA/ID3 block rejected by Chrome. The runtime filename differs from the failed asset URL so a hot restart cannot reuse the invalid browser cache. The source in Downloads was not modified. The previous extracted ambience remains available as a rollback asset but is no longer loaded at runtime. Synthesized action cues remain separate, and final perceived-volume tuning still needs a physical-device listening pass.
