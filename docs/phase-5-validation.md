# Phase 5 — Recorded Game Preview Validation

## Scope

Implemented minimal recorded-video placeholder pages for:

1. Train Runner
2. Puzzle Jalur

These pages play supplied local footage. They are not presented or implemented as interactive games.

## Media analysis

### Train Runner

- Source: `reference/video/6_Train Runner Gameplay.mp4`
- Verified media: approximately 10.01 seconds, 720 × 1280, 24 fps, H.264 High with AAC stereo audio.
- Content: Yogyakarta night scene, moving train, coins/obstacle, score and ticket counters, and persistent up/boost/down UI.
- The counter changes are part of the recording and are not connected to Flutter input.

### Puzzle Jalur

- Source: `reference/video/7_Puzzle Jalur Gameplay.mp4`
- Verified media: approximately 10.03 seconds, 720 × 1280, 24 fps, H.264 High with AAC stereo audio.
- Content: rail-tile changes, a glowing completed route, and recorded train movement toward the station.
- The visible board is footage and cannot be manipulated by the Flutter page.

Both source videos were copied without trimming or modification into `assets/video/` using semantic asset names. The original reference files remain in place.

## Shared player implementation

- Uses `video_player` with `VideoPlayerController.asset` for offline playback.
- Preserves the source aspect ratio in a contained portrait presentation.
- Provides native play, pause, replay, seek, mute, completion, retry, and back controls.
- Shows loading and playback-error states.
- Pauses on inactive, paused, hidden, or detached application lifecycle states.
- Pauses when the route deactivates and disposes the controller when the screen is removed.
- Uses system back and an explicit in-app back control.
- Clearly labels each route as `VIDEO PREVIEW` and “Recorded preview · not an interactive game.”

## Navigation

- The Yogyakarta Stage sheet on page 4 links to both game routes during an active or completed journey.
- Preview routes are presented above the root navigator without the shared bottom navigation.
- Back returns to the prior Jelajah route; direct route entry falls back to the Jelajah hub.

## Validation coverage

- Confirms both MP4 files are present in the Flutter asset bundle with their expected byte sizes.
- Uses the official `video_player_platform_interface` as a test-only fake backend.
- Verifies Train Runner initialization, local asset mapping, play, completion, replay, and pause on lifecycle changes.
- Verifies Puzzle Jalur asset mapping, back navigation, and pause during route exit.
- Checks the compact 360 × 800 and larger 430 × 932 portrait layouts for overflow.
- Full project analyzer, test suite, and Web debug build results are recorded in the Phase 5 handoff.

## Accepted limitations

- The native overlay is intentionally minimal and does not recreate or add game controls outside those already visible in the recorded footage.
- Playback performance and audio still require a final manual pass on the intended pitch device/browser.
- The supplied footage includes its own interface and status treatment, so the Flutter page does not add a second fake system status bar.
