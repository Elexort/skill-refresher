# Report of the third round of 0.6.0

Parts 1 to 6 of `brief.md` are built, with what was decided on 30 December. Branch `dialogue`; `main` was not touched, `VERSION` is 0.6.0. Part 6 up to fae21c7 was reported and accepted before; here is what came after it.

## Done

| What | How, names in sh ↔ ps1 |
|---|---|
| After fae21c7: edited copies of old versions, only the source's main branch counts, `status` | `older_ones`, `like_what` ↔ `Find-Older`, `Find-Like`; `unpublished CLONE source\|anywhere` ↔ `Test-Unpublished`, `source_has` |
| 20 | `tagged_here`, `from_remote` ↔ `Test-TaggedHere`, `$FromRemote`; git gets no prompt and no window |
| Big files | `Get-BlobOf` in pieces: 50 MB in 0.1 s instead of 10 |
| The rule for ordinary folders | state keys `base`, `base_files`, `own`; `based`, `set_base`, `first_look`, `what_it_has`, `plan`, `spoilt`, `lacks`, `unlike` ↔ `Get-Base`, `Set-Base`, `Find-Bases`, `Find-Base`, `Get-Plan`, `Test-Spoilt`, `Test-Lacks`, `Get-Unlike` |
| Git LFS | `no_pointer` ↔ `Test-NoPointer`: a pointer that the folder's version had already never comes |
| 17 | `finish`, `aside_again` ↔ `Complete-Broken`, `Restore-Aside`; some 20 lines each |
| 18 | `remove` renames `state` to `leaving` and deletes that last; every command first goes on from it (`go_on_leaving` ↔ `Complete-Leaving`) |
| 21, 22 | the answer looks at what is there; `begun_only` ↔ `Get-BegunWays`, `Get-BegunAdds` |
| 32 (your b) | `none_fits` |
| Sizes first | `by_size` ↔ `Get-BySize` |
| 25 | `goes_over` in `change_source`: what this program has put there goes over by its list, not as a whole |
| 28, 23, 29, 30, 33, 34 | done; 24 took five lines: `status` says "it is in no folder now" |
| 31 | `put_back` ↔ `Restore-Skill`, before an address is looked at |
| 26, 27 | left, as decided |
| The five of `paths/second-look.md` | 1: `survey`, `copies_beside`, `no_skill` ↔ `Test-Targets`, `Add-Copies`, `Get-NoSkill`; 2: `what_was_there`; 3: `left_alone`: the reasons of git are told only where the clone is of the source, git is missing, or an address was given; 4: `turn_on`, `change_source`: "… has this name no longer", which is true of a renamed one as well; 5: README. Under ten lines a script each |
| 35 (`review-6.md` 16) | `only_ours` ↔ `Test-OnlyOurs`, asked by `gives_way`: what stands where something was put aside gives way only if SKILL.md is not there yet or is that of the version. `overtaken` ↔ `Clear-Overtaken` lets the one put aside go. The command that comes upon it leaves it alone and says so; given once more, an `install` or `add` with the address replaces it like any other skill of the name: that is a new agreement. New files of a clone that was put aside do not go into the person's skill, they stay where they are and are named every day. |
| 37 (`review-6.md` 17) | `put_back` ↔ `Restore-Skill` writes down what it has finished |
| `review-6.md` 15 | `perhaps_own` ↔ `Add-PerhapsOwn`: a file that the author never had so, under a name that came in after this text of SKILL.md, counts as the person's own |
| `review-6.md` 24 | the end of `put_back`: "there was nothing before" is taken back for a folder that keeps, or has again, what lay there. Without it a wrong address that could not be followed, then the right one, left the old files for good |
| `review-6.md` 25 | `bring_back` ↔ `Restore-Former`: what a person has put into the half empty folder goes into what comes back; an `install` or `add` with the address leaves such a folder alone, says so, and replaces it when given once more |
| `review-6.md` 26 | `finish`, `place … keep` ↔ `Set-Files -Keep`: the prepared files stay in the working folder until the last is in place |
| `review-6.md` 29, 33 | `put_back`: a folder that has lost its agreement counts as `new`, not as begun by us; `finish`: half a copy is not kept |
| `review-6.md` 34, 35 | `--all` takes an edited copy only of a program that is on this computer, as README says; no answer to the second question of `add NAME` is not "there is no such repository" |
| 43 | `lets_go` ↔ `Add-LetsGo`, asked by `ours_so_far` ↔ `Get-OursSoFar`: with another source a link to a folder elsewhere gives way in every folder that the skill was in, and that is said. `review-6.md` 36, the same loss by a link that still waits to give way, is mended with it |
| 46 | `add`: a skill that is on and has no SKILL.md anywhere is first finished or put back (`put_back`) |
| 44 | `wish_over` ↔ `Clear-Wish`: "the author's files in place of edited ones" holds for the start that it was said to, and while a version waits. After a break an edited file stays, and `status` names it; `install` given again brings the author's |
| `review-6.md` 18, 19, 20 | a new folder with a Git LFS pointer is refused before anything is written down; "I want the author's files" is kept (`base ? all`) until the version is known; what may not be read does not count |

## What it costs at GitHub

- The first `add` of an unedited copy: one or two counted requests more than before (3 to 6 in all, by the reviewer's table in `review-6.md` 13). A file that fits no version: one feed and a HEAD for each of its versions, not counted; for each version found one list, counted, at most five; of a file over 1 MB one list for each version of just its size.
- A daily run costs what it did.
- `status` reads every file of every folder now, asks nobody: 1.5 s for 500 files in WSL.

## What cannot be told, and what I decided

- While a version waits, a copy with a file that fits no older version is left alone until the wait is over: the waiting one may have had it so, and may not be downloaded.
- An edit in a file that came in without a change of SKILL.md counts as a file of the person's own if it was made before the first `add`: it stays also when the author changes the file, and `status` names it with what helps. The other way round a file of theirs was written over. One counted request more, two at most, and only if there is such a file.
- If such a file is kept by Git LFS, the next version comes beside it, where one with another pointer is refused else.
- Two programs, one with the real file of Git LFS and one without, while a version waits: a new folder is taken, and when the version comes it is refused for both (`review-6.md` 18 is mended where the skill has a version already).
- Before the first `add`, and after off and on, a person's own file of the name of one that the skill has cannot be told from an edited one: it stays while the author does not change theirs.
- Of versions that fit equally well the latest is taken, so an edit may stay although the author has changed that file since (`review-6.md` 8). It errs on the safe side; `status` names the file.
- A file that came and went while SKILL.md stayed the same is named in the answer, not deleted.
- In a very large repository a copy from before a move is not certain, so it stays and that is said.
- A SKILL.md that is empty says nothing of whose it is, so the folder is repaired and not replaced.
- A `SKILL.md` cut to under half of any version counts as another skill (`review-5.md` 12): anything else would be a new sign, for the developer to agree to.
- Zero-filled files come again with the next version or `add`, missing and empty ones at the next check: to look into every file every day would cost more than it gives.
- The verdict of the chain "own file, new version, days pass, install" in `tests/paths.py` should follow the brief: a file of the person's own stays with `install` too.

- A journal of git expires (90 and 30 days): what it no longer has counts as not published, so the clone is left alone.
- A clone of one commit at a tag, after a rewritten history, is left alone without an address.
- A clone with the latest version and the person's commits on top is "up to date".
- The remote of a clone whose repository has been renamed stays under the old name; GitHub leads on from it.
- A skills folder that is itself a link into a checkout is left alone. With an address a link to an ordinary folder outside goes too; what it leads to is untouched.
- `add ADDRESS` with nothing but an edited copy installs the latest version at once, like `install`.

## Debt, for `ROADMAP.md`

- `old`, `base` with `base_files`, and `own` say in three ways what a folder may have. If the files that were asked about one by one were written into the base of their folder, `old` could go (`review-6.md` 14).
- The same history is read twice at a first `add` with an address, once for the proof and once for the likeness (`review-5.md` 9).
- An author who pushes every day keeps a new folder waiting for good (`review-5.md` 13).
- `Complete-Broken` reads whole files: over 2 GB it cannot finish, and the update stays as it was broken off until the next run.
- `review-6.md` 21, 27, 28: files that the author has removed may stay behind and are named; an edit of SKILL.md between a break and the same `install` stays; an empty working folder may stay inside a skill that is turned off at one moment of a break. Finding 38: an empty folder of the skill may be left behind.
- `review-6.md` 30 to 32: small things after breaks, only named there.
- A break, and then words that say too little: what has given way is not named again by the command after the break (seven of the random chains below).
- The points of the batch of 30 December are in one commit each time, not one by one.
- `add-all` gives 0 where `add NAME` gives 1 for a skill that is refused (`review-4.md` 10); a squashed pull request stops a clone like any commit of one's own (9).

## Checked

The scripts of **feb0b1b**, the last commit that changes them:

| Where | What | Outcome |
|---|---|---|
| Windows 11, PowerShell 5.1 | the whole suite | 1138 checks, 0 failures |
| WSL, dash | the whole suite | 1125 checks, 0 failures |
| GitHub, run 52688393343, with `--real` | ubuntu, windows (48 min), macos-15 (39 min), macos-latest | 0 failures on all four (macos-latest at the second attempt, 43 min) |
| Windows, a break at every place | 'other with own: install broken anywhere, puts mine there, day' (52 places), 'old: on, other by address broken anywhere, on by address' (20), 'old, claude other with own: on, install broken anywhere, other by address' (26); for 43, 46 and 44: 'link to other: install other claude, install claude', 'old: install other broken anywhere, on' (50), 'old: install broken anywhere, edits, day' (40) | nothing odd |
| WSL, `tests/paths.py --random 150 --seed 4` | 150 chains | ten odd, no loss; see below |

In WSL on 66cd355, at every place, nothing odd: the chains for 43, 46 (68 places) and 44 (65, with `day` and with `on`), 'old with own: install broken anywhere, day' (65), 'old: on, other by address broken anywhere, on by address' (46).
Before that c261585, on which the five points were: Windows 1100 checks, WSL 1087, ubuntu, windows and macos-latest at GitHub, 0 failures; macos-15 got no machine there.

The ten odd ones of seed 4:

- Seven: after a break the next command does not name again what has given way. Only words.
- "its clone, claude link to other: …, off, edits, install other": the verdict is wrong. The clone has an edit that is not pushed by then, so it stays and the reason is given.
- "link to nothing, claude file: …, deletes folder, other by address broken at 32, install other claude": the verdict is wrong, or a question for you: the person has deleted the shared folder, and `install … claude-code` does not make it anew.
- "unknown, claude link to other: install other broken at 28, off, …": the verdict is wrong. What it finds after `remove` (`SKILL.md`, `my.sh`) is what was there before the break: it has come back, as it should.

Two more were odd on 66cd355: `mv` complained where a clone that has given way may not be written. Only that line went to the screen; it is silenced (3414243).
The screens of the dialogue have not changed but for the clock, so `menu/screens.md` stays (made on c261585; what came after it changes no text of the dialogue).

## Review

Opus, the same as mine: `review-5.md`, then `review-6.md` with six looks, each at the fixes of the one before: the fifth at 0bf99b8, the sixth at 43 in 66cd355. Not looked at again: the mends of 34 and 35 (three lines a script); that of 36, which is the reviewer's own line, tried by them; 44 and 46. All of them have scenarios.
Not mended, with the reason beside each there or above: 8, 13, 14, 21, 27, 28, 30, 31, 32.

## Lines for your documents

`ARCHITECTURE.md`, Mechanisms:

- **What a folder had before: its base** (`based`, `set_base`, `first_look`, `what_it_has`; the state's `base`, `base_files`, `own`): the only way to tell an edit of the person's from a change of the author's, for each ordinary folder by itself. It is written before the first file is replaced and goes when the folder is up to date: so it survives a break.
  Of a folder that is up to date it is the installed version. Of a copy from elsewhere it is the version with its SKILL.md that has most files in common with it, and each file that does not fit is looked up in its own history (`author_ever`). `-`: nobody can tell, the author's files go in. No base: not known yet, nothing is touched there.
- **What is to be done in a folder** (`plan`): the table of README's "What it updates", nowhere else. `edits` keeps an edited file that the author has not changed, `all` (only `install`, and an address pasted for a copy that is not from there) does not.
- **Another skill, or an edited copy of this one?** (`edited`, `like_what`, `older_ones`): held against every version, not only the latest. While a version waits only older ones are read, and what is like none is put off (`put_off`), not replaced. No answer is not a no.
- **What the source has published** (`unpublished CLONE source|anywhere`): what its main branch has or had, and what this program has brought. The only place that asks whether a commit is anywhere else.
- **Turning off** (`remove`, `finish`, `aside_again`, `put_back`): what was broken off is finished from the working folder, without a host, or put back; `add` and `install` with an address do the same first. `leaving` is the state of a skill that is being turned off: whoever finds it goes on.
- **The size before the file** (`by_size`): GitHub's `raw` tells it in a HEAD, uncounted. Of a file of the person's no version of another size is ever downloaded.

In "Placing": files whose edits stay are left out of the plan. In "Installing": a new folder gets what the others have, but what may be a changed copy of a version that waits stays until then. In "Clones": `fast-forward only` holds; tags made here count as commits of one's own when a clone is replaced.
"Whether it was edited" is to go from "Which copies are ours".

`docs/choice.md`: nothing; the choice of the source was not touched.

`docs/research.md`: GitHub's `raw` answers a HEAD with the true size if no compression is asked for (yours); a clone's remote is asked for tags with `git ls-remote --tags`, not counted.
