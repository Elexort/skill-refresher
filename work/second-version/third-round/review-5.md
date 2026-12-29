# Review of the three points after fae21c7 (034b8b9)

By the same reviewer as `review-4.md`, a separate agent on Opus. The change was read in both scripts, the tests and the texts. Probes ran on Windows 11 (PowerShell 5.1) and in WSL (dash, mawk), on a copy of the commit, in made-up home folders with the suite's stand-ins.
"Reproduced" means seen on both systems, unless said otherwise. "New" means that the commit before did not have it. Lines are those of 034b8b9; the first name is `skill-refresher.sh`, the second `skill-refresher.ps1`.
In the probes the versions are as in the new scenario: eight of twelve lines of SKILL.md differ from one to the next. "The key" is a `.env` beside a SKILL.md with one line of the person's.

## Must fix

**1. A folder that was put off is held only against the version that comes, not against those between** (`this_very`, 2392; `Test-ThisVery`, 1462). Not new as a loss, but it is the point of the brief. Reproduced; the key is gone each time, and the answer had said "stays until the new version can be put in its place".
- a) GitHub, GitLab and Codeberg: version 2 is on, 3 waits. In `~/.claude/skills` lies an edited copy of 3; `install ADDRESS claude-code` puts it off. Before 3 is due, 4 comes out. When 4 is due, the folder is unlike 4 and goes as a whole.
- b) GitLab without a list of pushes: an unedited copy of 1 at hand, an edited one of 2, the latest is 3; `add ADDRESS`, then two days.
- c) GitLab without a list of pushes: the copy at hand is a clone with a commit of the person's in SKILL.md. Its hash is in no history, so `known` finds no place to begin (`older_ones`, 2299; `Find-Older`, 1295), the list is empty, and "nothing to compare with" passes for "like none".
- d) GitHub: the folder of the skill was moved yesterday, a copy of the latest version is at hand, an edited copy of 1 beside it; `add` with the new address, then two days. The history is read from the commit of two days ago, but under the folder of today, which was not there then: an empty list again.
- What I would do: when the time has come, nothing before that version waits any more. So if the folder is unlike the version itself, hold it against the whole history (`like_what` with `careful` empty; `Find-Like` without `-Careful`), in `settle` and in `see_out`.
  Tried in both scripts: all four keep the key, on both systems. In sh it has to be called in a process of its own, `(careful=; like_what "$1")`: `further` and `many` change `n`, which `settle` counts with.
  My trial took "no answer" for "another skill". It must leave the folder for the next day instead.
- Besides, an empty list for c) and d) should be "not certain", not "none".

**2. A copy whose SKILL.md was damaged gives way with its key** (`edited`, 2383; `$edited` in `Test-Targets`, 2399). Not new, reproduced.
- How it shows: a copy of the latest version with an empty SKILL.md, or one of zero bytes only, and `.env`. `add ADDRESS` and `install ADDRESS universal` replace it as a whole, also where the skill is on. The daily run leaves such a copy alone and calls it "another skill of the same name or one changed by hand", so the address is what a person will try next. The brief means `install` to be the way to repair one.
- What I would do: a SKILL.md without any line of its own says nothing about whose it is, so it is no ground for deleting. Put the version's files in and let the rest stay. This fits the developer's rule that such a file counts as missing.

**3. The history of a very large repository ends at the move, and that passes for "none"** (`further`, 536; `Read-Further`, 566). Not new, reproduced.
- How it shows: the skill was moved from `old/demo` 30 days ago, the copy is an edited one of a version before the move, and GitHub does not name all files (`shown = 1` in the stand-in). `install ADDRESS universal`: the key is gone. The same with a full list keeps it, and so does a cut one if the version's text was there after the move.
- Why: if the list is cut short and `where` finds nothing in it, the history is taken as read to its end. `ARCHITECTURE.md`: a file missing from such a list does not mean that it is gone.
- What I would do: for this comparison let it count as no answer, with its own words ("has too many files to see where the skill was before"). Not in `proved` without a look at `docs/choice.md`: there it would change the choice.

**4. `untold` had a meaning already: the dialogue says "1." or ends with an error** (`why_not`, 329, and `choose`, 851; `Get-WhyNot`, 344, and 904). New, reproduced.
- How it shows: two repositories on GitLab have the text, and their list of pushes tells nothing, so a person has to choose. They paste an address on a host that does not answer.
  - sh: `1. Paste it again in a while.`
  - PowerShell: `skill-refresher: Method invocation failed because [System.Boolean] does not contain a method named 'Substring'.`, and the program is over.
- Why: the choice sets the same variable to 1 / `$true`, and nothing resets it before the next `why_not`.
- What I would do: another name for the new one, reset with every skill (`new_skill`), not only in `survey`. By reading only: with the name changed, a text set for one skill would still be told of the next in one dialogue. `tests/names.py` does not see this kind of clash.

**5. The sh script downloads a waiting version on GitLab** (`older_ones`, 2302). New, reproduced in WSL; the twin does not do it.
- How it shows: GitLab without a list of pushes, the skill is on, its first version still waits, so there is no `version_at`. The person deletes their copy; `install ADDRESS universal` where another skill lies. The answer says "waits until …", and SKILL.md of the waiting commit is fetched from `raw`.
- Why: with no copy at hand `known` is empty, and the awk line reads an empty `careful` as "no limit". In PowerShell `@()` is not `$null`, so there nothing is taken.
- What I would do: a flag of its own for "only from a known one on". Then the list is empty, which by 1 means "not certain".

## Should fix

**6. An unreadable SKILL.md is "none" in sh, "no answer" in PowerShell** (`like_what`, 2313; `Find-Like`, 1311). Reproduced in WSL (`chmod 000`): the folder goes with the key, and `grep: … Permission denied` stands in the answer. The PowerShell side is only read. More generally, whatever makes awk fail there counts as "none", because its errors are hidden. I would check that the file can be read and look at awk's own result.

**7. A copy that turns out to be this very skill in a program's second folder is left there for good** (`see_out`, 1474; `Update-Copies`, 1497). Reproduced: 2 is on, 3 waits, an edited copy of 3 in `~/.codex/skills`, `install ADDRESS codex`. After the wait the key is safe, but the copy is not kept up to date, Codex shows the skill twice, and `status` calls it "another skill of the same name or one changed by hand".
`survey` brings such a copy to the same version if it knows it at once. I would do the same here: give it a line `new` in `dir` instead of only dropping it from `way`.

**8. The documents do not have it.**
- `README.md`, "Another skill of the same name there is replaced as a whole", and the last line of that list, "the new program gets the version that the others have": while a version waits, neither is so any more where another skill lies. It stays until then.
- `ARCHITECTURE.md`, "Installing", says the same ("a new folder gets what the others have"). Missing there: that a folder is held against every version before it gives way, that it is put off while one waits, that no answer stops it, and the function `unpublished` with its two questions, source and anywhere.

## Remarks

**9. What it costs at GitHub.** Counted requests of `install ADDRESS universal`, stand-in, WSL:

| In the folder | 2 versions, before / now | 26 versions, before / now | Downloads with 26, before / now |
|---|---|---|---|
| another skill | 4 / 5 | 5 / 7 | 31 / 84 |
| an edited copy of the first version | 4 / 6 | 5 / 8 | 31 / 83 |
| an unedited copy of the first version | 4 / 4 | 5 / 5 | 30 / 30 |

Three folders to compare cost no more than one: 6 in all. That is bearable with 60 an hour. But the same history is read twice, once by `proved` and once by `read_all`, and each text is fetched up to three times (five times for the latest). What `proved` has read could be used wherever nothing has to be careful.

**10. `add ADDRESS` is refused for a repository younger than the wait** if a copy from there is at hand and another skill lies in a second folder: "does not tell yet how old its versions are …. Nothing was changed." Reproduced. It is safe and says why, but the unedited copy cannot be turned on either. Since a folder can be put off now, with 1 done it could be put off here too.

**11. The first forty decide.** If one of the newest forty versions is alike enough, the older ones are not looked at, though one of them may fit better (by reading). Today that only leaves some files of the older version behind. The table of part 6 will take this version as the base of the folder: before that, compare with all and take the best.

**12. Edits that still count as another skill,** both reproduced, the key goes:
- a SKILL.md shortened to four of its twelve lines, though all of them are the author's: the rule asks for more than half of the version;
- an edited copy from before the author rewrote the history: no version of today is like it.
I would leave the second and name it in the README. For the first one could ask whether more than half of the *copy's* lines are in a version; that is a sign by which the program decides, so the developer has to agree to it.

**13. An author who pushes every day.** Six days with a version each day: the folder with the other skill never got anything, because each new version begins a new wait. The folders that are on stay behind in the same way, as before; what is new is that a new folder now waits with them.

## The points of the brief

| Point | State |
|---|---|
| An edited copy of an old version | done where nothing waits: `add`, `install`, the pasted address, another source, a moved skill, more than forty versions, CRLF, bytes that are no UTF-8; open: 1, 2, 3 |
| No answer: nothing gives way | done for the history and the texts; open: 3, 6, and the empty lists of 1 |
| Only the main branch of the source counts | done: clones of `beta`, with one branch and with all, and with a remote named `up/stream`, are left alone and said; with the address they go over. The words fit both kinds of commit |
| The four questions as one function | done, `unpublished` / `Test-Unpublished` |
| `status`: the new version | done |

## In order

- After a break: a folder that has been put aside is finished as before (`put_off` and `this_very` both look for it). A changed copy that was broken off while its files were being placed is known again by its unchanged SKILL.md, or goes on as an ordinary folder. By reading only.
- The sh script: the new lines hold with dash and mawk (run). For bash 3.2 and the BSD tools they were only read; I found nothing that these lack.
- The suite in WSL, ten scenarios (the edited copies, files of older versions, clones, `install`, pasted addresses, moved skills): 243 checks ok, none failed.

Not checked: the suite on Windows (only probes ran there), macOS, bash 3.2, the real hosts, a kill in the middle of placing a changed copy.
