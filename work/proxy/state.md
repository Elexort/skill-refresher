# State: the proxy

- Done: script, tests (each fault put in once and found), documents, the first review (Opus, agent aa1fcb21bbb41e093), its findings worked in.
- Second review in, worked in (third commit). Dash suite with --real passed on dd06b1e. Running on the last commit: `suite-bash32.log`, `suite-dash2.log`; then paths.py (late, log, log-refused, log-cut-off, silent, refused, cut-off), push, GitHub run, report, clean up WSL (`/tmp/skr-shells`, `/tmp/skrmut-mx0y012c`).
- For the report: the password lies in the start's temporary folder while it runs, pauses of `run` included; an agent's sandbox that sets HTTPS_PROXY=localhost makes or overwrites the note; direct twice before the proxy, so 42 s where packets are dropped; old fault: a clone without a commit makes `pull` complain of an "Illegal number".
- Added by whoever gave the task, both committed: the question to git in curl's command (1), `any_line` and `first_line` for pipes (2). Left for them: the same reviewer on these two commits, both suites on the last commit (also one with SIGPIPE ignored everywhere: `deaf.py` in the scratchpad).
- All is done. The script is final at 4bc37d0: both suites in WSL, ten parts of `paths.py` and GitHub's run 53126304013 (all six jobs) have passed. Nothing is running. Left: the report; merging is the lead's.
