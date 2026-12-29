# State of the third round of 0.6.0

Whoever does it: the agent that built the first two rounds. The task: parts 3 to 5 of `brief.md` as written anew, then the reviewer, the whole suite here, in WSL and on GitHub, `../menu/screens.md`, `report.md`; one report at the end.

- Parts 1, 2, ordinary folders of 4: accepted. Parts 3 to 5 (78a9cf2 to 68ab297), an update beside an edited file (7d30a8f): built. Reviewed: `review-2.md`; 1 to 7, 9, 10, 13 to 15, 18, 20, 22, 23 are dealt with, 8, 11, 12, 24 are the lead's, 16, 19, 21 not done.
- `add ADDRESS`, the pasted address, links with an address, "what was there before": built in both scripts, scenarios `clones_that_git_cannot_bring_on`, `install_over_clones_with_more`; README, the skill, CHANGELOG, testing.md, design.md adapted.
- Left, in this order:
  1. commit, push with `[skip ci]`;
  2. the same reviewer (agent a4e513f8093e1aab2, writes to a file) looks at the fixes and at what is new;
  3. the whole suite here, in WSL, on GitHub (push without `[skip ci]`; macos-latest without a machine: `gh run rerun <run> --failed`);
  4. `../menu/screens.md` anew, `report.md` for the whole round with lines for the lead's documents.
- The findings of the agent with `tests/paths.py` come through the lead. Not more than `--together 4` on this computer while it works.
- GitHub's run 52485565841 of parts 1 and 2: no failures; macos-latest got no machine.
- To name in the report: dates decide which of two versions is later after a rewritten history; the journal of a remote branch expires (30 or 90 days), then an old HEAD counts as not pushed again;
  a folder of skills that is itself a link into a checkout stays left alone; "this very skill" for an edited copy is `alike`; the remote of a renamed repository is not taken along;
  with an address a link to an ordinary folder outside the known ones goes too; `add ADDRESS` with nothing but an edited copy installs the latest version at once.
- To delete at the end: `/tmp/shells` in WSL, `%TEMP%/sr4`, own `sr-*` folders in `%TEMP%`, own registry keys `sr-test-*` by exact name.
