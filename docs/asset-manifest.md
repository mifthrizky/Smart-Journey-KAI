# Jelajah Nusantara — Asset Manifest

## Reference images

| File | Dimensions | Size (bytes) | Role |
|---|---:|---:|---|
| `reference/img/00_Jelajah Nusantara presentation.png` | 3054 × 1350 | 2,699,941 | Overview of all seven screens and their relationship |
| `reference/img/01_color pallete.png` | 1672 × 940 | 1,442,655 | Canonical named colors and gradient guidance |
| `reference/img/1_Home.png` | 858 × 1832 | 1,399,041 | Primary page 1 reference |
| `reference/img/2_AI.png` | 860 × 1828 | 1,306,108 | Primary page 2 reference |
| `reference/img/3_Live Journey.png` | 860 × 1828 | 1,347,654 | Primary page 3 reference |
| `reference/img/4_Jelajah Nusantara.png` | 859 × 1832 | 1,465,848 | Primary page 4 reference |
| `reference/img/5_Achievement Screen.png` | 860 × 1828 | 1,548,908 | Primary page 5 reference |
| `reference/img/6_Train Runner Game.png` | 454 × 908 | 458,295 | Rail Adventure visual/gameplay reference |
| `reference/img/7_Puzzle Jalur.png` | 454 × 908 | 378,463 | Rail Rush visual/gameplay reference |

### Candidate reusable artwork

The source contains no isolated assets. During implementation, candidates for extraction are limited to non-interactive decorative art:

- Purple landmark/mountain header layers.
- Home promotional train artwork.
- Java route-map landmass (only if a Flutter/SVG reconstruction proves materially less faithful).
- Badge/medallion artwork for Java Pathfinder, Yogyakarta Explorer, Island Voyager, and smaller milestone badges.
- Explore More card illustrations.
- Page 5 background skyline/train layer.

Do not extract whole cards, labels, navigation, progress bars, buttons, input fields, or other interactive UI. Simple rail icons, compass marks, dividers, pills, gradients, and progress indicators should be native Flutter/vector assets.

Any extracted crop should be saved as a transparent PNG/WebP at sufficient density, named by semantic purpose rather than screenshot coordinates, and recorded in this manifest during the implementation phase.

## Video files

| File | Verified media data | Size (bytes) | Mapping |
|---|---|---:|---|
| `reference/video/6_Train Runner Gameplay.mp4` | 10.01 s; 720 × 1280; 24 fps; H.264 High; AAC stereo 48 kHz | 3,448,782 | Page 6 Train Runner placeholder |
| `reference/video/7_Puzzle Jalur Gameplay.mp4` | 10.03 s; 720 × 1280; 24 fps; H.264 High; AAC stereo 48 kHz | 3,103,671 | Page 7 Puzzle Jalur placeholder |

Content was sampled at approximately 1, 5, and 9 seconds:

- Train Runner shows the Yogyakarta night scene, moving train, coins/obstacle, score and ticket count, and persistent up/boost/down controls. The score/ticket counters change during footage and return to their initial values near the end, indicating a loop or edit.
- Puzzle Jalur shows tile interaction, a glowing connected route, and train movement toward the station. It is now used as motion/audio reference for the playable Flutter board.
- Both clips match their filenames and static page references; there is no mapping uncertainty.

Implementation handling for Phase 5:

- Copy—not move—the two MP4 files into the Flutter asset tree.
- Preserve aspect ratio with contained/cropped presentation chosen by viewport comparison.
- Add native overlay controls for back, play/pause, replay, loading, and playback error.
- Label both routes clearly as game previews.

## Text files

| File | Size (bytes) | Finding |
|---|---:|---|
| `reference/text/6_Train Runner Game Video.txt` | 0 | Empty; no additional page 6 direction is available. |
| `reference/text/7_Puzzle Jalur Video.txt` | 3,018 | An 8-second generation brief describing tile rotations, route illumination, train motion, and a +50 success reward. |

The supplied Puzzle video is about 10 seconds rather than the 8 seconds requested by its text brief. Use the actual supplied media duration in the player; do not trim it without explicit direction.

## Other files

| File | Size (bytes) | Finding |
|---|---:|---|
| `reference/plan.md` | 0 | Empty; it adds no requirements. |

## Missing assets / limitations

- No font files, app logo source, SVG icon set, transparent illustrations, or original design file is present.
- The static references are flattened raster composites, so exact component measurements and layer boundaries cannot be recovered.
- KAI/rail branding visible inside supplied references and video should be treated as competition-prototype reference material; no separate brand guideline package was supplied.
- The videos include their own UI/status treatment. The later Flutter placeholder should not add a second fake status bar inside the video area.

## Branded loading asset

| File | Role |
|---|---|
| `assets/images/loading/jelajah_loading_train.webp` | Optimized transparent passenger-train cutout reused at hero scale in the Cinematic Departure startup, by the Web boot shell, and at compact scale in the Rail Adventure initialization loader |

## Final distribution assets

| Asset | Role |
|---|---|
| `assets/branding/jelajah_app_icon_1024.png` | Unregistered 1024 px master app icon: deep purple, white compass/rail mark, and one gold route node |
| `web/icons/*.png` | PWA, maskable, and Apple touch derivatives |
| `android/app/src/main/res/mipmap-*` | Android launcher derivatives |
| `assets/images/**/*.webp` | Registered runtime imagery; lossy for panorama/background and lossless for transparent UI art |

The icon was generated with the built-in image generation tool. Final prompt: premium square travel-gamification icon, deep royal purple background, bold clean white compass/navigation emblem integrated with one curved railway route, exactly one warm-gold destination node, strong simple silhouette and generous safe-area negative space; no text, KAI logo, train, watermark, border, or mockup.

Final release measurements: runtime Web assets approximately 21.9 MB, startup precache approximately 0.8 MB, and GitHub Pages bundle approximately 55.8 MB after excluding non-runtime CanvasKit symbol files.

The 36 corresponding high-resolution PNG source files were preserved under `reference/source-assets/runtime-png/`; they are not registered in `pubspec.yaml` and therefore do not enter release bundles.

Generated with the built-in image generation tool using the approved Home promotional train as a style reference. Final prompt: compact modern passenger train, polished premium 2D/2.5D lighting, white body, deep-blue windows and lower trim, restrained orange pinstripe, facing right, transparent background, no track, scenery, logo, fleet number, text, UI, or watermark. The runtime copy is 640 px wide and approximately 205 KB. Startup renders it at 260–292 logical px on target phones and provides a native silhouette fallback while decoding.

## Phase 2 project assets

| File | Role |
|---|---|
| `assets/fonts/Nunito-Regular.ttf` | Bundled offline body typography, weight 400 |
| `assets/fonts/Nunito-Bold.ttf` | Bundled offline emphasis/display typography, weight 700 |
| `assets/images/.gitkeep` | Reserved registered image asset directory |
| `assets/vectors/.gitkeep` | Reserved registered vector asset directory |
| `assets/video/.gitkeep` | Reserved registered video asset directory; gameplay media is copied in Phase 5 |

## Phase 5 local preview assets (retired)

| File | Source | Role |
|---|---|---|
| `assets/video/train_runner_preview.mp4` | Copy of `reference/video/6_Train Runner Gameplay.mp4` | Offline Train Runner recorded preview |
| `assets/video/puzzle_jalur_preview.mp4` | Copy of `reference/video/7_Puzzle Jalur Gameplay.mp4` | Offline Puzzle Jalur recorded preview |

The source files remain unchanged in `reference/video/`. These runtime copies were removed after both playable games replaced the Phase 5 previews; `video_player` is no longer a runtime dependency.

## Train Runner playable milestone assets

### Rail Adventure v3 — selected Skin A and Storyboard A

Production assets live under `assets/images/games/train_runner/v3/`. Five transparent locomotive-head skins (`pelopor`, `lintas_jawa`, `argo_swift`, `gajah_power`, and `karya_nusantara`) follow the selected polished 2D Skin A language. Three runtime panorama/midground pairs cover Jakarta, Cirebon, and Yogyakarta; the earlier Purwokerto source remains reference-only.

Runtime optimization (November 2026): preserved full-resolution PNG sources remain under `reference/source-assets/runtime-png/games/`. Phone runtime derivatives are generated by `tool/optimize_game_assets.py`: Rail Adventure skins and barriers are capped at 512 px, ballast at 1024 px, and the Rail Rush locomotive at 512 px. The optimized sprite set decodes to approximately 7.9 MB instead of approximately 54 MB. Rail Adventure panoramas retain their full authored resolution and are loaded per journey phase; Rail Rush scenes use decode-size hints at runtime.

Skin prompt summary: transparent compact anthropomorphic locomotive cab/head, three-quarter side facing right, polished premium 2D matching the approved concept; no passenger cars, limbs, fleet numbers, literal KAI marks, text, scenery, or watermark.

Scene prompt summary: restrained wide 3:1 polished 2D Indonesian journey panorama, scenery only and no train/track/UI/text. Jakarta uses a calm morning station-city composition; Cirebon uses coastal atmosphere and Mega Mendung-inspired clouds; Purwokerto uses Mount Slamet, rice fields, and mist; Yogyakarta uses gold-purple dusk, Tugu, and Prambanan. Each scene has a separate transparent lower-third parallax band.

| Runtime asset | Source | Purpose |
|---|---|---|
| `assets/images/games/train_runner/yogyakarta_night_panorama.png` | Generated with the built-in image generator using page 6 as a style reference | Legacy v1 panorama retained for rollback; no longer loaded at runtime |
| `assets/images/games/train_runner/v2/calm_yogyakarta_far.png` | User-selected Calm Yogyakarta candidate B | Sparse blue-hour panorama with mountains, low city silhouette, moon, and Tugu |
| `assets/images/games/train_runner/v2/calm_yogyakarta_mid.png` | Generated from the selected B art direction | Transparent low tree-and-rooftop parallax band |
| `assets/images/games/train_runner/v2/commuter_train.png` | Generated from the selected B art direction | Transparent compact white side-view train sprite |
| `assets/images/games/train_runner/v2/rail_barrier.png` | Generated from the selected B art direction | Transparent orange-white railway barrier sprite |
| `assets/images/games/train_runner/v3/obstacles/overhead_barrier.png` | Generated with the built-in image generator using the approved ground barrier as a material/style reference | Dedicated transparent duck obstacle with two slim blue posts and one suspended orange-white warning panel |
| `assets/images/games/train_runner/v4/rail_ballast_texture.png` | User-selected Rail Adventure concept A, generated as a separate production texture | Low-contrast scrolling ballast beneath native sleepers and rails |
| `assets/images/games/train_runner/v4/ground_barrier.png` | User-selected Rail Adventure concept A, generated as a transparent production sprite | Compact jump obstacle with blue A-frame legs and orange-white beam |
| `assets/images/games/train_runner/v4/overhead_barrier.png` | User-selected Rail Adventure concept A, generated as a transparent production sprite | Matching overhead duck obstacle with a clear opening beneath the beam |
| `assets/audio/games/train_runner/runner_ambience.mp3` | Low-volume extraction of `6_Train Runner Gameplay.mp4` | Looping local ambience/reference mix |
| `assets/audio/games/train_runner/green_hills_arrival_web.mp3` | User-supplied `Green_Hills_Arrival.mp3`; malformed leading C2PA/ID3 block removed from the project copy and runtime filename versioned to bypass the cached invalid asset | Active looping background music for Rail Adventure; MPEG-1 Layer III, 192 kbps, 44.1 kHz |
| `assets/audio/games/train_runner/jump.wav` | Locally synthesized fallback | Responsive jump cue |
| `assets/audio/games/train_runner/coin.wav` | Locally synthesized fallback | Responsive coin cue |
| `assets/audio/games/train_runner/boost.wav` | Locally synthesized fallback | Responsive boost cue |
| `assets/audio/games/train_runner/landing.wav` | Locally synthesized fallback | Responsive landing cue |
| `assets/audio/games/train_runner/collision.wav` | Locally synthesized fallback | Responsive collision cue |

Image generation prompt: a wide, scrollable premium 2D Yogyakarta nighttime panorama using the Train Runner screenshot only as a style/atmosphere reference, with deep-purple mountains, city lights, trees, clouds, and Tugu Yogyakarta; background scenery only, excluding UI, text, train, track, coins, obstacles, frames, and watermarks. The selected generated asset is 2172 × 724 and is stored in the workspace; the generator's original output remains in its default generated-images directory.

V2 far-layer prompt summary: a calm, premium 2D Yogyakarta blue-hour panorama at approximately 3:1, using candidate B's restrained composition; sparse stars and moon, softly layered blue mountains, one Tugu focal point at center-right, and a low quiet city silhouette; no UI, text, train, track, coins, obstacles, frame, logo, or watermark.

V2 production cutout prompt summaries: (1) a sparse dark-blue tree and low-rooftop midground band with a fully transparent upper canvas; (2) a compact right-facing white Indonesian-inspired modern commuter railcar with blue windows and restrained orange/blue stripes on transparency; (3) a simple readable orange-white portable railway barrier with blue legs on transparency. All use polished 2D game art, clean silhouettes, no text, logo, scenery, shadow plate, or watermark.

V4 foreground prompt summary: derive concept A into three independent runtime assets—a seamless dark blue-gray ballast texture without rails, a compact transparent ground barrier, and a tall transparent overhead gantry. Both barriers share cobalt-blue metal, one orange-white warning beam, readable silhouettes, restrained daylight highlights, and no embedded UI, text, logo, train, or scenery.

## Rail Rush v2 — selected Storyboard A

| Runtime asset | Visual role |
|---|---|
| `assets/images/games/puzzle_jalur/v2/level_1_scene.png` | Jakarta urban morning departure with Monas and a leafy rail corridor |
| `assets/images/games/puzzle_jalur/v2/level_2_scene.png` | Bright Cirebon coastal scene with boats, palms, and historic gateway cues |
| `assets/images/games/puzzle_jalur/v2/level_3_scene.png` | Warm Tegal Pantura fields, low houses, and steel bridge |
| `assets/images/games/puzzle_jalur/v2/level_4_scene.png` | Purwokerto late afternoon with Gunung Slamet, rice fields, and viaduct |
| `assets/images/games/puzzle_jalur/v2/level_5_scene.png` | Yogyakarta blue-hour arrival with Tugu, Prambanan silhouette, and pavilion |
| `assets/images/games/puzzle_jalur/v2/rail_rush_locomotive.png` | Transparent compact 2.5D locomotive reused across the full game flow |

Scene prompt summary: five very wide polished 2D/2.5D Indonesian journey panoramas following approved storyboard A, each with a distinct city/landscape identity, calm low foreground, crop-safe landmark placement, and no train, foreground rail, UI, labels, logos, people, or watermark.

Locomotive prompt summary: one compact right-facing Indonesian-inspired diesel miniature with a clear cab, white body, navy chassis, thin orange accent, warm headlights, transparent background, and no face, fleet number, logo, rail, scenery, or watermark.

FFmpeg 9.0.2 was used to extract a 48 kHz WAV audit master into `build/audio-audit/` and export the runtime ambience. The original MP4 remains unchanged. The master is a build artifact rather than a bundled runtime asset.

## Home fidelity-pass assets

| Runtime asset | Source | Purpose |
|---|---|---|
| `assets/images/home/home_header_scene.png` | Selected Header B from two built-in image-generation candidates using page 1 as style reference | Smooth purple morning panorama behind native greeting and utility controls |
| `assets/images/home/jelajah_promo_train.png` | Selected Banner B from two built-in image-generation candidates using page 1 as style reference | Polished train and Nusantara scenery behind the native Jelajah banner copy |

Header prompt summary: a restrained polished 2D blue-violet dawn cityscape with soft clouds, layered mountains, Tugu, Borobudur-inspired stupas, and Indonesian landmark silhouettes; skyline kept low with quiet space for native Flutter content; no text, controls, cards, icons, train, phone frame, logo, or watermark.

Banner prompt summary: an approximately 3:1 polished 2D travel illustration with a silver-blue intercity train on the lower right, layered Indonesian mountains and temples, and calm dark negative space on the left; no text, badge, UI, phone frame, operator logo, or watermark.

Both selected outputs were copied from the built-in generator directory into the workspace. Text, readability gradients, cards, buttons, badges, and navigation remain native Flutter.

## Journey Assistant fidelity-pass asset

| Runtime asset | Source | Purpose |
|---|---|---|
| `assets/images/assistant/loko_assistant.png` | Approved full-body candidate generated from the user-supplied Loko reference, then corrected with the requested chest emblem | Transparent polished 2D Loko avatar for assistant messages |
| `assets/images/assistant/loko_companion_v2.png` | User-selected candidate A generated from the approved Loko identity reference | Transparent close-up waving Loko, optimized for the 44–56 px floating companion and chat avatar |

Final edit prompt summary: preserve the approved white locomotive character, pose, face, yellow roof lights, navy eyes, smile, orange gloves, blue feet, outline, crop, and transparent background; add only a compact orange-over-blue upward rail-arrow emblem centered on the chest; exclude lettering, KAI text, background, and watermark. The generated source remains in the built-in generator directory; only the approved output is bundled. All bubbles, status, typing motion, text, cards, controls, and semantics remain native Flutter.

## Live Journey and achievement fidelity-pass assets

| Runtime asset | Source | Purpose |
|---|---|---|
| `assets/images/live_journey/live_header_scene.png` | Selected candidate B from two built-in image-generation candidates using page 3 as reference | Shared soft landmark panorama behind the compact native headers on Live Journey and Tiket |
| `assets/images/live_journey/java_map_base.png` | Selected candidate B from two built-in image-generation candidates using page 3 as reference | Pastel Java landmass beneath native route, labels, markers, and animation |
| `assets/images/live_journey/conductor_avatar.png` | Selected candidate B from two built-in image-generation candidates using page 3 as reference | Transparent polished conductor illustration for the assistant card |
| `assets/images/achievement/achievement_scene.png` | Selected candidate B from two built-in image-generation candidates using page 5 as reference | Full-height Yogyakarta atmosphere behind native achievement content |
| `assets/images/achievement/yogyakarta_medallion.png` | Selected candidate B from two built-in image-generation candidates using page 5 as reference | Transparent dimensional medallion with a blank ribbon for native copy |

Prompt summary: polished 2D consumer travel artwork matching the supplied violet/blue references, with soft layered Indonesian landmarks and controlled negative space. The map excludes routes and labels; the achievement background excludes badges and UI; transparent character and medallion assets exclude backgrounds and embedded copy. All text, buttons, route state, progress, ribbon label, and interactive controls remain native Flutter.

## Rail Rush playable milestone assets

| Runtime asset | Source | Purpose |
|---|---|---|
| `assets/images/games/puzzle_jalur/yogyakarta_station_strip.png` | Built-in image generator using page 7 as style reference | Purple Yogyakarta/station scene behind native UI |
| `assets/audio/games/puzzle_jalur/puzzle_ambience.mp3` | Filtered extraction of `7_Puzzle Jalur Gameplay.mp4` | Looping local ambience/reference mix |
| `assets/audio/games/puzzle_jalur/rotate.wav` | Locally synthesized fallback | Tile rotation cue |
| `assets/audio/games/puzzle_jalur/hint.wav` | Locally synthesized fallback | Hint highlight cue |
| `assets/audio/games/puzzle_jalur/invalid.wav` | Locally synthesized fallback | Invalid-route feedback cue |
| `assets/audio/games/puzzle_jalur/train.wav` | Locally synthesized fallback | Train movement cue |
| `assets/audio/games/puzzle_jalur/success.wav` | Locally synthesized fallback | Arrival/reward cue |

Image prompt: a wide premium 2D railway-puzzle background in the page 7 purple nighttime style, with layered Yogyakarta mountains, Tugu, temple silhouettes, city lights, an open left side, and a warm traditional station on the far right; scenery only, excluding train, track, tiles, text, UI, phone frame, and watermark. The selected output is stored in the workspace and the built-in generator original remains in its generated-images directory.

Two transparent 2.5D locomotive previews were generated for the Rail Rush approval gate: candidate A uses a rounded passenger locomotive with a short coach; candidate B uses a more angular modern diesel silhouette. They remain preview-only under the built-in generator output directory and are not referenced by Flutter until one candidate is approved.

FFmpeg 9.0.2 exported a 48 kHz Puzzle audit master to `build/audio-audit/puzzle_jalur_master.wav`, a quiet runtime ambience mix, and deterministic fallback cues. Both original reference MP4 files remain unchanged.

## Jelajah fidelity-pass assets

Concept B was selected for the dimensional badge family. The built-in image generator produced each final artwork separately; only the selected outputs were copied into the runtime asset tree.

| Runtime asset | Purpose |
|---|---|
| `assets/images/jelajah/badges/first_tracks.png` | Earned green enamel railway badge |
| `assets/images/jelajah/badges/java_pathfinder.png` | Active gold Java Pathfinder badge and hero target |
| `assets/images/jelajah/badges/island_voyager.png` | Silver-blue Island Voyager badge and post-journey hero target |
| `assets/images/jelajah/badges/nusantara_master.png` | Locked platinum master badge |
| `assets/images/jelajah/explore/west_java.png` | West Java Explorer circular vignette |
| `assets/images/jelajah/explore/mudik_journey.png` | Mudik Journey circular vignette |
| `assets/images/jelajah/explore/hidden.png` | Hidden dawn-clue circular vignette |

Badge prompt summary: a cohesive set of polished 2.5D enamel travel medallions with layered metal rims, railway iconography, restrained violet-blue-gold lighting, transparent backgrounds, and no text, labels, logos, UI, or watermark. Each subject and material state is distinct while silhouette, depth, and lighting remain consistent.

Vignette prompt summary: polished circular 2D/2.5D railway-story scenes for a West Java city collection, festive Mudik homecoming, and mysterious predawn clue. Each asset excludes embedded text, badges, logos, UI, frames, and watermarks.

The Home header and train promo artworks are reused with Jelajah-specific cropping and overlays. All labels, progress rings, lock treatments, status chips, routes, and interactions remain native Flutter.

Nunito is an offline-safe visual approximation, not a claim that the exact reference typeface has been identified. Typography must still be compared during page implementation.

## Lifecycle engagement milestone

The user-selected Loko candidate A is stored as `assets/images/assistant/loko_companion_v2.png`. It preserves the approved blue-white-orange identity, two yellow roof lights, friendly face, and abstract chest emblem, while using a close-up wave composition that remains readable at 44–56 px. The previous full-body asset remains available and is not overwritten. Existing Jelajah badge assets are reused in Koleksi; Paspor stamps, mission states, Account surfaces, status indicators, and all controls remain native Flutter.
