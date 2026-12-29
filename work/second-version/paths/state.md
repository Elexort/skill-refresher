# State: every chain of events

Whoever does it: the agent that tests the chains (brief.md). The newest decisions to judge by: part 6 of `third-round/brief.md`.

- `config.md` (part 1, made on 5b3762f) is done and accepted.
- In progress: part 2, `table.md`. Its chains are in `tests/paths_folders.py`: `groups()` is all that was thought of (1,566 and some 100 added later), `CHAINS` the fewest that reach every line and every end, `BROKEN` those with a break at every place. Measured on 351294e, the chosen list run on 034b8b9 in Linux.
- Left to do, in this order:
  1. the chosen list on a6d346c is to be run in WSL; then in Windows (`SR_STRIDE=3` for the parts "broken-…"), then `--compare` of the two; what is odd judged, a loss or a folder half done into `findings.md` at once;
     then `--group config` on a6d346c in WSL: the verdicts on commits follow part 6 since 8098223 and have not been run since. Edited files in ordinary folders are odd there until the rule is built;
  2. `table.md` from the results: `python -X utf8 work/second-version/paths/table.py table-head.md lies.json …` (the head first, then the results; `**?**` marks an odd row without a finding), the lines in `docs/testing.md`, the report;
  3. when the lead names the commit with the rule for ordinary folders built: both parts whole, `--group config` too. The verdicts for that rule are in `Case.should` already, with the chains of the lead's message (two folders at different versions, a file of the person's of the name of one that comes, a break in each, a copy whose version is not known);
     on commits before it these chains are odd, rightly.
- The final run of everything is on the finished commit, which the lead names. At most 4 runs at once. The scripts are not mine to change.
- Copies of commits lie in `%TEMP%/sr-paths/<commit>`, in WSL in `/tmp/sr-paths/<commit>`. To delete when the second part is done.
