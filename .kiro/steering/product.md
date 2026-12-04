---
inclusion: always
---

# Product: Party, Find Me

Party, Find Me helps a group of friends find each other in a crowded venue
(club, festival, concert), where GPS is weak, it's loud, and "I'm by the bar"
isn't enough.

## Core flow
1. Enter a name (no account, no password). "Remember me" is optional.
2. Start a group (six-character code, e.g. `SW6DAQ`) or join one (demo code `PARTY1`).
3. Pick a friend or the meeting point, then find them with one of three tabs:
   - **Map**: OpenStreetMap plus the venue floor plan, walkway routes across
     floors (Ground, Mezzanine), distance, time and turn-by-turn directions.
   - **Radar**: everyone at once; the top is the way you're facing.
   - **Find**: arrow, rings that fill in as you get closer, warmer/colder.

## Other features
Meeting point (drop pin), quick messages to one friend or everyone, pause
sharing (15 min, 1 hour, until turned back on), alerts (friend within
10/25/50 m, someone leaves or returns, someone reaches the meeting point),
and a group page with the code, members and settings.

## Honesty rules
- This is a **preview**: friends, GPS, compass and the venue are simulated.
  Any UI or copy that could be mistaken for live data must say "simulated".
- Never show an invite link that can't be opened (on Android the base URL is
  `file://`; show the code only unless `INVITE_BASE_URL` is set).

## Design principles
- Usable one-handed in a dark, loud room: big targets, short text, high contrast.
- Must fit short phones (Pixel 2, 1080x1920 at 420 dpi) without overflow.
- Calm palette: sage, navy, beige, clay, lavender on #F8F7F0. No bright neon.
- Plain wording: "Sam is on Mezzanine", "Turn right at Foyer in 5 m".
