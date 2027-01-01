# `--for-all`, and the new text of our own skill

Given by the lead on 1 January 2027. Branch `for-all`, worktree `~/source/repos/skr-for-all`, cut from `next` (0.8.1, whole, not in `main` yet).

## What, and what for

The developer's word: **`--all` means all skills, in every command; "into all programs" is `--for-all`.** Today `--all` means skills after `enable` and `disable`, and programs after `install`. Agents have to be told
of the double meaning, and `install` from a collection, which comes later, needs `--all` for its skills (`work/way-back-and-collections/design.md`). It has to change before an author copies our command into a page.

With it goes the new text of our own skill for agents, which was written for `--for-all`, measured and accepted: `work/critics/own-skill/SKILL.md`.

## To do

1. **Both scripts.** `install ADDRESS --for-all` does what `install ADDRESS --all` does today. Places: `parse` and the two lines after it that look at `to_all`, `install`, `usage`, the answer that lists the programs ("To install it into all of
   them write … in place of the names"), the refusal without a terminal ("For a new one: …"), and the same in the twin.
2. **`skills/skill-refresher/SKILL.md`**: word for word the text of `work/critics/own-skill/SKILL.md`; delete the latter. Change nothing in it. If it does not agree with what the program does, say so in the report.
3. **`README.md`** and its Russian twin `work/release/readme/readme-ru.md`: the flag, wherever it belongs to `install` or means programs. Nothing else there.
4. **`docs/commands.md`**: the flag; one line on what `--all` and `--for-all` mean in every command, and why `install` with `--all` still answers as below.
5. **Tests**: `tests/test.py`, `tests/paths_folders.py`, `tests/real.py`, `docs/testing.md`, and what measures antiviruses in `tests/guards/` (by hand; not to be started).
6. **The measuring of our skill's text gets a lasting place**, because three later changes need it: move `work/critics/own-skill/situations.md` and `trial/*.py` to `tests/skill/` (`git mv`), adapt the paths in them so that the text measured is `skills/skill-refresher/SKILL.md` and
   another one can be named beside it; `trial/texts/present.md` goes (git has it). Into `docs/testing.md` a short section: when to measure (whenever the text changes), how (from the head of `make.py` and the end of `report.md`), the numbers of 1 January 2027 that the next text is to be held
   against, and what was tried without and did harm. `report.md` and the rest stay in `work/`; they go when the item `critics` is closed. One line on `tests/skill/` in `ARCHITECTURE.md` beside `guards/`.

## Decided

- **`install ADDRESS --all` is not an error.** It means "all skills at this address", which today is the one that is there. It names no program, so without programs it goes exactly as `install ADDRESS`: the answer lists the programs and says `--for-all` (in a terminal: the question).
  With programs named it goes into these and no others. Reason: texts of 0.8.0, our former skill among them, still say `--all`, and a mere usage would help nobody. It is not in `usage`, README or the skill: nobody is told of it until collections come.
- `--for-all` goes with `install` only. After any other command it is a mistake in writing as before (usage, 2, nothing changed). With names of programs beside it, as `--all` today: all.
- The version and `CHANGELOG.md` stay as they are: the lead sets them when the branch is merged.
- No other behaviour changes, no other text.

## Where it is easy to go wrong

- **README's commands on `main`**: `tests/real.py` runs them as they stand in README, and the script on `main` answers, which does not know `--for-all` before this is pushed there. There is a skip for a command that `main` does not know yet, but it goes by other words: look at what 0.8.0 really prints for an
  unknown flag. The skip must be printed, and must end by itself once `main` has it: no name of a branch, no version in it.
- **Words that must not come back**: the test that looks for our former words in the scripts, README and the skill (search `the former words for enabled`) is the place for `install … --all`, with its own proof that it finds it.
- In `tests/paths_folders.py` the model of what is expected reads the arguments (`'--all' in args`): for `install` it has to read the new flag, for `enable` and `disable` the old one.
- `enable --all` must go on working in both scripts, and so must a call from an older task or starter.
- The `.ps1` stays ASCII, no line over 160 letters but texts to people.

New tests at least for: `install PAGE --all` without a terminal (the same answer as without it, 1, nothing installed); with a terminal (the question); with a program (only there); `--for-all` after `enable`, `enable --all`, `disable`, `status` (refused, nothing changed).

## How to work here

- `local/` is not in git. Copy `fast.py`, `on-copy.py`, `test-in-wsl.sh`, `bash-3.2` and `original-awk` from `~/source/repos/skilldir-refresh/local/` into `local/` of your worktree, and set `src=` in the copy of `test-in-wsl.sh` to your worktree. How they are used: `CLAUDE.local.md` there.
- **A pause**: while `~/source/repos/skilldir-refresh/local/quiet` exists, run nothing here but `sh -n` and `tests/names.py`: another session measures. It goes at about 17:20; wait for that in a loop. After that at most 5 processes at a time in all; fourteen others belong to the critics.
- Never start the program with the real home folder; no `--real` or `--only-real` on Windows here (`CLAUDE.local.md`).
- Checks before the report: single scenarios while you work; then, once, the whole suite on Windows (`--together 4`, in the background, about half an hour), then in WSL with its own shell and with `bash-3.2` and `original-awk` (`--together 5`, one after the other); the groups of chains that `install` is in; GitHub's run of your branch (push it once it is whole).
  If you change something after that, run again what it touches.
- Review by another agent on your own model before the report. Commit by name, push only your branch.

## Ask before

Anything that changes another behaviour or another text to people, or if the skill's text turns out not to agree with the program.

## The report

As in the common rules. Besides: what a person and an agent now see after `install PAGE --all` (the whole answer, from a run), and what `tests/real.py` printed for the skipped command.
