# The second version: design

Agreed with the user on 2026-12-27, except what is marked **open**: that waits for their answer (`STATE.md`).
Facts and exact requests are in `docs/research.md`. Nobody uses the first version, so nothing has to stay
compatible with it.

## What it is

- One program in `~/.skilldir-refresh/`, called by name. Windows: the folder in the user's PATH and a `.cmd`
  starter. macOS and Linux: a link in `~/.local/bin`, no shell profile is edited. Where the name is not found,
  messages give the full path.
- It comes from the web, or inside a skill whose author wants it to renew itself: the skill's setup runs the file
  it brought with `add <address of the skill>`. Started from anywhere, the program puts itself into the shared
  folder if there is none there or an older one (by `VERSION`, a number at the top), and passes the command on
  to the copy there. It does not change the folder it came in and never deletes itself.
- It only updates what is installed. Gone: `INSTALL_ALL`, the settings at the top, adding a skill where it is
  missing. Not to be made: `--force`, `--all`, `--now`, following version tags.

## Commands

| Command | What it does |
|---|---|
| none | the dialogue |
| `add <address> [--safe-days N]` | turn on, or change the settings, and check at once; an argument without `://` is a name and leads to the question of the source |
| `add-all [--safe-days N]` | the same for every skill found; **open:** see below |
| `status` | what is updated, from where, which version waits and until when, the last error |
| `remove <skill>` | turn off and delete all that is kept about it; without a name an error with the list |
| `remove-all` | `remove` for each |
| `uninstall` | **open:** `remove-all`, then the program itself and its name in PATH |
| `run <skill>` | for the scheduler; silent |

Without a terminal it never asks: an error with the exact command to run. In `curl … | sh` the answers are read
from `/dev/tty`, and the whole script is one function called on the last line, so that half a download does
nothing.

## Turning on

1. Find the copies of the skill in the 96 folders. None: an error, "install it first".
2. The source: the address given; else what the installer wrote down, or the clone's remote; else the search.
3. **Open.** The search. Candidates are the repositories where skills.sh has a skill of exactly this name; if none
   of them is proved, the first results of GitHub's and GitLab's own search by the name of a repository (it need
   not be equal: `shorts` is in `claude-shorts`). The quick question about the very SKILL.md drops those that never
   had it. In the rest go through all versions of the file, the newest first, following the folder where it moved: a
   match makes the source proved. Only proved ones are offered, with the owner and the number of installs; if there
   are none, those that passed the quick question, under the word "similar". A person always confirms, `?` explains
   how to find the address. A version younger than the wait is not downloaded here either: its hash is in the list
   of files, and the walk starts from `HEAD@{N.days.ago}`. `find.sh` beside this file is a trial of it in plain sh: 5 to 10 seconds, some 30 lines.
4. **Open.** A copy whose SKILL.md is not in the source's history is another skill of the same name or was
   changed by hand: ask, and without a terminal leave it and say so. The state keeps the folders that were taken;
   a new one that appears later is taken by the same check.
5. The first update. If by the host's own log the skill's files were the same N days ago, it comes at once,
   otherwise the wait starts. GitLab does not tell this, so there it always starts with the wait. The date in a
   commit is not used: its author writes it.

`add-all`, **open:** a skill whose source was written down by the installer or is its clone's remote is turned on
at once. The others are listed with the source found and turned on after one confirmation; without a terminal the
exact `add` command is printed for each instead, because a proved source may still be somebody's copy. Git clones it
leaves out: most often somebody works in them; an `add` of its own turns one on.

Addresses to understand: the page of a folder or of its SKILL.md on the three hosts, a bare repository. Only the
main branch is followed.

## The daily run

1. Not today's turn by the state: exit. Otherwise ask for the latest commit; the same as last time: done.
2. Take the list of the skill's files with their hashes. The version is the hash of this list, so one request
   gives both the version and what to compare.
3. A new version: write down when we saw it first, by the host's clock. The wait is `--safe-days`, 0 to 30, 3 by
   default; another version starts it anew. The host's log is not asked here: a repository that was deleted and
   made anew has no past, and its present version would pass for an old one.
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

- Up to ten skills: the whole list. More: type a part of the name, the five nearest are shown: first by whole
  words, then by beginnings and parts of words, then by shared pairs of neighbouring letters, which forgives
  typos. "exa" and "exa serach" both give `exa-search` first among 491 names. Some ten lines of awk, no library.
- An answer is a number, a name, a whole line or "all", in any case.
- At the question of the source one may paste an address right away.
- Messages are in English, like README.

## README

`readme-draft-ru.md`: the text by the user's edits, in Russian; the English one is made from it.
