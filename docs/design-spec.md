# Jelajah Nusantara — Design Specification

## Scope and source priority

This specification covers Phase 1 reference analysis only. It is based on the files in `reference/` inspected on 2026-10-13.

Source priority for implementation:

1. The numbered page reference for the screen being built.
2. `00_Jelajah Nusantara presentation.png` for cross-screen relationships and overall consistency.
3. `01_color pallete.png` for named color tokens.
4. Gameplay videos as motion/audio references for the playable Rail Adventure and Rail Rush implementations.
5. Text briefs for intent that is not contradicted by a visual reference.

The screenshots must not be used as full-screen UI backgrounds. They may be used as sources for carefully isolated decorative artwork where reconstruction would materially reduce fidelity.

## Reference viewport

- Pages 1 and 4: approximately 859 × 1832 px.
- Pages 2, 3, and 5: approximately 860 × 1828 px.
- Pages 6 and 7: 454 × 908 px, including a presented device/status-bar treatment.
- Pages 1–5 therefore imply a tall mobile viewport close to 390 × 830 logical pixels after scaling.
- Build layouts from constraints, safe areas, and scrollable regions; do not apply one global screenshot scale factor.
- Verify at a compact viewport (360 × 800 logical px) and a larger viewport (430 × 932 logical px).

## Visual language

The product is a polished consumer rail app with an optimistic travel identity. Pages 1–4 use bright white surfaces, saturated blue/purple accents, soft blue shadows, and Indonesian landmark silhouettes. Page 5 changes into an immersive celebration surface. Pages 6–7 are darker, game-like extensions of the same purple identity.

### Color tokens

Colors below are explicitly stated in the palette reference.

| Token | Hex | Intended use |
|---|---:|---|
| `kaiBlue` | `#2F55E7` | Primary CTA, active navigation, key icons |
| `royalPurple` | `#5C31D6` | Header and brand identity |
| `violet` | `#9F62EC` | Gradients and decoration |
| `magenta` | `#D846D5` | Promotional highlight |
| `indigo` | `#221ED5` | Intercity service |
| `orange` | `#F98138` | Local service |
| `redOrange` | `#DD3824` | Commuter service |
| `pink` | `#D73187` | LRT service |
| `skyBlue` | `#3E82D7` | Airport service |
| `gold` | `#C19D3F` | Rail points, rewards, premium states |
| `white` | `#FFFFFF` | Primary background and cards |
| `softBlue` | `#F1F5FF` | Secondary surfaces and icon wells |
| `darkText` | `#262833` | Headings and strong text |
| `gray` | `#6B7280` | Secondary text |
| `border` | `#E8E8E8` | Borders and dividers |

Named gradients from the palette:

- Header: `#4F34D1 → #9F62EC → #D846D5`.
- Promotional banner: `#4A5FF6 → #8C4BEF → #D84BD7`.
- Main CTA observed in the screens: KAI blue into a lighter electric blue/purple.
- Achievement surfaces: deep navy/indigo through royal purple, with warm gold highlights.

### Typography

- A rounded geometric sans is used throughout; the exact font family is not identified in the source files.
- Preserve hierarchy rather than claiming an exact typeface: extra-bold display titles, bold section/card titles, medium labels, regular secondary text.
- Recommended implementation candidate for visual comparison: `Plus Jakarta Sans` or a bundled equivalent. Final selection must be made by screenshot comparison before implementation is called complete.
- Use tabular figures where available for distance, time, score, and currency.
- Avoid shrinking important values to solve overflow; let secondary labels wrap or adapt first.

### Shape, spacing, and elevation

- Primary cards: white, approximately 16–24 logical px radius, faint blue-gray outline or low-elevation blue shadow.
- Pills/chips: fully rounded; green for on-schedule/completed states, pale gold for rewards, blue/purple for progress.
- Icon wells: circular or rounded-square with pale tinted backgrounds.
- Page horizontal padding: approximately 16–20 logical px at a 390 px viewport.
- Internal card padding: approximately 14–20 logical px.
- Section gaps: approximately 16–24 logical px.
- Shadows are diffuse and cool, never heavy black drop shadows.
- Dividers are very light blue-gray.

### Illustration treatment

- Headers use layered, low-contrast silhouettes of Indonesian landmarks, mountains, and clouds.
- Travel/promotional art uses clean, softly rendered modern trains and saturated violet-blue scenery.
- Achievement badges are dimensional medallions with metallic rims, ribbons, laurel elements, and a central landmark.
- Decorative illustrations may be cropped from the references only when clean isolation is practical. Rebuild interactive cards, text, buttons, progress indicators, tabs, and navigation as Flutter widgets.

## Shared components

1. **Gradient landmark header** — brand/title/subtitle, optional back button and overflow action.
2. **Five-item bottom navigation** — Home, Train, My Tickets, Jelajah, Account; one blue active item with an underline.
3. **Rounded information card** — white surface, subtle blue shadow, optional border.
4. **Status pill** — compact leading icon plus label.
5. **Metric/progress block** — bold numeric value, progress bar, explanatory label.
6. **Train/service icon tile** — tinted container with line-style train icon.
7. **Reward chip/card** — gold accent, reward icon, status.
8. **Section title row** — title plus optional trailing count or “See all”.
9. **Primary gradient button** — wide, rounded, bold white label and optional arrow/play icon.
10. **Achievement medallion** — reusable image/illustration slot with locked, active, and earned treatments.
11. **Compact journey header** — Tiket and Live Journey share one 104 px component with the approved purple landmark panorama, a legibility overlay, 30 px lower radius, a raw 44 px back action, and one aligned title/subtitle block. Only the right-side action changes by context: journey status on Tiket and overflow options on Live Journey.
12. **Cinematic departure loader** — Startup uses a full-viewport deep-purple departure scene: a 62 px brand mark, 34 px wordmark, a white-blue train spanning roughly 68–74% of the phone width, dimensional foreground rails, and restrained mountain/landmark silhouettes. The PNG crossfades over a native train fallback so the hero is never blank. A smaller three-node status rail reflects real bootstrap phases; ordinary startup is never delayed, while recording mode preserves the complete 1.4-second sequence. Reduced motion shows the static final composition. The Web boot shell mirrors the same scale with fluid CSS sizing for both iPhone 16 and portrait recording canvases.

## Page specifications

### Page 1 — Home

**Purpose:** Glanceable customer dashboard and primary entry to the journey, assistant, and loyalty features.

**Hierarchy:**

1. Purple landmark header with “Good Morning, Rina”, cart, mail, and EN language control.
2. Overlapping Pay card showing `Rp0`, Scan, Top Up, History, `1,250 Poin Rail`, and `Explorer Lv.3`.
3. Five service shortcuts: Intercity, Local, Commuter, LRT, Airport.
4. Next Journey card: Jakarta → Yogyakarta, `09:00 · Today · Taksaka 84`, On Schedule, Open Live Journey.
5. Exploration card: `427 / 500 KM`, 73 KM to next milestone, three badge states.
6. Utility shortcuts: RailFood, Stations, Journey Assistant, Show more.
7. Jelajah Nusantara promotional banner.
8. Bottom navigation with Home active.

**Required interactions:** Open Live Journey → page 3; Journey Assistant → page 2; exploration card, level chip, promotional banner, or Jelajah nav → page 4. Other shortcuts can provide deterministic prototype feedback rather than dead taps.

### Page 2 — Journey Assistant

**Purpose:** Demonstrate a local, contextual recommendation conversation.

**Hierarchy:**

1. Header with back, title, subtitle, overflow.
2. Assistant greeting bubble and timestamp.
3. User question in blue-purple gradient bubble.
4. Assistant response followed by a recommendation card.
5. Three train rows: Taksaka (`Rp 320.000`, +515 KM/Kota baru), Gajayana (`Rp 350.000`), Bima (`Rp 300.000`).
6. “Lihat lebih banyak jadwal” outline button.
7. Fixed message composer with microphone and send action above bottom navigation.
8. Bottom navigation with Train active, matching the reference even though the feature is an assistant.

**Required interactions:** Back; select a train row with visual feedback; more schedules; send one of a small predefined set of local prompts/responses; microphone provides a non-recording demo affordance/message unless microphone scope is later approved.

### Page 3 — Live Journey

**Purpose:** Present a simulated, ticket-aware in-progress journey.

**Hierarchy:**

1. Header: Live Journey, Taksaka 84, Jakarta → Yogyakarta.
2. On Schedule/update row.
3. stylized Java route map: Gambir, Cirebon, Purwokerto, Yogyakarta; solid traveled segment and dashed remaining segment.
4. Metrics: `92 km/h`, `318 KM Traveled`, `197 KM Remaining`.
5. Dark progress card: next stop Purwokerto in 14 min, Platform 1, 62%.
6. Vertical station timeline with times 09:00, 11:05, 13:35, 16:10.
7. “Almost there!” unlock teaser, +515 KM, `427 → 942 KM`.
8. Assistant card with Station Guide and Notify me before arrival.
9. Bottom navigation with Train active.

**Required interactions:** Back; station guide sheet/dialog; deterministic notification toggle; explicit “Simulate Arrival” demo action (placed without obscuring the reference hierarchy) that marks the journey complete and opens page 5. No automatic/random status updates.

### Page 4 — Jelajah Nusantara

**Purpose:** Main gamification and loyalty hub.

**Hierarchy:**

1. Header with compass mark, title, subtitle, overflow.
2. First-level sections: Hari Ini, Eksplorasi, and Koleksi. Eksplorasi owns the Distance, Cities, Events, and Hidden categories.
3. Hero progress card: Java Pathfinder medallion, Nusantara Explorer Lv.3, `427 / 500 KM`, 73 KM remaining, Priority Boarding reward, +515 KM journey preview.
4. Inline `Game Perjalanan` hub: a primary Rail Adventure card and a progress-oriented Rail Rush card, each showing actual state and opening its game directly.
5. Horizontal “Explore More” cards: West Java Explorer (`3 / 4 cities`), Mudik Journey limited edition (`12 days left`), Hidden.
6. Milestones list: First Tracks done/claimed; Java Pathfinder in progress; Island Voyager; Nusantara Master.
7. Bottom navigation with Jelajah active.

**Required interactions:** Section/category controls update deterministic local content; horizontal cards are tappable; earned/locked milestone details work; the inline game cards navigate directly to Rail Adventure and Rail Rush. When a journey is not active, the hub remains visible with one activation CTA. Journey completion unlocks achievement rewards, not game access.

### Page 5 — Achievement Unlocked

**Purpose:** Full-screen celebration after completion of the Jakarta → Yogyakarta journey.

**Hierarchy:**

1. Full-screen purple scene; Jelajah brand and close action, no bottom navigation.
2. Journey Completed pill and trip line.
3. Achievement Unlocked title and large Yogyakarta Explorer medallion.
4. `+515 KM` contribution card.
5. Next milestone card: `942 / 1,000 KM`, 58 KM remaining, 94%, Island Voyager badge.
6. Reward card: Free Meal Voucher, Unlocked.
7. Primary “View My Rewards” button, share action, closing tagline.

**Required interactions:** Close → loyalty hub or originating live journey according to navigation stack; View My Rewards → local reward details; share → platform share only if later justified, otherwise a deterministic share-preview acknowledgement. State must remain unlocked during the app session.

### Pages 6–7 — Deferred game preview visual language

- Full-screen deep-purple game surface with an internal status bar, compact title bar, and very limited chrome.
- Page 6 Rail Adventure: clean garage and KM-plus-coin skin shop, score/coin HUD, three city scenes, obstacles/coins, jump/boost/contextual-down controls.
- Rail Rush: campaign dashboard, objective banner, city journey strip, 4 × 4 rotating rail-tile board, timer/hint/combo row, validation CTA, result overlay, and Daily Rail.
- Rail Adventure and Rail Rush are fully playable local experiences. The supplied MP4 files remain reference material only and are not runtime placeholders.

## Responsive and accessibility rules

- Pages 1–4 must vertically scroll where content exceeds the viewport; keep bottom navigation anchored while avoiding overlap.
- Page 5 may scroll on short devices, while preserving the immersive background.
- Respect top and bottom safe areas. Do not reproduce a fake system status bar on pages 1–5.
- Preserve minimum 44–48 logical px interactive targets.
- Use `FittedBox` only for isolated numeric values if essential, not entire cards/pages.
- Provide semantic labels for icon-only controls, progress indicators, station states, and video controls.
- Maintain readable contrast; secondary lavender text on purple backgrounds must be checked rather than copied blindly.
- Keyboard appearance on page 2 must keep the composer visible and allow the conversation to scroll.

## Known ambiguities and constraints

- No separate production asset library or font files are present.
- The exact font family, icon set, shadow values, and gradient stop percentages are not specified.
- Copy intentionally mixes English and Indonesian; preserve reference copy in the first build, then centralize it so a later language pass is inexpensive.
- Page 2 shows `Jum, 18 Apr`, while page 1 says `Today`; the competition demo date is not defined.
- “kilometre” appears in page 4 while most metric copy uses `KM`; preserve visible reference copy unless product language guidance changes.
- Page 4 represents the pre-arrival `427 KM` state; page 5 represents the post-arrival `942 KM` state. Shared state must make this transition explicit.
- The exact navigation target for “View My Rewards” is not pictured. Implement a small local reward details surface unless a later reference is supplied.
- The precise route into each game is not shown. The Yogyakarta Stage banner is the strongest inferred entry point, but a game-selection step is not designed.
- Do not treat the stylized map, times, speed, or status as live railway data.
