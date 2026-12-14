# Share the rain animation with other apps

## Overview

**2026-12-14**

Let the user send the rain from the Show screen, not just the emojis as text, to WhatsApp, Instagram, Telegram and other apps. The rain and its punchline, the count reveal ("×1,000,000 🍕"), are the fun part of the app (see "Honest assessment" in [PRODUCT.md](../../PRODUCT.md)), but today only the text can leave the phone.

### Initial research

- **What the apps accept.** A short MP4 video is the one format every target takes through the normal Android share sheet. Instagram's feed sharing accepts MP4 of 3 seconds to 10 minutes and GIF images; its Reels intent wants 3 to 60 seconds of H.264 at 1080p. How WhatsApp treats a shared GIF was not verified.
- **GIFs are unreliable.** At least one app (Telegram) shows a GIF as a still picture when it arrives with an image MIME type, and GIPHY converts GIFs to MP4 before sharing them to Instagram.
- **Sending a file is already possible.** `share_plus`, which the app uses for text, also shares files (`ShareParams` with `files`). On web it uses the Web Share API and otherwise downloads the file.
- **The rain can be rendered offline.** The rain is drawn by our own painter, so the app can paint frames at a fixed time step into images without showing them, instead of recording the screen. A video would always be smooth and could end with the count reveal.
- **Video encoding needs a plugin.** The well-known `ffmpeg_kit_flutter` is retired and its prebuilt binaries are gone; the forks are large. Smaller plugins wrap Android's hardware encoder (MediaCodec) and take raw frames: `flutter_quick_video_encoder`, `video_encoder_plus` (Android 8+, still 0.x) and `video_frames` (Android 7+). Their maintenance and APIs were not checked in detail.

### Options

1. **Render an MP4 on the device and share it.** Paint a few seconds of rain plus the reveal frame by frame, encode with a MediaCodec plugin, share the file. Works with every target app and keeps the punchline. Costs a native plugin and an architecture change, and covers Android only; web would need a separate path or keep text only.
2. **Render an animated GIF in pure Dart** (the `image` package) and share it. Works on Android and web with no native code, but encoding is slow, files are large, colours are limited to 256, and apps handle GIFs inconsistently.
3. **Share a link to the web app that replays the rain**, for example with the emoji and count in the URL. Very little code if the web build is hosted, and the recipient sees the real animation. But the chat only shows a link preview, Instagram posts can't carry links, and it needs hosting plus URL handling.
4. **Suggest the system screen recorder.** No code, but clumsy for the user, and the result depends on the phone.

### Proposal

Option 1 for Android, keeping text sending as it is. It is the only option that lands as a real video in every target app, including Instagram. Option 3 is a cheap follow-up once the web app is hosted. Adding a native plugin changes the architecture, so record the decision in [ARCHITECTURE.md](../../ARCHITECTURE.md) before building it.

### Open questions

- Length and size of the video: for example 5 seconds of rain plus 2 seconds of reveal, at 720 × 1280.
- Whether the video carries a small "Made with Emojillion" mark.
- What the Send button offers: a choice between text and video, or a separate button.
- Which encoder plugin, after checking how actively each is maintained.

### Sources

- [Instagram: sharing to feed](https://developers.facebook.com/docs/instagram-platform/sharing-to-feed) and [sharing to Reels from Android](https://developers.facebook.com/docs/android/sharing-to-reels-instagram)
- [Telegram bug report on GIFs arriving as still images](https://bugs.telegram.org/c/20218)
- [FFmpegKit retirement notice](https://raw.githubusercontent.com/arthenica/ffmpeg-kit/main/README.md)
- [flutter_quick_video_encoder](https://pub.dev/packages/flutter_quick_video_encoder), [video_encoder_plus](https://pub.dev/packages/video_encoder_plus), [video_frames](https://pub.dev/packages/video_frames)
- [share_plus README](https://github.com/fluttercommunity/plus_plugins/blob/main/packages/share_plus/share_plus/README.md)
