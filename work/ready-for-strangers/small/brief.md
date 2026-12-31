# Brief: the small things of 0.8.0

Part of the item `ready-for-strangers` in `ROADMAP.md`: somebody who does not know us relies on the program for a year and never looks at it. When they do look, by `status`, it has to tell them
what is about to change and what has gone wrong.

## Where

Both scripts and `tests/`, in this checkout, on the branch `ready-for-strangers`, from `186dfc3` on. They are yours while you work. I work beside you on `STATE.md`, `ROADMAP.md`, `ARCHITECTURE.md`,
`docs/` and `work/`; another agent adds `tests/picture.py` and `.github/interactive-mode.svg`, nothing else. Commit your own files by name, do not push. GitHub is testing `186dfc3` right now; if it finds a fault
in the last piece (the dialogue in one place) I write to you, and you mend it.

Changed since you were given `ARCHITECTURE.md`: nothing that concerns you.

## What

1. **`status` says when a new version of the program itself waits**, in its last line, beside the version: until when, and where to see what has changed. The link is one fixed address, the history of the script on
   the main branch: `https://github.com/Elexort/skill-refresher/commits/main/skill-refresher.sh` (`.ps1` on Windows). Why: whoever breaks into this repository has code of theirs on every user's computer two days later, and this is the
   only place where a person can look before that. Ask no host for it: what the daily runs have noted in `.program/state` (`waiting`, `seen`, `refused`) has to do. No new keys. If the latest one was refused, because it is
   broken or older, say that there instead. The words are those that a skill gets (`outcome`), or as near to them as it makes sense. Only `status`, not the dialogue.
2. **`status` remarks on a last check more than a week ago**, for each skill, and says what helps. See first what it says in such a state already: an error of the last start, a task that is disabled or gone. The remark has
   to add to that, not to repeat or contradict it. `enable <skill>` should check at once and make the task anew; make sure, then name it.
3. **`install <address>` without programs, for a skill that its author has deleted,** refuses at once, with the reason it gives today. Today it lists the programs first, or asks a person where to install it, and refuses only
   after the answer.
4. **"No skills were found in the folders of known programs…"** says as well that only the folders in the home folder are looked at, not those of single projects.
5. **The program's own renewal from the real repository** in `tests/real.py`, so on GitHub's machines (`--real`): a copy with a lower `VERSION` and a wait of 0 days, both set in the copy as `patched` does it, has to put the script
   that is on `main` in its own place by its daily run, byte for byte. Where GitHub refuses, `skip`, as elsewhere there. Correct "Not covered" in `docs/testing.md` with it.

How it is done inside is yours to decide. Ask before you add a key to the state, a request to a host, or a new command or flag.

## Mind

- The two scripts are twins, the texts are compared by a test. Before you write a text read some of its neighbours: whole sentences, plain words, a command through `how`, a path through `short`.
- `status` is read by agents too: what stands there today in a fixed form stays in it.
- `README.md` is not touched: the developer reads its texts in Russian first. If something of this belongs there, put the English sentence into your report, with the place.
- `CHANGELOG.md`: nothing. It holds only what makes one want a version.
- Never start the program with the real home folder, never `--real` or `--only-real` on Windows here; in WSL you may. Before anything that asks the real GitHub look at `https://api.github.com/rate_limit` and leave 30 of the 60 an hour: they
  are the developer's.
- Longer runs on Windows by `python -X utf8 local/fast.py …`. No windows, not even hidden ones that take the focus: the developer may be at the computer.
- While you work run only the scenarios concerned. At the end the whole suites once: Windows, and WSL with macOS's shell and awk (the commands are in `CLAUDE.local.md`).

## Review and report

A reviewer on Opus, `high`, started by you: this brief and the diff, not your conclusions; what changes behaviour after it is looked at once more by the same one. The report is your last message: the new texts word for word, each with the state in which it appears; the
commits; what the checks showed; what belongs into README; and whatever else the common rules ask for. Keep a `state.md` in this folder.
