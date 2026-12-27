# The second version: design

Agreed with the user on 2026-12-27, except what is marked **open**: that waits for their answer (`STATE.md`).
Facts and exact requests are in `docs/research.md`. Nobody uses the first version, so nothing has to stay
compatible with it.

## What it is

- One program in `~/.skilldir-refresh/`, called by name. Windows: the folder in the user's PATH and a `.cmd`
  starter. macOS and Linux: a link in `~/.local/bin`, no shell profile is edited. Where the name is not found,
  messages give the full path.
- It only updates what is installed. Gone: `INSTALL_ALL`, the settings at the top, adding a skill where it is
  missing. Not to be made: `--force`, `--all`, `--now`, following version tags.
- **Open.** It is not embedded in skills. An author puts one command into the skill's own setup: it installs the
  program and turns the updating on. So no question arises of whose copy is newer.
- The program never deletes itself and never changes a skill's folder except by an update.

## Commands

| Command | What it does |
|---|---|
| none | the dialogue |
| `add <address> [--safe-days N]` | turn on, or change the settings, and check at once; an argument without `://` is a name and leads to the question of the source |
| `status` | what is updated, from where, which version waits and until when, the last error |
| `remove <skill>` | turn off and delete its settings; without a name an error with the list |
| `remove-all` | the same for all. **Open:** the program stays |
| `uninstall` | **open:** the same and the program too, with its name in PATH |
| `run <skill>` | for the scheduler; silent |

**Open:** `add` was called `install`; the program no longer installs skills.

Without a terminal it never asks: an error with the exact command to run. In `curl … | sh` the answers are read
from `/dev/tty`, and the whole script is one function called on the last line, so that half a download does
nothing.

## Turning on

1. Find the copies of the skill in the 96 folders. None: an error, "install it first".
2. The source: the address given; else the installer's record or the clone's remote; else the catalogue by the
   exact name, narrowed by the quick question about the very SKILL.md and proved by that file's history (100
   latest changes, stop at the first match). **Open:** only proved ones are offered; if there are none, those
   that passed the quick question, under the word "similar". A person always confirms.
3. **Open.** A copy whose SKILL.md is not in the source's history is another skill of the same name or was changed
   by hand: ask, and without a terminal leave it and say so. The state keeps the folders that were taken; a new
   one that appears later is taken by the same check.
4. The first update comes at once. **Open:** unless the last change is younger than the wait by its own date; then
   it waits as usual. `--safe-days 0` does not wait at all.

Addresses to understand: the page of a folder or of its SKILL.md on the three hosts, a bare repository. Only the
main branch is followed.

## The daily run

1. Not today's turn by the state: exit. Otherwise ask for the latest commit; the same as last time: done.
2. Take the list of the skill's files with their hashes. The version is the hash of this list, so one request
   gives both the version and what to compare.
3. A new version: write down when it was seen, by the host's clock. The wait is `--safe-days`, 0 to 30, 3 by
   default; another version starts it anew.
4. Its time has come: refuse a version without SKILL.md or with links; compare with the files on disk; download
   the ones that differ into a temporary folder and check each by its hash.
5. In every folder put them in place one by one. Delete what was in the previous version's list, is not in the new
   one and has not been changed since. Everything else is not ours and stays: settings, keys, data, `.venv`.
6. Write down the new version and its list last. Whatever was cut short is therefore finished at the next start.

A file of the skill that a person has edited is overwritten, a shipped settings file too. A clone goes by git, as
now. Attempts: three, after 1 and 10 minutes; a file that cannot be replaced is tried again the next day.

The program renews itself from its own repository by the same steps; the first run of the day does it.

A skill missing everywhere for a month: its updating turns itself off. This also covers a drive that is not
mounted, so the check for lost links goes away.

## Scheduler

A task for each skill, by the user's decision: they see its name and can switch it off there. At login, at once,
and at 12:00.

- Windows: starts at login are spread by the trigger's delay, 20 seconds a skill.
- macOS: the first argument is a link `<skill>/<skill> updates` to the program, so that Settings show this name.
- The form of a task has a number; a newer program makes the tasks of an older form anew.

## The dialogue

- Up to ten skills: the whole list. More: type a part of the name, the five nearest are shown (shared pairs of
  neighbouring letters, some ten lines, typos allowed, no library).
- An answer is a number, a name or a whole line, in any case. **Open:** also "all": every skill whose source is
  proved, after one confirmation of the list.
- At the question of the source one may paste an address right away; `?` explains how to find it.
- Messages are in English, like README.

## README

`readme-draft-ru.md`: the text by the user's edits, in Russian; the English one is made from it.
