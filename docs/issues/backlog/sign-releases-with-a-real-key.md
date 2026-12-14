# Sign releases with a real key

## Overview

**2026-12-14**

The 0.x test releases are signed with the debug key from the PC they were built on, which the Flutter template sets up for release builds. Android installs an update only when it is signed with the same key as the installed app. So once a real key is used, or a release is built on another computer, testers must uninstall the old version first. That costs them nothing for now, because the app saves no data.

Before sharing the app more widely, follow the signing steps of the Flutter Android deployment guide (https://docs.flutter.dev/deployment/android): create an upload keystore, add `android/key.properties`, and use the release signing config in `android/app/build.gradle.kts`. Keep the keystore and its passwords outside the repo, with a backup; `.gitignore` already excludes `key.properties` and keystore files. Say in that version's release notes that testers have to uninstall the old version.
