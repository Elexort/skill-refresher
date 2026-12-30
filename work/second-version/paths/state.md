# State: every chain of events

Whoever does it: the agent that tests the chains (brief.md). The newest decisions to judge by: the end of part 6 of `third-round/brief.md`.

- `config.md` (part 1, made on 5b3762f) is done and accepted.
- In progress: part 2, `table.md`. Its chains are in `tests/paths_folders.py`: `groups()` is all that was thought of (1,566 and some 100 added later), `CHAINS` the fewest that reach every line and every end, `BROKEN` those with a break at every place. Measured on 351294e.
- `table.md` is made on 12a103c (Linux whole, Windows a sample), 35 and 37 are tried again in Linux on 4e4c94f and mended. Reported to the lead.
- **In progress: the end of the final run.**
  - Done, Linux: all chains without a break on feb0b1b and again on 6fe3301 (the new rule when a version counts as found), those with a break and 300 random orders (seed 4) on feb0b1b. `config.md`, `findings.md` and the tests are in line and committed.
  - Running, Windows: `%TEMP%/sr-paths/drive-win.py` (plain, broken, random; logs `final/win-*.log`, mark `final/win-done`), then `drive-new.py` runs 30 chains concerned by the new rule on 6fe3301 (`new/win.log`, mark `new/win-done`). It crawls while the developer's programs or WSL take the processor: the low priority was asked for.
  - Then: `--compare` with Linux; write what Windows showed into `table-head.md` (words CHAINS, BREAKS, PLACES, WINDOWS there); make `table.md` from `%TEMP%/sr-paths/both` with `mk.sh`; delete all of `%TEMP%/sr-paths` and of `/tmp/sr-paths` in WSL by their exact names; report.
- Told the lead at once: finding 48 (a file of the person's own written over, by the rule); entered as "yes, but" unless the lead says otherwise.
- A loss that needs no break: to the lead at once. Else nothing is mended before the developer's trial.
- The newest decisions on findings 17 to 34 stand at the end of part 6. From now on only a loss, a folder left half done or a broken promise of README is mended before the developer's trial.
- The final run of everything is on the finished commit, which the lead names. At most 4 runs at once. The scripts are not mine to change.
- Copies of commits lie in `%TEMP%/sr-paths/<commit>`, in WSL in `/tmp/sr-paths/<commit>`. To delete when the second part is done.
