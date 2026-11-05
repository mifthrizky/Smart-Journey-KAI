# Jelajah Nusantara — Page Map

## Screen inventory

| # | Reference | Screen | Initial scope | Provisional route | Navigation role |
|---:|---|---|---|---|---|
| 1 | `1_Home.png` | Home | Full Flutter UI | `/home` | Root dashboard; Home tab |
| 2 | `2_AI.png` | Journey Assistant | Full Flutter UI | `/assistant?source=...` | Pushed contextually; active bottom tab follows Home, Tiket, Live Journey, or Jelajah |
| 3 | `3_Live Journey.png` | Live Journey | Full Flutter UI | `/journey/live` | Pushed from Home; Train tab active |
| 4 | `4_Jelajah Nusantara.png` | Jelajah Nusantara | Full Flutter UI | `/jelajah?section=today` | Root engagement/loyalty hub; Hari Ini, Eksplorasi, Koleksi |
| 5 | `5_Achievement Screen.png` | Achievement Unlocked | Full Flutter UI | `/journey/achievement` | Full-screen completion/celebration route |
| 6 | `6_Train Runner Game.png` | Rail Adventure | Playable Flame journey game | `/games/train-runner` | Available during an active or completed journey |
| 7 | `7_Puzzle Jalur.png` | Rail Rush | Playable Flutter rotating-track puzzle | `/games/puzzle-jalur` | Available during an active or completed journey |

These routes are implemented. Unknown locations render a branded recovery page rather than a blank screen.

## Primary demo flow

```text
Home
 ├─ Journey Assistant shortcut ──> Journey Assistant ──back──> Home
 ├─ Open Live Journey ───────────> Live Journey
 │                                  ├─ Station Guide / reminder / RailFood offer (local UI)
 │                                  └─ Simulate Arrival
 │                                      └─> Achievement Unlocked
 │                                           ├─ Close ──> Jelajah hub
 │                                           └─ View My Rewards ──> Rewards Wallet
 └─ Exploration card/banner/tab ─> Jelajah hub
                                    └─ Game Perjalanan (inline)
                                        ├─ Rail Adventure
                                        └─ Rail Rush
```

The references do not include a game-choice UI. The implementation therefore uses an inline `Game Perjalanan` hub that exposes both games, their current progress, and the next objective without an extra selector sheet.

## Bottom navigation contract

The persistent destinations are Home, Train, Tiket, Jelajah, and Account.

- Home routes to page 1.
- Jelajah routes to page 4.
- Train is active on Live Journey. Journey Assistant follows its `source` query so the originating bottom destination remains highlighted.
- Tiket opens the Journey Wallet with a boarding pass, non-scannable e-ticket demo, contextual Smart Journey controls, tappable facility details, and an always-visible back action. Its 104 px header uses the same approved panorama, raw 44 px back action, title/subtitle alignment, and 30 px lower radius as Live Journey; only the contextual action on the right differs.
- Account opens a functional customer lifecycle center for profile metrics, ticket, Smart Journey preferences, wallet, collections, saved activities, referral demo, and data transparency.
- A contextual Loko launcher is available on Home, Tiket, Live Journey, and Jelajah; it is hidden on Assistant, Account, Achievement, games, and while the keyboard is open.
- Page 5 and both games do not show the common bottom navigation.

## Shared session state

| State | Initial value | Changed by | Consumers |
|---|---|---|---|
| Customer | Rina, Explorer Lv.3 | Static for demo | Home, assistant, Jelajah |
| Poin Rail | 1,250 | First Rail Rush Level 5 completion adds 50 once | Home, Rewards Wallet, Rail Rush |
| Journey | Jakarta/Gambir → Yogyakarta, Taksaka 84 | Static for demo | Home, assistant, live journey, achievement |
| Journey status | In progress / on schedule | Simulate Arrival | Live journey, Jelajah, achievement, game access |
| Distance | 427 KM | Arrival adds 515 KM → 942 KM | Home, live journey, Jelajah, achievement |
| Yogyakarta Explorer | Locked | Arrival | Achievement, Jelajah |
| Rewards Wallet | Free Meal, Priority Boarding, and Bandung Discovery locked | Arrival unlocks journey benefits; confirmation moves a reward to Used | Achievement, Rewards Wallet |
| Arrival reminder | Off | Notify action | Live journey |
| Smart Journey | Active; culinary and culture preferences | Tiket Saya preference setup | Tiket Saya, assistant, Station Guide |
| RailFood offer | Available | Add from Station Guide once | Live Journey, Station Guide |
| Bandung inspiration | Not saved | Save from a post-journey card | Home, Jelajah |
| Mudik Journey | Not started; 0/3 objectives | Start challenge; journey and game completion update progress | Jelajah Events, Rail Adventure, Rail Rush |
| Assistant conversation | Seeded messages | Local submit/typing/complete flow; reset and intro replay | Journey Assistant |
| Jelajah tab | Distance | Segment selection | Jelajah |
| Rail Adventure best | 0 score, 0 coins | Completed run | Game Perjalanan, Rail Adventure |
| Rail Adventure wallet | 0 coins; Pelopor owned | Coin collection and skin purchase | Rail Adventure garage |
| Rail Adventure missions | None completed | Jakarta, Cirebon, and Yogyakarta objectives grant one-time coin bonuses | Game Perjalanan, Rail Adventure |
| Train Runner completed | No | First completed run | Game Perjalanan |
| Rail Rush progress | Level 1; 0/15 stars; no checkpoints; tutorial unseen | First-run tutorial, then each completed level stores best stars/moves/score and unlocks the next; progress persists locally | Jelajah, Rail Rush dashboard |
| Rail Rush reward | 0 Poin Rail | First Rail Rush Level 5 completion adds 50 once | Home, Jelajah, Rewards Wallet, Rail Rush |
| Puzzle completed | No | First valid Level 5 arrival | Game Perjalanan, Rail Rush |
| Daily engagement | No check-in; active-journey mission set | Local-date check-in and actual feature actions | Jelajah Hari Ini, Account |
| Daily streak | 0 | Consecutive local-date check-ins | Paspor Harian, Account |
| Jelajah section | Hari Ini | Query route selection | Jelajah hub and deep links |

Product progress now persists locally under the existing `jelajahNusantara.v2` storage key with snapshot schema version 4. It covers journey lifecycle and preferences, KM and Poin Rail, wallet redemption, Rail Adventure progress and completed city missions, Rail Rush progress, partner offers, saved inspiration, Mudik Journey, Paspor Harian, daily missions, and the local engagement-event journal. Standalone Rail Rush writes `railRush.v2` and reads legacy `railRush.v1` as a migration fallback; legacy `bestTickets` is read as Rail Adventure best coins. Assistant typing/UI selection state remains intentionally ephemeral.

## Back-stack behavior

- Standard back from pages 2 and 3 returns to the prior page, normally Home.
- Page 5 close should replace/return to Jelajah so the unlocked state is immediately visible and duplicate celebration pages do not accumulate.
- Pages 6 and 7 always expose an in-app back control and also honor system back.
- Rail Adventure pauses its engine/audio on lifecycle changes and route exit. Rail Rush stops its train animation and pauses audio when the app loses visibility; route exit disposes both.

## Page-by-page implementation checklist

### Page 1 — Home

- [x] Reference inspected and hierarchy documented.
- [x] Primary navigation targets identified.
- [x] Native Flutter layout implemented.
- [x] Decorative assets reconstructed with native painting/widgets.
- [x] Interactions wired to shared state/routes.
- [x] Compared at compact and larger portrait viewports.

### Page 2 — Journey Assistant

- [x] Reference inspected and hierarchy documented.
- [x] Deterministic assistant behavior identified.
- [x] Native Flutter layout implemented.
- [x] Local conversation interactions implemented.
- [x] Text-entry and scroll behavior verified in widget tests.
- [x] Compared at compact and larger portrait viewports.

### Page 3 — Live Journey

- [x] Reference inspected and hierarchy documented.
- [x] Pre/post-arrival transition identified.
- [x] Native Flutter layout implemented.
- [x] Map/timeline/metrics reconstructed.
- [x] Guide, reminder, and arrival simulation implemented.
- [x] Compared at compact and larger portrait viewports.

### Page 4 — Jelajah Nusantara

- [x] Reference inspected and hierarchy documented.
- [x] Loyalty state and game-entry ambiguity documented.
- [x] Native Flutter layout implemented.
- [x] Tabs/cards/milestones implemented.
- [x] Pre/post-arrival variants wired.
- [x] Compared at target and alternate viewport.

### Page 5 — Achievement Unlocked

- [x] Reference inspected and hierarchy documented.
- [x] Reward and state transition identified.
- [x] Native Flutter layout implemented.
- [x] Celebration/reward interactions implemented.
- [x] Short-device scrolling verified.
- [x] Compared at target and alternate viewport.

### Page 6 — Rail Adventure

The preserved route opens a garage first. Pelopor is free; the other locomotive-head skins require both accumulated Jelajah KM and a coin purchase. Gameplay travels through Jakarta, Cirebon, and Yogyakarta scenes at score thresholds 0, 4,000, and 8,000. Down ducks on the ground and fast-drops in the air; Boost temporarily protects the character and breaks obstacles.

- [x] Static reference and video sampled.
- [x] Video mapping verified by name and content.
- [x] Playable Flame vertical slice implemented on the final route.
- [x] Jump, fast-fall, boost, deterministic spawning, collision, scoring, coins, pause, restart, lifecycle, wallet, purchases, and shared best-run state verified.
- [x] Generated panorama and extracted/local audio cues bundled for offline use.

### Page 7 — Rail Rush

- [x] Static reference, text brief, and video sampled.
- [x] Video mapping verified by name and content.
- [x] Five-level rotating-track Rush campaign and welcome dashboard implemented on the final route.
- [x] Bitmask rotation, reciprocal BFS validation, timer, combo, limited hints, Daily Rail, local persistence, stars, badge, train animation, replay, and idempotent +50 final reward verified.
- [x] Generated station panorama and local audio cues bundled for offline use.
