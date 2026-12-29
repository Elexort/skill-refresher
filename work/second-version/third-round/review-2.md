# Review of parts 3 and 4 of the third round, and of the PATH item of part 5 (f1eeaed..68ab297)

By a separate agent on Opus. Tried on Windows 11 (PowerShell 5.1, git 2.50.1) and in WSL (dash) in made-up home folders with the suite's stand-ins, with the real scripts, unchanged. "Reproduced" means seen in
such a run; where no system is named, on both. Nothing was tried on macOS. "The clone" is a skill's folder with `.git` in it; "the aside" is `.skill-refresher.<skill>` beside it, where a skill waits that gives way.

## Must fix

**1. A file that git cannot replace: the clone is called up to date, and is never updated again** (`pull`, `Update-Clone`). `git checkout` answers 0 even if it could not replace a file: it moves HEAD and leaves the old file.
Steps: a clone that is on; on Windows a program holds `same.txt` open, in WSL the folder `data` is read-only; a version comes that changes the file. The state says `ok`, no error, `status` says "up to date", but the file is the old one.
Git now shows it as edited, so from the next version on it is "there are changes in this folder that are not pushed", every time, though nobody has changed anything. Reproduced.
Fix: after the checkout ask `status --porcelain --untracked-files=no` once more (it was empty just before). If it is not empty, the folder stays `new`, with a reason ("in use by another program, or may not be changed").
The next run has to put it right: the branch "it has this version already" must look too, and `begun_here` / `Undo-Begun` must also accept edits that are nothing but the files of the version before (`changed`), and take them back with `checkout HEAD -- .`.

**2. Windows: one Ctrl+C while git puts the files in place, and the clone is dead for good, for the person's own git too** (`Invoke-Git`). At a break it ends git with `taskkill /F`. For the fetch that is harmless; for `checkout` it leaves `.git/index.lock`.
Reproduced through the dialogue: choose the clone, 2 days, Ctrl+C while `index.lock` is there. The lock stays; the next day and ever after: "there are changes in this folder that are not pushed" (`Undo-Begun` fails because of the lock), which is not true, and the version
never comes. The person's git refuses to commit there as well. After the lock was deleted by hand the next run finished everything. In WSL a Ctrl+C at the same place does no harm.
A kill or a power cut at that moment does the same on both systems (reproduced with a kill of the whole process group / tree).
Fix: only the fetch may be broken off (a switch of `Invoke-Git`); `checkout`, `update-ref` and the rest are finished, as in the twin, where only the fetch has its trap taken off. For a kill: if `.git/index.lock` is there, say so, with its path, before
anything is said of changes. Whether the program may delete an old lock that it has itself left is a sign to be agreed with the developer.

**3. `install` over a clone with a submodule: a stash and commits on other branches of the submodule are lost** (`unpushed`, `Get-Unpushed`; `let_go`, `Remove-Aside`). `status --ignore-submodules=none` sees the submodule's HEAD, edits and new files, but neither its stash nor
its other branches; both lie in the clone's `.git/modules`, which is deleted. Reproduced: exit code 0, both gone.
Fix: ask the same question in each submodule that has a `.git` (entries of mode 160000 in `ls-files -s`), or simply leave a clone alone whose `.git/modules` is not empty.

**4. `install` over a clone that has linked worktrees: commits there are lost, and the worktree stops being one** (the same functions). A commit on no branch in a linked worktree is not seen by `HEAD --branches`. Reproduced: exit code 0, `.git` of the clone deleted, in
the worktree git answers "not a git repository". What is staged there goes too, and even where all is pushed the person's other folder is broken.
Fix: leave the clone alone if `git worktree list --porcelain` names more than one and `.git` is a folder. (If only the commits are to count: `rev-list --all` looks at the HEAD of every worktree, tried.)

**5. The other skill in Codex's own folder is deleted although ours can come nowhere for Codex** (`survey`, `see_out`; `Test-Targets`, `Update-Copies`). `yields out` is decided without looking whether the shared folder takes the skill.
Reproduced in three ways with `install ADDRESS codex trae`, another skill in `~/.codex/skills/demo`, and `~/.agents/skills/demo` (a) a clone with something not pushed, (b) a folder without SKILL.md, or `~/.agents/skills` (c) a link into a checkout.
Trae gets the skill, the shared folder is left alone, and Codex's copy is deleted with all that lay in it. Codex has nothing then, and is told "Codex reads the universal folder, so the skill has no copy of its own there". Exit code 0.
Fix: work out the shared folder first; if it is not in `free`, no "out" entries, the copy is left alone and said, and the note about the universal folder is not given.

**6. A link to a folder that is not under git** (`yields`, `look`; `Add-Way`, `Update-Folders`). The link is followed, and the real folder is written down as what gives way. Two faults, both reproduced:
- *The link leads out of all folders of skills* (`~/.claude/skills/demo` to `~/Documents/demo`): `look` compares by the place of the link, so the entry is never found. `install ADDRESS claude-code`: exit code 1, "none of the copies of demo is from …"; with `trae` beside it:
  exit code 0 and "Left alone: ~/Documents/demo". So `install` does not replace there, and who has linked a fake does not get rid of it. (That it fails is lucky: with a matching path the whole of `~/Documents/demo` would be deleted.)
- *The link leads into the shared folder*, as `npx skills` lays it out: `install ADDRESS claude-code` deletes the other skill in `~/.agents/skills/demo` whole, with files of the person's beside it, though nobody has named Universal. README: "In programs that you have not chosen, another skill of the name is left alone".

Fix: what is another skill's and behind a link always gives way as a link: the link goes, a folder comes in its place, what it led to is not touched, git or not. Only where the folder that it leads to belongs to a program that is named as well does that folder give way itself, once.
The scenario "a link" has this case for `out` only.

## Should fix

**7. After a rewritten history a second local branch stops the updates for ever** (`take_along`, end of `Update-Clone`). The clone has a branch `try` that was made from `main`, without a commit of its own. The author rewrites the history: the first update goes through and moves
`origin/main` away. Now nothing but `try` has the old commits, so from the second update on they are "not pushed". Reproduced. The program itself has thrown away the proof that they were.
Fix: before the remote branch is moved to where it does not follow, keep its old place in a ref of our own, `refs/skill-refresher/<commit>`, and add `--glob=refs/skill-refresher/*` after `--not`. Tried by hand in the same clone: then nothing is found. A person's own `git fetch` is not
helped by this; there it holds only for the commit that this program has installed (tried: that one is updated).

**8. A commit that only a local tag has counts as pushed** (`unpushed`). `git tag v1-mine` on a commit of one's own, then `install`: commit and `.git` are gone. Reproduced. It is what the brief says ("no remote branch and no tag"), so it is for the lead. The tag is needed for clones made with
`--branch v1.0`. Proposal: if a commit is found only by leaving out `--tags`, ask `git ls-remote --tags` of its remote, and count only the tags that are there; no answer counts as not pushed.

**9. A skill can stay in the aside for ever** (`swap`, `let_go`, `remove`; `Switch-Skill`, `Remove-Aside`, `Remove-Skill`). Ours is in place, but the former one stays in a hidden folder; `status` says "not finished" every day, and while this is so 10 applies too. `remove` and `uninstall` then forget the aside without a word.
Nothing is lost, but the person's files are where nobody looks for them. Four ways, all reproduced:
- *The clone is a submodule of the person's dotfiles.* Its `core.worktree` still names the old place, so git answers nothing in the aside, and `login` stays there. Fix: `--work-tree=.` in `clone_git` / `Invoke-Git` (tried by hand: it then lists `login`).
- *A repository of the person's inside the clone, in a folder that the version has too* (`data`). `crowded` / `Get-Crowd` gets it as `data/`, with a slash at its end, and does not compare it with the version's folders. Fix: take off the slash and refuse before anything is moved, if the version has a file at or below it.
- *Broken off inside the deletion of the aside* after `.git/HEAD` has gone (tried by leaving it so): "new files of yours are still in …", not true. If the home folder is a repository itself, git answers for that one, and files of the former skill are moved into ours. Fix: once all new files are out, rename `.git` in the aside first, then delete.
- *sh: a folder without the right to write inside the former skill:* `rm -rf` fails, and `status` says only "it was broken off". Fix: `chmod -R u+w` before it, and a `why` when it fails.

`remove` should say what it could not bring back.

**10. An entry of `way` outlives its deed** (`settle`, `Update-Copies`). They are cleared only when every folder is finished. Reproduced: `install ADDRESS claude-code trae`; Claude gets ours, Trae cannot (a new file in the way). The person puts the former skill back into Claude's folder, with a file of their own: the daily run
deletes both. That is a stranger's skill over the person's copy without `install`. Fix: drop an "in" entry as soon as its folder is `ok`.

**11. A version that the author has taken back stays in a clone, and `status` says "up to date"** (`pull`, `Update-Clone`). The author sets `main` back to the commit before by force; an ordinary folder follows after the wait, the clone does not, because HEAD "has" the older commit already. Reproduced. It follows from "the clone never goes back", but the reason
given there is a person who has pulled a newer version, and here it was this program (HEAD is the commit in the state). It matters for a hacked version that was withdrawn. For the lead: go back if HEAD is exactly the commit that this program has put there; at least do not say "up to date".

**12. A fake that copies the author's text keeps its scripts** (`edited`, `$edited`). A SKILL.md of which more than half is the author's makes the folder "this very skill", so files that the skill does not know stay. Reproduced: the author's SKILL.md with one more line and a `scripts/x.sh` of its own: after `install` the
script is there still, and nothing is said. This is just the case for which the brief wants the folder replaced whole. The other way round, a skill that the person has rewritten by more than half goes with its settings. The sign (`alike`) is named in `state.md` as to be reported; by `CLAUDE.md` it needs the
developer's word. At the least say which files that are not the skill's have stayed.

**13. Git may answer for another repository** (`clone_git`, `pull`; `Invoke-Git`). If `.git` in the clone is damaged (an empty HEAD after a power cut) git goes up to a repository above it, such as a home folder kept in git; with `GIT_DIR` and `GIT_WORK_TREE` in the environment, as people with dotfiles set them, it always takes that one.
Tried: nothing was lost, but by luck: `ls-tree` in a folder below the top lists nothing, so the version does not match, and SKILL.md counts as a new file. With the variables, a clone with a commit that is not pushed was not refused, but taken out of `~/.codex/skills` into the aside, where it stays (reproduced), and the new commits are fetched into the
wrong repository. Fix: for every call take `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`, `GIT_COMMON_DIR` and `GIT_OBJECT_DIRECTORY` out of the environment, and set `GIT_CEILING_DIRECTORIES` to the folder of skills.

## Remarks

14. `clone_git … diff --diff-filter=A` in `pull`: a new file of the person's that equals the version's is deleted before the checkout; if the checkout then refuses because of another file, it is gone until the version comes. Its content is the author's, so nothing is lost. Only read.
15. `begun_here` / `Undo-Begun` changes the clone (`checkout HEAD -- .`) although it is a part of a question, which `install` asks too before it has decided anything. Better in `pull` only. Only read.
16. A clone whose submodule is behind (after a `git pull` without `submodule update`), or that has a new file inside a submodule, counts as "not pushed". On the safe side, but it is a refusal with nothing unpushed; a new file in a submodule reproduced.
17. ps1, `Get-Skills` lists the aside, sh does not: `add-all` says ".skill-refresher.demo: left out, its name has characters that are not allowed". Reproduced.
18. sh, `ours`: `git rev-parse HEAD:SKILL.md` prints its own argument when it fails, and `grep` then complains "Unmatched ( or \(" on the screen. Seen in the run with `GIT_DIR` (13). Older than this change. `rev-parse -q --verify`.
19. ps1: the aside's name is 17 characters longer. Where Windows does not allow long paths, a former skill with paths of 243 to 259 characters (`node_modules`) could be renamed but not deleted. Not reproduced: long paths are allowed on this computer.
20. `log -1 --format=%ct`: with `log.showSignature` in the person's settings git prints more than the number; ps1 would throw, sh would take the clone for the later one and call it done. Only read. `--no-show-signature`.
21. ps1, `Set-InPlace`: if it is ended between the starters and the entry in PATH, the entry never comes, because the starters are not new any more. Only read; a very short moment.
22. A skill that is an ordinary folder inside a repository of the person's (`~/.claude` kept in git) is replaced whole even with edits that are not committed. By the brief only `.git` in the folder itself counts; README could say so.
23. No scenario for: a file held open or read-only in a clone, a break during `checkout`, submodules, worktrees, a second branch after a rewritten history, a link to an ordinary folder for "in", a shared folder that does not take the skill, the aside with a nested repository.
24. `ARCHITECTURE.md` (the lead's): "Clones" still describes `own_work`; "Installing" lacks `way`, `swap`, `unpushed`. The sentence "what a person has agreed to replace is in `$T/agreed`" now holds only for copies of this very skill.

## The two questions

1. **Can something that is not pushed get lost?** At an update: no way found. At `install` over a clone: yes, by 3 (submodules), 4 (linked worktrees) and 8 (a local tag, as ordered). Held in all runs: an edit, also staged or in a file that git was told to pass over, with an odd name too; a commit on HEAD, on another
   branch, on none; a stash; new files, ignored ones, empty folders, whole repositories inside the clone; another case of letters on Windows; a new file where a folder comes and the other way round; the disk full; a kill between the steps; `remove` and `uninstall` half way: the former folder came back whole, a clone with its `.git`.
2. **Is a folder refused with nothing unpushed in it?** Yes, and for ever: 1 (a file that was in use), 2 (a break or a kill during `checkout`), 7 (a second branch after a rewritten history). Also 16. Not refused, as it should be: a clone of the last commit alone, one on no branch, one without any remote branch, one whose owner has fetched the rewritten history.

## In order

- 8b50938: read line by line in both scripts: the pieces are moved, not changed. The one difference, `UntilNow` set in `Switch-Source`, comes to the same.
- PATH on Windows: an entry that was taken out does not come back. The rest of part 1 as it stands now, with its fixes: read, nothing new found; the later commits changed only `Set-InPlace` there.
- `add-all` names what is left alone.
- A version that waits is not downloaded: a skill that is on from the address is recognised before its SKILL.md is asked for, and a clone fetches only when the wait is over. By reading, and by the scenario with a waiting first version.
- Outside the folders of skills nothing was deleted or overwritten in any run; links and junctions are removed as links. A folder of skills that is a link into a checkout is left alone. For the shared folder reached by a link see 6.
- The twins did the same in all probes but for 2, 17 and the read-only folder in 9.
- README, the skill for agents and CHANGELOG agree with the code but for 5 and 6 (what happens to programs not chosen, and to links) and 1 ("updated otherwise").
- Scenarios `clones`, `clones_and_files_of_the_person`, `install_over_another_skill`, `the_name_in_the_terminal`: no failures on Windows (107 checks) and in WSL (118; zsh and fish are not there now, so those parts were skipped).

Not checked: macOS; a disk that is really full; two starts at once, beyond reading the lock; Windows without long paths; clones on a network drive.
