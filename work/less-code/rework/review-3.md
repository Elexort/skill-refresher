# Review of the rework, part 3: the mends of parts 1 and 2 (484f5a2..2628a38)

Read: the diff of both scripts, of the stand-in hosts and of the documents, `brief-2.md`. Run: the scripts of 2628a38, my own cases of both parts and new ones, against the stand-in hosts, on Linux (WSL) and on
Windows. "Seen" means that it was run. Line numbers are those of 2628a38.

**In short:** one serious finding, and the mends brought it: a `git clone` whose update was broken off at one certain place stays half done for good, in both scripts (1). It is rare, and nothing is lost by it.
All findings of both parts that were taken are gone, in both scripts; the nine cases lose nothing any more. The table of the wait is right on all three hosts, and only at GitLab two narrow ways are left (2).
Nothing false was found in the documents but the two places that 1 and 3 name.

## Serious

**1. Both scripts, a clone: an update that was broken off is never taken back if a file inside a new folder is of neither version.** `mend`, line 1884; `Restore-Clone`, line 2009. New: at 484f5a2 it goes through.
The new version makes a folder of the file `x` (`x` goes, `x/y.txt` comes). If `x/y.txt` is of neither version, `mend` finds that `x` is in the way, for not all that is in it is of a version, and writes it into the list
of what is to be moved; then it comes to `x/y.txt`, which is of neither version too, and writes that down as well. `x` is moved, `x/y.txt` is not there any more, that counts as a failure, and all is put back.
*Seen*, on Linux and Windows, by the daily run, `remove`, `uninstall`, its own address and another one:
- git was broken off while it wrote `x/y.txt`, so that half of it is there. Nobody has touched anything;
- `x/y.txt` was whole, and somebody has edited it before the next start.

An empty `x/y.txt`, one full of zeros, a whole one, and a whole one with a person's file beside it go through. So does the other way round, a folder that becomes a file.

*For a person:* the folder has files of two versions, and every day ends in the same way. `status` says "not finished, it will be tried again by itself: x/y.txt cannot be moved to …: No such file or directory", which is not
true: it never succeeds by itself, and the reason leads nowhere. Another address is refused with "there are changes in this folder that are not pushed", which are the program's own. Nothing is lost: all is put back
each time. Deleting `x/` by hand helps.
*How rare:* a version has to turn a file into a folder, and the break has to come within the writing of one file in it, or somebody has to edit such a file before the next start. I count it as serious for
what it does (no way out, a wrong promise, new), not for how often.
*Better:* what lies in a folder that is in the list already goes with it, so it is not named again: when `mend` writes a folder down, what is below it is passed over there (and stays among the files to be put back). In both
scripts alike. A test: the break with half of `x/y.txt`, then the daily run twice: at the new version, nothing left in `git status`.
`docs/folders.md`, "The clone itself remembers …": "whatever stands there and is of neither version is moved away first" is true again then.

## Not serious

**2. GitLab, both scripts: two ways are left for a version to go in before its time.** `lain`, line 1344; `Get-Lain`, line 1460. GitLab's list of pushes goes by the name of the branch and tells of no switch.
- *There and back.* The main branch goes from `main` to another one and back to `main` while the computer does not look at all. What was pushed to `main` meanwhile counts by the list of `main`, though it was not the
  main branch then. *Seen:* in at once, wait of 2 days; 7d1ce09 takes 1.9 days. If a check falls in between, the wait is whole. At GitHub HEAD's own log tells of it, and the wait is whole.
- *Turning on right after a switch.* There is no state yet, so no former name either: the log of the new main branch counts. *Seen:* the latest version at once, as 7d1ce09 does. At GitHub it waits.

*For a person:* the first needs someone who can switch the main branch twice within the time that a computer is off, and pushes to a branch that is not the main one meanwhile; whoever can do that can as well push and wait.
The second is as it always was. I see no cheap remedy, for GitLab says nothing to go by. I would leave both, and put one sentence into `docs/research.md`, where the log of GitLab is described.
*Codeberg* behaves in the stand-in like GitHub. That the real one does is not tried yet, `docs/research.md` says so; if its log went by the name of the branch, these two ways would be open there too.

**3. sh, an ordinary folder: a folder of a person's in the place of a file is not seen at the next check.** `lacks`, line 1480. Older than the mends.
`[ -s … ]` is true for a folder as well, so the file does not count as missing. *Seen:* version 1 has the file `x`, the person has made a folder `x/` with a file in it. Windows moves the folder at the next check and brings `x`
again. sh does nothing until another reason for an update comes; `status` does not name `x` there either.
If the next version has `x/y.txt` in place of `x`, the two end differently: in sh the person's own `x/y.txt` stays as an edit, on Windows it has been moved long before.
README says what Windows does: "Only a folder in the place of a file, or a file in that of a folder, is moved away at once". *Better:* `[ -f … ] && [ -s … ]` in `lacks`.

**4. sh, probably the twin too: a file in the place of a skill's folder, while ours waits beside it.** `clear_beside`, line 1829; `Clear-Beside`, line 1949.
Somebody puts a *file* named like the skill into the place while the former folder is on its way. All is safe: `.skill-refresher.<skill>/new` stays with the note in it. But for as long as the file is there `status` says only
"where the former files are is said in …/new/WHERE_ARE_MY_OLD_FILES.txt", not that a file stands in the way, so nobody learns what would help. *Seen* in sh; the twin has the same words and was only read.
Hardly ever seen by anyone; worth a mend only if that place is touched anyway.

**5. Windows: what may not be read at all.** Two small things, *seen*, nothing is lost or changed in either.
- A folder that has to give way as a whole has a folder in it that nobody may read. On the same disk sh moves all of it. Windows moves it too, then fails while it looks through it to set the time of the last use (`Send-Away`),
  and takes it back; so it is refused every day, and the reason names a path in the folder for temporary files, not the one that a person could do something about. Either answer is safe, but the twins differ. *Better:* that look may fail
  without a word, as the setting of the time may already.
- `SKILL.md` itself may not be read: `install` ends with the raw sentence of the system, `Exception calling "Open" with "4" argument(s): …`.

## What was asked, and what was found

**Of each finding that was taken: is it gone?** Yes, each, in both scripts. "Read" stands where it was not run.

| Finding | Linux | Windows |
|---|---|---|
| Part 1, 1: to another disk, something in the folder goes meanwhile, or cannot be read | gone; on a real second disk, with an unreadable file and a line break in a name too | gone by the copying way (forced by a path of another root) |
| Part 1, 2: the place is filled meanwhile | gone, see 4 | read |
| Part 1, 3: a file is edited while others are moved | gone; the next start moves it, both notes are right | read |
| Part 1, 4: a folder that cannot be read | gone, the reason is said | gone, see 5; at 484f5a2 it still lay in the folder for temporary files without a note |
| Part 1, 5 and 6: what was moved is named; `remove` without a folder | gone | gone |
| Part 2, 1 and 4: the nine cases of a clone | nine of nine: nothing lost, moved and named, the clone whole | the same nine |
| Part 2, 2: the table of the wait | every row right, three hosts; gaps of 0.04, 1, 2 and 7 days | the same |
| Part 2, 3: the skill in the root | gone, three hosts, both directions | the same |
| Part 2, 5: git's lock at `remove` and `uninstall` | the sentence comes | the same |
| Part 2, 8: the words | read | read |

The table of the wait: a side branch that has had the version for 50 days, made before or after the last look, waits in full; so do the same name given to the hacked branch, a branch that was only renamed, and a state without
`main`. An honest version comes at once after days off, also when a rename was followed by a push. A version that was withdrawn and came back is counted from its return.

**What have the mends brought?** Finding 1, nothing else.
- *Broken off, then a failure, then success, with another disk:* killed at every place (`install` over another skill) or every fourth or fifth one (two folders that go, an edited copy, another source, an update), then up to eight ways to go
  on: the copy fails and then succeeds, `remove`, once more, killed again, a person at work in between. Some 880 chains in sh: nothing lost, nothing in the folder for temporary files that no note tells of. In one a note names a
  place where nothing lies (killed before the first file was copied); the program passes over such a line and drops it when it next writes the note.
- *Windows,* the same with one way: 18 chains, right.
- *Breaks of git:* Linux, git killed after each file, with and without its lock, then eight ways to go on: 128 chains, right but for finding 1; the clone of a rewritten history, killed at every third step: 32, right.
  Windows, git broken off after 0 to 6 files: 48 chains, and the program killed at every fourth step: 15, right. (With the lock there `remove` leaves files of two versions and says so, as decided.)
- *Windows, a person's work in a clone:* all 22 kinds, given another address and at an update: no commit, stash, edit or new file lost; what stays says why.
- *Windows, files in use, read-only and hidden ones, no right to write:* nothing lost, the reason is said, and the next day it goes on.
- `install` and `add` judge an edited old copy alike, in both scripts, with and without the same old version in another program.
- *A file becomes a folder, or a folder a file, in an ordinary folder:* right in both, but for 3.
- *Code:* no function is without a use, `tests/names.py` is silent for both scripts. `move_away` for single things and whole folders is better than the two former ways. `authors` and `of_either` go through a folder in the same two
  lines; that is not worth a function of its own.

**The wait:** see 2. To keep only the name of the main branch is simpler than what I had proposed, and with HEAD's own log at GitHub it is right.

**The documents:** `ARCHITECTURE.md`, `docs/folders.md`, `README.md` and `CHANGELOG.md` say what 2628a38 does, but for the sentence of `docs/folders.md` in 1 and the one of README in 3 (sh).

## What was not looked at

- macOS: neither run nor tried with its shell. The four machines of GitHub have passed the suite.
- The real hosts: Codeberg after a switch of the main branch above all.
- Windows with a real second disk; a real kill of `git.exe` in the middle of a file (its traces were made by hand); the cases that the table calls "read".
- The dialogue, the scheduler, the search: the mends do not touch them.
