# State: the chains for the rework

- Scripts are taken from a commit only, never from the working files: they are being rebuilt in this checkout. `tests/hosts.py`, `tests/paths*.py` and this folder are ours; `tests/test.py`, `tests/names.py`, README, CHANGELOG and the scripts are the builder's.
- Parts 1 and 2 of `brief.md` are done: `findings.md`. Reviewed twice by a separate agent; its findings are mended. The lead has accepted part 2; part 1 is not reported yet.
- At most 2 runs at once together with the builder's and the reviewer's, one while less than 1 GB is free. WSL first.

## In progress: the lead's orders on `64a584d` (single files, whole folders, new form of the state; clones and the wait by the log are not reworked yet)

1. 300 random orders on it in WSL, seeds of our own, not 77 (the builder's). Breaks, silence and another disk are among the steps. **Open.**
2. A new step: a host that falls silent at the Nth question and stays so until the program pauses. Run it over the chains of the silent groups; put back the fault of `unanswered`, or that of the counted lookup (`dc5cf62`), in a copy to see that it finds what the single silence cannot. **Open.**
3. Four places where the checks and the program differ (the builder holds the program to be right). Decide from the promises alone, and tell the lead where they do not decide. **Open.**
   a) "was moved away without need: lib/table.txt, tool.sh" after a kill, with an edited SKILL.md: the version is not known, so nobody can tell that these are older ones of the author's. Without the kill the check takes the same result.
   b) "login.txt … in nobody's way, and it has gone from claude": `claude old edited` beside a `far behind` shared copy, with an address. Its text is far from the version at hand in both places, so it is an old one that somebody has edited, and goes as a whole.
   c) "neither what it was nor ours, nor empty", with only an empty `.skill-refresher/` in the place after a second kill.
   d) "is not in the folder for temporary files as a whole", with `maker` -> `other` by address and a version that waits: a change of the source, where only the former skill's files go.
4. `wait broken off` used a folder in the way as its obstacle; such a folder moves now, so it needs another one. **To be checked: it is a real kill before SKILL.md since `a0b9b40`.**
5. An option that `tests/paths.py` does not know starts the whole table: let it say what it knows and end. **Open.**

The findings of 1 and 2 go into `findings.md` under the commit's name, worst first, each with the shortest chain that shows it; then report to the lead (parts 1 and 2 of the brief too).

## Later

- When the lead says that the wait by the site's own log is in: `BY_LOG = True` in `tests/paths.py`, group `config`.
- Then say of each of 15, 21, 26, 27, 36, 38, 45 to 48 in `work/second-version/paths/findings.md` whether it is gone.
- Our copies are in `%TEMP%\sr-silent` and, in WSL, `/tmp/sr-silent`: delete them at the end by name.
