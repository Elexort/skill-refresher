# State: the chains for the rework

- Scripts are taken from a commit only (`7d1ce09` for parts 1 and 2), never from the working files: they are being rebuilt in this checkout. `tests/hosts.py`, `tests/paths*.py` and this folder are ours; commit them soon and in small steps. `tests/test.py`, `tests/names.py`, README, CHANGELOG and the scripts are the builder's.
- Part 2 is built and run in Linux: `findings.md`. A sample on Windows runs, one at a time: `%TEMP%/sr-silent/win.log`, its mark is EXIT; its result goes into `findings.md`.
- Part 1 is in progress: the checks follow part 5 of `../plan.md` with the lead's answers at the end of `../brief.md`. To show: today's version loses an edited file at an ordinary update and the check names it; chains that the rework does not touch are as before.
- Then one report on both parts (with a line for `docs/testing.md`); then the lead names a commit for part 3.
- At most 2 runs at once together with the builder's suite, WSL first; one while less than 1 GB is free.
- To the lead before the end only if something of the person's is lost because a host was silent.
- Copies, to be deleted at the end by these names: `%TEMP%/sr-silent`, in WSL `/tmp/sr-silent`.
