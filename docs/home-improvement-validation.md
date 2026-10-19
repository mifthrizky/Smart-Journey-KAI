# Home Fidelity Pass Validation

## Outcome

Page 1 received a focused fidelity pass against `reference/img/1_Home.png` and `reference/html/1_Home.html`. Header B and Banner B were selected after reviewing two polished 2D candidates for each location. The angular `_HomeSceneryPainter` and `_BannerPainter` implementations were removed.

## Improvements

- The header now uses a layered Yogyakarta/Nusantara raster panorama, a restrained contrast overlay, and a smooth clipped lower edge.
- The Jelajah banner now uses a wide train illustration aligned to the right with a left-side readability gradient.
- Greeting, buttons, banner title, `New` badge, description, and all interactive surfaces remain native Flutter.
- Header, Pay card, service icons, exploration badges, quick actions, banner height, and vertical gaps were compacted to better follow the reference proportions.
- Existing routes, Riverpod state, semantics, touch targets, and deterministic feedback remain unchanged.

## Validation coverage

- Asset-bundle checks for both selected PNG files.
- Overflow and artwork-presence checks at 360 x 800, 390 x 844, and 430 x 932.
- Deterministic Cart, Pay, and Intercity feedback.
- Existing Live Journey, Journey Assistant, and Jelajah navigation remains covered by the application and demo-flow tests.

## Accepted deviations

- The illustrations are newly generated project artwork rather than extracted pixels from the flattened reference.
- Material service icons and native circular achievement badges remain approximations of the bespoke reference icon set.
- Nunito remains the offline typeface, so wrapping and glyph metrics can differ slightly from the source design.
- Responsive cover cropping changes a small amount of peripheral scenery between viewports; primary landmarks and the train remain within the designed safe areas.
