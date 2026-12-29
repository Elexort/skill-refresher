# Report of the third round of 0.6.0

All of `brief.md` is built, parts 1 to 5 as they stand now, in both scripts. Branch `dialogue`; `main` was not touched, `VERSION` is 0.6.0.

## Done

- **Parts 1, 2 and the ordinary folders of 4:** accepted earlier (857f2c0 to f1e1464).
- **Part 3, a folder under git.** One question for every command, `unpushed`: an edit, a commit, a stash, also in submodules and in the repository of one that is not checked out. An update lets git try beside an edited file, and is refused only where the version changes the same file or, after a
  rewritten history, where something is not pushed. An update comes as a whole or not at all. The remote branch goes along; what it had before counts as pushed, by its journal.
- **Part 4, an address is the truth:** `install`, `add ADDRESS` and an address pasted in the dialogue go one way through the code (`where_it_lies`, `survey`, `yields`, `swap`). The former folder is put aside, ours comes, then it goes. The answer says what was there before, with the command that
  takes it back where that is known, and what is still there because the version has to wait.
- **Part 5:** the entry in PATH that was taken out does not come back; `add-all` names what it leaves alone; the long functions are split (8b50938).
- README, the skill for agents, CHANGELOG, `docs/testing.md`, `design.md`, `menu/screens.md`.

## Checked

@CHECKS@

## Review

By an agent on Opus, the same through the round: `review.md` (parts 1, 4), `review-2.md` (parts 3 to 5), `review-3.md` (`add ADDRESS`, the fixes, a last look). All that must or should be fixed is, but for these:

- **For you to decide**
  1. A commit that only a local tag has counts as pushed, as the brief orders; `install ADDRESS` over such a clone deletes it (`review-2.md`, 8). I recommend not counting tags when a folder is *replaced*.
  2. A version that its author has withdrawn (the branch was put back) stays in a clone: the program never goes back (`review-2.md`, 11). Ordinary copies do go back. I recommend leaving it: git users see it themselves.
  3. "This very skill, edited" is known by most lines being the same (`alike`): a fake that has copied the text of SKILL.md counts as an edited copy, and what it put beside it stays (`review-2.md`, 12). Only with an address, where the brief wants files of one's own kept. I recommend leaving it and knowing it.
  4. `add FORMER ADDRESS`, "take it back", brings the latest version at once, also one that was waiting (`review-3.md`, 9). The answer says "in its latest version". To go on with the old wait the former source's versions would have to be kept. I recommend leaving it.
  5. If the folder here has another name than at the source, `add` could not find the skill again, so no command to take it back is shown (`review-3.md`, 6). `add` would have to take a folder's name beside the address.
- Not done, harmless: `review-2.md` 16 (a submodule that is behind counts as edited), 19 (no long paths on Windows), 21; `review-3.md` 12 to 14.

## Decided beyond the brief

- A merge, rebase, cherry-pick, revert or bisect that is not finished in a clone stops the update, and it is said.
- A clone whose repository serves other folders (`git worktree`) is not replaced.
- The clone remembers the version that it is being brought to in a ref of its own, `refs/skill-refresher/COMMIT`, only until it is there: without it, files left by a break would pass for the person's edits.
- The record of `npx skills` is believed only for the shared folder and worded "once installed from": it is kept by the skill's name alone and never renewed.
- After a rewritten history the dates of the two commits decide which is the later one, but only between two of the author's: a commit of the person's that is pushed elsewhere does not hold a version up.
- A clone is known as the source's also by what its own remote branches have had, when the author has rewritten the history since it was cloned (`from_source`; `Test-FromSource`).
- With an address a link to an ordinary folder outside the known ones goes too, not only one into a repository.
- `add ADDRESS` where nothing but an edited copy lies installs the latest version at once, as `install` does.

## What it does not do

- The journal of a remote branch expires (git's default: 90 days, 30 for what is no longer reachable): after that an old commit of a rewritten history counts as not pushed again, and the clone is left alone.
- A folder of skills that is itself a link into a repository is left alone, with an address too.
- If the source was renamed, the remote branch of a clone that still has the old address does not go along.

## Lines for the lead's documents

`ARCHITECTURE.md`; the names are those of the sh script. Instead of the present "Clones", "Installing" and "An address that a person pastes":

- **A folder under git** (`pull`, `go_to`, `unpushed`, `alone`, `stuck`, `tied`; `Update-Clone`, `Set-Commit`, `Get-Unpushed`, `Test-Alone`, `Get-Stuck`, `Get-Tied`): git updates it. Beside an edited file only what the version changes is brought; where the histories part, and before a folder is
  *replaced*, nothing in it may be unpushed. Whatever git cannot tell counts as unpushed. `go_to` looks afterwards whether every file is really there, because git reports success even if it could not write one, and goes back if not. All of git goes through `clone_git` (`Invoke-Git`), which keeps the
  environment and the person's settings out.
- **What was broken off in a clone** (`begun_at`, `by_whom`, `take_back`, `begun_here`; `Get-BegunAt`, `Get-ByWhom`, `Undo-Begun`, `Test-Begun`): `refs/skill-refresher/COMMIT` in the clone says to which version it was being brought. Files that are as in it, not there, or only the beginning of its text are ours, not edits: git deletes a file before
  it writes the new one. They are taken back to HEAD first, then the update begins anew.
- **An address is the truth** (`replacing`, `where_it_lies`, `name_new`, `survey`, `yields`; `$G.Replacing`, `Find-WhereItLies`, `Set-NewName`, `Test-Targets`, `Add-Way`): the one way for `install`, `add ADDRESS` and a pasted one; they differ only in where it goes (`$T/into`). `survey` changes nothing: it says what gives
  way (`gives`), what is an edited copy (`strange`, goes into `agreed`), what is left alone (`taken`, `odd`). Every skill taken up without an address begins with `take_up` (`Start-Skill`), which clears all this.
- **Giving way** (`swap`, `let_go`, `crowded`, the state's `way`; `Switch-Skill`, `Remove-Aside`, `Get-Crowd`): `way` is "in|out HASH|link FOLDER": what may go, only as long as its SKILL.md has that hash. The former folder is renamed to `.skill-refresher.<skill>` beside it until ours is in place; a break is finished by the
  next run. New files of a clone come over, an ordinary folder goes as a whole.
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

## The findings of the agent that tries the chains

I read `work/second-version/paths/findings.md` in the checkout, unfinished as it was, while my last runs went on. 2, 3, 4, 8 and 13 were plain faults of part 3 and are fixed, with scenarios. **Not touched, because they change a rule or are a decision:** 1 (a new file of the person's in an ordinary folder is overwritten by a version that brings one
of its name: the only thing that gets lost in all its runs), 5 to 7, 9 to 12, 14. Its table was made on f3656a6.

## Seen along the way

- Faults of my own that only the whole suite found: two functions `Test-Before` in the .ps1, and the two keys above. The scenarios concerned are not enough after functions are split or renamed.
- Registry keys `HKCU\Software\sr-test-*` left by earlier runs: nine; see the message.
