# View: architecture (letter A) → `work/critics/architecture.md`

Read both scripts whole, the tests (`tests/*.py`: `test.py` at least its means and a good part of the scenarios), `ARCHITECTURE.md` and the documents in `docs/` that belong to what you read.

- How well does the structure carry what the program does? Which mechanisms of `ARCHITECTURE.md` are followed everywhere, which are passed by somewhere, which exist twice? Are there mechanisms that are not written down?
- What is more complicated than the task needs? For each such place: what would a simpler form look like, what would it lose, how many lines would go? And where is something simpler than it should be?
- Where is a change risky, and why: functions with many states, order that matters and is not said, values handed on by global variables, things that have to be changed in several places at once.
- Dead code, doubled code, constants and texts that stand twice, comments that do not agree with the code.
- The two scripts are kept alike by hand. How well does that hold in the structure (not in behaviour, somebody else compares that), and what does it cost?
- The tests: what makes them slow, what brittle, what hard to read or to extend; how long are the longest scenarios (`local/critics/logs/suite-windows.log` and `suite-wsl.log` hold a whole run with the seconds of each; they may still be growing when you look), and what are they spent on?
- Three things come next: going back to the version before the last update (a command and a row in the menu; the version left is not installed again, the next one is); choosing from a collection at `install`, or taking all of it; offering the skill for agents once a month (in the dialogue as a question, to an agent as a line). For each: which functions, state keys, texts and tests would it touch, what in today's structure helps, what stands in the way, and what would better be put in order before?

What you take for a fault in behaviour while you read, try it before you write it down, in a made-up home.
