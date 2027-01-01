# State: the proxy

- Script: written (note_proxy, once_more, take_proxy, by_proxy, ask_shell, end_shell, nor_by_proxy; the calls in fetch, web, many, from_remote, run, talk, leave, start). Next: trial by hand in WSL with zsh, fish, tcsh.
- Left: the scenario in `tests/test.py`, each fault put in once; documents; review by Opus; suites in WSL with both shells and awks; push; GitHub's run; report.
- Decided here: direct twice as before, then the proxy; the noted one in `.program/proxy`; the answer lies in the start's own temporary folder until the end of the start; limit 20 s.
- WSL: scratchpad copy of test-in-wsl.sh (path changed); zsh, fish, tcsh, ksh unpacked in WSL's /tmp/skr-shells (MORE=/tmp/skr-shells/usr/bin puts them in PATH). Delete at the end.
- Tests: three scenarios (through_a_proxy, a_shell_that_is_asked, nobody_asks_the_shell_in_vain) pass in WSL; scratchpad mutate.py puts the faults in (mut.log).
