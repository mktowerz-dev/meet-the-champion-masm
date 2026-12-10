# Meet the Champion

A choose-your-path chess story written in x86 assembly (MASM + Irvine32).

You're a 1450-rated player at a "Meet the Champion" event. Win two blitz games in a row
and you earn a game against Magnus Carlsen. Lose once and you're out.

**Demo video:** [Watch on YouTube](https://youtu.be/dH4VjebGnrA)

## How it plays

- **43 story boxes.** Each screen gives you numbered choices.
- **The clock matters.** Every game starts with 5:00, and every choice costs time
  (5s, 10s, 30s or 90s). Overthink simple moves and your flag falls.
- **Preparation pays off.** Visiting the analysis room before a round unlocks better
  options in that game. Your friend Jordan gives tips on how much time to save.
- **Locked doors.** Room B and the VIP room check how many wins you have.
- **Multiple endings.** You can get knocked out in Round 1 or 2, run out of time, lose
  quickly to Magnus, make him fight for it, or earn his respect (the best ending).

| Opponent | Rating | Style |
|---|---|---|
| Theo Lang | 1600 | Plays instantly and wins on time |
| Victoria Marsh | 1850 | Slow, sets a trap with a "free" pawn |
| Magnus Carlsen | 2800+ | Trades into endgames and squeezes |

## How the code works

- Each box is its own `PROC` (`box1f` to `box43f`) that shows the text, reads a choice
  and subtracts time from the clock. The choice comes back in `eax`.
- `main` holds the story map: each `BoxN:` label calls its PROC, then uses `cmp`/`je`
  chains to jump to the next box.
- Check boxes (10, 17, 23, 33) don't ask for a choice. `main` compares `myTime` or a flag
  (`sawTrap`, `studiedMagnus`) to decide where the story goes.
- `GetChoice` validates input: anything that isn't a number in range redraws the screen.

## Running it

Requires Visual Studio with MASM and the **Irvine32 library** (from Kip Irvine's
*Assembly Language for x86 Processors*). The library isn't included in this repo.

1. Set up a Visual Studio project configured for Irvine32.
2. Add `main.asm` to the project.
3. Build and run (Ctrl+F5).

## Author

Miguel Torrez · COSC 2425 Computer Organization · South Texas College · Fall 2026
