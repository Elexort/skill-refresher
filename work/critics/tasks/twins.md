# View: the twins (letter W) → `work/critics/twins.md`

The two scripts promise to do the same. Put them into the same states, give them the same commands, and compare: answers, files and folders afterwards, the program's state files, exit codes, the questions of the dialogue and their rows, the questions put to the hosts (`t.world` keeps them: look in `tests/hosts.py`).

- One script of yours that plays a list of scenes and writes for each all that is compared into a file (JSON), run on Windows and in WSL from the same copy; then a second one that holds the two files against each other, after evening out what has to differ (paths, separators, the spelling of commands to be copied, times). As many scenes as can be had: every command in every kind of state, refusals, errors, several skills, clones, links, other programs, moved files, waiting versions, other hosts, no answers, damaged state files, odd names and letters, `--help`, wrong arguments. Dialogue scenes too (`h.talk`).
- `tests/paths.py --compare` does the same for chains on a skill's folder: run a fair part of the groups on both systems (with `--out`) and compare. Windows is five times slower: choose the groups so that it stays within an hour or so, run the rest as `--random` with one seed on both.
- Also by reading, function by function beside each other (they stand in about the same order): conditions, limits, numbers, order of steps, what counts as no answer, sorting, comparing with or without case, what happens when a tool is missing.

For each difference: what it is, on which side it is right, whether a reason is written down (`ONLY_SH`, `ONLY_PS` in `tests/test.py`, a comment, `docs/`), and whether somebody who has both systems would notice. One thing with one cause is one finding.
