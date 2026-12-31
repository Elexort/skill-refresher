# The next question in the place of the last one

The developer asked whether what the program prints can be replaced in place, "so that it does not run on like a log", without touching what others have
printed (forty-first answer, `work/second-version/menu/developer.md`). Tried on a copy of both scripts at `003309d`, 31 December 2026: `trial.patch`, some 20
lines in each. Whether it is done, and when, the developer decides.

**How the trial works.** All that the dialogue writes since the last thing that stays is counted in lines: where a text is broken to the width of the window
(`show`, `Write-Out`), and where an answer is read. The next question, or a text that stays (`tell`: "Done. …"), goes up by so many lines and clears what is
below. So an answered question stays while the program works, and is replaced at once by what follows. sh: `ESC[nA`, `ESC[J`; PowerShell: the console's own
`SetCursorPosition` and blanks, so nothing depends on escape sequences there.

**What it showed.** The same screens on Windows (a hidden console) and Linux (`look.py`, a small stand-in for a terminal). Enabling one skill, five
questions, 110 columns: 15 lines are left on the screen, 50 today. Twelve foreign lines above stay whole, with going back and forth, wrong answers, help, a
window of 60 and 80 columns, and a list longer than the window.

**Its bounds.** What has scrolled out of the window cannot be erased: the beginning of a long list stays above. If the width of the window has changed since
the question was shown, nothing is erased, for then the count is wrong and might reach foreign lines. `TERM=dumb`: nothing is erased, all goes on as today; the
tests that read the texts of the dialogue can run so. A line of input that fills the window to its very edge is counted one line short: then a line of ours
stays, never is one of somebody else's lost. A screen of its own, as `less` has it, is no good here: it cannot be scrolled back, and long lists are to be
seen whole.

**What the trial does not do yet**
- `?`: the help and the question inside it. The help has to stay until the answer; the trial erases it, and loses count of the question around it.
- What is written past `tell` and is to stay: `show < "$T/told_then"`.
- Exit at the list: the list should go too, so that the results are the last thing on the screen. After a Ctrl+C the question stays.
- "It fits: …" goes with the question, for the next one names the source anyway.
- The harness for Windows answers a question only if it stands in another line than the last one: corrected in the patch.
- A check that foreign lines above stay, in both; the emulator for Linux goes from `look.py` into `tests/terminal.py`.

**The row "Nowhere else"** in the question about programs: while updates are being enabled it goes on to the days; for a skill (or several) that is enabled
already it does the same as "back". Proposed: not shown there, and elsewhere called "Nowhere else, just enable updates".
