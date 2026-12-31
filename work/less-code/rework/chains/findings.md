# What the chains found for the rework

## On the finished rework: `99791ea`, `484f5a2`, `b746a77`, `2628a38`, `2a84e85`, `3bb31de` (part 3)

**On `2628a38` and later nothing of the person's is lost in any chain, no version comes before its time, and none of what is left needs a mend.** What ran where, each time with the wait by the site's log alone; "clean" means: nothing odd but what is listed under "What stays".

| On | What | Result |
|---|---|---|
| `99791ea`, Linux | the whole table without a break, 1064 chains; 63 on the wait; `late` 13 | clean, once the checks were mended |
| `484f5a2`, Linux | 150 random orders (seed 201) | clean |
| `b746a77`, Linux | 150 random orders (seed 202); `far` 16, `broken-moved` 11, `silent` (-git) 61, `log`, `log-refused`, `log-cut-off` 16 each, `broken-late` (-git) 17, forged dates 82 | findings 0 and 1, the rest clean |
| `b746a77`, Windows | 35 chains, 7 of them broken off or without an answer at every place; 30 random orders (seed 301) | finding 3, the rest clean |
| `2628a38`, Linux | `moved` 57, `late` 13, `log` 16, `broken-far` 8, `broken-moved-git` 3, another main branch and the wait 57; broken off at every place: `day`, `own`, `person` and `day`, `person`, `twice`, `again`, `off` of clones, 35; `refused` and `cut-off` (-git) 122; 100 random orders (seed 401), and those 65 of seed 201 that have another disk or a filled place | clean |
| `2628a38`, Windows | 24 on clones, the wait, the moving; 4 at every place, another disk among them; 15 random orders (seed 403) | clean, 0, 1 and 3 are gone |
| `2a84e85`, Linux | a file becomes a folder and back: 44 chains, 12 broken off at every place, 150 random orders (seeds 501 to 503); `broken-twice`, `-again`, `-off`, 30; once more with the checks as they are at last: the wait, `late`, `moved`, `several`, 128 orders with a break | clean |
| `2a84e85`, Windows | 12 of the same, 2 at every place | clean |
| `3bb31de` (only lines broken), a sample | Linux: 100 random orders (seed 402), 15 with forks; Windows: 10 chains, 12 random orders (seed 405) | clean |

The reviewer's finding 1 (`../review-3.md`) was found by the new chains on `2628a38`, 12 of 32 and 2 of 50 random orders; on `2a84e85` it is gone. **Until then no chain with a clone could have found such a dead end:** the check "it does not come to an end" passed over clones. What was written down of all earlier runs was searched for "it will be tried again by itself" at the end: no other chain has it.

Of the former findings (`work/second-version/paths/findings.md`):

- 15 stays: a version that the author has withdrawn by force stays in a clone (`clone: on, new version, comes, withdrawn, comes`).
- 21 is gone.
- 26 stays, by design.
- 27 stays only where the former folder had gone completely by the time of the break: then nothing tells of the former source.
- 36, 38, 45, 46, 47 are gone.
- 48 is gone: the file is moved away and named.

0, 1 and 3 were found on `b746a77`; 0 and 1 are mended in `2628a38` and were run again there: gone.

For the builder, worst first:

0. **A file of the person's lies only in the folder for temporary files, and no note names it** (`b746a77`, sh; the ps1 has the same steps; two failures in a row and another disk are needed). `other with own: temp on another disk, install broken at 64, other disk full, day, temp is back, day`: killed while the original is deleted after the copying, `login.txt` is gone from it already; the next start cannot move the rest, puts it back and deletes `.skill-refresher.demo/new`, where the only note was. Also with `copies differ` in place of the full disk, and for a clone (`other clone new file`, place 81).
   Killed in the middle of the copying (places 59 to 63) an unnamed copy stays there too, but the original is whole. Told to the lead at once.
1. **`install` moves an edited old copy away as a whole although the same old version lies unedited in another program.** README: "A copy counts as this skill if … more than half of it is as in the version that is being installed, was installed last, or lies unedited in another of your programs". `far behind, claude old edited with own: install`: `login.txt` and `notes/` go with it. `add` with the address does as README says. Nothing is lost, all is in the folder for temporary files and named.
2. Not a fault: `SKILL.md` of a version that waits anew is read if this very text lay on the main branch before the wait began, by the site's own log (`plain: new version, days pass, withdrawn, one day, published again, half a day, on`). A version pushed just now whose commit bears an old date is not downloaded, neither by `on`, `on by address` nor `install`: 82 chains, the steps `old date`.
3. Small, ps1: killed right before the emptied `old` is deleted, the next start moves the empty folder as well, and the note has a second line that leads to nothing. `other with own: temp on another disk, install broken at 54, day`.
4. Stays, by the lead's word: an unedited old copy that another program has only through a link *into a repository* (`far behind edited with own, claude link into checkout: install`) does not count as one that "lies unedited in another of your programs"; through a link to a plain folder it does (`…, claude link to old: install`). The same for `install` and `add`; nothing is lost.
5. Stays: after a replacement that was broken off when all was in its place already, `remove` and `uninstall` say nothing of the former skill (`other with own: temp on another disk, install broken at 96, other disk full, off`, 96 to 99). The disk was read: `WHERE_ARE_MY_OLD_FILES.txt` lies in the skill's folder and names the place, and there the former skill is whole; `status` had said so too, before `remove`. Only the answer is silent.
6. Small: a clone that the person has left in the middle of a merge or a rebase, with conflict marks in a file of the skill, is called "up to date" as long as its commit is the latest (`other clone rebasing: install other, day`). Nothing in it is touched.
7. Small: another skill that the person puts into a folder that is kept up to date is called "up to date" until the next check, with every file named as missing or edited.
8. Small: a clone whose skill is the whole repository is not led on when the skill moves into a folder of it: "it has no SKILL.md".

What stays, by the lead's word, and the checks allow: a version that the author has withdrawn by force stays in a clone (`clone: on, new version, comes, withdrawn, comes`); one that was away between two looks goes in by the day on which it was first seen (`plain: on, new version, day, withdrawn, half a day, published again, look, day`: back for a day only); an edited `SKILL.md` and an address bring the latest version at once; after a break nothing tells of the former source.

## On `64a584d`: single files and whole folders are moved (clones and the wait by the log are not reworked yet)

Run in Linux: 420 random orders (seeds 101 and 102, 150 each, 103 and 104, 60 each; breaks, one silent question and another disk among the steps), the group `moved` (57 chains), and the groups `cut-off` and `cut-off-git`: 61 chains, the network gone from each of 957 questions on until the program pauses or ends. **Nothing of the person's was lost, no folder stayed half done, and no skill was mixed with another. The network that goes changed nothing in any chain:** each folder was as before or as with all answers, and in the end all was the same.

For the builder, worst first:

0. **A version that is an hour old is put in at once if the copy's `SKILL.md` has been edited and the address is given.** README, "When it updates": "When you turn a skill on, it is updated at once if its latest version is older than the wait. Otherwise that version waits its time." `plain: edit skill, new version, on by address`: downloaded and installed the same minute. An unedited copy waits (`plain: new version, on by address`), and so does the edited one by its name (`plain: edit skill, new version, on by name`). The same on `7d1ce09`, so it is older than the rework. The part for whole folders has no check for this, only the one for edited files.
1. **A worktree of another repository is moved away as a whole; by the brief it is left alone and named** ("a repository that … is itself only a worktree or a submodule"). `other worktree: install`. Belongs to the clones, step 5; its files are all in the folder for temporary files.
2. **An old copy that somebody has edited is taken for this skill if another folder has just the same old version.** `far behind, claude old edited with own: on by address`: the copy in `~/.claude` is updated file by file and `login.txt` stays; the same beside a clone at that version. With `install` instead, or if the shared folder has an edited copy too, or none, it goes as a whole. README compares with two texts only, "the version that is being installed or was installed last"; nothing was installed here before. Less is moved than promised, so the harm is small: either README says so, or the script compares otherwise.
3. **After a break the answer does not say from which source the skill was kept up to date before, nor the command that goes back to it**, as README promises without a condition: the state names the new source already. `old: on, other by address broken at 40, other by address`; found as `other with own, claude link to other clone: other by address, install shared broken at 19, install shared`. An unedited skill leaves nothing in the folder for temporary files, so nothing at all tells of it.
4. A fetch is made in the repository that a link leads to, and in the main one of a worktree, by an `install` or `add` that is about other folders: only `FETCH_HEAD` changes. `link to other clone, claude other worktree: install other claude, install shared, install`. Step 5.

**The four places where checks and program differed**, decided from the promises:

- a) Older files of the author's are moved instead of deleted after a break, with an edited `SKILL.md`: the program is right. README limits what may be deleted, and says of an unknown version only that what has the same names is moved. The check goes by what was known before the first break.
- b) `claude old edited` beside a `far behind` copy goes as a whole: the program is right, README decides it ("Any other counts as another skill: an old version that somebody has edited"). But see 2: it does not always do so.
- c) Only an empty `.skill-refresher/` after a second kill: **the promises do not decide.** The brief says "or it is empty". The check takes a place where nothing was as empty as long as there is no `SKILL.md`: a new place is filled file by file, `SKILL.md` last, so no program sees half a skill.
- d) Another source by address, and its version waits: the program is right, README decides it ("Only the files of the old skill go").

**The step `cut off at N`** finds what one silent question cannot. A fault was put into a copy: no answer to the list of files counts as "its author has removed it", but only if the feed has not answered either. `old: on, new version, day silent anywhere, wait` passes, `old: on, new version, day cut off anywhere, wait` names it at question 4. It is not among the random orders yet, so that the chains of a seed stay the same.

## A host that is silent at one question (part 2), on the scripts of 7d1ce09

Nothing was found: no folder was replaced, moved or changed because of a silence, no skill passed for gone, no file of the author's for an edit, and in the end each folder and `status` were those of the same chain with all answers. What was run, in Linux: the groups `silent` and `silent-git` (61 chains, no connection at each of 1,040 questions) and `refused` and `refused-git` (61 chains, a 429 at each of 1,040). Windows: 6 of these chains, 113 questions, with the same result.

The step does find such faults. Two were put into copies of the sh script:

- The one that `dc5cf62` has mended (`all_read` is not cleared between two attempts): `old: changes tool, changes tool, days pass, on by address, moves, comes, puts former in claude, day silent anywhere`. At most of the 24 questions an old `tool.sh` passes for an edit of the person's, and the copy stays at the former version, "up to date".
- No answer about a file counts as "there is no such file" (`unanswered` made empty): `far behind edited with own: on by address refused anywhere, again`. The folder of the person's is taken for another skill and replaced, `login.txt` is lost.

**Limits of the step, for whoever relies on it:**

1. *One silent question is often got round:* where the feed of GitHub does not answer, the script asks the counted lookup instead, and learns the same. So a fault behind both is reached only by a neighbouring question. The step `cut off at N` reaches it: see above.
2. Questions that are sent together come in another order each time, so of these now and then one is never silent in a run; it is then named under the chain, "always answered".
3. GitHub alone: the chains have no skill from GitLab or Codeberg.
4. The program's own renewal is asked for in these starts too, but the stand-in has no such repository, so only "there is none" and silence are seen there.

## The checks for the new promises (part 1)

They were tried on `7d1ce09`, which does not know of moving yet, and on `1c07032`, where single files are moved but not whole folders. What is odd there and belongs to steps still to come (whole folders, versions, clones) is not listed.

**For the builder, on `1c07032`:**

1. A start that is killed after it has made the folder for temporary files and before it has moved anything leaves that folder there, empty; the next start makes another. `old: on, edits, new version, comes broken at 14, day` (the same at 15 to 17). Nothing of the person's is touched.

**Seen on `7d1ce09`, to be looked at again once clones are done:**

2. `other clone new file: install`: "What lies there now stays until the new version can be put in its place" is said although ours has been put there in the same start.
3. In a folder that cannot be written to the shell's own complaint ("mv: cannot move …", "rm: cannot remove …: Permission denied") stands in the answer, besides the program's sentence; seen on both commits: `its clone with own, claude link to other clone: in use, install other`.

**The wait by the site's own log** (`BY_LOG` in `tests/paths.py`; None: a version may come by either count, True: by the log alone). With True today's version is odd in 10 of the 22 chains, as it should be: a version that has lain there for days waits once more, and one that was up two days ago, withdrawn, and published again an hour ago passes for old when the skill is turned on: `plain: new version, days pass, withdrawn, one day, published again, half a day, on, comes`.

**What the promises leave open, and how the checks take it:**

- A file of the person's own where the author brings a folder of that name: moved, for there is no other way. (The lead's answer to [D 1] speaks of a file under the name of a file, and of a folder in the way.)
- `install` with the address, and a file of the person's own under a name that the version has too: moved, by "every file of the skill that is not as the author has it".
- A clone with git's own lock left in it, or with a commit that only a tag has: may stay or be moved away as a whole.
- An old copy that is exactly the author's and goes from a second folder (Codex): may be deleted instead of moved.
- An edit in a clone after a kill in the middle of git's update: git may refuse because of it, as ever, or it is moved away.
- After a kill the answer of the next command need not say where the former skill lies, if the note does.
