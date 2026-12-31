# Roadmap

Items stand in the order in which they will be taken up.

## second-version

One program in `~/.skill-refresher/` for all skills instead of a copy embedded in each. Updates of a skill are
enabled by one command with its name or address, or by a dialogue that explains every step. It updates what is there; a
new skill is put into the programs of one's choice by the command `install`, which authors can give people in place of an installer of their
own. It replaces files one by one and keeps those that are not the skill's, waits 2 days by default and asks once a day. README is rewritten by the developer's edits, tests get the script's
own renewal and macOS 15. The design: `work/second-version/design.md`.

## less-code

In progress since 30 December; 0.7.0 goes into `main` only with it. Both scripts had doubled with 0.6.0, which was never in `main`. A critic who had not seen the work read them (`work/less-code/critique/critique.md`) and has reworked them since
(`work/less-code/rework/`: `brief.md`, `plan.md`): what has to go in a skill's folder is moved to the folder for temporary files, so nothing has to be certain any more before it is deleted; one form of "no answer"; one record for each folder in the state; one
way to find a skill's folder in a repository; the wait counted by the site's own log; the small faults of 0.6.0, but for those that `work/loose-ends/list.md` leaves on purpose.
All of it is on the branch `dialogue`. Left: the review and the chains of events, what they find, the long lines of the scripts as the very last commit.

## first-real-use

After `second-version`, and on the developer's word: turn it on for `exa-search` on the developer's machine and look
after two weeks whether an update came and whether anything bothered them. `browser-use` next, if its new
version suits the installed program. Not `unity-cli`: that skill is built into Unity's own tool and is
renewed with it.
If it often says that nobody could be chosen because of a collection with too many files: such a one matters only if its repository is
older than the time since when the found one has had the skill. For a source that gave no answer this is done already.

## ready-for-strangers

Version 0.8.0, after `second-version`, while `first-real-use` goes on. The developer's choice from the report of a critic of completeness (`work/release/completeness/report.md`); more may be added as the work goes on.
- **One screen:** in the dialogue the next question takes the place of the last one, results stay (`in-place/`); "Nowhere else" is not shown where updates are enabled already.
- **The program itself is guarded:** `SECURITY.md`; `status` says when a new version of the program is waiting, with a link to the change. Deleting and rewriting `main` is forbidden and private reports are on, since 31 December 2026.
- **A proxy that only the shell knows** (macOS, Linux): the scheduler's start does not have the variable, so a skill can be enabled and is never updated.
- **Its own renewal from the real repository:** tried on GitHub's machines, and seen once on the developer's computer: 0.8.0 has to come there by itself. What to do about a bad release goes into `docs/program.md`.
- **Systems:** `windows-2022` in the tests, the nearest to Windows 10 that GitHub has.
- **README:** how it differs from `npx skills`; a picture of the interactive mode; how to get a fix at once (`enable <skill> --safe-days 0`); that the wait is for updates, a first `install` comes at once; "One file" in place of "One tiny file"; for
  authors one line in place of the two files. Its Russian text is shown to the developer first.
- Small: "No skills were found" says that only the home folder is looked at; `status` remarks on a last check over a week ago; a form for reports; the notice of the MIT project that the list of folders came from.

## way-back-and-collections

Version 0.9.0, the last before the release. A skill can be put back to the version before the last update, by a command and by a row in its menu: the version left is not installed again, the next one is (so does snap). `install` with the address of a
collection lets one choose from it, or takes all.

## release

Version 1.0.0, after `way-back-and-collections`; the developer decides. The repository has been public since December 2026, for the free
test runs, and README says that nothing is released yet: take that line out, put the badge of the tests in. Antiviruses, with the developer: tell Microsoft of
the false alarm (`docs/research.md`), have both scripts looked at by the many antiviruses of virustotal.com, and run once a week the job `defender`, for its verdict changes
without us, and `--only-real` on all three systems, for the hosts' answers that we go by are described nowhere (GitHub writes them a mail when it fails, and stops such jobs after 60 days
without activity).
From 1.0 on a tag for each version, and a test that begins with the script and the state of the one before. From then on a push
to `main` that changes a script is an update for everybody who has the program: agree with the developer how work is kept away
from `main` until it is accepted. Look at `npx skills` once more (`work/release/competitors/competitors.md`): its wait is out since 1.13.0 (29 December 2026),
switched off by default, and nothing in it starts by itself; if it learns that too, discuss with the developer whether releasing still makes sense.
Topics for the repository. README says that the commands and flags in it go on working in all of 1.x.
**The name has to be settled before it**, for authors will copy the command with the address into their pages. The developer's conditions: short; it begins with the word that comes to mind first in a terminal, `skill`, and Tab offers the rest; not like all the others; no hint that something has to be pressed.
Known (31 December 2026): "skill refresher" is first of all a course that brushes up one's own skills; `skill-autoupdater` is one letter away from `skill-autoupdate`, somebody's package on npm for nearly the same; `keep-skills-updated` was offered and not taken.
No way over from the old name is written: until the release there will most likely be no users but the developer, who takes the old copy off by `uninstall` (an installed copy looks for itself by the file's name). If there are users by then, the name stays: their word of 31 December.
