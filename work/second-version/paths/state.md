# State: every chain of events

Whoever does it: the agent that tests the chains (brief.md). The newest decisions to judge by: part 6 of `third-round/brief.md`.

- `config.md` (part 1, made on 5b3762f) is done and accepted.
- In progress: part 2, `table.md`. Its chains are in `tests/paths_folders.py`: `groups()` is all that was thought of (1,566 and some 100 added later), `CHAINS` the fewest that reach every line and every end, `BROKEN` those with a break at every place. Measured on 351294e.
- All parts are run on 12a103c in Linux and judged; open there: 35 and 37, and the small ones (top of `findings.md`). The results lie in `%TEMP%/sr-paths/res/`; `bash %TEMP%/sr-paths/mk.sh` makes the table from them.
- Left to do, in this order:
  1. a sample on Windows (315 of the chains, every 9th place of a break) is running (`%TEMP%/sr-paths/queue3.sh`, results `%TEMP%/sr-paths/win/ws1..3`): judge it;
  2. try in Linux on 4e4c94f, which mends 35 and 37: broken-again, broken-person, broken-twice, each also with `-git`;
  3. fill in WINDOWS in `table-head.md`, make `table.md`, report to the lead;
  4. the final run of both parts, all of it, on both systems, on the commit that the lead names. `config.md` is to be made anew then too.
- The newest decisions on findings 17 to 34 stand at the end of part 6. From now on only a loss, a folder left half done or a broken promise of README is mended before the developer's trial.
- The final run of everything is on the finished commit, which the lead names. At most 4 runs at once. The scripts are not mine to change.
- Copies of commits lie in `%TEMP%/sr-paths/<commit>`, in WSL in `/tmp/sr-paths/<commit>`. To delete when the second part is done.
