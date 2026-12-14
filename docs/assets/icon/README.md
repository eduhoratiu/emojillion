# App icon

The icon shows emojis raining down a night sky, like the app's rain screen. It is concept A of the three in `concepts/`, chosen on 2026-12-14.

## Folders

- `concepts/` - the three proposals (A. Downpour, B. Mosaic, C. Echo) and `preview.html`, which shows each one cropped like Android launchers do and at home-screen size.
- `source/` - the icon as drawn: `icon.svg` with its indigo background, and `foreground.svg`, the same drawing on a transparent background for the Android adaptive icon. Both use the full 108 dp adaptive icon canvas; launchers show the central 72 dp.
- `export/` - the PNGs that `flutter_launcher_icons` reads. Do not edit them by hand.
- `tools/` - `export_icon.ps1` renders `source/` to `export/`; `make_mosaic.py` generates concept B.

## Changing the icon

1. Edit `source/icon.svg` and make the same change in `source/foreground.svg`. If the background colour changes, also change it in `pubspec.yaml`.
2. Run `pwsh docs/assets/icon/tools/export_icon.ps1` (needs Google Chrome and ImageMagick).
3. Run `dart run flutter_launcher_icons` from the project root. It writes the Android icons and the web icons, using the settings in `pubspec.yaml`.
