# When a file that comes with the skill has been edited

Every order of events with such a file ("the config", `config.json`), each one really run. NUMBER rows, on commit 6fe3301, in Linux (WSL, git 2.47); every third of them on Windows (git 2.50) too, on feb0b1b, the commit before it: the same in every row; and 15 with an unknown version on 6fe3301. Made by `tests/paths.py`; what is odd is explained in `findings.md`, "see 48" is its number 48.

**How it was tried.** A skill in a made-up home folder and a stand-in for GitHub with real git repositories and a clock that can be moved. Each version of the author's changes `SKILL.md`, `tool.sh` and `lib/table.txt`, brings `lib/part<number>.txt` and takes the one before away,
so that anything left over is seen. Version 1 is what lies there at the start, and it is old enough to be installed at once.

**How to read a row.** Events stand in their order; what the program was told to do, or did by itself on the day, is after its cause. "What the program did", "In the folder afterwards" and "What it said" are of the last event only.
- **turned on**: `add`, by the skill's address for an ordinary folder, by its name for a clone, where nothing else is said. "Its days pass": the version is seen on the first day and is due two days later. "Five days pass": the program is not on yet.
- "What it said" is the answer to the command, or, after a day, what `status` says.
- "Put files right": no other version, but files were put back to what the version has.

**As promised?** Held against `README.md` and the newest decisions (`third-round/brief.md`, parts 3, 4 and 6), not against the code. "Yes, but": by the rules, and still a surprise.

**How it is known that no chain is missing.** All orders of up to five events of the plain kind (turned on; edited; taken back; a version that leaves the config alone, or changes it; seen; due), and every kind of edit with every kind of version before and after turning on, and longer
chains where one event prepares another: some 1,400 chains in all. For each, the lines of the script that it goes through were written down, on 1daf174, and anew on 5b3762f for the 370 with clones that the changes since then touch. A chain has a row if one of its steps goes other lines, or ends otherwise, than every step
of a shorter chain. Orders of six events, 1,300 of them, tried once on 7d30a8f, gave nothing new. A few rows need no edit at all: faults that were found on the way.
Since then an edited file is looked at by itself, also in an ordinary folder; for this some fifty chains were added by thought (two folders at different versions, a file of the person's own over several versions, one left empty by a power-off, off and on again). The lines were not counted again since.

**Without rows of their own,** because they went the same way as an ordinary clone: a clone with Windows line ends, one of the last commit only (`--depth 1`), one on no branch, an edit with `git add` and no commit.
