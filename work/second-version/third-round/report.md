# Report of the third round of 0.6.0

Parts 1 to 5 of `brief.md` are built, and part 6 but for its last point (1, 6, 7, 10: edited and own files in an ordinary folder), which waits for the developer. Branch `dialogue`; `main` was not touched, `VERSION` is 0.6.0.

## Done

- **Parts 1, 2 and the ordinary folders of 4:** accepted earlier (857f2c0 to f1e1464).
- **Part 3, a folder under git.** An update lets git try beside an edited file, and is refused only where the version changes the same file, or where there are commits that the source does not have. Before a folder is *replaced*, `unpushed` asks for an edit, a commit, a stash, also in submodules and in the repository of one that is not checked out. An update comes as a whole or not at all. The remote branch goes along; what it had before counts as pushed, by its journal.
- **Part 4, an address is the truth:** `install`, `add ADDRESS` and an address pasted in the dialogue go one way through the code (`where_it_lies`, `survey`, `yields`, `swap`). The former folder is put aside, ours comes, then it goes. The answer says what was there before, with the command that
  takes it back where that is known, and what is still there because the version has to wait.
- **Part 5:** the entry in PATH that was taken out does not come back; `add-all` names what it leaves alone; the long functions are split (8b50938).
- **Part 6:** see the table below.
- README, the skill for agents, CHANGELOG, `docs/testing.md`, `design.md`. `menu/screens.md` was made on 4147411 and is to be made anew after the last point.

### Part 6

| Number | What was done |
|---|---|
| 9, 4 | Without an address a clone with commits that the source does not have stays, and that is said, also if they are in a fork. With an address, and all pushed, git takes it to the author's version; it stays a clone, on its branch, and the answer says where the commits are now. The agreement holds for the commit that is there when the address is given: one made later stops the version again. |
| 11 | After a rewritten history only such a commit stops an update, or an edit of a file that the version changes. The sentence in README is gone. |
| 12 | "It will be tried again by itself" stands only before a reason where that can help (a network, a file in use). Else what helps is said. In the state an `error` that only the person can put right begins with `!`. |
| 13 | Git's own words, with at most five names. |
| 14 | No date that has passed. "Last checked" is the state's new `checked`, written with every check. `add` gives 1 where `install` does. |
| 5 | The version whose SKILL.md is most like the edited one, of the newest 40, gives the list of old files (`likely_files`, `Add-Likely`); what is left over is named once (`superfluous`, `Add-Superfluous`). Some 25 lines in sh, 28 in ps1, so I did not ask first. |
| 16 | done: two lines. |
| `review-2.md` 8 | A tag does not count as pushed when a folder is replaced. |

## Checked

- **Now, 351294e** (`[skip ci]`, so nothing on GitHub): the whole suite in WSL, 65 scenarios, 901 checks, no failures. On Windows the scenarios concerned, no failures: on 351294e `clones_with_commits_of_the_person`, `files_that_an_older_version_had`, `install_over_clones_with_more`, `install_over_another_skill`,
  `install_of_one_that_is_on`, `adding_again`, `a_yes_is_kept`, `breaking_off_git` (134 checks); on 53ab351, or while its last fixes were being written, the other scenarios about clones, `links_and_clones`, `cut_short`, `dialogue_addresses`, `what_status_says_of_the_time`. `tests/names.py`: no findings.
- **Before part 6:** Windows whole on 5b3762f, 860 checks, one stale wording in a test, fixed in 7f26d6c; WSL whole on 7f26d6c, 848; GitHub run 52542551751 of 7f26d6c with `--real`: Windows, Ubuntu, macos-15 passed, macos-latest got no machine twice.
- **Not checked:** macOS, bash 3.2 and the BSD tools since part 6; the whole suite on Windows since part 6; the names in a real repository with a long history. The final run is to come after the last point.

## Review

By an agent on Opus, the same through the round: `review.md` (parts 1, 4), `review-2.md` (parts 3 to 5), `review-3.md` (`add ADDRESS`, the fixes, a last look). All that must or should be fixed is, but for these:

- **For you to decide: `review-4.md`, 3.** A commit of the person's on *another branch of the source* (an author who uses their own skill and pushes to `origin/mine`) counts as the source's. If it is younger than the version, nothing comes and `status` says "up to date"; if it is older, the version comes and the commit leaves the
  folder without a word. It is not new. The reviewer, and I, would count only what the main branch of the source has or had, and leave the clone alone and say so. That turns 15 round ("a clone may stand on another branch of the author's on purpose"): such a clone would be named as left alone. A line in each script and a scenario.
- `review-4.md`: 3 must and 3 should be fixed, then 1 and 1 in the second look; all done but 3 above. The fixes of the second look (S1 to S4) were not looked at once more: S1 is the reviewer's own text, S2 and S3 have a scenario each or are one line.
- Left, only named: an own commit that the author has taken over as a commit of theirs (a squashed pull request) stops the updates like any other (9); `add-all` gives 0 where `add NAME` gives 1 for a skill that is on and refused (10); `likely_files` was not measured with a long history (11).
- Debt (13): `own_commits`, `pushed_away`, `alone` and the end of `unpushed` ask `rev-list … --not …` with four different sets of what counts as published. One function that takes the set would be easier to keep right. I would do it together with 3.
- Not done, harmless: `review-2.md` 16 (a submodule that is behind counts as edited), 19 (no long paths on Windows), 21; `review-3.md` 12 to 14. `review-2.md` 11, 12 and `review-3.md` 6, 9 stay, as you decided.

## Decided beyond the brief

- A merge, rebase, cherry-pick, revert or bisect that is not finished in a clone stops the update, and it is said.
- A clone whose repository serves other folders (`git worktree`) is not replaced.
- The clone remembers the version that it is being brought to in a ref of its own, `refs/skill-refresher/COMMIT`, only until it is there: without it, files left by a break would pass for the person's edits.
- The record of `npx skills` is believed only for the shared folder and worded "once installed from": it is kept by the skill's name alone and never renewed.
- After a rewritten history the dates of the two commits decide which is the later one, but only between two of the author's.
- A clone one of whose remotes is the source is the source's, whatever is in it. Its commits are the source's as far as the remote branches of that remote have or had them, or this program has brought them, or it was cloned from there with them.
- A clone that *has* the latest version, with commits of the person's on top, is "up to date": git refuses nothing there, and "never up to date" in the brief is about one that lacks a version.
- A clone of a fork alone, or one that still has the former address of a renamed source: none of its remotes is the source, so what is not in the version counts as the person's. For a renamed one that shows only after a rewritten history.
- With an address too a clone never goes back: if the person has pulled the version that still waits, it is left until that one has waited.
- The sentence on superfluous files is the other way round than in the brief: not "delete it if you have not put it there", but "perhaps left over, perhaps something that you or the skill have saved there: delete only what you know to be left over". The first one named `.env`, `.venv/` and saved data, which the skill had put there and not the person
  (`review-4.md`, 2). The skill for agents says to leave such files.
- With an address a link to an ordinary folder outside the known ones goes too, not only one into a repository.
- `add ADDRESS` where nothing but an edited copy lies installs the latest version at once, as `install` does.

## What it does not do

- The journal of a remote branch expires (git's default: 90 days, 30 for what is no longer reachable): after that an old commit of a rewritten history counts as not pushed again, and the clone is left alone.
- A folder of skills that is itself a link into a repository is left alone, with an address too.
- If the source was renamed, the remote branch of a clone that still has the old address does not go along.

## Lines for the lead's documents

`ARCHITECTURE.md`; the names are those of the sh script. Instead of the present "Clones", "Installing" and "An address that a person pastes":

- **A folder under git** (`pull`, `go_to`, `unpushed`, `alone`, `stuck`, `tied`; `Update-Clone`, `Set-Commit`, `Get-Unpushed`, `Test-Alone`, `Get-Stuck`, `Get-Tied`): git updates it. Beside an edited file only what the version changes is brought. Commits that the source does not have (`own_commits`; `Test-OwnCommits`) stop it, unless an address was given and they are pushed somewhere (`pushed_away`). Before a folder is
  *replaced* nothing in it may be unpushed. Whatever git cannot tell counts as unpushed. `go_to` looks afterwards whether every file is really there, because git reports success even if it could not write one, and goes back if not. All of git goes through `clone_git` (`Invoke-Git`), which keeps the
  environment and the person's settings out.
- **What was broken off in a clone** (`begun_at`, `by_whom`, `take_back`, `begun_here`; `Get-BegunAt`, `Get-ByWhom`, `Undo-Begun`, `Test-Begun`): `refs/skill-refresher/COMMIT` in the clone says to which version it was being brought. Files that are as in it, not there, or only the beginning of its text are ours, not edits: git deletes a file before
  it writes the new one. They are taken back to HEAD first, then the update begins anew.
- **An address is the truth** (`replacing`, `where_it_lies`, `name_new`, `survey`, `yields`; `$G.Replacing`, `Find-WhereItLies`, `Set-NewName`, `Test-Targets`, `Add-Way`): the one way for `install`, `add ADDRESS` and a pasted one; they differ only in where it goes (`$T/into`). `survey` changes nothing: it says what gives
  way (`gives`), what is an edited copy (`strange`, goes into `agreed`), what is left alone (`taken`, `odd`). Every skill taken up without an address begins with `take_up` (`Start-Skill`), which clears all this.
- **Giving way** (`swap`, `let_go`, `crowded`, the state's `way`; `Switch-Skill`, `Remove-Aside`, `Get-Crowd`): `way` is "in|out HASH|link FOLDER": what may go, only as long as its SKILL.md has that hash; "on COMMIT FOLDER" is a clone that may leave the person's commits, only as long as it stands there. The former folder is renamed to `.skill-refresher.<skill>` beside it until ours is in place; a break is finished by the
  next run. New files of a clone come over, an ordinary folder goes as a whole.
- **Why not** (`why`, `again`, `went_wrong`; `Set-Wrong`): a reason says what the person can do. Only where trying again may help `again` is set, in ps1 the reason begins with a blank; else the state's `error` begins with "!", and nothing is promised.
- **Which version an edited copy was** (`likely_files`; `Add-Likely`): only to know which files are left over from it, never to say whose the copy is. What waits is not downloaded for that.
- **What was there before** (`what_was_there`, `way_back`, `tell_before`; `Get-WhatWasThere`, `Get-WayBack`, `Write-Before`): only from what is written down here, no host is asked.
- **The name in the terminal** (`in_place`, `make_known`, `take_out`; `Set-InPlace`, `Write-Starters`, `Test-Starter`): where the terminal knows `~/.local/bin`, the link or the starters lie there; else a marked block at the end of the shell's file, on Windows `.bin` in the user's PATH, written once. Only what is letter for
  letter ours is taken out, so whoever changes `block` or `Get-Starter` keeps the earlier text to compare with.
- **A second look** (`look_again`; `Search-Again`): one that was not found is looked for once more in the repositories read after it; what the searches by name have said is in `$T/asked.<skill>` (`$G.Asked`).
- "Where things are": `.program/profile`, the files of the shell that have our lines, "made|kept FILE"; on Windows the starters may lie in `~\.local\bin` too.
- "Who asks": the yes to a proposed source is in `agreed`; an address is not asked about.
- "Easy to break": the keys of `$G` and `$X` do not tell capitals: `$G.Nowhere` was `$G.NowHere` (`tests/names.py` looks for it). A PowerShell `switch` over a function that returns nothing runs no branch, not even `default`.

`docs/choice.md`: a repository read for another skill is asked also after the search of its own has ended without a result; the choice concerns `add NAME`, `add-all` and the dialogue only, an address passes it by.

`docs/research.md`, about git: `checkout` and `merge` end with success although a file could not be written or deleted; `checkout COMMIT -- .` writes over files marked `assume-unchanged`; a renamed file is in neither the added nor the deleted ones of `git diff` unless `diff.renames=false`; in the repository of a submodule `HEAD` is also a
file, so a revision needs `--` after it; `git add` under `core.fileMode=false` loses the mode of a program; names with a quote mark are written in quotes unless `-z` is given.

## The chains (`tests/paths.py`)

`tests/paths.py clone` in WSL on 351294e: 160 chains, 40 odd; on 7f26d6c 254 chains of both kinds, 15 odd. No "LOST". All 40 were gone through by their reason: 39 follow from decisions of part 6 that the verdicts in the file do not know yet, one is number 15. I did not touch the file. What has to follow, for its owner:

- *"updated although the histories have parted, and there is an edit"* (13) and *"updated although there is a commit that is not pushed"* (2, on another branch): right by 11.
- *"version 2 was not put there, though nothing of the promises stands against it"* (9) and *"once all is pushed or taken back, the next day should have brought version 2"* (17): right by 9, a commit that is pushed elsewhere does not bring the version; the address does, or taking the commit back.
- *"left alone and not said"* (8): said, but in git's own words by 13 ("git cannot put the new version there: …"); the list of words in `odd` does not have them. One of these is "withdrawn", 15.

## Seen along the way

- Faults of my own that only the whole suite found: two functions `Test-Before` in the .ps1, and the two keys above. The scenarios concerned are not enough after functions are split or renamed.
- Registry keys `HKCU\Software\sr-test-*` left by earlier runs: nine; see the message.
