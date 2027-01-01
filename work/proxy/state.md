# State: the proxy

- Done: script, tests (each fault put in once and found), documents, the first review (Opus, agent aa1fcb21bbb41e093), its findings worked in.
- Left: the same reviewer once more on the second commit (answer in the scratchpad, `review2.md`); the suites in WSL (`suite-dash.log`, `suite-bash32.log` in the scratchpad) with `--real`; `tests/paths.py` late, log…, silent, refused, cut-off; push; GitHub's run; report; clean up WSL (`/tmp/skr-shells`, `/tmp/skrmut-*`).
- For the report: the password lies in the start's temporary folder while it runs, pauses of `run` included; an agent's sandbox that sets HTTPS_PROXY=localhost makes or overwrites the note; direct twice before the proxy, so 42 s where packets are dropped; old fault: a clone without a commit makes `pull` complain of an "Illegal number".
