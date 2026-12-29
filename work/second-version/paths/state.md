# State: every chain of events

Whoever does it: the agent that tests the chains (brief.md). The newest decisions to judge by: part 6 of `third-round/brief.md`.

- `config.md` (part 1, made on 5b3762f) is done and accepted.
- In progress: part 2, `table.md`. Its chains are in `tests/paths_folders.py`: `groups()` is all that was thought of (1,566 and some 100 added later), `CHAINS` the fewest that reach every line and every end, `BROKEN` those with a break at every place. Measured on 351294e.
- Left to do, in this order:
  1. the whole list on 6983f46, WSL and then Windows, is running (`%TEMP%/sr-paths/queue2.sh`; logs `%TEMP%/sr-paths/<part>.log`, Windows in `win/`; the results of WSL lie in the copy there). What is odd is judged; a loss or a folder half done goes into `findings.md` at once, the small ones are marked "small";
  2. `table.md` from the results in Linux: `python -X utf8 work/second-version/paths/table.py work/second-version/paths/table-head.md lies.json lies-git.json … > table.md` (`**?**` marks an odd row without a finding; fill in the words in capitals of the head), then the report to the lead;
  3. the final run of both parts, all of it, on the commit that the lead names. `config.md` is to be made anew then too.
- The newest decisions on findings 17 to 34 stand at the end of part 6. From now on only a loss, a folder left half done or a broken promise of README is mended before the developer's trial.
- The final run of everything is on the finished commit, which the lead names. At most 4 runs at once. The scripts are not mine to change.
- Copies of commits lie in `%TEMP%/sr-paths/<commit>`, in WSL in `/tmp/sr-paths/<commit>`. To delete when the second part is done.
