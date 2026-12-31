# The last batch, as the coordinator decided it

`2628a38` is accepted. The last look of the reviewer is `review-3.md` here (the numbers below are its own); the chains have found nothing more for the builder. This is the last batch, then the long lines, in one go.

**1, both scripts: a clone that never goes on.** What lies in a folder that is in the list already goes with it and must not be named again. Do it where the list is made for all (`what_goes`, `Get-WhatGoes`: leave out whatever has one of its parent folders in the list), not in `mend` alone, for a `put x` beside an `away x/old.txt` in an ordinary folder would end the same way. Tests: the break with half of `x/y.txt` and with an edited one, then the daily run twice, `remove`, another address: at the new version, `git status` clean, what was the person's named in the note; and the ordinary folder with both lines in its plan.

**2:** no change; one sentence in `docs/research.md` where GitLab's log is described: it tells nothing of a switch of the main branch, so one that is switched away and back between two checks, or right before a skill is turned on, is not seen.

**3, sh:** `lacks`, `[ -f … ] && [ -s … ]`, so that a folder in the place of a file is seen at the next check, as README says and Windows does. A test for both.

**4:** nothing.

**5, ps1:** the look-through that sets the time of the last use may fail without a word, as the setting itself may; and no raw sentence of the system (`Exception calling "Open" with "4" argument(s)`) reaches a person: look at where such an error is said at the top, one place for all of them.

Commit and push that without `[skip ci]`.

**Then (8), the long lines, as a commit of its own**, as the plan has it, with the check in the tests. It must change nothing but the layout, so prove it by machine and say how: for sh, for example, the functions as `bash --posix` prints them (`declare -f`) before and after are the same text; for the ps1, the tokens of PowerShell's own parser without comments and line ends are the same, `;` counted as a line end. Then bash 3.2 (`-n`), `tests/names.py`, both suites. If breaking the lines makes some place harder to read than it is, leave that place and name it as an exception in the check, with the reason.

Push (8) without `[skip ci]` as well, wait for GitHub's run of it, then report. At the end delete the builder's own scratch folder and its own `sr-*` in Temp and WSL (not the tester's: `sr-silent` in both places). The leftover on drive D is known, only a person may delete it; let the tests on a developer's own Windows machine leave drive D alone and use the `\\?\` way, D only on GitHub's machines (`CI` or `GITHUB_ACTIONS` is set there).
