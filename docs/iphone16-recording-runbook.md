# Jelajah Nusantara — iPhone 16 Recording Runbook

## Deliverables

- Portrait master: `1080x2340`, 60 fps, H.264/AAC.
- Pitch edit: `1920x1080`, 60 fps, portrait master inside a clean phone frame.
- Target duration: 3:00–4:00.
- Audio: application music and UI sound only; microphone disabled.

## Preflight

Run from the project root:

```powershell
.\tool\recording\preflight_iphone16.ps1
```

The command validates every recording route at the iPhone 16 logical viewport
(`393x852`), runs the full test suite, and creates a Web release build.
Stop any active `flutter run` session first so it does not retain the Flutter
tool startup lock during preflight.

Launch a clean browser session:

```powershell
.\tool\recording\launch_iphone16_session.ps1
```

The launcher uses a dedicated Chrome profile under `build/recording`. Unless
`-KeepRecordingProfile` is supplied, the profile is recreated so journey state,
assistant messages, Rail Adventure progress, and Rail Rush local storage begin
cleanly.

The launcher compiles with `RECORDING_MODE=true`. This mode changes no app
state or public route: it constrains the navigator to `393x852` and scales that
logical viewport to the available capture canvas. It also preserves the full
1.4-second branded startup journey so the loading sequence can be captured
consistently.

The startup uses the Cinematic Departure composition on both surfaces. The Web
boot shell sizes its content fluidly for the `1080x2340` capture canvas, while
Flutter renders the train at 260–292 logical px in the fixed `393x852`
viewport. Keep the whole opening take so the HTML-to-Flutter handoff can be
checked for a scale jump or white frame.

For visual inspection in detached Chrome DevTools, select:

- Device: iPhone 16
- Viewport: `393x852`
- DPR: `3`
- Page zoom: `100%`
- Network: `No throttling`

Keep DevTools outside the captured window and reload once before the first take.
Chrome Device Mode is the inspection fallback; the final master should use the
OBS Browser Source below so it is not upscaled from the laptop's 864 px display.

## OBS profile

Install the isolated profile and scene collection while OBS is closed:

```powershell
.\tool\recording\install_obs_profile.ps1
```

Then launch OBS with profile and scene collection `Jelajah iPhone 16`. The
collection contains a full-canvas Browser Source and leaves existing `Untitled`
scenes untouched.

- Canvas/output: `1080x2340`
- FPS: `60`
- Source: OBS Browser Source pointed to `http://127.0.0.1:56823/#/home`
- Browser Source size: `1080x2340`; use `Interact` for taps and scrolling
- Encoder: NVIDIA NVENC H.264 (`obs_nvenc_h264_tex`)
- Rate control: CQP `18`
- Preset: P5 Quality, high-quality tuning, quarter-resolution multipass
- Keyframe interval: `2`
- Format: MKV; remux to MP4 after recording
- Audio: 48 kHz, AAC 320 kbps
- Scaling filter: Lanczos
- Cursor: hidden
- Recording hotkeys: `F9` start, `F10` stop

OBS 32.1.2 currently exposes NVENC H.264 on the RTX 3050. QuickSync is not used
because OBS runs on the NVIDIA adapter and its QSV fallback dropped frames in
the first QA capture.

The Browser Source contains only the application, so browser chrome, Device Mode
surround, and cursor are absent. Window Capture remains a fallback for debugging,
not the portrait master. Before the first take, verify OBS Stats reports no
encoding lag and no skipped frames during a 20-second motion test.

## Modular shot list

| Take | Target | Required action | Approx. edit length |
|---|---|---|---:|
| 01 | Home | Header, Pay, services, journey, exploration, banner | 25 s |
| 02 | Assistant | Loko intro, typing, reply, recommendation | 25 s |
| 03 | Live Journey | Route, Station Guide, reminder, arrival CTA | 40 s |
| 04 | Achievement | Complete uninterrupted cinematic | 25 s |
| 05 | Jelajah | Updated progress, badge detail, Stage selector | 30 s |
| 06 | Rail Adventure | Garage, skin, coin, jump, duck, boost | 35 s |
| 07 | Rail Adventure themes | Long run; isolate city transitions in edit | 10–15 s |
| 08 | Rail Rush | Dashboard, rotations, hint, valid route, result | 35 s |
| 09 | Closing | Home or Jelajah hold for title/fade | 5–10 s |

Record every take with two seconds of still footage before and after the action.
Do not attempt a single continuous recording. For Rail Adventure theme changes,
record the genuine long run and remove only the uneventful middle during editing.

## Audio and quality gate

- Application music target: `-18` to `-14 dB`.
- UI/game SFX peaks: `-10` to `-6 dB`.
- Disable microphone, Windows notifications, and unrelated desktop audio.
- Keep achievement, assistant typing, train motion, and puzzle motion at normal
  speed.
- Reject a take if it contains browser UI, cursor, debug banner, overflow,
  accidental game-over, audio restart, clipped audio, or visible loading.
- Accept the final export only after full playback confirms constant 60 fps,
  synchronized sound, correct journey state, and legible text.

## Editing order

Assemble takes `01–09`, remove dead time, and use hard cuts or 6–10 frame
dissolves. Export the portrait master first. Build the 16:9 version from that
master using a restrained navy-purple background and no more than one short
caption per feature. Do not stretch or crop the portrait content.
