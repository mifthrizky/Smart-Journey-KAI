# Jelajah Nusantara — Page Map

## Screen inventory

| # | Reference | Screen | Initial scope | Provisional route | Navigation role |
|---:|---|---|---|---|---|
| 1 | `1_Home.png` | Home | Full Flutter UI | `/home` | Root dashboard; Home tab |
| 2 | `2_AI.png` | Journey Assistant | Full Flutter UI | `/assistant` | Pushed from Home; Train tab visually active |
| 3 | `3_Live Journey.png` | Live Journey | Full Flutter UI | `/journey/live` | Pushed from Home; Train tab active |
| 4 | `4_Jelajah Nusantara.png` | Jelajah Nusantara | Full Flutter UI | `/jelajah` | Root loyalty hub; Jelajah tab |
| 5 | `5_Achievement Screen.png` | Achievement Unlocked | Full Flutter UI | `/journey/achievement` | Full-screen completion/celebration route |
| 6 | `6_Train Runner Game.png` | Rail Adventure | Playable Flame journey game | `/games/train-runner` | Available during an active or completed journey |
| 7 | `7_Puzzle Jalur.png` | Rail Rush | Playable Flutter sliding-track puzzle | `/games/puzzle-jalur` | Available during an active or completed journey |

Route names are planning names, not implemented routes in Phase 1.

## Primary demo flow

```text
Home
 ├─ Journey Assistant shortcut ──> Journey Assistant ──back──> Home
 ├─ Open Live Journey ───────────> Live Journey
 │                                  ├─ Station Guide / reminder (local UI)
 │                                  └─ Simulate Arrival
 │                                      └─> Achievement Unlocked
 │                                           ├─ Close ──> Jelajah hub
 │                                           └─ View My Rewards ──> reward details
 └─ Exploration card/banner/tab ─> Jelajah hub
                                    └─ Yogyakarta Stage
                                        └─ active/completed journey: game choice*
                                            ├─ Rail Adventure
                                            └─ Rail Rush
```

`*` The references do not include a game-choice UI, so the implementation uses a minimal Stage bottom sheet.

## Bottom navigation contract

The pictured persistent destinations are Home, Train, My Tickets, Jelajah, and Account.

- Home routes to page 1.
- Jelajah routes to page 4.
- Train is active on pages 2 and 3; because no Train landing screen is supplied, tapping it should open a small deterministic journey choice or default to Live Journey.
- My Tickets and Account have no supplied screen references. In the prototype they should respond with an “outside this demo” surface rather than a dead control.
- Page 5 and both games do not show the common bottom navigation.

## Shared session state

| State | Initial value | Changed by | Consumers |
|---|---|---|---|
| Customer | Rina, Explorer Lv.3, 1,250 points | Static for demo | Home, assistant, Jelajah |
| Journey | Jakarta/Gambir → Yogyakarta, Taksaka 84 | Static for demo | Home, assistant, live journey, achievement |
| Journey status | In progress / on schedule | Simulate Arrival | Live journey, Jelajah, achievement, game access |
| Distance | 427 KM | Arrival adds 515 KM → 942 KM | Home, live journey, Jelajah, achievement |
| Yogyakarta Explorer | Locked | Arrival | Achievement, Jelajah |
| Free Meal Voucher | Locked | Arrival | Achievement, reward details |
| Arrival reminder | Off | Notify action | Live journey |
| Assistant conversation | Seeded messages | Local submit/typing/complete flow; reset and intro replay | Journey Assistant |
| Jelajah tab | Distance | Segment selection | Jelajah |
| Rail Adventure best | 0 score, 0 coins | Completed run | Stage sheet, Rail Adventure |
| Rail Adventure wallet | 0 coins; Pelopor owned | Coin collection and skin purchase | Rail Adventure garage |
| Train Runner completed | No | First completed run | Stage sheet |
| Rail Rush progress | Level 1; 0/15 stars; no checkpoints | Each completed level stores best stars/moves/score and unlocks the next; progress persists locally | Jelajah, Rail Rush dashboard |
| Puzzle points | 0 | First Rail Rush Level 5 completion adds 50 | Jelajah, Rail Rush |
| Puzzle completed | No | First valid Level 5 arrival | Stage sheet, Rail Rush |

Most prototype state remains in memory. Rail Rush campaign, Daily Rail, effects, and mission progress persist locally on the device.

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
- [x] Video placeholder implemented.
- [x] Play/pause/replay/error/back behavior verified.
- [x] Placeholder replaced with a playable Flame vertical slice.
- [x] Jump, fast-fall, boost, deterministic spawning, collision, scoring, coins, pause, restart, lifecycle, wallet, purchases, and shared best-run state verified.
- [x] Generated panorama and extracted/local audio cues bundled for offline use.

### Page 7 — Rail Rush

- [x] Static reference, text brief, and video sampled.
- [x] Video mapping verified by name and content.
- [x] Video placeholder implemented.
- [x] Play/pause/replay/error/back behavior verified.
- [x] Placeholder replaced with a five-level rotating-track Rush campaign and welcome dashboard.
- [x] Bitmask rotation, reciprocal BFS validation, timer, combo, limited hints, Daily Rail, local persistence, stars, badge, train animation, replay, and idempotent +50 final reward verified.
- [x] Generated station panorama and local audio cues bundled for offline use.
