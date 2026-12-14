# Run the on-device checks

## Overview

**2026-12-14**

Steps 4 to 6 were built without an Android device, so the checks that need one are still open. The list is in the status section of [IMPLEMENTATION.md](../../IMPLEMENTATION.md): the grid columns on a phone and in a wide browser window, Send and Copy with 1,000,000, smooth rain with 1,000,000, the screen staying awake, and full-screen mode.

The Android emulator works since 2026-12-14, after Kotlin incremental builds were turned off, so most of these can run there now. The smoothness of the rain should still be confirmed on a real phone, because an emulator says little about real performance.

What happens when sending 1,000,000 goes in section 8 of [ARCHITECTURE.md](../../ARCHITECTURE.md). If the app crashes, step 5 says to choose between a send cap and a `.txt` file fallback.
