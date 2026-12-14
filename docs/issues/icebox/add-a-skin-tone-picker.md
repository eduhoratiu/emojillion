# Add a skin tone picker

## Overview

**2026-12-14**

Let the user choose a skin tone for the emojis that have one. Version 1 shows only the default yellow emojis, a non-goal in section 3 of [PRODUCT.md](../../PRODUCT.md) that is marked as the planned next feature.

The `emojis` package lists skin tone variants as separate emojis rather than as variants of a base emoji (found while building step 2), so the picker has to group them itself.
