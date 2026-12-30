# Review of the rework, part 2: clones, the wait, one way to find, "no answer" (64a584d..99791ea, with b8a2de8 and 484f5a2)

Read: the diff of both scripts, README, brief, plan. Run: at 99791ea, and again at 484f5a2 what 484f5a2 touches and what is found here. Line numbers are those of 484f5a2.
"Seen" means that it was run, against the stand-in hosts. What `review-1.md` and `work/loose-ends/list.md` say is not repeated.

**In short:** two serious findings. After an update of a clone that was broken off the sh script deletes what a person has put into a folder that stands where a file was (1).
And 484f5a2 closes the hole of the other main branch only in part: a computer that was off for as long as the wait still gets the hacked version at once (2).
A clone that has to give way loses nothing and is always named. The one way to find is better than the former ones. No place was found where "no answer" passes for "no" with harm.

## Serious

**1. sh, a clone: taking a broken-off update back deletes a folder of the person's, with all in it.** `mend`, line 1874.
`mend` puts each file between the two versions back by `git checkout -q -- FILE`. If a folder stands in that place, git deletes it with everything in it, untracked files too, and says
nothing. `mend` knows of the folder (it leaves it out of `$T/theirs` on purpose, `[ -d … ] || echo "away - $f"`) but not that git clears it.
*Seen*, three ways, each by the daily run, by `remove` and by its own address, nine of nine lost, no note, no word:
- the new version makes a folder of the file `x`; it was broken off after that; somebody saves a file in `x/`;
- the person has a folder with a file of theirs in the place of a file that the version changes;
- the same for a file that the version takes away.

7d1ce09 loses nothing in any of the nine: git refuses there ("would lose untracked files"), and `status` says so. So the rework has brought this in.

*For a person:* their file is gone for good, after "Done" or without any message. It needs a break in the middle of git and a folder just there, so it is rare; but it is the one thing that the
program promises never to do.
*The twin* loses nothing: it stops with "could not be replaced" (see 4).
*Better:* what stands in the place of a file goes the way of everything else that is in the way: a folder that is not empty is written into `$T/theirs` too, and `place` moves it, with the note.
Then `checkout` finds the place free. In both scripts alike, and 4 is gone as well.

**2. Both scripts: another branch made the main one brings its own log, and the wait is cut short.** `lain`, line 1343; `Get-Lain`, line 1455.
The case of 484f5a2: a hacked version lies in a side branch, where nobody looks, for longer than the wait; then that branch is made the main one. `looked` limits the days that the log may
count to those since the last answered check. But within those days the log is still that of the other branch. *Seen*, wait of 2 days (the second and third row in both scripts, the others in sh; the twin reads the same):

| last answered check | 7d1ce09 | 99791ea | 484f5a2 |
|---|---|---|---|
| a little less than a day ago | waits in full | at once | waits in full |
| a day ago or a little more | waits in full | at once | in after 0.9 day |
| 2 days ago or more | waits in full | at once | **at once** |
| state without the key `looked`, whenever | waits in full | at once | **at once**, the first time only |

So it does not hold for a computer that was off for the wait (every weekend, with the wait of 2 days), and with one check a day the wait is halved whenever the last gap was a full 24 hours.
7d1ce09 was not weaker anywhere here. *For a person:* the version against which the wait is there is put in on the day of the switch.
Whether GitHub's `HEAD@{N.days.ago}` follows the new main branch after a switch is not known: `docs/research.md` compared it with the log of `main` only, never after a switch. The code and its test assume that it does.
*Better, tried in a copy of the sh script for GitHub:* before the log is believed, ask it what was there at the time of `looked`. If that is not the commit which we saw then (the state's
`head`), it is not the log that we have been watching: `lain` is 0. One uncounted question for each new version. With it all rows of the table wait in full, and a computer that was off for
3 days still gets an honest version at once. It needs no name of a branch, so a branch renamed to `main` should not deceive it either (not run). If `looked` is missing but `version` is not, count from now.

*The rest of what was asked about `looked`:* it makes nobody wait longer than 7d1ce09 did. A version that comes on any day is in after 2 to 3 checks, as before (seen with pushes 0.02, 0.5 and
0.95 day before a check). A repository that was closed for one check starts the wait anew, as in 7d1ce09. A change of the source clears the key, a check without an answer does not move it: both right.

## Not serious

**3. Both: a skill that its author moves into the root of the repository, and changes, is given up at the third check.** `learn`, line 1311, `there=${there:-$path}`; `Update-Knowledge`, line 1416. Older than this rework.
The root is the empty word, and so is "not known". *Seen:* the first check finds it (`there` empty, it waits), the second one sets `there` back to the old folder, the third says "its author has removed it",
and so it stays for good. With the same text, or once the version is old enough at first sight, it works. *Better:* `there` is filled from `path` only where it is really unset, at the end of
turning on, or the root has a word of its own in the state.

**4. ps1: a folder in the place of a file stops a broken-off clone for ever, with a wrong reason.** `Restore-Clone`, line 2006. *Seen* in the cases of 1: at every start "some of its files could not be replaced: another
program is using them, or they may not be changed", "it will be tried again by itself". Neither is true, and which file it is is not said. The clone stays half new.

**5. Both: git that is killed leaves `index.lock`, and then nothing is taken up by itself.** `stuck`. That is right, for git may be at work, and `status` says what to delete. But the daily run says it to nobody, so the clone stays
half new and half old until somebody asks. And `remove` with the lock there speaks of the lock only, then "no longer kept up to date": that the files are of two versions, and that nobody will mend it now,
is not said. *Seen* in all 48 chains with a lock and `remove` or `uninstall`. *Better:* one sentence more: some files
are of the new version already, and after the lock is gone the skill has to be turned on once more, or `git status` looked at, to have them whole.

**6. Both: a version seen by one check, withdrawn, and there again before the next one, is put in although it had a break.** `learn`, line 1331: for the version that waits already the log is not asked anew.
*Seen* on all three hosts, by a commit and by force: seen once, gone for 10 days while the computer was off, back for an hour, put in. 7d1ce09 did the same, and the brief wants it so ("the log is not asked again").
But README now promises a version "that has been there unchanged for so long". *Better:* when a version falls due and the last check was a day ago or more, ask `lain` once more. At GitHub that costs at most the one counted question.

**7. Both: the log is asked at whole days only.** *Seen:* a version that is up for a minute at each full day before the check, and withdrawn in between by force, is put in at once; 7d1ce09 waits. Whoever does this has to know
when a computer that was off will ask: contrived, and it is written down in the code. No change needed.

**8. Both: the address of a folder that is gone takes a later skill of its name.** `newcomers`. *Seen:* `old/demo` was removed 40 days ago, `demo` with another text came yesterday. 7d1ce09 said "no such skill"; now it is
"Its author has moved it". Within one repository, and an update has always done the same. The words claim more than is known: "There is no old/demo any more; demo is the only one of this name now" would be true.

## What was asked, and what was found

**1. Clones.** 22 kinds of a person's work in a clone, each once with another skill's address and once with an update: edit, staged edit, staged only, commit, on another branch, detached, stash, only a tag, only the reflog,
assume-unchanged, skip-worktree, new and ignored files, a worktree, one that is gone, edit and commit in a submodule, notes, a half rebase, bisect, a branch without a commit, a broken `.git`.
- No commit, stash or edit was lost. What stays is named with the reason. What goes, goes as a whole, `.git` included, and is named: "all that was there" with the place. What only a tag, the reflog or a submodule has goes with it, as the
  brief wants. The sentence does not say that there are commits in it.
- A repository that other folders live from stays (`git worktree`, submodule). Of a clone made by `--shared` or `--reference` from this one git knows nothing, neither did 7d1ce09.
- Breaks: 256 chains with git cut off after each file, with and without the lock, a usual and a rewritten history, then the daily run, `remove`, `uninstall`, its address, another one, a person's edits, a person's commit;
  and 88 chains with a kill at each git command that changes something. All come to the old or the new version whole, but for 1 and 5.
- Git missing: everything stays, and says so. Git that fails at `status`, `rev-list` or `worktree`: stays, "gives no answer". A failure at the question for a stash passes for "no stash": the folder then moves with the stash in it, nothing is lost.

**2. The wait.** Held against 7d1ce09 with the same events side by side. Weaker in 2 and 7 only. As before: a commit dated long ago, a merge of one, force back to an old commit, a branch made anew, the wait
raised meanwhile, a skill moved and changed. A log silent for some day ends the count there: it waits longer, never shorter. The program's own renewal goes the same way (read, not run).
Counted questions at GitHub: a day without news 0, a commit elsewhere in the repository 0, a new version 2 (7d1ce09: 2), while it waits 0, when it is put in 2, new and old enough at once 2.
Uncounted: 1 on a day without news, 2 with a commit elsewhere, 7 with a new version; with a wait of 30 days up to 38 at once, 10 at a time.

**3. One way to find.** 32 cases beside 7d1ce09. Three differ: a skill in the root of a repository of its name with an example of that name beside it is found now (right); the old address of a moved skill works (right); and 8.
The root as the shorter of two that fit is caught by the proof: the search and the address of the folder both took `skills/demo` and not the page in the root.

**4. "No" and "no answer".** All callers in sh of the functions that can give 2 were gone through; of the twin its changed places were read. Then every question of six commands was left silent or answered with 500 in turn, 190 runs in sh: never a wrong
source, never a file lost or unnamed; a silent log means waiting. Two places take 2 for 1 on purpose and to the safe side: `was_there` (it waits), the stash (above).

**5. Loose ends, and the whole.**
- The twins decide alike in all that was run on both, but for 1 and 4. All of 3 was run on both.
- Code that nobody needs: no function without a caller is left in either script. From 64a584d to 484f5a2: sh 3316 to 3300 lines, ps1 3517 to 3471. The net gain of this part is small, for the wait by the log took what the clones gave.
- b8a2de8 is right: the bash 3.2 at hand refuses 99791ea at line 2622 and reads 484f5a2; `names.py` finds the three places in the former and none in the latter.
- Debt: that `there` may be empty for two reasons (3) will bite again. `was_there` says "no, or nobody tells" while every other function keeps the two apart: its comment says so, and that is enough.
- A plainly better way was found for 1, 2 and 3 only.

## What was not looked at

- Real hosts: above all what GitHub's log says after a switch of the main branch, and after a branch was renamed. That decides how much 2 weighs.
- macOS, but for the syntax by bash 3.2. Windows: the breaks of git were not run there, only the cases of 1, the waits and the ways to find; of the 22 kinds of work in a clone none was run there, the code was read.
- A git older than the ones here; clones on network disks; clones with LFS or filters.
