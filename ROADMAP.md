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

## loose-ends

After `less-code`, which will do away with most of them: look at each once more then. Small faults seen when every chain of events was tried (`tests/paths.py`):
- a folder that is rightly left alone, because another skill was put into it after the person had agreed that it may give way: `status` does not name it, as it does in every other such case;
- `install` killed right after it has made the skill's folder, then `remove` or `uninstall`: the empty folder stays;
- macOS and Linux, a folder that may not be written to: `install` says that the former skill is still there, though the new one is in its place and only the person's new files wait beside it, and a complaint of `mv` is seen on the screen.
- `install` while git is missing, over a clone of this very skill: the clone is taken for another skill, and stays so when git is back;
- a clone of another repository gives way with commits of the person's that are pushed: nothing is lost, but the answer does not say where they are, as it does of a clone that stays;
- `add NAME` where another skill lies in the place of one that is on: "none of the copies … is from …", without what helps (`add` with an address);
- after a break in the middle of a replacement empty folders of the former skill stay in the new one;
- `add` with an address killed at the very end of a replacement, the person puts the former skill back by hand, then `add NAME`: files of the new one are written beside it (two places of 51 in Linux, eight of 38 on Windows; `other: on by address broken at 44, puts other there, on`);
- `install` killed before it has made its first folder, then `add NAME`: "is in no folder of a known program", though `status` says that it will be tried again and the next day's run installs it;
- after a break the answer does not say what was replaced;
- `remove` while another start holds the lock for more than 15 seconds: in sh the skill's state is thrown away, in PowerShell it is kept for the next command;
- a copy whose version is not found: a file of the person's own under the name of one of the skill's is replaced, and named as one that somebody had changed;
- a replacement killed half way and then given another source: files of the skill that had to give way stay beside the new one, and are named (`unknown: on by address broken at 30, other by address`);
- a version refused for a link in it: "it has a link in it, more", where `more` is the link's name; and one case in which the command that takes back stands twice in the answer.

## antivirus

After `second-version`. Try it on a machine with an active antivirus: a script that comes from the web and
puts itself into the scheduler may be taken for malware.

## one-way-to-find

Debt. Which SKILL.md of a repository is meant is decided in three places by nearly the same ranking (`where`, `moved`, `find_given`); `name_it` and
`name_new` overlap, and so do the loops of `add_all` and `many_on`. Whoever changes one has to think of the others, in both scripts. Make one of
each; the tests hold the behaviour. At the latest before the next change of the search or of `install`.
And: a skill that its author has moved is followed while it is on, but not found when it is turned on for the first time, by name or by the address of its old folder
("has moved it and it is not certain where"); the search could look for it as `moved` does.

## less-code

The next work after the developer's trial of 0.6.0, before 0.6.0 goes into `main`. Both scripts have doubled with it, to 3,400 and 3,600 lines. A critic who had not seen the work read both on 30 December (`work/less-code/critique/critique.md`: the lines that each capability costs, seven steps in order): the structure is right and the twins have not
drifted apart; what makes the program hard is that whatever gives way is deleted without a copy, so it has to be certain first.

**Decided by the developer:** what has to go and is not certainly the author's is not deleted but moved to the folder for temporary files, and a loud note in the skill's folder says where to; the system clears it away some day. So an ordinary update keeps the edit that it replaces, too. Windows `%TEMP%`, macOS and Linux `/var/tmp` (`/tmp` goes at a restart). Only what is in the way moves. The program
deletes the note once the files are gone. A folder under git with changes that are not pushed is still not replaced, but asked in a simple way. An old copy with an edited SKILL.md, given an address, moves as a whole, with a login beside it: the price for not holding it against all old versions.

With it, in one go: the critic's steps 2 to 6 (one form of "no answer" and of rows about a folder in sh; shorter lines; a test that compares the texts of both scripts; `one-way-to-find`; a folder that gives way is built beside its place and renamed; the state with one record for each folder, for after `release` its form is dear to change), and what the developer remarks at the trial. Sources in
parts: afterwards, if still wanted. The brief: `work/less-code/rework/brief.md`.

## seldom-on

After `second-version`; to be discussed with the developer first, for it changes a rule of `CLAUDE.md` (the wait is counted from when we first saw a version). On a computer that is on once a week a version that has been public for
weeks waits two days more from the check that first sees it, and if the author publishes something every week it never comes. When a skill is turned on, the host's own log already tells whether the version was there N days ago
(`old_enough`); the daily run could ask the same of a version that it sees for the first time. The log cannot be forged by the author, and the age of the repository and of its branch is checked. Two or three requests for each new version, mostly uncounted.

## release

After `first-real-use` and `antivirus`; the developer decides. The repository has been public since December 2026, for the free
test runs, and README says that nothing is released yet: take that line out, put the badge of the tests in. From then on a push
to `main` that changes a script is an update for everybody who has the program: agree with the developer how work is kept away
from `main` until it is accepted. Look at `npx skills` once more (`work/release/competitors/competitors.md`): its wait is ready
and not released; if it learns to start by itself too, discuss with the developer whether releasing still makes sense.
