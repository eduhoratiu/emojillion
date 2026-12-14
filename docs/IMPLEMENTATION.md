# Emojillion - Implementation

The steps to build the app described in [PRODUCT.md](PRODUCT.md) with the architecture in [ARCHITECTURE.md](ARCHITECTURE.md). Each step ends with a check; finish it before starting the next step. Run `flutter analyze` and `flutter test` at the end of every step.

## Status (2026-12-10)

Steps 1 to 6 are built and committed. `flutter analyze` is clean, all 30 tests pass and `flutter build web` succeeds.

Not yet checked, because no Android device was connected while building:

- The app on a real Android device at all.
- Step 4: the grid column count in a wide browser window and on a phone.
- Step 5: Send and Copy with 1,000,000 on Android and in Chrome. Record the result in section 8 of ARCHITECTURE.md; if the app crashes, decide between a send cap and the `.txt` file fallback.
- Step 6: smooth rain with 1,000,000 (performance overlay), the speed, the screen staying awake, and the full-screen mode on Android.

Next: those checks, then step 7.

Update (2026-12-14): the app now builds and runs on the Android emulator, so the checks above can run there; only the smoothness of the rain still needs a real phone. Version 0.1.0 was built as a release APK for a first GitHub pre-release, ahead of step 7. The remaining work is tracked in [issues/](issues/): run-the-on-device-checks and finish-the-final-pass.

## Step 1 - Project setup

1. Add the packages: `flutter pub add emojis share_plus wakelock_plus`.
2. Add the `public_member_api_docs` lint to `analysis_options.yaml`.
3. Replace the counter template: `main.dart` only calls `runApp(const EmojillionApp())`; `app.dart` holds `EmojillionApp` with the light and dark themes (section 9 of ARCHITECTURE.md) and a placeholder home screen.
4. Delete the template's counter test and add a smoke test that pumps `EmojillionApp`.
5. Set the app name to "Emojillion" in the Android manifest label, in `web/index.html` and in `web/manifest.json`.

**Check:** the app starts on an Android device and in Chrome, showing the placeholder.

## Step 2 - Emoji catalog

1. Write `logic/emoji_catalog.dart`: the app's emoji list (all emojis except the "Component" group), the ordered list of groups for the chips, and a function that filters by query and group.
2. Unit tests: "piz" finds 🍕; search ignores case; "cat" with the Smileys group shows only the cat faces; the "Component" group never appears; an unknown query returns an empty list.

**Check:** the tests pass.

## Step 3 - Count logic

1. Write `logic/count.dart`: parse the field text to a count, returning null for empty, 0 or over 1,000,000; and format a count for the reveal with thousands separators ("×1,000,000").
2. Unit tests for the valid range, both limits, empty input and the formatting.

**Check:** the tests pass.

## Step 4 - Screen 1, Pick

1. Build `PickScreen` as described in section 6.1 of PRODUCT.md: search field, horizontally scrollable group chips with "All" first, emoji grid and empty state.
2. Make it the app's home screen. Tapping an emoji pushes `MakeScreen` (a placeholder until step 5).
3. Widget tests: typing filters the grid; a chip filters the grid; no match shows "No emojis found"; tapping an emoji opens Screen 2.

**Check:** the tests pass; on a phone and in a wide browser window the grid shows more columns when it is wider; after going back from Screen 2 the search and filter are still in place.

## Step 5 - Screen 2, Make

1. Write `logic/send.dart`: a function that builds the text from an emoji and a count, a `share` function and a `copy` function. Both catch every exception and report success or failure to the caller. On web, sharing falls back to copying when the browser cannot share.
2. Build `MakeScreen` as described in section 6.2 of PRODUCT.md: large emoji and name, number field with digits only and the numeric keyboard, quick-pick chips, hint for invalid input, and the Show, Send and Copy buttons.
3. Wire Send and Copy to `logic/send.dart`, with the "Copied!" and failure snack bars.
4. Show pushes `RainScreen` (a placeholder until step 6).
5. Widget tests: a chip fills the field; invalid input disables the three buttons and shows the hint; valid input enables them.

**Check:** the tests pass; Send and Copy work on Android and in Chrome, including with 1,000,000. Record what happens with 1,000,000 in section 8 of ARCHITECTURE.md. If the app crashes and the crash cannot be caught, decide with the user between a send cap and the `.txt` file fallback.

## Step 6 - Screen 3, Rain

1. Write `rain/rain_drop.dart`: a drop with a position, size, speed and spin, a way to create a random drop at the top, and a way to advance it by elapsed time.
2. Write `rain/rain_painter.dart`: draws every drop with a cached `TextPainter` per size, rotated by its spin.
3. Build `RainScreen` as described in section 6.3 of PRODUCT.md and section 7 of ARCHITECTURE.md: black background, ticker-driven drops, "tap to stop" hint, stop and reveal, tap again to go back, wakelock on and off.
4. Unit tests for `RainDrop` movement. Widget test: the first tap stops the rain, and after the drops are gone the count is shown; the second tap returns to Screen 2.

**Check:** the tests pass; the rain runs smoothly with 1,000,000 on a real Android device (check with the Flutter DevTools performance overlay) and in Chrome; the screen does not turn off during the rain.

## Step 7 - Final pass

1. Check both light and dark mode on every screen.
2. Check all product flows from PRODUCT.md once more on Android and in Chrome.
3. Build the release versions: `flutter build apk` and `flutter build web`.

**Check:** both builds succeed, and every goal in section 3 of PRODUCT.md works.
