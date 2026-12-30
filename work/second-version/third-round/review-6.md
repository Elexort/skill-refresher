# Review of the rule for ordinary folders, and of 17, 18, 21 and 22

By the same reviewer as `review-5.md`, a separate agent on Opus. Reviewed is the frozen copy of 30 December, not a commit: both scripts, `tests/`, README, CHANGELOG, the skill for agents, against the state before it.
Tried on Windows 11 (PowerShell 5.1) and in WSL (dash, mawk), on a copy, in made-up home folders with the suite's stand-ins. "Reproduced" means seen on both systems, unless said otherwise. "New" means that the state before did it right, or could not do it at all. Lines are those of the frozen copy, `skill-refresher.sh` first.

How the two main questions were tried, besides probes for single cases:
- **The first `add`:** 210 random histories in WSL, 60 on Windows (2 to 6 versions, SKILL.md changed or not, files that come, change, go and come back, the skill moved, all three hosts, CRLF copies, copies with edits and files of the person's own). The copy of any version is turned on, and the folder is compared with what the table asks for.
- **Breaks:** the program is killed before its first, second, … change of a file outside the temporary folder, up to the last, each time from the same beginning.

## Must fix

**1. A copy of a version that came out within the wait does not become the new one** (`spans`, 1472, and `what_it_has`, 1410; `Add-Spans`, 1649, and `Find-Base`, 1589). New, reproduced. The brief calls this the worst of all.
- a) GitHub: versions 1 and 2 are old, 3 came out yesterday and brought `new.sh`, 4 today changes it. An unedited copy of 3; `add ADDRESS`, then two days: SKILL.md is of 4, `new.sh` stays of 3 for good, and `status` calls it "your own". With `install ADDRESS universal` it is the same, though nothing waits there: "files that somebody had changed were replaced", and `new.sh` stays old.
- b) All three hosts: the same, but SKILL.md is the same in all versions. After `add` and the wait every file that 4 has changed stays of 3, `status` says "up to date" and "changed or damaged: new.sh, x.sh". `install` does it right.
- c) An unedited copy of an *old* version, and the skill was moved to another folder within the wait: the files changed since stay old, as "edited" (seeds 1011, 1033, and, with an edited copy, 1047 of the random histories, one for each host; WSL).
- Why: while something waits, only what is older may be read, and that is right. But "not found in what may be read" is then taken for "the author never had it", the base is written into the state, and nobody looks again when the wait is over. And `spans` reads from before the wait even where nothing waits.
- What I would do, tried in the sh script:
  - where nothing waits, begin at `HEAD` and leave the young ones in;
  - where something waits and a file is found nowhere, answer 3 ("nobody can tell while a version waits") and write no base. The run after the wait looks once more.

  With this a) and b) come out right on all three hosts, and of 60 random histories with young versions only findings 3 and 8 are left. An edited copy then has no base while a version waits; nothing is replaced in it meanwhile.

**2. An edited copy that was put off is updated by half and stays so** (`first_look`, 1389; `Find-Bases`, 1565). New, reproduced.
- How it shows: all four cases of finding 1 of `review-5.md`. The key is safe now, but SKILL.md stays the old one, for good, beside the scripts of the new version. `status`: "these files are your own, though the skill has some of the same name: SKILL.md", and "up to date".
- Why: on the day of the consent the folder is in `dir` as `add`, so it gets the base 0, "nothing of the author's". When the wait is over `first_look` knows it as this very skill and makes it `new`, but the base 0 is still there, so nobody asks what it has, and every file that differs passes for the person's own.
- What I would do: take the base away at that moment (`set_base "$its_dir"`; `Set-Base $w.Path`, beside the line that writes `yes`). Tried in sh: all four are right.
- The new checks for finding 1 of `review-5.md` should look at SKILL.md too, not only at `.env`.

**3. What the author has taken away stays, if SKILL.md did not change with it** (`names_of`, 1454, `fits_better`, 1458; `Join-Fit`, 1639). Reproduced.
- How it shows: version 1 has `gone.sh`, version 2 is without it but has the same SKILL.md, version 3 changes SKILL.md. An unedited copy of 1; `add ADDRESS`: `gone.sh` stays, and nothing says so. In the random histories where no version was young it is all that went wrong but for finding 8: 11 of 150 in WSL, 3 of 60 on Windows, the same three.
- New where SKILL.md was changed later (the state before took the list of the first version with this text, so the file went). Where SKILL.md is the same up to now it was so before.
- Why: only files that one of the lists read so far names are looked at. The list taken is that of the *last* commit with this text, and a file that had gone by then is in none of them.
- What I would do: if the folder has files that no list names, read one list more, that of the commit that brought the text (`at_text`). One counted request, only in such folders. A file that came and went between the two stays unknown; then the answer should name it, as it does for edited copies ("but not in this version: …").

**4. `install ADDRESS` stops the updates of a skill with a file of Git LFS** (`ready`, 1351, `plan`, 1511; `Get-Ready`, 1534, `Get-Plan`, 1695). New, reproduced. On Windows the reason given is another one, just as wrong: "cannot write there: Buffer cannot be null".
- How it shows: the list has the pointer, the folder the real file. `add` and new versions work as the table says. Then `install ADDRESS universal`, which `status` itself proposes: "not finished, it will be tried again by itself: GitHub did not answer, or there is no network". From then on nothing comes, though the pointer stays the same; `add demo` does not help, only turning off and on.
  The same if the person has deleted the real file: "GitHub did not answer".
- Why: with "all" the plan wants the pointer, `ready` answers 3, and where the version is the installed one `settle` takes every failure for "no answer". The "all" stays in the state.
- What I would do: a pointer never takes the place of a file that is there, with "all" neither: leave the file and say why. And let `settle` tell 3 from 1 there too, so that the reason is told.

## Should fix

**5. A large edited file: every version of it is downloaded** (`author_ever`, 1483; `Test-AuthorEver`, 1664). New, WSL. A file of 3 MB with eight versions, edited: 24 MB. On GitHub up to 20 changes are fetched at once, for 90 MB that is 1.8 GB; if it does not end within the 300 seconds it counts as no answer, and the skill can never be turned on. GitLab and Codeberg tell the hash without the file.
Above some size I would not ask, but take the file for the person's and name it. That is a rule by which the program decides, so the lead should agree to it.

**6. What `status` and the answer say of damaged files is not so** (`unlike`, 2066; `Get-Unlike`, 2262). Reproduced. For a missing file, an empty one or one of zeros: "They stay until the author changes them". They do not: `add demo` brings them, and so does the next version. README says "is brought again" without saying when: three daily runs did not do it.
I would name these by themselves: "missing or empty: …; to have them again: `add demo`".

**7. "It had not been installed yet" of a skill that was installed** (`remove`, 2721; `Remove-Skill`, 2858). Reproduced. The skill was on and up to date, the person deleted its folder, `remove demo` says so. The question is only whether a SKILL.md is there. Say it only if every folder is still `add`; else "it is in none of its folders any more".

## Remarks

**8. An edit stays although the author has changed that file since,** if nothing else in the folder tells which version it was. SKILL.md is the same from version 3 to 6, the file was changed in 4; a copy of 3 with this one file edited counts as a copy of 6 (seeds 136 and 1031). It errs on the safe side and `status` names the file. The same with an empty SKILL.md: one common file is enough to take the latest version for the base.

**9. After a rewritten history an unedited old copy stays old.** The new history has one version, whose SKILL.md is much like the copy's: it is taken for the base, so every file of the old copy counts as edited, SKILL.md too. The answer: "The latest version is installed", and then the names of all its files. New: before, they were all replaced. The letter of the brief allows it ("none that is like it").
But if the folder has hardly a file in common with the version that is most like it, "nobody knows" would be truer, and then the version's files go in. WSL.

**10. A changed copy of an empty SKILL.md is called** "another skill of the same name, or one changed by hand" when it is repaired. Better "whose SKILL.md was empty".

**11. An unreadable SKILL.md:** nothing is lost any more, but `grep: … Permission denied` still stands in the answer, and the reason given is "GitHub did not answer". WSL.

**12. `remove` killed at its very end on Windows** leaves `~\.skill-refresher\demo` without `leaving`, since that file is deleted before the others. The task has gone by then, so this is only an empty folder with an old SKILL.md; `uninstall` takes it along. Deleting `leaving` last would do it.

**13. Requests and time.** Counted requests at GitHub of the first `add ADDRESS`, before / now:

| The copy | unedited | two files edited | three of the person's own |
|---|---|---|---|
| 3 files, 4 versions | 3 / 4 | 3 / 5 | 3 / 4 |
| 30 files, 12 versions, 8 files change each time | 4 / 6 | 4 / 6 | 4 / 6 |
| 10 files, 30 versions, SKILL.md changes every sixth | 4 / 5 | 4 / 8 | 4 / 7 |

All requests of the last line: 28 before, 33 to 49 now. A daily run costs what it did. A skill of 500 files in WSL, before / now: `add ADDRESS` 10.5 / 13.2 s, `status` 0.0 / 1.5 s, `add demo` 4.7 / 9.6 s. That is all bearable. `status` now reads every file of every folder, so with weights of 10 GB it takes many seconds: `busy` should say so.

**14. A simpler way?** I see none that keeps the promise: SKILL.md alone does not tell the version. What could be simpler: `old` (all versions mixed), `base` with `base_files`, and `own` now say in three ways what a folder may have. `old` is needed only for files that were asked about one by one; if they were written into the base of their folder, `old` could go. Not now, but a line for debt.
`what_it_has` with its helpers is some 120 lines with a state of its own in eight files of `$T`; it deserves a paragraph in `ARCHITECTURE.md`.

## The findings of `review-5.md`

| Finding | State |
|---|---|
| 1 put off, held only against the version that comes | the key stays in all four cases; the copy is not updated: 2 above |
| 2 damaged SKILL.md | done |
| 3 a list cut short | done, with its own words |
| 4 `untold` | done, on both systems |
| 5 a waiting version downloaded on GitLab | done |
| 6 unreadable SKILL.md | done, but for the words: 11 above |
| 7 a copy in a program's second folder | done: it is kept up to date |
| 8 documents | README done; `ARCHITECTURE.md` was not in the copy |
| 9 a history read twice | left, as the state file says |
| 10 `add` refused for a young repository | done: put off |
| 11 the first forty decide | done |
| 12 shortened copies, rewritten history | README names the rule |
| 13 an author who pushes every day | left |

## The points of the brief

| Point | State |
|---|---|
| Missing: it is brought | holds, by `add` or with the next version |
| Unchanged by the author, edited: stays | holds: `add` once more, off and on, a copied folder, the daily run |
| Changed by the author, edited: theirs | holds, but for 8 |
| The person's own file of that name | holds, also when the author drops it and brings it back; forgotten when it is gone |
| Not in the new version: goes, or stays if edited | holds from a known version on; open for the first `add`: 3 |
| Never had: stays | holds |
| `install ADDRESS` brings all and names them | holds; open: 4 |
| `status` names what differs | holds; the words: 6 |
| The base belongs to one folder | holds, two folders with different versions and edits |
| The first time | open: 1, 2, 3 |
| No answer: nothing is replaced | holds: `raw`, the feed, the API and the one file each silent in turn |
| What waits is not downloaded | nothing found, in `add`, `install` and the daily run |
| Git LFS | the pointer that stays, and the one that changes, hold; open: 4 |
| Empty or zeros | holds |
| 17 | holds, see below |
| 18 | holds: 8 moments of `remove` in WSL, then `status` or `uninstall`, no task left; also from a run of the scheduler and from the dialogue |
| 21 | read; the words fit |
| 22 | holds: with another source the consent has no effect, and the foreign skill there keeps its files |

## In order

- Breaks, sh. Two folders with different bases, edits and a file of the person's own. An update killed at each of its 45 moments: the next day all is as if nothing had happened; the same if a newer version has come out meanwhile; and `remove` afterwards leaves each folder whole, old or new, with the edits, and no working folder.
  `install` killed at each of 49 moments, then `remove` or `install` again; a change of source at each of 45, then two days: nothing wrong.
- Breaks, PowerShell: an update and then `remove` (22 moments), `remove` and then `status` (7), a change of source (24): nothing wrong but 12.
- In all probes that ran on both systems the two scripts did the same.

Not checked: the suite itself (it runs elsewhere), macOS, bash 3.2 and the BSD tools (nothing found by reading), the real hosts, a full disk, files over 2 GB (`Complete-Broken` reads them whole with `ReadAllBytes`, which fails there; then the update stays half done, by reading), Windows for 1c, 5, 9 and 11, a kill of an update followed by a newer version on Windows.

# The second look

On commit 12a103c. What was tried on the frozen copy before it (`snap7`) is named as such. Sorted as asked: losses, folders left half done, broken promises; then the rest.

## Losses

**15. A file of the person's own is written over at the first `add`, if a later version with the same SKILL.md has a file of that name** (`what_it_has`; `Find-Base`). Reproduced (histories 3020 and 3042, both on GitLab).
- How it shows: SKILL.md is the same in versions 2 and 3; 3 brings `f g.txt`. A copy of 2, into which the person has put an `f g.txt` of their own. `add`: the base becomes 3 (the last with this text, most files in common), so `f g.txt` counts as an edit of the author's file, and the next version that changes it puts the author's there. Nobody says so when it happens in a run of the scheduler.
- 3020 was so on the first copy too, I had not hit it. 3042 is new since the fix of finding 1: there version 2 came out within the wait. Before, the base was decided at once, now after the wait, when the later version is the first one looked at.
- What I would do: a file that the author never had like that, and whose name is not in the *earliest* version with this text, may be the person's own as well as an edit. Then it goes into `own`: it stays, and `status` names it. For "earliest" follow the text back over a move (`further`), and take the last row of the run, not the first: the rows begin with the newest.
- Tried in sh: both are right, and nothing is lost in any of 210 histories. The price: an edit in a file that came in without SKILL.md stays though the author has changed the file since (history 79), on the safe side.
  My trial read the earliest list in the place of the one read now for finding 3; then a file that came in later and went again stays (history 3010). So read both.

**16. Finding 35 of the chains is still open:** a skill of their own that the person puts into the folder after a break is written over, by the next day's run and by `add NAME`. WSL: 17 of 38 moments of an `install` that replaces another skill. Then `install` into another program, and `remove`: nothing is lost at any of the 38 moments. What `findings.md` expects there is right, I would do that.

## Left half done

**17. A change of source is killed, and the person goes back: a mixture that stays** (`put_back`; `Restore-Skill`). New with 31, reproduced.
- How it shows: the skill is on from A. `add` with the address of B is killed after the first file was moved, up to the moment the state is written (8 of 28 moments in sh, 6 of 13 in PowerShell). Then `add` with the address of A: the scripts are A's, SKILL.md is B's, for good. "The latest version is installed, but not all its files are the author's". `install` with the address puts it right.
- Why: `put_back` finishes the change to B on the disk, but writes nothing into the state. The base of the folder is still A's version, so B's SKILL.md counts as an edit of a file that A has not changed.
- What I would do: after finishing, where the folder wants no file any more (`plan` against `$T/file` has no line `put`) and it is not in `way`, make it `ok`, give it the version for its base (`has_version`), and save. It has to be asked by the plan, not by the working folder: that is gone at the last moments. Tried in sh: 0 of 28, and the three other last words (`install` of A, `add NAME`, B once more) stay at 0.

**18. Git LFS: `install` into one more program stops the updates of all folders** (`turn_on`, `settle`; `Enable-Skill`, `Update-Copies`). Reproduced. Left of finding 4.
- How it shows: the skill has a pointer, the folder the real file, all is well. `install ADDRESS claude-code`: "not finished: it has a Git LFS pointer in place of a file", code 1, nothing is there. But the new folder is in the state now. The next version, with the same pointer, does not come to the *old* folder either.
- What I would do: refuse before anything is written down, as for a skill that is not on yet ("cannot be installed: … Nothing was changed"): the condition there asks for `fresh`, it should hold for every new folder.

## Broken promises of README

**19. `install ADDRESS` does not bring the author's files if a version waits and the copy is edited** (`turn_on`, the loop under `repair`; `Enable-Skill`). New since the fix of finding 1, reproduced on all three hosts. "Done. demo will be there as soon as its version has waited". It comes, but the edited `k.sh` stays the person's: the folder has no base yet, so there is nothing to write "all" to, and the wish is forgotten. It should be kept until there is a base.

**20. A folder inside the skill that may not be read stops `add` on Windows** (`Test-Unnamed`). New since the fix of finding 3. "Exception calling "GetFiles" … is denied", nothing is updated; before it was. In sh it works, but `find: … Permission denied` stands in the answer (`unnamed`: `2>/dev/null` is missing). What cannot be read should simply not count.

## The rest

**21. What the author has taken away still stays in some copies:** after a move with the same SKILL.md (histories 5011, 5016; the remedy of 15 puts these right), if SKILL.md went back to an older text (3039), if a file came and went between two versions with the same text. In a run of the scheduler nobody names them. Only leftovers, nothing is lost.

**22. After a rewritten history** old files stay as README says now, and the answer names them. In 40 such histories nothing of the person's was lost.

**23. An unknown large file costs one counted request for each version of the same size:** 12 for eight versions of 3 MB that are all equally long, 5 if they are not. Nothing large is downloaded in vain any more.

## What of the first look is done

| Finding | State |
|---|---|
| 1 young versions | done: all cases on both systems; left are 15 and 19 |
| 2 put off, half updated | done |
| 3 taken away without SKILL.md | done but for 21; its side effect: 20 |
| 4 Git LFS | done for the folders that have the file; left: 18 |
| 5 large files | done |
| 6, 7, 10 | done |
| 9 rewritten history | done as decided |
| 11 unreadable SKILL.md | done by reading |
| 12 `leaving` last | done: at the very last moment only the empty folder is left |
| 8, 13, 14 | left on purpose |

## How it was tried

- **Random histories**, now also with a look at what is asked for before the wait is over, and `add` once more at the end. On the commit in WSL: 150 with young versions, 60 without, 40 with a rewritten history; on Windows the three doubtful ones and 14 rewritten, with the same outcome as in WSL. On `snap7`: 450 in WSL, 60 on Windows.
  But for 8, 15 and 21 all came out as the table wants. Nothing of a version that waits was downloaded, its SKILL.md neither. `add` once more changed nothing.
- **Kills on the commit.** WSL: a change of source, then four last words (28 moments each); another skill that gives way, then eight (38 each). Wrong only 16 and 17. Windows: an update, then `remove` (22 moments); a change of source, then two days (18); the four last words (13 each); another skill that gives way, then the next day, or `remove` (20 each). Wrong only 17.
- **Kills on `snap7`.** WSL: all those of the first look again, nothing wrong. Windows: an update, then `remove` (22), `remove`, then `status` (7).
- `goes_over`: a login, an edit and a file of the person's own survive the change of source and the way back at every one of these moments.
- The two scripts differ only in 20.

Not checked: on Windows 16 and the other last words after another skill gave way; the remedies of 15 and 17 in PowerShell, those of 18 to 20 anywhere; the whole suite; macOS.

# The third look

At commit `4e4c94f`, against `12a103c`. 15, 16, 17, 19 and 20 are mended in both scripts, 18 in the sh script only. New are a folder that is never updated again (24), a loss (25) and a half-done one after two breaks (26); all three were there before this commit too. Numbering goes on; A is the skill's own source, B another one of the same name. Line numbers are those of the commit.

## Losses

**25. What a person puts into a folder that has no SKILL.md yet is deleted with it.** `aside_again` (sh 2830) / `Restore-Aside`: `rm -rf "$d"` before what was put aside comes back.
`install A claude-code` in place of somebody's own skill, killed between "put aside" and SKILL.md; the person puts `key.txt` there; then `remove`, `install A codex`, or an address by `add`: `key.txt` is gone without a word. The next day and `add NAME` keep it. Seen in both scripts at every such moment (Windows: 2 of 18 for `remove`, 5 of 18 for the other two).
Remedy, not tried: before the folder goes, move into the one put aside whatever is not a file of the list (`file`) nor `.skill-refresher`, where the name is free; where it is not, leave the folder and name it. Rare: the person has to work in a folder that is half empty.

## Left half done

**24. After a wrong address the right one leaves the old files for good, and says that all is well. No kill is needed.** This is the one to mend first.
On a computer with an old copy of A that is not on yet:

1. `add B`, or `install B universal`: "not finished", because a file of the folder is open in some program (Windows), nothing may be written there, or it was killed.
2. `add A`, or `install A universal`: "The latest version is installed", code 0.

SKILL.md and every file changed since the copy was made stay old, new files of the latest version come in: a mixture. Later versions pass these files by as well. `status` says "up to date" and that they "count as your own", which they never were.
Seen in both scripts: with the folder in use, both commands, each time, and still after one more version; with a kill at 21 of 39 moments (sh, `add A` and `install A` alike) and 15 of 33 (ps1, the same two), the first of them before anything in the folder is touched. `12a103c` does the same.
Cause: for a folder that is to give way the state gets `base 0 edits`, "there was nothing before" (sh 1453). The old skill stays or comes back, the line stays too, and the search of the other source takes it for an answer (sh 1451: only a folder without a base is looked at). Against an empty base every file that differs is the person's own.
Remedy, tried in sh: in `put_back`, after `aside_again`, for each `way in FOLDER` with nothing aside, a SKILL.md there and base `0`: `set_base "$d"`, then `save` if anything changed. With it 0 of 39 for all four pairs of commands, the folder in use comes out right too, and the 4 × 28 moments of a change of source stay right. In `Restore-Skill` the same place; not tried.

**26. A change of source broken off, then `remove` broken off: a mixture, and nobody knows of it.** `finish` / `Complete-Broken`, called by `remove`.
`finish` takes the prepared files into its own temporary folder (ps1: into memory), clears the working folder and lays them out again. Killed in between, they are nowhere. The next command goes on from `leaving`, finds nothing to finish with, asks no host, and deletes the state: files of B beside SKILL.md of A, "no skill is kept up to date".
Seen in sh at 2 to 4 moments of 20 to 28, in ps1 at 2 to 4 of 12 to 14, if the change had been broken off while files were being moved.
Remedy, not tried: `finish` moves the files that already lie in the working folder, and clears it only after the last one. It takes two breaks in a row: whether that is worth it is for you to say.

## Broken promises of README

**18, still open in the ps1 script.** `Enable-Skill` (2345) refuses if `$X.refused -ne $unfit`: the text of the refusal is compared with the one from before. If the version that waits is refused for the same file, which is the usual case with Git LFS, the texts are equal.
On: A with `w.bin` by LFS; a new version with another pointer comes out; `install A claude-code`. sh: "cannot be installed … Nothing was changed", and the version after it, with the first pointer again, comes to the folder that has the file. ps1: "not finished", the new folder is written down, and from then on that later version is refused for all folders.
Remedy: empty `$X.refused` before `Get-Ready`, ask whether it is set after, then put the former text back; as `late` does in sh.

## The rest

- 27. `install A PROGRAM` killed after SKILL.md was placed, before the state was written; the person edits SKILL.md; the same `install` again: the edit counts as their own and stays, though the command promises the author's. sh 4 of 35 moments, ps1 6 of 18. The same `base 0` as in 24. Nothing is lost.
- 28. The same break and edit, then `remove`: at one moment the empty-handed working folder `.skill-refresher` stays inside the skill. Both scripts.
- The price of 15, as README now says: an edited file under a name that came in later than the text of SKILL.md counts as the person's own and is not updated any more (3004, 3006, 3014, 8016, 8060, 9076). Files that the author has removed since may stay behind and are named (3039, 5016 and others), as before.

## The findings of the second look

| finding | state |
|---|---|
| 15 own file written over | done: 3020, 3042 and 8044 (lost on `12a103c`) come out right |
| 16 a skill put there after a break | done: the next day, another program, `add NAME`, `remove`, 38 moments each in sh; in ps1 the first three, 20 each |
| 17 a mixture after going back | done: 4 × 28 moments in sh; the way in through a copy that is not on yet: 24 |
| 18 Git LFS and one more program | sh done, ps1 see above |
| 19 `install` while a version waits | done on all three hosts, both scripts |
| 20 a folder that may not be read | done, both scripts |

## The questions of the brief

- *Written over or lost:* 25. *A mixture:* 24, 26.
- *Put aside for good without being named:* not found.
- *In good order, but left alone or refused:* 24 (its files). A newer version that comes out after the break, and an edit of our SKILL.md after it, do no harm but for 27 and 28; nor does a skill of the person's whose SKILL.md is the author's text.
- *Downloaded while it waits:* nothing, in all the random histories.
- *Both scripts alike:* they differ in 18.

## How it was tried

- **Random histories** in WSL: 190 with young versions, 180 without, 40 rewritten; no loss. The same 240 on `12a103c`: the same outcome but for 8044 (mended) and 8016, 8060 (the price).
- **Random orders of commands**, new: two sources, two folders, two to four commands or doings of the person, most commands killed at a random moment, then a last command and two days. 500 in WSL, 60 on Windows. They showed 24, 25 and 26. The rest of what they reported was the probe's own expectation: a copy that is no longer on goes whole when an address is given.
- **Kills at every moment** in WSL: an update with three sequels, `remove` with two, an installation with two, a change of source with four, a skill that gives way with four, and with another skill put there with four; a newer version after the break; an edit after it with six sequels; the author's SKILL.md in the person's own skill with four. On Windows: a skill that gives way with four, and with another one put there with three; the edit with six; 24 with two.

Not checked: on Windows 24 after `install B` by a kill (with the folder in use only `add B` was tried in either script), `remove` after a skill was put there, random histories; a clone put aside with new files, but for `status` and `add`; the remedies in PowerShell; the whole suite; macOS.

# The last look

At commit `37f2bc6`, only its difference from `4e4c94f`. **18, 24, 25 and 26 are mended in both scripts. By the line drawn for breaks (without one, or one followed by the next day or one command) nothing is left to mend.** What follows needs a doing of the person's in the half-done folder, or a second break; it is only named. A and B are the two sources, as above.

## Named

- **29. The folder whose agreement has become void is written into all the same, if an old copy of A was put aside.** New with this commit, and one line mends it. `add B` broken off, `key.txt` put into the half empty folder, then `add A`, `add B` or `install A universal`. The old copy comes back with `key.txt`, but new files are put beside its old ones, which count as the person's own from then on: the mixture of 24. With `add B` those are files of B inside a skill of A, though nobody has agreed any more. sh: 12 of 39 moments for each of the three, that is, wherever the folder was half empty. ps1 not run; its code is alike.
  Cause: the line `way` goes, `dir add FOLDER` stays, and to `first_look` "add" means "there was nothing" (base 0).
  Remedy, tried in sh: where `way` loses the folder in `put_back`, turn its `add` in `dir` into `new`. Then 0 of 39 for `add A` and for `add B`; the third was not run with it. In `Restore-Skill`: `$d.Was = 'new'` for these; not tried.
- **30. A loss after two breaks.** `bring_back` moves the person's file into what was put aside; broken off before the state is written, nobody knows of it: the next day's run goes on by the old agreement and deletes what was put aside, `key.txt` with it. sh 3 of 38 moments, ps1 3 of 7.
- 31. If the person's file has a name that the old skill has too, nothing comes back: it is said where the old skill is, once. After `remove` it stays there for good, and `status` does not know of it. After an address "Nothing was changed" is said, and the next day B is put in place as agreed at first. The person's new file is kept each time. By reading: a `.DS_Store` that the Finder makes on both sides is such a name.
- 32. By reading: if moving fails halfway (a file where the person has a folder of that name), sh gives the reason of 31, ps1 says nothing, for `Restore-Aside` swallows the error. What was moved so far is in the folder put aside, as in 30.
- 33. By reading: `finish` does not look whether `cp "$f" "$T/got/$h"` succeeded. On a full disk half a file would lie there under the right hash, and be put in place. It was so before; `|| rm -f "$T/got/$h"` ends it. ps1 holds the files in memory.

## The questions

- *Can `bring_back` lose or misplace a file, or leave neither skill:* not after one break. Between deleting the half-done folder and the move the old skill is whole beside it, and the next command brings it back. Else 30 to 32.
- *Never updated, or replaced without agreement:* 29. Without a file of the person's in there, no.
- *Can `keep` put a wrong or half file in place:* no, but for 33. What is prepared goes by the hash of what is really in it, so half a file has another name and is not used; the numbers are counted apart from the hashes.
- *Both scripts alike:* yes, but for the words in 32; ps1 also leaves the folder alone if there is a link to a folder in it, where sh moves the link.
- *18:* the refusal of the waiting version is asked for apart and put back, the same in both.

## How it was tried

- 24 with the four pairs of commands, a kill at every moment. sh: 4 × 39, all right. ps1: 4 × 33, all right. With the folder in use instead of a kill, `add A` and `install A universal` after `add B`, and one more version: right in ps1.
- 18: a waiting version refused for the same file, then `install`, then a version with the first pointer: right in both.
- 25, sh: a file put into the half empty folder where somebody's own skill gave way, then six sequels, 35 moments each: kept each time, nothing left behind.
- `finish`, sh: an update, then `remove` (45); an installation, then `remove`, or the same again (49 each): right.

Not checked: 26 by a kill of `remove` after a broken change (two breaks; by reading it is right); 25 in ps1 by kills; the remedy of 29 in PowerShell; the whole suite; macOS.

# 0bf99b8

Only its difference from `d4b3521`. **No loss that the program named would not bring too, no half-done folder, and both scripts do and say the same.** One sentence of README does not hold (34); 35 is only words.

- **34. `--all` also replaces what was edited in the folder of a program that is not on this computer.** A broken promise of README, or a word missing there; new with this commit.
  See it: `~/.codex` holds nothing but `skills/demo`, an older copy with changes of the person's in `SKILL.md` and `x.sh`; the shared folder has the skill, or is empty; `install U --all`. Both changed files become the author's and are named, "installed: Universal, Codex", and nothing says that Codex was not found. On `d4b3521` the copy was left alone, and it was said. Seen in both scripts. "Choose all" goes the same way by reading.
  README: `--all` is "every program found", and a program counts as found if its folder has something besides skills. That another skill goes from there too was so before, and README says so ("goes from there too"); for an edited copy it says nothing of the kind.
  Lost: the person's changes, as with `install U Codex`, but here nobody named Codex.
  Remedy, not tried, either: `copies_beside all` / `Add-Copies … 'all'` takes only programs for which `is_here` is true; the others go on as `none`, as before. Or README says that `--all` means the folders of programs that are not found too, if the skill is in them.
- **35. "There is no public repository maker/demo", though there is one.** Only words. The skill's repository is gone, another one has its name, and the second question of `turn_on` (`id=; about`) gets no answer: `add demo` then says that there is none, instead of that the host did not answer. Seen in both scripts with GitHub and GitLab, with a 503 to the second question; Codeberg says it rightly. Nothing is changed on the disk. Remedy, not tried: after the second question "there is none" only if its own `code` is 404, else `no_answer`.

## The questions

- *Does `--all` do and say what the program named does:* yes. 22 things in `~/.codex/skills/demo`: nothing; an older copy; an edited one; another skill; no SKILL.md; an empty one; a file; a dead link; a link to an edited copy, to another skill, to the shared copy, to a clone of the skill, to a clone of another; the skills folder a link to the shared one; a clone with a new file, with a commit, with a change; a clone of a fork, one that knows ours too; a clone of another skill; an edited copy and another skill with Codex not found. `--all` was held against `Codex`, or `Universal Codex` where the shared folder had no copy of the skill. The same files, the same exit code, the same folders in the state each time. The words differ in this only:
  - the order, "Universal, Codex" or "Codex, Universal";
  - with the name it is also said that Codex reads the universal folder, where nothing of the skill's lay in its own;
  - if the shared folder has the name without a SKILL.md, `--all` says so, `Codex` alone does not: it was not chosen.
- *Can something be lost with `--all` that would not be lost with the name:* no. An edited copy: `login.txt` stays and is named, the changed files are named. What is not pushed stays, with the reason. What a link leads to is untouched, but for a clone of the skill itself, which git updates, as README says. New files in a clone of another skill stay.
- *Choose all:* the same as `--all` for an edited copy, another skill and no SKILL.md, in both scripts.
- *An empty shared folder:* `--all` fills it as well, `Codex` alone does not, if its own copy is this skill. So Codex shows the skill twice after `--all`; it was so before.
- *Programs with two folders* (OpenClaw, Antigravity; sh only): if only the second, older folder shows that the program is here, `--all` does not make the first one, and the name does. What lies in the second one ends the same.
- *Point 2, 3 and 5:* right. *Point 4:* right on the three hosts for a repository that is gone, taken over, renamed, renamed and then taken over, but for 35.
- *29 and 33:* right by reading in both scripts. For 29 the same remedy was tried in sh on `37f2bc6` (0 of 39 moments for `add A` and for `add B`); this commit was not tried with breaks.

## How it was tried

- The table above, sh: the shared folder with an older copy, empty, with another skill, with an edited copy, without a SKILL.md; with an older copy also when the skill is on already, when it is on and a new version waits, and when a version waits and it is not on. ps1: the first three and the one without a SKILL.md. The clones of a fork: sh with an older copy and with nothing in the shared folder, ps1 with an older copy.
- The answers and folders of ps1 were held against those of sh, line by line: they differ only in the program's own path and in the line about a new terminal window.
- Four of the cases on `d4b3521` as well, in sh, to see what is new.

Not checked: an edited shared copy and a waiting version in ps1; `--all` with several programs at once that have copies of their own; `install A universal` for 29, and 29 in ps1; the whole suite; macOS.

# 66cd355

Only finding 43 (`lets_go`, `ours_so_far` ↔ `Add-LetsGo`, `Get-OursSoFar`). **43 itself is mended in both scripts, and nothing that went right before goes wrong now. One way to the same loss is left, without a break: a link that still waits to give way (36).** It was there before this commit too. One condition in one line of each script mends it; tried. A is the source until now, B the new one.

- **36. A link that was only agreed to give way: B is written into the folder behind it, or the program named does not get B.** No break is needed.
  How to get there: A is on, but none of its versions is installed yet, because the first one still waits (`add A` with an older copy at hand). `~/.agents/skills/demo` is a link to `~/Documents/demo`, an old copy of A with an edit in it. `install A universal`: "What lies there now stays until the new version can be put in its place". Before that day comes, the person goes over to B.
  - **(a) A loss. B has the same SKILL.md as the copy, as a fork has.** `install B universal`, `add B` and `install B claude-code` all write B's files into `~/Documents/demo`: `fork.sh` is new there, the edited `same.sh` is replaced (the answer names it), and the link stays. README: "the link goes, and what it leads to is not touched". Seen in both scripts, and in sh on `45be61e` as well.
  - **(b) A broken promise. B has another text.** Nothing outside is touched, but `install B universal`, `install B codex`, `install B --all` and `add B` leave the link with the old A in the shared folder and do not put B there. The answer says "Done", exit code 0, and of that folder both "stays until the new version can be put in its place" and "Left alone". The days after change nothing. Both scripts; so it was on `45be61e` (sh).
  - Cause: such a folder is in the state as `add <folder of skills>/demo`, by the link's own path, not by what it leads to. That path is one of the known ones, so `ours_so_far` takes the link for an ordinary copy: into `agreed` and `goes_over`. By `goes_over` `change_source` then strikes out the "in link …" that `survey` had just put into `gives`. So the link does not give way, and in (a) `look` finds this very skill behind it.
  - Remedy, tried in both scripts for (a), in sh for (b). In `ours_so_far`: `if [ ! -L "$mine_at" ] && grep -qxF "$mine_at" "$T/known"; then … else lets_go "$(real_path "$mine_at")"; fi`. In `Get-OursSoFar`: `if ($d.Path -in $places -and -not (Test-LinkAt $d.Path)) { $d.Path } else { Add-LetsGo (Get-RealPath $d.Path) }`. Then the link gives way with every command, `Documents` stays as it was, that is said once, and it holds on the days after. Only to skip links there is not enough: `install B claude-code` in (a) still writes into `Documents`.
    The whole suite in WSL with it: all right but for "a refusal without a date: its time is taken as it is" (`dialogue`), which has nothing to do with links; run by itself that scenario passed twice with the remedy and twice without.

## The questions

- *Can files of another skill still be written, or anything deleted, in a folder outside that a link leads to:* only by 36 (a). Else no: what lay outside was the same, byte for byte, after the change of source, two days later, after a further version of B, and after going back to A.
- *What was tried:* one link, in the shared folder, Claude Code's or Codex's; two and three links to one folder; a link to a link, within the known folders and outside; a link through a linked folder; two links to two folders; a link beside an ordinary copy; a link to a folder of another name beside it; the folder of skills itself a link, with an ordinary copy in it, with a link in it, or with a link from another program to it; the program's folder a link; an edited file behind the link; a SKILL.md that is the person's own by now; a clone behind one link and behind two, one with a commit that is not pushed, one beside a plain folder. And the link taken away, led elsewhere or replaced by a copy since the last run.
- *The folder of skills itself a link:* its copies count as ordinary ones and get B, as before. That is a known folder, wherever it lies.
- *A program that is not named:* its link gives way as well, and it gets B in a folder of its own. So `install` comes out the same whichever program is named. If the text behind the link is the person's own by now, or a clone has a commit that is not pushed, an unnamed program's link stays, "Left alone" with the reason.
- *Does anything go wrong now that was right:* no. Over all these cases, sh with `install B claude-code` and `add B` was held against `45be61e`: the only differences are the folders outside that are no longer touched, and the sentence "was only a link to …", which was missing for clones behind a link of a program not named.
- *Not a fault, but near it:* a link of a program that is not named, to an edited copy of B itself: `install B claude-code` updates that copy through the link, and a file that the author has changed since is replaced and named. No other source comes in there; it is the usual update through a link, and was so before.
- *Both scripts alike:* yes, in files, folders and words, but for the program's own path and the slashes.

## How it was tried

- sh: 22 arrangements with `install B` for Claude Code, Universal, Codex and `--all`, and with `add B`, 110 in all; 10 more with a version of B from the same day; the link that waits, 20 on this commit; B as a fork with the same text, 9.
- The dialogue: B's address pasted for a skill that is not on, and for one turned off before; `install B` without a program, each of the three answers. Both scripts.
- ps1: the 22 with `install B claude-code`, 10 of them with `add B`, the link that waits (5, and the 3 of (a)), the link changed since (9).

Not checked: breaks in the middle of such a change; symbolic links on Windows (only junctions); `CODEX_HOME` and the like; 36 (b) with the remedy in ps1; the suite with the remedy on Windows; the rest of this commit (44, 46); macOS.

# 6fe3301

"A version counts as found if at least half of the other files fit" (`half_fits`, the end of `what_it_has`, `TELLING` ↔ `Test-HalfFits`, `Find-Base`, `$Telling`). **It does what is decided, and both scripts do the same. One way remains in which something of the person's is replaced and named neither before nor after (37); this commit makes it more frequent. It wants mending. 38 is a sentence of README.**

- **37. A copy whose SKILL.md is only like the author's, put beside a skill that is on while a new version waits: its files go when the wait is over, and nobody is told.** No break is needed. Both scripts.
  - How to see it: the skill is on, a new version waits. Into `~/.claude/skills/demo` comes a copy with a line of one's own in SKILL.md and four of the five other files edited. `add ADDRESS` (or `install ADDRESS claude-code`). The answer: "demo is kept up to date from GitHub: maker/demo. A new version waits until …", nothing of that folder. When the wait is over, the daily run replaces SKILL.md and the four files. It is silent, as it has to be, and neither `status` nor a later `add` names them.
  - With a *damaged* SKILL.md the same answer has the sentence that is missing here: "What lies there now stays until the new version can be put in its place: … Until then you can move away what you want to keep." (28 in the brief: whatever is going to give way later is named at once.)
  - New with this commit: with `add`, a copy of which one or two of five files fit. There the edited files stayed before. Not new: none of five fits; `install`, which replaces edits anyway; and the edited SKILL.md alone, if at least half fit (its place is taken without a word as well).
  - Weight: a loss without a word, but only in that window of some days, and only with an address.
  - Cause: `tell_before` ↔ `Write-Before` goes only by `$T/before` ↔ `$G.WasThere`, the copies that give way as another skill or a damaged one. One that is this skill, but whose version nobody can tell while another waits (3 ↔ `$false`), is only "new" in the state.
  - Remedy, tried in both scripts, one line before "What lies there now stays". sh: `sed -n 's/^new //p' "$T/dir" | while IFS= read -r d; do [ ! -e "$d/.git" ] && still_there "$d" && short "$d"; done >> "$T/staying"; sort -u "$T/staying" > "$T/part"; cp "$T/part" "$T/staying"`. ps1: add to `$staying` the `$X.dir` with `Was -eq 'new'`, not in `$done`, with a SKILL.md and without `.git`, each once. Then the sentence comes in every case above. It also comes for a skill that is not on yet and whose first version waits, even if the copy is not edited: true, but more than is needed; `[ -z "$version" ] ||` before it would leave that out (not tried).
- **38. README says the rule only for a rewritten history; it holds for every copy with an edited SKILL.md.** "If the author has rewritten the history of the repository since, … If then fewer than half of the other files …". With the history whole, a line of one's own in SKILL.md and four of six other files edited, `add` now replaces all five and names them; before this commit the four stayed. With SKILL.md untouched they stay. This is what is decided, but whoever reads README expects by "A file of the skill that you have edited stays as long as the author does not change it" that they stay.
  Remedy: say it without the condition, for example: "If you have edited `SKILL.md` too, or it is empty or damaged, the other files have to tell the version: if fewer than half of them are as in some version, the author's take their place and are named." It can also say that a damaged SKILL.md with only very small files beside it counts as not found (one that is like it: as found); now "the same holds" for both.

## The questions

- *What is counted:* right in both. Each file once; exactly half is enough; 19 bytes are not counted and 20 are, as the file lies here (19 and a CR are counted); a file of the author's of 20 bytes that is 3 bytes here is not; empty and zero-filled ones, SKILL.md and the person's own are not; `x/SKILL.md` is.
- *Nothing left to count:* with a like SKILL.md found (the edits stay and are named), with a damaged one unknown (the author's come and are named), also for a skill of SKILL.md alone.
- *A file that may be the person's own* (a name that came in later): with a like SKILL.md it is taken out before the count, with a damaged one the count comes first. Either way what is replaced is named and what stays too.
- *A damaged SKILL.md that goes on to each file's history:* right, and the counted requests are the same: 5 with 3 files as with 30. In all, the uncounted ones too, they rise from 52 to 70 and from 79 to 205, once. With a like one: 9 counted before and now, 130 and 211 in all as before.
- *A version that waits:* a damaged copy of which nothing fits was put right at once with the installed version, and is now left until the wait is over, SKILL.md still damaged. The answer says so, and README does ("If something does not fit any version and a newer one still waits …"). For a copy of which some files fit it was so before. Only named. While it waits each day costs 5 counted requests more, as before.
- *Is anything of the person's replaced without being named otherwise:* no.
- *Does anything that was right go wrong:* of 80 random copies 13 end otherwise than on the commit before, each as the decision has it.

## How it was tried

- 220 random copies in sh, the first 60 of them in ps1: one to eight files, each as in one of three versions, edited, very small, damaged or missing; SKILL.md like, empty or zeros; histories whole and rewritten; names that came in later; CRLF; `add` and `install`. Each held against the rule computed apart, and against what the answer names; then a day later. None differs from the rule. ps1 has the same folders and the same number of counted requests as sh in all 60.
- By hand: ten cases at the edges, both scripts; a version that waits, 44 in sh, on this commit and on the one before; 12 with and without the remedy for 37, both scripts.

Not checked: GitLab and Codeberg; a file that may not be read, and links among the files (only read); the whole suite, with the remedy or without; macOS.

# dc5cf62

"sh: no answer about an older folder is not a no; remove touches nothing while another start has the lock". **Both do what the line says. Nothing that was right goes wrong. `remove` is not yet quite like ps1 (39): only named, by the lead's line about breaks.**

- **39. `remove` without the lock leaves the folder alone now, but still throws the state away; ps1 keeps it.** In sh the last lines delete `~/.skill-refresher/<skill>` with "leaving" and the other start's lock whether `quiet` or not; in `Remove-Skill` they stand under `if ($quiet)`, so that the next command goes on from "leaving".
  - What follows: if the start that has the lock comes to its end by itself, nothing. If it is ended instead (it hung, or was suspended with Ctrl+Z), the folder stays half done, with `.skill-refresher/` in it, and nothing knows of it. A later `add` clears that away, but takes the old files for edits and leaves them. Before this commit `remove` finished them itself, at the risk that this commit rightly removes.
  - Weight: small. It needs a start that holds the lock for more than 15 seconds and is then killed.
  - Remedy, tried: before the line that deletes, `[ -n "$quiet" ] || [ ! -d "$S" ] || { release; return 0; }`. After the other one was killed, the next command that goes on from "leaving" finished the folder. The new test's `not (h.root / 'demo').exists()` then has to go: it asks for just this deletion. Not tried: a real run that is downloading and goes on to its end beside the "leaving" that is left.

## The questions

- *`all_read`:* right. It is set only in `author_ever` and cleared by each `what_it_has`, as `AllRead` in `Find-Base`, where `$c` is new with each call. A second attempt, and a second folder, ask again; within one folder the older ones are still read once. The commit's own case fails with the script of before and passes now.
- *`remove` after a break, no lock or that of a dead process:* as before, byte for byte: what was all there is finished, what was not is put back.
- *With the lock of a living one:* after 15 seconds nothing in the folder is touched. A folder that was put aside is put back in both scripts even then, as before.
- *Does a caller have the lock itself, so that `remove` would now skip its work:* no, by reading: `run`, `go_on_leaving`, `remove_all` and the dialogue call it without.
- *`kept` in `tests/names.py`:* finds `all_read` in the script of before, and nothing in this one.

## How it was tried

- sh in WSL: nothing moved, one file moved, and not all prepared, each with no lock, a dead one and a living one, on this commit, the one before and with the remedy for 39; then `status`, `remove` and `add`.
- The scenarios `what_a_folder_had_before`, `what_must_not_be_forgotten`, `turned_off_after_a_break`, `both_scripts`: no failure here; three with the script of 6fe3301, the ones that the commit adds.

Not checked: 39 in ps1 by a run (only read); macOS; the whole suite.
