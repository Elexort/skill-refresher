# State: every chain of events

Whoever does it: the agent that tests the chains (brief.md). The newest decisions to judge by: the end of part 6 of `third-round/brief.md`.

- `config.md` (part 1, made on 5b3762f) is done and accepted.
- In progress: part 2, `table.md`. Its chains are in `tests/paths_folders.py`: `groups()` is all that was thought of (1,566 and some 100 added later), `CHAINS` the fewest that reach every line and every end, `BROKEN` those with a break at every place. Measured on 351294e.
- `table.md` is made on 12a103c (Linux whole, Windows a sample), 35 and 37 are tried again in Linux on 4e4c94f and mended. Reported to the lead.
- The table is accepted. The repairs of the test code that the lead asked for after `second-look.md` are done and tried in WSL on 37f2bc6 and c261585 (`--random`, the fork, the day after a break without a state, what was said after breaks, verdicts for findings 39 to 42). `table.md` itself still shows 12a103c with the old verdicts; it is made anew in the final run.
- Open, reported to the lead: findings 43 to 47, found with `--random`; all are there on c261585. **Until the lead names the finished commit: at most 2 runs at once, WSL only.**
- After that: the final run of both parts, all of it, on both systems, on the commit that the lead names; `config.md` and `table.md` are to be made anew then (`bash %TEMP%/sr-paths/mk.sh` makes the second from the results in `%TEMP%/sr-paths/res/`; the numbers in `table-head.md` by hand).
- The newest decisions on findings 17 to 34 stand at the end of part 6. From now on only a loss, a folder left half done or a broken promise of README is mended before the developer's trial.
- The final run of everything is on the finished commit, which the lead names. At most 4 runs at once. The scripts are not mine to change.
- Copies of commits lie in `%TEMP%/sr-paths/<commit>`, in WSL in `/tmp/sr-paths/<commit>`. To delete when the second part is done.
