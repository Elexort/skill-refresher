# Roadmap

Items stand in the order in which they will be taken up.

## second-version

One program in `~/.skill-refresher/` for all skills instead of a copy embedded in each. It is turned on by
one command with the skill's address, or by a dialogue that explains every step. It updates what is there; a
new skill is put into the programs of one's choice by the command `install`, which authors can give people in place of an installer of their
own. It replaces files one by one and keeps those that are not the skill's, waits 2 days by default and asks once a day. README is rewritten by the developer's edits, tests get the script's
own renewal and macOS 15. The design: `work/second-version/design.md`.

## first-real-use

After `second-version`, and on the developer's word: turn it on for `exa-search` on the developer's machine and look
after two weeks whether an update came and whether anything bothered them. `browser-use` next, if its new
version suits the installed program. Not `unity-cli`: that skill is built into Unity's own tool and is
renewed with it.
If it often says that nobody could be chosen because of a collection with too many files: such a one matters only if its repository is
older than the time since when the found one has had the skill. For a source that gave no answer this is done already.

## less-code

In progress since 30 December; 0.7.0 goes into `main` only with it. Both scripts had doubled with 0.6.0, which was never in `main`. A critic who had not seen the work read them (`work/less-code/critique/critique.md`) and has reworked them since
(`work/less-code/rework/`: `brief.md`, `plan.md`): what has to go in a skill's folder is moved to the folder for temporary files, so nothing has to be certain any more before it is deleted; one form of "no answer"; one record for each folder in the state; one
way to find a skill's folder in a repository; the wait counted by the site's own log; the small faults of 0.6.0, but for those that `work/loose-ends/list.md` leaves on purpose.
All of it is on the branch `dialogue`. Left: the review and the chains of events, what they find, the long lines of the scripts as the very last commit.

## release

After `first-real-use`; the developer decides. The repository has been public since December 2026, for the free
test runs, and README says that nothing is released yet: take that line out, put the badge of the tests in. Antiviruses, with the developer: tell Microsoft of
the false alarm (`docs/research.md`), have both scripts looked at by the many antiviruses of virustotal.com, and run once a week the job `defender`, for its verdict changes
without us, and `--only-real` on all three systems, for the hosts' answers that we go by are described nowhere (GitHub writes them a mail when it fails, and stops such jobs after 60 days
without activity).
To be tried before it: the program's renewal from its real repository, on GitHub's machines and once on the developer's computer; `windows-2022` in the tests, the nearest to Windows 10 that GitHub has.
From 1.0 on a tag for each version, and a test that begins with the script and the state of the one before. From then on a push
to `main` that changes a script is an update for everybody who has the program: agree with the developer how work is kept away
from `main` until it is accepted. Look at `npx skills` once more (`work/release/competitors/competitors.md`): its wait is out since 1.13.0 (29 December 2026),
switched off by default, and nothing in it starts by itself; if it learns that too, discuss with the developer whether releasing still makes sense.
What else 1.0 should have: `work/release/completeness/report.md`; what the developer takes of it is written here.
