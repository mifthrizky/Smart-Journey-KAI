# BMC Smart Journey maturity pass

## Milestone 1 — Ticket-aware Smart Journey

Implemented:

- Replaced the My Tickets placeholder with an active Taksaka 84 ticket, route, schedule, booking details, facilities, and Live Journey CTA.
- Refined `Tiket Saya` into a Journey Wallet: its compact header now shares the approved purple landmark panorama, raw 44 px back action, aligned title/subtitle, and 30 px lower radius with Live Journey. The complete boarding pass remains separated below it with native perforation and tabular journey data.
- Added a clearly invalid e-ticket demo, contextual Smart Journey benefits, tappable facility details, and a RailFood handoff to Live Journey without introducing operational claims or new state.
- Added a replayable Smart Journey setup for culinary, culture/destination, calm-travel, and arrival-reminder preferences.
- Kept the default demo in an active journey state to preserve the Home reference flow.
- Connected preferences to Journey Assistant context, deterministic replies, and the Station Guide.
- Kept reminder state synchronized between Tiket Saya and Live Journey.
- Replay changes preferences only; it does not reset or duplicate KM, achievements, rewards, or game progress.

## Milestone 2 — Unified Loyalty and Rewards Wallet

Implemented:

- Added `/rewards` with `Tersedia`, `Terkunci`, and `Digunakan` tabs.
- Unified the visible loyalty balance as **Poin Rail** while preserving **Coin** for Rail Adventure purchases and stars/score for Rail Rush performance.
- Added an idempotent Poin Rail transaction ledger. Completing Rail Rush credits `+50` exactly once and updates the Home balance.
- Added reward lifecycle states: locked, available, and redeemed.
- Journey completion unlocks Free Meal Voucher and the 500 KM Priority Boarding benefit exactly once.
- Connected both Achievement reward entry points to Rewards Wallet.
- Added a detail, demo disclaimer, confirmation, and redeemed-state flow without contacting a merchant or payment service.
- Preserved `jelajahGamePoints` as a compatibility field so existing Jelajah and game integrations remain stable while their visible wording now uses Poin Rail.

Validation targets:

- Wallet: 360×800, 390×844, 393×852, and 430×932.
- State: point credit, reward unlock/redemption, duplicate guards, and separation from Rail Adventure coins.
- Navigation: Achievement to wallet and safe wallet back behavior.
- Regression: full widget suite, analyzer, and Web release build.

## Milestone 3 — Partner Value and Re-engagement

Implemented:

- Added a RailFood recommendation to Station Guide with menu, illustrative price, estimated delivery context, and an idempotent `Tambahkan ke perjalanan` action.
- Clearly marked the RailFood flow as a local partner-offer simulation without ordering, merchant integration, or payment.
- Added post-journey story cards to Home and Jelajah, linking the newest achievement, available wallet benefit, and the next-trip recommendation.
- Added a saveable Bandung inspiration. Repeated taps do not create duplicate saved ideas.
- Converted Mudik Journey from a static event card into a local challenge with three objectives: complete a journey, play Rail Adventure, and complete Rail Rush.
- Challenge progress derives from actual shared demo state and updates across features after activation.
- Kept all countdown, pricing, recommendation, and fulfillment copy explicitly demonstrative rather than live operational data.

Validation targets:

- RailFood offer add state, duplicate guard, and Station Guide responsive scrolling.
- Home and Jelajah post-journey cards at all target viewports.
- Bandung save action and Mudik Journey progress from 0/3 through 3/3.
- Regression: full widget suite, analyzer, and Web release build.

## Milestone 4 — Persistence and Pitch Evidence

Implemented:

- Added the versioned `jelajahNusantara.v2` product snapshot using the existing `SharedPreferencesAsync` dependency.
- Persisted journey lifecycle, Smart Journey preferences, reminder, KM, wallet balance/status/ledger, Rail Adventure progress, Rail Rush progress, partner offer state, saved inspiration, and Mudik Journey state.
- Preserved `railRush.v1` as a migration fallback when no complete product snapshot exists.
- Added guarded parsing, bounded numeric values, defaults for partial data, and safe fallback when storage is missing or corrupt.
- Extended `resetDemo()` to clear both the product snapshot and legacy Rail Rush progress.
- Added a local, non-consumer event journal with local timestamps for Smart Journey activation, assistant recommendation view, Station Guide open, partner-offer add, achievement unlock, reward view/redemption, and next-journey save.
- Event names are recorded once per funnel milestone to keep pitching evidence deterministic.
- Assistant typing state and temporary UI selections remain intentionally ephemeral.

Validation targets:

- JSON round-trip and cold start for active/completed journeys.
- Legacy Rail Rush migration, corrupt/partial data fallback, reset, reward and point idempotency.
- Funnel event capture through the real feature interactions.
- Regression: full widget suite, analyzer, and Web release build.

Validation targets:

- Tiket Saya: 360×800, 390×844, 393×852, and 430×932, including a compact 104 px header, a clear 12 px separation before the border-only ticket, intact ticket radius/shadow bounds, active/completed states, e-ticket, all facility sheets, RailFood navigation, and reduced motion.
- State: active/completed lifecycle compatibility, replay idempotency, and reminder synchronization.
- Regression: Journey Assistant, Live Journey, shared state, full widget suite, analyzer, and Web build.

Validation result (2026-10-21):

- `flutter analyze --no-pub`: passed with no issues.
- `flutter test --no-pub`: all 76 tests passed.
- `flutter build web --release --no-pub --no-wasm-dry-run`: passed.
- Remaining build note: Flutter reports the existing optional CupertinoIcons font warning; the application compiles and uses Material icons normally.

Milestone 2 validation result (2026-10-21):

- Targeted wallet, Achievement, and state tests: all 18 passed.
- `flutter analyze --no-pub`: passed with no issues.
- `flutter test --no-pub`: all 83 tests passed.
- `flutter build web --release --no-pub --no-wasm-dry-run`: passed.
- Remaining build note: Flutter still reports the existing optional CupertinoIcons font warning; the Web bundle is generated successfully with Material icons.

Milestone 3 validation result (2026-10-21):

- Targeted shared-state, Live Journey, Home, and Jelajah tests: all 24 passed.
- `flutter analyze --no-pub`: passed with no issues.
- `flutter test --no-pub`: all 87 tests passed.
- `flutter build web --release --no-pub --no-wasm-dry-run`: passed.
- Remaining build note: the existing optional CupertinoIcons warning remains; Material icons and the Web output are generated successfully.

Milestone 4 validation result (2026-10-21):

- Targeted persistence, state, Assistant, Live Journey, and Rewards tests: all 27 passed.
- `flutter analyze --no-pub`: passed with no issues.
- `flutter test --no-pub`: all 91 tests passed.
- `flutter build web --release --no-pub --no-wasm-dry-run`: passed.
- Remaining build note: the existing optional CupertinoIcons warning remains; Material icons and the Web output are generated successfully.

## Milestone 5 — Lifecycle engagement and retention

Implemented:

- Added a contextual Loko Companion across Home, Tiket, Live Journey, and Jelajah, with source-aware prompts and local funnel events.
- Promoted Jelajah into a three-part engagement hub: Hari Ini, Eksplorasi, and Koleksi.
- Added Paspor Harian with local-date check-in, seven-day cycles, streak continuity/reset, and idempotent day-3/day-7 Poin Rail rewards.
- Added lifecycle-aware daily missions that connect to actual product actions rather than isolated checklist toggles.
- Replaced the Account placeholder with a customer lifecycle center for journey continuity, preferences, loyalty, saved activity, referral simulation, and data transparency.
- Upgraded the snapshot payload to schema version 3 without changing the existing preference key, preserving version-2 and Rail Rush migration behavior.

This strengthens the BMC relationship loop into **Assist → Accompany → Recognize → Reward → Re-engage → Repeat Journey**, while keeping every operational claim explicitly demonstrative.

Milestone 5 validation result (2026-10-25):

- `flutter analyze --no-pub`: passed with no issues.
- `flutter test --no-pub`: all 109 tests passed.
- `flutter build web --release --no-pub --no-wasm-dry-run`: passed.
- Remaining build note: the existing optional CupertinoIcons warning remains; Material icons and the Web output are generated successfully.
