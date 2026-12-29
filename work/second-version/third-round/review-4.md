# Review of part 6 of the third round (10b8fc7)

By the same reviewer as `review-3.md`, a separate agent on Opus. The change was read in full in both scripts, the documents and the tests. Tried on Windows 11 (PowerShell 5.1) and in WSL (dash), on a copy, in made-up home folders with the suite's stand-ins. "Reproduced" means seen on both systems, unless said otherwise;
"new" means that 4147411, the commit before, did it right in the same probe. Lines are those of 10b8fc7; the first is `skill-refresher.sh`, the second `skill-refresher.ps1`.

## Must fix

**1. A version that waits is downloaded, on Codeberg** (`likely_files`, 1858; `Add-Likely`, 1905). New, reproduced.
- How it shows: a skill from Codeberg is on, a version published a moment ago waits; `install ADDRESS PROGRAM` into a folder with a copy whose SKILL.md was edited. The latest SKILL.md is fetched from `raw`, and the answer says "a new version waits until …". On GitHub, with 2 and with 5 days, only older ones are fetched; on GitLab too, as long as it shows its list of pushes.
- Why: `likely_files` takes what `proved` has read. Only GitHub's young versions are marked (`$past.young`, `$past.Fresh`); where the host's log tells nothing, `begin` / `Add-Past` starts at `HEAD`. That did no harm while only hashes were compared, but here the texts are fetched. By reading, the same on GitLab when the pushes are not shown.
- `CLAUDE.md`: such a version must not be downloaded, not even to compare it.
- What I would do: where `old` is empty and the host is not GitHub, start this history from `version_at` if the skill is on, and leave the comparison out if it is not on and the version waits. And a scenario that looks at `world.downloads()` for all three hosts.

**2. The answer tells people, and agents, to delete settings and logins** (`superfluous`, 1869; `Add-Superfluous`, 1919). New, reproduced.
- How it shows: a copy with an edited SKILL.md and what the skill has saved beside it: "Not in this version, so delete it if you have not put it into ~/.agents/skills/demo yourself: .env, .venv/, __pycache__/, data-of-skill/, …".
  The person has not put these there, the skill has; whoever follows the sentence loses a key, a login or data. The same for a file that the older version had and the person has edited: `conf.json` with their settings is named, and they did not "put it there" either.
- README promises: "Settings, keys and files that you or the skill have saved in its folder are kept."
- What I would do: turn the sentence round, so that doing nothing is the default: "Not in this version: …. This may be left over from an older one, or something that you or the skill have saved there. Delete only what you know to be left over." In README and in the skill for agents ("ask before you delete any") the same thought.
  I would not leave out names such as `.env` by a list: that is a narrow sign.

**3. "Up to date" at the old version, if the person's commit is on another branch of the source** (`own_commits`, 1510, and the dates in `pull`; `Test-OwnCommits`, 1642, 1739). Not new, but the brief says "never up to date". Reproduced.
- How it shows: somebody who may push to the source (an author who uses their own skill) commits in the clone and pushes to `origin/mine`. The next version on `main` is due. If their commit is younger than the version, nothing comes and `status` says "up to date", until the version after it. This is finding 3 of `findings.md` once more, by another door.
  If their commit is not younger, the version comes without an address and their commit leaves the folder, without a word. If they stood on `feature`, the clone is on no branch afterwards.
- Why: `own_commits` asks whether *any* remote branch of the source has the commit. For "what the source does not have" that is right by the letter, but the version comes from one branch only.
- What I would do: count as the source's only what its branch `$branch` has or had (`refs/remotes/R/$branch` and its journal) and what we have brought. Everything else is "commits that are not in `main` of GitHub: maker/demo" and is left alone and said.
  This touches 15, "a clone may stand on another branch of the author's on purpose": such a clone would then be named instead of being called up to date. I think that is truer, but it is for the lead.

## Should fix

**4. A clone of one commit at a tag cannot be replaced any more** (`alone`, 1562; `Test-Alone`, 1699). New by the brief, reproduced.
- How it shows: `git clone --depth 1 --branch v1.0 …`, nothing changed in it; then `install` or `add` with the address of another skill: "there are changes in this folder that are not pushed, so it is left as it is; push them or take them back". There is nothing to push and nothing to take back. Such a clone has no remote branch at all, only the tag. Without `--depth 1` all is well, and so are updates.
- "A folder with nothing unpushed is refused" is what part 3 wants to avoid, and this way of cloning is a usual one.
- What I would do, without a question to the host: count the commit that the clone began with as published. Git writes it down: the first line of `.git/logs/HEAD`, with "clone: from". A commit of the person's cannot be there. (By reading, not tried.) My proposal in `review-2.md` was `git ls-remote --tags`; this is cheaper and works without a network.

**5. A consent that outlives what was agreed to: commits made later go by the daily run** (`survey`, 2242, "on" in the state's `way`; `Test-Targets`, `Update-Clone -Gives`). New way, reproduced.
- How it shows: a clone with a commit of the person's, pushed to a fork; `add ADDRESS` while a version waits. The answer is only "A new version waits until …": not a word that the commits will leave the folder (`tell_before` passes over "own" while it is still there). In the two days the person commits more and pushes that too. The daily run then takes the folder to the author's version, "up to date", and nobody ever says that their commits are gone from it.
- The brief: without an address, the daily run among them, such a clone is left alone.
- What I would do: write HEAD into the entry instead of the hash of SKILL.md, and let it count only while HEAD is the same. And say in the answer: "Your own commits stay in ~/… until the version comes; then they are only where you have pushed them."

**6. `add ADDRESS` can take a clone back to an older version** (`pull`, 1588; `Update-Clone`, 1731). New, reproduced.
- How it shows: the person has pulled the version that still waits and has a commit of their own on top, pushed to a fork. `add ADDRESS`: the folder goes to the version before (`same.txt` is the old one again) and comes forward two days later. Until now the clone stayed.
- Part 3: "The clone never goes back." What I would do: with an address too, wait if HEAD already has `version_at` and the source's own part of the history is later, that is, if `merge-base HEAD WAITING_AT` is not an ancestor of `version_at`; it is simplest to do nothing until the waiting version is due.

## Remarks

7. `git worktree remove takes them away` (`tied`, 1568; `Get-Tied`): the hint is the only one that can cost work. A commit made there on no branch is on nothing after it, and the next `install` then deletes the repository with it. Tried in WSL. Better: "…, and it can be replaced when you do not need these any more".
8. Git's own words (`go_to`, 1620; `Set-Commit`, 1767): several names run together ("overwritten by checkout: b ?????? ????????.txt Please move …"), and a name in Cyrillic is only question marks, here and in the twin in another number. Everywhere else names are shown as they are. Only control characters have to go; then the file can be found.
9. An own commit that the author has taken over as a commit of theirs (a squashed pull request) stops the updates with "there are commits of yours in it". It is what git does, and the hint helps; perhaps worth half a sentence in README. Tried in WSL.
10. `add NAME` for a skill that is on and refused gives 1, `add-all` for the same one gives 0 and "is on already". As before, but now it is more visible.
11. `likely_files` reads the whole history and up to five counted lists for each edited copy, and up to 40 texts. If the limit of the hour is reached there, it is silently left out, which is right. I did not measure it with a long history.
12. The twins differ in what is "young": sh leaves out by the hash of SKILL.md, ps1 by the commit. If the author has gone back to an old text in the last days, sh does not compare with it and ps1 does. Harmless; only read.
13. Debt: `own_commits`, `pushed_away`, `alone` and the end of `unpushed` are four askings of `rev-list … --not …` with four slightly different sets of what is published. 3 and 4 both come from this. One function that takes the sets would be easier to keep right. `way` now has a kind that does not give way at all ("on"); a list of its own would be plainer.

## The numbers of the brief

| Number | State |
|---|---|
| 9 and 4, commits of the person's | done for commits outside the source: left alone and said, `.git` stays; see 3, 5, 6 |
| 11, a rewritten history | done: an edit, a stash, another branch no longer stop it; own commits do |
| 12, what helps | done; the hint of 7 is a bad one |
| 13, git's own words | done; see 8 |
| 14, the time, exit codes | done; the suite's scenario holds, and `status` was true in the probes |
| 5, superfluous files | what is as the author had it goes, what was edited stays (tried); see 1 and 2 |
| 16 | done, by the suite |
| 8 of `review-2.md`, tags | done as written; see 4 |

## In order

- No way was found in which something that is nowhere else is lost. With an address a commit is left only if it is on some remote branch.
- `likely_files` deletes only files whose content is exactly that of the author's older version; a wrong guess of the version can therefore cost nothing.
- The twins did and said the same in every probe that ran on both, but for the number of question marks in 8 and the order of the names in 2.
- Portability: the runs in WSL used dash and mawk; by reading, nothing in the new awk, sed and find lines that the BSD tools would not take; nothing beyond POSIX sh; ps1 nothing beyond 5.1.
- CHANGELOG, design.md and README agree with the code but for 2, 3 and 5.
- Scenarios in WSL, no failures, 187 checks: `clones`, `clones_with_commits_of_the_person`, `files_that_an_older_version_had`, `what_status_says_of_the_time`, `clones_that_git_cannot_bring_on`, `adding_again`, `dialogue_addresses`, `install_over_clones_with_more`. None of the suite's scenarios was run on Windows this time, only probes.

Not checked: macOS, bash 3.2 and the BSD tools in a run; the dialogue beyond `dialogue_addresses`; a long history; GitLab without its list of pushes.

## The second look

At 53ab351, by the same reviewer: only the fixes. The change was read in full in both scripts; probes on a copy on Windows 11 and in WSL (dash, mawk), with the same results on both. "New" is held against 4147411, the commit before part 6. No scenarios of the suite were run.

### Must fix

**S1. The address given a second time does not count, though the program asks for it** (`turn_on`, where `gives` is added to `way`; `Enable-Skill`, `$X.way = @($X.way) + $G.Gives`). New, reproduced in every run.
- How it shows: `add ADDRESS` while a version waits; a further commit, pushed; `add ADDRESS` again. The answer says once more "Your own commits stay in ~/… until the new version comes there", but when it has waited: "there are commits of yours in it that GitHub: maker/demo does not have … or push them and give the address of the skill". Whoever does so gets the same answer for ever.
  Also without a wait: the address is refused because of an edit, the edit is taken back, a commit is pushed, the address given again: exit code 1, the same words.
- Why: the state then has two entries "on" for the folder, and `gives_way` / `Test-GivesWay` takes the first, with the former HEAD. While the entry held the hash of SKILL.md this showed only if that file was changed.
- Fix, tried in both scripts, it helps in both cases: entries of a folder that is in `gives` now replace the former ones of that folder. In sh:
  `awk '{ p = $0; sub(/^[^ ]* [^ ]* /, "", p) } FILENAME == ARGV[1] { new[p]; next } !(p in new)' "$T/gives" "$T/way" > "$T/part"; cat "$T/part" "$T/gives" > "$T/way"`; in ps1 the same with `Where-Object { $_.Path -notin … }`. A scenario with the address given twice.

### Should fix

**S2. A clone of one commit at a tag is said to have "commits of yours" if the author has rewritten the history since** (`own_commits`; `Test-OwnCommits`). New since 10b8fc7, I had not seen it there. Reproduced.
- How it shows: `git clone --depth 1 --branch v1 …`, the author rewrites the history, then `add NAME`: refused, code 1, "there are commits of yours in it that GitHub: maker/demo does not have". There are none. With the address it comes. If the skill was turned on before the rewriting, all is well, because the state knows the commit.
  By reading, the same for a tag on a side branch of the author's.
- Why: the first line of `logs/HEAD` is asked in `were_there` only.
- What I would do (not tried): ask it in `own_commits` too, but only if the address after "clone: from" is the source, or a fork's commit would pass for the source's.

### Remarks

- S3. The first line of `logs/HEAD` goes when git tidies up its journals (after 90 days by default, with `git gc`, which a fetch can start by itself). Then finding 4 is back; reproduced with `git reflog expire`. The commits in `.git/shallow` say the same and stay: they came from a remote, and a commit of the person's is never among them. Asking both costs a line.
- S4. sh leaves two blanks where git has an empty line between two complaints ("in them: z.  The following"), ps1 one.

### The findings

| Finding | State |
|---|---|
| 1, a waiting version downloaded | done: by the new scenario for three hosts, by reading, and not when the author has taken a version back after a minute either |
| 2, the sentence on files that are left | done, in the README and the skill for agents too |
| 3 | left to the lead |
| 4, one commit at a tag | done for replacing; see S2, S3 |
| 5, a consent that outlives | done: a later commit stops the version, and the answer says what will become of the commits; but see S1 |
| 6, never back | done: it waits and says so; and when the author has withdrawn the pulled version, the next one comes |
| 7, 8, 12 | done; a name in Cyrillic is shown as it is on both, more than five are counted |

No way was found in which the fixes lose anything of the person's: S1 and S2 refuse, they do not delete.
