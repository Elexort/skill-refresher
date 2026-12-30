# The second batch of mends, as the coordinator decided it

The numbers are those of `review-2.md`.

- **1 and 4, both scripts: a person's folder in the place of a file.** As the review says: what stands there and is not empty goes into `$T/theirs`, so it is moved to the folder for temporary files with the note, and `checkout` finds the place free. The same way as everywhere else, no second one. Look for the reverse too: a person's *file* where the version needs a folder (`git checkout -- dir/x` deletes a file `dir` just so), a link in either place, and the same in `pull`, not only in `mend`. Tests for all of them: the three cases of the review by the daily run, `remove` and its own address; after them nothing of the person's is gone and the clone is whole.
- **2, both: another branch made the main one.** The remedy of the review: before the log is believed, it is asked what was there at the moment of `looked`; if that is not the state's `head`, `lain` is 0. `lain_most` stays as it is. So the question is asked only when the last look was a day ago or more, and a computer that runs daily asks nothing more. No `looked` though there is a `version`: count from now. No answer to this question: as elsewhere in `lain`.
  Tried on the real hosts: GitHub's feed and Codeberg's `commits?sha=` take an exact moment as well, in seconds since 1970, `HEAD%40%7B1798481908%7D` (git takes a number of nine digits and more for a time); 3 and 40 days back it named the same commit as `N.days.ago`. GitLab's `pushed` takes seconds already. So `logged` may take a moment for all three hosts, if that makes the code shorter; else only add what is needed. `tests/hosts.py` has to understand the number: the tester's file, change those lines and commit them at once by name.
  A push in the very seconds between our look and the log's moment gives a false alarm: then the version waits in full from now, that is all right.
  Tests: the four rows of the review's table on all three hosts; a computer that was off for three days gets an honest version at once; the main branch renamed.
- **3, both: a skill moved into the root of its repository.** `there` is filled from `path` once, where a skill is turned on (and when a state of format 1 is read), and nowhere else; then an empty one means the root and nothing else. Look at every place that reads `there` or `path` with a default. Test: moved into the root and changed, three checks and the wait, on all three hosts.
- **5, both:** `remove` and `uninstall` with git's lock there say one sentence more: that some of the files are of the new version already, and how to have them whole. No other change.
- **8, both:** the words, not the behaviour. Say only what is known: there is no such folder any more, and the skill of this name is now at NEW PLACE.
- **6 is not taken.** Asking the log anew when a version falls due would start the wait again wherever the log does not answer, and a computer that is on once a week would never get anything there. Put that in a phrase of the comment where `lain` is called. **7:** nothing.
- **From the coordinator:** the example in the help of the first question (`browser-use`, sh near line 2929, its twin near 3067) names the first skill of the person's own list.

Both scripts, README and `CHANGELOG.md` where a promise changes, `docs/` and `ARCHITECTURE.md` where they describe it (`docs/research.md`: the exact moment, one phrase; "Since when has a version been there?" in `ARCHITECTURE.md`), one push without `[skip ci]` at the end, then the report. What the tester's chains find comes after that, then the long lines. If something turns out larger or other than it sounds, stop at that point only and ask; do the rest.
- **A check of `moved_or_another_skill`** ("one of them goes: the other is it, and has been there for its days") is wrong since `484f5a2`, not the program: two folders fitted equally at the last look, so none was taken; that was a day ago, so the log counts for this one day only and the version waits for the rest. No special case. The check should say: the other is it, it waits for what is left of its days, and the next day it is in. The same for the new question to the log: if the repository or the skill was gone at the last look (`head` empty, or another commit), `lain` is 0 and the wait starts from now.

## Added later: a note that goes with `new`

Found by the chains on `b746a77`: a file of the person's can end up only in the folder for temporary files with no note that names it. Both scripts.

The chain (`tests/paths.py`, WSL): `other with own: temp on another disk, install broken at 64, other disk full, day, temp is back, day`.

1. `install` replaces another skill. The folder is copied to the other disk, the copy is right, and the program is killed while it deletes the original: `login.txt` is deleted already. The only note lies in `.skill-refresher.demo/new/`.
2. The next start tries again and fails (the disk is full, or the copy differs). `move_away` puts the former note back, into `new`; `go_on` brings what is left of `old` back to its place and deletes `new`, the note with it. Nothing names the first copy any more.
3. Later the rest is moved, and the new note names the second place only.

Cause: sh, `go_on`, `rm -rf "${by:?}/new"` after `move_away` has failed; ps1, `Resume-Switch`, `Clear-Beside` after `$why`. Before `new` goes, what its note still tells of has to be in the note of the folder that comes back, together with what that one's own note says (`write_note "$by/old" "" "$by" "$by/new"`, or in `move_away` itself, whichever is the cleaner). Go through the other places where a folder with a note in it is deleted with the same question: `exchange` when its `mv` fails, `remove` while something is in the way, the end of `go_on` with `was_full`.

A test in both scripts: killed in the middle of the deleting, then a failure, then success; the note names both places.

Small, only if it takes a line: in the ps1, killed right before the emptied `old` is deleted, the next start moves the empty folder and writes a second line for it.
