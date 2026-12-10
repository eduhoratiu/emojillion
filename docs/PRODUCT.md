# Emojillion - Product

Status: UI/UX agreed (2026-12-07).

This document describes what Emojillion does and why. How it is built is in [ARCHITECTURE.md](ARCHITECTURE.md).

## 1. Summary

Emojillion lets the user pick any emoji, choose how many copies they want (1 to 1,000,000), and then either show them as an animated emoji rain on the phone screen or send them as text through WhatsApp, email, social apps and so on.

The first platforms are Android and web.

## 2. Why and for whom

- **For the user at a party:** turn the phone toward a friend, let emojis rain down, stop the rain to reveal "×1,000,000 🍕", and get a laugh.
- **For the user in a chat:** drop a wall of emojis into a conversation without pasting them by hand.
- **For the course:** Emojillion is a university learning project. Its main goal is learning, not shipping fast.

### Honest assessment

As a pure party trick, a static screen full of emojis is thin. The fun comes from the animation and the punchline (the count reveal after the rain stops). Sending is the stronger everyday use.

## 3. Goals and non-goals

### Goals

- Browse, filter and search the full emoji list.
- Choose any count from 1 to 1,000,000.
- Show the emojis as a full-screen steady rain that ends with the count reveal.
- Send or copy the repeated emojis as plain text.
- Run on Android and web.

### Non-goals for v1

- Skin tone picker. Only default (yellow) emojis are shown. **Planned as a next feature.**
- Recently used emojis. **Candidate for later.**
- Any text in the sent message besides the emojis.
- Accounts, settings screen, history, iOS and desktop builds.

## 4. Quality requirements

- The rain screen must stay smooth, without stutter, whatever the count.
- The app never crashes because a count is too large to send or copy.

## 5. User flow

```
Screen 1: Pick ──tap emoji──> Screen 2: Make ──Show──> Screen 3: Rain
                                   │                       │
                                   ├──Send──> share sheet  tap: stop, reveal count
                                   └──Copy──> clipboard    tap again: back to Screen 2
```

The back arrow on Screen 2 returns to Screen 1 with the search text and the selected filter still in place.

## 6. Screens

### 6.1 Screen 1 - Pick (home)

```
┌────────────────────────┐
│ Emojillion             │
│ [🔍 Search emojis    ] │
│ (All)(😀)(🐶)(🍕)(⚽)…│
│ 😀 😃 😄 😁 😆 😅 🤣 │
│ 😂 🙂 🙃 😉 😊 😇 🥰 │
│ 😍 🤩 😘 😗 😚 😙 🥲 │
│ …                      │
└────────────────────────┘
```

- **Search box** at the top. It matches part of the emoji name, case-insensitive, so "piz" finds 🍕.
- **Group filter chips** in one horizontally scrollable row: "All" plus one chip per emoji group (Smileys & Emotion, People & Body, Animals & Nature, Food & Drink, Activities, Travel & Places, Objects, Symbols, Flags). The "Component" group (bare skin tone swatches, hair pieces) is hidden.
- Search and filter combine: "cat" with the Smileys chip on shows only the cat faces, not the animals.
- **Grid** of all matching emojis. The number of columns adapts to the screen width, so wide web screens show more emojis per row instead of larger ones.
- **Empty state:** "No emojis found" when nothing matches.
- Tapping an emoji opens Screen 2 directly. There is no separate "select" button.

### 6.2 Screen 2 - Make

```
┌────────────────────────┐
│ ←                      │
│           🍕           │
│         pizza          │
│ How many? [   100   ]  │
│ (10)(100)(1K)(1M)      │
│ [ 🌧 Show ]            │
│ [ Send ]  [ Copy ]     │
└────────────────────────┘
```

- The selected emoji, shown large, with its name.
- **Number field:** digits only, numeric keyboard on Android, valid range 1 to 1,000,000.
- **Quick-pick chips:** 10, 100, 1K, 1M. A chip fills the field.
- **Invalid input** (empty, 0, over 1,000,000) disables Show, Send and Copy and shows a short hint below the field.
- **Show** opens Screen 3.
- **Send:** on Android it opens the system share sheet, which lists WhatsApp, email, social apps and so on. On web it uses the browser's share feature where available, otherwise it copies.
- **Copy** puts the text on the clipboard and shows a brief "Copied!" message.

### 6.3 Screen 3 - Rain (show)

```
┌──────────────────────┐
│  🍕     🍕   🍕       │
│     🍕       🍕  🍕   │
│ 🍕   🍕  🍕     🍕    │
│    🍕     🍕    🍕    │
│                      │
│     tap to stop      │
└──────────────────────┘
```

- Full screen, always dark, with no app bar and no buttons.
- **Steady rain:** emojis fall from the top in a continuous loop, each with its own size, speed and spin. Chosen over a "pile-up" and a "confetti burst" variant, which were prototyped and compared.
- The rain looks the same for any count. The count itself is shown in the reveal.
- **Tap to stop:** new emojis stop appearing, the ones already falling leave the screen, and the count appears large in the middle, for example "×1,000,000 🍕".
- **Tap again** to return to Screen 2.
- The screen stays awake while Screen 3 is open.

## 7. Emojis offered

- All emojis of the current Unicode version, each with its name and group.
- Base emojis only, without skin tone variants (see non-goals).
- The newest emojis show as empty boxes on devices and browsers that don't support them yet. That is expected, not an app bug.

## 8. Sending

- Send and Copy always pass the **full** text, including for 1,000,000. The app does not cap the count.
- When sharing or copying fails, the app shows a friendly message such as "That's too many for sharing. Try a smaller number." instead of crashing.

## 9. Look and feel

- One bright accent color, following the system light or dark mode.
- The emojis provide the color, so the rest of the UI stays plain.
- The rain screen is always dark so the emojis stand out.

## 10. Decision log

| Decision | Choice | Reason |
|---|---|---|
| Show style | Steady rain, tap to stop and reveal the count | User's pick after comparing three live prototypes |
| Maximum count | 1,000,000 | The app's name and the "million" joke |
| Send cap | None, send the full count | User's choice. See the sending risk in ARCHITECTURE.md |
| Message text | Emojis only | Keeps it a pure wall of emojis |
| Home screen | Full emoji grid with search and filters | User's choice. Count and actions move to Screen 2 |
| Skin tones | Default yellow only | Keeps v1 small. Planned for the next version |
| Recently used | Dropped | Keeps v1 small. Candidate for later |
