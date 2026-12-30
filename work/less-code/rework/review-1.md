# Review of the rework, part 1: single files and whole folders are moved (64a584d)

Read: `git diff 7d1ce09..64a584d` of both scripts, README, the skill, brief and plan. Each finding was held against 99791ea: all of them are still there,
unless the last section says otherwise. Folders under git are in `review-2.md`. Line numbers are those of 64a584d. "Seen" means that it was run.

**In short:** one way is left by which a person's file is lost for good (1), and one by which it lies in the folder for temporary files and no note says so (2),
both in the sh script only. The rest is small. Breaks at any moment, second breaks, silent hosts and the state of 0.5.0 have shown nothing.

## Serious

**1. sh, another disk: a copy that broke off passes for a whole one, and the original is deleted.** `send_away`, line 1648.
When `mv` to another disk fails, the script has to tell "copied half" from "copied all, deleted half". It asks whether every file of the copy is still in the
original; if one is not, deleting must have begun, so all was copied, and `rm -rf` takes the original. But a file can be missing there for other reasons:
- a program at work in the folder has deleted a file of its own meanwhile (a lock, a journal, a cache);
- a file has a line break in its name: `find | read` cuts it in two, and neither half exists.

*Seen*, `/var/tmp` on another disk (`/dev/shm`): another skill's folder with `.lock`, some files and one that cannot be read; `install ADDRESS universal`; `.lock` goes while
`mv` copies. `mv` fails at the unreadable file, the original is deleted. That file is nowhere any more, the answer is "Done", the note says "all that was there". The same with a name with a line
break in place of the lock. A full disk leads to the same place in the code: then everything after the first file that did not fit is lost (not run).
*For a person:* files lost without a word, just where `/var/tmp` is a small disk of its own, as on many servers.
*The twin* does it rightly: `Copy-Folder`, `Test-Copied`, only then `Remove-Folder`. *Better:* the same order in sh, `cp -RPp` to the other disk and `rm` only after `cp` has said
that all went well. The guess from what is left goes away altogether. If `mv` is to stay: after a failure delete nothing of the original; `away_whole` and `move_out` know already how to say "part of it has gone".

**2. sh: a folder that somebody puts into the place while the former one is on its way costs the note, and the skill passes for installed.** `go_on`, line 1721, and `settle`, line 1363.
Where the note goes (`at`) is decided before the move: into `new`, ours that is still beside the place. After the move the place is looked at again: if it is filled by now, `new` is
deleted, and the note with it. `go_on` returns 0 with `came` empty, `settle` does not ask for `came` and writes `ok`.
*Seen:* a folder with a SKILL.md made in the place at the moment between move and rename. "Done. demo is installed", no note anywhere, `status` silent about the move. The next check puts
the files of our skill that are "missing" into that person's folder, beside their SKILL.md.
*How likely:* the moment is as long as the move: nothing on one disk, minutes for a large folder to another one. By `install` the answer still names the place; by the daily run nothing does.
*The twin* does it rightly: it keeps what it has seen before the move, the rename fails, "cannot write there", and the next start writes the note into the folder that is there.
*Better:* look once, before the move, as the twin does; and `was=ok` only if `came` is set.

## Not serious

**3. Both: an edit made while other files of the same folder are being moved is written over.** `finish`, line 1608; `Complete-Broken`, line 1725.
What may be written over is asked once for all files (`what_goes`), then everything else is moved, then the files are replaced without a further look. `drop` does look again ("it may have been edited since"), `put` does not.
*Seen* in both: `a.sh` is moved, meanwhile `b.sh`, until then the author's, is edited: the edit is gone, no note.
*For a person:* very rare on one disk; with a large folder going to another disk the time is as long as the copying. *Better:* ask `authors` once more right before `mv -f`, and stop with "cannot be replaced" if the answer has changed; the next start does the rest.

**4. sh: a folder that cannot be read counts as the author's.** `authors`, line 1585: `find` names nothing in it, so nothing speaks against deleting.
*Seen:* the author brings a file `n`, the person has a folder `n` with a folder in it that nobody may read (mode 000). `rm -rf` fails, `mv -f` then puts our file INTO that folder under its number: `n/3`. SKILL.md is
replaced, the state says `ok`, `status`: "up to date" and "missing or empty: n", each day the same. Nothing was lost, for what cannot be read cannot be deleted either.
*Better:* an error of `find` means "not the author's"; and before `mv` make sure that nothing is in the place. In PowerShell the error ends it with "cannot write there".

**5. Both: if ours cannot come after the former folder has gone, the answer says the opposite of what happened.** `report_places`, line 2697, returns before it shows `$T/odd`, where `tell_moved` has written; `Write-Before` is told nothing either.
*Seen* in both (the folder of skills becomes read-only after the move; in PowerShell by the case of 2): "not finished … cannot write there. What lies there now stays until the new version can be put in its place, and is moved
away then". In truth the place is empty and all of it lies in the folder for temporary files. The note is in the hidden folder beside it, where nobody looks; the next start puts everything right.
*Better:* print what was moved before the early return, and leave out "What lies there now stays" for a folder that is among the moved ones.

**6. Small things in the answers.**
- PowerShell takes the system's own sentence into ours, with its full stop and even its line break: "is denied..", "The directory is not empty.⏎.". `TrimEnd('.', "`r", "`n")` in one place would do.
- sh, `remove` when the skill's only folder is gone (the state has no `dir` any more): "The skill itself stays where it is."

**7. The note is read by the program, and nothing says so.** `still_away` finds the places by the line "is now in ", and knows whole folders by "all that was there" and "all that was in ". The constants are shared, so a
change breaks nothing at once: but the notes that lie on people's disks have the old words, and `status` forgets them, the note is deleted as "over" and the next one starts empty. `documents.md`
takes the paragraph "Some texts are read by the program itself" out of ARCHITECTURE.md; these three have to stay named there.

## What was asked, and what was found

1. **Deleted or written over:** only 1, 3. **A note that is missing or names what is not there:** 2, and for the time until the next start 5. After every chain below each
   note named what was there and nothing else. A link of the person's is moved as a link; one with a relative target leads nowhere from there. Its target is not touched.
2. **Breaks.** A copy of each script was killed before every second (sh) or fifth (PowerShell) of its own changes of the disk, in five cases: an update over edits, files in the way of folders and the other way round; another skill; two folders of which one goes for
   good; an edited copy; another source. After each kill one of: the next daily run, the same command, `remove`, `uninstall`, another address, a person who edits and adds files or fills the empty place and then one of these, a second kill at a random place. Then one more day, and everything counted.
   Linux 927 chains and a part of the fifth case; with a made-up `mv` that copies as to another disk, 96 more, and Windows 96, these two with three of the continuations and every fifth to seventh place: nothing lost, nothing unnamed, nothing left over, the skill whole.
   - No right to write (folder of skills, skill, a folder in it, folder for temporary files): nothing replaced, said, and done the next day.
   - Windows, a file held open in three ways, on the same disk and to `\\?\`: nothing replaced or, where it can be read, moved whole; said; done the next day. Read-only and hidden files move.
   - `remove` and `uninstall` while nothing can be moved and the place is filled leave `.skill-refresher.<skill>/old` and say so; a later `install` finds it and moves it.
3. **No answer for a no:** none. In six cases (an old copy, an edited old copy, a further folder while a version waits, an update, another source, another skill) each question of the command was silent, and once 500: 186 runs. In the end every folder and every
   record was that of the run with all answers. **Nothing that waits is downloaded:** six kinds of copies, five commands, not one request for its files.
4. **The state of 0.5.0,** written by the script of e23f078 itself: up to date, edited, a version waiting, another skill and a link beside it, no folder left, removed by its author; and 0.5.0 killed at each of the 45 places of an update. All come to the version, own files and
   edits stay. What 0.5.0 has written over before the kill is gone, as ever.
5. **The twins** decide alike but for 1, 2 and 4, where PowerShell is right each time.
6. **The architecture.** The one plan (`plan`), the one place that carries it out (`finish`), and `exchange`, which uses the same for a whole folder, are plainly better than what was there. One record for each folder in place of several lists has removed a class of faults. No function is left without a caller. Debt:
   - `move_out` and `away_whole` (`Move-Out`, `Move-Whole`) each do the same: keep the note, write it, send away, on failure put note and folder back. Two copies in each script, and 1 and 2 lie in just these lines. One function that takes the things, their place and the folder of the note would do for both.
   - BASE is a small language in one word (`hash`, `-`, `?`, `~hash`, `~-`), read by patterns in seven functions. It is written down well at `load`; a function that says "known, unknown, not looked at, of the former source" would keep the patterns in one place.
   - The long lines are step (8).

## The places where the builder departed from the plan

- *(3) and (4) in one commit:* right, one is of no use without the other.
- *With an edited SKILL.md files of an older version stay and are named:* right, and what README says. Nobody can know the version.
- *An edited copy turned on while a version waits comes to the version of the others at once:* right. It was tried: nothing of the waiting one is asked for, and what is moved is named.
- *The command that takes back only where the skill was kept up to date from elsewhere:* right; the skill for agents says what to do otherwise.
- *What was put into the place after a break is moved if an address was given:* right, and it is named (chains "a person fills it, then the same command").

## What was not looked at

A disk that is really full; macOS (`mv` of another make, a disk that ignores case); two real disks on Windows (`\\?\` stands for the other one); paths over 260 letters; files of gigabytes.

## Gone in 99791ea

Nothing of the above. All functions named here are the same there, but for new numbers of "no answer".
