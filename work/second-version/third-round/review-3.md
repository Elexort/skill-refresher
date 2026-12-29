# Review of the third round's fixes and of `add ADDRESS` (68ab297..1daf174: 7d30a8f and 1daf174)

By the same reviewer as `review-2.md`, a separate agent on Opus. Tried on Windows 11 (PowerShell 5.1, git for Windows) and in WSL (dash) in made-up home folders with the suite's stand-ins, with the real scripts, unchanged.
"Reproduced" means seen in such a run; where no system is named, on both. Nothing was tried on macOS. "The clone" is a skill's folder with `.git` in it. "What a break leaves": files of the new version lie there, git's index and HEAD are
of the old one; it was made by hand in the probes, as git leaves it when it is ended in `checkout` and the person has then deleted `index.lock`.

## Must fix

**1. After a break in `checkout` a clone still stays dead in three common cases, and the person is blamed** (`go_to`, `changed_by_both`; `Set-Commit`, `Get-ChangedByBoth`). The rest of finding 2 of `review-2.md`. All reproduced, every day the same error:
- a. *The version has a new program* (mode 755) that lies there already: "a new file of yours is in its way". `git add` writes it into the index with mode 644, because `clone_git` sets `core.fileMode=false`, so it is not the version's entry and `checkout` refuses.
  Fix, tried in both scripts, it helps: in place of `add -A -f -- FILE` take the entry from the version: `--literal-pathspecs reset -q COMMIT -- FILE`. It is right for deleted files too, and no filter of the person's is run.
- b. *The author has renamed a file*: the same words. `git diff` finds renames by itself, so the new name is not in `--diff-filter=A`. Fix, tried in both, it helps: `-c diff.renames=false` in `clone_git` / `Invoke-Git`.
- c. *The author publishes another version before the lock is deleted*: "you have changed same.txt in this folder and the new version changes it too". The file is that of the version between, which nobody remembers any more. Likely, because the lock needs a person, and `status` is seldom looked at.
  Fix (not tried): write the commit down before `go_to` (a key of the state, cleared when it is done) and let `changed_by_both` and `there_yet` pass a file whose hash is the one in that commit.

**2. A file that git cannot delete is not noticed if the author has renamed it: "up to date", and the old file stays for ever** (`go_to`, `T/dropped`; `Set-Commit`, `$dropped`). The rest of finding 1, the same cause as 1b: a renamed file is not in `--diff-filter=D`.
Steps: on Windows the file is open in a program, in WSL its folder is read-only; the version moves it to another folder. HEAD is at the new version, no error, the old file lies there as a new one of the person's, also after it could be deleted. Reproduced.
Fix: `diff.renames=false` as in 1b. Tried in both: the clone stays whole at the former version with the right reason, and the next day the version comes.

**3. Commits that only `.git` of the clone has are still lost when the folder that they belong to is not there** (`unpushed`, `tied`; `Get-Unpushed`, `Get-Tied`). The rest of findings 3 and 4. Exit code 0, `.git` deleted, reproduced:
- a. *A linked worktree on a drive that is not connected*: `tied` counts only worktrees whose folder exists, and a commit made there on no branch is not among `HEAD --branches`. Also with `git worktree add --lock`, which git has for just this case.
  Fix: give `rev-list` the lines `HEAD` of `worktree list --porcelain` too (tried in a scratch repository: it finds the commit), and count a worktree with a line `locked` as existing.
- b. *A submodule that is not checked out now* (`git submodule deinit`, or another branch without it): its repository, with branches and stash, lies in `.git/modules/NAME`. `unpushed` looks only where `PATH/.git` exists.
  Fix: ask every repository under `.git/modules` the same two questions (stash; `rev-list HEAD --branches --not --remotes --tags`), leaving out those that were asked by their folder.

**4. The answer names a source that the skill is not from, with a command that puts a stranger's skill there** (`recorded`, `what_was_there`; `Get-Recorded`, `Get-WhatWasThere`). `~/.agents/.skill-lock.json` is read by the skill's name alone, for any folder and any content. For the search that was harmless, because `from_record` proves it; here nothing is proved. Reproduced:
- a skill written by hand in `~/.claude/skills/demo`, with a record about another `demo`: "In its place was the skill from GitHub: fake/demo. To take that back: … add https://github.com/fake/demo". It was the person's own work and is gone; the answer hides that;
- the record is never renewed: `add A` over a skill of `npx skills`, `remove`, `add B`: the answer says that the skill was from the first source, not from A.
`skills/skill-refresher/SKILL.md` tells agents to run this command if the address was a mistake.
Fix: as far as I remember (not looked up) the record has `skillFolderHash`, git's hash of the folder at the source. If the program can compute it, "was from X" is said only where it fits; no host is asked. Simpler: believe the record only for the shared folder and links to it, and not if this program has been at work there since; and say "written down as from X; if it was changed by hand, those changes are gone".
The same reservation is due for `gh skill`'s record inside a SKILL.md that was edited.

## Should fix

**5. "What was there before was …" is said although it is still there** (`tell_before`; `Write-Before`). Reproduced in three ways: the new version has to wait (`add ADDRESS` with one copy from there and another skill in a second folder; also `install` into a folder with an edited copy): the other skill lies untouched for two days;
a new file of the person's is in the way: "Not finished", and in the next line "In its place was …"; and if the person works in that copy meanwhile, it stays for good, without a word in `status`.
Nothing is lost, but the answer describes a deed that has not been done, and it would be the moment to say what *will* go. Fix: ask the state which entries of `way` are still open, and for these say "will be replaced when the version has waited: ~/…; until then you can put it elsewhere".

**6. The command that takes it back fails in two cases** (`change_source`, `until_page`; `Switch-Source`, `UntilPage`). Both reproduced, both end with code 1 and nothing changed:
- the author has moved the skill, and that version still waits: the command has the old folder: "there is no folder skills/demo at GitHub: fake/demo". Fix: take the state's `there` if it is set;
- the skill's folder here has another name than the one at the source (`demo` here, `skills/tool` there): "tool is in no folder of a known program", and the `install` that is offered would put a second skill beside it. `add` can no longer know the skill once it has been replaced. Fix: in this case say only where it was from, without a command, or let `add` take a folder's name beside the address (that is for the lead).

**7. An update ends a merge that the person has begun** (`pull`, `go_to`; `Update-Clone`, `Set-Commit`). New with "an update tries beside an edited file". A merge with `--no-commit`, or one whose conflicts are solved but not committed: after the daily run `MERGE_HEAD` is gone, the edits stay staged.
The next `git commit` makes an ordinary commit with one parent, and git calls the branch not merged. Likewise in the middle of a `git rebase` HEAD is moved to the new version under it. Reproduced. `git pull --ff-only` refuses in the first case.
Fix: `stuck` also looks for `MERGE_HEAD`, `CHERRY_PICK_HEAD`, `REVERT_HEAD`, `rebase-merge`, `rebase-apply` (all through `git_file`), with words of their own: "a merge or rebase of yours is not finished in this folder".

**8. A link inside a checkout is replaced, though that checkout is to be left alone** (`leads_out`, `yields`; the same in `Test-Targets`, `Add-Way`). `~/.claude/skills` is a link into a repository of the person's (dotfiles), and in it `demo` is a link to where they develop it. `add ADDRESS` puts a folder in place of that link, inside the repository: git there shows the tracked link as deleted.
With an ordinary folder in the same place the answer is "Left alone". Reproduced. Fix: `yields` asks first whether the folder of skills itself leads into a checkout, before it looks whether the entry is a link.

**9. Going there and back brings a version that was waiting** (`change_source`). A skill is on, a version seen a minute ago waits; `add OTHER`, then the command that the answer gives: the waiting version is installed at once. Reproduced. It follows from "the latest comes at once to one that is not on yet", and `remove` and `add` with an edited copy do the same,
so it is not a slip; but here the program itself offers the command as "take that back", and what comes is not what was there. For the lead: either say so ("it brings the latest version"), or write down the version and the waiting one of the former source and go on from them.

## Remarks

10. A break between `git add` and `checkout` after a rewritten history: `begun_here` wants an empty index, so "not pushed" for ever. Reproduced by staging by hand; a very short moment. Let it accept staged files that equal the version's.
11. An edited file that the author has renamed: refused, rightly, but the words are "a new file of yours is in its way". With `diff.renames=false` they become right by themselves.
12. A new source in the same repository (`…/a/demo`, then `add …/b/demo`) waits two days as a moved skill, one in another repository comes at once. Safe, but the answer says "is kept up to date from GitHub: maker/skills. A new version waits", and one does not see that the former skill still lies there. Goes with 5.
13. A link that leads to a link (`~/.claude/skills/demo` to the shared folder, that one to `~/dev/demo`): the answer calls both "only a link to ~/dev/demo". Then each gets a folder of its own, where one and a link would do. Harmless.
14. `add NAME` after an `add ADDRESS` that still waits: the replacement stays agreed and is done later, which is right, but this answer does not mention it.
15. README: "If the new version changes the very same file, or if there are commits of yours that are not pushed, the folder is left as it is". After a rewritten history any edit and any stash stops it as well (the suite has a check for it). Half a sentence.
16. The suite has no scenario for 1a, 1b, 1c, 2, 3a, 3b, 4 (both), 5, 6 and 7. 1 and 2 passed because its new files are not programs and its files are not renamed.
17. Architecture: one way for `add ADDRESS`, `install` and the pasted address (`survey`, `yields`, `what_was_there`), and `go_to` for there and back: this is better than before, no second mechanism was found. `recorded` now serves two purposes with different needs, a hint to be proved and a statement to the person; that is the root of 4. `ARCHITECTURE.md` still lacks all of it (24 of `review-2.md`, the lead's).

## The findings of `review-2.md`

| Finding | State |
|---|---|
| 1 file that cannot be replaced | done, but for renamed files: 2 here |
| 2 Ctrl+C or a kill in `checkout` | Ctrl+C no longer touches it, the lock is named; what lies there is not always recognised: 1 here |
| 3 submodules | done for those that are checked out: 3b here |
| 4 linked worktrees | done for those whose folder is there: 3a here |
| 5, 6, 7 | done, tried again |
| 9, 10, 13, 23 | done, by the suite's scenarios and by reading |
| 14, 15, 17, 18, 20, 22 | done, by reading |

## The questions

1. **Can something not pushed get lost?** At an update: no, but for the state of a merge (7). By an address: only by 3 (and by a local tag, as ordered). Held: edits, staged ones, deleted and added files, files that git was told to pass over, a file that the author renames or deletes, a sparse checkout, a stash in the clone and in a submodule;
   when git refuses and it is rolled back, `status` and both diffs are the same as before. A clone in which the person worked while the version waited is left alone, and so is an ordinary copy.
2. **Is a folder refused with nothing unpushed?** Yes, by 1, and by 10.
3. **Is a waiting version downloaded?** No. All downloads were looked at for `add ADDRESS` with a copy from there (alone, beside another skill, when it is on already, repeated), `install` over an edited copy, a pasted address and the daily run: only files of the older version. When there is no copy from there the latest comes at once, as meant. See 9.
4. **Does the shown command take it back?** Yes for GitHub, GitLab and Codeberg, from the state and from a clone's remote; not in 6, and in 4 it is the wrong one.
5. **Do the names leave others alone?** Yes: `add NAME`, `add-all`, "Choose all" and the daily run left another skill and a clone of another repository as they were, also after an address had been used for the same skill, and in the dialogue when the person pasted an address and went back.

## In order

- The twins did the same and said the same in the probes that ran on both; only paths and the way to quote them differ. ps1 asks git without `-z`: with `core.quotePath=false` only names that Windows does not allow would be written otherwise.
- The documents agree with the code but for 5, 6, 8 and 15.
- A name whose letters change case only (`Readme.md` to `README.md`) comes through on both.
- Scenarios of the suite, no failures: on Windows (208 checks) `clones`, `clones_and_files_of_the_person`, `clones_that_git_cannot_bring_on`, `links_and_clones`, `install_over_clones_with_more`, `install_over_another_skill`, `install_from_another_source`, `dialogue_addresses`, `adding_again`, `breaking_off_git`, `names`;
  in WSL (159 checks) the same without `install_over_another_skill`, `dialogue_addresses` and `names`. The whole suite was not run.

Not checked: macOS; a real kill in the middle of `checkout` beyond the suite's own; Ctrl+C beyond the scenario `breaking_off_git`; a rollback that fails itself; the time that the many starts of git take with dozens of clones; Windows without long paths.
