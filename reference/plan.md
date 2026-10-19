# PROJECT MASTER PLAN — JELAJAH NUSANTARA

## ROLE

You are a Senior Flutter Engineer, Mobile UI/UX Implementation Specialist, and Software Architect.

Your task is to analyze the provided design references and implement a high-fidelity Flutter mobile application prototype named **Jelajah Nusantara**.

This application is being developed exclusively for a **business case competition product pitch**.

The goal is NOT to build a production-ready system. The goal is to create a visually accurate, polished, interactive, and convincing mobile application prototype.

Prioritize:

1. Design fidelity
2. UI/UX quality
3. Smooth navigation
4. Reliable demo interactions
5. Reusable Flutter components
6. Clean and maintainable code
7. Incremental development

Avoid unnecessary complexity.

## 1. PROJECT CONTEXT

Jelajah Nusantara is a proposed smart railway journey and customer loyalty ecosystem.

Core concept:

"Every Journey Becomes Part of Your Story."

The application combines three main pillars:

**A. Jelajah Nusantara — Gamification & Loyalty**

- Travel distance achievements
- Destination exploration
- Regional achievements
- Event-based badges
- Hidden achievements
- Loyalty points and travel rewards
- Train-related mini games

**B. AI Journey Assistant**

- Personalized journey assistance
- Route and destination recommendations
- Station information
- Ticket-aware journey suggestions

**C. Live Journey**

- Train journey progress
- Station tracking
- Schedule and arrival status
- Simulated journey notifications

The application should feel like a genuine consumer railway travel app, not a standalone gaming application.

Gamification is an extension of the travel experience.

## 2. REFERENCE DIRECTORY

Analyze the following local directory:

C:\Users\Miftah Rizky\OneDrive\Desktop\Insig\reference

The reference contains:

### /img

- `00_Jelajah Nusantara presentation.png` — Overall presentation containing the complete screen design references.
- `01_...` — Color palette reference.
- Numbered page references `1...7` — Individual references for each screen.

### /text

Textual descriptions and instructions related to the gameplay videos.

### /video

Existing gameplay videos that should be reused in the prototype.

Do not assume file names, video formats, image dimensions, or page details beyond what is actually present.

Inspect the directory and inventory all relevant files.

The individual screen references should be treated as the primary source of visual details.

The overall presentation should be used to establish design consistency and understand the screen relationships.

If an image contains multiple UI screens, analyze each screen independently.

## 3. IMPORTANT IMPLEMENTATION RULES

### Frontend Only

- Use Flutter and Dart.
- Do not create a backend.
- Do not integrate Laravel, Firebase, Supabase, or another server-based architecture.
- Do not create authentication services.
- Do not create real payment processing.
- Do not require real railway APIs.
- Do not implement an actual AI model or remote AI API.

Use local mock data and in-memory state for all interactions.

Avoid unnecessary persistence unless needed for the demo.

### Design Fidelity

Treat the reference designs as the primary source of truth.

Preserve:

- Screen hierarchy
- Layout proportions
- Spacing
- Typography
- Color palette
- Card shapes
- Border radius
- Shadows
- Icons
- Illustrations
- Backgrounds
- Bottom navigation
- Visual interaction states

Do not redesign a screen simply because another design pattern seems preferable.

Do not introduce generic Flutter styling that conflicts with the references.

The final implementation should visually resemble the provided screenshots as closely as practical.

### Assets

I do not have a separate prepared asset library.

You may:

- Extract isolated graphical assets from reference screenshots.
- Crop illustrations or decorative elements when suitable.
- Reconstruct simple shapes, icons, and backgrounds using Flutter.
- Create original SVG assets when required.
- Use Flutter built-in icons as a fallback when visually appropriate.

Important:

- Do not use an entire screenshot as a full-screen UI background.
- Text, buttons, navigation, and other interactive UI must be implemented with native Flutter widgets.
- Avoid extracting icons that contain surrounding unwanted backgrounds.
- Preserve image quality.
- Prefer reusable vector graphics for simple assets.
- If an asset cannot be faithfully reproduced, document the limitation.

### Responsive Behavior

The references use a mobile portrait layout.

Implement responsive sizing while preserving visual proportions.

Handle:

- Different mobile screen sizes
- Safe areas
- System navigation areas
- Keyboard appearance
- Scroll overflow
- Long text
- Image aspect ratios

Use an appropriate common mobile reference viewport during implementation, then verify responsiveness on another device size.

Do not scale the entire screen indiscriminately.

## 4. IMPLEMENTATION SCOPE

### Initial Scope

Implement the screens corresponding to reference pages 1 through 5.

These must be developed as actual Flutter UI screens.

Each screen should support the meaningful interactions implied by its reference.

### Deferred Scope

Screens 6 and 7 will be implemented properly in a later phase.

For now:

- Create minimal placeholder screens.
- Reuse the applicable videos from `/video`.
- Include suitable play/pause/replay controls.
- Match the overall visual design system.
- Allow users to navigate back.
- Do not attempt the final UI design for these screens.

If a video cannot be matched to a specific screen, document that uncertainty instead of choosing arbitrarily.

## 5. MOCK DATA & DEMO BEHAVIOR

Use deterministic local mock data.

Suggested demo journey:

Jakarta → Yogyakarta

The mock data may include:

- Customer profile
- Ticket details
- Train schedule
- Origin and destination
- Distance traveled
- Journey progress
- Unlocked destinations
- Achievements
- Loyalty points
- Reward eligibility

Use values shown in the reference designs whenever available.

Do not replace reference content with arbitrary data.

If the references do not provide certain values, use consistent demonstration data.

Keep mock data separate from the UI widgets.

Interactions should update a shared local application state when necessary.

Example demonstration:

View Journey → Simulate Arrival → Unlock Achievement → View Reward

Do not automatically change journey status unpredictably.

Provide explicit demo interactions where appropriate.

For simulated AI:

- Use predefined contextual responses.
- Use a local conversation model.
- Clearly structure the implementation so a real AI service can be integrated later.

For simulated tracking:

- Use mock stations and statuses.
- Do not imply that live operational data is connected.

## 6. RECOMMENDED TECH STACK

- Flutter / Dart
- Material 3 with custom design theme
- go_router
- flutter_riverpod
- flutter_svg
- google_fonts or bundled fonts
- video_player
- Native Flutter animation APIs

Choose compatible stable package versions based on the installed Flutter SDK.

Avoid adding packages without clear justification.

Do not integrate Flame or Unity during the initial implementation.

The initial game-related experience should use video placeholders only.

## 7. PROJECT ARCHITECTURE

Use feature-first organization with:

- app/
- core/
- data/
- features/
- shared/

Separate:

- Theme and design tokens
- Reusable widgets
- Page implementations
- Data models
- Mock repositories or data sources
- Shared app state
- Navigation
- Asset references

Avoid putting the complete application in `main.dart`.

Use centralized design tokens instead of repeating colors and spacing values.

Favor readable code over overengineering.

## 8. DEVELOPMENT PHASES

Work incrementally.

### PHASE 1 — Reference Analysis

Before writing the full implementation:

1. Inspect the reference directory.
2. List relevant image and video assets.
3. Identify the exact seven screen references.
4. Analyze pages 1–5 in detail.
5. Identify the shared visual design system.
6. Identify reusable UI components.
7. Identify the intended navigation flow.
8. Map available video assets to their corresponding screens.
9. Document unclear reference details.

Create:

- `docs/design-spec.md`
- `docs/page-map.md`
- `docs/asset-manifest.md`
- `docs/implementation-plan.md`

Include a page-by-page implementation checklist.

Do not invent screen contents that cannot be identified from the files.

### PHASE 2 — Flutter Foundation

1. Initialize the Flutter project if one does not already exist.
2. Set up dependencies.
3. Create project structure.
4. Implement application theme.
5. Implement common widgets.
6. Configure named routes.
7. Set up mock data.
8. Register required assets.
9. Implement an initial application shell.

### PHASE 3 — Screens 1–3

Implement screens 1 through 3 in order.

For each screen:

1. Analyze the individual reference.
2. Identify layout structure.
3. Extract or reconstruct required assets.
4. Implement reusable widgets.
5. Implement screen layout.
6. Add required interactions.
7. Compare with reference.
8. Fix visible layout mismatches.
9. Run basic validation.

Do not proceed blindly if critical visual details are missing.

### PHASE 4 — Screens 4–5

Use the same workflow.

Ensure that the five screens share:

- Consistent design tokens
- Navigation behavior
- Mock data
- App state
- UI component styling

Connect relevant interactions across screens.

### PHASE 5 — Screens 6–7 Placeholders

1. Identify the relevant videos.
2. Copy the required files into project assets.
3. Implement placeholder pages.
4. Integrate local video playback.
5. Handle initialization and playback errors.
6. Implement disposal and lifecycle handling.
7. Ensure navigation works.
8. Clearly distinguish video previews from interactive games.

### PHASE 6 — Integration & QA

Validate:

- Navigation between all seven screens
- Visual fidelity for screens 1–5
- Consistent mobile styling
- Mock journey interactions
- Achievement and reward state
- Video playback
- Back navigation
- Overflow and clipping
- Error-free asset loading
- Flutter analyze
- Flutter tests where relevant
- Successful demo build

Fix detected problems before marking the implementation complete.

## 9. DEVELOPMENT WORKFLOW RULES

Do not implement the entire application in one large operation.

Work in small, reviewable milestones.

After each phase:

1. Summarize files created or modified.
2. Explain what has been implemented.
3. List interactions that work.
4. Report validation results.
5. List known limitations.
6. Identify the next phase.

Update the implementation checklist.

Do not claim a screen is complete without comparing it against its reference.

Do not claim a command passed unless it was executed successfully.

Do not make unrelated code changes.

Avoid creating unnecessary files, features, or dependencies.

## 10. ACCEPTANCE CRITERIA

The initial prototype is considered complete when:

- Screens 1–5 are implemented using Flutter widgets.
- The screens closely follow the provided visual references.
- Screens 6–7 are accessible with video placeholders.
- Navigation works without dead ends.
- Important actions have meaningful simulated behavior.
- No backend or external operational API is required.
- The app can demonstrate the proposed railway customer journey.
- The Flutter project can run on the selected demo platform.
- No major visible UI overflows or broken assets remain.
- The implementation is structured for future enhancement.

## 11. FIRST TASK

Start with **PHASE 1 — Reference Analysis only**.

Inspect the files in:

`C:\Users\Miftah Rizky\OneDrive\Desktop\Insig\reference`

Analyze the visual references, identify screens 1–7, create the design specification and implementation plan, and report your findings.

Do not start implementing all application screens yet.

The goal of this first task is to establish an accurate implementation foundation before development begins.
