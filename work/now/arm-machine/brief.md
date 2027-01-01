# The job `defender` on `windows-11-arm`: why the machine falls silent

Given by the lead on 1 January 2027. Worktree `~/source/repos/skr-arm`, branch `arm-machine`, cut from `next`.

## What, and what for

`.github/workflows/test.yml`, job `defender`, puts Windows Defender on at its strictest on two of GitHub's machines, then runs `tests/test.py --only-real`. It runs at every push that changes a script and every Monday by itself. On `windows-11-arm` the machine falls silent in some runs: no log, the job ends by its limit
of 45 minutes (the step's own limit of 20 minutes does not act, so the machine has gone, not our program alone), and the whole run counts as cancelled. A check that fails by chance is worth nothing. Wanted: a job on a real Windows 11 that always gives an answer, or the proof that there is none to be had and what is the
next best.

## What is known

- Without `Update-MpSignature` in the job: runs 53127603522, 53135344722 and the second attempt of 53149108894 passed (6 to 8 minutes); the first attempt of 53149108894 and 53160341548 fell silent in the step `--only-real`, which began about two minutes after Defender had been put on.
- With it, side by side: 4 of 4 fell silent some three minutes after it, also where nothing else was done; without it none of 4 (`docs/research.md`, search "falls silent"). Why is not known.
- Between the runs that passed and those that did not the tested script hardly differs (`--for-all`).

## To do

1. Find out on what it depends, on GitHub's machines: what Defender is set to, what runs meanwhile, what the system does by itself (updates of signatures, of Defender's platform, of Windows), how long the machine has been up, or none of these. Measure so many at once, side by side, that chance can be told from a cause, and have each machine send out what it sees while it still
   can (a job's log is lost with the machine: the steps' states and times at the API stay; small steps one after another show how far it came; an artifact sent early stays too). Look also for what others have found on this image (`actions/partner-runner-images`, `actions/runner-images`).
2. Mend the job, if that is possible without loosening what it proves: Defender on, all its settings, the test virus found at the end. Show by at least eight runs of the mended job side by side that it holds.
3. If it cannot be mended: which change makes the run as a whole dependable, with what is lost by it. Do not build that, propose it.
4. `docs/research.md` and `docs/testing.md` where they speak of it: what is true now, in place of what is there.

## Constraints

- At most 8 jobs at once (the critics have 12, GitHub gives 20), each with `timeout-minutes` of 20 or less; at most five rounds. Temporary branches `try-arm-…` with only your workflow on them; they and their runs are deleted when they are done.
- Nothing runs on this computer but git, `gh` and `tests/names.py`.
- No licence of anybody is accepted, nobody outside is written to (no issue, no comment).
- Commit by name on `arm-machine`, push only it and your `try-arm-…`. The change goes into `.github/workflows/test.yml` and the two documents, nothing else.

## The report

As in the common rules; the table of rounds (what was different, how many of how many fell silent), and what is certain and what only likely. An afternoon of machines may end with "depends on nothing that we can set": that is a result.
