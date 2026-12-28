# Roadmap

Items stand in the order in which they will be taken up.

## second-version

One program in `~/.skill-refresher/` for all skills instead of a copy embedded in each. It is turned on by
one command with the skill's address, or by a dialogue that explains every step. It only updates; putting a
skill into every harness is a flag for authors who bring the program along in their skill. It replaces files one by one and keeps those that are not the skill's,
waits 2 days by default and asks once a day. README is rewritten by the developer's edits, tests get the script's
own renewal and macOS 15. The design: `work/second-version/design.md`.

## first-real-use

After `second-version`, and on the developer's word: turn it on for `exa-search` on the developer's machine and look
after two weeks whether an update came and whether anything bothered them. `browser-use` next, if its new
version suits the installed program. Not `unity-cli`: that skill is built into Unity's own tool and is
renewed with it.
If it often says that nobody could be chosen because a source gave no answer (GitLab refuses many addresses, a collection has too
many files): such a source matters only if its repository is older than the time since when the found one has had the skill.

## antivirus

After `second-version`. Try it on a machine with an active antivirus: a script that comes from the web and
puts itself into the scheduler may be taken for malware.

## release

After `first-real-use` and `antivirus`; the developer decides. The repository has been public since December 2026, for the free
test runs, and README says that nothing is released yet: take that line out, put the badge of the tests in. From then on a push
to `main` that changes a script is an update for everybody who has the program: agree with the developer how work is kept away
from `main` until it is accepted. Look at `npx skills` once more (`work/release/competitors/competitors.md`): its wait is ready
and not released; if it learns to start by itself too, discuss with the developer whether releasing still makes sense.
