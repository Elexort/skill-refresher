# State: every chain of events

Whoever does it: the agent that tests the chains (brief.md).

- The case of `config.md` is done and reported: `config.md`, `findings.md`, `tests/paths.py`, the lines in `docs/testing.md`. Made on 5b3762f, both systems.
- Waiting for the lead's word to go on with the rest: `table.md`. For it: kinds of what lies there other than this skill (another skill of the name, no SKILL.md, a file, links), copies put there by `gh`, worktrees, a clone of another repository or a fork, commands with another source, `remove-all`, no answer about the proof: none of these is in `paths.py` yet.
- To make a table anew: run `tests/paths.py --out SEEN.json` on a copy of a commit, then `python work/second-version/paths/table.py SEEN.json work/second-version/paths/head.md > config.md`. `table.py` recognises the findings by their numbers in `findings.md`; look over its verdicts after every change of the script.
- Copies of commits lie in `%TEMP%/sr-paths/<commit>`, in WSL in `/tmp/sr-paths/<commit>`. To delete when the second part is done.
