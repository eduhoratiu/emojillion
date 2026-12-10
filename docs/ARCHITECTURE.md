# Emojillion - Architecture

Status: approved (2026-12-10). What the app does is in [PRODUCT.md](PRODUCT.md); the build steps are in [IMPLEMENTATION.md](IMPLEMENTATION.md).

The app is small: three screens, no persistence, no backend. The architecture is kept equally small: no layers, no services, no dependency injection.

## 1. Constraints

Emojillion is a university learning project whose goal is practice writing Flutter widgets (Stateless and Stateful). These constraints follow from that goal and apply to all code:

- Flutter (3.50, with Material from the `material_ui` package), targeting Android and web first.
- No state management packages. App state uses plain Stateless and Stateful widgets only.
- No ready-made emoji picker widget. The picker is written by hand.
- Platform packages, such as for sharing and keeping the screen awake, are allowed.

## 2. Packages

| Package | Version | Use |
|---|---|---|
| [`emojis`](https://pub.dev/packages/emojis) | ^3.3.0 | Emoji list with names and groups |
| [`share_plus`](https://pub.dev/packages/share_plus) | ^13.3.1 | System share sheet on Android, Web Share in the browser |
| [`wakelock_plus`](https://pub.dev/packages/wakelock_plus) | ^1.8.2 | Keep the screen awake on the rain screen |

Copying uses Flutter's own `Clipboard`; no package is needed.

## 3. Code layout

```
lib/
  main.dart              runApp only
  app.dart               EmojillionApp: MaterialApp, light and dark themes
  common/
    strings.dart         every text shown in the UI
  logic/
    emoji_catalog.dart   emoji list, groups, search and filter (pure Dart)
    count.dart           parse and validate the count, format "×1,000,000" (pure Dart)
    send.dart            build the text, share it, copy it, report failure
  screens/
    pick_screen.dart     Screen 1
    make_screen.dart     Screen 2
    rain_screen.dart     Screen 3
  rain/
    rain_drop.dart       one falling emoji: position, size, speed, spin
    rain_painter.dart    CustomPainter that draws all drops
test/
  logic/                 unit tests for the pure Dart files
  screens/               widget tests per screen
```

Everything in `logic/` is plain Dart with no widgets, so it is tested with fast unit tests.

## 4. Screens and state

| Screen | Widget type | State it owns |
|---|---|---|
| `PickScreen` | Stateful | Search text controller, selected group |
| `MakeScreen` | Stateful | Count text controller, the parsed count (or null when invalid) |
| `RainScreen` | Stateful, with a ticker | The drops, whether the rain is stopping, whether the count is revealed |

- **Navigation:** plain `Navigator.push` with `MaterialPageRoute`. Data goes forward through constructor parameters: `MakeScreen(emoji)` and `RainScreen(emoji, count)`. Nothing comes back, so no result passing is needed.
- **Keeping Screen 1's search and filter:** this needs no code. `PickScreen` stays mounted under the pushed routes, so its state survives.
- **No app-wide state.** The emoji catalog is a constant list built once from the package.

## 5. Emoji data

The `emojis` package (version 3.3.0 checked on 2026-12-07) provides:

- A list of all emojis, each with a name, a character, a group and a subgroup.
- Lookup by group, used for the filter chips.
- Keyword search, but only by exact whole keyword. The app therefore does its own substring search over names.
- Skin tone variants listed as separate emojis, with "skin tone" in the name, such as "OK hand: light skin tone" (checked on 2026-12-10). v1 hides them and shows base emojis only.

The package claims Unicode 18 support.

`emoji_catalog.dart` builds the app's list once: all emojis except the "Component" group. Search lowercases the query and checks whether the lowercased name contains it, then applies the group filter. With about 2,000 emojis, filtering on every keystroke is fast enough, so there is no debounce and no index.

## 6. Pick screen grid

`GridView.builder` with `SliverGridDelegateWithMaxCrossAxisExtent`, so the column count follows the screen width and only visible cells are built.

## 7. Rain rendering

The tuning values are single constants: the drop limit in `rain_screen.dart`, and the drop sizes and speed range in `rain_drop.dart`.

- The rain is one `CustomPainter` driven by a `Ticker` from the screen's state. Each frame moves the drops by the elapsed time and repaints through the painter's `repaint` listenable, without rebuilding widgets.
- At most about 200 drops are alive at once, whatever the count. A finished drop is respawned at the top while the rain runs. The reveal shows the real number. This keeps the animation smooth for a million.
- Each emoji is laid out once per size with a `TextPainter` and reused every frame; only position and rotation change.
- On the first tap, respawning stops. When the last drop has left the screen, the count reveal appears. The next tap pops the route.
- `WakelockPlus.enable()` in `initState`, `WakelockPlus.disable()` in `dispose`.

## 8. Sending

- The text is the emoji repeated `count` times, built with Dart's string repeat. There is no separator.
- **Send:** `SharePlus.instance.share(ShareParams(text: ...))`. On web, if sharing is unavailable, fall back to Copy.
- **share_plus on web** (13.3.1, checked in its source on 2026-12-10): when the browser cannot share, it opens a `mailto:` link with the whole text as the body by default, which is useless for a million emojis. The app turns this off with `mailToFallbackEnabled: false`, so the package throws instead and the app copies. A successful web share returns the status `unavailable`, so that status cannot be used to detect failure.
- **Copy:** `Clipboard.setData`, then a "Copied!" snack bar.
- Both run inside `try`/`catch`. Any failure shows the friendly "That's too many for sharing. Try a smaller number." snack bar.
- **Known risk:** Android passes shared text between apps through a channel limited to about 1 MB. A million 🍕 is about 4 MB, so sharing very large counts will most likely fail inside Android before WhatsApp ever sees it, possibly as a crash. The clipboard has the same limit. Behavior on web depends on the browser.
- **Test in the app:** share and copy 1,000,000 emojis on a real Android device once Screen 2 works (step 5 of IMPLEMENTATION.md). If the failure turns out to be a crash the app cannot catch, revisit the "no send cap" decision. The option considered was to share plain text up to a safe size and a `.txt` file above it, since files are not subject to the 1 MB limit.

## 9. Look and feel

- Material 3. `ColorScheme.fromSeed` with one bright accent seed, a light and a dark theme, and `ThemeMode.system`.
- The rain screen ignores the app theme and always paints a black background.

## 10. Quality

- `flutter_lints`, plus the `public_member_api_docs` lint. Private items get doc comments by convention.
- Code and doc comments are in Romanian, written for students: they explain the Dart and Flutter concepts the code uses, often by comparison with Java, JavaScript or Python. Test names and UI texts stay in English.
- Unit tests for `logic/`, widget tests for each screen, and a manual check of the rain and of sending on a real Android device and in Chrome.

## 11. Later features

- Recently used emojis need a storage package to be remembered across launches.

## 12. Decision log

| Decision | Choice | Reason |
|---|---|---|
| Picker | Built by hand on the `emojis` package | The course goal is practicing widgets |
| State | Stateful screens, data passed by constructor | Three screens with one-way data need nothing more |
| Navigation | `Navigator.push` | No deep links or URLs needed, even on web |
| Search | Own substring search over names | The package only matches whole keywords |
| Grid | Max cross-axis extent delegate | Adapts columns to width with no layout code |
| Rain | One `CustomPainter` with a ticker, about 200 drops | Smooth for any count, no widget rebuilds per frame |
| Sharing | `share_plus` | Standard, covers Android and web |
| Screen awake | `wakelock_plus` | Standard, covers Android and web |
