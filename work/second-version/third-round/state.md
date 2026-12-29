# State of the third round of 0.6.0

Whoever does it: the agent that built the first two rounds. The task: parts 3 to 5 of `brief.md` as written anew, then the reviewer, the whole suite here, in WSL and on GitHub, `../menu/screens.md`, `report.md`; one report at the end.

- Parts 1, 2, ordinary folders of 4: accepted. Parts 3 to 5 (78a9cf2 to 68ab297), an update beside an edited file (7d30a8f): built. Reviewed: `review-2.md`; 1 to 7, 9, 10, 13 to 15, 18, 20, 22, 23 are dealt with, 8, 11, 12, 24 are the lead's, 16, 19, 21 not done.
- `add ADDRESS`, the pasted address, links with an address, "what was there before": built in both scripts, scenarios `clones_that_git_cannot_bring_on`, `install_over_clones_with_more`; README, the skill, CHANGELOG, testing.md, design.md adapted.
- `review-3.md`: 4 must fix, 5 should fix, 8 remarks. Fixes for 1 to 8, 10 written in both scripts with scenarios; 9: the answer says "in its latest version"; 12 to 14 left.
- The first whole run on Windows (of 1daf174) found `$G.Nowhere` and `$G.NowHere` to be one key: renamed, `tests/names.py` looks for such pairs now.
- The last look of the reviewer (at the end of `review-3.md`): L1 to L3 fixed (35a62c3). Of `../paths/findings.md` 2, 3, 4, 8, 13 are fixed; the rest is for the lead.
- The whole suite of 5b3762f / 7f26d6c: Windows, WSL, GitHub's Windows, Ubuntu, macos-15 without a fault of the program; macos-latest: see run 52542551751.
- **Part 6 of `brief.md` (486c93d), all but its last point** (edited and own files in an ordinary folder: wait for the lead): built in both scripts, scenarios `clones`, `clones_with_commits_of_the_person`,
  `files_that_an_older_version_had`, `what_status_says_of_the_time`; README, CHANGELOG, the skill, design.md follow. 5 takes some 25 lines in sh, 30 in ps1.
  Decided by me: a clone that has the source's latest version with commits of the person's on top is "up to date", since git refuses nothing there; a fork is not the source, so the renamed address of the source counts as none either.
- Reviewed (`review-4.md` with a second look), fixed in 53ab351 and 351294e; checks and chains are in `report.md`. **Reported to the lead.** Waiting for: the last point of part 6 (it will change `plan`), and the decision on `review-4.md` 3 (a commit on another branch of the source; turns 15 round).
- **Not now:** the final whole suite, `menu/screens.md`: after the developer's answer.
- The findings of the agent with `tests/paths.py` come through the lead. Not more than `--together 4` on this computer while it works.
- GitHub's run 52485565841 of parts 1 and 2: no failures; macos-latest got no machine.
- To name in the report: dates decide which of two versions is later after a rewritten history; the journal of a remote branch expires (30 or 90 days), then an old HEAD counts as not pushed again;
  a folder of skills that is itself a link into a checkout stays left alone; "this very skill" for an edited copy is `alike`; the remote of a renamed repository is not taken along;
  with an address a link to an ordinary folder outside the known ones goes too; `add ADDRESS` with nothing but an edited copy installs the latest version at once.
- To delete at the end: `/tmp/shells` in WSL, `%TEMP%/sr4`, own `sr-*` folders in `%TEMP%`, own registry keys `sr-test-*` by exact name.
