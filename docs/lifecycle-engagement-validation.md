# Customer lifecycle engagement validation

## Scope

This milestone closes the BMC lifecycle from assistance through repeat-journey engagement without adding a backend or operational KAI integrations.

### Loko Companion

- A shared launcher appears on Home, Tiket, Live Journey, and Jelajah.
- Entry copy and Assistant suggestions reflect the source context.
- The launcher is absent from Assistant, Account, Achievement, games, and keyboard-obscured layouts.
- The user-selected close-up waving candidate A is used consistently by the floating companion and Assistant avatar; the earlier full-body artwork is retained as a non-destructive legacy asset.

### Tiket Saya

- The compact 104 px purple header keeps its 30 px lower radius.
- A 44 px back action pops an existing stack or falls back to Home for a direct tab entry.
- Journey Wallet, e-ticket, facilities, preference state, and persistence remain unchanged.

### Jelajah hub

- `/jelajah?section=today` is the default bottom-navigation destination.
- Hari Ini contains Paspor Harian, seven stamps, local-date check-in, streak, and three lifecycle-aware missions.
- Check-in rewards are `+10 Poin Rail` on cycle day 3 and `+25 Poin Rail` on cycle day 7, credited once by date-based transaction ID.
- Eksplorasi preserves the previous Distance/Cities/Events/Hidden implementation and game selector.
- Koleksi summarizes Poin Rail, KM Jelajah, dimensional badges, rewards, and Rail Rush stamps.

### Account

- The placeholder was replaced with an active customer lifecycle center.
- Account exposes profile metrics, current ticket, the shared Smart Journey preference sheet, wallet and collection routes, saved activities, referral copy feedback, and data-demo disclosure.
- Referral is explicitly demonstrative and never credits points automatically.

### State and evidence

- `DailyEngagementProgress` stores the last check-in date, total streak, daily mission assignment, and completed mission IDs.
- Snapshot schema version 3 is written under the existing `jelajahNusantara.v2` key; older version-2 snapshots receive safe defaults.
- Reset clears daily and referral evidence together with the existing demo state.
- Local event evidence covers contextual Loko openings, ticket view, check-in, mission completion, Account view, and referral copy.

## Validation

- Responsive widget coverage: 360×800, 390×844, 393×852, and 430×932.
- Pure-rule coverage: first/same-day claim, streak continuation/reset, day-3/day-7 reward, lifecycle mission assignment, JSON fallback, and idempotent point credit.
- Flow coverage: Home → Hari Ini → check-in; Jelajah → Tiket mission; contextual Loko → Assistant; Achievement → Koleksi; Account → preferences/referral/ticket/wallet.
- Full Flutter suite: 109 tests passed on 2026-10-25.
- `flutter analyze --no-pub`: passed with no issues.
- `flutter build web --release --no-pub --no-wasm-dry-run`: passed and generated `build/web`.
- The existing optional CupertinoIcons font warning remains non-blocking; runtime UI uses Material icons.

## Known limitations

- Local device dates drive streaks; a production system should use trusted server time.
- Assistant answers, referral, points, schedules, and partner benefits remain deterministic demo data.
- The local event journal is pitch evidence, not production analytics.
