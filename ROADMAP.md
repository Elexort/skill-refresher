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

In this version too, by the developer's word, at the end of `less-code`, which will do away with most of them. Small faults of 0.6.0: `work/loose-ends/list.md`. Two of them are more than words: where the version of a copy is not found, a file of the person's own of the same name is replaced; and after a rare break the files of two skills lie in one folder.

## antivirus

After `second-version`. Try it on a machine with an active antivirus: a script that comes from the web and
puts itself into the scheduler may be taken for malware.

## one-way-to-find

Debt, being done with `less-code`. Which SKILL.md of a repository is meant is decided in three places by nearly the same ranking (`where`, `moved`, `find_given`); `name_it` and
`name_new` overlap, and so do the loops of `add_all` and `many_on`. Whoever changes one has to think of the others, in both scripts. Make one of
each; the tests hold the behaviour. At the latest before the next change of the search or of `install`.
And: a skill that its author has moved is followed while it is on, but not found when it is turned on for the first time, by name or by the address of its old folder
("has moved it and it is not certain where"); the search could look for it as `moved` does.

## less-code

In progress since 30 December; 0.6.0 goes into `main` only with it. Both scripts have doubled with 0.6.0, to 3,400 and 3,600 lines. A critic who had not seen the work read both on 30 December (`work/less-code/critique/critique.md`: the lines that each capability costs, seven steps in order): the structure is right and the twins have not
drifted apart; what makes the program hard is that whatever gives way is deleted without a copy, so it has to be certain first.

**Decided by the developer:** what has to go and is not certainly the author's is not deleted but moved to the folder for temporary files, and a loud note in the skill's folder says where to; the system clears it away some day. So an ordinary update keeps the edit that it replaces, too. Windows `%TEMP%`, macOS and Linux `/var/tmp` (`/tmp` goes at a restart). Only what is in the way moves. The program
deletes the note once the files are gone. A folder under git with changes that are not pushed is still not replaced, but asked in a simple way. An old copy with an edited SKILL.md, given an address, moves as a whole, with a login beside it: the price for not holding it against all old versions.

With it, in one go: the critic's steps 2 to 6 (one form of "no answer" and of rows about a folder in sh; shorter lines; a test that compares the texts of both scripts; `one-way-to-find`; a folder that gives way is built beside its place and renamed; the state with one record for each folder, for after `release` its form is dear to change), and what the developer remarks at the end. Sources in
parts: afterwards, if still wanted. The brief: `work/less-code/rework/brief.md`.

## seldom-on

After `second-version`; to be discussed with the developer first, for it changes a rule of `CLAUDE.md` (the wait is counted from when we first saw a version). On a computer that is on once a week a version that has been public for
weeks waits two days more from the check that first sees it, and if the author publishes something every week it never comes. When a skill is turned on, the host's own log already tells whether the version was there N days ago
(`old_enough`); the daily run could ask the same of a version that it sees for the first time. It would also help where an author pushes every day: there a folder that is new to the program waits for good. The log cannot be forged by the author, and the age of the repository and of its branch is checked. Two or three requests for each new version, mostly uncounted.

## release

After `first-real-use` and `antivirus`; the developer decides. The repository has been public since December 2026, for the free
test runs, and README says that nothing is released yet: take that line out, put the badge of the tests in. From then on a push
to `main` that changes a script is an update for everybody who has the program: agree with the developer how work is kept away
from `main` until it is accepted. Look at `npx skills` once more (`work/release/competitors/competitors.md`): its wait is ready
and not released; if it learns to start by itself too, discuss with the developer whether releasing still makes sense.
