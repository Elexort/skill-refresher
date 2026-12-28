# Testing

```
python -X utf8 tests/test.py            Windows
python3 tests/test.py                   macOS, Linux
```

One suite, `tests/test.py`, runs the real script of the system it is on, in made-up home folders, against a stand-in for
the hosts, `tests/hosts.py`: real git repositories, answers in the hosts' own form and a clock that can be moved. A word
after the command runs only the scenarios with it in their names; a whole name runs that one alone.

- `--together 6`: so many scenarios at once; the whole suite then takes some five minutes on Windows, three in WSL.
- `--real`: also `tests/real.py`: the commands of README from the public address (what is on `main` answers them), a few cases
  on the real hosts, and the real scheduler with the real home folder, for one skill, `test-skill`; it cleans up after itself.
  The user's real PATH is touched only where `CI` is set. Run it in WSL before the push of a change to the state's keys or to
  where files lie: nothing else shows that `real.py` still fits.
- `--show`: prints the dialogues as a person sees them.
- `python tests/demo.py`: the dialogue by hand, with made-up skills, home folder and hosts, started by the command from README.
  With `--answers "1,1,,n"` it types them itself into a real Windows console, where the suite only has a pipe: run it there after
  a change to the dialogue, also with `--shell pwsh`.
- `AWK=mawk python3 tests/test.py`: with another awk, by name or path. Debian and Ubuntu have mawk, others gawk, macOS the
  one that Debian packs as `original-awk`: run it before a push, it wants parentheses around a comparison in `print`.

A push runs everything on GitHub on the three systems (`.github/workflows/test.yml`), unless it changes only documents or its
last commit says `[skip ci]`. macOS can be tried only there. For a public repository the runs are free. A macOS job that is
cancelled after 15 minutes without a line of output has got no machine: `gh run rerun <run> --failed`.

## Traps

- The tests change the script by replacing its constants `WEB` / `$Web`, `$Terminal` and the registry key; they stop if
  one is not found exactly once.
- GitHub allows 60 lookups an hour for an internet address, shared with everything else on it. A host that refuses is
  printed as `skip`, not as a failure: look for that word.
- In WSL copy the repository into Linux's own temporary folder and start with `wsl --cd '~'`. Run from a folder on a
  Windows drive, WSL shows the user a pop-up.
- For a question about a clean machine, push a temporary branch that holds only a workflow of its own, and delete the
  branch and its run afterwards. On the macOS machines `sudo sfltool dumpbtm` lists the background items, and
  `screencapture` works, System Settings included.
- A request that hangs, on macOS only: its curl (8.7.1) does so over HTTP/2 when it asks for many files at once, and on one of
  two of GitHub's machines each time. The script takes HTTP/1.1 there (`TOGETHER`).
- Whatever a scenario prints is also searched for complaints of the shell itself ("Illegal number", "No such file"): then the
  script has tripped over its own text, even if it did the right thing. A new scenario gets this by calling `do` and `talk`.
- In PowerShell compare with `-cmatch` when looking for `PACK` in a host's answer: a refusal holds the words `upload-pack`.

## Not covered

- The program's renewal from its real repository: tried only with the stand-in.
- A real wait of days, Windows 10, macOS before 15, folders kept in OneDrive, an active antivirus, a real power cut.
