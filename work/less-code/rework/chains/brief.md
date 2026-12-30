# Brief: the chains of events for the rework

For the agent that has made `tests/paths.py` and `tests/paths_folders.py`. What is being built: `../brief.md` (the rule, the lead's answers at its end) and `../plan.md`; what is promised then: README as in part 5 of the plan, with those answers. Begin before it is built, and do not look at how it is built: what is right is taken from the promises.

## 1. The checks follow the new promises

- *Nothing of the person's is lost* now means: it lies in the skill's folder as they left it, or in the folder for temporary files, whole, and the note in the skill's folder names it and the place. The note names nothing that is not there, and there is no note where nothing was moved.
- An edited file that an update replaces, a file in the way of an unknown version, a skill or a clone that gives way: moved. A file of the person's own under a name that the author brings for the first time stays, and is from then on an edited file.
- After a kill nothing goes back: a folder holds the former skill whole, or ours whole, or it is empty and the next start puts ours there.
- The tests' folder for temporary files is their own, on the same disk and, in some chains, on another one (in WSL `/tmp` and `/mnt/c` are two disks; on Windows a path with `\\?\` before the drive counts as another disk for `[IO.Directory]::Move`).
- The wait (decided on 30 December; in `../brief.md`, "The wait, by the site's own log"; it comes in late, after step 7): a version that has lain at the host unchanged for as long as the wait is put in by the first check that sees it. So "new version, days pass, a run" brings it at once. One that was withdrawn meanwhile and published again waits.
- Your two false alarms from the random orders.

## 2. A new step: a host that is silent at one question

`silent at N` and `silent anywhere`, built like `broken at N`: the Nth question of that start gets no answer, nor does the same one when it is asked again within some seconds (the rework will do that); all others do. Two kinds: no connection, and a refusal (429). The start goes on, with its second and third attempt; then the chain goes on with hosts that answer. What must hold: no answer is never taken for a no, so nothing is replaced, moved or deleted because of it, no skill is
"gone", no file of the author's passes for an edit, and in the end the folder is the same as in the chain without the silence. The critic found such a fault (`all_read`, mended in `dc5cf62`) that no chain had shown; put that line back in a copy, and see that the new step finds it.

Chains for it: one of each kind of first turning on, of an update, of a skill that has moved, of an address over another skill, of a clone, of the search without an address.

## 3. The runs, when the builder names a commit

1. Some 300 random orders first, with breaks and silence among the steps, in Linux. The findings in one batch to the builder; to the lead only what is lost, or what the promises do not decide.
2. Then the table in Linux: whole without a break; with a break at every place where something is moved or put in place; silence at every question in the chains of part 2. Windows: a sample of each.
3. On the finished commit once more what the last mends concern, and 100 random orders with new seeds.

To be mended: whatever is lost without being in the folder for temporary files and in the note; a folder that is left half done for good; an untrue "up to date"; a broken promise of README without a break. All else is only written down.

`findings.md` of `work/second-version/paths/` has what was open before the rework (15, 21, 26, 27, 36, 38, 45 to 48): say of each whether it is gone. New findings: `findings.md` here, short, one entry for each.

## Constraints

At most 4 runs at once, half of that if less than 1 GB is free or the processor is above 90 %. No windows. No questions to the real hosts. Your copies are deleted at the end, by exact names. Commit by name, `[skip ci]`; push only `tests/` and this folder.
